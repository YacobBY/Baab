# SPDX-License-Identifier: GPL-3.0-or-later
class_name EigenNaam
extends Control
## Een leeg bord en een kwast (docs/VERHAAL-7.md, "Zo gaat je eigen naam"): het kind schrijft of tekent wat het wil, met zoveel streken als het wil. Er is geen lijn, geen pijl en geen gleuf, en het
## spel leest het niet. Hoort bij kern/regie/eigennaam.gd; klein in een plek:
##   toneel.add_child(EigenNaam.klein(kade["borden"]["naam"]))      {midden, breed, hoog}, net als EigenBord
## De streken staan als deel van het bord bewaard (0 tot 1 breed), in Staat.gegevens["eigen_naam"]: alleen op dit toestel.

const PX := PixelVak.PX
const DIK := 5                         ## kunstpixels: halve dikte van de kwast
const HAAL := 60.0

var kleur := "geel"
var stilte := 0.0
var lijnen: Array[PackedVector2Array] = []      ## in kunstpixels van het bord
var _vinger := -1
var _nat := 0.0                        ## zo ver streek de kwast sinds het vorige geluid
var _t := 0.0
var _verf := Node2D.new()
var _bovenop := Node2D.new()

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for q: Array in [[_verf, _teken_verf], [_bovenop, _teken_kwast]]:
		q[0].scale = Vector2(PX, PX)
		q[0].draw.connect(q[1])
		add_child(q[0])

func maat() -> Vector2: return size / PX
func leeg() -> bool: return lijnen.is_empty()

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		var nr: int = e.index if e is InputEventScreenTouch else 0
		if e.pressed and _vinger < 0:
			_vinger = nr
			lijnen.append(PackedVector2Array([_binnen(e.position / PX)]))
			Geluid.speel("kwast_streek", -4.0)
			_nat = 0.0
		elif not e.pressed and nr == _vinger: _vinger = -1
		stilte = 0.0
		_verf.queue_redraw()
	elif _vinger >= 0 and (e is InputEventScreenDrag and e.index == _vinger or e is InputEventMouseMotion):
		var p := _binnen(e.position / PX)
		stilte = 0.0
		if p.distance_to(lijnen[-1][-1]) < 1.5: return
		_nat += p.distance_to(lijnen[-1][-1])
		if _nat > HAAL:
			_nat = 0.0
			Geluid.speel("kwast_streek", -8.0)
		lijnen[-1].append(p)
		_verf.queue_redraw()

func _binnen(p: Vector2) -> Vector2: return p.clamp(Vector2(11, 11), maat() - Vector2(11, 13))

func _process(delta: float) -> void:
	_t += delta
	stilte = 0.0 if _vinger >= 0 else stilte + (minf(delta, 0.5) if not Hoofd.rust else 0.25)
	_bovenop.queue_redraw()

func _draw() -> void: PixelVak.maak(Bord.HOUT["vlak"], Bord.HOUT["om"])._draw(get_canvas_item(), Rect2(Vector2.ZERO, size))
func _teken_verf() -> void: streek(_verf, lijnen, DIK, EigenBord.KLEUR[kleur])

static func streek(op: CanvasItem, lijnen_: Array, dik: int, verf: Dictionary) -> void:
	for laag: Array in [[dik + 1, "rand", 0], [dik, "diep", 0], [dik - 1, "vol", -1]]:
		var rr := maxi(1, laag[0])
		var t := Schrift.rondje(rr, verf[laag[1]])
		for l: PackedVector2Array in lijnen_: for p in (Schrijver.verdeel(l, clampi(ceili(Schrijver.lengte(l) / maxf(1.0, dik * 0.5)), 2, 400)) if l.size() > 1 else l): op.draw_texture(t, (p + Vector2(0, laag[2]) - Vector2(rr, rr)).round())

