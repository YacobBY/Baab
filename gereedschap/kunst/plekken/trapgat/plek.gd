# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/trapgat/bouw.gd"
## Het trapgat van de toren (verhaal 7, hoofdstukje 1, 2 en 3), recht van voren: een ronde muur van blauwe steen, en boven je hoofd de trap van onderen, die om een donker gat heen omhoog draait.
## Een tekening voor twee verdiepingen. Onderin: de deur van de zomer. Halverwege: het raam in de regen met zijn bord, de trommel op zijn krukje, en het warme luikje. Welke dingen bij welke verdieping
## horen staat in spel/plekken/trapgat/trapgat.gd. Waar alles staat: maten.gd. De punten voor het verhaal: spel/plekken/trapgat/trapgat.json (test_trapgat_plek.gd vergelijkt ze met het beeld).
const M := preload("maten.gd")
const Toren := preload("toren.gd")
const Raam := preload("raam.gd")
const Zomer := preload("zomer.gd")

## Wie waar staat: [x, y, kijkt]. Niemand staat lager dan rij 300: dan schuift een staande tablet niet verder dan rij 76. Voor een bord, Sabir en de trommel komt nooit iemand.
const STAAN := {
	"speler": [186, 298, 1], "maatje": [90, 298, 0], "baba": [226, 268, 3], "baba_achter": [160, 288, 1], "baba_luik": [58, 274, 0], "baba_zomer": [58, 249, 0], "baba_plas": [206, 262, 3],
	"stip_slak": [92, 284, 1], "stip_trommel": [84, 292, 1], "stip_raam": [102, 300, 1], "stip_links": [98, 280, 2], "stip_gat": [120, 298, 1], "stip_plas": [206, 262, 3], "stip_trap": [72, 300, 3],
}
const WIJST := {"zomerdeur": "links", "zomerbord": "links", "luikje": "links", "luikbord": "links", "raambord": "raam", "trapgat": "gat", "glas": "trommel", "plank": "trommel", "trommelbord": "trommel", "trapop": "trap", "trapaf": "raam", "sabirbord": "slak"}
const BIJ := {"baba": "speler", "baba_achter": "speler", "baba_luik": "speler", "baba_zomer": "speler", "baba_plas": "speler"}      ## waar jij staat als je met iemand praat
const RIJ := {"raamlijst": 224, "slak": 226, "glas": 227, "trommel": 268, "trommelbord": 269}

static func _waar(q: String) -> Array: return _v(STAAN[q][0], STAAN[q][1])

