# SPDX-License-Identifier: GPL-3.0-or-later
class_name Handen
extends RefCounted
## Letters die elkaar een hand geven (docs/ONTWERP.md, "Een hand geven"): zo ziet en doet een kind wat het verschil is tussen een letter vooraan, in het midden en achteraan. De streep naar de
## volgende letter is zijn arm. De regie roept het aan, altijd nadat de letter landde en voor zijn klinkerteken:
##   await r.geeft_hand(0)             op het grote bord: letter 0 pakt de letter erna
##   await r.geeft_hand(0, r.vlak)     op dat onder de hand van het kind
##   await r.zakt_in_het_woord("baa", 0, "eerste_maakt_zich_smal")      hij springt van de tas, hangt eerst los boven zijn plek zoals het kind hem kent, en verandert terwijl hij zakt
## Er lichten drie witte puntjes op, van rechts naar links, en het kind veegt eroverheen. Welke kant op maakt niet uit. Doet het WACHT_S lang niets, dan pakken ze elkaar vanzelf: het is helpen, en
## er is geen antwoord. Links van een letter die niemand vasthoudt komen geen puntjes. Kwam het kind terug nadat het de hand al gaf, dan gaat het meteen vanzelf.

const WACHT_S := 4.0
const HELFT := 0.5                     ## zoveel van het gat moet een veeg over
const NA_S := 0.35                     ## s: zo lang wippen ze samen, voor het bord iets zegt
const HANGT_S := 0.45                  ## s: zo lang hangt een letter los boven zijn plek ...
const ZAKT_S := 1.1                    ## ... en zo rustig zakt en verandert hij

var r: Regie
var laatst := ""                       ## hoe het de laatste keer ging: "veeg", "vanzelf", "meteen" (rust, of al gedaan) of "geen" (hij geeft links geen hand)
var _al := false                       ## de hand van dit hoofdstukje was al gegeven voor het kind terugkwam

func _init(regie: Regie) -> void:
	r = regie
	_al = Staat.hand_gegeven(r.nummer)

func geeft(i: int, v: TekenVlak = null) -> void:
	if _weg(v): return
	var b: Bord = r.bord if v == null else v.bord
	laatst = "geen"
	if not b.geeft_hand(i): return
	if v != null:
		var hier := [v]
		await r.tot(func() -> bool: return _weg(hier[0]) or not hier[0].bord.schuift, 1.5)
		if _weg(v): return
	laatst = "meteen"
	if not Hoofd.rust and not _al: await _vraag(b, i, v)
	if _weg(v): return
	var los := b.open() == i
	r.hoor("hand_klik", -2.0 if laatst in ["veeg", "vanzelf"] else -8.0)
	if los:
		var klaar := [b]
		b.pak_vast()
		await r.tot(func() -> bool: return not is_instance_valid(klaar[0]) or klaar[0].open() < 0, 1.0)
	else: for k: int in [i, i + 1]: b.hup(k)
	if r.gestopt: return
	Staat.geef_hand(r.nummer)
	await r.pauze(NA_S)

func _vraag(b: Bord, i: int, v: TekenVlak) -> void:
	if b.open() != i: b.open_gat(i)
	var maat: Vector2 = r.wereld.size
	await r.pauze(Bord.GAT_S)
	if _weg(v): return
	var p := Puntjes.new()
	p.bord = b
	r._boven.add_child(p)
	p.leg()
	r._zet_wacht("hand", str(b._w["letters"][i]["wie"]))
	var hier := [p, b]
	await r.tot(func() -> bool: return not is_instance_valid(hier[0]) or not is_instance_valid(hier[1]) or hier[0].raak or not r.op_plek() or r.wereld.size != maat, WACHT_S)
	r._zet_wacht("")
	if not is_instance_valid(p): return
	laatst = "veeg" if p.raak else "vanzelf"
	p.klaar()