func _teken_kwast() -> void:
	var p := lijnen[-1][-1] if _vinger >= 0 and not lijnen.is_empty() else maat() * Vector2(0.62, 0.52) + Vector2(sin(_t * 1.6) * 6.0, cos(_t * 1.3) * 3.0)
	if _vinger < 0 and not lijnen.is_empty(): return         # de kwast ligt alleen klaar zolang er nog niets staat
	var k: Dictionary = EigenBord.KLEUR[kleur]
	_bovenop.draw_texture(TekenLicht.kwast(k["vol"], k["diep"], k["rand"]), (p - Vector2(2, 60)).round())

# ------------------------------------------------------------------ bewaren, en klein

## De plaats telt in breedtes van het bord, en de hoogte ook: zo blijft het op elk scherm even breed.
func bewaar() -> void:
	var s := 1000.0 / maxf(maat().x, 1.0)
	Staat.gegevens["eigen_naam"] = {"kleur": kleur, "hoog": maat().y / maxf(maat().x, 1.0), "lijnen": lijnen.map(func(l: PackedVector2Array) -> String: return EigenBord._schrijf(Transform2D(0.0, Vector2(s, s), 0.0, Vector2.ZERO) * l, l.size() > 2))}
	Staat.bewaar()
static func is_er() -> bool: return not Staat.gegevens.get("eigen_naam", {}).is_empty() and not Staat.gegevens["eigen_naam"]["lijnen"].is_empty()
## Voor "Voor grote mensen": weg, en het bord is weer leeg.
static func wis() -> void:
	Staat.gegevens.erase("eigen_naam")
	Staat.bewaar()
static func _bewaard(schaal: float) -> Array[PackedVector2Array]:
	var uit: Array[PackedVector2Array] = []
	for t: String in Staat.gegevens.get("eigen_naam", {}).get("lijnen", []): uit.append(Transform2D(0.0, Vector2(schaal, schaal), 0.0, Vector2.ZERO) * EigenBord._lees(t))
	return uit
## Wat er al stond komt terug, om verder te schrijven.
func haal_terug() -> void:
	if not is_er(): return
	kleur = str(Staat.gegevens["eigen_naam"]["kleur"]) if EigenBord.KLEUR.has(Staat.gegevens["eigen_naam"]["kleur"]) else kleur
	lijnen = _bewaard(maat().x / 1000.0)
	_verf.queue_redraw()

## Klein op leeg hout: wat het kind schreef past er altijd helemaal op.
static func klein(g: Dictionary) -> Node2D:
	var n := Klein.new()
	n.position = Vector2(g["midden"][0], g["midden"][1]).round()
	n.ruim = Vector2(g["breed"], g["hoog"])
	n.z_index = int(g.get("laag", 3000))
	return n
class Klein extends Node2D:
	var ruim := Vector2(40, 16)
	func _draw() -> void:
		if not EigenNaam.is_er(): return
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var l := EigenNaam._bewaard(1.0)
		var k := Schrijver.kader(l)
		var s := minf(0.16, minf((ruim.x - 4.0) / maxf(k.size.x, 1.0), (ruim.y - 4.0) / maxf(k.size.y, 1.0)))
		var verf: Dictionary = EigenBord.KLEUR.get(Staat.gegevens["eigen_naam"]["kleur"], EigenBord.KLEUR["geel"])
		for q: PackedVector2Array in l:
			var w := Transform2D(0.0, Vector2(s, s), 0.0, -k.get_center() * s) * q
			for p in (Schrijver.verdeel(w, clampi(ceili(Schrijver.lengte(w) * 1.5), 2, 300)) if w.size() > 1 else w): draw_rect(Rect2(p.round() - Vector2(1, 1), Vector2(2, 2)), verf["vol"])

func ga_weg() -> void: if has_meta("weg"): (get_meta("weg") as Callable).call()
func vlakken() -> Dictionary: return {"ding:naambord": get_global_rect().grow(-20.0), "naam:klaar": (get_node("toeter_klaar") as Control).get_global_rect()} if has_node("toeter_klaar") else {}
