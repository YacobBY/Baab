# SPDX-License-Identifier: GPL-3.0-or-later
class_name StraalBeeld
extends Node2D
## De straal van de fontein in de avond (docs/VERHAAL-6.md, hoofdstukje 5, stap 2): hij schiet tot boven de daken, elke druppel geeft licht, en hij buigt mee met een vinger. Laat het kind los,
## dan plenst hij weer recht omhoog. Hangt in het toneel: alle maten zijn kunstpixels. Wat er klinkt staat in kern/regie/straal.gd.
##   var s := StraalBeeld.van({"van": [211, 196], "hoog": 120, "bak": [211, 214, 26]})
##   s.stuur(p)   s.laat_los()        de top van de straal gaat naar de vinger toe
## Zwaait het kind hem vlug heen en weer, dan staat er even een regenboog in.

signal valt(p: Vector2)                ## hier komt het water neer: om de zoveel tijd, terwijl het kind stuurt

const TREK := 260.0                    ## zo hard valt water, in kunstpixels per tel per tel
const N := 84
const BOOG := [Color("ff9a8f"), Color("ffc978"), Color("fff09a"), Color("a9e6a0"), Color("8fd0f2"), Color("c3a7ee")]

var voet := Vector2(135, 200)          ## de mond van de pijp
var hoogst := 120.0
var bodem := 220.0                     ## rij waar het water neerkomt
var regenboog := 0.0
var _top := Vector2.ZERO               ## waar de top van de straal nu is, vanaf de voet
var _wil := Vector2.ZERO
var _vinger := false
var _op := 0.0                         ## 0 tot 1: hij komt net omhoog
var _t := 0.0
var _zwaai := 0.0
var _kant := 0.0
var _val_t := 0.0
var _spat: Array = []

static func van(g: Dictionary) -> StraalBeeld:
	var s := StraalBeeld.new()
	s.voet = Vector2(g["van"][0], g["van"][1])
	s.hoogst = float(g.get("hoog", 120))
	s.bodem = float(g["bak"][1]) if g.has("bak") else s.voet.y + 24.0
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s._top = Vector2(0, -s.hoogst)
	s._wil = s._top
	if Hoofd.rust: s._op = 1.0
	return s

func stuur(p: Vector2) -> void:
	_vinger = true
	var d := p - voet
	_wil = Vector2(clampf(d.x, -130.0, 130.0), clampf(d.y, -hoogst, -34.0))
	if Hoofd.rust: _top = _wil
func laat_los() -> void:
	_vinger = false
	_wil = Vector2(0, -hoogst)
	if Hoofd.rust: _top = _wil
func stuurt() -> bool: return _vinger
func top() -> Vector2: return voet + _top

## Hier pakt het kind hem vast.
func vlak() -> Rect2: return Rect2(minf(voet.x, top().x), top().y, absf(_top.x), -_top.y).grow_individual(22.0, 14.0, 22.0, 10.0)

## Waar een druppel is die `s` tellen onderweg is: omhoog tot de top, en in dezelfde boog weer omlaag.
func _weg(s: float) -> Vector2:
	var h := maxf(20.0, -_top.y * _op)
	var v := sqrt(2.0 * TREK * h)
	return voet + Vector2(_top.x * s / (v / TREK), -v * s + TREK * s * s * 0.5)
func _duur() -> float:
	var h := maxf(20.0, -_top.y * _op)
	return sqrt(2.0 * h / TREK) + sqrt(2.0 * (h + maxf(0.0, bodem - voet.y)) / TREK)

