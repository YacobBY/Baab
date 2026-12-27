# SPDX-License-Identifier: GPL-3.0-or-later
class_name BoekBlad
extends Control
## Een bladzijde van het grote boek (docs/VERHAAL-3.md, "Zo gaat het boek"): oud papier uit een plakboek. Bovenaan een invulhokje zoals op een schrift, daaronder een kartonnetje waar
## de tekening van licht in komt, en dan een gewoon bord, met plakband erop geplakt. Onderaan loopt Stip, en links zit het omgevouwen hoekje. Alles op hele kunstpixels.
##   var b := BoekBlad.maak({"woord": "noer", "standen": ["dof", "dof", "dof"]})      woord "" = er staat nog niemand op      plaatje = wat er in de lijst komt
##   b.size = Vector2(330, 400)      hij legt zichzelf. Is er weinig plaats (het kind schrijft eronder), dan blijft alleen het bord over
##   b.licht()                       de tekening komt omhoog uit het papier      b.licht(true) = zij was er al
##   b.bord                          een Bord, zoals overal      b.gloei = 2      deze letter gloeit      b.kop_aan = 1.0      het kleine woord bovenaan licht op

const PX := PixelVak.PX
const KOP := "ism"                     ## het kleine woord boven elke bladzijde (kern/woorden.json); staat het daar nog niet, dan is het hokje leeg
const KOP_MAAT := 22                   ## op deze maat is het gat in het rondje nog open
const STROOK := 43.0                   ## kunstpixels: onderaan, voor Stip en het hoekje
const HOEK := 27                       ## zo groot is het hoekje
const RUG := 9.0                       ## rechts, waar de bladzijde in de rug verdwijnt
const KRAP := 232.0                    ## is de bladzijde lager, dan staat alleen het bord erop

## Zo ziet het papier eruit. Een plakboek, geen pronkboek: niets van goud, en geen krullen.
const KLEUR := {"papier": Color("f4e8cc"), "vlek": Color("ecdcb9"), "vezel": Color("e9d9b6"), "rand": Color("c9ae7e"), "om": Color("7c5b45"), "vouw": Color("dcc79c"), "schaduw": Color("a88a62"),
	"hokje": Color("fffaf0"), "lijn": Color("a7b9cf"), "karton": Color("2c3263"), "karton_licht": Color("3d467e"), "karton_om": Color("1d2148"), "hoekje": Color("d98f73"), "hoekje_diep": Color("b56a52"),
	"kruimel": Color("b98a55"), "kruimel_diep": Color("8f6340"), "thee": Color("e2c99b")}
const PLAKBAND: Array[Color] = [Color("9cc7b8"), Color("e9b7a0"), Color("d8cf8f"), Color("a9bfe0")]      ## elke bladzijde zijn eigen kleur

var bord: BladBord                     ## null = er staat nog niemand op
var inhoud := {}
var krap := false                      ## alleen het bord staat erop: er is weinig plaats
var kop := ""                          ## het woord in het hokje ...
var kop_stand := "dof"                 ## ... en of het nog slaapt
var kop_aan := 0.0:                    ## zo licht is het nu
	set(w):
		kop_aan = w
		_kop.queue_redraw()
var gloei := -1:
	set(w):
		gloei = w
		if bord != null: bord.gloei = w
var _lijst := Rect2()                  ## in kunstpixels: het kartonnetje ...
var _hokje := Rect2()                  ## ... en het invulhokje
var _plaatje: Platen.Plaat
var _licht := 0.0                      ## hoe ver de tekening al uit het papier is, 0 tot 1
var _licht_doel := 0.0
var _t := 0.0
var _kop := Node2D.new()
var _tekening := Node2D.new()

