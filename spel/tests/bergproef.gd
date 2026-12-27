# SPDX-License-Identifier: GPL-3.0-or-later
class_name Bergproef
extends Speelproef
## Wat test_brug.gd en test_berg.gd delen: een plek neerzetten zoals het verhaal hem heeft, en naast elkaar leggen wat er getekend is, waar je op tikt, en wat er in <plek>.json staat.
##   plek_id = "brug" en plek = de punten, in _init van de proef
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]

var plek_id := ""
var plek := {}

func lees(id: String) -> void:
	plek_id = id
	plek = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/%s/%s.json" % [id, id]))

static func _v(p: Array) -> Vector2: return Vector2(p[0], p[1])
static func _om(q: Dictionary) -> Rect2: return Rect2(_v(q["midden"]) - Vector2(q["breed"], q["hoog"]) / 2.0, Vector2(q["breed"], q["hoog"]))
static func _vier(p: Array) -> Rect2: return Rect2(p[0], p[1], p[2], p[3])

func _beeld(q: Platen.Plaat) -> Image: return q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))
func _ding(id: String) -> Dictionary: return Platen.plek(plek_id)["dingen"].filter(func(d: Dictionary) -> bool: return d["id"] == id)[0]
func _hoek(id: String, naam: String) -> Vector2:
	var d := _ding(id)
	return Platen.op_plek(Platen.plek(plek_id), d["x"], d["z"], d["y"]) + Platen.ding(plek_id, naam).schuif

## Alles wat er van dit beeldje te zien is, als punten op de plek.
func _punten(id: String, naam: String, stap := 1) -> Array[Vector2]:
	var img := _beeld(Platen.ding(plek_id, naam))
	var hoek := _hoek(id, naam)
	var uit: Array[Vector2] = []
	for y in range(0, img.get_height(), stap): for x in range(0, img.get_width(), stap): if img.get_pixel(x, y).a > 0.5: uit.append(hoek + Vector2(x + 0.5, y + 0.5))
	return uit

func _kleur(id: String, naam: String, p: Vector2) -> Color:
	var img := _beeld(Platen.ding(plek_id, naam))
	var q := Vector2i((p - _hoek(id, naam)).floor())
	return img.get_pixelv(q) if Rect2i(Vector2i.ZERO, img.get_size()).has_point(q) else Color(0, 0, 0, 0)

func _dekt(d: Node2D, p: Vector2) -> bool:
	var tex := d.lijf().texture as AtlasTexture
	var q := Vector2i((p - (d.vlak() as Rect2).position).floor())
	return Rect2i(Vector2i.ZERO, Vector2i(tex.region.size)).has_point(q) and tex.atlas.get_image().get_pixelv(Vector2i(tex.region.position) + q).a > 0.5

func _ervoor(d: Node2D, vak: Rect2) -> int:
	var n := 0
	for y in range(int(vak.position.y), int(vak.end.y), 2): for x in range(int(vak.position.x), int(vak.end.x), 2): if _dekt(d, Vector2(x + 0.5, y + 0.5)): n += 4
	return n

## `staan`: waar jij en Stip staan; leeg = er staat niemand.
func _wereld(maat := MATEN[0], staan := ["speler", "maatje"]) -> Scherm:
	var h := await hoofd(maat)
	var w := await h.ga("wereld", {"plek": plek_id, "speler": "", "maatje": ""})
	w.zet_vrij(maat.y - maxf(maat.y - 324.0 * maat.x / 270.0, 228.0 * maat.x / 480.0 if maat.x < 600 else 260.0))
	for i in staan.size(): w.zet_dier({"id": ["speler", "maatje"][i], "plaat": ["konijn", Reis.SPELERS["maatje"]][i], "staplek": staan[i]})
	await beelden(3)
	return w