func _process(delta: float) -> void:
	var dt := minf(delta, 0.05)
	_t += dt
	_op = minf(1.0, _op + dt * 1.3)
	var was := _top
	_top = _top.lerp(_wil + Vector2(sin(_t * 1.1) * 3.0, sin(_t * 1.7) * 3.0), 1.0 - exp(-dt * (9.0 if _vinger else 3.5)))
	var v := (_top.x - was.x) / maxf(dt, 0.001)
	if absf(v) > 90.0 and signf(v) != _kant:                 # hij zwaait: elke keer de andere kant op telt
		_kant = signf(v)
		_zwaai += 1.0
	_zwaai = maxf(0.0, _zwaai - dt * 0.8)
	regenboog = move_toward(regenboog, 1.0 if _zwaai > 2.0 else 0.0, dt * (2.5 if _zwaai > 2.0 else 0.35))
	_val_t += dt
	if _val_t > 0.09 and _op > 0.8:
		_val_t = 0.0
		var p := _weg(_duur())
		for k in 2: _spat.append({"p": p + Vector2(randf_range(-7, 7), 0), "v": Vector2(randf_range(-34, 34), randf_range(-70, -25)), "t": 0.0})
		if _vinger: valt.emit(p)
	for q: Dictionary in _spat:
		q["t"] += dt
		q["p"] += q["v"] * dt
		q["v"].y += 210.0 * dt
	_spat = _spat.filter(func(q: Dictionary) -> bool: return q["t"] < 0.5)
	queue_redraw()

func _draw() -> void:
	var duur := _duur()
	var top_ := _weg(sqrt(2.0 * maxf(20.0, -_top.y * _op) / TREK))
	draw_texture_rect(TekenLicht.gloed(), Rect2(top_ - Vector2(56, 50), Vector2(112, 112)), false, Color(0.75, 0.93, 1.0, 0.42 + 0.06 * sin(_t * 3.0)))
	if regenboog > 0.02:
		for i in 6: for k in 60:                             # hij staat in de boog die het water net maakte
			var s := k / 59.0 * duur
			var p := _weg(s) - Vector2(0, 11.0 + i * 3.0) * sin(k / 59.0 * PI)
			if p.y < bodem: draw_rect(Rect2(p.round(), Vector2(4, 3)), BOOG[5 - i] * Color(1, 1, 1, 0.55 * regenboog))
	var naar_boven := sqrt(2.0 * maxf(20.0, -_top.y * _op) / TREK)
	for laag: Array in [[4.5, Color("4b8fc4"), 0.0], [3.2, Color("9ad8f0"), -0.4], [1.4, Color("f4fdff"), -1.0]]:      # de kolom: onder dik, boven dun
		var stap := 0.0
		while stap < naar_boven:
			var p := _weg(stap)
			var r: float = maxf(1.0, laag[0] * (1.0 - 0.45 * stap / naar_boven) + sin(stap * 40.0 - _t * 22.0) * 0.6)
			draw_rect(Rect2((p + Vector2(laag[2] - r, -1.0)).round(), Vector2(roundf(r * 2.0), 3)), laag[1])
			stap += naar_boven / 64.0
	for i in N:                                              # en de druppels, die licht geven: van de top af waaieren ze uit
		var f := fposmod(_t * 0.62 / maxf(0.4, duur) * 1.6 + i * 0.6180339, 1.0)
		var s := lerpf(naar_boven * 0.82, duur, f)
		var wijd := (fposmod(i * 0.7548776, 1.0) - 0.5) * 34.0 * f
		var p := (_weg(s) + Vector2(wijd, (fposmod(i * 0.37, 1.0) - 0.5) * 9.0)).round()
		if p.y > bodem + 3.0: continue
		var r := 2 if i % 4 == 0 else 1
		if i % 4 == 0: draw_texture_rect(TekenLicht.gloed(), Rect2(p - Vector2(7, 7), Vector2(14, 14)), false, Color(1.0, 0.93, 0.66, 0.55))
		draw_texture(SleepBeeld.druppel(r), p - Vector2(r, r))
	for q: Dictionary in _spat: draw_texture(SleepBeeld.druppel(1), (q["p"] as Vector2).round() - Vector2.ONE, Color(1, 1, 1, 1.0 - q["t"]))
