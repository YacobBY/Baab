# SPDX-License-Identifier: GPL-3.0-or-later
class_name Stipje
extends Node2D
## Een dier los van de plek: Stip onder een bord, of op het beginscherm. Hupt, wijst, luistert en telt.
##   var s := Stipje.maak(Stipje.PLAAT)     s.position = waar haar voeten staan      s.hup_naar(x)      s.doe("wijs", 1.2)      s.luister(true)
##   var s := Stipje.maak(Stipje.OP_DE_PLANK)      zonder staart: die tekent haar plank, erachter (ui/plank.gd)

## Haar vel in beeld/dieren en beeld/portretten, overal waar ze staat. Noem je het anders, zet dan ook start.gd om: die haalt het vast op.
const PLAAT := "stip"
const OP_DE_PLANK := PLAAT + "@plank"  ## zo staat ze onder een bord
const MET_BORDJE := PLAAT + "@bordje"  ## met haar eigen bordje om, uit hoofdstukje 34
static var bordje_om := false          ## vanaf hoofdstukje 35 zet de regie dit vanzelf; 34 doet het zelf, als het bordje af is

## Haar vel zoals ze er nu uitziet, en hetzelfde zonder staart, voor op een plank. In een hoofdstukje altijd deze twee; het beginscherm neemt PLAAT.
static func nu() -> String: return MET_BORDJE if bordje_om else PLAAT
static func op_de_plank() -> String: return MET_BORDJE + "plank" if bordje_om else OP_DE_PLANK

const WIP_S := 2.6                     ## om de zoveel tellen wipt ze even

var plaat := PLAAT
var kijkt := 3                         ## 0 naar rechts, 3 naar links; 1 en 2 van achteren
var houding := "rust"
var hupt := true                       ## staat nooit helemaal stil
var mag := Callable()                  ## f(punt) -> bool: mag de gouden stip onder haar plank hier hangen? Zo niet, dan houdt ze haar staart zolang achter haar rug
var _doel := INF
var _van := 0.0
var _sprong := 1.0                     ## 0 tot 1: onderweg
var _even := 0.0
var _t := randf() * 3.0
var _knipper := 2.0
var _zwaai := 0.0                      ## haar staart onder de plank: -2 (hij sleept achter haar aan) tot 2 ...
var _zwaai_v := 0.0                    ## ... en hoe hard hij zwaait

static func maak(plaat_: String, kijkt_ := 3) -> Stipje:
	var s := Stipje.new()
	s.plaat = plaat_
	s.kijkt = kijkt_
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return s

func hup_naar(x: float) -> void:
	if absf(x - position.x) < 3.0: return
	if Hoofd.rust:
		position.x = x
		return
	kijkt = 0 if x > position.x else 3
	_van = position.x
	_doel = x
	_sprong = 0.0

## Een sprongetje op de plaats.
func hup() -> void:
	if Hoofd.rust or _sprong < 1.0: return
	_van = position.x
	_doel = position.x
	_sprong = 0.0

## Wie hier tikt bedoelt haar: ook op de gouden stip onder haar plank.
func vlak() -> Rect2:
	var v := Rect2(position - Vector2(34, 60), Vector2(68, 72))
	return v if stip() == Vector2.INF else v.merge(Rect2(position + stip() - Vector2(12, 12), Vector2(24, 24)))

## Er tikt iemand op haar.
func giechel() -> void:
	hup()
	doe("blij", 0.6)

func doe(naam: String, s := 1.0) -> void:
	houding = naam
	_even = s

## Het oor is open: haar oren gaan rechtop, met een poot erachter, tot het weer dicht is. Wie dat niet kan kijkt goed.
func luister(ja: bool) -> void:
	if ja: doe("luistert" if _heeft("luistert") else "kijk", INF)
	elif houding in ["luistert", "kijk"]: doe("rust", 0.0)

func _heeft(naam: String) -> bool: return Platen.heeft("dieren", "%s/%s/0" % [plaat, naam])