## Een gewoon bord, maar zijn plaatje komt in de lijst, en een letter die nog slaapt kan gloeien: die mag het kind roepen.
class BladBord extends Bord:
	var gloei := -1:
		set(w):
			gloei = w
			_lagen["letters"].queue_redraw()
	func toon_plaatje(_naam: String, _hoe_lang := INF) -> void: pass
	func _teken_letters() -> void:
		if gloei >= 0 and gloei < _letters.size() and _letters[gloei].stand == "dof":
			var v := _vlak(gloei).grow(8.0)
			var a := 0.55 if Hoofd.rust else 0.5 + 0.28 * sin(_t * 3.6)
			_lagen["letters"].draw_set_transform(Vector2.ZERO)
			_lagen["letters"].draw_texture_rect(TekenLicht.gloed(), v.grow(maxf(v.size.x, v.size.y) * 0.32), false, Color(1.0, 0.86, 0.5, a))
		super()

static func maak(g: Dictionary) -> BoekBlad:
	var b := BoekBlad.new()
	b._neem(g)
	return b

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_kop)
	_kop.draw.connect(_teken_kop)
	_tekening.draw.connect(_teken_licht)
	resized.connect(_leg)

func _neem(g: Dictionary) -> void:
	inhoud = g
	kop = str(g.get("kop", KOP))
	if Woorden.woord(kop).is_empty(): kop = ""
	kop_stand = str(g.get("kop_stand", "dof"))
	var w := Woorden.woord(str(g.get("woord", "")))
	if not w.is_empty():
		bord = BladBord.new()
		bord.mouse_filter = Control.MOUSE_FILTER_IGNORE      # het boek krijgt elke tik eerst: het kan ook een veeg zijn (ui/grootboek.gd)
		bord.ondertitel = str(Staat.instelling("ondertitel", "hokjes"))
		bord.size = Vector2(300, 176)
		add_child(bord)
		var zo: Array = g.get("standen", w["letters"].map(func(_l: Dictionary) -> String: return "goud"))
		if g.get("later", false): bord.zet_los(w.merged({"leesbaar": false, "hokjes": []}, true), Schrift.woord(str(g["woord"])), zo)
		else: bord.zet(str(g["woord"]), zo)
		var naam := str(g.get("plaatje", w.get("plaatje", "")))
		if Platen.heeft("licht", naam): _plaatje = Platen.plaat("licht", naam)
	add_child(_tekening)                                     # de tekening komt uit het papier, en mag over de rand van het bord
	gloei = int(g.get("gloeit", -1))
	if wakker(): licht(true)

## Slaapt er niemand meer?
func wakker() -> bool: return bord != null and bord.stand()["standen"].all(func(s: String) -> bool: return s == "goud")

func licht(meteen := false) -> void:
	_licht_doel = 1.0
	if meteen or Hoofd.rust: _licht = 1.0
	_tekening.queue_redraw()

# ------------------------------------------------------------------ waar alles ligt

func _leg() -> void:
	var b := (size / PX).floor()
	if b.x < 80.0: return
	krap = b.y < KRAP
	var midden := roundf((b.x - RUG) * 0.5)
	var breed := minf(b.x - RUG - 16.0, 336.0)
	var y := 5.0
	_hokje = Rect2(midden - 74.0, y, 148.0, 33.0) if not krap else Rect2()
	var over := b.y - y - 33.0 - 12.0 - STROOK
	var hoog := 98.0 if over > 98.0 + 136.0 else 76.0
	var bord_hoog := clampf(over - hoog, 84.0, 178.0) if not krap else clampf(b.y - 12.0, 84.0, 178.0)
	var lucht := maxf(0.0, over - hoog - bord_hoog) if not krap else 0.0      # een lange telefoon: het bord wat lager, dan kan een duim erbij
	_lijst = Rect2(midden - 58.0, y + 33.0 + 4.0 + roundf(lucht * 0.3), 116.0, hoog) if not krap else Rect2()
	var bord_y := _lijst.end.y + 4.0 + roundf(lucht * 0.3) if not krap else roundf((b.y - bord_hoog) * 0.5)
	if bord != null:
		bord.position = Vector2(midden - roundf(breed * 0.5), bord_y) * PX
		bord.size = Vector2(breed, bord_hoog) * PX
	_tekening.visible = not krap
	_kop.visible = not krap
	for n: CanvasItem in [self, _kop, _tekening]: n.queue_redraw()

