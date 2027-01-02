# SPDX-License-Identifier: GPL-3.0-or-later
class_name Schrift
extends RefCounted
## Arabisch in kunstpixels. Een woord wordt een keer gevormd, dus aan elkaar en van rechts naar links, en daarna letter voor letter getekend: elke letter heeft zijn
## eigen plaatje, en dus zijn eigen kleur, stand en plek, terwijl het woord aan elkaar blijft. Van een letter met puntjes staat hier alleen de romp; zijn puntjes zijn
## lichtjes, en waar die horen staat in letters/lichtjes.json (van gereedschap/letters/).
##   var s := Schrift.woord("baab")              uit kern/woorden.json          Schrift.letter("baa")     een losse letter
##   var m := s.past(Vector2(200, 100))          de grootste lettermaat waarmee alles daarin past
##   s.vlak(0) * m   s.lichtjes(0, m)            waar een letter staat, en waar zijn lichtjes horen
##   s.plaat(0, m, "goud")                       zijn plaatjes in een stijl: teken eerst van elke letter `rand`, dan van elke letter `vul`, op `plek`
##   s.beeld(m, ["dof", "goud", "weg"])          het hele woord in een plaatje, voor een bordje in de wereld: teken het om zijn midden heen. Ook: s.beeld(m, "dof")
##   s.nul(1)   s.nul_streepje(1)                waar de pennenstreken van letter 1 en van zijn a-streepje beginnen (kern/letters.json): zo ligt een streek over zijn letter
##   Schrift.klank("noen", true)                 "naa", zoals een woord uit woorden.json: voor de toeter. Schrift.van(dat) tekent hem      Schrift.klank("baa", false, "krul")   "boe"
## Een lettermaat is in kunstpixels. (0, 0) = rechts van het woord, op de schrijfregel; x loopt naar links terug, y omlaag.

const VORMMAAT := 256                ## hierop wordt gevormd: precies genoeg, en het kost maar even 2 MB
const FIJN := 2048                   ## zoveel stapjes gaan er in een lettermaat van het lettertype
const LICHTJE := 0.066               ## straal van een lichtje, in delen van de lettermaat
const HONDERD := 217.56              ## zoveel letterhonderdsten (kern/letters.json, Alif is er 150) gaan er in een lettermaat
const RUIM := 1.22                   ## twee lichtjes van een letter zitten in het lettertype tegen elkaar aan: iets verder uit elkaar
const STIJL := {
	"goud": {"rand": Color("7a3f18"), "licht": Color("fff2b0"), "vol": Color("ffd04a"), "diep": Color("ee9d22")},
	"kaal": {"rand": Color("7a3f18"), "licht": Color("fff2b0"), "vol": Color("ffd04a"), "diep": Color("ee9d22")},
	"streepje": {"rand": Color("7a3f18"), "licht": Color("fff2b0"), "vol": Color("ffd04a"), "diep": Color("ee9d22")},
	"dof": {"rand": Color("54486a"), "licht": Color("aaa2bd"), "vol": Color("8d84a3"), "diep": Color("746a8c")},
	"gat": {"rand": Color("4f2f1c"), "vol": Color("6f4629"), "lip": Color("d7a26a")},
	"bleek": {"rand": Color("7d6f8e"), "licht": Color("ffffff"), "vol": Color("ece5f0"), "diep": Color("cbbfd6")},
	"gloed": {"vol": Color("fff3b8")},
}
const GLOED := [[8, 0.16], [5, 0.34], [3, 0.6]]      ## hoe ver, en hoe sterk
const LICHT := Color("fff6c8")

var letters: Array[Dictionary] = []  ## per letter, in delen van de lettermaat: romp en tekens ([[nummer in het lettertype, plek], ...]), lichtjes, vlak, en links en rechts (x)
var _strepen := {}
var _platen := {}

static var _bekend := {}
static var _romp := {}               ## nummer van een letter met puntjes -> zijn romp en de plek van zijn lichtjes
static var _lijn := {}               ## nummer -> zijn omtrek

static func woord(id: String) -> Schrift: return van(Woorden.woord(id))

static func van(w: Dictionary) -> Schrift:
	if not _bekend.has(w["teken"]): _bekend[w["teken"]] = Schrift.new(w["teken"], w["letters"])
	return _bekend[w["teken"]]

