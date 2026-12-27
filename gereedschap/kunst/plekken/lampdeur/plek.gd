# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/trapgat/bouw.gd"
## De deur van de lamp (verhaal 7, hoofdstukje 4 en 5), recht van voren: twee beelden in een plek. Eerst de laatste trap, in het donker, met een gele streep op de muur; en boven aan die trap een deur van
## oud koper, een muur vol krijt en drie haakjes. De plek is getekend bij avond; het donker legt het spel eroverheen (spel/plekken/lampdeur/torenlicht.gd). Welke dingen bij welk beeld horen: lampdeur.gd daar.
## Waar alles staat: maten.gd. De punten voor het verhaal: spel/plekken/lampdeur/lampdeur.json (test_lampdeur_plek.gd vergelijkt ze met het beeld).
const M := preload("maten.gd")
const Achter := preload("achter.gd")
const Toren := preload("res://plekken/trapgat/toren.gd")
const Wand := preload("res://plekken/trapgat/maten.gd")

## Wie waar staat: [x, y, kijkt]. Bij de deur komt niemand voor een bord, voor Sabir of voor de laatste rij krijt; bij de trap niet voor de pijl.
const STAAN := {
	"speler": [150, 300, 1], "maatje": [98, 300, 0], "baba": [226, 296, 3], "wachter": [46, 296, 0], "wachter_krijt": [40, 290, 2], "wachter_deur": [188, 292, 3], "stip_letter": [120, 296, 0],
	"speler_trap": [156, 300, 1], "maatje_trap": [106, 300, 0], "baba_trap": [58, 296, 0], "zafir_trap": [190, 270, 0],
	"stip_deur": [112, 294, 1], "stip_muur": [92, 296, 2], "stip_haak": [186, 298, 1], "stip_pijl": [196, 298, 1],
}
const WIJST := {"lampdeur": "deur", "lampbord": "deur", "rondraam": "deur", "slak": "haak", "krijtmuur": "muur", "haak_0": "haak", "haak_1": "haak", "haak_2": "haak", "lijn": "pijl", "lijnbord": "pijl", "treden": "pijl"}
const BIJ := {"baba": "speler", "wachter": "speler", "wachter_krijt": "speler", "wachter_deur": "speler", "baba_trap": "speler_trap"}

static func _waar(q: String) -> Array: return _v(STAAN[q][0], STAAN[q][1])

func gegevens() -> Dictionary:
	var staan := {}
	for n: String in STAAN: staan[n] = _waar(n) + STAAN[n].slice(2)
	for n: String in WIJST: staan["stip_" + n] = staan["stip_" + WIJST[n]]
	var bij := {}
	for n: String in BIJ: bij[n] = _waar(BIJ[n])
	return {
		"naam": "De deur van de lamp", "gebied": "stad", "binnen": true, "geluid": "lampdeur", "grond": "steen",
		"vloer": [_v(16, 268), _v(254, 268), _v(254, 322), _v(16, 322)],
		"staan": staan, "bij": bij, "eigen_zit": staan.keys().filter(func(n: String) -> bool: return n != "speler"),
		# door de koperen deur brengt het verhaal je zelf (r.naar("lamp")): van daar kun je niet terug lopen
		"uitgangen": [{"id": "trapgat", "naar": "trapgat", "vlak": [232, 270, 38, 50], "loop": _v(240, 304), "richting": "rechts", "binnen": _waar("speler"), "buiten": _v(300, 308)}],
		"grapjes": [
			{"id": "lampdeur", "ding": "lampdeur", "vlak": [91, 153, 92, 100], "geluid": "koper_bonk", "doet": [{"beeld": "lampdeur#bonk", "ms": 90}, {"schud": 1}, {"beeld": "lampdeur#dicht", "ms": 60}]},
			{"id": "lampbord", "ding": "lampbord", "vlak": [98, 112, 78, 39], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "rondraam", "ding": "rondraam", "vlak": [118, 64, 38, 44], "geluid": "ruit_tikt", "doet": [{"beeld": "rondraam#haven0", "ms": 700}, {"beeld": "rondraam#haven1", "ms": 700}, {"beeld": "rondraam#haven0", "ms": 700}, {"beeld": "rondraam#haven1", "ms": 700}]},
			{"id": "krijtmuur", "ding": "krijtmuur", "vlak": [2, 88, 88, 160], "geluid": "krijt", "doet": [{"wacht": 100}]},
			{"id": "slak", "ding": "slak", "vlak": [133, 184, 60, 38], "geluid": "slak_kijkt", "doet": [{"beeld": "slak#kijkA", "ms": 420}, {"beeld": "slak#kijkB", "ms": 420}, {"beeld": "slak", "ms": 100}]}]
			+ range(3).map(func(i: int) -> Dictionary: return {"id": "haak_%d" % i, "ding": "haak_%d" % i, "vlak": [199, M.HAKEN[i].position.y - 12, 68, 50], "geluid": "haak_tik", "doet": [{"hop": 3}, {"schud": 1}]})
			+ [{"id": "lijn", "ding": "lijn", "vlak": [0, -20, 216, 212], "geluid": "lijn_glim", "doet": [{"beeld": "lijn#0", "ms": 90}, {"beeld": "lijn#1", "ms": 120}, {"beeld": "lijn#2", "ms": 120}, {"beeld": "lijn#3", "ms": 120}, {"beeld": "lijn#4", "ms": 200}]},
			{"id": "lijnbord", "ding": "lijnbord", "vlak": [178, 100, 80, 38], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "pijl", "ding": "pijl", "vlak": [217, 164, 52, 104], "geluid": "zwiep", "doet": [{"hop": 7}]},
			{"id": "treden", "ding": "treden", "vlak": [100, 200, 112, 66], "geluid": "stap_steen", "doet": [{"beeld": "treden#licht", "ms": 220}, {"beeld": "treden", "ms": 60}]}],
		"verstop": [_verstop("bij_de_muur", 30, 276), _verstop("bij_de_deur", 190, 274), _verstop("voor_links", 60, 326), _verstop("voor_midden", 140, 326)],
	}

