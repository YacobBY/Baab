# SPDX-License-Identifier: GPL-3.0-or-later
extends Spelletje
## Roep de bootjes: het wordt nacht, en op zee wachten zeilbootjes met een letter op hun zeil. Het kind roept hoe de letter heet, hard, naar zee. Dan schijnt de vuurtoren op zijn bootje, en vaart het
## binnen. Na een paar bootjes staat er om en om een kort woord op een zeil, dat het kind in het verhaal al las: dan leest het hardop. Hoort het oor iets anders, dan zegt de letter het voor, en is de tweede keer altijd goed: een oor vergist zich ook. Blijft het stil, dan zegt hij het ook voor. Dit spelletje heeft de
## microfoon nodig: het kiesscherm vraagt erom, en begint niet zonder (schermen/spelletjes).

const BEURT_S := 5.0                   ## s: zo lang luistert het oor, en dan zegt de letter zijn naam
const VAART_S := 0.9                   ## s: zo lang vaart een bootje dat geroepen is, en schuiven de andere op
const BOOT := Vector2i(92, 104)        ## kunstpixels
const WACHT := [[0.0, 0.0, 1.0], [0.3, -0.34, 0.5], [0.06, -0.44, 0.34], [0.33, -0.5, 0.24]]      ## waar de bootjes liggen die wachten: opzij en naar achteren (in delen van de zee), en hoe groot

var doel := ""
var _rij: Array = []                   ## de letters van de bootjes, de voorste eerst
var _weg: Dictionary = {}              ## het bootje dat nu binnenvaart: {wie, t}
var _op := 1.0                         ## 0 tot 1: zo ver zijn de anderen opgeschoven
var _hulp := 0                         ## zo vaak zei de letter het al voor
var _uit := false                      ## dit is weg: niet verder luisteren
var _straal := 0.0
var _hoort := false
var _stip := Stipje.maak(Stipje.PLAAT, 0)

func klaarzetten() -> void:
	add_child(_stip)
	while _rij.size() < WACHT.size(): _erbij()

const WOORD_NA := 6                    ## na zoveel bootjes komen er ook woorden
var _gemaakt := 0
var _gehad: Array = []
## Een woord staat in de rij als "woord_naab", een letter als "baa".
static func is_woord(e: String) -> bool: return e.begins_with("woord_")
static func opname(e: String) -> String: return "woord_" + Woorden.id(Woorden.woord(e.trim_prefix("woord_"))) if is_woord(e) else "naam_" + e
static func woorden() -> Array: return load("res://spelletjes/boot.gd").woorden(2).filter(func(w: String) -> bool: return Woorden.woord(w)["letters"].size() <= 4)

func _erbij() -> void:
	_gemaakt += 1
	if _gemaakt > WOORD_NA and _gemaakt % 2 == 0:
		var mag := woorden().filter(func(w: String) -> bool: return not w in _gehad)
		if not mag.is_empty():
			var w: String = load("res://spelletjes/boot.gd")._kies_woord(mag)
			_gehad.append(w)
			if _gehad.size() > 6: _gehad.pop_front()
			_rij.append("woord_" + w)
			return
	var er := _rij.slice(-2)
	_rij.append(kies(ken(), er if ken().size() > 2 else _rij.slice(-1)))

func start() -> void:
	doel = _rij[0]
	_luister()

func stop() -> void: Oor.stop()

func _exit_tree() -> void:
	_uit = true                                              # eerst dit, dan het oor: wat nog wachtte gaat nu verder, en houdt dan op
	Oor.stop()

func _luister() -> void:
	while loopt and not _uit:
		if not _weg.is_empty():
			await _beeld
			continue
		if voordoen() and _hulp == 0: await _voorzeggen()           # de allereerste twee zegt de letter eerst zelf
		if _uit or not loopt: return
		var wie := doel
		var u: Dictionary = await Oor.beurt(PackedStringArray([opname(wie)]), BEURT_S + (2.0 if is_woord(wie) else 0.0))
		if _uit or not loopt: return
		match str(u["soort"]):
			"goed": _binnen(true)
			"stem":
				if _hulp > 0: _binnen(false)
				else: await _voorzeggen()
			"stil": await _voorzeggen()
			"geen":                                              # de microfoon viel weg: dan kan dit niet meer
				if is_instance_valid(Hoofd.nu): Hoofd.nu.ga("spelletjes", {"zin": "ik_hoor_je_niet"})
				return
			_: await _even(0.3)                                 # er kwam iets tussen