## Een zin van drie woorden of meer over twee regels (de zesde deur): dan kunnen de letters groter. De tweede regel begint waar de twee regels het meest even lang zijn.
## null als het woord er geen is.
static func van_twee_regels(w: Dictionary) -> Schrift:
	if not w.has("woorden") or w["woorden"].size() < 3: return null
	var sleutel := str(w["teken"]) + "|2"
	if not _bekend.has(sleutel):
		var beste := -1
		var langst := 999
		for k in range(1, w["woorden"].size()):               # de tweede regel begint bij woord k
			var eerste: int = w["woorden"][k]["letters"][0]
			var lang := maxi(eerste, w["letters"].size() - eerste)
			if lang < langst:
				langst = lang
				beste = int(w["letters"][eerste]["van"]) - 1       # de spatie ervoor
		_bekend[sleutel] = Schrift.new(w["teken"], w["letters"], beste)
	return _bekend[sleutel]

## De vorm waarin het woord het grootst in deze ruimte past (kunstpixels): op een regel, of een zin op twee.
static func grootst(w: Dictionary, ruimte: Vector2) -> Schrift:
	var een := van(w)
	var twee := van_twee_regels(w)
	return twee if twee != null and twee.past(ruimte) > een.past(ruimte) else een

## De klinkertekens: hoe ze eruitzien, wat ze kort zeggen, en wie ze lang maakt: [die letter, wat je dan leest, de opname van het stukje, zijn eigen opname]. Een lange oe schrijf je
## in onze letters net als een korte; de opname heet anders.
const KLINKER := {"streepje": "\u064e", "krul": "\u064f", "istreepje": "\u0650", "rondje": "\u0652", "dubbel": "\u0651", "alifje": "\u0670", "anstreepjes": "\u064b", "oenkrullen": "\u064c", "instreepjes": "\u064d"}
const KORT := {"streepje": "a", "krul": "oe", "istreepje": "i", "rondje": "", "vogeltje": "a", "dubbel": "", "alifje": "aa", "anstreepjes": "an", "oenkrullen": "oen", "instreepjes": "in"}      # met een rondje zegt een letter alleen zichzelf, en met een dubbel-teken twee keer
const TWEE_KEER := {"sj": "ssj", "th": "tth"}      # zo schrijf je een klank van twee letters dubbel (gereedschap/woorden/arabisch.py)
const LANG := {"streepje": ["alif", "aa", "aa", "klank_alif"], "krul": ["waaw", "oe", "oeoe", "stuk_oeoe"], "istreepje": ["jaa", "ie", "ie", "stuk_ie"]}

## Een letter met zijn klinkerteken, en met `lang` de letter erachter die daarbij hoort: wat de toeter zegt. Hetzelfde formaat als een woord uit kern/woorden.json. Bij een rondje komt er nooit
## iets achter. Staat Alif vooraan, dan heeft hij zijn vogeltje op (أَ "a"), of met een i-streepje onder zich (إِ "i"); ook daar komt niets achter, en met een rondje komt er alleen lucht uit.
static func klank(letter_: String, lang := false, teken_ := "streepje") -> Dictionary:
	lang = lang and LANG.has(teken_) and letter_ != "alif"
	var hand := lang and Schrijver.bron().has(letter_ + "_begin")      # Raa of Daal geeft de volgende geen hand
	var l := Woorden.letter(letter_)
	var kort := (str(l["hokje"]) if letter_ != "alif" else "") + str(KORT[teken_])
	var ar := str(l["ar"]) if letter_ != "alif" else "إ" if teken_ == "istreepje" else "أ"
	var teken := ar + str(KLINKER.get(teken_, KLINKER["streepje"])) + ("ـ" if hand and not (letter_ == "laam" and LANG[teken_][0] == "alif") else "")      # tussen Laam en Alif past geen arm: die knuffelen
	if teken_ == "dubbel": kort = TWEE_KEER.get(kort, kort + kort)
	var op := stuk_van(letter_, kort) if not teken_ in ["rondje", "dubbel"] else "klank_" + letter_      # dubbel: twee keer kort achter elkaar die klank
	var ls := [{"wie": letter_, "vorm": "begin" if hand else "los", "van": 0, "tot": teken.length() - 1, "zegt": op, "klinker": teken_, "tekst": kort}]
	var zegt := kort
	if lang:
		var q: Array = LANG[teken_]
		ls.append({"wie": q[0], "vorm": "eind" if hand else "los", "van": teken.length(), "tot": teken.length(), "zegt": q[3], "klinker": "", "tekst": q[1]})
		teken += str(Woorden.letter(q[0])["ar"])
		zegt = str(l["hokje"]) + str(q[1])
		op = stuk_van(letter_, str(l["hokje"]) + str(q[2]))
		Woorden._knuffelt(ls)
	return {"ar": teken.replace("ـ", ""), "teken": teken, "latijn": zegt, "nl": "", "leesbaar": true, "letters": ls, "hokjes": [{"tekst": zegt, "letters": range(ls.size()), "klank": op, "dik": letter_ in DIKKE}], "plaatje": ""}

