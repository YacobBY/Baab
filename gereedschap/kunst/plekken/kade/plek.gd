# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De kade: de plek van het eerste hoofdstukje. Je komt rechts binnen met de sloep (de letter Baa), loopt langs de meerpaal (Alif) en
## komt bij de poort. Van achter naar voren: lucht, zee, de vuurtoren op zijn rots, de stadsmuur met de poort, de kade.
## De punten die het verhaal nodig heeft staan in spel/plekken/kade/kade.json: verschuif je hier iets, kijk die dan ook na (test_kade.gd).
## Beeldjes voor het verhaal, naast die van de grapjes: poort#open, poort#kier, torenlamp#aan, poortbord#licht, stadsbord#licht, meeuw#glijdt.
## Pas te zien als het verhaal erom vraagt: krukbord (en krukbord#licht), het bord van Nabil op de muur boven zijn kruk; heuveldeur, ver weg in de nacht; en voor verhaal 2 bankje, het
## bankje van de zusjes naast de kruk, en schildpad_lager, het schildpadje een raam lager in de toren.
const Water := preload("res://texturen/water.gd")
const Zee := preload("res://texturen/zee.gd")
const Toren := preload("toren.gd")
const Modellen := preload("modellen.gd")
const Textuur := preload("texturen.gd")
const Dak := preload("res://plekken/dak/plek.gd")
const Nacht5 := preload("nacht5.gd")
const Stadgoud := preload("stadgoud.gd")
const Nacht6 := preload("nacht6.gd")
const Nacht7 := preload("nacht7.gd")

const EINDER: int = Textuur.EINDER      ## de rij waar de zee ophoudt
const NAAD: int = Textuur.NAAD
const OCHTEND := [Color("#93C5EC"), Color("#A7CFEE"), Color("#BFDCF0"), Color("#D8E5EC"), Color("#EEE7DF"), Color("#FCE8CF"), Color("#FFE4B9")]
const HOGER := [Color("#5F9FD9"), Color("#6CA9DF"), Color("#79B3E4"), Color("#86BCE8")]      ## en daarboven, van boven naar onder
const HOGER_NACHT := [Color("#10153A"), Color("#131841"), Color("#161C48")]
const NACHT := [Color("#1B2250"), Color("#222B5E"), Color("#2B376E"), Color("#36467F"), Color("#445990"), Color("#5670A2")]
# waar de grote dingen staan: hun voetpunt, in pixels van het beeld
const TOREN := Vector2i(26, 110)
const SLOEP := Vector2i(238, 202)
const PAAL := Vector2i(173, 199)
const KIST := Vector2i(238, 284)
const KRUK := Vector2i(34, 268)
const HEUVEL := Vector2i(262, 77)
const BANKJE := Vector2i(113, 248)
const LATER := ["niets", "krukbord", "krukbord#licht", "heuveldeur#0", "heuveldeur#1", "heuveldeur#2", "bankje", "schildpad_lager#0", "schildpad_lager#6", "schildpad_lager#duikt", "schildpad_lager#leeg"]      ## platen die er na hoofdstukje 1 bij kwamen

## Verhaal 5, in de nacht om de tafel: [x, y, kijkt] in pixels van het beeld. `_bord`: bij het grote bord van de stad. `_pot`: als de drie potten verf er staan. bakker5 en baba5_tafel: achter de tafel. Staat het pakje er, dan bakker5_pakje, en Baba op baba5: achter het pakje zie je niemand.
const STAAN5 := {"speler5": [106, 262, 1], "maatje5": [72, 256, 0], "baba5": [146, 246, 3], "bakker5": [212, 227, 3], "baba5_tafel": [246, 240, 3], "bakker5_pakje": [246, 240, 3], "rana5": [140, 262, 0], "nabil5": [66, 262, 0],
	"speler5_bord": [130, 262, 2], "maatje5_bord": [160, 262, 2], "nabil5_bord": [78, 254, 2], "speler5_pot": [118, 234, 0], "maatje5_pot": [70, 254, 0], "stip_blad5": [150, 262, 1], "stip_stadsbord": [76, 236, 2], "stip_verfpot5": [72, 256, 0], "stip_pakje5": [160, 262, 1],
	# de deur van de poort; tussen Nabil en Rana in, als hun lantaarns branden; en in het laatste stuk, als de zakken meel er liggen: Baba, jij en Stip ernaast
	"poort5": [94, 192, 3], "speler5_wie": [126, 232, 0], "maatje5_wie": [98, 224, 0], "baba5_zak": [184, 252, 3], "speler5_zak": [66, 262, 1], "maatje5_zak": [154, 262, 1], "stip_zakken5": [154, 262, 2], "stip_toren5": [76, 246, 2]}
## Verhaal 6, in de nacht: Nabil zit op zijn kruk (nabil_kruk), met zijn lijst en de mand schelpen naast zich. `_plank`: iedereen aan de kant als de plank omhooggaat. `_pot`: achter de drie potten verf. hond6: op Nabils voet. poort6: hier komt Baba binnen.
const STAAN6 := {"speler6": [148, 249, 1], "maatje6": [184, 249, 1], "baba6": [212, 250, 3], "baba6_potten": [222, 246, 3], "speler6_pot": [140, 228, 0], "maatje6_pot": [180, 231, 0], "stip_lijst6": [184, 249, 2], "stip_plank6": [184, 249, 2],
	"stip_schelpenmand": [184, 249, 2], "stip_verfpot6": [178, 234, 0], "hond6": [52, 274, 1], "poort6": [94, 192, 3]}
