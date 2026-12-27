# SPDX-License-Identifier: GPL-3.0-or-later
class_name Paneel
extends Control
## Wat er onder de plek staat: het hoofd van wie praat met een ballon, en de tas: de speldjes van de letters die thuis zijn, en wat je bij je hebt.
## Op een tablet en een korte telefoon staat de ballon naast het hoofd, met de tas eronder op een rij. Op een lange telefoon is er meer plaats (`lang()`): dan gaat de ballon met
## grotere letters over de hele breedte, en staat de tas in twee rijen naast een groter hoofd: eerst de speldjes, dan de spullen.
##   p.zeg("stip", "blij", "Hoi! Ik ben Stip.")     p.zeg_klank("baab")     de ballon in de kleur van de hokjes: zo zeg je het
##   p.leg()                                        zet de tas zoals Staat hem kent
##   await p.vang(plaat, van, "verf")               iets vliegt met een boog naar de tas      await p.werp(plaat, naar, "pet")   en eruit
##   var meer := p.leg_onder(maat, 120.0)           onderaan het scherm, zo hoog als nodig; en zoveel kunstpixels kan de plek dan naar boven doorlopen (0 tot 120)
##   await p.speld("baa", van)                      een letter wordt een speldje
##   p.gloei(["briefje"])                           dit gloeit in de tas: het verhaal wacht tot het kind erop tikt (r.tik("tas:briefje"))
## Vanaf verhaal 2 staan de letters in twee rijen, ook als het in een zou passen: onderaan die van dit verhaal, erboven die van verhaal 1, en dan de spullen (hoogstens drie). Op een lange
## telefoon liggen die op een eigen rij daarboven. Zo is de balk een heel hoofdstukje lang even hoog.
## Heeft het kind zijn boekje (verhaal 3), dan zitten de letters van eerdere verhalen daarin: onderaan liggen alleen die van nu, en erboven het boekje en de spullen.
##   p.boekje_open("taa")      p.boekje_dicht()     het boekje gaat open over de onderste rij heen, bij de bladzijde van deze letter ("" = waar het was). hup("speld/taa") doet dat ook

signal getikt(wat: String)             ## "ballon", "oor", "deur", "speldje:<letter>" of "tas:<ding>"
signal andere_hoogte()                 ## er kwam een rij bij, of er ging er een weg

const HOOG := 160.0                    ## minstens zo hoog: ballon en tas
const HOOG_RUIM := 182.0               ## ... op een tablet
const HOOG_LANG := [204.0, 216.0]      ## ... en op een lange telefoon: minstens, en hoogstens; wat er dan nog over is wordt meer plek
const RIJ := 56.0                      ## de tas
const RIJ_ERBIJ := 46.0                ## de spullen, als ze niet meer naast de speldjes passen
const HOOFD := Vector2(88, 88)
const GROOT := PixelVak.PX             ## zoveel groter is het hoofd als er plaats is: dan is een beeldpunt van het portret net zo groot als een van de plek
const BALLON_LANG := 93.0              ## twee regels
const LETTERS := {"kort": [26, 22], "ruim": [30, 26], "lang": [30, 26]}      ## zo groot zijn de letters in de ballon; past de zin zo niet, dan de volgende. (Elke maat kost geheugen: houd het bij deze)
const KLANK := {"kort": 38, "ruim": 46, "lang": 46}
const REGEL := -3                      ## eenheden tussen twee regels: Andika is ruim
const VAK := 46.0                      ## zo passen er vijf naast de twee knoppen; waar je op tikt is wat ruimer
const TUSSEN := 2.0
const KRAP := 30.0                     ## zo dicht mogen de spullen op elkaar: ze liggen dan een klein stukje over elkaar. Een speldje heeft altijd zijn hele vak
const NAAST_DE_STIP := 19.0            ## beeldpunten van haar portret: links zit de gouden stip aan de staart van Stip. Daar komt geen speldje onder, anders is hij het puntje van die letter
const NOG_EENS := 3.0                  ## s: zo lang telt een tweede tik op de weg terug
const GLOEI := Color("ffd55e")

var hoofd := PratendPortret.new()
var _ballon := Ballon.new()
var _tekst := Label.new()
var _rij := Control.new()              ## de speldjes en de spullen, elk in een Vakje; (0, 0) is waar het eerste speldje ligt
var _twee := false                     ## de spullen liggen op een eigen rij
var _stap := VAK + TUSSEN              ## zoveel ligt het ene speldje naast het andere ...
var _krap := VAK + TUSSEN              ## ... en het ene ding
var _rij_op := -RIJ_ERBIJ              ## en zoveel lager liggen de spullen, als ze een eigen rij hebben
var _boven := -1                       ## vanaf verhaal 2: zoveel letters van verhaal 1 liggen er op de rij erboven. -1 = er is maar een rij letters
var _gloeit: Array = []                ## wat er in de tas gloeit
var _plaats := 0.0                     ## eenheden: zoveel is er naast de ballon vrij voor de knoppen van het slot
var _onderweg := 0                     ## zoveel spullen vliegen er nu naar de tas: daar is al plaats voor
var _oor := Knopje.maak("oor", "oor")
var _deur := Knopje.maak("deur", "terug")
var _letter := FontVariation.new()     ## de leesletter, zonder de hoge regels van de Arabische die erachter staat (hoofd.gd)
var vrij := 0.0:                       ## zoveel ruimte is er onder de plek, zonder de veegbalk (leg_onder)
	set(w):
		if w == vrij: return
		vrij = w
		if is_inside_tree(): _leg_uit()