signal _beeld()
func _even(s: float) -> void:
	var t := 0.0
	while t < s and not _uit:
		await _beeld
		t += get_process_delta_time() if not Hoofd.rust else s

## De letter zegt zelf hoe hij heet; daarna is het kind weer.
func _voorzeggen() -> void:
	_hulp += 1
	roep()
	await _even(0.15)
	var t := 0.0
	while Geluid.praat() and t < 2.0 and not _uit:
		await _beeld
		t += get_process_delta_time()

func roep() -> void: if doel != "": Geluid.stem("ar/" + (opname(doel) if is_woord(doel) else Woorden.naam_van(opname(doel))))

func _binnen(meteen: bool) -> void:
	if meteen and _hulp == 0 and Oor.herkent(): for l: String in ([doel] if not is_woord(doel) else Woorden.woord(doel.trim_prefix("woord_"))["letters"].map(func(q: Dictionary) -> String: return q["wie"])): if l in ken(): oefende(l, true)
	_weg = {"wie": doel, "t": 0.0}
	_rij.pop_front()
	_erbij()
	_op = 0.0
	_hulp = 0
	doel = _rij[0]
	_stip.doe("juich", 0.8)
	Geluid.speel("lantaarn", -4.0)
	Geluid.speel("glinster", -6.0)
	spat(_plek(0).get_center(), 14)
	erbij.emit(_plek(0).get_center())

func _gui_input(e: InputEvent) -> void:
	if not loopt or not Scherm.is_tik(e): return
	accept_event()
	tik(e.position)
## Een tik op het bootje, of op Stip: de letter zegt het voor.
func tik(p: Vector2) -> void:
	if not _weg.is_empty(): return
	if _plek(0).grow(12).has_point(p) or p.distance_to(_stip.position - Vector2(0, 24)) < 50.0:
		_hulp += 1
		roep()

func _process(delta: float) -> void:
	var dt := minf(delta, 0.1)
	_t += dt
	loop_spat(dt)
	_beeld.emit()
	if _uit: return
	_op = minf(1.0, _op + dt / VAART_S) if not Hoofd.rust else 1.0
	_straal = move_toward(_straal, 1.0 if not _weg.is_empty() else 0.0, dt * 5.0)
	if not _weg.is_empty():
		_weg["t"] += dt / VAART_S
		if _weg["t"] >= 1.0 or Hoofd.rust: _weg = {}
	_stip.position = Vector2(vrij.position.x + vrij.size.x * 0.5 - 40.0, vrij.end.y - 16.0)
	var hoort := loopt and Oor.nu == "luistert" and not Geluid.praat() and _stip.houding != "juich"
	if hoort != _hoort:
		_hoort = hoort
		_stip.luister(hoort)
	queue_redraw()

# ------------------------------------------------------------------ waar alles is

func _zee_top() -> float: return roundf(vrij.position.y + vrij.size.y * 0.27)
func _grond() -> float: return vrij.end.y - 62.0
func _keer() -> float: return PX * clampf(vrij.size.x / 340.0, 1.0, 1.5)
## Waar bootje i ligt. Tussen twee bootjes in als ze opschuiven.
func _plek(i: int, op := 1.0) -> Rect2:
	var a: Array = WACHT[mini(i, WACHT.size() - 1)]
	var b: Array = WACHT[mini(i + 1, WACHT.size() - 1)]
	var e := smoothstep(0.0, 1.0, op)
	var q := Vector3(lerpf(b[0], a[0], e), lerpf(b[1], a[1], e), lerpf(b[2], a[2], e))
	var zee := Vector2(vrij.size.x, _grond() - _zee_top())
	var voet := Vector2(vrij.position.x + vrij.size.x * 0.56 + q.x * minf(zee.x, 620.0), _grond() - 34.0 + q.y * zee.y * 1.35)
	voet.y = maxf(voet.y, _zee_top() + 16.0)
	var m := Vector2(BOOT) * _keer() * q.z
	return Rect2(voet - Vector2(m.x * 0.5, m.y - 6.0), m)
func _lamp() -> Vector2: return Vector2(vrij.position.x + 40.0, _zee_top() - 64.0)

# ------------------------------------------------------------------ tekenen

