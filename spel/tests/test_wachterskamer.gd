# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
## De kamer van de wachter: kloppen de punten in wachterskamer.json met het beeld, telt een tik op precies dat wat Stip noemt, is het overal helemaal in beeld, past de dikke Taa over de trommel en Zafir op het
## lichtje, en doen de mand, het gordijn, de doos en het snoep wat het verhaal vraagt?
const PLEK := "wachterskamer"
const BEELDJES := ["uitzicht#0", "uitzicht#3", "raam#meeuw1", "raam#meeuw4", "deur#open", "deur#dicht", "plank", "plank#licht", "plank#stof1", "plank#stof2", "brillendoos", "brillendoos#licht", "brillendoos#links", "brillendoos#rechts", "brillendoos#open", "brillendoos#pof", "snoepdoos", "snoepdoos#licht", "snoepdoos#kier", "snoepdoos#kier_licht",
	"snoepdoos#open", "snoepje#0", "snoepje#4", "slaaplichtjes#gaapt", "slaaplichtjes#0", "slaaplichtjes#1", "mand", "raam", "gordijn", "gordijn#licht", "gordijn#zakt", "gordijn#laag", "slak", "slak#in", "zafirbord", "zafirbord#licht", "schaduw#0", "schaduw#1", "zonlicht", "bed", "bed#links",
	"bed#rechts", "dienblad", "dienblad#drup1", "dienblad#drup3", "trommel#kruk", "trommel#kruk_licht", "trommel", "trommel#licht", "trommel#tok0", "trommel#licht_tok1", "trommel#drup", "kussen", "kussen#plat", "kussen#glijdt", "kussen#doos", "kussen#kleed"]
const STRAKS := ["snoepdoos", "slaaplichtjes", "mand", "zafirbord", "schaduw"]      ## die zijn er pas als het verhaal ze neerzet
const VOORAAN := ["speler", "maatje", "wachter", "wachter_baba", "wachter_raam", "baba_sta", "baba_trommel", "stip_trommel", "stip_raam", "stip_wand", "stip_deur", "stip_baba"]
const BORDEN := {"trommel": ["trommel", "tabl"], "gordijn": ["gordijn", "dhill"], "doos": ["brillendoos", "naddhaara"], "plank": ["plank", "alaa"], "snoep": ["snoepdoos", "halwaa"], "zafir": ["zafirbord", "dhaafir"]}
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]
## "Waar Stip op wijst" in VERHAAL-7.md, en wie er dan staat: wat ze noemt, de platen die daarbij horen, welke tik telt, en wie er bij is (dier: [plaat, staplek]).
const WIJST := {
	"de trommel": [[["trommel", "trommel"]], ["ding:trommel"], {"baba": ["baba@rand", "baba"]}],
	"het raam en het gordijn": [[["raam", "raam"], ["gordijn", "gordijn#licht"]], ["ding:raam", "ding:gordijn"], {"baba": ["baba@rand", "baba"], "wachter": ["wachter", "wachter"]}],
	"de brillendoos": [[["brillendoos", "brillendoos"]], ["ding:brillendoos"], {"baba": ["baba@rand", "baba"], "wachter": ["wachter", "wachter_baba"]}],
	"de plank": [[["plank", "plank"]], ["ding:plank"], {"baba": ["baba@rand", "baba"], "wachter": ["wachter@bril", "wachter"]}],
	"de snoepdoos": [[["snoepdoos", "snoepdoos#licht"]], ["ding:snoepdoos"], {"baba": ["baba", "baba_sta"], "wachter": ["wachter@bril", "wachter"]}],
	"de open snoepdoos": [[["snoepdoos", "snoepdoos#open"]], ["ding:snoepdoos"], {"baba": ["baba", "baba_sta"], "wachter": ["wachter@bril", "wachter"]}],
}

var plek: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/wachterskamer/wachterskamer.json"))

static func _v(p: Array) -> Vector2: return Vector2(p[0], p[1])
static func _om(q: Dictionary) -> Rect2: return Rect2(_v(q["midden"]) - Vector2(q["breed"], q["hoog"]) / 2.0, Vector2(q["breed"], q["hoog"]))
static func _vier(p: Array) -> Rect2: return Rect2(p[0], p[1], p[2], p[3])