func _weg(v: Variant) -> bool: return r.gestopt or not r.op_plek() or r.bord == null or not is_instance_valid(r.bord) or v != null and (not is_instance_valid(v) or v.bord == null)

## Waar de puntjes zijn: voor de proefspeler (`pen_van` en `pen_naar` van een veeg), en leeg als er geen zijn.
static func vlakken(r_: Regie) -> Dictionary:
	for p: Node in r_._boven.get_children(): if p is Puntjes and not p.is_queued_for_deletion() and not p.raak and is_instance_valid(p.bord) and p.bord.open() >= 0:
		var g: Rect2 = p.bord.gat_vlak()
		var y: float = p.bord.gat_punten()[1].y
		return {"pen_van": Rect2(g.end.x + 10.0, y - 4.0, 8.0, 8.0), "pen_naar": Rect2(g.position.x - 18.0, y - 4.0, 8.0, 8.0)}
	return {}

# ------------------------------------------------------------------ van los naar zijn vorm in het woord

func zakt_erin(letter: String, i: int, zin: String) -> void:
	if not r.op_plek() or r.bord == null: return
	var b := r.bord
	var l := LetterWissel.van(letter, "los", b._maat * PixelVak.PX / Schrift.HONDERD)
	l.set_process(not Hoofd.rust)
	r._boven.add_child(l)
	var nul := func() -> Vector2: return b._op_scherm(b._s.nul(i) * b._maat)
	var los := l.vlak()
	var boven := func() -> Vector2:                          # recht boven zijn plek, en helemaal in beeld
		var daar := b.vak(i)
		var p := Vector2(daar.get_center().x - los.get_center().x, daar.position.y - 12.0 - los.end.y)
		return Vector2(clampf(p.x, 6.0 - los.position.x, r.wereld.size.x - 6.0 - los.end.x), maxf(p.y, r.wereld.veilig().position.y + 6.0 - los.position.y))
	r.stip.hup_naar(b.vak(i).get_center().x)
	r.hoor("zwiep")
	if not Hoofd.rust:
		var tas := r.paneel.vakje("speld/" + letter)
		var a: Vector2 = tas.get_global_rect().get_center() if tas != null else boven.call()
		r.paneel.hup("speld/" + letter)
		await _reis(l, 0.55, func(d: float) -> void:
			l.global_position = a.lerp(boven.call(), d) - Vector2(0.0, sin(d * PI) * 40.0)
			l.scale = Vector2.ONE * lerpf(0.3, 1.0, d))
		r.hoor("letter_" + letter)
		await r.pauze(HANGT_S)
	if _weg(null) or not is_instance_valid(l) or b != r.bord: return _ruim(l)
	r.zeg(zin)
	if not Hoofd.rust:
		var vorm := str(b._w["letters"][i]["vorm"])
		l.verander(vorm, ZAKT_S)
		await _reis(l, ZAKT_S, func(d: float) -> void: l.global_position = (boven.call() as Vector2).lerp(nul.call(), d * d))
	_ruim(l)
	if _weg(null) or b != r.bord: return
	b.zet_letter(i, "kaal" if Schrift.klinker(b._w, i) != "" else "goud", true)
	b.hup(i)
	r.hoor("plop", -6.0)
	await r.tot(r._vrij)

