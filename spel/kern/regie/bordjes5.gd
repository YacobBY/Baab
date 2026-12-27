# SPDX-License-Identifier: GPL-3.0-or-later
class_name Bordjes5
extends RefCounted
## Kleine spelstukken met borden van verhaal 5 (docs/VERHAAL-5.md, "Spelstukken"). Hoort bij de regie; een hoofdstukje gebruikt `r`:
##   await r.veeg_streepje_weg("dhahaba", "dhahab", {"zinnen": [...], "hints": [...]}) -> bool      het laatste streepje is een sliertje stof: een tik of een veeg, pof, en er staat dhahab
##   await r.woord_groeit("fie", "fiel") -> bool        er komt plaats voor een letter achteraan; daarna r.schrijf_bord("fiel", {"al": 2, ...})
##   await r.woord_groeit("chajr", "chajra", {"rolt": true})      de letter komt zelf: hij rolt over tafel, en blijft achteraan liggen
##   await r.halve_borden("maadhaa", {"na": 2, "zinnen": [...]}) -> bool      twee halve borden met een scheur die past: schuif ze tegen elkaar. Daarna hangt het bord er groot
##   await r.voor_wie({"toren": "tik:toren", "rana": "tik:lantaarn_rana", "nabil": "tik:lantaarn_nabil"}, {"hints": [...]}) -> String      voor wie is het? De eerste als het kind niet kiest.
##                                                      Staat.heeft("belletje_<wie>") zegt het voortaan
## Na al deze hangt het bord er groot, klaar voor r.lees(). false = gestopt. Doet het kind niets, dan gebeurt het na een poosje vanzelf.

const HINT_S := 7.0
const VANZELF_S := 7.0

var r: Regie

func _init(regie: Regie) -> void: r = regie

static func _goud(w: String) -> Array: return Woorden.woord(w)["letters"].map(func(_l: Dictionary) -> String: return "goud")

func _hang(woord: String) -> void:
	if r.bord == null or not is_instance_valid(r.bord) or r.bord.woord != woord: r.toon_bord(woord, _goud(woord))

## Wacht tot `klaar`; ondertussen komen de hints, en daarna gebeurt het vanzelf. false = gestopt.
func _wacht(klaar: Callable, hints: Array) -> bool:
	var over := hints.duplicate()
	var stil := [0.0]
	await r.tot(func() -> bool:
		r._stil = 0.0
		if r._spreekt == "": stil[0] += minf(r.get_process_delta_time(), 0.5) if not Hoofd.rust else 0.5
		if stil[0] > HINT_S and not over.is_empty():
			stil[0] = 0.0
			r.tussendoor([over.pop_front()])
		return klaar.call() or over.is_empty() and stil[0] > VANZELF_S)
	return not r.gestopt

# ------------------------------------------------------------------ een streepje te veel

func veeg_weg(woord: String, wordt: String, hoe := {}) -> bool:
	if r.gestopt: return false
	_hang(woord)
	await r.pauze(0.3)
	if r.gestopt: return false
	var a: Array = Woorden.woord(woord)["letters"]
	var b: Array = Woorden.woord(wordt)["letters"]
	var i := a.size() - 1
	for k in a.size(): if a[k]["klinker"] != b[k]["klinker"]: i = k
	var v := Veeg.new()
	v.bord = r.bord
	v.weg = i
	v.anders.connect(func(k: int) -> void:                  # de andere zitten vast, en zeggen hun stukje
		r.bord.hup(k)
		if r._spreekt == "": r.klank(str(a[k]["zegt"]), true))
	r._boven.add_child(v)
	r.tree_exiting.connect(v.queue_free)
	r._zet_wacht("tik", "streepje")
	r.groot = v
	r.zeg(hoe.get("zinnen", []))
	var hij := [v]
	if not await _wacht(func() -> bool: return not is_instance_valid(hij[0]) or hij[0].geveegd, hoe.get("hints", [])): return false
	r._zet_wacht("")
	r.groot = null
	if is_instance_valid(v): v.geveegd = true                # ook als het vanzelf ging
	r.hoor("streepje_pof")
	if is_instance_valid(v) and not Hoofd.rust:
		v.waai_weg()
	elif is_instance_valid(v): v.queue_free()
	if is_instance_valid(r.bord): r.bord.zet(wordt, _goud(wordt))
	if is_instance_valid(r.bord): r.bord.hup(i)
	await r.pauze(0.6)
	return not r.gestopt