## Hoe de opname van een stukje heet. Een dikke letter klinkt anders dan zijn dunne broer, en Ajn heeft een haakje dat niet in een naam past: stuk_ha_dik, stuk_a_ajn (net als in gereedschap/woorden/spel.py).
const DIKKE := ["haa_dik", "saad", "daad", "taa_dik", "dhaa_dik", "ajn"]
static func stuk_van(letter_: String, tekst: String) -> String: return "stuk_" + tekst.replace("'", "") + ("_ajn" if letter_ == "ajn" else "_dik" if letter_ in DIKKE else "")

## Welk klinkerteken hoort er bij letter i van dit woord? "" = geen (of een dat het kind nog niet kent).
static func klinker(w: Dictionary, i: int) -> String:
	var l: Dictionary = w["letters"][i]
	if l.has("klinker"): return str(l["klinker"])
	for c in range(int(l["van"]), int(l["tot"]) + 1): for k: String in KLINKER: if str(w["teken"])[c] == KLINKER[k]: return k
	return ""

## En wat letter i daar zegt, in gewone letters, zoals het in de ballon staat: "ba", "b", "oe".
static func zegt_hier(w: Dictionary, i: int) -> String:
	var l: Dictionary = w["letters"][i]
	if l.has("tekst"): return str(l["tekst"])
	return Woorden.zo_zeg_je(str(l["zegt"]))

static func letter(id: String) -> Schrift:
	if not _bekend.has("*" + id): _bekend["*" + id] = Schrift.new(Woorden.letter(id)["ar"], [{"van": 0, "tot": 0}])
	return _bekend["*" + id]

const TUSSEN := 0.14                   ## zoveel lucht zit er tussen twee regels, in delen van de lettermaat
var regels := 1

## `delen` = per letter welke tekens van de tekst bij hem horen: {van, tot}. `breek` = de spatie waar de tweede regel begint (-1: alles op een regel).
func _init(tekst: String, delen: Array, breek := -1) -> void:
	if _romp.is_empty():
		var tabel: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://letters/lichtjes.json"))
		for vormen: Dictionary in tabel.values(): for v: Dictionary in vormen.values(): _romp[int(v["van"])] = v
	_vorm(tekst, delen, breek, 0.0)
	if breek < 0: return
	# Twee regels: eerst zoals het valt, dan de tweede zo ver omlaag dat hij net onder de eerste past, met zijn tekens erbij
	regels = 2
	var onder := -INF
	var boven := INF
	for i in letters.size():
		var om: Rect2 = letters[i]["vlak"] if letters[i]["tekens"].is_empty() else letters[i]["vlak"].merge(_om(letters[i]["tekens"]))
		if int(delen[i]["van"]) < breek: onder = maxf(onder, om.end.y)
		else: boven = minf(boven, om.position.y)
	letters.clear()
	_vorm(tekst, delen, breek, onder - boven + TUSSEN)

## Vormt de tekst, aan elkaar en van rechts naar links, en legt elke letter op zijn plek. De tweede regel begint weer rechts, `zakt` lager.
func _vorm(tekst: String, delen: Array, breek: int, zakt: float) -> void:
	for _d: Dictionary in delen: letters.append({"romp": [], "tekens": [], "lichtjes": PackedVector2Array(), "vlak": Rect2(), "links": INF, "rechts": -INF})
	var ts := TextServerManager.get_primary_interface()
	var f := Hoofd.ARABISCH.get_rids()
	var r := ts.create_shaped_text(TextServer.DIRECTION_RTL)
	ts.shaped_text_add_string(r, tekst, f, VORMMAAT, {}, "ar")
	ts.shaped_text_shape(r)
	var heel: float = ts.shaped_text_get_size(r).x
	var tweede := 0.0                                        # zo breed is de tweede regel
	if breek >= 0: for g: Dictionary in ts.shaped_text_get_glyphs(r): if int(g["start"]) > breek: tweede += g["advance"]
	var x := -heel
	for g: Dictionary in ts.shaped_text_get_glyphs(r):
		if tekst[int(g["start"])] == " ":                      # het gat tussen twee woorden is van geen van beide
			x += g["advance"]
			continue
		var i := 0
		while int(delen[i]["tot"]) < int(g["start"]): i += 1
		var lager := breek >= 0 and int(g["start"]) > breek
		_leg(letters[i], int(g["index"]), (Vector2(x + (heel - tweede if lager else 0.0), 0) + g["offset"]) / VORMMAAT + Vector2(0, zakt if lager else 0.0), g["advance"] / VORMMAAT)
		x += g["advance"]
	ts.free_rid(r)
	ts.font_remove_size_cache(f[0], Vector2i(VORMMAAT, 0))
	for i in range(1, letters.size()): if letters[i]["romp"].is_empty():      # de لا is een teken voor twee letters
		var nr := int(letters[i - 1]["romp"][-1][0])
		if not KNUFFEL.has(nr): letters[i] = letters[i - 1]
		else: _uit_elkaar(i - 1, KNUFFEL[nr])

