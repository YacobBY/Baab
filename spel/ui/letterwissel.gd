# SPDX-License-Identifier: GPL-3.0-or-later
class_name LetterWissel
extends LetterFiguur
## Een letter met ogen die van vorm kan veranderen terwijl je kijkt: zijn staart gaat in, en er komt een arm uit. Zijn lichtjes blijven bij hem. Hij wordt elk beeld getekend uit punten van licht
## langs de pennenstreken (kern/letters.json); er hoeft dus vooraf niets uitgerekend te worden, zoals bij een gewone LetterFiguur.
##   var l := LetterWissel.van("baa", "los", 0.6)      0.6 = eenheden per letterhonderdste. (0, 0) is hier het nulpunt van zijn streken, op de schrijfregel
##   await l.verander("midden", 0.4)

const N := 56                          ## punten per streek
const VERF := {"goud": TekenLicht.GOUD, "dof": Schrift.STIJL["dof"]}

var schaal := 1.0                      ## kunstpixels per letterhonderdste
var _was: Dictionary                   ## van deze vorm ...
var _wordt: Dictionary                 ## ... naar deze
var _ver := 1.0

static func van(letter_: String, vorm_: String, eenheden: float) -> LetterWissel:
	var l := LetterWissel.new()
	l.letter = letter_
	l.schaal = eenheden / PX
	l.hoog = eenheden * 102.0
	l._dik = maxi(3, roundi(DIK * l.schaal))
	l.add_to_group("letterfiguur")
	l._zet(vorm_)
	return l

## Alles van een vorm, in kunstpixels om het nulpunt van zijn streken.
func _vorm_van(vorm_: String) -> Dictionary:
	var teken := "%s_%s" % [letter, vorm_]
	var lijnen: Array = Schrijver.romp(teken).map(func(l: PackedVector2Array) -> PackedVector2Array: return Transform2D(0.0, Vector2.ONE * schaal, 0.0, Vector2.ZERO) * l)
	_punten = Transform2D(0.0, Vector2.ONE * schaal, 0.0, Vector2.ZERO) * Schrijver.puntjes(teken)
	var lijn := Schrijver.verdeel(lijnen[0], maxi(2, ceili(Schrijver.lengte(lijnen[0]))))
	_zet_gezicht(teken, lijn)
	if vorm_ in ["midden", "eind"]:                          # de streek begint dan met de arm van zijn buur: zijn kop is het hoogste punt daarna
		var top := 0
		for k in int(lijn.size() * 0.6): if lijn[k].y < lijn[top].y - 0.5: top = k
		_kop = lijn[top]
		_mond = lijn[mini(top + roundi(_dik * 2.3), lijn.size() - 1)]
	return {"lijnen": lijnen.map(func(l: PackedVector2Array) -> PackedVector2Array: return Schrijver.verdeel(l, N)), "licht": _punten, "kop": _kop, "mond": _mond}

func _zet(vorm_: String) -> void:
	vorm = vorm_
	_wordt = _vorm_van(vorm_)
	_was = _wordt
	_ver = 1.0
	_om = Rect2i(kader(letter, vorm_, schaal)).grow(1)
	queue_redraw()

## Hoeveel plaats hij in deze vorm inneemt, om het nulpunt van zijn streken heen, met zijn lichtjes: in letterhonderdsten maal `maat`.
static func kader(letter_: String, vorm_: String, maat := 1.0) -> Rect2:
	var teken := "%s_%s" % [letter_, vorm_]
	var alles: Array = Schrijver.romp(teken)
	if not Schrijver.puntjes(teken).is_empty(): alles.append(Schrijver.puntjes(teken))
	var k := Schrijver.kader(alles).grow(DIK * 1.25)
	return Rect2(k.position * maat, k.size * maat)

