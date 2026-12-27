# SPDX-License-Identifier: GPL-3.0-or-later
class_name TorenWerk
extends ZeeSpel
## De kleine spelstukken van verhaal 7 (docs/VERHAAL-7.md, "Spelstukken").
##   await r.schrijf_donker("daad", "gleuf", [...], er_komt_niets, ["lichtje_een_boven"]) -> Dictionary      als r.schrijf, maar er komt geen lichtje: het puntje blijft donker. Stip hupt op de rand van het
##                                       tekenvlak, en er_komt_niets(stip) loopt (het verhaal: iedereen kijkt omhoog). Daarna steekt ze het aan met het puntje van haar staart. De laatste lijst = als de romp er staat
##   await r.donker_getikt(4.0) -> String      in er_komt_niets: het kind mag tikken. "stip" = op haar (meteen), "puntje" = alleen op het donkere puntje (een zacht tikje, en verder niets), "" = nergens op
##   await r.over_zee("saad", [x, y])    wat het kind net op het glas schreef gaat als een baan van licht over de zee, en landt daar (kunstpixels): bij zijn bootje
##   r.grapjes["glas"] = r.glas_vrij     schrijven op het glas van de lamp, elke letter, zo vaak als het kind wil
##   await r.mand_voorbij("raam", {"zinnen": ["wachter_daar_ben_ik_weer"]})      de mand komt voor een raam langs omhoog, hangt even stil, en gaat verder. "beeld": "wachter@mand", "blijft": true
##   await r.roetsj(["baba", "speler", "maatje"], {"baan": [[x, y], ...]})       achter elkaar van de leuning; zonder "baan" die uit "roetsj" in <plek>.json

# ------------------------------------------------------------------ het lichtje dat niet komt

func schrijf_donker(letter: String, hulp: String, zinnen: Array, er_komt_niets: Callable, lichtje: Array = []) -> Dictionary:
	if r.gestopt: return {}
	var u := [{}, false]
	var schrijf := func() -> void:
		u[0] = await r.schrijf(letter, "los", hulp, zinnen, lichtje)
		u[1] = true
	schrijf.call()
	var v := [r.vlak]
	if not is_instance_valid(v[0]): return u[0]
	v[0].donker = true
	var waar := [Vector2.INF]
	v[0].bleef_donker.connect(func(p: Vector2) -> void: waar[0] = p)
	await r.tot(func() -> bool: return u[1] or waar[0] != Vector2.INF)
	if r.gestopt or u[1]: return u[0]
	r._zet_wacht("")                                         # het kind hoeft niets: zijn letter is goed
	_puntje = waar[0]
	_stip_op_de_rand(v[0])
	if er_komt_niets.is_valid(): await er_komt_niets.call(_stip)
	if r.gestopt: return {}
	if is_instance_valid(v[0]): await _stip_steekt_aan(v[0], waar[0])
	await r.tot(func() -> bool: return u[1] or not is_instance_valid(v[0]), 8.0)
	return u[0]

const OP_DE_RAND := 40.0                ## eenheden van de zijkant van het tekenvlak: daar staat ze eerst

var _stip: Stipje                      ## Stip op de rand van het tekenvlak ...
var _staart: Staart                    ## ... en haar staart
var _puntje := Vector2.INF             ## het donkere puntje, op het scherm

## Ze komt van opzij de rand van het tekenvlak op gehupt. Ze is er dus al als het verhaal omhoog kijkt, en een tik op haar telt.
func _stip_op_de_rand(v: TekenVlak) -> void:
	if Hoofd.rust: return
	var op_de_plek: Variant = r.wereld.dier("maatje") if r.op_plek() else null
	if is_instance_valid(op_de_plek): op_de_plek.visible = false
	var s := Stipje.maak(Stipje.op_de_plank(), 0)            # zonder haar eigen staart: die tekent Staart
	s.mag = func(_p: Vector2) -> bool: return false
	s.hupt = false
	s.position = Vector2(v.global_position.x - 20.0, v.global_position.y + 4.0)
	r._boven.add_child(s)
	var st := Staart.new()
	st.bij = s
	st.naar = _puntje
	r._boven.add_child(st)
	s.tree_exited.connect(func() -> void:
		if is_instance_valid(st): st.queue_free()
		if is_instance_valid(op_de_plek): op_de_plek.visible = true)
	s.hup_naar(v.global_position.x + OP_DE_RAND)
	r.hoor("stap_hout", -6.0)
	_stip = s
	_staart = st