## Laam en Alif die knuffelen: allebei houden ze hun eigen helft, dan kan de een al goud zijn terwijl de ander nog slaapt. Hun streken beginnen allebei op het nulpunt van de hele لا.
func _uit_elkaar(i: int, delen: Array) -> void:
	var plek: Vector2 = letters[i]["romp"][-1][1]
	for k in 2:
		var l := letters[i + k]
		l["romp"] = [[delen[k][0], plek + delen[k][1]]]
		l["nul"] = plek
		l["vlak"] = _om(l["romp"])
		l["links"] = l["vlak"].position.x
		l["rechts"] = l["vlak"].end.x

## In het lettertype zijn het vogeltje en het streepje (of de krul) erop samen een teken, en Laam en Alif ook. Hier zijn het er twee, want het kind schrijft ze na elkaar: nummer -> [[nummer, plek], ...],
## in delen van de lettermaat. Van een vogeltje staat het klinkerteken voorop, en van een knuffel Laam. De nummers horen bij precies dit lettertype (tests/test_tekens_3.gd kijkt het na).
const VOGEL := [165, 166]              ## het vogeltje op Alif, en eronder
const MET_VOGEL := {193: [[172, Vector2(62, -480) / 2048.0], [165, Vector2(34, 57) / 2048.0]], 194: [[173, Vector2(35, -480) / 2048.0], [165, Vector2(34, 57) / 2048.0]],
	201: [[172, Vector2(62, -497) / 2048.0], [177, Vector2.ZERO]], 202: [[173, Vector2(35, -480) / 2048.0], [177, Vector2.ZERO]], 203: [[174, Vector2(33, -480) / 2048.0], [177, Vector2.ZERO]], 204: [[172, Vector2(62, 22) / 2048.0], [177, Vector2(0, -347) / 2048.0]]}
const DUBBEL := 177                    ## het dubbel-teken. Zit er een klinker op, dan is dat in het lettertype ook een teken (201 tot en met 204)
const EROP := ["vogeltje", "dubbel"]   ## hierop zit nog een klinkerteken, dat vanzelf meespringt: het kind schrijft alleen dit
const KNUFFEL := {113: [[112, Vector2(689, 0) / 2048.0], [5, Vector2.ZERO]]}

func _leg(l: Dictionary, nr: int, plek: Vector2, breed: float) -> void:
	if absf(breed) < 0.02:                                   # een klinkerteken neemt zelf geen plaats in (door het afronden soms een haar)
		for q: Array in MET_VOGEL.get(nr, [[nr, Vector2.ZERO]]): l["tekens"].append([q[0], plek + q[1]])
		return
	l["links"] = minf(l["links"], plek.x)
	l["rechts"] = maxf(l["rechts"], plek.x + breed)
	var kaal: Dictionary = _romp.get(nr, {})
	l["romp"].append([int(kaal.get("nr", nr)), plek])
	if not kaal.is_empty():
		var midden := Vector2.ZERO
		for q: Array in kaal["lichtjes"]: midden += Vector2(q[0], -q[1]) / kaal["lichtjes"].size()
		for q: Array in kaal["lichtjes"]: l["lichtjes"].append(plek + midden + (Vector2(q[0], -q[1]) - midden) * RUIM)
	l["vlak"] = _om(l["romp"])
	for p: Vector2 in l["lichtjes"]: l["vlak"] = l["vlak"].merge(Rect2(p, Vector2.ZERO).grow(LICHTJE))

# ------------------------------------------------------------------ waar alles staat

