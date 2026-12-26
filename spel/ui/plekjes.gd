# SPDX-License-Identifier: GPL-3.0-or-later
class_name Plekjes
extends Control
## De plekjes van een letter (docs/ONTWERP.md, "Een hand geven"): een plank met drie plekjes, en daartussen twee grijze tandjes met twee armen. Het kind zet zijn letter ergens neer, en ziet hem
## veranderen: vooraan, in het midden, achteraan, of los op de grond. Alles past, en niets is goed of fout. De tandjes hebben geen lichtje, dus het zijn geen letters, en er staat nooit een woord.
##   await r.plekjes("baa")            open tot het kind er klaar mee is: een tik ernaast, DICHT_S niets, of het verhaal gaat verder
##   Plekjes.mag(r)                    alleen als het verhaal op het kind wacht om rond te lopen, en als baab af is
## Een tweede tik op hetzelfde speldje, binnen TWEEDE_S, roept het aan (kern/regie.gd). Sleep hem, of tik op een plekje.

signal gezet(plek: String)             ## "begin", "midden", "eind", of "" = op de grond
signal dicht()

const TWEEDE_S := 4.0
const DICHT_S := 8.0
const PLEKKEN: Array[String] = ["begin", "midden", "eind"]      ## van rechts naar links
const PX := PixelVak.PX
const TAND := "baa_midden"             ## zo ziet een tandje eruit; zijn lichtje laten we weg
const LIJN := -14.5                    ## zo hoog zitten alle armen, in letterhonderdsten
const REIKT := 5.0                     ## zoveel letterhonderdsten steekt een arm uit als hij niemand vasthoudt
const VER := 74.0                      ## eenheden: zo dicht bij een plekje moet hij zijn om daar te landen
const TIK := 10.0
const SPRONG_S := 0.32
const HOUT := Bord.HOUT

var letter := ""
var plek := ""                         ## waar hij nu staat
var hij: LetterWissel
var _s := 0.6                          ## eenheden per letterhonderdste
var _plank := Rect2()
var _grond := Rect2()
var _midden: Array[float] = []         ## x van elk plekje
var _tand: Array[float] = []           ## x van elk tandje
var _boven := 0.0                      ## zo hoog en zo laag komt hij, vanaf de schrijfregel
var _onder := 0.0
var _y := 0.0                          ## de schrijfregel op de plank ...
var _y_grond := 0.0                    ## ... en op de grond
var _armen := [[0.0, 0.0], [0.0, 0.0]]      ## per tandje: hoe ver zijn rechter- en zijn linkerarm al bij de letter is, 0 tot 1
var _sleept := false
var _landt := false
var _greep := Vector2.ZERO             ## van de vinger naar het midden van de letter ...
var _vinger := Vector2.ZERO            ## ... en daar hoort dat midden nu. In een andere vorm ligt zijn nulpunt ergens anders, maar zijn midden blijft onder de vinger
var _neer := Vector2.ZERO
var _op_hem := false
var _bij := ""                         ## boven dit plekje hangt hij nu
var _stil := 0.0
var _t := 0.0
var _tel := 0
var _weg := false

static func maak(letter_: String) -> Plekjes:
	var p := Plekjes.new()
	p.letter = letter_
	p.name = "plekjes"
	p.mouse_filter = Control.MOUSE_FILTER_STOP
	p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return p

## Welke vorm hij op een plekje krijgt. De zes die links niemand vasthouden hebben er twee: los, en vast aan wie voor hem staat.
static func vorm(letter_: String, plek_: String) -> String:
	if plek_ == "": return "los"
	var bron := Schrijver.bron()
	if geeft_hand(letter_): return plek_ if bron.has("%s_%s" % [letter_, plek_]) else "los"
	return "los" if plek_ == "begin" or not bron.has(letter_ + "_eind") else "eind"