## Waar de lijst staat, in eenheden op deze bladzijde.
func lijst() -> Rect2: return Rect2(_lijst.position * PX, _lijst.size * PX)
## Hier onderaan loopt Stip: zo hoog, in eenheden.
func strook() -> float: return (floorf(size.y / PX) - 6.0) * PX
## En zo groot is het hoekje, met de ruimte eromheen voor een vinger.
func hoekje() -> Rect2: return Rect2(0.0, size.y - 60.0, 60.0, 60.0)

func _process(delta: float) -> void:
	if not is_visible_in_tree(): return
	_t += delta
	if _licht != _licht_doel: _licht = move_toward(_licht, _licht_doel, delta * 0.9 if not Hoofd.rust else 1.0)
	elif _licht <= 0.0 or Hoofd.rust: return
	_tekening.queue_redraw()

# ------------------------------------------------------------------ tekenen

## Het papier wordt een keer uitgerekend, als plaatje: honderden vakjes per beeld zijn voor een trage telefoon te veel.
var _papier: ImageTexture
var _van := []                         ## op deze maat
var _beeld: Image
func _draw() -> void:
	var zo := [(size / PX).floor(), krap, bord != null]
	if zo != _van and zo[0].x >= 80.0:
		_van = zo
		_beeld = Image.create_empty(int(zo[0].x), int(zo[0].y), false, Image.FORMAT_RGBA8)
		_beeld.fill(Color(KLEUR["om"], 0.0))
		_teken_papier(zo[0])
		_papier = ImageTexture.create_from_image(_beeld)
		_beeld = null
	if _papier != null: draw_texture_rect(_papier, Rect2(Vector2.ZERO, _papier.get_size() * PX), false)

func _vak(r: Rect2, kleur: Color, hoek := 0) -> void: vul(_beeld, r, kleur, hoek)

## Een vlak met trapjes als hoeken op een plaatje, zoals PixelVak op een doek.
static func vul(beeld: Image, r: Rect2, kleur: Color, hoek := 0) -> void:
	var v := Rect2i(r)
	var trap: Array = PixelVak.TRAP[hoek]
	var n := trap.size()
	for i in n: for y: int in [v.position.y + i, v.end.y - 1 - i]: beeld.fill_rect(Rect2i(v.position.x + trap[i], y, v.size.x - 2 * trap[i], 1), kleur)
	beeld.fill_rect(Rect2i(v.position.x, v.position.y + n, v.size.x, v.size.y - 2 * n), kleur)

func _teken_papier(b: Vector2) -> void:
	var lot := RandomNumberGenerator.new()
	lot.seed = hash(str(inhoud.get("woord", "")))
	_vak(Rect2(Vector2.ZERO, b), KLEUR["om"], 2)
	_vak(Rect2(1, 1, b.x - 1.0, b.y - 2.0), KLEUR["rand"], 1)
	_vak(Rect2(2, 2, b.x - 2.0, b.y - 5.0), KLEUR["papier"], 1)
	for i in int(b.x * b.y / 420.0):                         # vezels in het papier
		_vak(Rect2(floorf(lot.randf_range(4.0, b.x - 22.0)), floorf(lot.randf_range(4.0, b.y - 9.0)), lot.randi_range(3, 9), 1), KLEUR["vezel"])
	if not krap: _teken_thee(Vector2(lot.randf_range(b.x * 0.62, b.x * 0.86), lot.randf_range(4.0, 40.0) if lot.randf() < 0.5 else b.y - 26.0), lot.randf_range(17.0, 23.0))
	for x: Array in [[RUG, "vezel"], [RUG - 3.0, "vlek"], [5.0, "vouw"], [2.0, "rand"]]: _vak(Rect2(b.x - x[0], 2, x[0], b.y - 5.0), KLEUR[x[1]])      # naar de rug toe wordt het donkerder
	_teken_hoekje(b)
	if krap: return
	for i in 5: _teken_kruimel(Vector2(lot.randf_range(HOEK + 14.0, b.x - 18.0), lot.randf_range(b.y - 13.0, b.y - 6.0)).floor(), lot)      # nooit bij een letter
	_teken_lijst()
	if bord == null: return
	var band := PLAKBAND[absi(hash(str(inhoud.get("woord", "")))) % PLAKBAND.size()]
	var o := Rect2(bord.position / PX, bord.size / PX)
	for kant: float in [-1.0, 1.0]:                          # het bord zit met plakband vast
		var x := o.position.x + 22.0 if kant < 0.0 else o.end.x - 22.0
		_teken_plakband(Vector2(x, o.position.y - 1.0), kant, band)

