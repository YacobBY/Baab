# SPDX-License-Identifier: GPL-3.0-or-later
class_name Torenproef
extends Speelproef
## Wat de proeven van de plekken in de toren delen (test_trapgat_plek.gd en test_lampdeur_plek.gd): een beeldje van de plek pixel voor pixel, en tikken op elk stukje van wat Stip noemt.
##   func _init() -> void: plek_id = "trapgat"

const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]
var plek_id := ""

func punten() -> Dictionary: return Platen.punten(plek_id)
static func om(q: Dictionary) -> Rect2: return Rect2(Vector2(q["midden"][0], q["midden"][1]) - Vector2(q["breed"], q["hoog"]) / 2.0, Vector2(q["breed"], q["hoog"]))
static func vier(p: Array) -> Rect2: return Rect2(p[0], p[1], p[2], p[3])

func beeld_van(naam: String) -> Image:
	var q := Platen.ding(plek_id, naam)
	return q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))
func ding_van(id: String) -> Dictionary: return Platen.plek(plek_id)["dingen"].filter(func(d: Dictionary) -> bool: return d["id"] == id)[0]
func hoek(id: String, naam: String) -> Vector2:
	var d := ding_van(id)
	return Platen.op_plek(Platen.plek(plek_id), d["x"], d["z"], d["y"]) + Platen.ding(plek_id, naam).schuif

func pixels(id: String, naam: String, stap := 1) -> Array[Vector2]:
	var img := beeld_van(naam)
	var h := hoek(id, naam)
	var uit: Array[Vector2] = []
	for y in range(0, img.get_height(), stap): for x in range(0, img.get_width(), stap): if img.get_pixel(x, y).a > 0.5: uit.append(h + Vector2(x + 0.5, y + 0.5))
	return uit

func kleur_op(id: String, naam: String, p: Vector2) -> Color:
	var img := beeld_van(naam)
	var q := Vector2i((p - hoek(id, naam)).floor())
	return img.get_pixelv(q) if Rect2i(Vector2i.ZERO, img.get_size()).has_point(q) else Color(0, 0, 0, 0)

func dekt(d: Node2D, p: Vector2) -> bool:
	var tex := d.lijf().texture as AtlasTexture
	var q := Vector2i((p - (d.vlak() as Rect2).position).floor())
	return Rect2i(Vector2i.ZERO, Vector2i(tex.region.size)).has_point(q) and tex.atlas.get_image().get_pixelv(Vector2i(tex.region.position) + q).a > 0.5
func ervoor(d: Node2D, vak: Rect2) -> int:
	var n := 0
	for y in range(int(vak.position.y), int(vak.end.y), 2): for x in range(int(vak.position.x), int(vak.end.x), 2): if dekt(d, Vector2(x + 0.5, y + 0.5)): n += 4
	return n

## Een regie die net op deze plek begon; `f` doet wat het hoofdstukje in de functie van zijn plek doet.
func regie(maat: Vector2i, nr: int, f: Callable, op := {}) -> Regie:
	var h := await hoofd(maat)
	var r := Regie.new()
	h.regie = r
	h.add_child(r)
	r.nummer = nr
	Staat.begin_van(nr)
	r.plekken = {plek_id: func() -> void: f.call(r)}
	await r.begin(plek_id, op)
	r.paneel.leg()
	await beelden(3)
	return r

## Elk stukje van wat Stip noemt telt, en staat helemaal in beeld. `wijst`: {wat ze noemt: [[[ding, beeldje], ...], [wat telt]]}
func tik_overal(w: Scherm, maat: Vector2i, wijst: Dictionary) -> void:
	w._zoom.x = 1.0
	for wat: String in wijst:
		for q: Array in wijst[wat][0]: w.zet_beeld(q[0], q[1])
		await beelden(1)
		var mis := 0
		var buiten := 0
		var telt := 0
		var eerste := ""
		for q: Array in wijst[wat][0]:
			var z: int = w.ding(q[0])["s"].z_index
			for p: Vector2 in pixels(q[0], q[1], 2):
				var op: Vector2 = w.op_scherm(p)
				if not Rect2(0, 0, maat.x, w._vrij_tot).grow(1.0).has_point(op): buiten += 1
				if w.dieren().values().any(func(d: Node2D) -> bool: return d.z_index > z and dekt(d, p)): continue      # daar staat iemand voor
				telt += 1
				var raak: String = w._wat(op)
				if not raak in wijst[wat][1]:
					mis += 1
					if eerste == "": eerste = "%s bij %s" % [raak, p]
		waar(buiten < 4, "%s staat helemaal in beeld op %s: %d buiten" % [wat, maat, buiten])
		waar(telt > 20 and mis <= telt / 100, "%s: elke tik telt op %s: %d van de %d mis, %s" % [wat, maat, mis, telt, eerste])