static func geeft_hand(letter_: String) -> bool: return Schrijver.bron().has(letter_ + "_begin")

## Heeft hij al zijn vormen? Zo niet, dan gaat de plank niet open: een half beeld zegt iets verkeerds.
static func kan(letter_: String) -> bool:
	var bron := Schrijver.bron()
	return bron.has(letter_ + "_los") and bron.has(letter_ + "_eind") and (not geeft_hand(letter_) or bron.has(letter_ + "_midden"))

# ------------------------------------------------------------------ waar alles ligt

## `vak` = waar anders het tekenvlak ligt, op het scherm.
func leg(vak: Rect2) -> void:
	var k := {}
	for p: String in PLEKKEN + [""]: k[p] = LetterWissel.kader(letter, vorm(letter, p))
	_plank = Rect2(vak.position, Vector2(vak.size.x, roundf(vak.size.y * 0.58)))
	_grond = Rect2(Vector2(vak.position.x, _plank.end.y), Vector2(vak.size.x, vak.size.y - _plank.size.y))
	var tand := Schrijver.kader(Schrijver.romp(TAND)).size.x + 2.0 * (REIKT + LetterFiguur.DIK)
	var breed := 2.0 * tand
	var boven := 0.0
	var onder := 0.0
	for p: String in PLEKKEN:
		breed += k[p].size.x
		boven = maxf(boven, -k[p].position.y)
		onder = maxf(onder, k[p].end.y)
	_s = minf(minf((vak.size.x - 20.0) / breed, (_plank.size.y - 34.0) / (boven + onder)), (_grond.size.y - 22.0) / k[""].size.y)
	_boven = boven * _s
	_onder = onder * _s
	var hout := minf(_plank.size.y, _boven + _onder + 58.0)  # niet meer hout en zand dan er nodig is
	var zand := minf(_grond.size.y, k[""].size.y * _s + 40.0)
	_plank = Rect2(Vector2(vak.position.x, roundf(vak.get_center().y - (hout + zand) * 0.5)), Vector2(vak.size.x, roundf(hout)))
	_grond = Rect2(Vector2(vak.position.x, _plank.end.y), Vector2(vak.size.x, roundf(zand)))
	var over := (vak.size.x - 20.0 - breed * _s) / 5.0       # wat er over is komt overal tussen
	var x := vak.end.x - 10.0 - over * 0.5
	_midden.clear()
	_tand.clear()
	for i in 3:
		_midden.append(x - k[PLEKKEN[i]].size.x * _s * 0.5)
		x -= k[PLEKKEN[i]].size.x * _s + over
		if i == 2: break
		_tand.append(x - tand * _s * 0.5)
		x -= tand * _s + over
	_y = roundf(_plank.position.y + (_plank.size.y - 6.0 + (boven - onder) * _s) * 0.5)
	_y_grond = roundf(_grond.position.y + (_grond.size.y + 4.0 - (k[""].end.y + k[""].position.y) * _s) * 0.5)
	if hij != null: hij.queue_free()
	hij = LetterWissel.van(letter, vorm(letter, plek), _s)
	add_child(hij)
	hij.position = hoort(plek)
	_sleept = false
	_landt = false
	for i in 2: for kant in 2: _armen[i][kant] = 1.0 if _houdt(i, kant) else 0.0
	queue_redraw()

## Waar zijn nulpunt is als hij op dit plekje staat.
func hoort(p: String) -> Vector2:
	var k := LetterWissel.kader(letter, vorm(letter, p), _s).get_center().x
	return Vector2((size.x * 0.5 if p == "" else _midden[PLEKKEN.find(p)]) - k, _y_grond if p == "" else _y).round()

## Het vak van een plekje, op het scherm: daar kan het kind op tikken.
func vak(p: String) -> Rect2:
	if p == "": return _grond
	var i := PLEKKEN.find(p)
	var van := _plank.end.x if i == 0 else _tand[i - 1]
	var tot := _plank.position.x if i == 2 else _tand[i]
	return Rect2(tot, _plank.position.y, van - tot, _plank.size.y)