func _beeld(q: Platen.Plaat) -> Image: return q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))
func _ding(id: String) -> Dictionary: return Platen.plek(PLEK)["dingen"].filter(func(d: Dictionary) -> bool: return d["id"] == id)[0]

func _hoek(id: String, naam: String) -> Vector2:
	var d := _ding(id)
	return Platen.op_plek(Platen.plek(PLEK), d["x"], d["z"], d["y"]) + Platen.ding(PLEK, naam).schuif

func _punten(id: String, naam: String, stap := 1) -> Array[Vector2]:
	var img := _beeld(Platen.ding(PLEK, naam))
	var hoek := _hoek(id, naam)
	var uit: Array[Vector2] = []
	for y in range(0, img.get_height(), stap): for x in range(0, img.get_width(), stap): if img.get_pixel(x, y).a > 0.5: uit.append(hoek + Vector2(x + 0.5, y + 0.5))
	return uit

func _kleur(id: String, naam: String, p: Vector2) -> Color:
	var img := _beeld(Platen.ding(PLEK, naam))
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

func _wereld(maat := MATEN[0], leeg := false) -> Scherm:
	var h := await hoofd(maat)
	var w := await h.ga("wereld", {"plek": PLEK, "speler": "" if leeg else "konijn", "maatje": "" if leeg else Reis.SPELERS["maatje"]})
	w.zet_vrij(maat.y - maxf(maat.y - 324.0 * maat.x / 270.0, 228.0 * maat.x / 480.0 if maat.x < 600 else 260.0))
	w.zet_beeld("trommel", "trommel")
	await beelden(3)
	return w

func test_alles_is_er() -> void:
	var p := Platen.plek(PLEK)
	for n: String in BEELDJES: waar(Platen.heeft_ding(PLEK, n), "beeldje " + n)
	for s: String in VOORAAN + ["baba", "wachter_mand", "wachter_bank", "deur", "stip_gordijn", "stip_zafir", "stip_mand", "stip_bed", "stip_brillendoos", "stip_plank", "stip_snoepdoos", "stip_schaduw", "stip_kussen", "stip_wachter"]: waar(p["staan"].has(s), "staplek " + s)
	for id: String in STRAKS: waar(_beeld(Platen.ding(PLEK, _ding(id)["beeld"][0])).get_used_rect().size == Vector2i.ZERO, id + " is er nog niet")
	for k: String in ["trommel", "raam", "gordijn", "schaduw", "doos", "plank", "snoep", "bed", "wachter", "kussen", "deur"]: waar(plek["zoom"].has(k), "zoom op " + k)
	for k: String in ["bril", "opdeplank", "snoepje"]: waar(Platen.heeft("licht23", k), "plaatje van licht " + k)
	for id: String in ["naddhaara", "alaa", "halwaa"]: waar(Platen.plaat("licht", str(Woorden.woord(id).get("plaatje", ""))) != null, "%s heeft zijn plaatje" % id)
	gelijk([p["geluid"], p["uitgangen"].map(func(u: Dictionary) -> String: return u["id"])], [PLEK, ["trapgat"]], "zijn eigen laag, en een deur naar de trap")
	waar(ResourceLoader.exists("res://geluid/sfeer/%s.ogg" % p["geluid"]), "de laag van de plek")
	for g: String in ["trommel_neer", "trommel_tok", "katrol", "mand_plof", "schild_rolt", "hommel_zoemt", "hommel_schaduw", "doos_springt", "bril_plof", "kleed_glijdt", "snoepje", "lichtjes_gapen", "lichtjes_huppen", "gordijn_rolt"]: waar(Geluid.bestaat(g), "geluid " + g)