## Alles wat er kan staan: rompen, klinkertekens en lichtjes, in delen van de lettermaat.
func kader() -> Rect2:
	var r: Rect2 = letters[0]["vlak"]
	for l in letters: r = r.merge(l["vlak"]) if l["tekens"].is_empty() else r.merge(l["vlak"]).merge(_om(l["tekens"]))
	return r

## Een letter met zijn lichtjes, zonder klinkerteken, in delen van de lettermaat.
func vlak(i: int) -> Rect2: return letters[i]["vlak"]

## Waar de streken van letter i hun nulpunt hebben (zijn verbindingsstreepje ligt links van hem), en die van zijn klinkerteken; Vector2.INF = hij heeft er geen.
func nul(i: int) -> Vector2: return letters[i].get("nul", letters[i]["romp"][-1][1])
func nul_streepje(i: int) -> Vector2: return letters[i]["tekens"][0][1] if not letters[i]["tekens"].is_empty() else Vector2.INF
## Hetzelfde voor het vogeltje op Alif, en voor het dubbel-teken. Zit het onder hem (إ), dan ligt daar het nulpunt van datzelfde vogeltje.
func nul_vogel(i: int) -> Vector2:
	for t: Array in letters[i]["tekens"]: if t[0] == DUBBEL: return t[1]
	for t: Array in letters[i]["tekens"]: if t[0] in VOGEL: return t[1] + (_om([[t[0], Vector2.ZERO]]).get_center() - _om([[VOGEL[0], Vector2.ZERO]]).get_center())
	return Vector2.INF
func vlak_streepje(i: int) -> Rect2: return _om(letters[i]["tekens"])

func past(ruimte: Vector2) -> int:
	var k := kader().size
	return floori(minf(ruimte.x / k.x, ruimte.y / k.y))

func straal_lichtje(maat: int) -> int: return int(LICHTJE * maat)

func lichtjes(i: int, maat: int) -> PackedVector2Array:
	var uit := PackedVector2Array()
	for p: Vector2 in letters[i]["lichtjes"]: uit.append(p * maat)
	return uit

static func _om(tekens: Array) -> Rect2:
	var r := Rect2(_lijnen(tekens[0][0])[0][0] + tekens[0][1], Vector2.ZERO)
	for t: Array in tekens: for l in _lijnen(t[0]): for p in l: r = r.expand(p + t[1])
	return r

# ------------------------------------------------------------------ van omtrek naar kunstpixels

## De omtrek van een teken als veelhoeken, in delen van de lettermaat.
static func _lijnen(nr: int) -> Array[PackedVector2Array]:
	if _lijn.has(nr): return _lijn[nr]
	var uit: Array[PackedVector2Array] = []
	var c := TextServerManager.get_primary_interface().font_get_glyph_contours(Hoofd.ARABISCH.get_rids()[0], FIJN, nr)
	var alle: PackedVector3Array = c.get("points", PackedVector3Array())
	var van := 0
	for eind: int in c.get("contours", []):
		var p := alle.slice(van, eind + 1)
		van = eind + 1
		var s := 0
		while p[s].z == 0.0: s += 1                          # z = 1: op de lijn; z = 0: hier trekt de bocht naartoe
		var a := Vector2(p[s].x, p[s].y) / FIJN
		var trek := Vector2.INF
		var l := PackedVector2Array([a])
		for k in range(1, p.size() + 1):
			var q := p[(s + k) % p.size()]
			var b := Vector2(q.x, q.y) / FIJN
			if q.z == 0.0 and trek == Vector2.INF:
				trek = b
				continue
			var tot := b if q.z == 1.0 else trek.lerp(b, 0.5)
			var n := 1 if trek == Vector2.INF else clampi(ceili((a.distance_to(trek) + trek.distance_to(tot)) * 40.0), 2, 8)
			for i in range(1, n): l.append(a.lerp(trek, float(i) / n).lerp(trek.lerp(tot, float(i) / n), float(i) / n))
			l.append(tot)
			a = tot
			trek = Vector2.INF if q.z == 1.0 else b
		uit.append(l)
	_lijn[nr] = uit
	return uit

## De tekens op ware grootte, als liggende streepjes van een kunstpixel hoog: alles waarvan het midden binnen de omtrek ligt.
static func _vul(tekens: Array, maat: int) -> Array[Rect2i]:
	var vlakken: Array[PackedVector2Array] = []
	for t: Array in tekens: for l in _lijnen(t[0]): vlakken.append(Transform2D(0.0, Vector2(maat, maat), 0.0, t[1] * maat) * l)
	return vul_vlakken(vlakken)