## Houdt tandje i aan deze kant (0 = rechts, 1 = links) de letter vast? Rechts van een tandje staat wie voor hem komt: die moet dan zelf links een hand geven.
func _houdt(i: int, kant: int) -> bool:
	if _sleept or _landt: return false
	return plek == PLEKKEN[i] and geeft_hand(letter) if kant == 0 else plek == PLEKKEN[i + 1] and vorm(letter, plek) != "los"

func houdt_vast() -> int: return range(4).filter(func(n: int) -> bool: return _houdt(n / 2, n % 2)).size()

# ------------------------------------------------------------------ slepen en tikken

func _gui_input(e: InputEvent) -> void:
	if _weg or e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		_stil = 0.0
		if e.pressed: _pak(e.position)
		else: _laat_los(e.position)
	elif _op_hem and (e is InputEventScreenDrag or e is InputEventMouseMotion):
		_stil = 0.0
		if not _sleept and e.position.distance_to(_neer) < TIK: return
		if not _sleept:
			_sleept = true
			Geluid.speel("plop", -8.0)
		_vinger = e.position + _greep
		_kijk_waar()

func _pak(p: Vector2) -> void:
	_neer = p
	_op_hem = not _landt and Rect2(hij.position + hij.vlak().position, hij.vlak().size).grow(10.0).has_point(p)
	_greep = hij.position + hij.vlak().get_center() - p
	_vinger = p + _greep

func _laat_los(p: Vector2) -> void:
	if _sleept:
		_op_hem = false
		zet(_bij)
		return
	if p.distance_to(_neer) > 40.0: return
	if not _plank.merge(_grond).grow(6.0).has_point(p): return sluit()
	var naar := plek
	for q: String in PLEKKEN: if vak(q).has_point(p): naar = q
	if _grond.has_point(p): naar = ""
	if naar != plek:
		zet(naar)
		return
	hij.doe("stuiter")                                       # een tik op hemzelf: hij zegt nog eens wat hij is
	gezet.emit(plek)

## Hij verandert al terwijl het kind hem boven een plekje houdt.
func _kijk_waar() -> void:
	var m := _vinger
	var waar := ""
	if m.y < _grond.position.y + 10.0: for q: String in PLEKKEN: if absf(m.x - _midden[PLEKKEN.find(q)]) < VER and (waar == "" or absf(m.x - _midden[PLEKKEN.find(q)]) < absf(m.x - _midden[PLEKKEN.find(waar)])): waar = q
	if waar == _bij: return
	_bij = waar
	hij.verander(vorm(letter, waar), 0.22)

## Hij springt naar dit plekje, verandert, en pakt vast wie hij kan pakken.
func zet(p: String) -> void:
	if _weg: return
	_sleept = false
	_landt = true
	_stil = 0.0
	plek = p
	_bij = p
	hij.verander(vorm(letter, p), SPRONG_S)
	if not Hoofd.rust:
		var van := hij.position
		var naar := hoort(p)
		var wie := hij
		var t := hij.create_tween()
		t.tween_method(func(d: float) -> void: wie.position = van.lerp(naar, d) - Vector2(0.0, sin(d * PI) * minf(46.0, van.distance_to(naar) * 0.4)), 0.0, 1.0, SPRONG_S).set_trans(Tween.TRANS_SINE)
		await t.finished
		if not is_instance_valid(self) or _weg or plek != p or _sleept or hij != wie: return
	hij.position = hoort(p)
	_landt = false
	Geluid.speel("hand_klik" if houdt_vast() > 0 else "plop", -4.0)
	if houdt_vast() == 0: hij.doe("stuiter")
	queue_redraw()
	gezet.emit(p)

