# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De lamp boven in de toren (verhaal 7, hoofdstukje 5): een ronde kamer van glas, recht van voren, met de zee en de hele stad eromheen. In het midden de grote lamp, met het wiel vol ruitjes eronder. Het is er
## altijd nacht: het spel gebruikt avond.png. achter.png is dezelfde tekening zoals ze er in het licht van de lamp uitziet, en daar laat spel/plekken/lamp/lamp.gd een baan van zien die ronddraait.
## Er is geen uitgang: het verhaal brengt je hier, en over de leuning weer naar beneden. Waar alles staat: maten.gd. De punten voor het verhaal: spel/plekken/lamp/lamp.json (test_lamp.gd vergelijkt ze).
const M := preload("maten.gd")
const Achter := preload("achter.gd")
const NUL := M.NUL

static func _v(px: float, py: float) -> Array:
	var s := py - NUL.y
	var q := (px - NUL.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

## Wie waar staat: [x, y, kijkt]. De wachter klimt op baba_naast van zijn rug, loopt naar de kan (wachter_olie), en dan naar het wiel. Lager dan rij 292 staat er niemand: op een tablet ligt daar de ballon. Wat met glas_ begint is aan het glas, met de lamp achter jullie.
const STAAN := {
	"speler": [112, 281, 1], "maatje": [158, 283, 2],
	"baba": [28, 292, 0], "baba_naast": [50, 290, 0], "wachter": [58, 282, 0], "wachter_wiel": [54, 270, 0], "wachter_olie": [58, 274, 0], "baba_trap": [199, 283, 0],
	"glas_speler": [112, 281, 1], "glas_maatje": [158, 283, 2], "glas_baba": [34, 292, 1], "glas_wachter": [230, 288, 2],
}
## Het vlak van de lamp begint boven in de lucht: een tablet schuift tot tien rijen boven het midden van het hoogste vlak, en zo blijft haar knop in beeld.
const ALLES := ["lamp", "wiel", "kan", "leuning", "glas"]       ## Stip blijft staan waar ze staat: daar bedekt ze niets

func gegevens() -> Dictionary:
	var staan := {}
	for n: String in STAAN: staan[n] = _v(STAAN[n][0], STAAN[n][1]) + STAAN[n].slice(2)
	for n: String in ALLES: staan["stip_" + n] = staan["maatje"]
	return {
		"naam": "De lamp", "gebied": "toren", "geluid": "lamp", "avond": true, "binnen": true,
		"vloer": [[10, 268], [260, 268], [260, 306], [10, 306]].map(func(q: Array) -> Array: return _v(q[0], q[1])),
		"staan": staan, "bij": {}, "eigen_zit": staan.keys().filter(func(n: String) -> bool: return n != "speler"), "uitgangen": [],
		"verstop": [["voor_links", 60, 326], ["voor_midden", 134, 330], ["bij_de_voet", 92, 272], ["bij_het_glas", 20, 274]].map(func(q: Array) -> Dictionary: return {"id": q[0], "x": _v(q[1], q[2])[0], "z": _v(q[1], q[2])[1], "y": 0, "achter": ""}),
		"grapjes": [
			{"id": "lamp", "ding": "lamp", "vlak": [104, 6, 62, 176], "geluid": "glas_tik", "doet": [{"beeld": "lamp#glim", "ms": 260}, {"beeld": "lamp#uit", "ms": 90}, {"beeld": "lamp#glim", "ms": 160}, {"beeld": "lamp#uit", "ms": 60}]},
			{"id": "wiel", "ding": "wiel", "vlak": [66, 176, 138, 92], "geluid": "wiel_kraakt", "doet": [{"schud": 1}]},
			{"id": "kan", "ding": "kan", "vlak": [72, 236, 40, 36], "geluid": "olie_klotst", "doet": [{"schud": 1}, {"beeld": "kan#druppel", "ms": 700}, {"beeld": "kan", "ms": 60}]},
			{"id": "leuning", "ding": "leuning", "vlak": [192, 228, 78, 74], "geluid": "leuning_ting", "doet": range(8).map(func(i: int) -> Dictionary: return {"beeld": "leuning#%d" % i, "ms": 60}) + [{"beeld": "leuning", "ms": 60}]},
			{"id": "glas", "ding": "glas", "vlak": [0, 84, 270, 146], "geluid": "glas_tik", "doet": [{"deeltjes": "ster", "aantal": 4}]}],
	}

func bouw_boven() -> void:
	maat(270, BOVEN)
	for y in BOVEN: for x in b:
		var c := Achter.lucht(x, y - BOVEN, avond)
		if Achter.ster(x, y + 200): c = Color("#E8ECFF") if (x + y) % 3 else Color("#8E9CD0")
		punt(x, y, c)
	for s: int in M.SPIJLEN:                                  # de ribben van de koepel, tot in de knop
		var naar := 135 + (s - 135) * 0.36
		for y in range(BOVEN - 60, BOVEN): for i in 3: punt(roundi(lerpf(naar, s, (y - BOVEN + 60.0) / (M.ring(s) + 60.0))) - 1 + i, y, _nachtkoper([5, 2, 4][i]))
	for y in range(BOVEN - 72, BOVEN - 57): for x in b:
		var u := Vector2((x - 134.5) / 54.0, (y - (BOVEN - 64)) / 7.0)
		if u.length() < 1.0: punt(x, y, _nachtkoper(clampi(3 + int(u.y * 2.5) - int(u.x * 1.6), 0, 8)))

func _nachtkoper(toon: int) -> Color:
	var c: Color = preload("rijen.gd").MESSING[toon]
	return Color(c.r * 0.26 + 0.035, c.g * 0.31 + 0.04, c.b * 0.52 + 0.105) if avond else c

func bouw() -> void:
	maat(270, 360, NUL)
	tint = Vector3(0.36, 0.42, 0.66)
	var img := Achter.buiten(avond)
	var in_ := Achter.binnen(avond)
	for y in 360: for x in b:
		var c := in_.get_pixel(x, y)
		punt(x, y, c if c.a > 0.0 else img.get_pixel(x, y))
	beeldje("niets", "niets")
	_los("nest", M.NEST, {"0": {}, "klept": {"open": 1.0}, "knipper": {"knipper": true}}, {"ver": true})
	_lus("nest", ["0", "0", "0", "0", "0", "0", "0", "knipper"], 420)
	_los("glas", Vector2i(135, 262), {"": {}}, {"ver": true})
	verschoven("glas#aan", "glas", Vector2i.ZERO)                 # dezelfde plaat: zo weet het spel dat de lamp achter jullie brandt
	_los("wiel", M.LAMP, {"": {}})
	_los("lamp", M.LAMP, {"uit": {}, "glim": {"glim": true}, "vlam": {"aan": 1}, "aan0": {"aan": 2}, "aan1": {"aan": 3}}, {"diep": 1, "ms": 420})
	_los("kan", M.KAN, {"": {}, "druppel": {"druppel": true}})
	var glim := {"": {}}
	for i in 8: glim[str(i)] = {"glim": i}
	_los("leuning", M.LEUNING, glim, {"diep": -34})
	for d in dingen: d["loop"] = _v(STAAN["speler"][0], STAAN["speler"][1])

# ------------------------------------------------------------------ dingen neerzetten

## Een los ding op pixel `px`, met al zijn beeldjes: {naam: instellingen}; het eerste staat er. `diep`: sorteer hem alsof hij zoveel rijen dichterbij staat. `ver`: hij ligt achter alles.
func _los(id_: String, px: Vector2i, beelden: Dictionary, op := {}) -> void:
	var namen: Array = beelden.keys().map(func(n: String) -> String: return id_ if n == "" else id_ + "#" + n)
	for i in namen.size(): beeldje(namen[i], op.get("model", id_), beelden.values()[i])
	var w := voxel(px.x, px.y)
	dingen.append({"id": id_, "plaat": namen[0], "x": w.x, "z": w.y, "y": 0, "d": op.get("diep", 0), "ver": op.get("ver", false), "beeld": [namen[0]], "ms": op.get("ms", 200), "lus": false})

## Laat een ding uit zichzelf bewegen: de beeldjes `rij` om de beurt.
func _lus(id_: String, rij: Array, ms: int) -> void:
	for d in dingen:
		if d.id == id_: d.merge({"beeld": rij.map(func(k: Variant) -> String: return "%s#%s" % [id_, k]), "ms": ms, "lus": true}, true)