## Hetzelfde voor veelhoeken die al op ware grootte zijn. Waar er een paar over elkaar liggen is het vol.
static func vul_vlakken(vlakken: Array[PackedVector2Array]) -> Array[Rect2i]:
	var rijen := {}
	for l in vlakken:
		var a := l[-1]
		for b in l:
			var hoog := a if a.y < b.y else b
			var laag := b if a.y < b.y else a
			var y0 := ceili(hoog.y - 0.5)
			var y1 := ceili(laag.y - 0.5)
			if y1 > y0:
				var schuin := (laag.x - hoog.x) / (laag.y - hoog.y)
				var kant := 1.0 if a.y < b.y else -1.0
				for y in range(y0, y1):
					if not rijen.has(y): rijen[y] = PackedVector2Array()
					rijen[y].append(Vector2(hoog.x + (y + 0.5 - hoog.y) * schuin, kant))
			a = b
	for y: int in rijen:
		var rij: PackedVector2Array = rijen[y]
		rij.sort()
		var diep := 0.0
		var van := 0.0
		var hier: Array[Rect2i] = []
		for p in rij:
			if diep == 0.0: van = p.x
			diep += p.y
			if diep == 0.0 and ceili(p.x - 0.5) > ceili(van - 0.5): hier.append(Rect2i(ceili(van - 0.5), y, ceili(p.x - 0.5) - ceili(van - 0.5), 1))
		rijen[y] = hier
	var uit: Array[Rect2i] = []                              # door het afronden steken er soms een paar kunstpixels uit een bocht, of missen ze: dat wordt weer glad
	for y: int in rijen:
		var vorig := uit.size()
		for s: Rect2i in rijen[y]:
			var kier := Rect2i(uit[-1].end.x, y, s.position.x - uit[-1].end.x, 1) if uit.size() > vorig else Rect2i()
			if kier.size.x in range(1, 5) and _op_een_bocht(kier, rijen): uit[-1] = uit[-1].merge(s)
			elif s.size.x > 4 or not _op_een_bocht(s, rijen): uit.append(s)
	return uit

## Ligt dit stukje boven op, of onder aan, een veel bredere streep, met aan de andere kant niets?
static func _op_een_bocht(stukje: Rect2i, rijen: Dictionary) -> bool:
	var breed := [0, 0]
	for k in 2: for s: Rect2i in rijen.get(stukje.position.y + [-1, 1][k], []):
		if s.position.x < stukje.end.x and s.end.x > stukje.position.x: breed[k] = maxi(breed[k], s.size.x)
	return breed.min() == 0 and breed.max() > 6 * stukje.size.x

## De streepjes van een letter: zijn romp met zijn arm ("romp"), of zijn klinkertekens ("tekens").
func strepen(i: int, maat: int, wat := "romp") -> Array[Rect2i]:
	var k := [i, maat, wat]
	if not _strepen.has(k): _strepen[k] = _vul(letters[i][wat], maat)
	return _strepen[k]

# ------------------------------------------------------------------ plaatjes

## Een leeg plaatje. Doorzichtig in een kleur, want anders wordt de rand grauw als het verkleind getekend wordt.
static func _leeg(maat: Vector2i, kleur := Color.WHITE) -> Image:
	var uit := Image.create_empty(maat.x, maat.y, false, Image.FORMAT_RGBA8)
	uit.fill(Color(kleur, 0.0))
	return uit

static func _heel(p: Image) -> Rect2i: return Rect2i(Vector2i.ZERO, p.get_size())

## Deze streepjes in een kleur.
static func _stempel(strepen: Array[Rect2i], om: Rect2i, kleur: Color) -> Image:
	var uit := _leeg(om.size, kleur)
	for s in strepen: uit.fill_rect(Rect2i(s.position - om.position, s.size), kleur)
	return uit

