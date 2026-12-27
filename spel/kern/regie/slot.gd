# SPDX-License-Identifier: GPL-3.0-or-later
class_name Slot
extends Control
## Het einde van een hoofdstukje, over de plek heen: het beeld wordt rustig, de letters die thuis zijn komen zwaaien, en dan staan er twee grote knoppen, `nogeens` en
## `verder`. Hier kan een kind goed stoppen: alles is al bewaard. Intussen komt het volgende hoofdstukje vast klaar te staan.
##   await r.slot()   of   await r.slot("wie_staat_daar")      wat Stip aan het eind nog zegt
##   LetterFiguur.maak("baa", Slot.hoog(bij.size.x, 2))        zo groot staan de letters er in verhaal 2, op een scherm dat zo breed is: voor vooruit()
## Vanaf verhaal 2 staan de letters in twee rijen, net als op de tas: die van verhaal 1 boven, die van nu eronder, elk van rechts naar links. Passen ze allemaal naast elkaar (op een tablet),
## dan is het een rij: daar is weinig lucht, en de onderste zou over de zeilen en de borden hangen. De knoppen staan dan in de balk, naast de ballon: de balk is daar hoger en iedereen
## staat lager, en over de plek heen zouden ze voor jou en Stip hangen.
## (Hoofdstukje 1 heeft een eigen slot: de blik door de poort, schermen/kijkje.)

const DONKER := Color(0.1, 0.12, 0.28)
const KNOP := Vector2(64, 64)
const HOOG := 54.0                     ## van een letter ...
const HOOG_TWEE := [44.0, 36.0, 30.0]      ## ... en vanaf verhaal 2: op een telefoon, op een tablet (daar is minder lucht boven de dieren, en is een eenheid groter), en op een heel kleine
const KLEINE_TABLET := 520.0           ## smaller dan dit: met grotere letters hangt het lichtje van Baa daar op het zeil van Raa, en dat is een andere letter
const TUSSEN_RIJEN := [5.0, 16.0]      ## minstens, en als er boven de dieren plaats voor is: een lichtje hangt dan duidelijk bij zijn eigen letter
const TUSSEN_LETTERS := 6.0            ## minstens, als ze allemaal op een rij staan
const RAND := 8.0                      ## eenheden: zo ver blijft een rij letters van de rand van het scherm
const BOVEN_SPRONG := 14.0             ## zo ver blijft een letter die opspringt onder de letter die boven hem hangt
const TUSSEN_KNOPPEN := 8.0
const ONDER_KNOP := 12.0               ## zo ver blijven de knoppen boven de balk ...
const BOVEN_KNOP := 10.0               ## ... en de voeten van de dieren boven de knoppen

var r: Regie
var letters: Array[LetterFiguur] = []
var _kop := INF                        ## de bovenkant van wie het hoogst staat, op het scherm
var _onder := 0.0                      ## hier begint de balk
var _hoe_donker := 0.62                ## 's nachts minder: dan is het al donker
var _donker := 0.0:                    ## 0 tot 1
	set(w):
		_donker = w
		queue_redraw()

static func speel(r_: Regie, zin: String) -> void:       # static: gaat het kind weg, dan is het slot er niet meer, en loopt dit nog even leeg
	r_.klaar()
	if r_.gestopt: return
	r_.grapjes = {}
	var s := Slot.new()
	s.r = r_
	s.name = "slot"
	if r_.avond: s._hoe_donker = 0.4
	s.mouse_filter = Control.MOUSE_FILTER_STOP               # een tik op de plek zelf doet nu niets meer
	r_._boven.add_child(s)
	s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for c: Control in [s, r_.paneel]: c.resized.connect(s._begin_met_leggen)
	r_.wereld.wijk(true)
	r_.paneel.toon_oor(false)                                # hier wordt niet geluisterd
	var er: bool = Hoofd.is_er(r_.nummer + 1)
	# In verhaal 2 begint het klaarzetten nu al, en niet pas als de knoppen er staan: zolang Stip haar laatste zin zegt beweegt er weinig, en dan zie je niet dat er grote scripts worden
	# ingelezen. En wie meteen op verder tikt heeft dan al bijna alles.
	var vroeg := er and Staat.verhaal(r_.nummer + 1) > 1
	if vroeg: Hoofd.nu.laad_vooruit(r_.nummer + 1, 0.15)
	if zin != "": await r_.zeg(zin)
	await r_.pauze(0.8)
	if r_.gestopt: return
	r_.zoom("")
	r_.hoor("einde")
	s._word_rustig()
	r_.paneel.wapper(s.letters.size() + 1)                   # de letters van eerder zitten in je boekje: dat wappert mee
	for i in s.letters.size():
		s.letters[i].show()
		s.letters[i].doe("zwaai")
		r_.hoor("letter_" + s.letters[i].letter)
		await r_.pauze(0.45)
		if r_.gestopt: return
	if not er and Staat.verhaal(r_.nummer + 1) == Staat.verhaal(r_.nummer): await r_.zeg("die_komt_later")      # na het laatste van een verhaal wacht er niets
	if r_.gestopt: return
	s._zet_knoppen(er)
	if er and not vroeg: Hoofd.nu.laad_vooruit(r_.nummer + 1, 0.15)

