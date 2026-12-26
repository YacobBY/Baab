# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Het tuinhuis, overdag en 's nachts: kloppen de punten in tuinhuis.json met het beeld, past iedereen erop, is elk bord te lezen, en staat er nergens een woord dat we niet bedoelen?
const DINGEN := ["klimop", "punt", "dana", "huis", "rook", "deurtje", "luiken", "huisbord", "noerabord", "yarabord", "bankje", "bankjebord", "lantaarn", "lantaarnbord", "muurtje", "kleintje", "wegwijzer", "wegwijzerbord",
	"brievenbus", "brievenbusbord", "karretje", "toeter", "leitje", "koffer", "cadeau", "kring", "verfpot_1", "verfpot_2", "verfpot_3", "toren", "zwerm", "trapdeur", "stad", "plas", "yasmin"]
const BEELDJES := ["plas#0", "plas#1", "plas#2", "yasmin#zwemt0", "yasmin#zwemt1", "yasmin#trappelt0", "yasmin#trappelt1", "yasmin#slaapt", "yasmin#duikt", "yasmin#jojos", "yasmin#jojo", "klimop#dicht", "klimop#ritselt", "klimop#valt0", "klimop#valt1", "klimop#valt2", "punt#0", "dana#0", "dana#5", "dana#weg", "dana#kop", "dana#half", "dana#hangt", "dana#plons", "huis#0", "huis#nat", "rook", "rook#0", "rook#3", "deurtje#dicht", "deurtje#open", "luiken#dicht",
	"luiken#open", "huisbord", "huisbord#licht", "noerabord", "noerabord#licht", "yarabord", "yarabord#licht", "bankje", "bankjebord", "bankjebord#licht", "lantaarn#uit", "lantaarn#aan", "lantaarn#aan0", "lantaarn#aan3",
	"lantaarnbord", "lantaarnbord#licht", "kleintje#0", "kleintje#1", "kleintje#krul0", "kleintje#krul1", "wegwijzer#0", "wegwijzer#wiebel0", "wegwijzer#wiebel1", "wegwijzerbord", "wegwijzerbord#licht", "brievenbus#dicht",
	"brievenbus#klap", "brievenbus#open", "brievenbusbord", "brievenbusbord#licht", "karretje", "toeter#0", "toeter#stoot0", "toeter#stoot1", "leitje", "koffer", "cadeau#pakje", "cadeau#open", "kring#leeg", "kring#vuur0",
	"kring#vuur3", "kring#as", "verfpot_1", "verfpot_2", "verfpot_3", "toren#schildpad", "toren#duikt", "toren#0", "toren#luikje", "trapdeur", "trapdeur#0"]
const STRAKS := ["dana", "plas", "yasmin", "rook", "bankje", "bankjebord", "lantaarn", "lantaarnbord", "kleintje", "karretje", "toeter", "leitje", "koffer", "cadeau", "kring", "verfpot_1", "verfpot_2", "verfpot_3", "trapdeur"]      ## die zijn er pas als het verhaal ze neerzet
const STAAN := ["speler", "maatje", "tuin", "noera_huis", "yara_huis", "noera_bankje", "yara_bankje", "rana_bankje", "noera_deur", "yara_deur", "rana_deur", "rana_tuin", "tuinman_huis", "tuinman_deur", "nabil",
	"nabil_huis", "baba", "baba_bankje", "speler_bankje", "maatje_bankje", "speler_kring", "maatje_kring", "speler_brievenbus", "maatje_brievenbus", "stip_punt", "stip_dana", "stip_huis", "stip_paal", "stip_lantaarn", "stip_bankje",
	"stip_verfpotten", "stip_tuin"]
const OP_HET_BANKJE := ["noera_bankje", "yara_bankje", "rana_bankje", "baba_bankje", "speler_bankje", "maatje_bankje"]
const LETTERS := ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa"]
const BOOT := {"jaa": 0, "taa": 1, "daal": 2, "waaw": 3, "noen": 4, "raa": 5, "alif": 6, "baa": 7}      ## welke letter op welke ligplaats
const NIEUW := ["jaa", "taa", "daal", "waaw"]
## Van binnen is een bord minstens zo groot (docs/VERHAAL-2.md, "Hoe groot"): kleiner, en de krul is een veegje.
const BORDEN := {"noera": [34, 32, "noeraa"], "lantaarn": [30, 32, "noer"], "bankje": [37, 22, "banaat"], "brievenbus": [34, 24, "baried"], "yara": [24, 19, "jaaraa"], "huis": [22, 18, "daar"], "wegwijzer": [18, 19, "jad"], "leitje": [20, 18, "raa"]}
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]
const HOOG := 3000                     ## z van de letters op een bord

var huis: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/tuinhuis/tuinhuis.json"))

static func _v(p: Array) -> Vector2: return Vector2(p[0], p[1])
static func _vak(p: Array) -> Rect2: return Rect2(p[0], p[1], p[2], p[3])
static func _om(q: Dictionary) -> Rect2: return Rect2(_v(q["midden"]) - Vector2(q["breed"], q["hoog"]) / 2.0, Vector2(q["breed"], q["hoog"]))

static var _kas := {}
func _beeld(naam: String) -> Image:
	if not _kas.has(naam):
		var q := Platen.ding("tuinhuis", naam)
		_kas[naam] = q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))
	return _kas[naam]

func _ding(id: String) -> Dictionary: return Platen.plek("tuinhuis")["dingen"].filter(func(d: Dictionary) -> bool: return d["id"] == id)[0]

## Waar de linkerbovenhoek van een beeldje van dit ding op de plek ligt.
func _hoek(id: String, naam: String) -> Vector2:
	var d := _ding(id)
	return Platen.op_plek(Platen.plek("tuinhuis"), d["x"], d["z"], d["y"]) + Platen.ding("tuinhuis", naam).schuif

func _pixel(id: String, naam: String, p: Vector2) -> Color:
	var img := _beeld(naam)
	var q := Vector2i((p - _hoek(id, naam)).floor())
	return img.get_pixelv(q) if Rect2i(Vector2i.ZERO, img.get_size()).has_point(q) else Color(0, 0, 0, 0)

func _dekt(id: String, naam: String, p: Vector2) -> bool: return _pixel(id, naam, p).a > 0.6

## Welk deel van dit vak (kunstpixels) dit dier bedekt.
func _ervoor(d: Node2D, vak: Rect2) -> float:
	var img: Image = (d.lijf().texture as AtlasTexture).atlas.get_image().get_region(Rect2i((d.lijf().texture as AtlasTexture).region))
	var hoek: Vector2 = d.vlak().position
	var n := 0
	for y in range(int(vak.position.y), int(vak.end.y)):
		for x in range(int(vak.position.x), int(vak.end.x)):
			var q := Vector2i((Vector2(x, y) - hoek).floor())
			if Rect2i(Vector2i.ZERO, img.get_size()).has_point(q) and img.get_pixelv(q).a > 0.5: n += 1
	return n / vak.get_area()

func _wereld(maat := MATEN[0], gegevens := {}) -> Scherm:
	var h := await hoofd(maat)
	Staat.begin_van(8)
	var w := await h.ga("wereld", {"plek": "tuinhuis", "speler": "konijn", "maatje": Stipje.PLAAT}.merged(gegevens, true))
	var p := Paneel.new()                                    # zo hoog is de balk met Stip en de tas, met twee rijen
	w.hang_op(p)
	p.leg()
	w.zet_vrij(maat.y - p.nodig(maat.x))
	await beelden(3)
	return w