## Verhaal 7, de laatste nacht: jij, Stip en Baba bij de trommel, met de lege muur achter jullie. `_thuis`: jullie stappen van de walvis aan wal.
const STAAN7 := {"speler7": [134, 257, 0], "maatje7": [96, 260, 0], "baba7": [178, 253, 3], "speler7_thuis": [172, 246, 3], "maatje7_thuis": [140, 254, 3], "baba7_thuis": [206, 256, 3], "stip_trommel7": [96, 260, 0], "stip_muurlicht7": [96, 260, 0],
	"stip_vloot7": [150, 249, 1], "stip_slingerkist7": [118, 240, 1], "stip_toren7": [96, 260, 1]}
static func _staan5() -> Dictionary:
	var uit := {}
	for n: String in STAAN5.merged(STAAN6).merged(STAAN7):
		var q: Array = STAAN5.get(n, STAAN6.get(n, STAAN7.get(n)))
		var s: float = q[1] - 160.0
		var t: float = (q[0] - 118.0) / 2.0
		uit[n] = [(s + t) / 2.0, (s - t) / 2.0, q[2]]
	return uit

func gegevens() -> Dictionary:
	return {
		"naam": "De kade", "gebied": "water", "geluid": "zee", "avond": true,
		"vloer": [[5, 6], [72, 6], [129, 63], [71, 120], [5, 54]],
		# Niemand staat lager dan rij 262: op een tablet ligt daar de balk met Stip en de tas, en zo blijft bovenin de toren te zien.
		"staan": {"speler": [66, 28, 3], "maatje": [48, 40, 0], "midden": [50, 53, 3], "paal": [48, 32, 0], "sloep": [70, 26, 1],
			"stip_sloep": [56, 18, 0], "poort": [24, 49, 1], "stip_poort": [27, 29, 3],
			# Nabil zit op zijn kruk: zijn voetpunt is dat van de kruk, en hij staat er net voor
			"nabil_kruk": [33, 75, 0, 0, 1], "stip_kruk": [41, 61, 3], "stip_plein": [27, 29, 3],
			# verhaal 2: Noera en Yara stappen hier aan wal, en Stip wijst de poort aan (het is dezelfde)
			"noera_kade": [20, 16, 0], "yara_kade": [29.5, 12.5, 0], "stip_heuvel": [27, 29, 3]}.merged(_staan5()),
		# hier staat nooit een ander dier tegelijk ("midden", "sloep", "paal"), of alleen Stip ("stip_poort", naast wie er op "poort" staat, en "stip_sloep",
		# waar ze de sloep aanwijst en niets bedekt): dichterbij mag
		"eigen_zit": ["stip_poort", "stip_sloep", "midden", "sloep", "paal", "nabil_kruk", "stip_kruk", "stip_plein", "noera_kade", "yara_kade", "stip_heuvel"] + STAAN5.keys() + STAAN6.keys() + STAAN7.keys(),
		"bij": {"noera_kade": [66, 28], "yara_kade": [66, 28]},      # wie met de zusjes praat blijft op de kade: ze staan vlak langs het water
		# De poort zelf is het grapje; de uitgang is er voor wie door de poort komt of gaat. In hoofdstukje 1 is hij dicht: de regie laat er dan geen pijl zien.
		# Achter de poort ligt in verhaal 1 het plein, en in verhaal 2 de heuvel: het spel kiest die van de twee die het hoofdstukje kent.
		"uitgangen": ["plein", "heuvel"].map(func(n: String) -> Dictionary: return {"id": n, "naar": n, "vlak": [58, 128, 50, 66], "loop": [7, 19], "richting": "deur"}),
		"grapjes": [
			{"id": "sloep", "ding": "sloep", "vlak": [206, 168, 64, 50], "geluid": "plonsje",
				"doet": [{"beeld": "sloep#schommelt0", "ms": 220}, {"beeld": "sloep#0", "ms": 90}, {"beeld": "sloep#schommelt1", "ms": 220}, {"deeltjes": "druppel"}, {"beeld": "sloep#0", "ms": 90},
					{"beeld": "sloep#schommelt0", "ms": 200}, {"beeld": "sloep#0", "ms": 90}, {"beeld": "sloep#schommelt1", "ms": 200}, {"beeld": "sloep#0", "ms": 100}]},
			# ze roept, vliegt een rondje over zee en landt weer
			{"id": "meeuw", "ding": "meeuw", "vlak": [151, 96, 44, 37], "geluid": "krijs",
				"doet": [{"beeld": "meeuw#roept", "ms": 620}, {"geluid": "vleugels"}, {"beeld": "meeuw#vliegt0", "schuif": [-10, -14], "ms": 170}, {"beeld": "meeuw#vliegt1", "schuif": [-14, -10], "ms": 170},
					{"beeld": "meeuw#vliegt0", "schuif": [-8, -4], "ms": 160}, {"beeld": "meeuw#vliegt_r0", "schuif": [10, -6], "ms": 160}, {"beeld": "meeuw#vliegt_r1", "schuif": [24, -2], "ms": 180}, {"beeld": "meeuw#vliegt_r0", "schuif": [26, 4], "ms": 180},
					{"beeld": "meeuw#vliegt_r1", "schuif": [16, 8], "ms": 170}, {"beeld": "meeuw#vliegt1", "schuif": [-20, 6], "ms": 180}, {"beeld": "meeuw#vliegt0", "schuif": [-24, 18], "ms": 220}, {"beeld": "meeuw#kijkt", "ms": 500}, {"beeld": "meeuw#0", "ms": 100}]},
			{"id": "paal", "ding": "paal", "vlak": [151, 138, 44, 64], "geluid": "klop", "doet": [{"schud": 1}, {"deeltjes": "stof"}]},
			# de krab klimt over de rand, loopt zijwaarts weg, knipt met zijn scharen, en gaat weer naar huis
			{"id": "krab", "ding": "krab", "vlak": [212, 248, 54, 52], "geluid": "klik",
				"doet": [{"beeld": "krab#staat", "schuif": [0, -10], "ms": 200}, {"beeld": "krab#loopt0", "schuif": [-16, 4], "ms": 180}, {"geluid": "plop"}, {"beeld": "krab#loopt1", "schuif": [-10, 14], "ms": 160},
					{"beeld": "krab#loopt0", "schuif": [-6, 3], "ms": 140}, {"beeld": "krab#loopt1", "schuif": [-6, 3], "ms": 140}, {"beeld": "krab#knipt0", "ms": 200}, {"geluid": "klik"}, {"beeld": "krab#knipt1", "ms": 160}, {"beeld": "krab#knipt0", "ms": 200},
					{"geluid": "klik"}, {"beeld": "krab#knipt1", "ms": 200}, {"beeld": "krab#loopt0", "schuif": [6, -3], "ms": 140}, {"beeld": "krab#loopt1", "schuif": [6, -3], "ms": 140}, {"beeld": "krab#loopt0", "schuif": [10, -14], "ms": 180},
					{"beeld": "krab#loopt1", "schuif": [16, -4], "ms": 180}, {"beeld": "krab#staat", "schuif": [0, 10], "ms": 160}, {"geluid": "plop"}, {"beeld": "krab#duikt", "ms": 700}, {"beeld": "krab#0", "ms": 100}]},
			{"id": "kruk", "ding": "pet", "vlak": [11, 224, 46, 56], "geluid": "klop", "doet": [{"hop": 6}, {"hop": 3}]},
			{"id": "stadsbord", "ding": "stadsbord", "vlak": [2, 140, 51, 60], "geluid": "klop", "doet": [{"schud": 1}, {"deeltjes": "stof"}]},
			# het bord dat het kind schilderde: te tikken zodra het er hangt. Het hangt voor de voet van de toren en boven het stadsbord: wat je ziet wint
			{"id": "krukbord", "ding": "krukbord", "vlak": [3, 104, 50, 46], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "poortbord", "ding": "poortbord", "vlak": [56, 76, 58, 46], "geluid": "klop", "doet": [{"schud": 1}, {"deeltjes": "stof"}]},
			# het vlak begint boven het beeld: het toneel schuift op een tablet omhoog tot het midden van het hoogste vlak, en dan blijft de top te zien
			{"id": "toren", "ding": "schildpad", "vlak": [2, -88, 48, 196], "geluid": "plop",
				"doet": [{"beeld": "schildpad#1", "ms": 260}, {"beeld": "schildpad#2", "ms": 130}, {"beeld": "schildpad#3", "ms": 1300}, {"beeld": "schildpad#2", "ms": 260}, {"beeld": "schildpad#0", "ms": 100}]},
			# in verhaal 2 zit hij een raam lager. Van deze twee is er altijd maar een
			{"id": "schildpad_lager", "ding": "schildpad_lager", "vlak": [2, -88, 48, 196], "geluid": "plop",
				"doet": [{"beeld": "schildpad_lager#6", "ms": 260}, {"beeld": "schildpad_lager#duikt", "ms": 130}, {"beeld": "schildpad_lager#leeg", "ms": 1300}, {"beeld": "schildpad_lager#duikt", "ms": 260}, {"beeld": "schildpad_lager#0", "ms": 100}]},
			# de nacht van verhaal 5: dit is er pas als het verhaal het neerzet
			{"id": "tafel5", "ding": "tafel5", "vlak": [146, 190, 110, 72], "geluid": "klop", "doet": [{"schud": 1}, {"deeltjes": "stof", "aantal": 2}]},
			{"id": "vlag5", "ding": "vlag5", "vlak": [144, 154, 56, 50], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "karretje5", "ding": "karretje5", "vlak": [100, 172, 44, 44], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "blad5", "ding": "blad5", "vlak": [178, 227, 54, 34], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "pakje5", "ding": "pakje5", "vlak": [194, 192, 40, 42], "geluid": "klik", "doet": [{"hop": 4}]},
			{"id": "pakjebord5", "ding": "pakjebord5", "vlak": [186, 226, 56, 38], "geluid": "klop", "doet": [{"schud": 1}]},
			# en die van verhaal 6
			# het vlak begint boven het beeld: het toneel schuift op een tablet omhoog tot het midden van het hoogste vlak, en dan blijft de hele plank te zien
			{"id": "plank6", "ding": "plank6", "vlak": [158, -20, 100, 100], "geluid": "plank_piept", "doet": [{"schud": 1}, {"schud": 1}]},
			{"id": "lijst6", "ding": "lijst6", "vlak": [60, 190, 76, 64], "geluid": "pen_krast", "doet": [{"schud": 1}]},
			{"id": "verfpot6_rood", "ding": "verfpot6_rood", "vlak": [106, 219, 32, 45], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "verfpot6_geel", "ding": "verfpot6_geel", "vlak": [144, 219, 32, 45], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "verfpot6_blauw", "ding": "verfpot6_blauw", "vlak": [182, 219, 32, 45], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "schelpenmand", "ding": "schelpenmand", "vlak": [56, 239.5, 42, 35], "geluid": "klik", "doet": [{"beeld": "schelpenmand#wip", "ms": 130}, {"beeld": "schelpenmand", "ms": 90}, {"beeld": "schelpenmand#wip", "ms": 130}, {"beeld": "schelpenmand", "ms": 100}]},
			# en die van de laatste nacht
			{"id": "toren7", "ding": "toren7", "vlak": [2, -88, 48, 196], "geluid": "plop", "doet": [{"beeld": "toren7#1", "ms": 620}, {"beeld": "toren7#2", "ms": 620}, {"beeld": "toren7#1", "ms": 620}, {"beeld": "toren7#2", "ms": 620}, {"beeld": "toren7#0", "ms": 200}]},
			{"id": "vloot7", "ding": "vloot7", "vlak": [177, 90, 90, 102], "geluid": "bootje_aan", "doet": [{"deeltjes": "druppel"}]},
			{"id": "muurlicht7", "ding": "muurlicht7", "vlak": [2, 138, 55, 62], "geluid": "klop", "doet": [{"beeld": "muurlicht7#0", "ms": 300}, {"beeld": "muurlicht7#1", "ms": 300}]},
			{"id": "trommel7", "ding": "trommel7", "vlak": [16, 192, 53, 78], "geluid": "druppel_trommel", "doet": [{"beeld": "trommel7#tok", "ms": 110}, {"beeld": "trommel7", "ms": 90}]},
			{"id": "slingerkist7", "ding": "slingerkist7", "vlak": [118, 164, 56, 44], "geluid": "slinger_ritselt", "doet": [{"beeld": "slingerkist7#1", "ms": 170}, {"beeld": "slingerkist7", "ms": 120}, {"beeld": "slingerkist7#1", "ms": 170}, {"beeld": "slingerkist7", "ms": 100}]},
			{"id": "toren5", "ding": "toren5", "vlak": [4, 22, 46, 82], "geluid": "lampion_wip", "doet": []},
			{"id": "zakken5", "ding": "zakken5", "vlak": [56, 192, 108, 56], "geluid": "meel_pof", "doet": [{"schud": 1}, {"deeltjes": "stof", "aantal": 3}]},
			{"id": "poort", "ding": "poort", "vlak": [58, 128, 50, 66], "geluid": "poort_dicht",
				"doet": [{"beeld": "poort#rammel", "ms": 90}, {"beeld": "poort#dicht", "ms": 90}, {"beeld": "poort#rammel", "ms": 90}, {"beeld": "poort#dicht", "ms": 200}, {"beeld": "poort#rammel", "ms": 90}, {"beeld": "poort#dicht", "ms": 100}]}],
		"verstop": [
			{"id": "bij_kruk", "x": 46, "z": 78, "y": 0, "achter": ""},
			{"id": "bij_paal", "x": 40, "z": 16, "y": 0, "achter": ""},
			{"id": "bij_kist", "x": 78, "z": 44, "y": 0, "achter": ""},
			{"id": "bij_bloemen", "x": 16, "z": 13, "y": 0, "achter": ""}],
	}