func ruim_genoeg(w: Scherm, maat: Vector2i, ids: Array) -> void:
	var v: Dictionary = w.vlakken()
	for id: String in ids:
		waar(v.has("ding:" + id), "%s is aan te tikken op %s" % [id, maat])
		if v.has("ding:" + id): waar(v["ding:" + id].size.x >= 47.9 and v["ding:" + id].size.y >= 47.9, "%s is groot genoeg op %s: %s" % [id, maat, v["ding:" + id].size])

## Het hout is leeg, donker en een kleur, precies waar de letters komen; en de woorden passen erop, met hun lichtjes.
func bord_klopt(b: String, ding_: String, beeldjes: Array, woorden: Array, minst := 16) -> void:
	var bord: Dictionary = punten()["borden"][b]
	waar(bord.get("heel", false), b + " is een klein bord: heel")
	for naam: String in beeldjes:
		var vak := om(bord).grow(-0.5)
		var kleuren := {}
		for y in range(ceili(vak.position.y), floori(vak.end.y)): for x in range(ceili(vak.position.x), floori(vak.end.x)): kleuren[kleur_op(ding_, naam, Vector2(x + 0.5, y + 0.5))] = true
		gelijk(kleuren.size(), 1, "kleuren op het lege " + naam)
		waar(kleuren.keys()[0].get_luminance() < 0.42 and kleuren.keys()[0].a == 1.0, naam + " is donker")
	for woord: String in woorden:
		var o := Opschrift.maak(woord, bord)
		waar(int(Opschrift._past(woord, bord["breed"], bord["hoog"])["maat"]) >= minst, "%s is te lezen op %s: %s" % [woord, b, Opschrift._past(woord, bord["breed"], bord["hoog"])])
		for p in o.lichtjes(): waar(om(bord).grow(1.0).has_point(p), "het lichtje van %s ligt op het bord: %s" % [woord, p])
		o.free()

func staan_vrij(w: Scherm, namen: Array, bezet: Array) -> void:
	for naam: String in namen:
		waar(w.vrij(w.staplek(naam)), naam + " is vrij")
		w.zet_dier({"id": "proef", "plaat": Reis.SPELERS["maatje"] if naam.begins_with("maatje") or naam.begins_with("stip_") else "konijn", "staplek": naam})
		await beelden(1)
		for vak: Rect2 in bezet: gelijk(ervoor(w.dier("proef"), vak), 0, "%s staat niet voor %s" % [naam, vak])
		w.haal_weg("proef")

func van_dichtbij_klopt(w: Scherm, maat: Vector2i, dingen_: Array) -> void:
	for q: Array in dingen_:
		var z: Array = punten()["zoom"][q[0]]
		w.van_dichtbij(float(z[1]), float(z[0]), float(z[2 if w.ruim() else 3]))
		w._zoom.x = w._zoom.z
		w._zet_camera()
		for h: Vector2 in [q[1].position, q[1].end]: waar(Rect2(0, 0, maat.x, w._vrij_tot).grow(1.0).has_point(w.op_scherm(h)), "%s van dichtbij op %s: %s in %d" % [q[0], maat, w.op_scherm(h), w._vrij_tot])
		w.van_dichtbij(1.0)
		w._zoom.x = 1.0

func grapjes_kloppen(w: Scherm, ids: Array) -> void:
	for g: Dictionary in Platen.plek(plek_id)["grapjes"]:
		if not g["id"] in ids: continue
		var was: String = w.ding(g["ding"])["naam"]
		waar(ResourceLoader.exists("res://geluid/%s.ogg" % g["geluid"]) or ResourceLoader.exists("res://geluid/%s_1.ogg" % g["geluid"]), "%s: het geluid %s is er" % [g["id"], g["geluid"]])
		await w.speel_grapje(g["id"])
		gelijk([w.ding(g["ding"])["bezig"], w.ding(g["ding"])["naam"].get_slice("#", 0)], [false, was.get_slice("#", 0)], g["id"] + " is klaar")

func boven_past() -> void:
	var boven := Platen.beeld(plek_id, "boven").get_image()
	var hier := Platen.beeld(plek_id, "achter").get_image()
	gelijk(boven.get_size(), Vector2i(270, 120), "120 rijen")
	var ver := 0.0
	for x in 270: ver += absf(boven.get_pixel(x, 119).get_luminance() - hier.get_pixel(x, 0).get_luminance()) / 270.0
	waar(ver < 0.08, "rij 0 sluit eraan: %.3f verschil" % ver)

## Het vak heeft de vorm van de letter, en de letter ligt op het ding: zoveel van zijn punten raken er iets.
func letter_past(letter: String, punt: String, id: String, beeldje: String) -> void:
	var vak := vier(punten()[punt]["vak"])
	var f := LetterFiguur.maak(letter, float(punten()[punt]["hoog"]))
	waar(absf(f._om.size.x * vak.size.y / f._om.size.y - vak.size.x) < 2.5, "het vak heeft de vorm van %s: %s" % [letter, f._om.size * vak.size.y / f._om.size.y])
	f.free()
	var raak := 0
	var alle := pixels(id, beeldje, 2)
	for p in alle: if vak.has_point(p): raak += 1
	waar(raak > 120, "%s ligt over %s: %d" % [letter, id, raak])