func _process(delta: float) -> void:
	_t += delta
	_knipper -= delta
	if _knipper < -0.12: _knipper = randf_range(1.8, 4.0)
	if _even > 0.0:
		_even -= delta
		if _even <= 0.0: houding = "rust"
	if _sprong < 1.0:
		_sprong = minf(1.0, _sprong + delta / (0.34 if Hup.kan(plaat) else 0.26))
		position.x = lerpf(_van, _doel, _sprong)
	var sleept := -1.9 if _sprong < 1.0 and _doel != _van else 0.35 * sin(_t * 1.7)
	_zwaai_v += ((sleept - _zwaai) * 90.0 - _zwaai_v * 7.0) * minf(delta, 0.05)
	_zwaai = clampf(_zwaai + _zwaai_v * minf(delta, 0.05), -2.4, 2.4)
	queue_redraw()

## [welk beeldje, zoveel kunstpixels van de vloer].
func _stand() -> Array:
	var springt := Hup.kan(plaat)
	if _sprong < 1.0:
		if springt: return [Hup.beeld(_sprong), Hup.boog(_sprong) * clampf(absf(_doel - _van) / PixelVak.PX * 0.2, 9.0, 16.0)]
		return ["loop" + ("A" if _sprong < 0.5 else "B"), sin(_sprong * PI) * 9.0]
	var ab := houding + "AB"[int(_t * 5.5) % 2]
	if springt:
		if houding == "telt": return ["telt" + "AB"[int(_t * 2.6) % 2], 0.0]
		if _heeft(ab): return [ab, 0.0]
		if houding != "rust" or not hupt or Hoofd.rust: return [houding, 0.0]
		var w := Hup.wip(fmod(_t, WIP_S) * 1000.0)
		return w if w[0] != "rust" or _knipper >= 0.0 else ["knipper", 0.0]
	var op := maxf(0.0, sin(_t * 2.3) - 0.75) * 8.0 if hupt and not Hoofd.rust else 0.0
	return [ab if _heeft(ab) else "knipper" if houding == "rust" and _knipper < 0.0 else houding, op]

## Welk plaatje van haar staart: 0 is ver naar achteren gezwaaid, 2 hangt stil.
func _staart() -> int: return clampi(roundi(_zwaai), -2, 2) + 2 if not Hoofd.rust else 2

## Waar op haar plank de gouden stip aan die staart hangt, vanaf haar voeten. INF = hij hangt er nu niet. In een sprong telt waar ze landt.
func stip() -> Vector2:
	if not plaat in [OP_DE_PLANK, MET_BORDJE + "plank"]: return Vector2.INF
	var hangt := func(nr: int) -> Vector2: return (Platen.anker("dieren", "%s/plank_staart%d" % [PLAAT if plaat == OP_DE_PLANK else MET_BORDJE, nr], "stip", kijkt) + Vector2(0.5, 0.5)) * PixelVak.PX
	if mag.is_valid() and not mag.call(Vector2(_doel if _sprong < 1.0 else position.x, position.y) + hangt.call(2)): return Vector2.INF
	return hangt.call(_staart()) - Vector2(0.0, roundf(_stand()[1]) * PixelVak.PX)

func glinster() -> void: Glinster.op(self, stip, PixelVak.PX)

## Haar staart, op het doek van haar plank. Hij gaat met haar op en neer, en zwaait na als ze landt.
func teken_staart(op: Node2D) -> void:
	var q := Platen.dier(plaat, "staart%d" % _staart(), kijkt)
	if q == null or not visible or stip() == Vector2.INF: return
	op.draw_set_transform(position - op.position, 0.0, Vector2(PixelVak.PX, PixelVak.PX))
	op.draw_texture_rect(q.tex, Rect2(q.schuif - Vector2(0, roundf(_stand()[1])), q.maat()), false)

func _draw() -> void:
	var st := _stand()
	var q := Platen.dier(plaat, st[0], kijkt)
	if q == null: return
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(PixelVak.PX, PixelVak.PX))
	for i in 4: draw_rect(Rect2(-11 + i, -2 + i * 0 + i, 22 - 2 * i, 1), Color(0.2, 0.15, 0.3, 0.16))
	draw_texture_rect(q.tex, Rect2(q.schuif - Vector2(0, roundf(st[1])), q.maat()), false)