var _luister := 0.0                    ## 0 tot 1: hoe open het oor staat
var _gezegd := []                      ## wie, gevoel, tekst: wat er het laatst in de ballon stond
var _zin := ""                         ## en dit staat er nu in ...
var _is_klank := false                 ## ... een Arabisch woord in gewone letters
var _weg_s := 0.0                      ## s: zo lang nog wacht de weg terug op een tweede tik
var _boekje: Control                   ## je boekje, open (ui/boekje.gd); null = dicht
var _blz := 0                          ## daar was het de vorige keer
var boekje_mist := Callable()          ## f() -> String: deze letter van het boekje staat nu groot in beeld: dan blijft het open
var luistert := false:
	set(w):
		luistert = w
		hoofd.luistert = w

## Een knop met een plaatje uit beeld/spul.
class Knopje extends Button:
	var _naam := ""
	static func maak(naam_: String, plaat: String) -> Knopje:
		var k := Knopje.new()
		k.name = naam_
		k.theme_type_variation = "Rond"
		k.custom_minimum_size = Vector2(48, 48)
		k.size = Vector2(48, 48)
		k.focus_mode = Control.FOCUS_NONE
		k.zet(plaat)
		return k
	func zet(plaat: String) -> void:
		if plaat == _naam: return
		_naam = plaat
		queue_redraw()
	func _draw() -> void:
		if not Platen.heeft("spul", "knop/" + _naam): return
		var q := Platen.plaat("spul", "knop/" + _naam)
		var m := q.maat() * PixelVak.PX
		draw_texture_rect(q.tex, Rect2(((size - m) * 0.5 - Vector2(0, 2)).round() + Vector2(0, 2.0 if button_pressed else 0.0), m), false)

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hoofd.zet("stip")
	_ballon.links = true
	_ballon.punt = 0.45
	_ballon.add_theme_stylebox_override("panel", PixelVak.maak(Stijl.PAPIER, Stijl.RAND, Vector2(12, 4), 2))
	_ballon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tekst.theme_type_variation = "Dier"
	_tekst.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tekst.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_letter.base_font = Stijl.LEES
	_tekst.add_theme_font_override("font", _letter)
	_tekst.add_theme_constant_override("line_spacing", REGEL)
	_tekst.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ballon.add_child(_tekst)
	_rij.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for n: Control in [hoofd, _ballon, _rij, _oor, _deur]: add_child(n)
	_oor.pressed.connect(func() -> void: getikt.emit("oor"))
	_deur.pressed.connect(func() -> void: getikt.emit("deur"))
	_ballon.hide()

func _ready() -> void:
	resized.connect(_leg_uit)
	Staat.veranderd.connect(leg)
	Oor.toestand.connect(func(_n: String) -> void: _zet_oor())
	leg()
	_zet_oor()
	_leg_uit()

## Hoe de balk eruitziet als hij zo breed is, en er zoveel vrij is onder de plek.
static func soort(breed: float, vrij_: float) -> String: return "ruim" if breed >= Scherm.TABLET else "lang" if vrij_ >= HOOG_LANG[0] else "kort"
static func hoog(breed: float, vrij_ := 0.0) -> float: return {"kort": HOOG, "ruim": HOOG_RUIM, "lang": minf(vrij_, HOOG_LANG[1])}[soort(breed, vrij_)]
## Zoveel eenheden van de vrije ruimte heeft de balk niet nodig: daar komt meer plek.
static func over(breed: float, vrij_: float) -> float: return vrij_ - HOOG_LANG[1] - _derde_rij() if soort(breed, vrij_) == "lang" else 0.0
static func _derde_rij() -> float: return RIJ_ERBIJ if rijen().size() > 1 else 0.0

func lang() -> bool: return soort(size.x, vrij) == "lang"
func nodig(breed: float) -> float: return hoog(breed, vrij) + (_derde_rij() if soort(breed, vrij) == "lang" else _tweede_rij())
func _tweede_rij() -> float: return RIJ_ERBIJ if _twee or rijen().size() > 1 else 0.0

## Legt de balk onderaan een scherm van deze maat, onder een plek van 270 bij 360 kunstpixels die nog zoveel kunstpixels naar boven door kan lopen (`lucht`). Geeft hoeveel
## daarvan er te zien moet zijn: de plek komt zoveel lager.
func leg_onder(scherm: Vector2, lucht := 0.0) -> float:
	var px := scherm.x / 270.0
	vrij = scherm.y - 360.0 * px - Hoofd.randen[3]
	var meer := clampf(floorf(over(scherm.x, vrij) / px), 0.0, lucht)
	var h := maxf(nodig(scherm.x), vrij - meer * px) + Hoofd.randen[3]
	position = Vector2(0.0, scherm.y - h)
	size = Vector2(scherm.x, h)
	return meer

func _leg_uit() -> void:
	var r := Hoofd.randen
	var b := Rect2(r[0], 0.0, size.x - r[0] - r[2], size.y - r[3])
	var hoe := soort(size.x, vrij)
	var px := GROOT if hoe != "kort" else 1.0
	hoofd.maat(px)
	hoofd.size = HOOFD * px
	_ballon.links = hoe != "lang"
	_ballon.boven = false
	_ballon.punt = 0.45 if hoe != "lang" else 0.17
	if hoe == "lang": _leg_lang(b)
	else: _leg_naast(b, hoe == "ruim")
	if _is_klank: _pas_klank()
	else: _pas_letters()
	_deel_in()
	queue_redraw()

