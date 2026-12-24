# SPDX-License-Identifier: GPL-3.0-or-later
class_name Slot
extends Control
## Het einde van een hoofdstukje, over de plek heen: het beeld wordt rustig, de letters die thuis zijn komen zwaaien, en dan staan er twee grote knoppen, `nogeens` en
## `verder`. Hier kan een kind goed stoppen: alles is al bewaard. Intussen komt het volgende hoofdstukje vast klaar te staan.
##   await r.slot()   of   await r.slot("wie_staat_daar")      wat Stip aan het eind nog zegt
## (Hoofdstukje 1 heeft een eigen slot: de blik door de poort, schermen/kijkje.)

const DONKER := Color(0.1, 0.12, 0.28)
const KNOP := Vector2(64, 64)
const HOOG := 54.0                     ## van een letter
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
	if zin != "": await r_.zeg(zin)
	await r_.pauze(0.8)
	if r_.gestopt: return
	r_.zoom("")
	r_.hoor("einde")
	s._word_rustig()
	for i in s.letters.size():
		s.letters[i].show()
		s.letters[i].doe("zwaai")
		r_.hoor("letter_" + s.letters[i].letter)
		await r_.pauze(0.45)
		if r_.gestopt: return
	var er: bool = Hoofd.is_er(r_.nummer + 1)
	if not er and r_.nummer < Staat.BEGIN.size(): await r_.zeg("die_komt_later")
	if r_.gestopt: return
	s._zet_knoppen(er)
	if er: Hoofd.nu.laad_vooruit(r_.nummer + 1, 0.15)

func _word_rustig() -> void:
	if Hoofd.rust: _donker = 1.0
	else: create_tween().tween_property(self, "_donker", 1.0, 0.8)
	for l: String in Staat.gegevens["thuis"]:
		letters.append(LetterFiguur.maak(l, HOOG))
		letters[-1].hide()
		add_child(letters[-1])
	_leg()

func _zet_knoppen(er: bool) -> void:
	r.paneel.toon_weg(false)                                 # deze nemen het over van het pijltje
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
	var knoppen := KNOP.y + ONDER_KNOP + BOVEN_KNOP
	r.wereld.zet_vrij(_onder, _onder - clampf(r.wereld.size.x * 360.0 / 270.0 - _onder, 0.0, knoppen))
	var vol := 0.0
	var boven := 0.0
	var laag := 0.0
	for f in letters:
		vol += f.vlak().size.x
		boven = minf(boven, f.ruimte().position.y)
		laag = maxf(laag, f.ruimte().end.y)
	if r.wereld._zoom.x > 1.0: _kop = INF                    # nog van dichtbij: straks staat iedereen ergens anders
	for n: Node2D in r.wereld.dieren().values(): _kop = minf(_kop, r.wereld.op_scherm(n.vlak().position).y)
	var y := clampf(_kop - laag - 6.0, _onder * 0.22 - boven, _onder - knoppen - laag)
	if r.punten.has("zwaai"): y = minf(y, maxf(14.0, r.wereld.op_scherm(Vector2(0.0, r.punten["zwaai"])).y) - boven)      # hier ligt vlak boven de dieren iets wat te zien moet blijven
	var tussen := clampf((size.x - 24.0 - vol) / maxf(1.0, letters.size()), 4.0, 70.0)
	var x := (size.x + vol + tussen * (letters.size() - 1)) * 0.5
	for f in letters:
		f.position = Vector2(x - f.vlak().end.x, y).round()
		f.vrij_boven = maxf(0.0, y + f.ruimte().position.y - 2.0)      # hangt hij hoog in de lucht, dan springt hij niet uit beeld
		x -= f.vlak().size.x + tussen
	for k: String in ["nogeens", "verder"]:
		var b: Control = get_node_or_null(k)
		if b != null: b.position = Vector2(size.x * 0.5 + (-76.0 if k == "nogeens" else 12.0), _onder - KNOP.y - ONDER_KNOP)

func _draw() -> void: if _donker > 0.0: draw_rect(Rect2(Vector2.ZERO, Vector2(size.x, _onder)), Color(DONKER, _hoe_donker * _donker))

## Een letter die je aantikt stuitert, en zegt wie hij is.
func _gui_input(e: InputEvent) -> void:
	if not Scherm.is_tik(e) or not _er_nog(): return
	for f in letters: if f.visible and Rect2(f.position + f.ruimte().position, f.ruimte().size).has_point(e.position):
		r._zeg_wie(f.letter, f.doe.bind("stuiter"))
		return