func bouw() -> void:
	maat(270, 360, Vector2i(118, 160))
	tint = Vector3(0.36, 0.43, 0.70)                          # 's nachts blauw en rustig
	# --- ver weg. Geen maan: het licht komt van de toren en de borden
	lucht(OCHTEND, EINDER + 2, {"avond": NACHT} if avond else {"zon": Vector2i(146, 36)})
	if avond: _sterren()
	else:
		wolk(226, 30, 38, 4)
		wolk(262, 44, 26, 9)
	verte("eigen/kust", EINDER, 14, {"nevel": 0.45, "nevelkleur": Color("#F3E3D6") if not avond else Color("#3A4680")})
	verte("eigen/zee_ver", NAAD, NAAD - EINDER)
	# --- het water en de kade
	grond("eigen/zee", NAAD - 10)
	water(overal(), {"soort": "eigen/zee", "diep": 10, "oever": ""})
	_kade()
	strooi(["blaadje_roze"], ovaal(12, 13, 10, 9), 7)
	if not avond: na_grond(_golven)
	na_grond(_paalschaduw)
	# --- de toren
	var t := voxel(TOREN.x, TOREN.y)
	zet("torenrots", t.x, t.y, {"ver": true})
	zet("toren", t.x, t.y, {"ver": true})
	zet("torenrots", t.x, t.y, {"ver": true, "p": {"voor": true}})
	var top := TOREN - Vector2i(0, Toren.LAMP.y)
	_los("torenlamp", top, {"uit": {"aan": false}, "aan": {"aan": true}}, {"ver": true})
	_los("schildpad", TOREN + Vector2i(Toren.RAAM.x, 3 - Toren.RAAM.y), _reeks(4), {"ver": true})
	_los("zwerm", top, _reeks(8), {"ver": true})
	_lus("schildpad", [0, 0, 0, 0, 0, 0, 1], 420)
	_lus("zwerm", range(8), 220)
	# --- de muur, de poort en de borden
	zet("poorthuis", 0, 0, {"los": false, "blok": false})
	zet("stadsmuur", 0, 33, {"los": false, "blok": false})
	zet("bloempol_roze", 1, 0, {"los": true, "blok": [1, 0, 8, 6], "d": 8})      # los: een bootje aan de kade ligt erachter
	_los("poort", o, {"dicht": {"stand": "dicht"}, "rammel": {"stand": "rammel"}, "kier": {"stand": "kier"}, "open": {"stand": "open"}}, {"ver": true})
	_los("poortbord", pixel(1, 5, 34), {"": {"breed": 24, "hoog": 10}, "licht": {"breed": 24, "hoog": 10, "licht": true}}, {"ver": true, "model": "bord"})
	_los("stadsbord", pixel(1, 36, 12), {"": {"breed": 22, "hoog": 15}, "licht": {"breed": 22, "hoog": 15, "licht": true}}, {"ver": true, "model": "bord"})
	# --- aan het water
	_los("sloep", SLOEP, _reeks(4).merged({"schommelt0": {"kantel": -2.6}, "schommelt1": {"kantel": 2.6}}), {"d": -10})
	_lus("sloep", range(4), 600)
	_los("paal", PAAL, {"": {}})
	var w := voxel(PAAL.x, PAAL.y)
	blok.append([roundi(w.x) - 2, roundi(w.y) - 2, roundi(w.x) + 3, roundi(w.y) + 3])
	_los("meeuw", PAAL - Vector2i(0, 64), {"0": {"doet": "rust"}, "knippert": {"doet": "knipper"}, "kijkt": {"doet": "kijk"}, "roept": {"doet": "roept"}, "glijdt": {"doet": "glijdt"},
		"vliegt0": {"doet": "vliegA"}, "vliegt1": {"doet": "vliegB"}, "vliegt_r0": {"doet": "vliegA", "kijkt": 0}, "vliegt_r1": {"doet": "vliegB", "kijkt": 0}}, {"d": 90})
	_lus("meeuw", [0, 0, 0, 0, 0, "knippert", 0, 0, 0, "kijkt", "kijkt", 0], 480)
	# --- op de kade
	w = voxel(KIST.x + 20, KIST.y - 14)
	zet("dichte_kist", w.x, w.y)
	w = voxel(KIST.x, KIST.y)
	ding("kist", "kist", w.x, w.y)
	_los("krab", KIST + Modellen.KRAB_IN, {"0": {"doet": "in"}, "duikt": {"doet": "laag"}, "staat": {"doet": "rust"}, "loopt0": {"doet": "loopA"}, "loopt1": {"doet": "loopB"},
		"knipt0": {"doet": "knipA"}, "knipt1": {"doet": "knipB"}}, {"d": 26})
	_lus("krab", [0, 0, 0, 0, 0, 0, 0, "duikt", 0, 0, 0, 0], 460)
	w = voxel(KRUK.x, KRUK.y)
	ding("kruk", "kruk", w.x, w.y)
	_los("pet", KRUK - Vector2i(-1, 23), {"": {}}, {"d": 30})
	# --- wat er later pas is: tot dan staat er niets. Met zet_beeld("krukbord", "krukbord") verschijnt het
	beeldje("niets", "niets")
	_straks("krukbord", pixel(1, 35, 34), {"": {}, "licht": {"licht": true}})
	_straks("heuveldeur", HEUVEL, _reeks(3), true)
	_straks("schildpad_lager", TOREN + Vector2i(Toren.RAAM_LAGER.x, -Toren.RAAM_LAGER.y), {"0": {}, "6": {"doet": "knipper"}, "duikt": {"doet": "duikt"}, "leeg": {"doet": "leeg"}}, true)
	for i in range(1, 6): verschoven("schildpad_lager#%d" % i, "schildpad_lager#0", Vector2i.ZERO)      # met lus erbij knippert hij af en toe
	_straks("bankje", BANKJE, {"": {}})
	dingen[-1]["d"] = -10                                     # Nabil en Stip staan er vlak voor
	_nacht5()
	_nacht6()
	_nacht7()
	vooraan("tak", 0, 360)