## Hij springt van zijn speldje op de grond.
func komt_van(p: Vector2) -> void:
	if Hoofd.rust: return
	var naar := hoort("")
	var wie := hij
	_landt = true
	hij.create_tween().tween_method(func(d: float) -> void:
		wie.position = p.lerp(naar, d) - Vector2(0.0, sin(d * PI) * 60.0)
		wie.scale = Vector2.ONE * lerpf(0.4, 1.0, d)
		if d >= 1.0: _landt = false, 0.0, 1.0, 0.45).set_trans(Tween.TRANS_SINE)

func sluit() -> void:
	if _weg: return
	_weg = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	dicht.emit()
	if Hoofd.rust: return queue_free()
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.0, 0.2)
	t.tween_callback(queue_free)

func _process(delta: float) -> void:
	_t += delta
	if _weg: return
	_stil = 0.0 if _sleept or Geluid.praat() else _stil + minf(delta, 0.5)
	if _stil > DICHT_S: return sluit()
	if _sleept: hij.position = hij.position.lerp(_vinger - hij.vlak().get_center(), 1.0 - exp(-delta * 30.0) if not Hoofd.rust else 1.0)
	var beweegt := _sleept or _landt
	for i in 2: for kant in 2:
		var doel := 1.0 if _houdt(i, kant) else 0.0
		beweegt = beweegt or _armen[i][kant] != doel
		_armen[i][kant] = move_toward(_armen[i][kant], doel, delta * 9.0 if not Hoofd.rust else 1.0)
	if beweegt or int(_t * 12.0) != _tel: queue_redraw()     # staat alles stil, dan hoeft het niet elk beeld opnieuw
	_tel = int(_t * 12.0)

# ------------------------------------------------------------------ tekenen

func _draw() -> void:
	var n := get_canvas_item()
	var alles := _plank.merge(_grond)
	PixelVak._vorm(n, Rect2(alles.position + Vector2(0, 5), alles.size), HOUT["schaduw"], 5)
	PixelVak._vorm(n, alles, HOUT["om"], 5)
	PixelVak._vorm(n, alles.grow(-PX), Color("ead7b0"), 5)     # de grond: zand
	var hout := Rect2(_plank.position + Vector2(PX, PX), _plank.size - Vector2(2.0 * PX, 0.0))
	PixelVak._vorm(n, hout, HOUT["lijst"], 4)
	PixelVak._vorm(n, hout.grow(-3.0 * PX), HOUT["vlak"], 3)
	draw_rect(Rect2(hout.position.x, hout.end.y - 4.0 * PX, hout.size.x, 4.0 * PX), HOUT["lijst_donker"])
	draw_rect(Rect2(hout.position.x, hout.end.y - 4.0 * PX, hout.size.x, PX), HOUT["lijst_licht"])
	for i in 3:                                              # drie plekjes, uitgespaard in het hout: het lichtste is waar hij boven hangt
		var p := PLEKKEN[i]
		var k := LetterWissel.kader(letter, vorm(letter, p), _s)
		var v := Rect2(_midden[i] - k.size.x * 0.5 - 2.0, maxf(_plank.position.y + 10.0, _y - _boven - 8.0), k.size.x + 4.0, 0.0)
		v.size.y = minf(_plank.end.y - 12.0, _y + _onder + 8.0) - v.position.y
		var licht := _bij == p and _sleept
		var golf := 0.5 + 0.5 * sin(_t * 2.6 - i * 0.7) if not Hoofd.rust and plek == "" and not _sleept else 0.0
		PixelVak._vorm(n, v, HOUT["naad"].lerp(Color("e8bd74"), 0.75 if licht else 0.22 * golf), 4)
	var top := Schrijver.verdeel(Schrijver.romp(TAND)[0], LetterWissel.N)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(PX, PX))
	for i in 2: _teken_tand(i, top)
	draw_set_transform(Vector2.ZERO)