## Zoals het erbij staat vanaf hoofdstukje 9: geen klimop meer, en alles wat er later bij kwam. `nacht`: ook wat er in de laatste nacht hangt.
func _open(w: Scherm, nacht := false) -> void:
	for id: String in ["klimop", "punt"]: w.zet_beeld(id, "")
	for q: Array in [["bankje", "bankje"], ["karretje", "karretje"], ["toeter", "toeter#0"], ["leitje", "leitje"], ["kleintje", "kleintje#0"], ["koffer", "koffer"], ["plas", "plas#0"], ["yasmin", "yasmin#zwemt0"]]: w.zet_beeld(q[0], q[1])
	if nacht: for q: Array in [["lantaarn", "lantaarn#uit"], ["lantaarnbord", "lantaarnbord"], ["bankjebord", "bankjebord"], ["kring", "kring#leeg"]]: w.zet_beeld(q[0], q[1])

func test_alles_is_er() -> void:
	var p := Platen.plek("tuinhuis")
	for id: String in DINGEN: waar(p["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == id), "ding " + id)
	for n: String in BEELDJES: waar(Platen.heeft_ding("tuinhuis", n), "beeldje " + n)
	for l: String in LETTERS: for k in 3: waar(Platen.heeft_ding("tuinhuis", "letterlicht/%s#%d" % [l, k]), "letterlicht %s#%d" % [l, k])
	for s: String in STAAN: waar(p["staan"].has(s), "staplek " + s)
	waar(Platen.beeld("tuinhuis", "avond") != null and Platen.beeld("tuinhuis", "boven") != null and Platen.beeld("tuinhuis", "boven_avond") != null, "de nacht, en de lucht erboven")
	gelijk(p["uitgangen"].map(func(u: Dictionary) -> String: return u["naar"]), ["tuin"], "uitgangen")
	waar(_beeld("huis#nat").get_size() == _beeld("huis#0").get_size() and _beeld("huis#nat").get_data() != _beeld("huis#0").get_data(), "het natte huis is hetzelfde huis")
	for id: String in STRAKS: gelijk(_ding(id)["plaat"], "niets", id + " is er nog niet")
	for k: String in ["toren", "borden", "dana", "eend", "ramen", "deurtje", "muurtje", "lucht", "lucht_lijn", "boot", "stad", "zon", "zoom", "zwaai"]: waar(huis.has(k), "tuinhuis.json: " + k)
	for k: String in ["huis", "deurtje", "ramen", "paal", "lantaarn", "bankje", "zee"]: waar(huis["zoom"].has(k), "zoom." + k)

## De hele plek, dag en nacht samen: hoogstens 150 kB.
func test_niet_te_zwaar() -> void:
	var som := 0
	for f: String in DirAccess.get_files_at("res://plekken/tuinhuis"):
		if f.get_extension() in ["png", "json"]: som += FileAccess.get_file_as_bytes("res://plekken/tuinhuis/" + f).size()
	waar(som < 150 * 1024, "%d kB" % (som / 1024))

## Alles waar je op tikt is groot genoeg voor een vinger, en ligt niet over iets anders heen: met de klimop, zonder, en in de laatste nacht.
func test_tikvlakken() -> void:
	for maat in MATEN:
		for stand: String in ["klimop", "dag", "nacht"]:
			var w := await _wereld(maat, {"speler": "", "maatje": "", "avond": stand == "nacht"})
			if stand == "klimop":
				for id: String in ["wegwijzer", "wegwijzerbord", "brievenbus", "brievenbusbord"]: w.zet_beeld(id, "")
				w.gegevens["tikbaar"] = ["punt"]
			else: _open(w, stand == "nacht")
			w.zet_beeld("dana", "dana#weg")
			w._zak_rand.z = -INF
			await beelden(3)
			var v: Dictionary = w.vlakken()
			var moet: Array = {"klimop": ["klimop", "punt", "toren", "dana"], "dag": ["dana", "huis", "deurtje", "luiken", "huisbord", "noerabord", "yarabord", "wegwijzer", "brievenbus", "bankje", "toeter", "toren", "kleintje", "plas", "yasmin"],
				"nacht": ["dana", "huis", "deurtje", "luiken", "huisbord", "noerabord", "yarabord", "bankjebord", "lantaarn", "wegwijzer", "brievenbus", "bankje", "toeter", "toren", "kleintje"]}[stand]
			for id: String in moet: waar(v.has("ding:" + id), "%s is aan te tikken (%s, %s)" % [id, stand, maat])
			for a: String in v:
				if stand == "klimop" and not a.trim_prefix("ding:") in moet and a != "uitgang:tuin": continue      # wat eronder zit vangt geen tik: de klimop ligt erover
				waar(v[a].size.x >= 47.5 and v[a].size.y >= 47.5, "%s is groot genoeg (%s, %s): %s" % [a, stand, maat, v[a].size])
				for b: String in v:
					if a >= b or stand == "klimop" and not b.trim_prefix("ding:") in moet and b != "uitgang:tuin": continue
					if "ding:punt" in [a, b] or "ding:huis" in [a, b]: continue      # de punt steekt boven de klimop uit, en wint; en op het huis zit van alles
					if [a, b].all(func(q: String) -> bool: return q in ["ding:yasmin", "ding:plas", "ding:bankje"]): continue      # Yasmin zwemt in de plas, voor het bankje: wat je onder je vinger ziet wint
					waar(not v[a].grow(-0.5).intersects(v[b]), "%s en %s liggen niet over elkaar (%s, %s): %s en %s" % [a, b, stand, maat, v[a], v[b]])
			ruim_op()

## Een tik op het huis is voor wat er onder je vinger zit: een bord, het deurtje, een luik, en waar niets zit voor het huis zelf. Wacht het verhaal op het huis, dan gloeit dat.
func test_op_het_huis_tikken() -> void:
	for maat: Vector2i in [MATEN[0], MATEN[2]]:
		var w := await _wereld(maat, {"speler": "", "maatje": ""})
		_open(w, true)
		await beelden(2)
		for id: String in ["huis", "noera", "yara", "bankje"]: gelijk(w._wat(w.op_scherm(_v(huis["borden"][id]["midden"]))), "ding:%sbord" % id, "een tik op het bord %s" % id)
		for q: Array in [[Vector2(64, 270), "deurtje"], [Vector2(139, 268), "luiken"], [Vector2(222, 268), "luiken"], [Vector2(102, 200), "lantaarn"], [Vector2(184, 190), "huis"], [Vector2(100, 262), "huis"], [Vector2(170, 206), "huis"], [Vector2(182, 298), "bankje"], [Vector2(166, 307), "yasmin"], [Vector2(196, 317), "plas"]]:
			gelijk(w._wat(w.op_scherm(q[0])), "ding:" + q[1], "een tik op %s" % [q[0]])
		w.gegevens["tikbaar"] = ["huis"]
		w.gloei(["huis"])
		w._gloei(0.1)
		waar(w.ding("huis")["s"].self_modulate != Color.WHITE and w.ding("huis")["s"].texture.get_width() > 180, "het hele huis gloeit")
		ruim_op()

## Zolang de klimop er hangt vangt hij elke tik op wat eronder zit, en een tik op de punt is voor de punt.
func test_de_klimop_ligt_overal_overheen() -> void:
	var w := await _wereld(MATEN[0], {"speler": "", "maatje": ""})
	w.gegevens["tikbaar"] = ["punt"]
	await beelden(2)
	var v: Dictionary = w.vlakken()
	for id: String in ["huis", "huisbord", "noerabord", "yarabord", "deurtje", "luiken", "wegwijzer", "brievenbus"]: gelijk(w._wat(v["ding:" + id].get_center()), "ding:klimop", "een tik op %s" % id)
	for q: Vector2 in [Vector2(185, 154), Vector2(182, 162), Vector2(189, 166)]: gelijk(w._wat(w.op_scherm(q)), "ding:punt", "een tik op de punt")
	# en je ziet er niets van wat eronder zit: geen bord, geen raam, geen schoorsteen; alleen de nok
	for q: Array in [["huis", "huis#0"], ["huisbord", "huisbord"], ["noerabord", "noerabord"], ["yarabord", "yarabord"], ["deurtje", "deurtje#dicht"], ["luiken", "luiken#dicht"], ["muurtje", "muurtje"], ["paal", "paal"],
			["wegwijzer", "wegwijzer#0"], ["wegwijzerbord", "wegwijzerbord"], ["brievenbus", "brievenbus#dicht"], ["brievenbusbord", "brievenbusbord"]]:
		var img := _beeld(q[1])
		var hoek := _hoek(q[0], q[1])
		var bloot := 0
		for y in img.get_height(): for x in img.get_width():
			var p := hoek + Vector2(x + 0.5, y + 0.5)
			if img.get_pixel(x, y).a > 0.6 and p.x > 0.0 and p.x < 270.0 and not _dekt("klimop", "klimop#dicht", p) and not _dekt("punt", "punt#0", p): bloot += 1
		waar(bloot <= 60, "van %s zie je niets onder de klimop: %d beeldpunten" % [q[0], bloot])
	# na de val is het er allemaal wel
	for n: String in ["klimop#valt1", "klimop#valt2"]: waar(not _dekt("klimop", n, _v(huis["borden"]["huis"]["midden"])), "%s hangt niet meer voor het bord" % n)
	ruim_op()

## Een plaats op de streek van Daal, van zijn begin (0) tot zijn eind (1), als hij in dit vak ligt. In kunstpixels van de plek.
func _daal_in(vak: Rect2, deel: float) -> Vector2:
	var lijn := Schrijver.romp("daal_los")[0]
	var doos := Schrijver.kader(Schrijver.romp("daal_los")).grow(LetterFiguur.DIK)
	return vak.position + (lijn[int(deel * (lijn.size() - 1))] - doos.position) / doos.size * vak.size

## Hoeveel van de hele letter, zo dik als hij in het spel is, ligt er in dit vak op iets dekkends? `los`: beeldpunten die ervan los hangen (druppels) tellen niet.
func _dekt_daal(id: String, naam: String, vak: Rect2) -> float:
	var lijn: Array = range(61).map(func(i: int) -> Vector2: return _daal_in(vak, i / 60.0))
	var dik := LetterFiguur.DIK * vak.size.y / Schrijver.kader(Schrijver.romp("daal_los")).grow(LetterFiguur.DIK).size.y
	var n := 0
	var raak := 0
	for y in range(int(vak.position.y), int(vak.end.y) + 1): for x in range(int(vak.position.x), int(vak.end.x) + 1):
		var p := Vector2(x + 0.5, y + 0.5)
		if not lijn.any(func(q: Vector2) -> bool: return q.distance_to(p) < dik): continue
		n += 1
		if _dekt(id, naam, p): raak += 1
	return float(raak) / n

## Dana is de letter Daal: hij ligt voor minstens 90 procent op haar, en steekt er zelf aan alle kanten uit: haar snuit, haar vinnen en haar staart. Anders is ze een balk met een oog.
func test_dana_is_daal() -> void:
	var vak := _vak(huis["dana"]["vak"])
	var deel := _dekt_daal("dana", "dana#hangt", vak)
	waar(deel >= 0.9, "de letter ligt op Dana: %.0f procent" % (deel * 100.0))
	var f := LetterFiguur.maak("daal", 66.0)
	waar(absf(vak.size.aspect() - f.vlak().size.aspect()) < 0.04, "het vak heeft de vorm van de letter: %.2f en %.2f" % [vak.size.aspect(), f.vlak().size.aspect()])
	f.free()
	for q: Array in [[Vector2(97, 111), "haar snuit"], [Vector2(134, 131), "haar rugvin"], [Vector2(109, 140), "haar zijvin"], [Vector2(88, 142), "haar staart, boven"], [Vector2(89, 158), "haar staart, onder"]]:
		waar(_dekt("dana", "dana#hangt", q[0]), q[1])
	# ze springt achter de stad, en hangt in de lucht
	waar(_ding("dana")["d"] + _diep("dana") < _ding("stad")["d"] + _diep("stad"), "ze is ver weg op zee")
	for i in 6:
		var om := Rect2(_beeld("dana#%d" % i).get_used_rect())
		om.position += _hoek("dana", "dana#%d" % i)
		waar(Rect2(84, 142, 54, 24).encloses(om), "haar sprong blijft boven zee: %s" % om)

## Het puntdak is een gewoon dak, en geen letter: Daal past er niet meer op. De nok steekt uit de klimop, en zit in het huis op precies dezelfde plek.
func test_de_punt_is_geen_daal() -> void:
	var vak := Rect2(163, 153, 44, 52)
	for q: Array in [["punt", "punt#0"], ["huis", "huis#0"]]:
		var raak := 0
		for i in 41:
			var c := _pixel(q[0], q[1], _daal_in(vak, i / 40.0))
			if c.a > 0.95 and c.r > c.b + 0.15 and c.get_luminance() > 0.45: raak += 1
		waar(raak < 27, "%s heeft niet meer de vorm van Daal (%d van 41 punten)" % [q[1], raak])
	waar(_ding("punt")["d"] + _diep("punt") > _ding("klimop")["d"] + _diep("klimop"), "de nok steekt uit de klimop")
	var nok := _v(huis["dana"]["nok"])
	for q: Array in [["punt", "punt#0"], ["huis", "huis#0"]]: waar(_dekt(q[0], q[1], nok + Vector2(0, 2)) and not _dekt(q[0], q[1], nok - Vector2(0, 4)), "%s: hier landt Daal, op de nok" % q[1])

func _diep(id: String) -> float: return _ding(id)["x"] + _ding(id)["z"]

## Het hout binnen de lijst is leeg en een kleur, precies waar tuinhuis.json zegt dat de letters komen, groot genoeg, en het woord past erop. Ook als het bord licht geeft.
func test_borden() -> void:
	for wie: String in BORDEN:
		var b: Dictionary = huis["borden"][wie]
		waar(b["breed"] >= BORDEN[wie][0] and b["hoog"] >= BORDEN[wie][1] and b["helling"] == 0, "bord %s is groot genoeg: %s bij %s" % [wie, b["breed"], b["hoog"]])
		var id: String = "leitje" if wie == "leitje" else wie + "bord"
		for naam: String in ([id] if wie == "leitje" else [id, id + "#licht"]):
			var vak := _om(b).grow(-0.5)
			var kleuren := {}
			for y in range(ceili(vak.position.y), floori(vak.end.y)): for x in range(ceili(vak.position.x), floori(vak.end.x)): kleuren[_pixel(id, naam, Vector2(x + 0.5, y + 0.5))] = true
			gelijk(kleuren.size(), 1, "kleuren op het lege " + naam)
			waar(kleuren.keys()[0].a == 1.0 and kleuren.keys()[0].get_luminance() < 0.4, naam + " is donker")
		var o := Opschrift.maak(BORDEN[wie][2], b)
		for p in o.lichtjes(): waar(_om(b).grow(1.0).has_point(p), "het lichtje van %s ligt op het bord: %s" % [BORDEN[wie][2], p])
		o.free()
	# geen twee borden over elkaar, ook hun lijst niet
	var alle: Array = huis["borden"].keys()
	for a: String in alle: for b: String in alle: if a < b: waar(not _om(huis["borden"][a]).grow(2.4).intersects(_om(huis["borden"][b]).grow(2.4)), "het bord %s hangt los van %s" % [a, b])

# ------------------------------------------------------------------ iedereen op zijn plek

## Zet deze dieren neer, en kijk of er niemand voor een bord staat, en of ze allemaal te zien zijn. `vrij` = borden die vrij moeten blijven.
func _staan(w: Scherm, wie: Array, vrij: Array, wat: String) -> void:
	var allen := []
	for q: Array in wie:
		var id: String = q[0]
		if id in ["speler", "maatje"]:
			w.dier(id).zet_neer(w.staplek(q[1]))
			w.til_op(w.dier(id), q[1])
		else: w.zet_dier({"id": id, "plaat": q[2] if q.size() > 2 else id, "staplek": q[1]})
		if q[1] in OP_HET_BANKJE: w.dier(id).houding = "zit"
		allen.append(w.dier(id))
	await beelden(2)
	for d: Node2D in allen:
		for b: String in vrij: waar(_ervoor(d, _om(huis["borden"][b])) < 0.02, "%s: %s staat niet voor het bord %s (%.2f)" % [wat, d.wie, b, _ervoor(d, _om(huis["borden"][b]))])
		var r: Rect2 = d.vlak()
		waar(r.position.x > -6.0 and r.end.x < 276.0, "%s: %s staat in beeld: %s" % [wat, d.wie, r])
	# van wie erachter staat is de kop vrij
	for a: Node2D in allen:
		var kop := Rect2(a.vlak().get_center().x - 8.0, a.vlak().position.y + a.vlak().size.y * 0.28, 16.0, 14.0)
		for b: Node2D in allen: if a != b and b.z_index > a.z_index: waar(_ervoor(b, kop) < 0.35, "%s: %s staat niet voor de kop van %s (%.2f)" % [wat, b.wie, a.wie, _ervoor(b, kop)])

func test_iedereen_past_erop() -> void:
	var alles := ["huis", "noera", "yara", "wegwijzer", "brievenbus"]
	for q: Array in [
		["8, voor het grote ding", [["maatje", "maatje"], ["speler", "speler"], ["noera", "noera_huis"], ["yara", "yara_huis"], ["tuinman", "tuinman_huis"]], alles, false],
		["9, Nabil met het bankje", [["maatje", "maatje"], ["speler", "speler"], ["noera", "noera_huis"], ["yara", "yara_huis"], ["nabil", "nabil", "nabil@bankje"]], alles, false],
		["9, bij de brievenbus", [["maatje", "maatje_brievenbus"], ["speler", "speler_brievenbus"], ["nabil", "nabil_huis"], ["noera", "noera_bankje"], ["yara", "yara_bankje"]], alles, false],
		["10, bij het vuurtje", [["maatje", "maatje_vuur"], ["speler", "speler_vuur"], ["tuinman", "tuinman_vuur"], ["rana", "rana_bankje"], ["noera", "noera_bankje"], ["yara", "yara_bankje"]], alles + ["lantaarn"], true],
		["10, Baba komt", [["maatje", "maatje"], ["speler", "speler"], ["baba", "baba"]], alles + ["lantaarn"], true],
		["10, het laatste beeld", [["baba", "baba_bankje"], ["speler", "speler_bankje"], ["maatje", "maatje_bankje"]], alles + ["lantaarn", "bankje"], true]]:
		var w := await _wereld(MATEN[0], {"avond": q[3]})
		_open(w, q[3])
		w.plek = w.plek.merged({"staan": w.plek["staan"].merged(load("res://verhaal/hoofdstuk10.gd").STAAN)}, true)      # om het vuurtje
		await _staan(w, q[1], q[2], q[0])
		ruim_op()

## Op elke staplek op de grond kan een konijn komen en staan, en iemand op het bankje zit erop: voor de leuning, en zijn achterste op de zitting.
func test_staplekken() -> void:
	var w := await _wereld()
	_open(w)
	for naam: String in Platen.plek("tuinhuis")["staan"]:
		if naam in OP_HET_BANKJE: continue
		waar(w.vrij(w.staplek(naam)), naam + " is vrij")
		waar(await w.loop("speler", naam), naam + " is te belopen")
	for naam: String in OP_HET_BANKJE:
		var d: Node2D = w.zet_dier({"id": "yara", "plaat": "yara", "staplek": naam, "houding": "zit"})
		waar(d.z_index > w.ding("bankje")["s"].z_index, naam + " zit voor de leuning")
		var r: Rect2 = d.vlak()
		waar(r.end.y > 294.0 and r.end.y < 308.0, "%s zit op de zitting: tot rij %d" % [naam, r.end.y])
	ruim_op()

## Op elke maat past alles waar je op tikt en iedereen die staat boven de balk, en zijn de borden, de haven en de lucht te zien.
func test_op_elke_maat() -> void:
	for maat in MATEN:
		var w := await _wereld(maat)
		_open(w, true)
		w._zak_rand.z = -INF
		await beelden(3)
		var onder: float = minf(maat.y, w._vrij_tot)
		for s: String in Platen.plek("tuinhuis")["staan"]:
			var p: Array = Platen.plek("tuinhuis")["staan"][s]
			var y: float = w.op_scherm(Platen.op_plek(w.plek, p[0], p[1])).y
			waar(y <= onder, "%s staat in beeld op %s: %d van %d" % [s, maat, y, onder])
		for b: String in huis["borden"]: waar(w.op_scherm(_om(huis["borden"][b]).position).y > 0.0 and w.op_scherm(_om(huis["borden"][b]).end).y < onder, "het bord %s is te zien op %s" % [b, maat])
		for i in 8:
			var zeil := _v(huis["boot"]["lig"][i]) + Vector2(0, -34)
			waar(w.op_scherm(zeil).y > 0.0, "bootje %d is te zien op %s" % [i, maat])
		waar(w.op_scherm(_v(huis["toren"]["top"])).y > 20.0, "de toren met zijn lichtjes is te zien op %s" % maat)
		ruim_op()

## Schrijft het kind in de lucht, dan is er op elke maat genoeg lege lucht, met de haven en de stad eronder nog in beeld. Op een tablet kijk je daarvoor even omhoog (`kijk_omhoog`; r.schrijf_een_van doet dat zelf).
func test_lucht_om_in_te_schrijven() -> void:
	for maat in MATEN:
		var w := await _wereld(maat, {"avond": true})
		_open(w, true)
		w.kijk_omhoog()
		await beelden(4)
		var onder: float = minf(maat.y, w._vrij_tot)
		var lucht := _vak(huis["lucht"])
		var hier := Rect2(w.op_scherm(lucht.position), lucht.size * w.maat()).intersection(Rect2(Vector2.ZERO, w.size))
		waar(hier.size.x >= 280.0 and w.op_scherm(lucht.end).y >= 148.0, "genoeg lucht op %s: %s" % [maat, hier])
		waar(w.op_scherm(Vector2(0, 202)).y < onder - 20.0, "en je ziet de haven en de stad op %s" % maat)
		w.kijk_omhoog(false)
		await beelden(4)
		waar(w.op_scherm(w.dier("speler").voet()).y < onder, "daarna zie je jezelf weer op %s" % maat)
		ruim_op()

# ------------------------------------------------------------------ de haven

func _boot_vak(voet: Array) -> Rect2:
	var maat := float(huis["boot"]["maat"])
	var q := Platen.plaat("bootjes", "boot/leeg#0")
	var boot := Rect2(q.tex.atlas.get_image().get_region(Rect2i(q.tex.region)).get_used_rect())
	boot.position += q.schuif
	boot.size.y = -boot.position.y                            # zonder het spiegelbeeld
	return Rect2(_v(voet) + boot.position * maat, boot.size * maat)

func test_bootjes() -> void:
	var b: Dictionary = huis["boot"]
	gelijk([b["wacht"].size(), b["vaart"].size(), b["lig"].size(), b["ver"].size()], [4, 4, 8, 4], "vier op zee, acht in de haven")
	var rij := range(8)
	rij.sort_custom(func(i: int, k: int) -> bool: return b["lig"][i][0] > b["lig"][k][0])
	gelijk(rij, [4, 5, 6, 7, 0, 1, 2, 3], "van rechts naar links in de haven")
	rij = range(4)
	rij.sort_custom(func(i: int, k: int) -> bool: return b["wacht"][i][0] > b["wacht"][k][0])
	gelijk(rij, [0, 1, 2, 3], "van rechts naar links op zee")
	for i in 8:
		var v := _boot_vak(b["lig"][i])
		waar(v.position.x > 0.0 and v.end.x < 271.0, "bootje %d ligt in beeld: %s" % [i, v])
		for k in i: waar(not v.grow(-1.6).intersects(_boot_vak(b["lig"][k]).grow(-1.6)), "bootje %d en %d liggen naast elkaar" % [k, i])
		waar(not _dekt("stad", "stad", _v(b["lig"][i]) - Vector2(0, 4)), "bootje %d ligt in het water" % i)
	for i in 4:
		gelijk(b["vaart"][i][0], b["wacht"][i], "de weg van bootje %d begint waar het wacht" % i)
		gelijk(b["vaart"][i][-1], b["lig"][i], "en eindigt waar het ligt")
		waar(b["wacht"][i][1] > huis["einder"] + 4 and b["wacht"][i][1] < 170, "bootje %d wacht op zee" % i)
		for k in i: waar(not _boot_vak(b["wacht"][i]).grow(-1.0).intersects(_boot_vak(b["wacht"][k])), "bootje %d en %d wachten naast elkaar" % [k, i])

## Er valt niets voor de letter op een zeil, ook niet als het bootje in de haven ligt: zonder zijn puntjes is een Taa geen Taa.
func test_de_letters_op_de_zeilen() -> void:
	var b: Dictionary = huis["boot"]
	var maat := float(b["maat"])
	var ervoor := [["stad", "stad"], ["huis", "huis#0"], ["lantaarn", "lantaarn#uit"], ["haag", "haag"], ["wegwijzer", "wegwijzer#0"], ["wegwijzer", "wegwijzer#wiebel0"], ["klimop", "klimop#dicht"], ["punt", "punt#0"]]
	for l: String in LETTERS:
		var bootje := Bootje.maak(l, b)
		var img: Image = Bootje._letter(l, true, bootje._ruimte()).get_image()
		bootje.free()
		for soort: String in ["wacht", "lig"]:
			if BOOT[l] >= b[soort].size(): continue
			var zeil := _v(b[soort][BOOT[l]]) + _v(b["zeil"]) * maat
			var weg := 0
			for deint: int in b["deint"]: for y in img.get_height(): for x in img.get_width(): if img.get_pixel(x, y).a > 0.5:
				var p := zeil + (Vector2(x + 0.5, y + 0.5 + deint) - Vector2(img.get_size()) * 0.5) * maat
				if ervoor.any(func(q: Array) -> bool: return _dekt(q[0], q[1], p)): weg += 1
				elif soort == "wacht" and _achter_een_bootje(p, BOOT[l]): weg += 1
			gelijk(weg, 0, "zoveel beeldpunten van %s zijn weg (%s)" % [l, soort])

## Ligt er in de haven een ander bootje voor dit punt? Wie daar ligt telt, wie het ook is.
func _achter_een_bootje(p: Vector2, zelf: int) -> bool:
	for k in 8: if k != zelf and _boot_vak(huis["boot"]["lig"][k]).has_point(p): return true
	return false

# ------------------------------------------------------------------ wat er van rechts naar links staat

static func _grof() -> Array:
	var uit := ["رب", "بار"]
	var lijst := ProjectSettings.globalize_path("res://").path_join("../gereedschap/woorden/grof.txt")
	if FileAccess.file_exists(lijst): for regel in FileAccess.get_file_as_string(lijst).split("\n", false): if not regel.begins_with("#"): uit.append(regel.get_slice("\t", 0))
	return uit

## Op de zeilen staat nergens per ongeluk een naar of heilig woord: in de haven niet, en op zee niet, wie er ook al binnen is.
func test_de_zeilen_zeggen_niets_naars() -> void:
	var b: Dictionary = huis["boot"]
	var grof := _grof()
	for k in 16:
		var binnen := LETTERS.filter(func(l: String) -> bool: return not l in NIEUW or k & (1 << NIEUW.find(l)))
		for q: Array in [["lig", binnen], ["wacht", NIEUW.filter(func(l: String) -> bool: return not l in binnen)]]:
			var rij: Array = q[1].duplicate()
			rij.sort_custom(func(x: String, y: String) -> bool: return b[q[0]][BOOT[x]][0] > b[q[0]][BOOT[y]][0])
			var woord := "".join(rij.map(func(l: String) -> String: return Woorden.letter(l)["ar"]))
			for g: String in grof: waar(not woord.contains(g), "%s (%s): %s" % [" ".join(rij), q[0], g])
		var alle := LETTERS.duplicate()
		alle.sort_custom(func(x: String, y: String) -> bool: return b["lig" if x in binnen else "wacht"][BOOT[x]][0] > b["lig" if y in binnen else "wacht"][BOOT[y]][0])
		var samen := "".join(alle.map(func(l: String) -> String: return Woorden.letter(l)["ar"]))
		for g: String in grof: waar(not samen.contains(g), "%s (zee en haven door elkaar): %s" % [" ".join(alle), g])

## Per letter vier huizen in de stad, elk op een donkere gevel, helemaal te zien, en los van zijn buren.
func test_de_stad() -> void:
	var alle: Array = []
	var ervoor := [["huis", "huis#0"], ["lantaarn", "lantaarn#uit"], ["wegwijzer", "wegwijzer#0"], ["wegwijzer", "wegwijzer#wiebel0"], ["wegwijzer", "wegwijzer#wiebel1"], ["wegwijzerbord", "wegwijzerbord"], ["brievenbus", "brievenbus#dicht"], ["haag", "haag"]]
	for l: String in LETTERS:
		waar(huis["stad"][l].size() >= 4, "%s: %d huizen" % [l, huis["stad"][l].size()])
		var img := _beeld("letterlicht/%s#0" % l)
		var schuif := Platen.ding("tuinhuis", "letterlicht/%s#0" % l).schuif
		for p: Array in huis["stad"][l]:
			var weg := 0
			for y in img.get_height(): for x in img.get_width(): if img.get_pixel(x, y).a == 1.0:
				var hier := _v(p) + schuif + Vector2(x + 0.5, y + 0.5)
				if hier.x < 0.0 or hier.x > 270.0 or ervoor.any(func(d: Array) -> bool: return _dekt(d[0], d[1], hier)): weg += 1
			gelijk(weg, 0, "%s op %s is helemaal te zien, ook zijn lichtjes" % [l, p])
			var k := _pixel("stad", "stad@avond", _v(p))
			waar(k.a == 1.0 and k.get_luminance() < 0.32, "%s op %s ligt op een donkere gevel" % [l, p])
			alle.append([_v(p), l])
	for i in alle.size(): for k in i:
		var af: Vector2 = (alle[i][0] - alle[k][0]).abs()
		waar(af.x >= 10.0 or af.y >= 8.0, "%s en %s staan los van elkaar: %s en %s" % [alle[k][1], alle[i][1], alle[k][0], alle[i][0]])

## Van rechts naar links staat er in de stad nergens per ongeluk een naar of heilig woord, wie er ook al aan is (het kind schrijft ze in elke volgorde). Net als op het dak, over alle acht.
func test_de_stad_zegt_niets_naars() -> void:
	var grof := _grof()
	var ar := {}
	for l: String in LETTERS: ar[l] = Woorden.letter(l)["ar"]
	for k in range(1, 256):
		var aan := []
		for i in LETTERS.size(): if k & (1 << i): for p: Array in huis["stad"][LETTERS[i]]: aan.append([_v(p), LETTERS[i]])
		aan.sort_custom(func(a: Array, b: Array) -> bool: return a[0].x > b[0].x)
		for hoog: float in [4.0, 9.0]:                       # een rij is wat op dezelfde hoogte hangt, of wat bijna op dezelfde hoogte hangt
			for i in aan.size():
				var laatste: Vector2 = aan[i][0]
				var woord: String = ar[aan[i][1]]
				for m in range(i + 1, aan.size()):
					if laatste.x - aan[m][0].x > 34.0 or woord.length() > 5: break
					if absf(aan[m][0].y - laatste.y) > hoog: continue
					laatste = aan[m][0]
					woord += ar[aan[m][1]]
				for g: String in grof: if woord.begins_with(g): fout("vanaf %s %s staat er %s" % [aan[i][1], aan[i][0], g])

# ------------------------------------------------------------------ losse stukjes van iemand

## Yasmin van dichtbij, in haar plas: de letter Jaa ligt over haar heen, op het hele dikke spoor voor minstens negentig procent (en niet op het water), en zijn twee lichtjes liggen op de jojo's.
func test_yasmin_is_jaa() -> void:
	var doos := Schrijver.kader(Schrijver.romp("jaa_los") + [Schrijver.puntjes("jaa_los")]).grow(LetterFiguur.DIK)
	var vak := _vak(huis["eend"]["vak"])
	for naam: String in ["yasmin/groot#0", "yasmin/groot#gloeit"]:
		var q := Platen.plaat("figuren2", naam)
		var img := q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))
		var hoek := _v(huis["eend"]["wie"]) + q.schuif
		var kleur := func(u: Vector2) -> Color:
			var p := Vector2i((vak.position + (u - doos.position) / doos.size * vak.size - hoek).floor())
			return img.get_pixelv(p) if Rect2i(Vector2i.ZERO, img.get_size()).has_point(p) else Color(0, 0, 0, 0)
		var eend := func(u: Vector2) -> bool:
			var k: Color = kleur.call(u)
			return k.a > 0.95 and (k.h < 0.2 or k.v < 0.4 or k.s < 0.12)      # geel, oranje, haar oog, en het randje licht waar het water begint
		var lijn := Schrijver.romp("jaa_los")[0]
		var op := 0
		var alles := 0
		for i in range(0, lijn.size(), 2): for x in range(-10, 11, 2): for y in range(-10, 11, 2): if Vector2(x, y).length() <= LetterFiguur.DIK:
			alles += 1
			op += int(eend.call(lijn[i] + Vector2(x, y)))
		waar(float(op) / alles >= 0.9, "%s: Jaa ligt voor %d%% op Yasmin" % [naam, op * 100 / alles])
		for p in Schrijver.puntjes("jaa_los"): waar(kleur.call(p).a > 0.95 and kleur.call(p).v > 0.95, "%s: zijn lichtje ligt op een jojo" % naam)
	waar(Rect2(4, 96, 262, 228).encloses(vak), "ze past ook op een tablet in beeld: %s" % vak)