## De lucht erboven: overdag een paar wolkjes, 's nachts sterren.
func bouw_boven() -> void:
	maat(270, BOVEN)
	lucht(HOGER + [OCHTEND[0]], BOVEN, {"avond": HOGER_NACHT + [NACHT[0]]})
	if avond: _strooi_sterren(100, BOVEN)
	else:
		wolk(92, BOVEN - 24, 44, 5)
		wolk(214, BOVEN - 52, 30, 12)
		wolk(30, BOVEN - 78, 34, 3)

# ------------------------------------------------------------------ dingen neerzetten

static func _reeks(n: int) -> Dictionary:
	var uit := {}
	for i in n: uit[str(i)] = {"beeld": i}
	return uit

## Een los ding op pixel `px`, met al zijn beeldjes: {naam: instellingen}; het eerste staat er. De platen heten "<id>#<naam>", of "<id>" zonder naam.
func _los(id_: String, px: Vector2i, beelden: Dictionary, op := {}) -> void:
	var namen: Array = beelden.keys().map(func(n: String) -> String: return id_ if n == "" else id_ + "#" + n)
	for i in namen.size(): beeldje(namen[i], op.get("model", id_), beelden.values()[i])
	var w := voxel(px.x, px.y)
	dingen.append({"id": id_, "plaat": namen[0], "x": w.x, "z": w.y, "y": 0, "d": op.get("d", 0), "ver": op.get("ver", false), "beeld": [namen[0]], "ms": 200, "lus": false})