## Ligt over het bord: het losse streepje wiebelt, en waait weg als het kind het aanraakt of erlangs veegt.
class Veeg extends Control:
	signal anders(i: int)
	var bord: Bord
	var weg := 0
	var geveegd := false
	var _p := Vector2.ZERO
	var _t := 0.0
	var _pof := -1.0
	func _init() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_STOP
	func _teken(i: int) -> Vector2: return bord.plek_van_teken(i)
	func _has_point(p: Vector2) -> bool: return not geveegd and is_instance_valid(bord) and _welk(p) >= 0
	## Het losse streepje heeft een ruim vlak: het is klein, en een vinger is dik.
	func _welk(p: Vector2) -> int:
		var uit := -1
		var af := 34.0
		for i in bord._letters.size():
			if bord._w["letters"][i]["klinker"] == "": continue
			var d := p.distance_to(_teken(i)) * (0.7 if i == weg else 1.0)
			if d < af:
				af = d
				uit = i
		return uit
	func _gui_input(e: InputEvent) -> void:
		if e.device == InputEvent.DEVICE_ID_EMULATION or geveegd: return
		if e is InputEventScreenDrag or e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT: if _welk(e.position) == weg: geveegd = true
		if not Scherm.is_tik(e): return
		accept_event()
		var i := _welk(e.position)
		if i == weg: geveegd = true
		elif i >= 0: anders.emit(i)
	## Begint de veeg ernaast, op het bord, dan telt hij ook.
	func _input(e: InputEvent) -> void:
		if geveegd or e.device == InputEvent.DEVICE_ID_EMULATION or not is_instance_valid(bord): return
		if (e is InputEventScreenDrag or e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT) and e.position.distance_to(_teken(weg)) < 30.0: geveegd = true
	func vlakken() -> Dictionary: return {"ding:streepje": Rect2(_teken(weg) - Vector2(28, 28), Vector2(56, 56))} if is_instance_valid(bord) and not geveegd else {}
	func waai_weg() -> void:
		_pof = 0.0
		_p = _teken(weg)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _process(dt: float) -> void:
		_t += dt
		if _pof >= 0.0: _pof += dt
		if _pof > 0.9: queue_free()
		queue_redraw()
	func _draw() -> void:
		if _pof < 0.0:
			if not is_instance_valid(bord) or geveegd: return
			var m := _teken(weg)                             # stof eromheen: dit streepje zit los
			draw_texture_rect(TekenLicht.gloed(), Rect2(m - Vector2(34, 28), Vector2(68, 56)), false, Color(1, 1, 1, 0.28 + 0.2 * sin(_t * 5.0)))
			for i in 5: draw_rect(Rect2((m + Vector2(sin(_t * 1.7 + i * 1.3) * 22.0, cos(_t * 1.3 + i * 2.1) * 9.0) ).round(), Vector2(2.7, 2.7)), Color(1.0, 0.97, 0.88, 0.8))
			return
		for i in 14:
			var ver := _pof * (40.0 + i * 7.0)
			var p := _p + Vector2(-ver * 0.9 + sin(i * 2.4) * 14.0, sin(i * 1.7) * 14.0 - ver * 0.45)
			var tex := Schrift.rondje(1 + i % 3, Color("e9dcc4"))
			draw_texture_rect(tex, Rect2((p / PixelVak.PX).round() * PixelVak.PX, tex.get_size() * PixelVak.PX), false, Color(1, 1, 1, clampf(1.6 - _pof * 2.0, 0.0, 1.0)))

# ------------------------------------------------------------------ een woord dat langer wordt