## Elk stukje van wat Stip noemt telt, en het staat helemaal in beeld. wijst: naam -> [[[ding, beeldje], ...], [welke tik telt]]
func _tikt_op_alles(wijst: Dictionary, staan: Array, klaar := {}, buiten_mag: Array = []) -> void:
	for maat in MATEN:
		var w := await _wereld(maat, staan)
		w._zoom.x = 1.0
		for d: String in klaar: w.zet_beeld(d, klaar[d])
		for wat: String in wijst:
			var platen: Array = wijst[wat][0]
			for q: Array in platen: w.zet_beeld(q[0], q[1])
			await beelden(1)
			var mis := 0
			var buiten := 0
			var telt := 0
			var eerste := ""
			for q: Array in platen:
				var z: int = w.ding(q[0])["s"].z_index
				for p: Vector2 in _punten(q[0], q[1], 2):
					var op: Vector2 = w.op_scherm(p)
					if not Rect2(0, 0, maat.x, w._vrij_tot).has_point(op):
						buiten += 1
						continue
					if w.dieren().values().any(func(d: Node2D) -> bool: return d.z_index > z and _dekt(d, p)): continue      # daar zit iemand voor
					if w.dingen().values().any(func(d: Dictionary) -> bool: return d["s"].z_index > z and w._raakt_plaat(d["s"], p)): continue      # of er staat iets voor
					telt += 1
					var raak: String = w._wat(op)
					if not raak in wijst[wat][1]:
						mis += 1
						eerste = "%s bij %s" % [raak, p]
			waar(buiten == 0 or wat in buiten_mag, "%s staat helemaal in beeld op %s: %d punten niet" % [wat, maat, buiten])
			waar(telt > 20 and mis == 0, "%s: elke tik telt op %s: %d van de %d mis, %s" % [wat, maat, mis, telt, eerste])
			for q: Array in platen: w.zet_beeld(q[0], str(klaar.get(q[0], _ding(q[0])["beeld"][0])))
		ruim_op()

## Alles waar je op tikt is groot genoeg; wat over elkaar ligt staat in `mag` ("ding:a ding:b", op alfabet).
func _vlakken_goed(klaar: Dictionary, namen: Array, mag: Array = []) -> void:
	for maat in MATEN:
		var rand := -2.2 * maat.x / 270.0                      # elk vlak groeit vanzelf twee kunstpixels: naast elkaar mag
		var w := await _wereld(maat, [])
		for d: String in klaar: w.zet_beeld(d, klaar[d])
		await beelden(2)
		var v: Dictionary = w.vlakken()
		for id: String in namen: waar(v.has(id), "%s is aan te tikken op %s" % [id, maat])
		for a: String in v:
			waar(v[a].size.x >= 47.9 and v[a].size.y >= 47.9, "%s is groot genoeg op %s: %s" % [a, maat, v[a].size])
			for b: String in v: if a < b and not "%s %s" % [a, b] in mag: waar(not v[a].grow(rand).intersects(v[b].grow(rand)), "%s en %s liggen niet over elkaar op %s" % [a, b, maat])
		ruim_op()

## Het hout is leeg, donker en een kleur, precies waar het bestand zegt dat de letters komen; en het woord past erop. borden: naam -> [ding, beeldjes, woord]
func _borden_goed(borden: Dictionary) -> void:
	for b: String in borden:
		var q: Dictionary = plek["borden"][b]
		for naam: String in borden[b][1]:
			var vak := _om(q).grow(-0.5)
			var kleuren := {}
			for x in range(ceili(vak.position.x), floori(vak.end.x)): for y in range(ceili(vak.position.y), floori(vak.end.y)): kleuren[_kleur(borden[b][0], naam, Vector2(x, y + roundi((x + 0.5 - q["midden"][0]) * q["helling"])))] = true
			gelijk(kleuren.size(), 1, "kleuren op het lege " + naam)
			waar(kleuren.keys()[0].get_luminance() < 0.4 and kleuren.keys()[0].a == 1.0, naam + " is donker")
		var woord: String = borden[b][2]
		var o := Opschrift.maak(woord, q)
		var stand: Array = o.letters.map(func(_l: String) -> String: return "goud")
		var hier := Opschrift._beeld(woord, int(q["breed"]), int(q["hoog"]), 0.0, stand, false, true).get_image()
		var vol: Array = [0, hier.get_height() - 1].map(func(y: int) -> int: return range(hier.get_width()).filter(func(x: int) -> bool: return hier.get_pixel(x, y).a > 0.5 and hier.get_pixel(x, y).get_luminance() > 0.45).size())
		waar(q.get("heel", false) and vol == [0, 0], "van %s is boven en onder niets afgesneden: %s" % [woord, vol])
		waar(hier.get_height() <= int(q["hoog"]) + 9, "en het past op het hout: %d op %d" % [hier.get_height(), q["hoog"]])
		for p in o.lichtjes(): waar(_om(q).grow(1.0 + absf(q["helling"]) * q["breed"] / 2.0).has_point(p), "het lichtje van %s ligt op het bord: %s" % [woord, p])
		o.free()

