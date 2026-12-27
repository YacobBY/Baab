# SPDX-License-Identifier: GPL-3.0-or-later
class_name SleepLetter
extends LetterWissel
## Een letter op zee (ui/sleepzee.gd): in een bel, in de lucht, of in de sleep. Zijn lijf wordt alleen opnieuw getekend als hij van vorm verandert; zijn ogen en lichtjes elk beeld. Met vijf op een rij
## en acht bellen scheelt dat een trage telefoon duizenden stempels per beeld.
##   var l := SleepLetter.nieuw("ajn", 0.30)      kunstpixels per letterhonderdste; hangt in kunstpixels, (0, 0) = de schrijfregel
##   l.links   l.rechts                           waar zijn armen ophouden, in kunstpixels; Vector2.INF = daar heeft hij geen arm

var links := Vector2.INF
var rechts := Vector2.INF
var draai := 0.0                       ## hij buitelt
var stil := false                      ## in de sleep hupt hij niet uit zichzelf
var _lijf := Node2D.new()
var _nieuw := true

static func nieuw(letter_: String, maat: float) -> SleepLetter:
	var l := SleepLetter.new()
	l.letter = letter_
	l.schaal = maat
	l.hoog = maat * PX * 102.0
	l._dik = maxi(2, roundi(DIK * maat))
	l.scale = Vector2.ONE / PX
	l._lijf.show_behind_parent = true
	l._lijf.draw.connect(l._teken_lijf)
	l.add_child(l._lijf)
	l._zet("los")
	return l

func _zet(vorm_: String) -> void:
	super(vorm_)
	links = Vector2.INF
	rechts = Vector2.INF
	for s: PackedVector2Array in Schrijver.romp("%s_%s" % [letter, vorm_]): for p: Vector2 in [s[0], s[-1]]:      # een arm zit altijd op dezelfde hoogte
		if absf(p.y - Plekjes.LIJN) > 5.0: continue
		if vorm_ in ["begin", "midden"] and (links == Vector2.INF or p.x * schaal < links.x): links = p * schaal
		if vorm_ in ["eind", "midden"] and (rechts == Vector2.INF or p.x * schaal > rechts.x): rechts = p * schaal
	_nieuw = true

func _houding() -> Array:
	if stil or draai != 0.0: return [0.0, Vector2.ONE, draai]
	return super()

func _process(delta: float) -> void:
	super(delta)
	if stil: _straks = 3.0
	var h := _houding()
	var voet := Vector2(Rect2(_om).get_center().x, _om.end.y)
	_lijf.transform = Transform2D(h[2], h[1] * PX, 0.0, (voet + Vector2(0.0, h[0])) * PX)
	if _ver < 1.0 or _nieuw:
		_nieuw = _ver < 1.0
		_lijf.queue_redraw()
	if Hoofd.rust: queue_redraw()

func _teken_lijf() -> void:
	var voet := Vector2(Rect2(_om).get_center().x, _om.end.y)
	streep(_lijf, _nu()["lijnen"].map(func(l: PackedVector2Array) -> PackedVector2Array: return Transform2D(0.0, -voet) * l), _dik, VERF["goud"])

func _draw() -> void:
	var q := _nu()
	var h := _houding()
	var voet := Vector2(Rect2(_om).get_center().x, _om.end.y)
	draw_set_transform((voet + Vector2(0.0, h[0])) * PX, h[2], h[1] * PX)
	for i in q["licht"].size(): Schrift.teken_lichtje(self, (q["licht"][i] as Vector2 - voet).floor(), _dik + 1, _t + i * 1.3)
	_teken_gezicht((q["kop"] - voet).floor(), (q["mond"] - voet).floor())

## Hij kijkt naar iets, vanaf waar hij is, in kunstpixels.
func kijk(waarheen: Vector2) -> void: _wil = (waarheen / 45.0).limit_length(1.0)

## 0 = hij heeft zijn vorm, 1 = hij begint net te veranderen.
func _ver_over() -> float: return 1.0 - _ver