## De plas ligt vrij van waar jij, Stip en Nabil staan, en Yasmin en haar jojo's passen erin.
func test_de_plas() -> void:
	var plas := Rect2(_hoek("plas", "plas#0"), _beeld("plas#0").get_size())
	for n: String in ["yasmin#zwemt0", "yasmin#jojos"]: for x: float in [0.0, 22.0]:
		var v := Rect2(_hoek("yasmin", n) + Vector2(x, 0), _beeld(n).get_size())
		waar(v.position.x > plas.position.x and v.end.x < plas.end.x and v.end.y <= plas.end.y, "%s zwemt in de plas: %s in %s" % [n, v, plas])
	for s: Vector2 in [Vector2(62, 315), Vector2(26, 316), Vector2(114, 314)]: waar(not plas.has_point(s) and plas.position.x > s.x + 20.0, "de plas ligt niet onder wie op %s staat: %s" % [s, plas])

## Een kop in een raam: op de vensterbank, in het gat, en hij bedekt het bord erboven niet.
func test_koppen_in_de_ramen() -> void:
	var w := await _wereld()
	_open(w)
	w.zet_beeld("luiken", "luiken#open")
	for q: Array in [["noera", "noera/raam#0"], ["yara", "yara/raam#0"], ["zusjes", "zusjes/raam#0"]]:
		if not Platen.heeft("figuren2", q[1]): continue
		var punt: Array = huis["ramen"][q[0]]
		var s := Kijkgat.los(w, q[1], punt)
		waar(s.z_index > w.ding("huis")["s"].z_index and s.z_index > w.ding("luiken")["s"].z_index and s.z_index < w.dier("speler").z_index, q[0] + " hangt in het raam, en achter wie er buiten staat")
		var vak := Rect2(_v(punt) + Platen.plaat("figuren2", q[1]).schuif, Platen.plaat("figuren2", q[1]).maat())
		for b: String in huis["borden"]: waar(not vak.grow(-1.0).intersects(_om(huis["borden"][b])), "%s: %s valt niet over het bord %s" % [q[0], vak, b])
		waar(_pixel("huis", "huis#0", _v(punt) - Vector2(0, 8)).get_luminance() < 0.35, "%s: achter die kop is het donker" % q[0])
	ruim_op()