## Op elke maat staat iedereen boven de balk, zie je elk bord helemaal, en is van dichtbij het hele ding in beeld. dichtbij: [[zoom, vak], ...]
func _in_beeld(vooraan: Array, dichtbij: Array) -> void:
	for maat in MATEN:
		var w := await _wereld(maat)
		var raam := Rect2(0, 0, maat.x, w._vrij_tot).grow(1.0)
		for s: String in vooraan:
			var p: Vector2 = w.staplek(s)
			waar(w.op_scherm(Platen.op_plek(w.plek, p.x, p.y)).y + 5.0 * maat.x / 270.0 < w._vrij_tot, "%s staat boven de balk op %s" % [s, maat])
		for b: String in plek["borden"]: for hoek: Vector2 in [_om(plek["borden"][b]).position, _om(plek["borden"][b]).end]: waar(raam.has_point(w.op_scherm(hoek)), "het bord %s is te zien op %s" % [b, maat])
		for q: Array in dichtbij:
			var z: Array = plek["zoom"][q[0]]
			w.van_dichtbij(float(z[1]), float(z[0]), float(z[2 if w.ruim() else 3]))
			w._zoom.x = w._zoom.z
			w._zet_camera()
			for hoek: Vector2 in [q[1].position, q[1].end]: waar(raam.has_point(w.op_scherm(hoek)), "%s van dichtbij op %s: %s in %s" % [q[0], maat, w.op_scherm(hoek), raam.size])
			w.van_dichtbij(1.0)
			w._zoom.x = 1.0
		ruim_op()

func _grapjes_goed(klaar: Dictionary) -> void:
	var w := await _wereld()
	for d: String in klaar: w.zet_beeld(d, klaar[d])
	for g: Dictionary in Platen.plek(plek_id)["grapjes"]:
		var was: String = w.ding(g["ding"])["naam"]
		var lus: bool = _ding(g["ding"]).get("lus", false)
		await w.speel_grapje(g["id"])
		waar(not w.ding(g["ding"])["bezig"] and (lus or w.ding(g["ding"])["naam"] == was) and w.ding(g["ding"])["schuif"] == Vector2.ZERO, g["id"] + " is klaar, en staat er weer zoals het stond")
	ruim_op()

## Op een lange telefoon loopt de lucht naar boven door: zonder naad.
func _lucht_goed() -> void:
	var boven := Platen.beeld(plek_id, "boven").get_image()
	var hier := Platen.beeld(plek_id, "achter").get_image()
	gelijk(boven.get_size(), Vector2i(270, 120), "120 rijen")
	var anders := 0
	for x in 270:
		var a := boven.get_pixel(x, 119)
		var b := hier.get_pixel(x, 0)
		if absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) > 0.12: anders += 1
	waar(anders < 6, "rij 0 sluit eraan: %d punten springen" % anders)

## Een regie op deze plek, zonder hoofdstukje.
func _regie() -> Regie:
	var h := await hoofd()
	var r := Regie.new()
	h.regie = r
	h.add_child(r)
	r.nummer = 3
	await r.begin(plek_id, {"staplek": "speler"})
	return r