func _draw() -> void:
	if vrij.size.y < 100.0: return
	var laat := clampf(deel, 0.0, 1.0) if haast else 0.6
	var top := _zee_top()
	var lucht := [Color("4a4f96"), Color("6a5a9e"), Color("a56f9c"), Color("e0948a")]
	var nacht := [Color("141839"), Color("1c2150"), Color("282c66"), Color("3a3a7c")]
	for i in 4: draw_rect(Rect2(0, floorf(top * i / 4.0), size.x, ceilf(top / 4.0) + 1.0), (lucht[i] as Color).lerp(nacht[i], laat))
	for i in 30:
		var a := clampf(0.25 + laat - (i % 6) * 0.08, 0.0, 1.0) * (0.6 + 0.35 * sin(_t * 1.9 + i))
		draw_rect(Rect2(fmod(i * 97.0, size.x), fmod(i * 61.0, top * 0.8), 3, 3), Color(1, 0.96, 0.78, a))
	var zee := [Color("3d6f9e"), Color("346191"), Color("2b5383"), Color("234674")]
	for i in 4: draw_rect(Rect2(0, top + (size.y - top) * i / 4.0, size.x, ceilf((size.y - top) / 4.0) + 1.0), Color((zee[i] as Color), 1.0).lerp([Color("1d3a6b"), Color("193260"), Color("152a54"), Color("112348")][i], laat))
	for i in 26:                                             # golfjes
		var y := top + 10.0 + fmod(i * 71.0, _grond() - top)
		var x := fposmod(i * 113.0 + 9.0 * sin(_t * 0.8 + i), size.x)
		draw_rect(Rect2(roundf(x), roundf(y), 14 + i % 4 * 6, 2), Color(0.75, 0.88, 1.0, 0.16 + 0.06 * (i % 3)))
	_teken_toren(laat)
	for i in range(_rij.size() - 1, -1, -1): _teken_boot(str(_rij[i]), _plek(i, _op), i == 0 and _op >= 1.0, 0.55 if i > 0 else lerpf(0.55, 1.0, _op), i)
	if not _weg.is_empty():                                   # dit bootje vaart naar binnen, in het licht van de toren
		var e := pow(clampf(_weg["t"], 0.0, 1.0), 1.6)
		var q := _plek(0)
		q.position.x -= e * (q.end.x + 20.0)
		_teken_boot(str(_weg["wie"]), q, true, 1.0, 9)
	# de kade, met Stip
	draw_rect(Rect2(0, _grond(), size.x, size.y - _grond()), Color("8a6a5a").lerp(Color("3f3350"), laat))
	draw_rect(Rect2(0, _grond(), size.x, 5), Color("c39a7a").lerp(Color("6a567a"), laat))
	for i in ceili(size.x / 74.0): draw_rect(Rect2(i * 74.0 + 30.0, _grond() + 5.0, 3, size.y), Color("6f5348").lerp(Color("332a44"), laat))
	if loopt and Oor.nu == "luistert" and not Geluid.praat():      # het oor is open: hoe harder het klinkt, hoe groter de kringen
		var m := _stip.position - Vector2(-26, 34)
		for i in 3:
			var r := 16.0 + i * 11.0 + 10.0 * Oor.sterkte
			draw_arc(m, r, -1.0, 0.6, 12, Color(1.0, 0.92, 0.6, clampf(0.25 + Oor.sterkte * 1.4 - i * 0.12, 0.12, 1.0)), 3.0)
	teken_spat(self)

func _teken_toren(laat: float) -> void:
	var l := _lamp()
	var voet := _zee_top() + 34.0
	var naar := _plek(0).get_center() if _straal > 0.0 else l + Vector2.from_angle(0.32 + 0.3 * sin(_t * 0.7)) * size.x * 1.6
	var dwars := (naar - l).orthogonal().normalized() * (70.0 + 30.0 * _straal)
	draw_colored_polygon(PackedVector2Array([l + dwars * 0.05, l - dwars * 0.05, naar - dwars, naar + dwars]), Color(1.0, 0.92, 0.6, 0.1 + 0.3 * _straal))
	for i in 5: draw_rect(Rect2(l.x - 34.0 + i * 4.0, voet + 14.0 - i * 6.0, 90.0 - i * 10.0, 8), Color("5a4a6a").lerp(Color("2b2646"), laat))      # een rots
	for i in 8:
		var b := 34.0 - i * 1.6
		var y := voet - 10.0 - (i + 1) * (voet - 10.0 - l.y - 12.0) / 8.0
		draw_rect(Rect2(l.x - b * 0.5, y, b, (voet - 10.0 - l.y - 12.0) / 8.0 + 1.0), (Color("d9665a") if i % 2 == 0 else Color("fff3e4")).lerp(Color("5d4a7a"), laat * 0.55))
	draw_rect(Rect2(l.x - 15.0, l.y + 8.0, 30, 5), Color("4b3f52"))
	draw_texture_rect(TekenLicht.gloed(), Rect2(l - Vector2(34, 34), Vector2(68, 68)), false, Color(1.0, 0.85, 0.45, 0.9))
	draw_rect(Rect2(l.x - 9.0, l.y - 8.0, 18, 16), Color("ffe9a0"))
	draw_rect(Rect2(l.x - 12.0, l.y - 13.0, 24, 5), Color("b0483f"))
	draw_rect(Rect2(l.x - 6.0, l.y - 18.0, 12, 5), Color("b0483f"))