static var _rond := {}
## Een lichtje van straal r: {"bol", "gloed", "straal", "leeg"}; leeg = het rondje waar het hoort, als het er nog niet is.
static func lichtje(r: int) -> Dictionary:
	if not _rond.has(r):
		var bol := schijf(r + 1, Color("c8701f"))
		for s: Array in [[r, Color("ffc233"), 0], [r - 1, Color("ffe27a"), 0], [r - 3, Color("fffde8"), -1]]: _druk(bol, schijf(maxi(s[0], 1), s[1]), s[2])
		var licht := schijf(r + GLOED[0][0], Color(STIJL["gloed"]["vol"], 0.2))
		for s: Array in [[r + 5, 0.34], [r + 3, 0.6]]: _druk(licht, schijf(s[0], Color(STIJL["gloed"]["vol"], s[1])), 0)
		var leeg := schijf(r + 1, STIJL["bleek"]["rand"])
		_druk(leeg, schijf(r, STIJL["bleek"]["licht"]), 0)
		_druk(leeg, schijf(maxi(r - 2, 1), Color(1, 1, 1, 0.12)), 0)
		var ver := r + 7
		var straal := _leeg(Vector2i(2 * ver + 1, 2 * ver + 1), STIJL["gloed"]["vol"])
		for x in range(r + 3, ver + 1): for d: Vector2i in [Vector2i(x, 0), Vector2i(-x, 0), Vector2i(0, x), Vector2i(0, -x)]: straal.set_pixelv(Vector2i(ver, ver) + d, Color(STIJL["gloed"]["vol"], 1.0 - 0.16 * (x - r - 3)))
		_rond[r] = {}
		for deel: Array in [["bol", bol], ["gloed", licht], ["straal", straal], ["leeg", leeg]]: _rond[r][deel[0]] = ImageTexture.create_from_image(deel[1])
	return _rond[r]

## Tekent een lichtje op doek n, met zijn midden op kunstpixel p; `t` = de tijd, dan straalt het.
static func teken_lichtje(n: CanvasItem, p: Vector2, r: int, t: float) -> void:
	var l := lichtje(r)
	for deel: Array in [["gloed", 0.78 + 0.22 * sin(t * 2.3)], ["bol", 1.0], ["straal", maxf(0.0, sin(t * 1.4)) ** 3]]:
		var plaat_: ImageTexture = l[deel[0]]
		n.draw_texture(plaat_, (p - plaat_.get_size() * 0.5 + Vector2(0.5, 0.5)).floor(), Color(1, 1, 1, deel[1]))

static func rondje(r: int, kleur: Color) -> ImageTexture:
	if not _rond.has([r, kleur]): _rond[[r, kleur]] = ImageTexture.create_from_image(schijf(r, kleur))
	return _rond[[r, kleur]]

## Drukt een schijf midden op een andere.
static func _druk(op: Image, wat: Image, schuif: int) -> void:
	op.blit_rect_mask(wat, wat, _heel(wat), (op.get_size() - wat.get_size()) / 2 + Vector2i(schuif, schuif))

static func schijf(r: int, kleur: Color) -> Image:
	var uit := _leeg(Vector2i(2 * r + 1, 2 * r + 1), kleur)
	for y in range(-r, r + 1):
		var half := int(sqrt((r + 0.35) * (r + 0.35) - y * y))
		uit.fill_rect(Rect2i(r - half, r + y, 2 * half + 1, 1), kleur)
	return uit

## De plaatjes van een letter in een stijl: {"rand", "vul"} (ImageTexture) en "plek" (hun linkerbovenhoek).
##   goud, dof    een letter die op het hout ligt      gat    zijn vorm, uitgespaard in het hout      gloed, gloed_kaal    het licht eromheen
##   kaal         goud, maar nog zonder zijn klinkerteken      streepje    alleen dat teken
## Een klinkerteken hoort alleen bij goud, en bij gloed.
func plaat(i: int, maat: int, stijl: String) -> Dictionary:
	var k := [i, maat, stijl]
	if not _platen.has(k):
		var om := _om_heen(i, maat, stijl)
		var b := _beelden(i, maat, stijl, om)
		_platen[k] = {"rand": ImageTexture.create_from_image(b[0]), "vul": ImageTexture.create_from_image(b[1]), "plek": Vector2(om.position)}
	return _platen[k]

## Het hele woord in een plaatje, met een stand per letter (dof goud weg), of een stand voor allemaal.
func beeld(maat: int, standen: Variant) -> ImageTexture:
	if standen is String: standen = letters.map(func(_l: Dictionary) -> String: return standen)
	var sleutel := [maat, " ".join(standen)]
	if not _platen.has(sleutel): _platen[sleutel] = ImageTexture.create_from_image(teken(maat, standen))
	return _platen[sleutel]

## Zo ver onder de bovenrand van beeld(maat) ligt de schrijflijn: daar staan de letters op.
func lijn(maat: int) -> float: return float(-Rect2i(Rect2(kader().position * maat, kader().size * maat).grow(2.0)).position.y)