func test_tikvlakken() -> void:
	for maat in MATEN:
		var w := await _wereld(maat, true)
		for id: String in ["snoepdoos", "zafirbord"]: w.zet_beeld(id, id)
		await beelden(1)
		var v: Dictionary = w.vlakken()
		for id: String in ["bed", "plank", "snoepdoos", "brillendoos", "raam", "gordijn", "trommel", "dienblad", "slak", "zafirbord", "kussen"]:
			waar(v.has("ding:" + id), "%s is aan te tikken op %s" % [id, maat])
			if v.has("ding:" + id): waar(v["ding:" + id].size.x >= 47.9 and v["ding:" + id].size.y >= 47.9, "%s is groot genoeg op %s: %s" % [id, maat, v["ding:" + id].size])
		waar(v.has("uitgang:trapgat") and v["uitgang:trapgat"].size.x >= 47.9, "en de deur op %s" % maat)
		ruim_op()

## Elk stukje van wat Stip noemt telt, en staat helemaal in beeld, ook op een telefoon van 360 breed, met iedereen erbij die er dan is.
func test_wat_stip_noemt() -> void:
	for maat in MATEN:
		var w := await _wereld(maat)
		w._zoom.x = 1.0
		for wat: String in WIJST:
			for q: Array in WIJST[wat][0]: w.zet_beeld(q[0], q[1])
			var erbij: Dictionary = WIJST[wat][2]
			for wie: String in erbij: w.zet_dier({"id": wie, "plaat": erbij[wie][0], "staplek": erbij[wie][1]})
			await beelden(1)
			var mis := 0
			var buiten := 0
			var telt := 0
			var eerste := ""
			for q: Array in WIJST[wat][0]:
				var z: int = w.ding(q[0])["s"].z_index
				for p: Vector2 in _punten(q[0], q[1], 2):
					if q[0] == "raam" and (p.y < 92.0 or p.y > 208.0 or p.x < 180.0 and p.y < 196.0): continue      # daar is het de muur boven en onder het raam
					var op: Vector2 = w.op_scherm(p)
					if not Rect2(0, 0, maat.x, w._vrij_tot).grow(1.0).has_point(op): buiten += 1
					if w.dieren().values().any(func(d: Node2D) -> bool: return d.z_index > z and _dekt(d, p)): continue      # daar staat iemand voor
					if w.dingen().values().any(func(d: Dictionary) -> bool: return d["s"].z_index > z and w._raakt_plaat(d["s"], p)): continue      # of er staat iets voor
					telt += 1
					var raak: String = w._wat(op)
					if not raak in WIJST[wat][1]:
						mis += 1
						if eerste == "": eerste = "%s bij %s" % [raak, p]
			gelijk(buiten, 0, "%s staat helemaal in beeld op %s" % [wat, maat])
			waar(telt > 20 and mis == 0, "%s: elke tik telt op %s: %d van de %d mis, %s" % [wat, maat, mis, telt, eerste])
			for q: Array in WIJST[wat][0]: if q[0] in STRAKS: w.zet_beeld(q[0], "niets")
			for wie: String in erbij: w.haal_weg(wie)
		ruim_op()

## De kop van de wachter, met zijn bril erop: daar moet het kind op tikken. Dat telt bij hem voor het raam en vlak voor Baba, en de bril is helemaal in beeld.
func test_de_bril() -> void:
	for maat in MATEN:
		var w := await _wereld(maat)
		w._zoom.x = 1.0
		w.zet_dier({"id": "baba", "plaat": "baba@rand", "staplek": "baba", "houding": "zit"})
		for s: String in ["wachter", "wachter_baba"]:
			w.zet_dier({"id": "wachter", "plaat": "wachter", "staplek": s})
			await beelden(1)
			var d: Node2D = w.dier("wachter")
			var vlak: Rect2 = d.vlak()
			waar(Rect2(0, 0, maat.x, w._vrij_tot).encloses(Rect2(w.op_scherm(vlak.position), Vector2.ZERO).expand(w.op_scherm(vlak.end))), "%s: helemaal in beeld op %s: %s" % [s, maat, vlak])
			var wie := ""
			var mis := 0
			var telt := 0
			for y in range(int(vlak.position.y), int(vlak.position.y + 26.0)): for x in range(int(vlak.position.x), int(vlak.end.x), 2):
				var p := Vector2(x + 0.5, y + 0.5)
				if not _dekt(d, p) or w.dieren().values().any(func(a: Node2D) -> bool: return a != d and a.z_index > d.z_index and _dekt(a, p)): continue
				telt += 1
				if w._wat(w.op_scherm(p)) != "dier:wachter":
					mis += 1
					wie = "%s bij %s" % [w._wat(w.op_scherm(p)), p]
			waar(telt > 60 and mis == 0, "%s: een tik op zijn kop en zijn bril telt op %s: %d van de %d mis, %s" % [s, maat, mis, telt, wie])
		ruim_op()