## De billen van de tuinman vullen het deurgat, en zijn te zien: voor het huis en achter wie ervoor staat.
func test_de_billen() -> void:
	var w := await _wereld()
	_open(w)
	w.zet_beeld("deurtje", "deurtje#open")
	var punt: Array = huis["deurtje"]["wie"]
	waar(_pixel("huis", "huis#0", _v(punt) - Vector2(0, 24)).get_luminance() < 0.35, "daar is het deurgat")
	if Platen.heeft("figuren2", "tuinman/billen#0"):
		var s := Kijkgat.los(w, "tuinman/billen#0", punt)
		waar(s.z_index > w.ding("deurtje")["s"].z_index and s.z_index < w.dier("speler").z_index, "voor de deur, en achter wie er kijkt")
		var vak := Rect2(_v(punt) + Platen.plaat("figuren2", "tuinman/billen#0").schuif, Platen.plaat("figuren2", "tuinman/billen#0").maat())
		waar(not vak.intersects(_om(huis["borden"]["huis"])) and vak.end.y < 300.0, "onder het bord: %s" % vak)
	ruim_op()

## Achter het muurtje langs is plaats voor een pet: de rand van het muurtje is overal even hoog, er hangt niets voor behalve de paal, en de pet valt achter het muurtje.
func test_de_pet() -> void:
	var w := await _wereld()
	_open(w)
	var pet: Array = huis["muurtje"]["pet"]
	gelijk(pet[0][1], pet[1][1], "hij schuift recht opzij")
	waar(pet[0][0] < -14.0 and pet[1][0] > 60.0, "hij komt uit beeld, en gaat achter het huis")
	var z: int = w.laag(_v([20.0, 256.0]))
	waar(z > w.ding("stad")["s"].z_index, "voor de stad")
	var vrij := 0
	for x in range(2, 48):
		waar(_dekt("muurtje", "muurtje", Vector2(x + 0.5, pet[0][1] + 1.5)), "op %d is er een muurtje" % x)
		if not [["brievenbus", "brievenbus#dicht"], ["paal", "paal"], ["muurtje", "muurtje"]].any(func(q: Array) -> bool: return _dekt(q[0], q[1], Vector2(x + 0.5, pet[0][1] - 7.0))): vrij += 1
	waar(vrij >= 22, "boven het muurtje zie je hem gaan: %d van 46" % vrij)
	ruim_op()

