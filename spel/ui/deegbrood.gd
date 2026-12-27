# SPDX-License-Identifier: GPL-3.0-or-later
class_name DeegBrood
extends LetterFiguur
## Een letter van deeg of van brood, en een grappig broodje (docs/VERHAAL-5.md, "Zo gaat strooien"). Brood leeft: het heeft ogen, en stuitert zoals elke letter met ogen. Deeg niet.
##   DeegBrood.deeg("chaa_los", 70.0)            een romp van deeg, zonder lichtjes en zonder ogen
##   DeegBrood.brood("chaa", 70.0)               dezelfde, gebakken: goudbruin, met zijn lichtjes die licht geven
##   DeegBrood.brood("dhaal", 70.0, lijnen)      in de vorm die het kind schreef (wat het tekenvlak gaf)
##   DeegBrood.grap("krab", 2, 70.0)             een krab, vis, schildpad of gans, met zoveel lichtjes als knopen of schubben
## (0, 0) is het midden. `slaapt` = zijn ogen zijn dicht.

const DEEG := {"rand": Color("b58a5a"), "diep": Color("e2c598"), "vol": Color("f5e4c3"), "licht": Color("fffbf0")}
const BROOD := {"rand": Color("5f3115"), "diep": Color("b3642c"), "vol": Color("dc954a"), "licht": Color("ffdc9a")}
const DIKKER := 14.5                   ## halve dikte, in letterhonderdsten: deeg is boller dan een gouden letter
const GRAPPEN := ["krab", "vis", "schildpad", "gans"]

var soort := "brood"                   ## "deeg", "brood" of een van de GRAPPEN
var _lijnen: Array = []                ## de streken van het kind; leeg = uit letters.json
var _aantal := 0

static func deeg(teken: String, hoog_: float) -> DeegBrood: return _nieuw("deeg", Schrijver.letter(teken), hoog_)
static func brood(letter_: String, hoog_: float, lijnen: Array = []) -> DeegBrood: return _nieuw("brood", letter_, hoog_, lijnen)
static func grap(welke: String, lichtjes_: int, hoog_: float) -> DeegBrood: return _nieuw(welke, "", hoog_, [], lichtjes_)

static func _nieuw(soort_: String, letter_: String, hoog_: float, lijnen := [], aantal := 0) -> DeegBrood:
	var b := DeegBrood.new()
	b.soort = soort_
	b.letter = letter_
	b.hoog = hoog_
	b._lijnen = lijnen
	b._aantal = aantal
	b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if soort_ != "deeg": b.add_to_group("letterfiguur")
	b._bouw()
	return b

func _bouw() -> void:
	if not _lijnen.is_empty(): return _reken_uit()
	var sleutel := "%s %s %s %d" % [soort, letter, hoog, _aantal]
	if not _gemaakt.has(sleutel):
		_reken_uit()
		_gemaakt[sleutel] = {"_om": _om, "_platen": _platen, "_dicht": _dicht, "_punten": _punten, "_kop": _kop, "_mond": _mond, "_dik": _dik}
	for naam: String in _gemaakt[sleutel]: set(naam, _gemaakt[sleutel][naam])

func _reken_uit() -> void:
	var stukjes: Array[Rect2i] = []
	if soort in GRAPPEN: stukjes = _grap()
	else:
		var s := hoog / 102.0 / PX
		var t := letter + "_los"
		var p := {"romp": Schrijver.romp(t) as Array, "lichtjes": Schrijver.puntjes(t)} if _lijnen.is_empty() else LetterPlant.pas(letter, _lijnen)
		_dik = maxi(3, roundi(DIKKER * s))
		var eerste := PackedVector2Array()
		for l: PackedVector2Array in p["romp"]:
			var fijn := Schrijver.verdeel(Transform2D(0.0, Vector2(s, s), 0.0, Vector2.ZERO) * l, maxi(2, ceili(Schrijver.lengte(l) * s)))
			for q in fijn: _stip(stukjes, q)
			if eerste.is_empty(): eerste = fijn
		for q: Vector2 in p["lichtjes"]: _punten.append(q * s)
		var gewoon := _dik
		_dik = maxi(3, roundi(DIK * s))                      # zijn ogen en lichtjes zijn zo groot als bij elke letter
		_zet_gezicht(t, eerste)
		if soort != "deeg": _dik = mini(_dik + 1, gewoon)
	_om = stukjes[0]
	for q in stukjes: _om = _om.merge(q)
	if soort != "deeg": for q in _punten: _om = _om.merge(Rect2i(Vector2i(q.floor()), Vector2i.ONE).grow(_dik + 2))
	_om = _om.grow(2)
	var ruim := _om.grow(9)
	var b := Schrift.relief(stukjes, ruim, DEEG if soort == "deeg" else BROOD)
	b[0].blit_rect_mask(b[1], b[1], Rect2i(Vector2i.ZERO, ruim.size), Vector2i.ZERO)
	_korst(b[0], b[1])
	_platen = {"goud": ImageTexture.create_from_image(b[0]), "gloed": ImageTexture.create_from_image(Schrift.gloed(stukjes, ruim))}
	_platen["bleek"] = _platen["goud"]
	_dicht = BitMap.new()
	_dicht.create_from_image_alpha(b[0], 0.5)