## Voor een bord komt nooit iemand. En je kunt naar de deur lopen, en terug.
func test_staplekken() -> void:
	var w := await _wereld()
	for naam: String in VOORAAN + ["deur"]:
		waar(w.vrij(w.staplek(naam)), naam + " is vrij")
		var plaat := "wachter" if naam.begins_with("wachter") else "baba@trommel" if naam == "baba_trommel" else "baba" if naam.begins_with("baba") else Reis.SPELERS["maatje"] if naam == "maatje" or naam.begins_with("stip_") else "konijn"
		w.zet_dier({"id": "proef", "plaat": plaat, "staplek": naam})
		await beelden(1)
		for b: String in plek["borden"]: waar(_ervoor(w.dier("proef"), _om(plek["borden"][b])) == 0 or naam == "baba_trommel" and b == "trommel", "%s staat niet voor het bord %s" % [naam, b])
		w.haal_weg("proef")
	for naam: String in ["deur", "speler"]: waar(await w.loop("speler", naam), naam + " is te belopen")
	ruim_op()

## De mand hangt buiten: voor het uitzicht, achter het kozijn en het gordijn. Je ziet zijn bril, en zijn poot ligt op de vensterbank. En Baba zit op het kussen, en niet erin.
func test_de_mand_en_het_kussen() -> void:
	var w := await _wereld()
	w.zet_dier({"id": "wachter", "plaat": "wachter@mand", "staplek": "wachter_mand", "houding": "klem"})
	w.zet_dier({"id": "baba", "plaat": "baba@rand", "staplek": "baba", "houding": "zit"})
	await beelden(2)
	var m: Node2D = w.dier("wachter")
	for id: String in ["raam", "gordijn", "slak"]: waar(m.z_index < w.ding(id)["s"].z_index, "hij hangt achter " + id)
	waar(m.z_index > w.ding("uitzicht")["s"].z_index, "en voor de zee")
	var bril := Rect2(m.vlak().position + Vector2(20, 24), Vector2(30, 14))
	waar(bril.position.y >= 146.0 - 4.0 and bril.end.y < 196.0, "de bril is te zien onder het gordijn: %s" % bril)
	waar(m.vlak().position.x > 184.0 and m.vlak().end.x < 266.0, "de hele mand past in het raam: %s" % m.vlak())
	var b: Node2D = w.dier("baba")
	waar(b.z_index > w.ding("kussen")["s"].z_index, "Baba zit voor op het kussen")
	waar(b.vlak().end.y > 280.0 and b.vlak().end.y < 300.0, "op de bovenkant ervan: %s" % b.vlak())
	ruim_op()

## De letter ligt over de trommel en zijn stok, het lichtje komt waar Zafir hangt, en de letter zweeft daarna nergens voor een bord.
func test_de_trommel_is_de_dikke_taa() -> void:
	var vak := _vier(plek["trommel"]["vak"])
	var licht := _v(plek["trommel"]["lichtje"])
	for q: Array in [["taa_dik", false], ["dhaa_dik", true]]:
		var raak := 0
		var telt := 0
		var doos := Schrijver.kader(Schrijver.romp(q[0] + "_los")).grow(LetterFiguur.DIK)
		for l: PackedVector2Array in Schrijver.romp(q[0] + "_los"): for u in l:
			var p := vak.position + (u - doos.position) / doos.size * vak.size
			telt += 1
			for d: Vector2 in [Vector2.ZERO, Vector2(2, 0), Vector2(-2, 0), Vector2(0, 2), Vector2(0, -2)]:
				if _kleur("trommel", "trommel", p + d).a == 1.0:
					raak += 1
					break
		waar(float(raak) / telt > 0.93, "%s heeft de vorm van de trommel: %d van %d" % [q[0], raak, telt])
		if q[1]:
			var punt: Vector2 = vak.position + (Schrijver.puntjes("dhaa_dik_los")[0] - doos.position) / doos.size * vak.size
			waar(punt.distance_to(licht) < 3.0, "het lichtje van Dhaa komt waar Zafir hangt: %s en %s" % [punt, licht])
	gelijk(plek["punten"]["zafir_trommel"], plek["trommel"]["lichtje"], "en daar vliegt hij heen")