## Hetzelfde, als beeld in het geheugen: om er nog iets mee te doen.
func teken(maat: int, standen: Array) -> Image:
	var k := kader()
	var om := Rect2i(Rect2(k.position * maat, k.size * maat).grow(2.0))
	var uit := _leeg(om.size, STIJL["goud"]["rand"])
	var lagen := []
	for i in letters.size(): if standen[i] != "weg": lagen.append(_beelden(i, maat, standen[i], om))
	for laag in 2: for b: Array in lagen: uit.blit_rect_mask(b[laag], b[laag], _heel(uit), Vector2i.ZERO)
	for i in letters.size(): if standen[i] in ["goud", "kaal"]: for p in lichtjes(i, maat):
		var r := maxi(1, straal_lichtje(maat))
		for s: Image in [schijf(r + 1, STIJL["goud"]["rand"]), schijf(r, LICHT)]: uit.blit_rect_mask(s, s, _heel(s), Vector2i(p.floor()) - om.position - s.get_size() / 2)
	return uit

func _strepen_van(i: int, maat: int, stijl: String) -> Array[Rect2i]:
	return strepen(i, maat, "romp") + strepen(i, maat, "tekens") if stijl in ["goud", "gloed"] else strepen(i, maat, "tekens" if stijl == "streepje" else "romp")

func _om_heen(i: int, maat: int, stijl: String) -> Rect2i:
	var alle := _strepen_van(i, maat, stijl)
	var uit := alle[0]
	for s in alle: uit = uit.merge(s)
	return uit.grow(GLOED[0][0] + 1 if stijl.begins_with("gloed") else 3)

## [de rand, de vulling] van een letter, als uitsnede `om` van het woord.
func _beelden(i: int, maat: int, stijl: String, om: Rect2i) -> Array[Image]:
	var mijn := _strepen_van(i, maat, stijl)
	if stijl.begins_with("gloed"):
		var licht := gloed(mijn, om)
		return [licht, licht]
	var samen: Array[Rect2i] = []                            # waar letters elkaar vasthouden is geen kant: die loopt om het hele woord
	for k in letters.size(): samen.append_array(strepen(k, maat, "romp") + strepen(k, maat, "tekens"))
	return relief(mijn, om, STIJL[stijl], samen)

## Het licht om een vorm heen: drie ringen, naar buiten steeds zachter.
static func gloed(vorm: Array[Rect2i], om: Rect2i) -> Image:
	var uit := _leeg(om.size, STIJL["gloed"]["vol"])
	for ring: Array in GLOED:
		var licht := _stempel(vorm, om, Color(STIJL["gloed"]["vol"], ring[1]))
		for k in 16: uit.blit_rect_mask(licht, licht, _heel(licht), Vector2i((Vector2.from_angle(k * TAU / 16.0) * ring[0]).round()))
	return uit

## Een vorm van liggende streepjes, met een donkere rand en licht van linksboven; met een `lip` ligt hij juist in het hout. [de rand, de vulling]
## Is de vorm een stuk van iets groters (`samen`), dan loopt hij daar een kunstpixel in door: zo komt er nooit een kier.
static func relief(vorm: Array[Rect2i], om: Rect2i, verf: Dictionary, samen := vorm) -> Array[Image]:
	var rand := _leeg(om.size, verf["rand"])
	if verf.has("lip"):
		var lip := _stempel(vorm, om, verf["lip"])
		rand.blit_rect_mask(lip, lip, _heel(lip), Vector2i(0, 2))
	var donker := _stempel(vorm, om, verf["rand"])
	for stap: Vector2i in [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]: rand.blit_rect_mask(donker, donker, _heel(donker), stap)
	var door: Array[Rect2i] = []
	for s in vorm: door.append(s.grow_individual(1, 0, 1, 0))
	var heel := _stempel(samen, om, Color.WHITE)
	var vul := _stempel(door, om, verf["vol"])
	if verf.has("lip"): vul = _snij(vul, _stempel(door, om, verf["rand"]), heel, Vector2i(0, 2))
	else: vul = _snij(_snij(vul, _stempel(door, om, verf["diep"]), heel, Vector2i(0, -1)), _stempel(door, om, verf["licht"]), heel, Vector2i(1, 1))
	var uit := _leeg(om.size, verf["vol"])
	uit.blit_rect_mask(vul, heel, _heel(vul), Vector2i.ZERO)
	return [rand, uit]

## `op`, maar met `kant` waar de vorm van het woord een stapje verderop ophoudt.
static func _snij(op: Image, kant: Image, samen: Image, stap: Vector2i) -> Image:
	var schuif := _leeg(op.get_size())
	schuif.blit_rect(samen, _heel(samen), stap)
	kant.blit_rect_mask(op, schuif, _heel(op), Vector2i.ZERO)
	return kant