## Wie er al stond schuift op, en geeft de nieuwe een hand als hij dat kan. `hoe`:  rolt   de nieuwe letter komt zelf aanrollen; zonder blijft zijn plek leeg, en schrijft het kind hem straks
func groeit(woord: String, wordt: String, hoe := {}) -> bool:
	if r.gestopt: return false
	_hang(woord)
	await r.pauze(0.25)
	if r.gestopt: return false
	var a: Array = Woorden.woord(woord)["letters"]
	var b: Array = Woorden.woord(wordt)["letters"]
	var standen := range(b.size()).map(func(k: int) -> String: return "weg" if k >= a.size() else "kaal" if a[k]["klinker"] != b[k]["klinker"] and b[k]["klinker"] != "" else "goud")
	r.bord.zet(wordt, standen)
	r.bordwerk()._woord = Woorden.woord(wordt)
	r.hoor("hand_klik")
	r.bord.hup(a.size() - 1)
	await r.pauze(0.45)
	if r.gestopt or not is_instance_valid(r.bord): return false
	if not hoe.get("rolt", false):
		r.bord.zet_letter(a.size(), "dof")
		await r.pauze(0.3)
		return not r.gestopt
	for k in range(a.size(), b.size()):
		await _rolt(str(b[k]["wie"]), r.bord.vak(k))
		if r.gestopt or not is_instance_valid(r.bord): return false
		r.bord.zet_letter(k, "goud")
		r.hoor("marboeta_snurkt" if b[k]["wie"] == "marboeta" else "hand_klik", -4.0)
		await r.pauze(0.35)
	for k in a.size(): if standen[k] == "kaal":
		await r.teken_landt(k)
		if r.gestopt: return false
	return not r.gestopt