## Het hout is leeg, donker en een kleur, precies waar wachterskamer.json zegt dat de letters komen; en de woorden passen erop, met hun lichtjes.
func test_de_borden() -> void:
	for b: String in BORDEN:
		var bord: Dictionary = plek["borden"][b]
		for naam: String in [BORDEN[b][0], BORDEN[b][0] + "#licht"] + (["trommel#kruk"] if b == "trommel" else ["brillendoos#open"] if b == "doos" else ["snoepdoos#open"] if b == "snoep" else ["gordijn#laag"] if b == "gordijn" else []):
			var vak := _om(bord).grow(-0.5)
			var kleuren := {}
			for y in range(ceili(vak.position.y), floori(vak.end.y)): for x in range(ceili(vak.position.x), floori(vak.end.x)): kleuren[_kleur(BORDEN[b][0], naam, Vector2(x + 0.5, y + 0.5))] = true
			gelijk(kleuren.size(), 1, "kleuren op het lege " + naam)
			waar(kleuren.keys()[0].get_luminance() < 0.4 and kleuren.keys()[0].a == 1.0, naam + " is donker")
		var o := Opschrift.maak(BORDEN[b][1], bord)
		waar(int(Opschrift._past(BORDEN[b][1], bord["breed"], bord["hoog"])["maat"]) >= 16, "%s is te lezen op %s" % [BORDEN[b][1], b])
		for p in o.lichtjes(): waar(_om(bord).grow(1.0).has_point(p), "het lichtje van %s ligt op het bord: %s" % [BORDEN[b][1], p])
		o.free()

func test_in_beeld() -> void:
	for maat in MATEN:
		var w := await _wereld(maat)
		var onder: float = w._vrij_tot
		for s: String in VOORAAN:
			var p: Vector2 = w.staplek(s)
			waar(w.op_scherm(Platen.op_plek(w.plek, p.x, p.y)).y + 4.0 * maat.x / 270.0 < onder, "%s staat boven de balk op %s" % [s, maat])
		for q: Array in [["trommel", _vier(plek["trommel"]["vak"])], ["trommel", _om(plek["borden"]["trommel"]).grow(3.0)], ["raam", Rect2(182, 98, 86, 108)], ["gordijn", _om(plek["borden"]["gordijn"]).grow(4.0)], ["schaduw", Rect2(64, 88, 98, 82)], ["doos", Rect2(111, 98, 68, 58)],
				["plank", Rect2(38, 144, 72, 51)], ["snoep", Rect2(37, 92, 60, 104)], ["bed", Rect2(77, 188, 102, 71)], ["wachter", Rect2(164, 236, 46, 58)], ["kussen", Rect2(195, 228, 70, 80)], ["deur", Rect2(2, 126, 34, 122)]]:
			var z: Array = plek["zoom"][q[0]]
			w.van_dichtbij(float(z[1]), float(z[0]), float(z[2 if w.ruim() else 3]))
			w._zoom.x = w._zoom.z
			w._zet_camera()
			for hoek: Vector2 in [q[1].position, q[1].end]: waar(Rect2(0, 0, maat.x, onder).grow(1.0).has_point(w.op_scherm(hoek)), "%s van dichtbij op %s: %s in %d" % [q[0], maat, w.op_scherm(hoek), onder])
			w.van_dichtbij(1.0)
			w._zoom.x = 1.0
		ruim_op()

func test_grapjes() -> void:
	var w := await _wereld()
	for id: String in ["snoepdoos", "zafirbord"]: w.zet_beeld(id, id)
	for g: Dictionary in Platen.plek(PLEK)["grapjes"]:
		var was: String = w.ding(g["ding"])["naam"]
		waar(Geluid.bestaat(g["geluid"]), "%s: het geluid %s is er" % [g["id"], g["geluid"]])
		await w.speel_grapje(g["id"])
		gelijk(w.ding(g["ding"])["bezig"], false, g["id"] + " is klaar")
		gelijk(w.ding(g["ding"])["naam"], was, g["id"] + " staat weer zoals het stond")
	ruim_op()