## De ballon naast het hoofd, en eronder de tas met de twee knoppen.
func _leg_naast(b: Rect2, ruim: bool) -> void:
	var boven := b.size.y - RIJ - 4.0 - _tweede_rij()
	hoofd.position = Vector2(b.position.x + 2.0, maxf(2.0, (boven - hoofd.size.y) * 0.5 + 2.0)).round()
	var x := hoofd.position.x + hoofd.size.x + 6.0
	var h := 106.0 if ruim else 94.0                                # altijd plaats voor twee regels: dan verspringt hij niet
	_zet_ballon(Rect2(x, maxf(7.0, (boven - h) * 0.5), minf(b.end.x - x - 10.0, 470.0), h))
	_rij.position = Vector2(ceilf(hoofd.position.x + NAAST_DE_STIP * hoofd.size.x / HOOFD.x) - 1.0, b.end.y - RIJ + 2.0)      # een speldje is rondom twee kleiner dan zijn vak
	_rij.size = Vector2(b.end.x - 110.0 - _rij.position.x, VAK)
	_rij_op = -RIJ_ERBIJ
	for q: Array in [[_oor, 110.0], [_deur, 54.0]]: _zet_knop(q[0], Rect2(b.end.x - q[1], b.end.y - RIJ + 2.0, 48.0, 48.0))

## De ballon erboven, en naast het hoofd twee rijen: de speldjes met het oortje, en de spullen met het pijltje terug. Vanaf verhaal 2 komen er de letters van dat verhaal onder.
func _leg_lang(b: Rect2) -> void:
	_zet_ballon(Rect2(b.position.x + 8.0, 6.0, minf(b.size.x - 16.0, 470.0), BALLON_LANG))
	hoofd.position = Vector2(b.position.x, b.end.y - hoofd.size.y - 2.0).round()
	if rijen().size() > 1: return _leg_drie(b)
	var rij := floorf((b.end.y - _ballon.position.y - BALLON_LANG - 5.0) * 0.5)
	var knop := Vector2(54.0, rij - 2.0)
	var x := hoofd.position.x + hoofd.size.x + 1.0
	var y := b.end.y - 2.0 * rij - 2.0
	_rij.position = Vector2(x, y + (knop.y - VAK) * 0.5).round()
	_rij.size = Vector2(b.end.x - 6.0 - knop.x - 4.0 - x, VAK)
	_rij_op = rij
	for q: Array in [[_oor, 0.0], [_deur, rij]]: _zet_knop(q[0], Rect2(Vector2(b.end.x - 6.0 - knop.x, y + q[1]), knop))

## Drie rijen naast het hoofd: de spullen, de letters van verhaal 1, en die van nu. Het oortje en het pijltje staan ernaast, boven en onder.
func _leg_drie(b: Rect2) -> void:
	var boven := _ballon.position.y + BALLON_LANG + 5.0
	var rij := floorf((b.end.y - boven) / (3.0 if not heeft_boekje() else 2.0))
	var x := hoofd.position.x + hoofd.size.x + 1.0
	var over_ := b.end.x - x - 4.0 * (VAK + TUSSEN) + TUSSEN      # naast vier speldjes. Op de smalste telefoon past er nog net een knop van 48
	var knop := Vector2(clampf(over_ - 10.0, 48.0, 54.0), 54.0)
	var rand := clampf((over_ - knop.x) * 0.5, 2.0, 6.0)
	hoofd.position.y = roundf(boven + (b.end.y - boven - hoofd.size.y) * 0.5)
	_rij.position = Vector2(x, b.end.y - rij + (rij - VAK) * 0.5 - 1.0).round()
	_rij.size = Vector2(b.end.x - 2.0 * rand - knop.x - x, VAK)
	_rij_op = -rij
	for q: Array in [[_oor, boven + (rij - knop.y) * 0.5 + 4.0], [_deur, b.end.y - knop.y - 4.0]]: _zet_knop(q[0], Rect2(Vector2(b.end.x - rand - knop.x, q[1]), knop))

## Aan het eind van een hoofdstukje staan de twee grote knoppen vanaf verhaal 2 in de balk, naast de ballon: die wordt dan zoveel smaller. plaats() zegt waar ze passen, op de balk.
func maak_plaats(breed: float) -> void:
	_plaats = breed
	_leg_uit()
func plaats() -> Rect2: return Rect2(_ballon.position + Vector2(_ballon.custom_minimum_size.x, 0.0), Vector2(_plaats, _ballon.custom_minimum_size.y))

func _zet_ballon(r: Rect2) -> void:
	r.size.x -= _plaats
	_ballon.custom_minimum_size = r.size
	_ballon.size = r.size
	_ballon.position = r.position.round()

static func _zet_knop(k: Knopje, r: Rect2) -> void:
	k.custom_minimum_size = r.size
	k.size = r.size
	k.position = r.position.round()

# ------------------------------------------------------------------ de letters in de ballon