## Een ding dat er nog niet is: zijn plek staat klaar, en het verhaal zet het neer.
func _straks(id_: String, px: Vector2i, beelden: Dictionary, ver := false) -> void:
	_los(id_, px, beelden, {"ver": ver})
	dingen[-1].merge({"plaat": "niets", "beeld": ["niets"]}, true)

## De nacht van verhaal 5 (nacht5.gd en stadgoud.gd), in een eigen vel: dingen5. Tot het verhaal het zegt is er niets te zien.
const VIJF := ["tafel5", "vlag5", "lijn5", "lampion5", "schijnsel5", "blad5", "karretje5", "pakje5", "pakjebord5", "verfpot5", "wielamp5", "toren5", "zeemuur5", "stadgoud", "letterlicht/", "dana5", "zakken5"]
func _nacht5() -> void:
	later5 = VIJF
	for n: String in VIJF: zelf_nacht[n] = null
	var N := Nacht5
	var ver := func(d: float) -> void:                        # plat tegen de achtergrond, of op zijn eigen diepte
		dingen[-1]["d"] = d
	_straks("schijnsel5", Vector2i(166, 236), {"": {}}, true)
	_straks("zeemuur5", pixel(0, 0), {"": {}, "glim0": {"glim": 0}, "glim1": {"glim": 1}, "glim2": {"glim": 2}, "glim3": {"glim": 3}, "glim4": {"glim": 4}, "glim5": {"glim": 5}}, true)
	_straks("toren5", TOREN, {"": {}, "1": {"ramen": 1}, "2": {"ramen": 2}, "3": {"ramen": 3}, "4": {"ramen": 4}, "5": {"ramen": 5}, "laag": {"laag": true}}, true)
	_straks("lijn5", Vector2i(0, 0), {"": {}})
	ver.call(60.0)
	for i in N.LAMPIONNEN.size():
		var q: Array = N.LAMPIONNEN[i]
		_los("lampion5_%d" % i, Vector2i(q[0], q[1]), {"": {"kleur": q[2]}, "uit": {"kleur": q[2], "uit": true}}, {"model": "lampion5", "d": 140})
		dingen[-1].merge({"plaat": "niets", "beeld": ["niets"]}, true)
	_straks("karretje5", Vector2i(126, 212), {"": {}})
	_straks("tafel5", pixel(N.TAFEL.x, N.TAFEL.y), {"": {}, "leeg": {"leeg": true}})
	_straks("vlag5", N.VLAG.position, {"": {}, "licht": {"licht": true}})
	ver.call(94.0)
	_straks("blad5", Vector2i(N.BLAD.get_center().x, N.BLAD.end.y), {"": {}, "licht": {"kant": "licht"}, "kopjes": {"kant": "kopjes"}})
	_straks("pakje5", N.PAKJE, {"": {}, "open": {"stand": "open"}})
	ver.call(26.0)
	_straks("pakjebord5", Vector2i(N.PAKJEHOUT.get_center().x, N.PAKJEHOUT.end.y + 4), {"": {}, "licht": {"licht": true}})
	ver.call(6.0)
	for k: String in ["rood", "geel", "blauw"]:
		_los("verfpot5_" + k, Vector2i({"rood": 98, "geel": 135, "blauw": 172}[k], 262), {"": {"kleur": k}}, {"model": "verfpot5"})
		dingen[-1].merge({"plaat": "niets", "beeld": ["niets"]}, true)
	for w: String in ["rana", "nabil"]:
		_los("wielamp5_" + w, {"rana": Vector2i(166, 264), "nabil": Vector2i(16, 250)}[w], {"": {}, "uit": {"aan": false}}, {"model": "wielamp5"})
		dingen[-1].merge({"plaat": "niets", "beeld": ["niets"]}, true)
	_straks("zakken5", Vector2i(110, 246), {"": {}, "slaapt0": {"stand": "slaapt0"}, "slaapt1": {"stand": "slaapt1"}})
	for i in 6: for q: Array in [["bal", 1.0], ["pak", 1.0], ["ver", 0.67]]: beeldje("dana5#%s%d" % [q[0], i], "dana5", {"beeld": i, "mee": "bal" if q[0] == "bal" else "pak", "maat": q[1]})
	for l: String in N.MINI: for i in 3: beeldje("letterlicht/%s#%d" % [l, i], "letterlicht", {"wie": l, "beeld": i})
	for n: String in ["nacht", "goud"]: beeldje("stadgoud#" + n, "stadgoud", {"goud": n == "goud"})