## Rond als een broodje, dus hij rolt: van opzij, over de onderkant van het bord, tot op zijn plek.
func _rolt(letter: String, vak: Rect2) -> void:
	if Hoofd.rust: return
	var l := LetterFiguur.maak(letter, clampf(vak.size.y * 0.8, 40.0, 90.0))
	l.z_index = 5
	r._boven.add_child(l)
	var naar := vak.get_center()
	var van := Vector2(-40.0, naar.y + 26.0)
	r.hoor("knikker_rolt", -10.0)
	var t := l.create_tween()
	t.tween_method(func(d: float) -> void:
		l.position = van.lerp(naar, d) + Vector2(0, -absf(sin(d * PI * 3.0)) * 7.0)
		l.rotation = (d - 1.0) * TAU * 1.5, 0.0, 1.0, 1.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await r.tot(func() -> bool: return not t.is_running(), 2.0)
	if is_instance_valid(l): l.queue_free()

# ------------------------------------------------------------------ twee halve borden

func halve(woord: String, hoe := {}) -> bool:
	if r.gestopt: return false
	r.sluit_bord()
	var v := Helften.new()
	v.woord = woord
	v.na = int(hoe.get("na", Woorden.woord(woord)["letters"].size() / 2))
	r.groot = v
	r._boven.add_child(v)
	var maat: Vector2 = Regie.maat_bord(r.wereld.veilig(), r.paneel)
	v.leg(maat, Vector2(r.wereld.veilig().get_center().x, r.wereld.veilig().position.y + (r.paneel.position.y - r.wereld.veilig().position.y) * 0.2 + maat.y * 0.5))
	r._kom_op(v)
	r._zet_wacht("tik", "helften")
	r.zeg(hoe.get("zinnen", []))
	var hij := [v]
	if not await _wacht(func() -> bool: return not is_instance_valid(hij[0]) or hij[0].vast, hoe.get("hints", [])): return false
	r._zet_wacht("")
	if is_instance_valid(v) and not v.vast: await v.schuif_dicht()
	if r.gestopt: return false
	r.hoor("borden_klik")
	r.groot = null
	r.toon_bord(woord, _goud(woord))
	if is_instance_valid(v): v.queue_free()
	if is_instance_valid(r.bord): for k in r.bord._letters.size(): r.bord.hup(k)
	await r.pauze(0.6)
	return not r.gestopt

class Helften extends Control:
	const DICHTBIJ := 16.0                     ## eenheden: zo dichtbij klikken ze vast
	const UIT_ELKAAR := 46.0
	var woord := ""
	var na := 2
	var vast := false
	var _stuk: Array[Control] = []             ## rechts (het begin van het woord), en links
	var _af := UIT_ELKAAR
	var _pakt := Vector2.INF
	var _af_was := 0.0
	var _dicht := false
	var _m := Vector2.ZERO
	var _keer := 1.0

	func _init() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_STOP
	func leg(maat: Vector2, midden: Vector2) -> void:
		_m = midden
		_keer = minf(1.0, (get_parent().size.x - 24.0) / (maat.x + UIT_ELKAAR * 2.0))
		for kant in 2:
			var h := Helft.new()
			h.links = kant == 1
			h.size = maat
			h.pivot_offset = maat * 0.5
			var b := Bord.new()
			b.size = maat
			b.tikbaar = false
			b.toon_hokjes = false
			b.mouse_filter = Control.MOUSE_FILTER_IGNORE
			h.add_child(b)
			add_child(h)
			b.zet(woord, Bordjes5._goud(woord))
			h.scheur = (b.vak(na - 1).position.x + b.vak(na).end.x) * 0.5 - b.global_position.x
			_stuk.append(h)
		_zet()
	func _zet() -> void:
		for h: Helft in _stuk:
			var kant := -1.0 if h.links else 1.0
			h.scale = Vector2.ONE * _keer
			h.position = _m - h.size * 0.5 + Vector2(kant * _af * _keer, 0.0)
			h.rotation = kant * 0.05 * clampf(_af / UIT_ELKAAR, 0.0, 1.0)
	func schuif_dicht() -> void:
		if vast or _dicht: return
		_dicht = true
		if not Hoofd.rust and is_inside_tree():
			var t := create_tween()
			t.tween_method(func(d: float) -> void:
				_af = d
				_zet(), _af, 0.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
			await t.finished
		vast = true
	func _has_point(p: Vector2) -> bool: return not _stuk.is_empty() and Rect2(_m - _stuk[0].size * 0.5 * _keer, _stuk[0].size * _keer).grow(UIT_ELKAAR + 8.0).has_point(p)
	func _gui_input(e: InputEvent) -> void:
		if e.device == InputEvent.DEVICE_ID_EMULATION or _dicht: return
		if e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			accept_event()
			if e.pressed:
				_pakt = e.position
				_af_was = _af
			elif _pakt != Vector2.INF:                       # een tik: dan schuiven ze zelf. Halverwege losgelaten ook
				_pakt = Vector2.INF
				schuif_dicht()
		elif (e is InputEventScreenDrag or e is InputEventMouseMotion) and _pakt != Vector2.INF:
			var kant := -1.0 if _pakt.x < _m.x else 1.0
			_af = clampf(_af_was + (e.position.x - _pakt.x) * kant / (2.0 * _keer), 0.0, UIT_ELKAAR * 1.3)
			_zet()
			if _af < DICHTBIJ:
				_pakt = Vector2.INF
				schuif_dicht()
	func vlakken() -> Dictionary: return {"ding:helften": Rect2(_m - Vector2(60, 40), Vector2(120, 80))}

## De helft van een bord: een vorm met tanden aan de kant van de scheur, en daarbinnen het hele bord. Wat erbuiten valt zie je niet.
class Helft extends Control:
	const TANDEN := [0.0, 9.0, -5.0, 7.0, -9.0, 4.0, -3.0, 10.0, -6.0, 0.0]
	var links := false
	var scheur := 0.0:
		set(w):
			scheur = w
			queue_redraw()
	func _init() -> void:
		clip_children = CanvasItem.CLIP_CHILDREN_ONLY
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var p := PackedVector2Array()
		for i in TANDEN.size(): p.append(Vector2(scheur + TANDEN[i], 1.0 + (size.y - 2.0) * i / (TANDEN.size() - 1)))
		var x := 1.0 if links else size.x - 1.0              # niet verder dan het hout: waar daarachter niets ligt werd het in de browser zwart
		p.append(Vector2(x, size.y - 1.0))
		p.append(Vector2(x, 1.0))
		draw_colored_polygon(p, Color.WHITE)

# ------------------------------------------------------------------ voor wie is het?

func voor_wie(keus: Dictionary, hoe := {}) -> String:
	if r.gestopt: return ""
	var t := Wachten.Taak.new().zegt(str(hoe.get("vraag", ""))).gloeit().anders_vanzelf()
	t.plek = r.reis.plek
	t.hoe = keus.values()
	t.hints = hoe.get("hints", [])
	if await r.wachten._kies([t]) == null or r.gestopt: return ""
	var uit: String = keus.keys()[0]
	for wie: String in keus: if str(keus[wie]).get_slice(":", 1) == r.wachten._op.trim_prefix("tas:"): uit = wie
	for wie: String in keus: Staat.vlag("belletje_" + wie, wie == uit)
	Staat.bewaar()
	return uit