func _teken_boot(wie: String, q: Rect2, aan: bool, licht: float, nr: int) -> void:
	var wieg := 0.0 if Hoofd.rust else roundf(2.5 * sin(_t * 1.5 + nr))
	q.position.y += wieg
	if aan: draw_texture_rect(TekenLicht.gloed(), q.grow(16.0), false, Color(1.0, 0.86, 0.5, 0.35 + 0.35 * _straal))
	draw_texture_rect(zeilboot(wie), Rect2(q.position.round(), q.size.round()), false, Color(licht, licht, lerpf(1.0, licht, 0.55), 1.0))
	draw_rect(Rect2(roundf(q.position.x + q.size.x * 0.08), roundf(q.end.y - q.size.y * 0.03 - wieg), roundf(q.size.x * 0.84), maxf(2.0, q.size.y * 0.02)), Color(0.8, 0.92, 1.0, 0.5 * licht))

## Een zeilbootje met een letter op zijn zeil.
static func zeilboot(wie: String) -> ImageTexture:
	return SpelBeeld._een_keer("zeilboot " + wie, func() -> Image:
		var p := SpelBeeld._leeg(BOOT)
		p.fill_rect(Rect2i(45, 2, 3, 84), Color("5a3a24"))
		p.fill_rect(Rect2i(46, 2, 1, 84), Color("8a5f3c"))
		for y in range(4, 76):                                # het zeil bolt een beetje
			var b := 38 + int(4.0 * sin((y - 4) / 72.0 * PI))
			p.fill_rect(Rect2i(46 - b, y, 2 * b, 1), Color("7a5a86"))
			if y > 4 and y < 75: p.fill_rect(Rect2i(47 - b, y, 2 * b - 2, 1), Color("fff6e4") if y < 60 else Color("f0dfc8"))
		p.fill_rect(Rect2i(6, 2, 81, 3), Color("8a5f3c"))
		for x: int in [22, 70]: p.fill_rect(Rect2i(x, 6, 1, 68), Color("ead7bd"))
		if is_woord(wie):                                      # een woord, in goud, zoals op de borden
			var s := Schrift.woord(wie.trim_prefix("woord_"))
			var t := s.teken(s.past(Vector2(66, 52)), s.letters.map(func(_l: Dictionary) -> String: return "goud"))
			p.blend_rect(t, Rect2i(Vector2i.ZERO, t.get_size()), Vector2i(46, 39) - t.get_size() / 2)
		else: SpelBeeld.druk(p, wie + "_los", Rect2(12, 8, 69, 62), {"rand": Color("fff6e4"), "vol": Color("4a2f63"), "stip": Color("ff9d2e"), "stip_rand": Color("4a2f63"), "lijn": Color("b09cb8")}, 2)
		p.fill_rect(Rect2i(47, 0, 12, 3), Color("d9665a"))
		for y in 20:
			var in_ := int(pow(y / 20.0, 1.7) * 15.0)
			p.fill_rect(Rect2i(4 + in_, 82 + y, 84 - 2 * in_, 1), Color("4a2a24"))
			p.fill_rect(Rect2i(5 + in_, 82 + y, 82 - 2 * in_, 1), Color("f0c98a") if y < 3 else Color("b0673c") if y < 12 else Color("8a4a2c"))
		return p)

func vlakken() -> Dictionary: return {"bootje": _plek(0)}
func stand() -> Dictionary: return {"doel": doel.trim_prefix("woord_"), "luistert": Oor.nu == "luistert" and not Geluid.praat()}