## De nacht van verhaal 6 (nacht6.gd), in dingen6.
const ZES := ["masten6", "plank6", "plankglans6", "lijst6", "schelpenmand", "verfpot6_", "letterlicht6/"]
func _nacht6() -> void:
	later6 = ZES
	for n: String in ZES: zelf_nacht[n] = null
	var N := Nacht6
	_straks("plankglans6", N.PLANK.get_center(), {"rood": {"kleur": "rood"}, "geel": {"kleur": "geel"}, "blauw": {"kleur": "blauw"}}, true)
	_straks("masten6", Vector2i(0, 0), {"": {}})
	dingen[-1]["d"] = 60                                      # over het water dat beweegt, en achter de meeuw
	_straks("plank6", Vector2i(N.PLANK.get_center().x, N.PLANK.end.y), {"": {}, "licht": {"licht": true}, "zak1": {"zak": 8}, "zak2": {"zak": 20}, "zak3": {"zak": 34}})
	dingen[-1]["d"] = -10
	for k: String in ["rood", "geel", "blauw"]:
		_los("verfpot6_" + k, Vector2i({"rood": 122, "geel": 160, "blauw": 198}[k], 262), {"": {"kleur": k}}, {"model": "verfpot5"})
		dingen[-1].merge({"plaat": "niets", "beeld": ["niets"]}, true)
	_straks("lijst6", N.LIJSTVOET, {"": {}, "licht": {"licht": true}})
	_straks("schelpenmand", N.MAND, {"": {}, "wip": {"wip": 1}})
	for l: String in N.MINI: for i in 3: beeldje("letterlicht6/%s#%d" % [l, i], "letterlicht6", {"wie": l, "beeld": i})