# ------------------------------------------------------------------ het licht

## De lucht is leeg: er hangt niets, en 's nachts zijn er alleen kleine sterren. Een grote stip zou op een lichtje lijken.
func test_de_lucht_is_leeg() -> void:
	var l := _vak(huis["lucht"])
	for d: Dictionary in Platen.plek("tuinhuis")["dingen"]:
		if d["id"] == "zwerm" or not Platen.heeft_ding("tuinhuis", d["beeld"][0]): continue
		var img := _beeld(d["beeld"][0])
		var hoek := _hoek(d["id"], d["beeld"][0])
		var over := 0
		if Rect2(hoek, img.get_size()).intersects(l): for y in img.get_height(): for x in img.get_width(): if img.get_pixel(x, y).a > 0.5 and l.has_point(hoek + Vector2(x, y) + Vector2(0.5, 0.5)): over += 1
		gelijk(over, 0, "%s hangt niet in de lucht" % d["id"])
	for soort: String in ["avond", "boven_avond"]:
		var nacht := Platen.beeld("tuinhuis", soort).get_image()
		var licht := 0
		for y in range(0, 110):
			for x in range(0, 269):
				if nacht.get_pixel(x, y).get_luminance() < 0.42: continue
				licht += 1
				for q: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]: waar(nacht.get_pixelv(Vector2i(x, y) + q).get_luminance() < 0.42, "%s: een ster van een pixel op %d, %d" % [soort, x, y])
		waar(licht > 8 and licht < 140, "%s: sterren: %d" % [soort, licht])
	# overdag geen wolk: elke rij is rustig, en sluit aan op wat er op een lange telefoon boven zit
	var dag := Platen.beeld("tuinhuis").get_image()
	for y in range(0, 110): for x in range(1, 270): waar(absf(dag.get_pixel(x, y).get_luminance() - dag.get_pixel(0, y).get_luminance()) < 0.05, "de lucht is effen op rij %d" % y)
	var boven := Platen.beeld("tuinhuis", "boven").get_image()
	waar(absf(boven.get_pixel(135, boven.get_height() - 1).get_luminance() - dag.get_pixel(135, 0).get_luminance()) < 0.06, "de lucht erboven sluit aan")