func _regie() -> Regie:
	var h := await hoofd()
	var r := Regie.new()
	h.regie = r
	h.add_child(r)
	r.nummer = 33
	Staat.begin_van(33)
	await r.begin(PLEK, {"staplek": "speler"})
	return r

## Alles uit hoofdstukje 3 van verhaal 7 achter elkaar (wachterskamer.gd), en dat het blijft staan.
func test_het_hele_verhaal() -> void:
	var r := await _regie()
	var nu := func(id: String) -> String: return r.wereld.ding(id)["naam"]
	gelijk(nu.call("trommel"), "trommel#kruk", "eerst is er alleen een krukje")
	await Wachterskamer.tok(r)
	r.zet("baba", "wachterskamer/baba_trommel", {"plaat": "baba@trommel"})
	Wachterskamer.trommel_neer(r)
	r.zet("baba", "wachterskamer/baba", {"plaat": "baba@rand", "houding": "zit"})
	gelijk(nu.call("trommel"), "trommel", "de trommel staat")
	await Wachterskamer.mand_komt(r)
	waar(absf(r.wereld.dier("wachter").voet().y - 206.0) < 1.5, "de mand hangt voor het raam: %s" % r.wereld.dier("wachter").voet())
	await Wachterskamer.mand_trekt(r)
	gelijk(r.wereld.dier("wachter").houding, "klem", "met een poot op de vensterbank")
	r.beeld("trommel", "trommel#licht")
	await Wachterskamer.tok(r)
	gelijk(nu.call("trommel"), "trommel#licht", "na het trommelen geeft het bord nog licht")
	await Wachterskamer.mand_zakt(r)
	await Wachterskamer.rolt_binnen(r)
	waar(r.wereld.dier("wachter").voxel.distance_to(r.wereld.staplek("wachter")) < 0.6 and r.wereld.dier("wachter").hoogte == 0.0, "hij staat in zijn kamer, op de vloer")
	gelijk(nu.call("mand"), "niets", "en de mand is weg")
	Wachterskamer.schaduw(r)
	waar(nu.call("schaduw").begins_with("schaduw#"), "de reuzenschaduw is er")
	var h := Wachterskamer.zafir(r)
	waar(h.zittend and h.z_index > r.wereld.ding("gordijn")["s"].z_index, "Zafir zit op de vensterbank, voor het gordijn")
	gelijk(r.wereld._wat(r.wereld.op_scherm(h.plek())), "ding:raam", "een tik op hem is een tik op het raam")
	await h.vliegt(Wachterskamer.punt(r, "zafir_trommel"))
	await Wachterskamer.gordijn(r, true)
	gelijk([nu.call("gordijn"), nu.call("schaduw"), nu.call("zonlicht")], ["gordijn#laag", "niets", "niets"], "gordijn omlaag: weg schaduw, weg zon")
	await Wachterskamer.gordijn_om(r)
	waar(nu.call("schaduw").begins_with("schaduw#") and nu.call("zonlicht") == "zonlicht", "en weer op: daar zijn ze weer")
	Wachterskamer.schaduw(r, false)
	await Wachterskamer.gordijn(r, true)
	await Wachterskamer.gordijn(r, false)
	gelijk([nu.call("gordijn"), nu.call("schaduw")], ["gordijn#licht", "niets"], "een schaduw die weg was komt niet terug")
	Wachterskamer.zafir_bordje(r)
	gelijk(nu.call("zafirbord"), "zafirbord", "zijn bordje")
	r.zet("wachter", "wachterskamer/wachter_baba", {"plaat": "wachter"})
	await Wachterskamer.doos_open(r)
	gelijk(nu.call("brillendoos"), "brillendoos#open", "de doos staat open")
	Wachterskamer.bril(r)
	gelijk([r.wereld.dier("wachter").plaat, r.wereld.dier("wachter").voxel.distance_to(r.wereld.staplek("wachter_baba")) < 0.6], ["wachter@bril", true], "de bril zit op zijn neus, en hij staat waar hij stond")
	await Wachterskamer.lichtjes(r)
	waar(nu.call("slaaplichtjes") in ["slaaplichtjes#0", "slaaplichtjes#1"], "de lichtjes slapen: " + nu.call("slaaplichtjes"))
	r.zet("baba", "wachterskamer/baba_sta", {"plaat": "baba"})
	await Wachterskamer.van_het_kussen(r)
	gelijk(nu.call("kussen"), "kussen#doos", "het was een doos")
	await Wachterskamer.op_de_plank(r)
	gelijk([nu.call("kussen"), nu.call("snoepdoos")], ["kussen#kleed", "snoepdoos"], "en die staat op de plank")
	await Wachterskamer.snoep(r)
	await Wachterskamer.snoep(r, ["speler"])
	gelijk(nu.call("snoepdoos"), "snoepdoos#open", "het deksel is open")
	for id: String in ["trommel", "brillendoos", "kussen", "snoepdoos", "slaaplichtjes", "zafirbord"]: waar(r.reis.beelden.has("wachterskamer/" + id), "de reis onthoudt " + id)
	r.stop()
	ruim_op()