## Achter de leesletter staat de Arabische, en die maakt elke regel anderhalf keer zo hoog: dat gaat er hier weer af. `krap`: zoveel eenheden dichter staan de letters naast elkaar.
func _zet_letters(maat: int, krap := 0, regel := REGEL) -> void:
	_letter.set_spacing(TextServer.SPACING_TOP, roundi(maat * -0.33))
	_letter.set_spacing(TextServer.SPACING_BOTTOM, roundi(maat * -0.30))
	_letter.set_spacing(TextServer.SPACING_GLYPH, -krap)
	_tekst.add_theme_constant_override("line_spacing", regel)
	_tekst.add_theme_font_size_override("font_size", maat)

## Zo groot als het kan: past de zin zo niet op twee regels, dan een maat kleiner. Is ook dat te groot (een zin van negen lange woorden), dan staan de letters wat dichter op elkaar, en
## op een korte telefoon worden het drie regels, dicht onder elkaar. Een kleinere letter kost geheugen, en leest niet.
func _pas_letters() -> void:
	var breed := _breed()
	var maten: Array = LETTERS[soort(size.x, vrij)]
	for krap: int in [0, 1]: for maat: int in (maten if krap == 0 else maten.slice(-1)):
		_zet_letters(maat, krap)
		_tekst.text = breek(_zin, breed, maat, krap)
		if "\n" in _tekst.text or _meet(_zin, maat, krap) <= breed: return
	_zet_letters(maten[-1], 0, REGEL - 3)

## Een Arabisch woord staat groot, op een regel. Past het zo niet ("ahlan wasahlan"), dan in de letters van een zin.
func _pas_klank() -> void:
	var hoe := soort(size.x, vrij)
	var maten: Array = [KLANK[hoe]] + LETTERS[hoe]
	for maat: int in maten:
		_zet_letters(maat)
		if _meet(_zin, maat) <= _breed(): return

func _breed() -> float: return _ballon.custom_minimum_size.x - _ballon.get_theme_stylebox("panel").get_minimum_size().x - 2.0