## In de nacht brandt alleen wat licht geeft. avond.gdshader herkent een lamp aan zijn kleur: een gele plank met toevallig dat geel zou ook branden.
func test_nacht() -> void:
	const LICHT := ["zwerm", "letterlicht", "trapdeur", "verfpot", "ster", "stad@avond", "lantaarn#aan", "kring#vuur"]
	var lampen: Array[Vector3] = []
	for q: String in (load("res://schermen/wereld/avond.gdshader") as Shader).code.get_slice("GLOEI[14]", 1).get_slice("};", 0).split("vec3(", false).slice(1):
		var d := q.get_slice(")", 0).split_floats(",")
		lampen.append(Vector3(d[0], d[1], d[2]))
	gelijk(lampen.size(), 14, "lampkleuren")
	var brandt := {}
	for n: String in Platen._atlas("res://plekken/tuinhuis/dingen").keys():
		var licht: bool = n.ends_with("#licht") or LICHT.any(func(l: String) -> bool: return n.begins_with(l))
		var kleuren := {}
		var img := _beeld(n)
		for y in img.get_height(): for x in img.get_width(): kleuren[img.get_pixel(x, y)] = true
		for c: Color in kleuren:
			if c.a < 1.0 or not lampen.any(func(l: Vector3) -> bool: return (Vector3(c.r, c.g, c.b) * 255.0 - l).abs()[(Vector3(c.r, c.g, c.b) * 255.0 - l).abs().max_axis_index()] < 2.6): continue
			brandt[n] = true
			if not licht: fout("%s brandt in de nacht door de kleur #%s" % [n, c.to_html(false)])
	for n: String in ["lantaarn#aan0", "lantaarn#aan1", "kring#vuur0", "huisbord#licht", "noerabord#licht", "letterlicht/jaa#0"]: waar(brandt.has(n), n + " brandt in de nacht")