func _reis(l: LetterWissel, s: float, stap: Callable) -> void:
	var t := l.create_tween()
	t.tween_method(func(d: float) -> void: if not _weg(null): stap.call(d), 0.0, 1.0, s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await r.tot(func() -> bool: return not t.is_running(), s + 1.0)

func _ruim(l: Variant) -> void: if is_instance_valid(l): l.queue_free()

# ------------------------------------------------------------------ de puntjes, en de vinger

## Ligt over het bord zolang er een hand gevraagd wordt, en tekent de puntjes: op de schrijfregel, in het gat. Wit, want een lichtje is geel en een klinkerteken gloeit blauw.
class Puntjes extends Control:
	const NA_ELKAAR_S := 0.16
	const R := 2                           ## kunstpixels
	const TIK := 12.0                      ## eenheden: wie minder ver veegt tikte alleen
	const WIT := Color("ffffff")
	const RAND := Color("4a3a52")
	var bord: Bord
	var raak := false
	var _t := 0.0
	var _op := 0.0                         ## s sinds de hand gegeven is: dan vliegen ze uit elkaar
	var _bij: Array[Vector2] = []
	var _was := Vector2.INF
	var _begin := Vector2.ZERO
	var _van := INF                        ## zoveel van het gat is al geveegd: van hier ...
	var _tot := -INF                       ## ... tot hier

	func leg() -> void:
		var v := bord.get_global_rect() if not bord is TekenBord else (bord.get_parent() as Control).get_global_rect()
		global_position = v.position
		size = v.size
		mouse_filter = Control.MOUSE_FILTER_STOP

	func klaar() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_op = 0.001
		if Hoofd.rust: queue_free()

	func _gui_input(e: InputEvent) -> void:
		if e.device == InputEvent.DEVICE_ID_EMULATION or raak or _op > 0.0 or not (e is InputEventMouse or e is InputEventScreenTouch or e is InputEventScreenDrag): return
		var p: Vector2 = get_global_transform() * e.position
		if e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			accept_event()
			if e.pressed:
				_was = p
				_begin = p
				_van = INF
				_tot = -INF
			else:
				_was = Vector2.INF
				bord.wuif()                                      # een tik, of een veeg ergens anders: hier is mijn hand
		elif _was != Vector2.INF and (e is InputEventScreenDrag or e is InputEventMouseMotion): _veeg(p)

	func _veeg(p: Vector2) -> void:
		var k := bord.geen_hand_onder(_was, p)
		if k >= 0: bord.schud(k)
		var g := bord.gat_vlak()
		if (_was.y + p.y) * 0.5 > g.position.y - 40.0 and (_was.y + p.y) * 0.5 < g.end.y + 40.0 and maxf(_was.x, p.x) > g.position.x and minf(_was.x, p.x) < g.end.x:
			_van = minf(_van, maxf(g.position.x, minf(_was.x, p.x)))
			_tot = maxf(_tot, minf(g.end.x, maxf(_was.x, p.x)))
		_was = p
		if _tot - _van >= g.size.x * HELFT and absf(p.x - _begin.x) >= TIK: raak = true

	func _process(delta: float) -> void:
		_t += delta
		if not is_instance_valid(bord): return queue_free()
		if _op > 0.0:
			_op += delta
			if _op > 0.35: queue_free()
		elif bord.open() >= 0: _bij = bord.gat_punten()
		queue_redraw()

	func _draw() -> void:
		var naar := get_global_transform().affine_inverse()
		for k in _bij.size():
			var er := clampf((_t - k * NA_ELKAAR_S) / 0.14, 0.0, 1.0)
			if er <= 0.0: continue
			var groot := R + int(bord is TekenBord)
			var golf := maxf(0.0, sin(_t * 5.0 - k * 0.9)) if _op <= 0.0 else 0.0
			var p := (naar * _bij[k] + Vector2(0.0, -40.0 * _op)) / PixelVak.PX
			var a := er * (1.0 - minf(1.0, _op / 0.35))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * PixelVak.PX)
			draw_texture(Schrift.rondje(groot + 3, Color(WIT, 0.3)), (p - Vector2.ONE * (groot + 3)).round(), Color(1, 1, 1, a * (0.4 + 0.6 * golf)))
			draw_texture(Schrift.rondje(groot + 1, RAND), (p - Vector2.ONE * (groot + 1)).round(), Color(1, 1, 1, a))
			draw_texture(Schrift.rondje(groot, WIT), (p - Vector2.ONE * groot).round(), Color(1, 1, 1, a))