## De laatste nacht, die van verhaal 7 (nacht7.gd), in dingen7.
const ZEVEN := ["slingers7", "lampion7_", "vlootje7/", "vloot7", "muurlicht7", "toren7", "trommel7", "slingerkist7", "dansmuur7", "danslicht7", "dansvloer7", "dansslinger7"]
func _nacht7() -> void:
	later7 = ZEVEN
	for n: String in ZEVEN: if not n.begins_with("dans") and n != "vlootje7/": zelf_nacht[n] = null      # die tekent het spel zelf, en altijd zoals ze zijn
	var N := Nacht7
	_straks("toren7", TOREN, _reeks(3), true)
	dingen[-1]["ms"] = 700
	_straks("muurlicht7", Vector2i(0, 0), {"stil": {}, "0": {"beeld": 0}, "1": {"beeld": 1}}, true)
	dingen[-1]["ms"] = 460                                    # op de maat van het feest
	_straks("vloot7", Vector2i(140, 88), {"": {"waar": N.vloot()}}, true)
	_straks("slingerkist7", N.KIST, {"": {}, "1": {"beeld": 1}})
	_straks("trommel7", N.TROMMEL, {"": {}, "tok": {"stand": "tok"}})
	_straks("slingers7", Vector2i(0, 0), {"": {}})
	dingen[-1]["d"] = 60
	for i in N.LAMPIONNEN.size():
		var q: Array = N.LAMPIONNEN[i]
		_los("lampion7_%d" % i, Vector2i(q[0], q[1]), {"": {"kleur": q[2], "lang": q[3] == 1}}, {"model": "lampion7", "d": 140})
		dingen[-1].merge({"plaat": "niets", "beeld": ["niets"]}, true)
	for l: String in N.ALFABET: beeldje("vlootje7/" + l, "vlootje7", {"wie": l})
	for n: String in ["dansmuur7", "danslicht7", "dansvloer7", "dansslinger7"]: beeldje(n, n)

## Wat er later bij kwam mag aan de rest geen beeldpunt veranderen. Een vel heeft hoogstens 256 kleuren, en het vel van hoofdstukje 1 zat al vol: daarom krijgen eerst
## de oude platen hun kleuren, precies zoals toen, en nemen de nieuwe daaruit wat er het meest op lijkt.
func naar_voren(vloer: Array, avond_ = null) -> void:
	super(vloer, avond_)
	var vijf := {}                                          # dat komt in een eigen vel, met zijn eigen kleuren
	for n: String in platen.keys(): if (VIJF + ZES + ZEVEN).any(func(q: String) -> bool: return n.begins_with(q)):
		vijf[n] = platen[n]
		platen.erase(n)
	var later := {}
	for n: String in LATER:
		later[n] = platen[n]
		platen.erase(n)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], "user://kade.png")
	var vel := Image.new()
	vel.load_png_from_buffer(FileAccess.get_file_as_bytes("user://kade.png"))
	vel.convert(Image.FORMAT_RGBA8)
	var palet := {}
	for c in vel.get_data().to_int32_array(): palet[c] = true
	var geen_lamp := palet.duplicate()                       # het bankje heeft een gele plank, en die mag in de nacht niet branden
	for c: int in palet: if Dak._is_lamp(Color8(c & 255, c >> 8 & 255, c >> 16 & 255)): geen_lamp.erase(c)
	for n: String in platen: platen[n] = Art.Plaat.new(vel.get_region(Rect2i(at[1][n].x, at[1][n].y, at[1][n].b, at[1][n].h)), platen[n].dx, platen[n].dy)
	for n: String in later:
		var img: Image = later[n].img.duplicate()
		img.convert(Image.FORMAT_RGBA8)
		_dicht.clear()
		for y in img.get_height(): for x in img.get_width(): if img.get_pixel(x, y).a > 0.0 and img.get_pixel(x, y).to_rgba32() != Modellen.GRONDSCHADUW.to_rgba32(): img.set_pixel(x, y, _dichtst(img.get_pixel(x, y), geen_lamp if n == "bankje" else palet))
		platen[n] = Art.Plaat.new(img, later[n].dx, later[n].dy)
	platen.merge(vijf)