func gegevens() -> Dictionary:
	var staan := {}
	for n: String in STAAN: staan[n] = _waar(n) + STAAN[n].slice(2)
	for n: String in WIJST: staan["stip_" + n] = staan["stip_" + WIJST[n]]
	var bij := {}
	for n: String in BIJ: bij[n] = _waar(BIJ[n])
	var dr := {"deeltjes": "druppel", "aantal": 5}
	return {
		"naam": "Het trapgat", "gebied": "stad", "binnen": true, "geluid": "trapgat", "grond": "steen",
		"vloer": [_v(56, 258), _v(238, 258), _v(238, 269), _v(220, 282), _v(216, 322), _v(56, 322)],
		"staan": staan, "bij": bij, "eigen_zit": staan.keys().filter(func(n: String) -> bool: return n != "speler"),
		# omhoog en omlaag zijn dezelfde treden, op elke verdieping: een hoofdstukje kent er steeds maar een van elk
		"uitgangen": ["wachterskamer", "lampdeur"].map(func(naar: String) -> Dictionary: return {"id": naar, "naar": naar, "vlak": [0, 252, 52, 66], "loop": _v(66, 304), "richting": "links", "binnen": _waar("speler"), "buiten": _v(-30, 290)})
			+ [{"id": "rots", "naar": "rots", "vlak": [226, 268, 44, 54], "loop": _v(212, 300), "richting": "rechts", "binnen": _waar("speler"), "buiten": _v(300, 306)}],
		"grapjes": [
			{"id": "trapgat", "ding": "trapgat", "vlak": [92, 60, 86, 58], "geluid": "gat_galm", "doet": [{"beeld": "trapgat#1", "ms": 180}, {"beeld": "trapgat#2", "ms": 220}, {"beeld": "trapgat", "ms": 60}]},
			{"id": "slak", "ding": "slak", "vlak": [89, 148, 91, 38], "geluid": "slak_kijkt", "doet": [{"beeld": "slak#kijkA", "ms": 420}, {"beeld": "slak#kijkB", "ms": 420}, {"beeld": "slak", "ms": 100}]},
			{"id": "raam", "ding": "raam", "vlak": [182, 134, 74, 92], "geluid": "ruit_tikt", "doet": [{"wacht": 200}]},
			{"id": "raambord", "ding": "raambord", "vlak": [181, 89, 76, 41], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "zomerdeur", "ding": "zomerdeur", "vlak": [3, 139, 84, 116], "geluid": "klop", "doet": [{"schud": 1}, {"deeltjes": "stof", "aantal": 3}]},
			{"id": "zomerbord", "ding": "zomerbord", "vlak": [9, 100, 72, 35], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "trommel", "ding": "trommel", "vlak": [109, 178, 56, 55], "geluid": "tok_groot", "doet": [{"beeld": "trommel#tok0", "ms": 110}, {"beeld": "trommel#tok1", "ms": 150}, {"beeld": "trommel#stil", "ms": 120}]},
			{"id": "trommelbord", "ding": "trommelbord", "vlak": [113, 236, 48, 32], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "glas", "ding": "glas", "vlak": [149, 134, 32, 36], "geluid": "tik_glas", "doet": [{"beeld": "glas#tik0", "ms": 120}, {"beeld": "glas#tik1", "ms": 180}, {"beeld": "glas", "ms": 60}]},
			{"id": "luikje", "ding": "luikje", "vlak": [9, 184, 68, 74], "geluid": "warm_puf", "doet": [{"beeld": "luikje#wip", "ms": 260}, {"beeld": "luikje#dicht0", "ms": 160}, {"beeld": "luikje#wip", "ms": 200}, {"beeld": "luikje#dicht1", "ms": 120}]},
			{"id": "luikbord", "ding": "luikbord", "vlak": [17, 142, 52, 39], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "plank", "ding": "plank", "vlak": [77, 194, 33, 56], "geluid": "plank_rijdt", "doet": [{"schud": 1}]},
			{"id": "plas", "ding": "plas", "vlak": [168, 232, 54, 33], "geluid": "plets", "doet": [{"beeld": "plas#1", "ms": 120}, {"beeld": "plas#2", "ms": 170}, {"beeld": "plas", "ms": 60}]},
			{"id": "sabirbord", "ding": "sabirbord", "vlak": [124, 186, 58, 30], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "trapop", "ding": "trapop", "vlak": [0, 250, 72, 74], "geluid": "stap_steen", "doet": [{"wacht": 80}, dr.merged({"deeltjes": "stof", "aantal": 3}, true)]},
			{"id": "trapaf", "ding": "trapaf", "vlak": [230, 270, 40, 48], "geluid": "stap_steen", "doet": [{"wacht": 80}, dr.merged({"deeltjes": "stof", "aantal": 3}, true)]}],
		"verstop": [_verstop("bij_de_deur", 100, 262), _verstop("bij_de_kruk", 176, 268), _verstop("voor_links", 76, 326), _verstop("voor_midden", 140, 326)],
	}

func bouw_boven() -> void:
	maat(270, BOVEN)
	var img: Image = Toren.teken().klaar(func(x: int, y: int) -> float: return Toren.licht(x, y - Toren.BOVEN))
	for y in h: for x in b: _kl[y * b + x] = Art.rgb(img.get_pixel(x, y))

func _schilder() -> void:
	var img: Image = Toren.teken().klaar(func(x: int, y: int) -> float: return Toren.licht(x, y - Toren.BOVEN) + Toren.schaduw(x, y - Toren.BOVEN))
	for y in h:
		for x in b:
			_kl[y * b + x] = Art.rgb(img.get_pixel(x, y + Toren.BOVEN))
			_laag[y * b + x] = GROND if y >= M.vloer(x) else MUUR