func bouw_boven() -> void:
	maat(270, BOVEN)
	var img: Image = Achter.teken().klaar(func(x: int, y: int) -> float: return Achter.licht(x, y - Achter.BOVEN))
	for y in h: for x in b: _kl[y * b + x] = Art.rgb(img.get_pixel(x, y))

func _schilder() -> void:
	var img: Image = Achter.teken().klaar(func(x: int, y: int) -> float: return Achter.licht(x, y - Achter.BOVEN) + Toren.schaduw(x, y - Achter.BOVEN - 6))
	for y in h:
		for x in b:
			_kl[y * b + x] = Art.rgb(img.get_pixel(x, y + Achter.BOVEN))
			_laag[y * b + x] = GROND if y >= Wand.vloer(x) + 6 else MUUR

func bouw() -> void:
	maat(270, 360, NUL)
	na_grond(_schilder)
	beeldje("niets", "niets")
	var ver := {"ver": true}
	# --- de deur
	_los("krijtmuur", Vector2i(47, 250), {"": {}}, ver)
	_los("rondraam", Vector2i(M.RAAM.x, M.RAAM.y + 19), {"avond0": {}, "avond1": {"beeld": 1}, "haven0": {"stand": "haven"}, "haven1": {"stand": "haven", "beeld": 1}, "nacht": {"stand": "nacht"}}, ver)
	_lus("rondraam", ["avond0", "avond1"], 900)
	_los("lampdeur", Vector2i(137, 252), {"dicht": {}, "bonk": {"stand": "bonk"}, "kier": {"stand": "kier"}, "half": {"stand": "half"}, "open": {"stand": "open"}, "openlicht": {"stand": "open", "licht": true}}, ver)
	_los("lampbord", Vector2i(137, 151), {"": {}, "licht": {"stand": "licht"}, "schijnt0": {"stand": "schijnt0"}, "schijnt1": {"stand": "schijnt1"}}, ver)
	for i in 3: _los("haak_%d" % i, Vector2i(M.HAKEN[i].get_center().x, M.HAKEN[i].end.y), {"leeg": {"nr": i}, "bord": {"nr": i, "bord": "bord"}, "licht": {"nr": i, "bord": "licht"}}, {"ver": true, "model": "haak"})
	var s := {"": {}}
	for q: String in ["kijkA", "kijkB", "krult", "in1", "in2", "wiegA", "wiegB", "letter", "lichtje"]: s[q] = {"houding": q}
	_los("slak", M.HOEK, s, {"rij": 254})
	# --- de laatste trap: een beeld dat overal voor hangt. Pas als het verhaal hem vraagt
	_straks("laatstetrap", Vector2i(135, 360), {"": {}}, ver)
	_straks("lijn", Vector2i(135, 220), {"0": {"deel": 0.0}, "1": {"deel": 0.25}, "2": {"deel": 0.5}, "3": {"deel": 0.75}, "4": {"deel": 1.0}}, ver)
	_straks("treden", Vector2i(M.VOETTREE.x - 36, M.VOETTREE.y), {"": {}, "licht": {"licht": true}}, ver)
	_straks("lijnbord", Vector2i(218, 138), {"": {}, "licht": {"licht": true}}, ver)
	_straks("pijl", M.PIJL, {"": {}, "licht": {"licht": true}})
	for d in dingen: d["loop"] = _waar("speler")