## Verandert in `s` tellen; was hij nog bezig, dan gaat hij verder vanaf waar hij is.
func verander(vorm_: String, s := 0.4) -> void:
	if vorm_ == vorm and _ver >= 1.0: return
	var nu := _nu()
	_zet(vorm_)
	if Hoofd.rust or s <= 0.0: return
	_was = nu
	_ver = 0.0
	var mijn := _wordt
	while _ver < 1.0 and is_same(mijn, _wordt):
		await get_tree().process_frame
		_ver = minf(1.0, _ver + get_process_delta_time() / s)

func verandert() -> bool: return _ver < 1.0

func _nu() -> Dictionary:
	if _ver >= 1.0: return _wordt
	var d := smoothstep(0.0, 1.0, _ver)
	var lijnen: Array = []
	for i in maxi(_was["lijnen"].size(), _wordt["lijnen"].size()):      # een streek die er in de andere vorm niet is groeit uit de eerste
		var a: PackedVector2Array = _was["lijnen"][i] if i < _was["lijnen"].size() else _punt_van(_was["lijnen"][0])
		var b: PackedVector2Array = _wordt["lijnen"][i] if i < _wordt["lijnen"].size() else _punt_van(_wordt["lijnen"][0])
		lijnen.append(_tussen(a, b, d))
	return {"lijnen": lijnen, "licht": _tussen(_was["licht"], _wordt["licht"], d), "kop": (_was["kop"] as Vector2).lerp(_wordt["kop"], d), "mond": (_was["mond"] as Vector2).lerp(_wordt["mond"], d)}

static func _punt_van(l: PackedVector2Array) -> PackedVector2Array:
	var uit := PackedVector2Array()
	for _i in N: uit.append(l[l.size() / 2])
	return uit

static func _tussen(a: PackedVector2Array, b: PackedVector2Array, d: float) -> PackedVector2Array:
	var uit := PackedVector2Array()
	for k in mini(a.size(), b.size()): uit.append(a[k].lerp(b[k], d))
	return uit

func _midden() -> Vector2: return Vector2.ZERO

## Waar hij nu is, om zijn nulpunt heen, in eenheden.
func vlak() -> Rect2: return Rect2(Vector2(_om.position) * PX, Vector2(_om.size) * PX)
func ruimte(_zwaait := false) -> Rect2: return vlak().grow(4.0)
func bedekt(p: Vector2) -> bool: return vlak().has_point(p)

func _draw() -> void:
	var q := _nu()
	var h := _houding()
	var voet := Vector2(Rect2(_om).get_center().x, _om.end.y)
	draw_set_transform((voet + Vector2(0.0, h[0])) * PX, h[2], h[1] * PX)
	var lijnen: Array = q["lijnen"].map(func(l: PackedVector2Array) -> PackedVector2Array: return Transform2D(0.0, -voet) * l)
	streep(self, lijnen, _dik, VERF["goud"])
	for i in q["licht"].size(): Schrift.teken_lichtje(self, (q["licht"][i] as Vector2 - voet).floor(), _dik + 1, _t + i * 1.3)
	_teken_gezicht((q["kop"] - voet).floor(), (q["mond"] - voet).floor())

## Deze lijnen als een dikke streek met een rand, en licht van linksboven: zoals het tekenvlak hem tekent.
static func streep(n: CanvasItem, lijnen: Array, dik: int, verf: Dictionary) -> void:
	var fijn := lijnen.map(func(l: PackedVector2Array) -> PackedVector2Array: return Schrijver.verdeel(l, clampi(ceili(Schrijver.lengte(l) / 2.0), 2, 150)))
	for laag: Array in [[dik, "rand", 0, 0], [dik - 1, "diep", 0, 0], [dik - 2, "vol", 0, -1], [dik / 2 - 1, "licht", -dik / 6, -dik / 4]]:
		var rr := maxi(1, laag[0])
		var t := Schrift.rondje(rr, verf[laag[1]])
		for l: PackedVector2Array in fijn: for p in l: n.draw_texture(t, (p + Vector2(laag[2], laag[3]) - Vector2(rr, rr)).round())