func bouw() -> void:
	maat(270, 360, NUL)
	na_grond(_schilder)
	beeldje("niets", "niets")
	var ver := {"ver": true}
	_los("trapgat", Vector2i(135, 108), {"": {}, "1": {"beeld": 1}, "2": {"beeld": 2}}, ver)
	_los("trapop", Vector2i(24, M.OP.end.y), {"": {}}, ver)
	_los("trapaf", Vector2i(250, M.AF.position.y + 2), {"": {}}, ver)
	# --- het raam: eerst wat je erdoor ziet, dan de mand (die hoort er niet bij), dan de lijst met het glas
	_los("raam", Raam.VOET, {"mist0": {}, "mist1": {"beeld": 1}, "regen0": {"stand": "regen"}, "regen1": {"stand": "regen", "beeld": 1}, "regen2": {"stand": "regen", "beeld": 2}, "regen3": {"stand": "regen", "beeld": 3}, "zon": {"stand": "zon"}}, ver)
	_lus("raam", ["mist0", "mist1"], 1600)
	_los("raamlijst", Raam.LIJSTVOET, {"dicht": {}, "spoor": {"spoor": 2}, "open": {"stand": "open"}, "openspoor": {"stand": "open", "spoor": 2}, "openspoor1": {"stand": "open", "spoor": 1}, "klap0": {"stand": "klap0"}, "klap1": {"stand": "klap1"}}, {"rij": RIJ["raamlijst"]})
	_los("raambord", Vector2i(219, 130), {"": {}, "licht": {"licht": true}}, ver)
	_los("plas", M.PLAS, _reeks(3), ver)
	beeldje("plas", "plas")
	_los("regent", Vector2i(206, 249), _reeks(4), {"rij": 252, "ms": 110})
	_lus("regent", ["0", "1", "2", "3"], 110)
	_straks("zonstreep", Vector2i(130, 315), {"": {}}, ver)
	# --- links
	_los("zomerdeur", Zomer.VOET, {"dicht": {}, "kier": {"stand": "kier"}, "open": {"stand": "open"}}, ver)
	_los("zomerbord", Vector2i(45, 135), {"": {}, "licht": {"licht": true}}, ver)
	_los("luikje", Zomer.LUIKVOET, {"dicht0": {}, "dicht1": {"beeld": 1}, "wip": {"stand": "wip"}, "open0": {"stand": "open"}, "open1": {"stand": "open", "beeld": 1}}, ver)
	_lus("luikje", ["dicht0", "dicht1"], 700)
	_los("luikbord", Vector2i(43, 181), {"": {}, "licht": {"licht": true}, "weg": {"weg": true}}, ver)
	# --- Sabir, en wat er in het midden staat
	var s := {"": {}, "weg": {"weg": true}}
	for q: String in ["kijkA", "kijkB", "krult", "in1", "in2", "wiegA", "wiegB", "letter", "lichtje"]: s[q] = {"houding": q}
	_los("slak", M.HOEK, s, {"rij": RIJ["slak"]})
	_straks("sabirbord", Vector2i(M.SABIRBORD.get_center().x, M.SABIRBORD.end.y), {"": {}}, {"rij": RIJ["slak"]})
	_los("glas", M.GLAS, {"": {}, "tik0": {"tik": 1}, "tik1": {"tik": 2}}, {"rij": RIJ["glas"]})
	_los("plank", M.PLANK, {"": {}})
	var t := {"stil": {}, "tok0": {"houding": "tokA"}, "tok1": {"houding": "tokB"}, "letter": {"houding": "drup"}}
	for i in 4: t["drup%d" % i] = {"druppel": i}
	_los("trommel", Vector2i(M.KRUK.x, M.KRUKVOET), t, {"rij": RIJ["trommel"]})
	_lus("trommel", ["stil", "stil", "stil", "stil", "stil", "drup0", "drup1", "drup2", "drup3", "tok0", "tok1"], 130)
	_los("trommelbord", Vector2i(M.KRUK.x, M.TROMMELBORD.end.y), {"": {}, "licht": {"licht": true}}, {"rij": RIJ["trommelbord"]})
	for d in dingen: d["loop"] = _waar("speler")
	_bezet([[110, 164, 264]])