## Meel op het deeg, en een korst met lichte vlekken op het brood. Steeds dezelfde: het zaadje is zijn vorm.
func _korst(b: Image, vul: Image) -> void:
	var lot := RandomNumberGenerator.new()
	lot.seed = hash(soort + letter)
	for i in b.get_width() * b.get_height() / 34:
		var p := Vector2i(lot.randi() % b.get_width(), lot.randi() % b.get_height())
		if vul.get_pixelv(p).a < 0.5 or p.x + 1 >= b.get_width() or vul.get_pixel(p.x + 1, p.y).a < 0.5: continue
		var kleur := Color("ffffff") if soort == "deeg" else Color("f3bd72") if lot.randf() < 0.6 else Color("c4762f")
		b.set_pixelv(p, kleur)
		if lot.randf() < 0.5: b.set_pixel(p.x + 1, p.y, kleur)

# ------------------------------------------------------------------ grappige broodjes

static func _bol(uit: Array[Rect2i], x: float, y: float, rx: float, ry: float) -> void:
	for k in range(-int(ry), int(ry) + 1):
		var b := int(rx * sqrt(maxf(0.0, 1.0 - k * k / ((ry + 0.4) * (ry + 0.4)))))
		uit.append(Rect2i(roundi(x) - b, roundi(y) + k, b * 2 + 1, 1))
static func _worst(uit: Array[Rect2i], a: Vector2, b: Vector2, r: float) -> void:
	for i in 13: _bol(uit, lerpf(a.x, b.x, i / 12.0), lerpf(a.y, b.y, i / 12.0), r, r)

func _grap() -> Array[Rect2i]:
	var u: Array[Rect2i] = []
	var s := hoog / 70.0
	_dik = maxi(3, roundi(3.6 * s))
	var plek: Array = []
	match soort:
		"krab":
			for kant: float in [-1.0, 1.0]:
				for i in 3: _worst(u, Vector2(kant * (9 + i * 4), 5) * s, Vector2(kant * (16 + i * 5), 15 - i * 3) * s, 2.0 * s)
				_worst(u, Vector2(kant * 15, -2) * s, Vector2(kant * 23, -11) * s, 2.6 * s)
				_bol(u, kant * 24 * s, -15 * s, 4.6 * s, 5.4 * s)
				_bol(u, kant * 18 * s, -18 * s, 3.0 * s, 4.0 * s)
			_bol(u, 0, 1 * s, 18 * s, 11 * s)
			_kop = Vector2(0, -8) * s
			_mond = Vector2(0, -1) * s
			plek = [[Vector2(0, 6)], [Vector2(-7, 5), Vector2(7, 5)], [Vector2(-10, 3), Vector2(0, 7), Vector2(10, 3)]]
		"vis":
			_bol(u, -3 * s, 0, 19 * s, 12 * s)
			_worst(u, Vector2(14, 0) * s, Vector2(25, -9) * s, 3.6 * s)
			_worst(u, Vector2(14, 0) * s, Vector2(25, 9) * s, 3.6 * s)
			_worst(u, Vector2(-4, -10) * s, Vector2(6, -14) * s, 3.4 * s)
			_kop = Vector2(-13, -4) * s
			_mond = Vector2(-15, 4) * s
			plek = [[Vector2(4, 0)], [Vector2(1, 0), Vector2(11, 0)], [Vector2(0, 4), Vector2(5, -5), Vector2(11, 3)]]
		"schildpad":
			_bol(u, 0, 0, 18 * s, 12 * s)
			_bol(u, 0, -3 * s, 15 * s, 13 * s)
			for x: float in [-12.0, 11.0]: _worst(u, Vector2(x, 9) * s, Vector2(x * 1.15, 14) * s, 3.6 * s)
			_worst(u, Vector2(-16, 2) * s, Vector2(-24, -5) * s, 4.0 * s)
			_bol(u, -25 * s, -8 * s, 7 * s, 6.5 * s)
			_worst(u, Vector2(17, 5) * s, Vector2(23, 8) * s, 1.8 * s)
			_kop = Vector2(-25, -10) * s
			_mond = Vector2(-26, -4) * s
			plek = [[Vector2(2, -3)], [Vector2(-5, -3), Vector2(8, -3)], [Vector2(-7, 0), Vector2(1, -8), Vector2(9, 0)]]
		_:
			_bol(u, 5 * s, 7 * s, 17 * s, 10 * s)
			_worst(u, Vector2(18, 4) * s, Vector2(25, -3) * s, 3.4 * s)
			_worst(u, Vector2(-7, 5) * s, Vector2(-11, -14) * s, 4.4 * s)
			_bol(u, -12 * s, -17 * s, 7 * s, 6.4 * s)
			_worst(u, Vector2(-17, -15) * s, Vector2(-25, -13) * s, 2.4 * s)
			for x: float in [0.0, 9.0]: _worst(u, Vector2(x, 16) * s, Vector2(x - 3, 20) * s, 2.0 * s)
			_kop = Vector2(-12, -19) * s
			_mond = Vector2(-12, -11) * s
			plek = [[Vector2(4, 7)], [Vector2(-1, 7), Vector2(10, 7)], [Vector2(-3, 7), Vector2(5, 7), Vector2(13, 7)]]
	for p: Vector2 in plek[clampi(_aantal, 1, 3) - 1]: _punten.append(p * s)
	return u

# ------------------------------------------------------------------ tekenen

func _process(delta: float) -> void:
	if soort == "deeg": return
	super(delta)

func _draw() -> void:
	if soort == "deeg":
		draw_texture_rect(_platen["goud"], Rect2((Vector2(_om.position) - Vector2(9, 9) - _midden()) * PX, _platen["goud"].get_size() * PX), false)
		return
	super()