static func hoog(breed: float, verhaal := 0) -> float:
	if (verhaal if verhaal > 0 else Staat.verhaal(Staat.nu)) < 2: return HOOG
	return HOOG_TWEE[0 if breed < Scherm.TABLET else 2 if breed < KLEINE_TABLET else 1]

## Zo groot staan deze letters er naast elkaar. Vier brede (die van verhaal 7) passen op een telefoon anders niet: dan zijn ze een stukje kleiner.
static func hoog_van(wie: Array, breed: float, verhaal := 0) -> float:
	var h := hoog(breed, verhaal)
	var rij: Array = wie.map(func(l: String) -> LetterFiguur: return LetterFiguur.maak(l, h))
	var nodig: float = _rijmaat(rij).x
	for f: LetterFiguur in rij: f.free()
	return h * minf(1.0, (breed - 2.0 * RAND - (wie.size() - 1) * TUSSEN_LETTERS) / maxf(nodig, 1.0))

func _word_rustig() -> void:
	if Hoofd.rust: _donker = 1.0
	else: create_tween().tween_property(self, "_donker", 1.0, 0.8)
	var rijen := Paneel.rijen()
	var h: float = rijen.map(func(rij: Array) -> float: return hoog_van(rij, size.x)).min()
	for l: String in rijen.reduce(func(bij: Array, rij: Array) -> Array: return bij + rij, []):
		letters.append(LetterFiguur.maak(l, h))
		letters[-1].hide()
		add_child(letters[-1])
	_leg()

func _zet_knoppen(er: bool) -> void:
	r.paneel.toon_weg(false)                                 # deze nemen het over van het pijltje
	if Paneel.rijen().size() > 1:
		r.paneel.stil()
		r.paneel.maak_plaats(KNOP.x * 2.0 + TUSSEN_KNOPPEN * 2.0)
	for q: Array in [["nogeens", "nogeens"], ["verder", "verder" if er else "terug"]]:
		var b := Paneel.Knopje.maak(q[0], q[1])
		b.custom_minimum_size = KNOP
		b.size = KNOP
		b.pressed.connect(_kies.bind(q[0]))
		add_child(b)
	_leg()

## Gaat het kind weg, dan staat het slot er nog even, en is de regie al klaar.
func _er_nog() -> bool: return is_instance_valid(r) and r.op_plek()

func _kies(wat: String) -> void:
	if not _er_nog(): return                                 # een tweede tik op dezelfde knop
	Geluid.speel("tik")
	if wat == "nogeens": Hoofd.nu.speel(r.nummer)
	elif Hoofd.is_er(r.nummer + 1): Hoofd.nu.speel(r.nummer + 1)
	else: r.naar_de_deur()

func _begin_met_leggen() -> void:
	_kop = INF
	_leg()
	queue_redraw()

## Het toneel schuift op een tablet nog even omhoog: de letters gaan mee.
func _process(_delta: float) -> void: if not letters.is_empty(): _leg()