## De trommel is hier ook het spelletje: een tik erop, en de druppels vallen op een dienblad. En de letter met ogen past boven het bed.
func test_vrij_spelen_en_de_letter() -> void:
	var r := await _regie()
	r.beeld("trommel", "trommel")
	r.grapjes["trommel"] = r.druppels_vrij.bind("kamer")
	var f: LetterFiguur = await r.verschijn("dhaa_dik", "trommel", true)
	await beelden(4)
	waar(Rect2(0, 80, 270, 180).encloses(Rect2(f.position + f.vlak().position * f.scale, f.vlak().size * f.scale)), "de letter zweeft helemaal in beeld: %s" % f.position)
	r.weg_met_figuur()
	r.druppels_vrij("kamer")
	await beelden(6)
	waar(is_instance_valid(r._zee_("druppels").vlak), "het spelletje is er")
	r.druppels_weg()
	r.stop()
	ruim_op()

## De doos staat op het ronde plekje zonder stof, en de lichtjes van Jaa slapen ernaast, niet eronder.
func test_het_ronde_plekje() -> void:
	var doos := _punten("snoepdoos", "snoepdoos")
	var licht := _punten("slaaplichtjes", "slaaplichtjes#1")
	var rand: float = doos.reduce(func(a: float, p: Vector2) -> float: return maxf(a, p.x), 0.0)
	waar(licht.all(func(p: Vector2) -> bool: return p.x > rand - 1.0), "de lichtjes liggen naast de doos")
	waar(licht.all(func(p: Vector2) -> bool: return p.x < 110.0), "en op de plank")
	waar(absf(_v(plek["punten"]["doos_plank"]).x - (doos[0].x + rand) / 2.0) < 24.0 and _kleur("plank", "plank", _v(plek["punten"]["doos_plank"]) + Vector2(0, 1.5)).a == 1.0, "en de doos staat op de plank")

func test_de_kap_erboven() -> void:
	var boven := Platen.beeld(PLEK, "boven").get_image()
	var hier := Platen.beeld(PLEK, "achter").get_image()
	gelijk(boven.get_size(), Vector2i(270, 120), "120 rijen")
	var ver := 0.0
	for x in 270: ver += absf(boven.get_pixel(x, 119).get_luminance() - hier.get_pixel(x, 0).get_luminance()) / 270.0
	waar(ver < 0.08, "rij 0 sluit eraan: %.3f verschil" % ver)
	# en de muur om het raam, die voor de mand ligt, is precies de muur van de achtergrond
	var anders := 0
	for y in range(20, 88): for x in range(184, 268): if absf(_kleur("raam", "raam", Vector2(x + 0.5, y + 0.5)).get_luminance() - hier.get_pixel(x, y).get_luminance()) > 0.02: anders += 1
	waar(anders == 0, "geen naad om het raam: %d punten anders" % anders)