static func _meet(tekst_: String, maat: int, krap := 0) -> float: return Stijl.LEES.get_string_size(tekst_, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x - krap * tekst_.length()

## Past een zin niet op een regel, dan het liefst een nieuwe regel na een punt, en anders twee regels die ongeveer even lang zijn: een los woordje onderaan leest niet fijn.
static func breek(zin: String, breed: float, maat: int, krap := 0) -> String:
	if _meet(zin, maat, krap) <= breed: return zin
	var beste := zin
	var straf := INF
	for i in zin.length():
		if zin[i] != " ": continue
		var langst := maxf(_meet(zin.left(i), maat, krap), _meet(zin.substr(i + 1), maat, krap))
		var q := langst - (breed if zin[i - 1] in ".?!:" else 0.0)
		if langst > breed or q >= straf: continue
		straf = q
		beste = zin.left(i) + "\n" + zin.substr(i + 1)
	return beste

# ------------------------------------------------------------------ praten

func zeg(wie: String, gevoel: String, tekst: String) -> void:
	_gezegd = [wie, gevoel, tekst]
	hoofd.zet(wie, gevoel)
	_zin = tekst
	_is_klank = false
	_tekst.add_theme_font_override("font", _letter)
	_tekst.remove_theme_color_override("font_color")
	_pas_letters()
	_tekst.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_ballon.show()

## Een Arabisch woord in gewone letters, terwijl het klinkt.
## `dik`: een diepe letter (de Haa van de zeepoort) klinkt anders dan de gewone, en staat dus ook dikker, net als in de hokjes.
func zeg_klank(latijn: String, dik := false) -> void:
	_tekst.add_theme_font_override("font", Stijl.LEES_VET if dik else _letter)
	_zin = latijn
	_tekst.text = latijn
	_is_klank = true
	_tekst.add_theme_color_override("font_color", Bord.KLANK)
	_pas_klank()
	_tekst.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ballon.show()

## Weer wat er stond voor er even een letter klonk.
func zeg_weer() -> void:
	if _gezegd.is_empty(): _ballon.hide()
	else: zeg(_gezegd[0], _gezegd[1], _gezegd[2])

## De ballon gaat weg, en komt ook niet terug met zeg_weer(). In de balk zit weer Stip: op haar tikt een kind om hulp.
func stil() -> void:
	_gezegd = []
	_ballon.hide()
	hoofd.zet("stip")

## Staat er een klank van net ("naa"), en geen zin?
func toont_klank() -> bool: return _ballon.visible and _is_klank
## Die gaat dan weg. Wat Stip zei blijft staan.
func klank_weg() -> void: if toont_klank(): stil()

## Zoveel ruimte is er boven de ballon.
func leeg_boven() -> float: return _ballon.position.y

func toon_weg(ja: bool) -> void: _deur.visible = ja
func toon_oor(ja: bool) -> void: _oor.visible = ja

## Het pijltje terug: de eerste tik laat het wiebelen, pas de tweede gaat echt terug. Een kind dat overal op tikt raakt anders zijn plek kwijt.
func vraag_weg(terug: Callable) -> void:
	Geluid.speel("tik")
	if _weg_s > 0.0 or Hoofd.rust:
		terug.call()
		return
	_weg_s = NOG_EENS
	_deur.pivot_offset = _deur.size * 0.5
	var t := create_tween()
	for h: float in [-0.22, 0.2, -0.14, 0.1, 0.0]: t.tween_property(_deur, "rotation", h, 0.07)
func tekst() -> String: return _zin if _ballon.visible else ""

func _gui_input(e: InputEvent) -> void:
	if not Scherm.is_tik(e): return
	accept_event()
	if hoofd.get_rect().has_point(e.position) or _praatstrook().has_point(e.position):
		getikt.emit("ballon")
		return
	var raak := _rij.get_children().filter(func(k: Control) -> bool: return Rect2(_rij.position + k.position, k.size).grow(1.0).has_point(e.position))
	if raak.is_empty(): return
	raak.sort_custom(func(a: Control, b: Control) -> bool: return _ver(a, e.position) < _ver(b, e.position))      # liggen ze over elkaar, dan het dichtstbijzijnde
	var k: Control = raak[0]
	if k.has_meta("letter"): getikt.emit("speldje:" + str(k.get_meta("letter")))
	else:                                                    # iets uit de tas: een hupje, en het verhaal mag erop wachten
		Geluid.speel("plop")
		hup(str(k.get_meta("wat")))
		getikt.emit("tas:" + str(k.get_meta("wat")).trim_prefix("tas/"))

## De strook met de ballon, over de hele breedte: ook als er niets in staat is een tik daar voor Stip.
func _praatstrook() -> Rect2: return Rect2(0.0, 0.0, size.x, _ballon.position.y + BALLON_LANG) if lang() else Rect2(0.0, hoofd.position.y, size.x, hoofd.size.y)

func _ver(k: Control, p: Vector2) -> float: return (_rij.position + k.position + k.size * 0.5).distance_to(p)

# ------------------------------------------------------------------ de tas

## De letters die thuis zijn, per rij, elk in de volgorde waarin ze thuiskwamen. In verhaal 1 is er een rij. Daarna zijn het er twee: boven die van verhaal 1, onder die van nu.
## Ook als er nog geen nieuwe is: anders verspringt het beeld midden in een hoofdstukje. Het slot doet het net zo (kern/regie/slot.gd).
static func rijen() -> Array:
	var alle: Array = Staat.gegevens["thuis"]
	if Staat.verhaal(Staat.nu) < 2: return [alle]
	var eerder: Array = Staat.BEGIN.get((Staat.verhaal(Staat.nu) - 1) * Staat.PER_VERHAAL + 1, Staat.BEGIN[Staat.BEGIN.size()])["thuis"]
	if heeft_boekje(): return [[], alle.filter(func(l: String) -> bool: return not l in eerder)]
	if Staat.verhaal(Staat.nu) > 2: return [alle.slice(0, 4), alle.slice(4)]      # tot het kind zijn boekje krijgt liggen ze zoals ze lagen
	return [alle.filter(func(l: String) -> bool: return l in eerder), alle.filter(func(l: String) -> bool: return not l in eerder)]

static func heeft_boekje() -> bool: return BOEKJE in Staat.tas
static func _op_de_tas() -> Array: return rijen().reduce(func(bij: Array, rij: Array) -> Array: return bij + rij, [])

## Eerst de letters, van rechts naar links zoals overal; dan de spullen, met het boekje vooraan.
func leg() -> void:
	var letters: Array = _op_de_tas().map(func(l: String) -> String: return "speld/" + l)
	letters.reverse()
	var spullen: Array = Staat.tas.filter(func(d: String) -> bool: return d == BOEKJE) + Staat.tas.filter(func(d: String) -> bool: return d != BOEKJE)
	var wil: Array = letters + spullen.map(func(d: String) -> String: return "tas/" + d)
	var is_: Array = _rij.get_children().map(func(k: Node) -> String: return str(k.get_meta("wat")))
	if wil != is_:
		for k in _rij.get_children():
			_rij.remove_child(k)
			k.queue_free()
		for w: String in wil: _rij.add_child(_vakje(w))
	if boekje_is_open() and not heeft_boekje(): boekje_dicht()
	if heeft_boekje(): vakje("tas/" + BOEKJE).queue_redraw()      # las het kind wat er op het etiket staat, dan is dat nu goud
	_deel_in()

## Wie ligt waar. Vijf naast elkaar past altijd; daarna schuiven de spullen wat op elkaar, en past dat ook niet, dan krijgen ze een eigen rij. Op een lange telefoon hebben ze
## die altijd, en passen er vier speldjes naast elkaar: zijn het er meer, dan komen die ook dichter op elkaar.
func _deel_in() -> void:
	if size.x < 100.0: return
	_leg_boekje()
	var letters: int = _op_de_tas().size()
	var spullen: int = Staat.tas.size() + _onderweg
	var naast := func(breed: float, hoeveel: int) -> float: return minf(VAK + TUSSEN, (breed - VAK) / (hoeveel - 1.0) if hoeveel > 1 else INF if breed >= VAK else 0.0)
	_boven = -1
	if rijen().size() > 1:                                   # vanaf verhaal 2 ligt alles vast, wat er ook in zit
		_boven = rijen()[0].size()
		_stap = VAK + TUSSEN if not lang() else naast.call(_rij.size.x, 4)      # vier op een rij, ook als ze er nog niet allemaal zijn: dan schuift er straks niets
		_krap = naast.call(_rij.size.x if lang() else _rij.size.x + 104.0 - _boven * _stap, spullen)
		for i in _rij.get_child_count(): (_rij.get_child(i) as Control).position = _vakplek(i, letters, true)
		return
	_stap = VAK + TUSSEN if not lang() else naast.call(_rij.size.x, letters)
	_krap = naast.call(_rij.size.x - letters * _stap, spullen)
	if spullen > 0 and _krap < KRAP and not lang():          # schuiven de speldjes tegen elkaar, dan past het misschien net
		_stap = VAK
		_krap = naast.call(_rij.size.x - letters * _stap, spullen)
	var twee := spullen > 0 and _krap < KRAP
	if twee and not lang():
		_stap = VAK + TUSSEN
		_krap = naast.call(_rij.size.x + 104.0, spullen)              # daar staan geen knoppen naast
	if lang(): _krap = naast.call(_rij.size.x, spullen)
	for i in _rij.get_child_count(): (_rij.get_child(i) as Control).position = _vakplek(i, letters, twee)
	if twee == _twee or lang(): return
	_twee = twee
	_leg_uit()
	andere_hoogte.emit()

func _vakplek(i: int, letters: int, twee: bool) -> Vector2:
	if _boven >= 0 and i >= letters - _boven:                # de letters van verhaal 1 liggen een rij hoger, en daarnaast of daarboven de spullen
		var j := i - letters + _boven
		if j < _boven: return Vector2(roundf(j * _stap), _rij_op)
		return Vector2(roundf((0.0 if lang() else _boven * _stap) + (j - _boven) * _krap), _rij_op * (2.0 if lang() and not heeft_boekje() else 1.0))
	if i < letters: return Vector2(roundf(i * _stap), 0.0)
	var eigen := twee or lang()
	return Vector2(roundf((0.0 if eigen else letters * _stap) + (i - letters) * _krap), _rij_op if eigen else 0.0)

func _vakje(wat: String) -> Control:
	var v := Vakje.new()
	v.set_meta("wat", wat)
	v.wat = wat
	if wat.begins_with("speld/"): v.set_meta("letter", wat.get_slice("/", 1))
	v.gloeit = wat.begins_with("tas/") and wat.trim_prefix("tas/") in _gloeit
	v.size = Vector2(VAK, VAK)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v

## Een plek in de tas: een ding, of een speldje.
class Vakje extends Control:
	var wat := ""
	var gloeit := false:
		set(w):
			gloeit = w
			set_process(w)
			queue_redraw()
	var groei := 1.0:
		set(w):
			groei = w
			queue_redraw()
	var klap := 0.0:                   ## zo ver staat de kaft van je boekje open, als het wappert
		set(w):
			klap = w
			queue_redraw()
	var arm := 0.0                         ## s: zo lang steekt dit speldje nog een armpje uit
	func _ready() -> void: set_process(gloeit)
	func _process(d: float) -> void:
		arm = maxf(0.0, arm - d)
		if arm <= 0.0 and not gloeit: set_process(false)
		queue_redraw()
	func _draw() -> void:
		var m := size * 0.5
		var g := groei
		if gloeit:                                           # een vakje van licht, dat langzaam op en neer gaat
			var k := 0.5 - 0.5 * cos(Time.get_ticks_msec() / 1000.0 * 3.4) if not Hoofd.rust else 0.6
			g *= 1.0 + 0.08 * k
			for i in 3: PixelVak._vorm(get_canvas_item(), Rect2(m, Vector2.ZERO).grow(24.0 - i * 4.0), Color(GLOEI, 0.22 + 0.3 * k), 5)
		draw_set_transform(m - m * g, 0.0, Vector2(g, g))
		if wat.begins_with("speld/"):
			var l := wat.get_slice("/", 1)
			if arm > 0.0:                                    # links, van achter het speldje: het zwaait, en is daar weer weg
				var ver := minf(1.0, arm * 4.0)
				for k in 3:
					var p := Vector2(m.x - 20.0 - 2.4 * k * ver, m.y + 8.0 + sin(arm * 9.0) * 1.6 * k * (0.0 if Hoofd.rust else 1.0))
					draw_rect(Rect2((p / PixelVak.PX).round() * PixelVak.PX - Vector2(3, 3) * PixelVak.PX, Vector2(6, 6) * PixelVak.PX), Schrift.STIJL["goud"]["rand"])
				for k in 3:
					var p := Vector2(m.x - 20.0 - 2.4 * k * ver, m.y + 8.0 + sin(arm * 9.0) * 1.6 * k * (0.0 if Hoofd.rust else 1.0))
					draw_rect(Rect2((p / PixelVak.PX).round() * PixelVak.PX - Vector2(2, 2) * PixelVak.PX, Vector2(4, 4) * PixelVak.PX), Schrift.STIJL["goud"]["vol"])
			PixelVak._vorm(get_canvas_item(), Rect2(m - Vector2(21, 21), Vector2(42, 42)), Stijl.RAND, 5)
			PixelVak._vorm(get_canvas_item(), Rect2(m - Vector2(21, 21), Vector2(42, 42)).grow(-2.0 * PixelVak.PX), Color("3a4377"), 4)
			var t := TekenVlak.plaat(l + "_los", 14.0 if l == "alif" else 17.0)
			var b := t.get_size() * PixelVak.PX
			draw_texture_rect(t, Rect2((m - b * 0.5).round(), b), false)
		elif wat == "tas/" + BOEKJE: load(BOEKJE_UI).teken_dicht(self, m, klap)
		elif wat == "tas/lampje":                            # het lampje van de wachter (verhaal 7): zoveel ruitjes als er letters thuis zijn
			var t: Texture2D = load("res://ui/lampbeeld.gd").klein(Staat.gegevens["thuis"].size())
			draw_texture_rect(t, Rect2((m - t.get_size() * PixelVak.PX * 0.5).round(), t.get_size() * PixelVak.PX), false)
		elif Platen.heeft("spul", Paneel.plaat_van(wat)):
			var q := Platen.plaat("spul", Paneel.plaat_van(wat))
			var b := q.maat() * PixelVak.PX
			draw_texture_rect(q.tex, Rect2((m - b * 0.5).round(), b), false)

## Welk plaatje bij een vakje hoort. Aan het eind van verhaal 2 werd op het briefje een letter wakker: daarna blijft Waaw er van goud op staan, en na verhaal 6 ook het vogeltje; na hoofdstukje 34 zijn ze alle drie goud. Het heet nog gewoon briefje.
static func plaat_van(wat: String) -> String: return ("tas/briefje_daad" if Staat.nu > 34 else "tas/briefje_hamza" if Staat.verhaal(Staat.nu) > 6 else "tas/briefje_waaw") if wat == "tas/briefje" and Staat.verhaal(Staat.nu) > 2 else wat

## Deze dingen in de tas gloeien, tot je iets anders zegt.
func gloei(dingen: Array) -> void:
	if dingen == _gloeit: return
	_gloeit = dingen.duplicate()
	for k: Vakje in _rij.get_children(): k.gloeit = k.wat.trim_prefix("tas/") in _gloeit and k.wat.begins_with("tas/")

func vakje(wat: String) -> Control:
	for k: Control in _rij.get_children(): if k.get_meta("wat") == wat: return k
	if not wat.begins_with("speld/") or not heeft_boekje(): return null
	var cel: Control = _boekje.cel(wat.trim_prefix("speld/")) if boekje_is_open() else null
	return cel if cel != null else vakje("tas/" + BOEKJE)    # hij zit in het boekje

# ------------------------------------------------------------------ je boekje

const BOEKJE := "boekje"               ## zo heet het in de tas
const BOEKJE_UI := "res://ui/boekje.gd"      ## pas geladen als het kind er een heeft: het hoort bij verhaal 3

func boekje_is_open() -> bool: return is_instance_valid(_boekje) and not _boekje.is_queued_for_deletion()

func boekje_open(letter := "") -> void:
	if not heeft_boekje(): return
	if not boekje_is_open():
		_boekje = load(BOEKJE_UI).new()
		_boekje.blz = mini(_blz, load(BOEKJE_UI).hoeveel() - 1)
		if letter in load(BOEKJE_UI).letters(): _boekje.blz = load(BOEKJE_UI).bladzijde(letter)
		_boekje.wie_is_eruit = boekje_mist
		_boekje.getikt.connect(func(l: String) -> void: getikt.emit("speldje:" + l))
		add_child(_boekje)
		_leg_boekje()
		Geluid.speel("boekje_open")
		hup("tas/" + BOEKJE)
		if not Hoofd.rust: _boekje.create_tween().tween_property(_boekje, "position:y", _boekje.position.y, 0.2).from(_boekje.position.y + 40.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_boekje.naar(letter)

func boekje_dicht() -> void:
	if not boekje_is_open(): return
	_blz = _boekje.blz
	Geluid.speel("boekje_dicht", -4.0)
	var b := _boekje
	_boekje = null
	if Hoofd.rust: return b.queue_free()
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t := b.create_tween()
	t.tween_property(b, "position:y", b.position.y + 56.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(b.queue_free)

## Over de onderste rij, vier plekjes breed, met links ervan het hoekje. Naast Stip is daar geen plaats voor: dan houdt ze het vast.
func _leg_boekje() -> void:
	if not boekje_is_open(): return
	var stap := minf(VAK + TUSSEN, (_rij.size.x + 4.0) / 4.0) if lang() else VAK + TUSSEN
	var hoog := VAK + 4.0
	var links := maxf(Hoofd.randen[0] + 2.0, _rij.position.x - 40.0)
	var rechts := _rij.position.x + 4.0 * stap + 8.0
	if rechts - links - 8.0 - 4.0 * stap < 40.0: rechts = links + 48.0 + 4.0 * stap
	_boekje.leg(Rect2(links, _rij.position.y - 2.0, rechts - links, hoog), stap)

## Waar het ding komt dat nu onderweg is, op het scherm.
func _volgend() -> Vector2: return _rij.global_position + _vakplek(_op_de_tas().size() + Staat.tas.size() + maxi(0, _onderweg - 1), _op_de_tas().size(), _twee) + Vector2(VAK, VAK) * 0.5

## Iets vliegt met een boog van `van` (op het scherm) naar de tas, en zit er dan in.
func vang(plaat: Platen.Plaat, van: Vector2, id: String) -> void:
	if not Hoofd.rust and plaat != null and not id in Staat.tas:
		_onderweg += 1                                       # nu al opschuiven: dan landt het waar het blijft liggen
		_deel_in()
		var s := _los(plaat)
		await _vlieg(s, van, _volgend())
		s.queue_free()
		_onderweg -= 1
	Staat.pak(id)
	leg()
	hup("tas/" + id)
	Geluid.speel("tas_in")

## Iets vliegt met een boog uit de tas naar `naar` (op het scherm), en is er dan niet meer.
func werp(plaat: Platen.Plaat, naar: Vector2, id: String) -> void:
	var k := vakje("tas/" + id)
	if not Hoofd.rust and plaat != null and k != null:
		Geluid.speel("zwiep")
		k.modulate.a = 0.0                                   # zijn plaats blijft nog even leeg
		var s := _los(plaat)
		await _vlieg(s, k.get_global_rect().get_center(), naar)
		s.queue_free()
		Geluid.speel("plop")
	Staat.geef(id)
	leg()

func _los(plaat: Platen.Plaat) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = plaat.tex
	s.scale = Vector2.ONE * PixelVak.PX
	s.z_index = 50
	add_child(s)
	return s

## Een letter die net thuiskwam krimpt en wordt een speldje. `van` = waar hij nu staat, op het scherm.
func speld(letter: String, van: Rect2) -> void:
	if not Staat.is_thuis(letter):
		if not Hoofd.rust:
			var s := Sprite2D.new()
			s.texture = TekenVlak.plaat(letter + "_los", 110.0)
			var groot := maxf(van.size.y, 60.0) / s.texture.get_height()
			s.scale = Vector2.ONE * groot
			s.z_index = 50
			add_child(s)
			await _vlieg(s, van.get_center(), _rij.global_position + Vector2(VAK, VAK) * 0.5, 30.0 / s.texture.get_height() / groot)      # vooraan; wie er al zat schuift op
			s.queue_free()
		Staat.thuis(letter)
		leg()
	hup("speld/" + letter)
	Geluid.speel("ster")

## Dit speldje steekt even een armpje uit: tik nog eens.
func armpje(wat: String, s: float) -> void:
	for q: Vakje in _rij.get_children(): q.arm = 0.0
	var k := vakje(wat) as Vakje
	if k == null: return
	k.arm = s
	k.set_process(true)
	k.move_to_front()

func hup(wat: String) -> void:
	if wat.begins_with("speld/") and heeft_boekje() and not wat.trim_prefix("speld/") in _op_de_tas():      # hij zit in je boekje: dat gaat open, en daar springt hij
		boekje_open(wat.trim_prefix("speld/"))
		return _boekje.hup(wat.trim_prefix("speld/"))
	var k := vakje(wat)
	if k == null or Hoofd.rust: return
	var t := create_tween()
	t.tween_property(k, "groei", 1.35, 0.09)
	t.tween_property(k, "groei", 0.92, 0.1)
	t.tween_property(k, "groei", 1.0, 0.1)

## Je boekje wappert: aan het eind van een hoofdstukje, met de letters mee die zwaaien. De letters van eerder zitten erin. `keer` = zoveel klappen, elk zo lang als een letter zwaait.
const WAPPER_S := 0.45
func wapper(keer: int) -> void:
	var k := vakje("tas/" + BOEKJE) if heeft_boekje() else null
	if k == null or Hoofd.rust: return
	var t := k.create_tween()
	for i in keer * 2:
		t.tween_property(k, "klap", 1.0 if i % 2 == 0 else 0.7, WAPPER_S * 0.26).set_trans(Tween.TRANS_SINE)
		t.tween_property(k, "klap", 0.0, WAPPER_S * 0.24).set_trans(Tween.TRANS_SINE)

func _vlieg(s: Node2D, van: Vector2, naar: Vector2, klein := 1.0) -> void:
	var m := s.scale
	var hoog := Vector2((van.x + naar.x) * 0.5, minf(van.y, naar.y) - 90.0)
	var t := create_tween()
	t.tween_method(func(d: float) -> void:
		s.global_position = van.lerp(hoog, d).lerp(hoog.lerp(naar, d), d)
		s.scale = m * lerpf(1.0, klein, d), 0.0, 1.0, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished

# ------------------------------------------------------------------ het oor

func _zet_oor() -> void: _oor.zet("oor" if Oor.kan() else "oor_uit")

func _process(delta: float) -> void:
	var was := _luister
	_weg_s = maxf(0.0, _weg_s - delta)
	if boekje_is_open() and _boekje.klaar(): boekje_dicht()
	_luister = move_toward(_luister, 1.0 if luistert else 0.0, delta * 6.0)
	if _luister > 0.0 or was > 0.0: queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Stijl.PAPIER)
	draw_rect(Rect2(0, 0, size.x, 2.0 * PixelVak.PX), Stijl.RAND)
	if not lang(): draw_rect(Rect2(0, size.y - RIJ - Hoofd.randen[3] - 2.0 - _tweede_rij(), size.x, PixelVak.PX), Color(Stijl.RAND, 0.25))
	if _luister <= 0.0: return
	# het oor staat open: boven haar oren komen boogjes tevoorschijn, en hoe harder je stem, hoe meer
	var n := PixelVak.PX
	var op := hoofd.rechtop
	for kant: float in [-1.0, 1.0]:
		var m := ((hoofd.position + Vector2(hoofd.size.x * (0.5 + (0.22 if op else 0.27) * kant), hoofd.size.y * (0.36 if op else 0.3))) / n).round()
		for i in 3:
			var golf := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 230.0 - i * 1.1) if not Hoofd.rust else 1.0
			var aan := _luister * clampf(golf * 0.55 + Oor.sterkte * 3.0 - i * 0.35 + 0.25, 0.0, 1.0)
			var r := 12.0 + i * 5.0 if not op else 19.0 + i * 3.6
			for k in range(-6, 7):
				var h := -PI * 0.5 + kant * 0.5 + k * (0.11 if not op else 0.09)
				draw_rect(Rect2((m + Vector2.from_angle(h) * r).round() * n, Vector2(2, 2) * n), Color(Bord.KLANK, aan))