## De letters naast elkaar, de eerste aan de kant waar je begint met lezen, elk met evenveel ruimte ernaast. Ze komen boven de dieren: iedereen blijft te zien. Zegt de plek
## het zelf (`zwaai` in <plek>.json), dan hangen ze daar, in de lucht: op de kade liggen boven de dieren de bootjes en de borden. De knoppen eronder; is het toneel hoger
## dan er in beeld past (een tablet), dan schuift het omhoog tot jij en Stip erboven staan.
func _leg() -> void:
	if not _er_nog(): return
	_onder = r.paneel.position.y
	var twee := Paneel.rijen().size() > 1
	var knoppen := KNOP.y + ONDER_KNOP + BOVEN_KNOP if not twee else 0.0
	if twee: r.wereld.zet_vrij(_onder)
	else: r.wereld.zet_vrij(_onder, _onder - clampf(r.wereld.size.x * 360.0 / 270.0 - _onder, 0.0, knoppen))
	if r.wereld._zoom.x > 1.0: _kop = INF                    # nog van dichtbij: straks staat iedereen ergens anders
	for n: Node2D in r.wereld.dieren().values(): _kop = minf(_kop, r.wereld.op_scherm(n.vlak().position).y)
	var rijen: Array = Paneel.rijen().map(func(wie: Array) -> Array: return letters.filter(func(f: LetterFiguur) -> bool: return f.letter in wie)).filter(func(rij: Array) -> bool: return not rij.is_empty())
	if rijen.size() > 1 and _naast_elkaar(rijen): rijen = [rijen[0] + rijen[1]]
	var maten: Array = rijen.map(_rijmaat)
	var vol: float = maten.reduce(func(som: float, m: Vector3) -> float: return som + m.z - m.y, 0.0)
	var hoogst: float = _onder * 0.22 if not twee else r.wereld.veilig().position.y + 8.0      # in verhaal 2 mogen ze hoger beginnen: anders vallen ze over de dieren heen
	var laagst := minf(_kop - 6.0, _onder - knoppen)
	var lucht: float = clampf(laagst - hoogst - vol, TUSSEN_RIJEN[0], TUSSEN_RIJEN[1]) if rijen.size() > 1 else 0.0
	var top := maxf(hoogst, laagst - vol - lucht)
	if r.punten.has("zwaai"): top = minf(top, maxf(14.0, r.wereld.op_scherm(Vector2(0.0, r.punten["zwaai"])).y - lucht))      # hier ligt vlak boven de dieren iets wat te zien moet blijven
	# De onderste rij begint minstens een halve letter verder dan de bovenste. Hing Baa recht boven Taa, dan stonden er drie lichtjes in een driehoek boven een kom: dat is een andere letter.
	var opzij: float = rijen[1][0].vlak().size.x * 0.5 if rijen.size() > 1 else 0.0
	var tussen: Array = range(rijen.size()).map(func(i: int) -> float: return clampf((size.x - 24.0 - opzij - maten[i].x) / rijen[i].size(), 4.0, 70.0))
	var rechts: Array = range(rijen.size()).map(func(i: int) -> float: return (size.x + maten[i].x + tussen[i] * (rijen[i].size() - 1)) * 0.5)
	if rijen.size() > 1:
		var schuif := maxf(0.0, rechts[1] + opzij - rechts[0]) * 0.5
		rechts = [rechts[0] + schuif, rechts[1] - schuif]
	for i in rijen.size():
		_leg_rij(rijen[i], rechts[i], tussen[i], top - maten[i].y, rijen[i - 1] if i > 0 else [])
		top += maten[i].z - maten[i].y + lucht
	for k: String in ["nogeens", "verder"]:
		var b: Control = get_node_or_null(k)
		if b == null: continue
		var v := r.paneel.plaats()
		if twee: b.position = Vector2(r.paneel.position + Vector2(v.end.x - KNOP.x * (2.0 if k == "nogeens" else 1.0) - (TUSSEN_KNOPPEN if k == "nogeens" else 0.0), v.get_center().y - KNOP.y * 0.5)).round()
		else: b.position = Vector2(size.x * 0.5 + (-76.0 if k == "nogeens" else 12.0), _onder - KNOP.y - ONDER_KNOP)

## Passen ze op een rij, met tussen elke twee letters nog wat lucht?
func _naast_elkaar(rijen: Array) -> bool:
	var breed: float = rijen.reduce(func(som: float, rij: Array) -> float: return som + _rijmaat(rij).x, 0.0)
	return size.x >= Scherm.TABLET and breed + letters.size() * TUSSEN_LETTERS <= size.x - 24.0

## Van een rij letters: hoe breed ze samen zijn, en hoe ver de hoogste en de laagste boven en onder hun midden uitsteken.
static func _rijmaat(rij: Array) -> Vector3:
	var uit := Vector3.ZERO
	for f: LetterFiguur in rij: uit = Vector3(uit.x + f.vlak().size.x, minf(uit.y, f.ruimte().position.y), maxf(uit.z, f.ruimte().end.y))
	return uit

## Een rij, vanaf `x` naar links. Een letter springt niet uit beeld, en niet tegen een letter die boven hem hangt.
func _leg_rij(rij: Array, x: float, tussen: float, y: float, erboven: Array) -> void:
	for f: LetterFiguur in rij:
		f.position = Vector2(x - f.vlak().end.x, y).round()
		var hier := _om(f)
		f.vrij_boven = maxf(0.0, hier.position.y - 2.0)
		for g: LetterFiguur in erboven: if _om(g).position.x < hier.end.x and _om(g).end.x > hier.position.x: f.vrij_boven = clampf(hier.position.y - _om(g).end.y - BOVEN_SPRONG, 0.0, f.vrij_boven)
		x -= f.vlak().size.x + tussen

static func _om(f: LetterFiguur) -> Rect2: return Rect2(f.position + f.ruimte().position, f.ruimte().size)

func _draw() -> void: if _donker > 0.0: draw_rect(Rect2(Vector2.ZERO, Vector2(size.x, _onder)), Color(DONKER, _hoe_donker * _donker))

## Een letter die je aantikt stuitert, en zegt wie hij is.
func _gui_input(e: InputEvent) -> void:
	if not Scherm.is_tik(e) or not _er_nog(): return
	for f in letters: if f.visible and _om(f).has_point(e.position):
		r._zeg_wie(f.letter, f.doe.bind("stuiter"))
		return