func test_dag_en_nacht() -> void:
	var w := await _wereld()
	var sterren: Array = Platen.plek("tuinhuis")["dingen"].map(func(d: Dictionary) -> String: return d["id"]).filter(func(id: String) -> bool: return id.begins_with("ster_"))
	waar(sterren.size() >= 12, "sterren die twinkelen: %d" % sterren.size())
	var dag: Rect2 = (w.ding("stad")["s"].texture as AtlasTexture).region
	var ster: Array = sterren.map(func(id: String) -> Rect2: return (w.ding(id)["s"].texture as AtlasTexture).region)
	w.zet_tijd({"licht": "avond"})
	waar(w.avond, "het is nacht")
	waar(range(sterren.size()).filter(func(i: int) -> bool: return (w.ding(sterren[i])["s"].texture as AtlasTexture).region != ster[i]).size() > sterren.size() / 2, "'s nachts zijn er sterren, en af en toe is er een even weg")
	waar((w.ding("stad")["s"].texture as AtlasTexture).region != dag, "de stad is donker")
	w.zet_tijd({"licht": "dag"})
	waar((w.ding("stad")["s"].texture as AtlasTexture).region == dag, "en weer licht")
	ruim_op()

func test_grapjes() -> void:
	var w := await _wereld()
	_open(w, true)
	w.zet_beeld("dana", "dana#weg")
	for g: Dictionary in Platen.plek("tuinhuis")["grapjes"]:
		if g["id"] == "klimop": w.zet_beeld("klimop", "klimop#dicht")
		var was: String = w.ding(g["ding"])["naam"]
		await w.speel_grapje(g["id"])
		gelijk(w.ding(g["ding"])["bezig"], false, g["id"] + " is klaar")
		if w.ding(g["ding"])["lus"].size() == 1: gelijk(w.ding(g["ding"])["naam"], was, g["id"] + " is weer zoals het was")
	ruim_op()

