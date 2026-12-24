# SPDX-License-Identifier: GPL-3.0-or-later
class_name Bootje
extends Node2D
## Een zeilbootje met een letter op het zeil. Hangt in het toneel van de wereld: alle maten zijn kunstpixels, position = het voetpunt op de waterlijn.
##   var b := Bootje.maak("baa", kade["boot"])     b.lading = "verf"     b.wakker = true (met lichtje)     await b.vaar(punten, 3.0)     b.doek = false
## Ver weg is het klein: "maat" in de gegevens (0.5 = half zo groot). Vaart het naar een punt [x, y, maat], dan groeit het onderweg.
##   b.zet_groot(0.7)                              zijn zeil bolt op tot zeven tiende van de gewone grootte: dan is de letter ook van ver te lezen. 0 = weer gewoon

const TUIG := [-21.0, 22.0]            ## zo ver steekt het zeil met zijn ra uit, links en rechts van het voetpunt
const LAMP := [15.0, -31.0, 19.0, -38.0]      ## 's nachts hangt er een lantaarn half voor het zeil. Links en boven begint zijn dakje, en rechts daarvan en daarboven zijn schijnsel

var letter := ""
var lading := "leeg"
var doek := true                       ## er ligt een doek over de lading
var wakker := false                    ## heeft de letter zijn lichtje?
var gegevens := {}
var maat := 1.0                        ## 1 = gewoon; kleiner = verder weg
var groot := 0.0                       ## zo groot is het zeil als het opbolt; nooit kleiner dan het bootje zelf. 0 = het bolt niet
var _t := 0.0

static func maak(letter_: String, gegevens_: Dictionary) -> Bootje:
	var b := Bootje.new()
	b.letter = letter_
	b.gegevens = gegevens_
	b.maat = float(gegevens_.get("maat", 1.0))
	b._t = randf() * 4.0
	b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return b

func _process(delta: float) -> void:
	_t += delta
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if maat == 1.0 else CanvasItem.TEXTURE_FILTER_LINEAR      # verkleind vallen er anders beeldpunten weg
	queue_redraw()

func _beeldje() -> int: return int(_t * 1000.0 / float(gegevens["ms"])) % gegevens["deint"].size() if not Hoofd.rust else 0
func _plaat() -> Platen.Plaat: return Platen.plaat("bootjes", "boot/%s#%d" % ["doek" if doek and not lading in ["leeg", "nacht", "ver", "nacht_ver"] else _wat(), _beeldje()])
## In beeld/bootjes staan ook twee kleine tekeningen voor in de verte. Daar past geen letter op het zeil: is dit bootje klein, dan is het toch de gewone tekening.
func _wat() -> String: return {"ver": "leeg", "nacht_ver": "nacht"}.get(lading, lading) if maat != 1.0 else lading

## Waar de lading ligt, en het midden van het zeil, in kunstpixels van de plek.
func dek() -> Vector2: return position + _punt("doek") * maat
func zeil() -> Vector2: return position + _op_het_zeil(_punt("zeil"))
func _punt(naam: String) -> Vector2: return Vector2(gegevens[naam][0], gegevens[naam][1])

## Hoe groot het zeil nu is, en van waar tot waar het reikt met zijn ra als het zo ver opbolt.
func zeil_maat() -> Vector2: return Vector2(gegevens["zeil_breed"], gegevens["zeil_hoog"]) * _zeil_schaal()
func _zeil_schaal() -> float: return maxf(maat, groot)
func reikt(schaal: float) -> Vector2: return Vector2(TUIG[0], TUIG[1]) * maxf(maat, schaal) + Vector2(position.x, position.x)

## Hieronder begint de romp: het zeil groeit vanaf hier omhoog.
func _voet_van_zeil() -> Vector2: return _punt("zeil") + Vector2(0.0, float(gegevens["zeil_hoog"]) * 0.5 + 1.0)
func _op_het_zeil(p: Vector2) -> Vector2: return _voet_van_zeil() * maat + (p - _voet_van_zeil()) * _zeil_schaal()

## Nu even niet aan de beurt: dan valt een ander bootje meer op.
func demp(ja: bool) -> void:
	var naar := Color(0.62, 0.65, 0.78) if ja else Color.WHITE
	if Hoofd.rust or not is_inside_tree(): self_modulate = naar
	elif self_modulate != naar: create_tween().tween_property(self, "self_modulate", naar, 0.25)

var _bol: Tween
func zet_groot(schaal: float) -> void:
	var naar := schaal if schaal > maat else 0.0
	if _bol != null: _bol.kill()
	if Hoofd.rust or not is_inside_tree() or naar == groot:
		groot = naar
		return
	_bol = create_tween()
	_bol.tween_property(self, "groot", maxf(maat, naar), 0.35).from(maxf(maat, groot)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_bol.tween_callback(func() -> void: groot = naar)

func vlak() -> Rect2:
	var q := _plaat()
	var heel := Rect2(position + q.schuif * maat, q.maat() * maat)
	return heel if groot <= maat else heel.merge(Rect2(position + _op_het_zeil(Vector2(TUIG[0], q.schuif.y)), Vector2((TUIG[1] - TUIG[0]) * _zeil_schaal(), 1.0)))

func _draw() -> void:
	var q := _plaat()
	if maat == 1.0: draw_texture_rect(q.tex, Rect2(q.schuif, q.maat()), false)
	else:
		if groot <= maat:                                    # ver weg
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * maat)
			draw_texture_rect(q.tex, Rect2(q.schuif, q.maat()), false)
		else: _teken_bol(q)
		draw_set_transform(_op_het_zeil(_punt("zeil")), 0.0, Vector2.ONE * _zeil_schaal())
	var t := _letter(letter, wakker, _ruimte())
	draw_texture(t, ((_punt("zeil") if maat == 1.0 else Vector2.ZERO) + Vector2(0, gegevens["deint"][_beeldje()]) - t.get_size() * 0.5).round())