var _dicht := {}
func _dichtst(k: Color, palet: Dictionary) -> Color:
	var sl := k.to_abgr32()
	if palet.has(sl if sl < 0x80000000 else sl - 0x100000000): return k
	if not _dicht.has(sl):
		var beste := INF
		for c: int in palet:
			var p := Color8(c & 255, c >> 8 & 255, c >> 16 & 255, c >> 24 & 255)
			var af := Vector4(k.r - p.r, k.g - p.g, k.b - p.b, (k.a - p.a) * 2.0).length()
			if af < beste:
				beste = af
				_dicht[sl] = p
	return _dicht[sl]

## Laat een ding uit zichzelf bewegen: de beeldjes `rij` om de beurt.
func _lus(id_: String, rij: Array, ms: int) -> void:
	for d in dingen:
		if d.id == id_: d.merge({"beeld": rij.map(func(k: Variant) -> String: return "%s#%s" % [id_, k]), "ms": ms, "lus": true}, true)

# ------------------------------------------------------------------ lucht, water en grond

## Nog wat sterren erbij, tot vlak boven de einder.
func _sterren() -> void: _strooi_sterren(70, EINDER - 8)

func _strooi_sterren(hoeveel: int, tot: int) -> void:
	for i in hoeveel:
		var p := Vector2i(Ruis.heel(i, 1, 21) % b, Ruis.heel(i, 2, 21) % tot)
		punt(p.x, p.y, Color("#FFF6D8"), [0.85, 0.5, 0.35][i % 3])
		if i % 14 == 0: for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: punt(p.x + d.x, p.y + d.y, Color("#FFF6D8"), 0.45)

## De kade ligt 10 pixels boven het water: maak het daar weer dicht en leg er stenen op. Vlak langs de kant is het water lichter.
func _kade() -> void:
	var deksteen := _stof("eigen/deksteen")
	var licht_pad := _stof("eigen/pad")
	var plaveisel := _stof("eigen/plaveisel")
	_elke(vak(0, 0, 400, 400), 14.0, func(i: int, a: float, x: int, z: int) -> void:
		if a < 0.0:
			_hg[i] = 0
			_oev[i] = 0
			_mt[i] = deksteen if z < Textuur.PAD.x else (licht_pad if z < Textuur.PAD.y else plaveisel)
		elif x >= 0: _oev[i] = clampi(int(a * 4.0) + 1, 1, 56))

## Golfjes op zee: ver weg korte streepjes, dichtbij boogjes. Een los ding van vier beeldjes, met alleen wat er beweegt.
func _golven() -> void:
	var bezet := Water._bezet(self)
	var bij: Array = [{}, {}, {}, {}]
	for y in range(EINDER + 2, h):
		var ver := y < NAAD
		var r := floori(y / 11.0)
		for x in b:
			if bezet[y * b + x] or not _laag[y * b + x] in [VERTE, WATER]: continue
			if not ver and Ruis.punt(floori((x + Ruis.heel(r, 4, 76) % 34) / 34.0), r, 9) < 0.36: continue      # niet elk boogje: dan blijft de zee rustig
			for k in 4:
				var g: int = Zee._golf(Vector2i(x, NAAD - 1 - y), 1.0 - (y - EINDER) / float(NAAD - EINDER) * 0.7, 53, k) if ver else Water._golfje(Vector2i(x, y), 6, k, 4)
				if g == 1 or g == 2 and ver: bij[k][Vector2i(x, y)] = Palet.ZEE[0]
	Water.los_ding(self, "zee_beweegt", bij, 520)

## De meerpaal is plat getekend en maakt dus zelf geen schaduw: een smalle streep naar links, met aan het eind die van de meeuw.
func _paalschaduw() -> void:
	for i in 74:
		var half := 3.0 if i < 60 else 7.0 * sqrt(maxf(0.0, 1.0 - pow((i - 66.0) / 8.0, 2.0)))
		for r in range(-roundi(half), roundi(half) + 1):
			var q := (PAAL.y - 1 + roundi(i * 0.22 + r * 0.5)) * b + PAAL.x + 2 - i
			if _laag[q] == GROND: _kl[q] = Art._donker(_kl[q], SCHADUW)