# ------------------------------------------------------------------ de hulpjes die bij deze plek horen

## De zon: eerst dag, dan een warme tint, en op het laatst raakt hij de zee. Ook in de tuin, waar geen zon te zien is. Zet je hem twee keer, dan is er nog steeds maar een.
func test_avondzon() -> void:
	var w := await _wereld()
	var wit: Color = w.toneel().modulate
	var z := Avondzon.zet(w, 0.4)
	waar(w.toneel().modulate != wit and w.toneel().modulate.r > w.toneel().modulate.b, "het licht is warm")
	gelijk(Avondzon.zet(w, 0.4), z, "er is er maar een")
	waar(z.get_index() > w._achter.get_index() and z.z_index <= w.ding("stad")["s"].z_index and z.get_index() < w.ding("toren")["s"].get_index(), "op de lucht, en achter de toren en de stad")
	await Avondzon.zakt(w, 5.0)
	gelijk(z.hoe, 1.0, "de zon raakt de zee")
	var zon: Array = huis["zon"]
	waar(zon[1] < zon[2] and absf(zon[2] + Avondzon.STRAAL - huis["einder"]) <= 1.5, "op het laagst ligt hij op de einder")
	Avondzon.zet(w, 0.0)
	gelijk(w.toneel().modulate, wit, "en weer dag")
	Hoofd.rust = false
	Engine.time_scale = 20.0
	var af := [false]
	var loop := func() -> void:
		await Avondzon.zakt(w, 2.0)
		af[0] = true
	loop.call()
	await beelden(2)
	waar(not af[0] and z.hoe < 1.0, "hij is onderweg")
	for i in 600:
		if af[0]: break
		await beelden(1)
	waar(af[0] and z.hoe == 1.0, "en hij komt aan")
	Engine.time_scale = 1.0
	Avondzon.zet(w, 0.4)
	af[0] = false
	loop.call()
	await beelden(2)
	ruim_op()
	await beelden(4)
	waar(af[0], "gaat het kind weg terwijl hij zakt, dan loopt het verhaal niet vast")
	if Platen.plekken().has("tuin"):
		var h := await hoofd()
		var t := await h.ga("wereld", {"plek": "tuin", "speler": "konijn", "maatje": Stipje.PLAAT})
		var q := Avondzon.zet(t, 0.4)
		waar(t.toneel().modulate.b < 1.0 and q._zon.is_empty(), "in de tuin is het alleen de tint")
		await Avondzon.zakt(t, 1.0)
		ruim_op()
	gelijk(Avondzon.zet(null, 0.4), null, "zonder plek gebeurt er niets")

func test_verre_lantaarn() -> void:
	var w := await _wereld(MATEN[0], {"avond": true})
	for p: Array in huis["boot"]["ver"]:
		waar(p[1] > huis["einder"] + 2 and p[1] < 160, "hij dobbert op zee: %s" % [p])
		for x: float in [-9.0, 0.0, 9.0]:
			waar(not [["huis", "huis#0"], ["toren", "toren#0"], ["lantaarn", "lantaarn#uit"]].any(func(q: Array) -> bool: return _dekt(q[0], q[1], _v(p) + Vector2(x, 0))), "er staat niets voor %s" % [p])
			waar(not _achter_een_bootje(_v(p) + Vector2(x, 0), huis["boot"]["ver"].find(p)), "en er ligt geen bootje voor %s" % [p])
		var l := VerreLantaarn.maak(w, p)
		gelijk(l.position, _v(p), "in rust hangt hij stil op zijn plek")
		waar(l.z_index < w.ding("stad")["s"].z_index, "achter de stad")
	Hoofd.rust = false
	var l := VerreLantaarn.maak(w, huis["boot"]["ver"][0])
	l._process(3.0)
	waar(l.position.distance_to(_v(huis["boot"]["ver"][0])) < 11.0, "hij drijft niet weg")
	ruim_op()

## De stad gaat aan, ook hier: met de lettertjes van deze plek, voor de stad en achter het huis.
func test_stadslichtjes() -> void:
	var w := await _wereld(MATEN[0], {"avond": true})
	_open(w, true)
	var s := Stadslichtjes.maak(w, huis)
	waar(s.z_index > w.ding("stad")["s"].z_index and s.z_index < w.ding("huis")["s"].z_index, "tussen de stad en het huis")
	for l: String in LETTERS:
		waar(not s.is_aan(l), l + " is nog donker")
		await s.gaat_aan(l)
		waar(s.is_aan(l), l + " is aan")
	Hoofd.rust = false
	Engine.time_scale = 20.0
	var t := Stadslichtjes.maak(w, huis)
	for l: String in ["taa", "waaw"]:
		t.gaat_aan(l)
		await beelden(2)
		waar(not t.is_aan(l), "%s: de lichtjes zijn onderweg" % l)
		for i in 400:
			if t.is_aan(l): break
			await beelden(1)
		waar(t.is_aan(l), "%s: en ze komen aan" % l)
	Engine.time_scale = 1.0
	ruim_op()

## In de laatste nacht glimt er in de stad een derde deur: midden op de deur onder de grote trap, en er staat niets voor.
func test_de_derde_deur() -> void:
	var w := await _wereld(MATEN[0], {"avond": true})
	_open(w, true)
	var d := _ding("trapdeur")
	var p := Platen.op_plek(Platen.plek("tuinhuis"), d["x"], d["z"], d["y"])
	waar(_pixel("stad", "stad", p) != _pixel("stad", "stad", p + Vector2(5, 0)) and _pixel("stad", "stad", p) != _pixel("stad", "stad", p - Vector2(5, 0)), "hij ligt op de deur")
	for q: Vector2 in [Vector2.ZERO, Vector2(-4, 0), Vector2(4, 0), Vector2(0, -4), Vector2(0, 4)]: waar(not _dekt("huis", "huis#0", p + q), "het huis staat er niet voor")
	w.zet_beeld("trapdeur", "trapdeur", true)
	gelijk(w.ding("trapdeur")["lus"].size(), 6, "hij glimt op, en is weer even weg")
	waar(w.ding("trapdeur")["s"].z_index > w.ding("stad")["s"].z_index and w.ding("trapdeur")["s"].z_index < w.ding("huis")["s"].z_index, "op de stad, en achter het huis")
	ruim_op()