## Ligt over het tekenvlak en over Stip zolang het puntje donker is: het kind kan niets meer aan zijn letter veranderen, en elke tik doet iets kleins.
class Tikvel extends Control:
	signal getikt(op: String)
	var stip: Stipje
	var puntje := Vector2.INF
	func _init() -> void: mouse_filter = Control.MOUSE_FILTER_STOP
	func _gui_input(e: InputEvent) -> void:
		if not (e is InputEventMouseButton or e is InputEventScreenTouch) or not e.pressed: return
		if e is InputEventMouseButton and e.device == InputEvent.DEVICE_ID_EMULATION: return
		accept_event()
		tik(global_position + e.position)
	func tik(p: Vector2) -> void: getikt.emit("stip" if is_instance_valid(stip) and stip.vlak().grow(6.0).has_point(p) else "puntje")
	## Voor de proefspeler (Regie.vlakken).
	func vlakken() -> Dictionary: return {"ding:donker_puntje": Rect2(puntje - Vector2(24, 24), Vector2(48, 48))}

func donker_getikt(s: float) -> String:
	if Hoofd.rust or r.gestopt or not is_instance_valid(r.vlak): return ""
	var t := Tikvel.new()
	t.stip = _stip
	t.puntje = _puntje
	var v := r.vlak.get_global_rect()
	t.position = v.position - Vector2(0, 76)
	t.size = v.size + Vector2(0, 76)
	r._boven.add_child(t)
	r.groot = t
	var op := [""]
	t.getikt.connect(func(q: String) -> void:
		if op[0] == "stip": return
		op[0] = q
		if q == "stip":
			Geluid.speel("tik")
			if is_instance_valid(_stip): _stip.giechel()
		else: Geluid.speel("tik", -10.0))
	r._zet_wacht("tik", "donker_puntje")
	await r.tot(func() -> bool:
		r._stil = 0.0                                        # hier hoort geen hint bij
		return op[0] == "stip", s)
	r._zet_wacht("")
	if r.groot == t: r.groot = null
	if is_instance_valid(t): t.queue_free()
	return op[0]