## Een schuin strookje: het steekt onder het bord uit, en de rand is gescheurd.
func _teken_plakband(p: Vector2, kant: float, kleur: Color) -> void:
	for i in 9: _vak(Rect2(p.x - 12.0 + roundf(i * 0.6 * kant) + (i % 2), p.y - 6.0 + i, 24.0 - (i % 2) * 2, 1), kleur.lerp(KLEUR["papier"], 0.12) if i > 0 else kleur.lerp(Color.WHITE, 0.4))

## Waar een glas stond: een kring die niet rond is gebleven.
func _teken_thee(m: Vector2, r: float) -> void:
	for k in 72:
		var h := k / 72.0 * TAU
		if k % 19 > 15: continue
		_vak(Rect2((m + Vector2.from_angle(h) * (r + sin(h * 3.0) * 0.8)).round(), Vector2(2, 1 + k % 2)), KLEUR["thee"].lerp(KLEUR["papier"], 0.25))

## Een kruimel is hoekig, en nooit rond: een stip is hier een lichtje.
func _teken_kruimel(p: Vector2, lot: RandomNumberGenerator) -> void:
	_vak(Rect2(p, Vector2(lot.randi_range(2, 4), 1)), KLEUR["kruimel"])
	_vak(Rect2(p + Vector2(lot.randi_range(0, 1), 1), Vector2(2, 1)), KLEUR["kruimel_diep"])

## Het papier is linksonder omgevouwen: hier sla je om.
func _teken_hoekje(b: Vector2) -> void:
	var y0 := b.y - 3.0 - HOEK
	for i in HOEK + 3:                                       # wat eronder ligt: de volgende bladzijde, in de schaduw
		if y0 + i < b.y - 1.0: _vak(Rect2(0, y0 + i, minf(i + 1.0, HOEK), 1), KLEUR["schaduw"].lerp(KLEUR["vouw"], 0.35 + 0.4 * i / HOEK))
	for i in HOEK:                                           # en de achterkant van deze, met een rand en een glans
		_vak(Rect2(i, y0 + i, HOEK - i, 1), KLEUR["rand"] if i == 0 else KLEUR["hokje"].lerp(KLEUR["vouw"], 0.25 + 0.5 * i / HOEK))
		_vak(Rect2(i, y0 + i, 1, 1), KLEUR["om"])
	_vak(Rect2(HOEK, y0, 1, HOEK), KLEUR["rand"])
	_vak(Rect2(HOEK + 1.0, y0 + 2.0, 1, HOEK - 2.0), KLEUR["vlek"])