## Het zeil bolt op: dat staat er groter, met de romp en de lantaarn klein, en ervoor.
func _teken_bol(q: Platen.Plaat) -> void:
	var v := _voet_van_zeil().y
	var half := Vector2(gegevens["zeil_breed"] * 0.5, 0.0)
	var heel := Rect2(q.schuif, q.maat())
	var deint: float = gegevens["deint"][_beeldje()]
	var dak: float = LAMP[1] + deint
	var schijn: float = LAMP[3] + deint
	var lamp := _wat() == "nacht"
	_stuk(q, Vector2(heel.position.x, v), Vector2(LAMP[0] if lamp else heel.end.x, heel.end.y), false)
	if lamp:
		_stuk(q, heel.position, Vector2(LAMP[0], v + 1.0), true)
		_stuk(q, Vector2(LAMP[0], heel.position.y), Vector2(heel.end.x, schijn), true)
		_stuk(q, Vector2(LAMP[0], schijn), Vector2(LAMP[2], dak), true)
		_stuk(q, Vector2(LAMP[0], dak), Vector2(LAMP[2], v + 1.0), true, true)      # deze hoek zit achter de lantaarn: dan maar de andere, gespiegeld
	else: _stuk(q, heel.position, Vector2(heel.end.x, v + 1.0), true)
	_stuk(q, Vector2(_punt("zeil").x, v + 1.0) - half, Vector2(_punt("zeil").x, v + 3.0) + half, true)      # de onderrand van het zeil
	if not lamp: return
	_stuk(q, Vector2(LAMP[2], schijn), Vector2(heel.end.x, dak), false)
	_stuk(q, Vector2(LAMP[0], dak), heel.end, false)

## Een stuk van het beeldje, van hier tot daar (kunstpixels vanaf het voetpunt), zo groot als het zeil of als de romp. `anders`: wat er aan de andere kant van het zeil zit.
func _stuk(q: Platen.Plaat, van: Vector2, tot: Vector2, zeil_: bool, anders := false) -> void:
	var uit := Rect2(van - q.schuif, tot - van)
	if anders: uit.position.x = 2.0 * _punt("zeil").x - tot.x + 1.0 - q.schuif.x
	var s := _zeil_schaal() if zeil_ else maat
	var hier := Vector2(tot.x, van.y) if anders else van
	draw_set_transform(_op_het_zeil(hier) if zeil_ else hier * maat, 0.0, Vector2(-s if anders else s, s))
	draw_texture_rect_region(q.tex, Rect2(Vector2.ZERO, uit.size), uit)

## Zoveel kunstpixels is er voor de letter. Zit zijn lichtje erboven, dan krijgt hij wat meer hoogte: anders wordt Noen zo klein dat zijn kom dichtloopt, en is het geen nest meer. In
## het midden, waar hij staat, is het zeil 26 hoog.
func _ruimte() -> Vector2i: return Vector2i(int(gegevens["zeil_breed"]) - 4, int(gegevens["zeil_hoog"]) + (2 if Woorden.letter(letter).get("waar", "") == "boven" else -2))

static var _letters := {}
## De grootste letter die op het zeil past. Slaapt hij, dan is hij grijspaars in plaats van goud, en is zijn lichtje weg.
static func _letter(l: String, wakker_: bool, ruimte: Vector2i) -> Texture2D:
	var breed := ruimte.x
	var hoog := ruimte.y
	var sleutel := [l, wakker_, breed, hoog]
	if not _letters.has(sleutel):
		var h := 30.0
		var b := TekenLicht.goud_beeld(l + "_los", h)
		if b.get_width() > breed or b.get_height() > hoog: h = minf(h, ceilf(h * minf(float(breed) / b.get_width(), float(hoog) / b.get_height())) + 2.0)      # vast een eind in de goede richting
		while h > 8.0:
			b = TekenLicht.goud_beeld(l + "_los", h)
			if b.get_width() <= breed and b.get_height() <= hoog: break
			h -= 1.0
		_letters[sleutel] = ImageTexture.create_from_image(b if wakker_ else _dof(TekenLicht.goud_beeld(l + "_los", h, false)))
	return _letters[sleutel]

static func _dof(b: Image) -> Image:
	for y in b.get_height(): for x in b.get_width():
		var k := b.get_pixel(x, y)
		if k.a > 0.0: b.set_pixel(x, y, Color("8f8aa6").lerp(Color("6d6785"), 1.0 - k.get_luminance()))
	return b

## Vaart langs deze punten (kunstpixels), rustig aan aan het begin en het eind.
func vaar(weg: Array, s: float) -> void:
	var eind := Vector2(weg[-1][0], weg[-1][1])
	var was := maat
	var wordt := float(weg[-1][2]) if weg[-1].size() > 2 else maat
	if not Hoofd.rust:
		var baan := Curve2D.new()
		baan.add_point(position)
		for p: Array in weg: baan.add_point(Vector2(p[0], p[1]))
		var lang := baan.get_baked_length()
		var t := create_tween()
		t.tween_method(func(d: float) -> void:
			position = baan.sample_baked(lang * d, true)
			maat = lerpf(was, wordt, d), 0.0, 1.0, s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await t.finished
	position = eind
	maat = wordt

var _hop: Tween
## Een sprongetje, en weer op dezelfde waterlijn, hoe vaak je ook tikt.
func hop() -> void:
	if Hoofd.rust: return
	if _hop != null and _hop.is_running(): return
	_hop = create_tween()
	for h: float in [-3.0, 0.0, -1.5, 0.0]: _hop.tween_property(self, "position:y", position.y + h, 0.09)