## Ze hupt over de rand van het vlak tot boven de letter, laat haar staart zakken, en tikt.
func _stip_steekt_aan(v: TekenVlak, p: Vector2) -> void:
	if Hoofd.rust or not is_instance_valid(_stip): return v.steek_aan()
	var s := _stip
	var st := _staart
	var hier := [s, v]
	var goed := func() -> bool: return not r.gestopt and is_instance_valid(hier[0]) and is_instance_valid(hier[1])
	var begin := s.position.x
	for k in 3:
		s.hup_naar(lerpf(begin, p.x - 26.0, (k + 1) / 3.0))
		r.hoor("stap_hout", -6.0)
		await r.pauze(0.36)
		if not goed.call(): return
	s.doe("juich", 0.7)                                      # diep ademhalen
	await r.pauze(0.7)
	if not goed.call(): return
	var t := st.create_tween()
	t.tween_property(st, "ver", 1.0, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await r.pauze(0.55)
	if goed.call(): v.steek_aan()
	await r.pauze(0.7)
	if is_instance_valid(st):
		var w := st.create_tween()
		w.tween_property(st, "ver", 0.0, 0.3)
		w.tween_property(st, "gloed", 1.5, 0.3)              # haar eigen stip zit er nog, en gloeit een beetje meer
	await r.pauze(0.35)
	if is_instance_valid(hier[0]):
		s.kijkt = 3                                          # ze kijkt achterom
		s.doe("blij", 1.6)
		_dooft_straks(s)

func _dooft_straks(n: CanvasItem) -> void:
	var t := n.create_tween()
	t.tween_interval(1.7)
	t.tween_property(n, "modulate:a", 0.0, 0.25)
	t.tween_callback(n.queue_free)

## Haar staart, met het gouden puntje eraan: gekruld naast haar, of helemaal uitgerekt tot op de letter.
class Staart extends Node2D:
	var bij: Stipje
	var naar := Vector2.ZERO
	var ver := 0.0
	var gloed := 1.0
	func _process(_dt: float) -> void: queue_redraw()
	func _draw() -> void:
		if not is_instance_valid(bij): return
		modulate.a = bij.modulate.a
		var van := bij.position + Vector2(12.0, -9.0 - roundf(bij._stand()[1]) * PixelVak.PX)
		var eind := (van + Vector2(22.0, -13.0)).lerp(naar, ver)
		var knik := Vector2(maxf(van.x, eind.x) + 14.0 + 16.0 * ver, lerpf(van.y, eind.y, 0.4) + 6.0 * (1.0 - ver))
		var p := van
		for i in range(0, 41):
			var d := i / 40.0
			p = van.lerp(knik, d).lerp(knik.lerp(eind, d), d)
			draw_rect(Rect2((p / PixelVak.PX).round() * PixelVak.PX - Vector2(2, 2), Vector2(4, 4)), Color("8a6480"))
		draw_texture_rect(TekenLicht.gloed(), Rect2(p - Vector2(26, 26) * gloed, Vector2(52, 52) * gloed), false, Color(1.0, 0.85, 0.4, 0.8))
		var b := TekenLicht.bolletje(5)
		draw_texture_rect(b, Rect2(p - b.get_size() * PixelVak.PX * 0.5, b.get_size() * PixelVak.PX), false)

# ------------------------------------------------------------------ op het glas van de lamp

func over_zee(letter: String, naar: Array = []) -> void:
	if r.gestopt or not r.op_plek(): return
	var daar: Vector2 = r.wereld.op_scherm(Vector2(naar[0], naar[1])) if naar.size() > 1 else Vector2(r.wereld.size.x * 0.5, r.paneel.position.y * 0.55)
	var van := Vector2(r.wereld.size.x * 0.5, r.paneel.position.y * 0.45)
	if is_instance_valid(r.vlak) and r.vlak._punt.size() > 0: van = r.vlak.global_position + Schrijver.kader([r.vlak._punt]).get_center()
	r.sluit_vlak()
	if Hoofd.rust: return
	r.hoor("lamp_vlam", -4.0)
	var b := Baan.new()
	b.letter = letter
	b.van = van
	b.naar = daar
	b.voet = Vector2(r.wereld.size.x * 0.5, r.paneel.position.y)
	r._boven.add_child(b)
	var hier := [b]
	await r.tot(func() -> bool: return not is_instance_valid(hier[0]) or b._t > Baan.DUUR, 3.0)
	r.hoor("lantaarn", -4.0)

class Baan extends Node2D:
	const DUUR := 1.5
	var letter := ""
	var van := Vector2.ZERO
	var naar := Vector2.ZERO
	var voet := Vector2.ZERO
	var _t := 0.0
	func _init() -> void: texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	func _process(dt: float) -> void:
		_t += dt
		if _t > DUUR + 0.6: queue_free()
		queue_redraw()
	func _draw() -> void:
		var d := smoothstep(0.12, 1.0, _t / DUUR)
		var p := van.lerp(naar, d) - Vector2(0, sin(d * PI) * 40.0)
		var weg := clampf((DUUR + 0.6 - _t) / 0.6, 0.0, 1.0)
		var nr := maxi(0, LampVlak.RIJ.find(letter))
		var kl := LampBeeld.kleur(nr, 0.35)
		var breed := lerpf(190.0, 46.0, d)
		var lang := voet.distance_to(p)
		draw_set_transform(voet, (p - voet).angle() + PI * 0.5)      # de baan licht, van de lamp naar de letter
		draw_texture_rect(LampBeeld.bundel(), Rect2(-breed * 0.5, -lang, breed, lang), false, Color(kl, 0.9 * weg))
		draw_set_transform(Vector2.ZERO)
		draw_texture_rect(TekenLicht.gloed(), Rect2(p - Vector2(breed, breed) * 0.8, Vector2(breed, breed) * 1.6), false, Color(kl, 0.6 * weg))
		if not Schrijver.bron().has(letter + "_los"): return
		var tex := TekenVlak.plaat(letter + "_los", 76.0)
		var s := lerpf(230.0, 44.0, d) / maxf(tex.get_width(), tex.get_height())
		draw_texture_rect(tex, Rect2(p - tex.get_size() * s * 0.5, tex.get_size() * s), false, Color(1, 1, 1, weg))

func glas_vrij() -> void:
	if r.gestopt or not r.op_plek() or not _mag_spelen(): return
	while _nog_vrij():
		var v := TekenVlak.new()
		v.stijl = "nacht"
		_hang(v)
		v.vraag("saad", "los", "hoofd")
		v.ook = Staat.gegevens["thuis"].map(func(l: String) -> String: return l + "_los").filter(func(t: String) -> bool: return Schrijver.bron().has(t) and t != "saad_los")
		v.rustig = true
		r._kom_op(v, false)
		var u := [{}]
		v.klaar.connect(func(q: Dictionary) -> void: u[0] = q, CONNECT_ONE_SHOT)
		if not await _speelt_tot(v, func() -> bool: return not u[0].is_empty()): break
		var l := str(u[0]["letter"])
		r.hoor("letter_" + l)
		await over_zee(l)
		if not _nog_vrij(): break
		_zegt("naam_" + l)
		await r.pauze(0.5)
	_speelt_niet_meer(r.vlak)

# ------------------------------------------------------------------ de mand

## Het raam is een ding van de plek, of een vlak in kunstpixels [x, y, breed, hoog].
func mand_voorbij(raam: Variant, hoe := {}) -> void:
	if r.gestopt or not r.op_plek(): return
	var v: Rect2 = Rect2(raam[0], raam[1], raam[2], raam[3]) if raam is Array else r.wereld.vlak_van(raam)
	if not v.has_area(): return
	var m := Mand.new()
	m.beeld = str(hoe.get("beeld", "wachter@mand"))
	m.position = v.position
	m.size = v.size
	m.z_index = int(hoe.get("laag", r.wereld.laag(v.end) + 1))
	r.wereld.toneel().add_child(m)
	r.hoor(str(hoe.get("geluid", "touw_strak")), -5.0)
	var hier := [m]
	m.naar(0.5)
	await r.tot(func() -> bool: return not is_instance_valid(hier[0]) or m.er(), 3.0)
	await r.zeg(hoe.get("zinnen", []))
	if r.gestopt or not is_instance_valid(m) or hoe.get("blijft", false): return
	await r.pauze(0.3)
	if not is_instance_valid(hier[0]): return
	r.hoor("touw_trek", -5.0)
	m.naar(1.0)
	await r.tot(func() -> bool: return not is_instance_valid(hier[0]) or m.er(), 3.0)
	if is_instance_valid(hier[0]): m.queue_free()

class Mand extends Control:
	var beeld := "wachter@mand"
	var _waar := 0.0                   ## 0 = onder het raam, 0.5 = ervoor, 1 = erboven
	var _doel := 0.0
	var _t := 0.0
	func _init() -> void:
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	func naar(d: float) -> void:
		_doel = d
		if Hoofd.rust: _waar = d
	func er() -> bool: return absf(_waar - _doel) < 0.005
	func _process(dt: float) -> void:
		_t += dt
		_waar = move_toward(_waar, _doel, dt * 0.36)
		queue_redraw()
	func _draw() -> void:
		var q := Platen.dier(beeld, "rust", 0) if Platen.heeft("dieren", beeld + "/rust/0") else null
		var hoog := q.maat().y if q != null else 40.0
		var y := lerpf(size.y + hoog, -4.0, _waar) if _waar < 0.5 else lerpf((size.y + hoog - 4.0) * 0.5, -4.0, (_waar - 0.5) * 2.0)
		if _waar < 0.5: y = lerpf(size.y + hoog, (size.y + hoog - 4.0) * 0.5, _waar * 2.0)
		var x := roundf(size.x * 0.5 + sin(_t * 1.8) * 2.5)
		for kant: float in [-1.0, 1.0]: draw_line(Vector2(x + kant * 15.0, y - hoog * 0.4), Vector2(x, y - hoog - 34.0), Color("6b4a2e"), 2.0)
		draw_rect(Rect2(x - 1.0, 0, 2, maxf(0.0, y - hoog - 33.0)), Color("6b4a2e"))
		if q != null: return draw_texture_rect(q.tex, Rect2(Vector2(x, roundf(y)) + q.schuif, q.maat()), false)
		draw_rect(Rect2(x - 19, y - 24, 38, 24), Color("6b4426"))
		draw_rect(Rect2(x - 17, y - 22, 34, 20), Color("c08a4c"))
		for k in 6: draw_rect(Rect2(x - 17 + k * 6, y - 22 + (k % 2) * 4, 3, 16), Color("a06c38"))

# ------------------------------------------------------------------ van de leuning

func roetsj(wie: Array, hoe := {}) -> void:
	if r.gestopt or not r.op_plek(): return
	var baan: Array = hoe.get("baan", r.kade.get("roetsj", []))
	if baan.size() < 2: return
	var weg_ := PackedVector2Array(baan.map(func(p: Array) -> Vector2: return Vector2(p[0], p[1])))
	var duur := float(hoe.get("s", Schrijver.lengte(weg_) / 190.0))
	var glijders: Array = []
	for i in wie.size():
		var d: Variant = r.wereld.dier(str(wie[i]))
		if d == null: continue
		glijders.append([d, -0.32 * i, d.offset_lucht, d.houding])
		d.zet_schaduw(false)
		d.houding = "roetsj" if d.heeft("roetsj") else "zit" if d.heeft("zit") else d.houding
	if glijders.is_empty(): return
	if not Hoofd.rust: r.hoor("roets")
	var begon := [false, false]
	await r.tot(func() -> bool:
		var dt := minf(r.get_process_delta_time(), 0.05) if not Hoofd.rust else 9.0
		var klaar := true
		for g: Array in glijders:
			if not is_instance_valid(g[0]): continue
			g[1] += dt
			var d := clampf(g[1] / duur, 0.0, 1.0)
			klaar = klaar and d >= 1.0
			var p := _op_de_baan(weg_, pow(d, 1.35))         # eerst langzaam, en dan steeds harder
			g[0].offset_lucht = p - g[0].voet()
		if glijders.size() > 1 and glijders[1][1] > 0.0 and not begon[0]:
			begon[0] = true
			if not Hoofd.rust: r.hoor("roets", -5.0)
		return klaar, 12.0)
	for g: Array in glijders: if is_instance_valid(g[0]):
		if not hoe.get("blijft", false): g[0].offset_lucht = g[2]
		g[0].houding = g[3]
		g[0].zet_schaduw(true)

static func _op_de_baan(l: PackedVector2Array, d: float) -> Vector2:
	var over := Schrijver.lengte(l) * d
	for i in l.size() - 1:
		var s := l[i].distance_to(l[i + 1])
		if over <= s: return l[i].lerp(l[i + 1], over / maxf(s, 0.001))
		over -= s
	return l[-1]