func _teken_tand(i: int, vorm_: PackedVector2Array) -> void:
	var midden := Schrijver.kader([vorm_]).get_center().x
	var l := PackedVector2Array()
	for p in vorm_: l.append((Vector2(_tand[i] + (p.x - midden) * _s, _y + p.y * _s)) / PX)
	var h := hoort(plek)
	var romp := Schrijver.romp("%s_%s" % [letter, vorm(letter, plek)])
	for kant in 2:
		var eind := l[0] if kant == 0 else l[-1]
		var los := eind + Vector2((REIKT if kant == 0 else -REIKT) * _s / PX, 0.0)
		var hand: Vector2 = (h + (romp[-1][-1] if kant == 0 else romp[0][0]) * _s) / PX      # waar de letter zijn arm heeft: links als hij voor dit tandje staat, en anders rechts
		var naar := los.lerp(hand, _armen[i][kant])
		if kant == 0: l.insert(0, naar)
		else: l.append(naar)
	LetterWissel.streep(self, [l], maxi(3, roundi(LetterFiguur.DIK * _s / PX)), LetterWissel.VERF["dof"])

# ------------------------------------------------------------------ voor de regie

## Mag het nu? Alleen als het verhaal wacht tot het kind iets doet, en er niets anders in beeld is: roept, schrijft of leest het kind, dan is een tik op een speldje een hint.
static func mag(r: Regie) -> bool:
	if not r.op_plek() or not (r.nummer > 1 or 1 in Staat.gegevens["klaar"]): return false
	if r._boek != null and r._boek.is_open(): return false   # het kind bladert in het grote boek (verhaal 3)
	return _wacht(r) and not r.les() and not r.naambord.hangt() and (r._bordwerk == null or r._bordwerk.toeter_in_beeld() == null) and Hoofd.nu.blad() == null

static func _wacht(r: Regie) -> bool: return r.wachten.wacht_nu and r.wachten._raak == null and r.wachten._door == "" and r.wachten._los == null and not r._wacht["soort"] in ["roep", "zelf", "schrijf", "hand"]

static func speel(r: Regie, letter_: String) -> void:
	if not kan(letter_) or not Staat.is_thuis(letter_) or not mag(r) or in_beeld(r) != null: return
	var w: Scherm = r.wereld
	var p := maak(letter_)
	r._boven.add_child(p)
	p.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var maat := w.size
	p.leg(r._vak_vlak())
	r._kom_op(p)
	var speldje := r.paneel.vakje("speld/" + letter_)
	if speldje != null: p.komt_van(speldje.get_global_rect().get_center())
	var nr := [0]
	p.gezet.connect(func(waar: String) -> void:
		nr[0] += 1
		if waar == "": return
		var ik: int = nr[0]
		if r._spreekt.begins_with("klank_") or r._spreekt.begins_with("naam_"): r._wees_stil()
		await r.tot(r._vrij, 5.0)
		if ik == nr[0] and is_instance_valid(p) and not p._weg and _wacht(r): r.klank("klank_" + letter_, true))
	if not Staat.heeft("plekjes_gezien"):
		Staat.vlag("plekjes_gezien")
		r.tussendoor(["zet_hem_maar_neer"])
	while is_instance_valid(p) and not p._weg:
		if r.gestopt or not is_instance_valid(w) or w != r.wereld or not _wacht(r) or r.les():      # het verhaal gaat verder: dan is hij meteen weg
			p.sluit()
			break
		if w.size != maat:                                   # het kind draait zijn toestel: hij staat nog op hetzelfde plekje
			maat = w.size
			p.leg(r._vak_vlak())
		r._stil = 0.0                                        # het kind is bezig: Stip hoeft niet te helpen
		await r.get_tree().process_frame

static func in_beeld(r: Regie) -> Plekjes:
	for n: Node in r._boven.get_children(): if n is Plekjes and not n._weg and not n.is_queued_for_deletion(): return n
	return null