## Het kartonnetje, donker, want licht zie je alleen in het donker. Met vier hoekjes zit het vast, zoals een foto.
func _teken_lijst() -> void:
	_vak(_lijst.grow(1.0), KLEUR["karton_om"], 2)
	_vak(_lijst, KLEUR["karton"], 1)
	for x in range(int(_lijst.position.x) + 7, int(_lijst.end.x) - 9, 6): for y: float in [_lijst.position.y + 4.0, _lijst.end.y - 5.0]: _vak(Rect2(x, y, 3, 1), KLEUR["karton_licht"])
	for y in range(int(_lijst.position.y) + 7, int(_lijst.end.y) - 8, 6): for x: float in [_lijst.position.x + 4.0, _lijst.end.x - 5.0]: _vak(Rect2(x, y, 1, 3), KLEUR["karton_licht"])
	for hoek: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
		for i in 11:
			var breed := 11.0 - i
			var y := _lijst.position.y - 2.0 + i if hoek.y == 0.0 else _lijst.end.y + 1.0 - i
			_vak(Rect2(_lijst.position.x - 2.0 if hoek.x == 0.0 else _lijst.end.x + 2.0 - breed, y, breed, 1), KLEUR["hoekje"] if i < 9 - int(hoek.y) * 2 else KLEUR["hoekje_diep"])

func _teken_kop() -> void:
	if krap: return
	var ci := _kop.get_canvas_item()
	var vak := func(r: Rect2, kleur: Color, hoek := 0) -> void: PixelVak._vorm(ci, Rect2(r.position * PX, r.size * PX), kleur, hoek)
	vak.call(_hokje, KLEUR["rand"], 3)
	vak.call(_hokje.grow(-1.0), KLEUR["hokje"].lerp(Color("ffe9a8"), kop_aan), 2)
	vak.call(Rect2(_hokje.position.x + 5.0, _hokje.position.y + 4.0, _hokje.size.x - 10.0, 1), KLEUR["vlek"])
	var regel := _hokje.end.y - 9.0
	var tot := _hokje.end.x - 9.0
	if kop != "":
		var s := Schrift.woord(kop)
		var p := s.beeld(KOP_MAAT, "goud" if kop_stand == "goud" else "dof")
		var k := s.kader()
		var op := Vector2(tot - p.get_width(), regel - roundf(k.end.y * KOP_MAAT) - p.get_height() + 3.0).max(Vector2(0.0, _hokje.position.y + 1.0))
		_kop.draw_texture_rect(p, Rect2(op * PX, p.get_size() * PX), false)
		tot = op.x - 5.0
	var x := _hokje.position.x + 9.0                         # en daarnaast een lijntje om iets op te schrijven
	while x < tot - 2.0:
		vak.call(Rect2(x, regel, 4, 1), KLEUR["lijn"])
		x += 6.0

## De tekening staat op de onderkant van de lijst. Zij komt van onderen, klein, en zweeft dan een beetje.
func _teken_licht() -> void:
	if krap or _licht <= 0.0 or _plaatje == null: return
	var d := smoothstep(0.0, 1.0, _licht)
	var m := _plaatje.maat()
	var s := (1.0 if _lijst.size.y > 90.0 else 0.75) * lerpf(0.5, 1.0, d)
	var zweef := 0.0 if Hoofd.rust else roundf(sin(_t * 1.6) * 1.5) * d
	var midden := Vector2(_lijst.get_center().x, _lijst.end.y - 4.0 - m.y * s * 0.5) * PX
	var straal := 78.0 * d
	_tekening.draw_set_transform(Vector2.ZERO)
	_tekening.draw_texture_rect(TekenLicht.gloed(), Rect2(midden - Vector2(straal, straal), Vector2(straal, straal) * 2.0), false, Color(1.0, 0.86, 0.5, 0.4 * d))
	_tekening.draw_set_transform(Vector2(_lijst.get_center().x, _lijst.end.y - 3.0 + roundf((1.0 - d) * 6.0) + zweef) * PX, 0.0, Vector2(s, s) * PX)
	_tekening.draw_texture(_plaatje.tex, Vector2(-roundf(m.x * 0.5), -m.y), Color(1, 1, 1, minf(1.0, d * 1.4)))
