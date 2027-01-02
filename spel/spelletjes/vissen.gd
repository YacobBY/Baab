# SPDX-License-Identifier: GPL-3.0-or-later
extends Spelletje
## Letters vissen: een Arabische stem zegt een letter, en het kind tikt op de vis met die letter. Die springt in de boot, en dan komt de volgende. Een andere vis zegt hoe hij zelf heet, en zwemt verder.
## Je leert de naam horen en de letter zoeken. Hoe meer er gevangen zijn, hoe harder ze zwemmen, en na een paar lijken ze meer op elkaar.

const TRAAG := 20.0                    ## kunstpixels per s, in het begin
const VLUG := 40.0
const HULP_S := 8.0                    ## zo lang zocht het kind, en dan licht de goede vis op
const LIJKEN_NA := 5                   ## na zoveel vissen mogen er letters bij zitten die op elkaar lijken
const SMAL_NA := 12                    ## en na zoveel staat de letter soms smal op de vis, zoals vooraan in een woord: hij heet hetzelfde
const ZAKT := 74.0                     ## kunstpixels: zo hoog is het stuk met de boot

var doel := ""
var _vissen: Array = []                ## {wie, kleur, p, v, golf, stand: zwemt · vliegt · schrikt, t}
var _zoekt := 0.0                      ## s
var _mis := 0
var _praat := 0.0
var _weer := -1.0                      ## s: dan zegt het de naam nog eens
var _bel: Array = []
var _boot := Vector2.ZERO
var _emmer := 0.0
var _straks := -1.0                    ## s tot de volgende letter
var _stip := Stipje.maak(Stipje.PLAAT, 0)

func klaarzetten() -> void:
	_stip.show_behind_parent = false
	add_child(_stip)
	for i in _hoeveel(): _erbij_vis(true)

func _maat() -> Vector2: return (size / PX).ceil()
func _water() -> float: return roundf(vrij.position.y / PX + ZAKT)
func _bodem() -> float: return roundf(vrij.end.y / PX) - 16.0
func _hoeveel() -> int: return mini(ken().size(), clampi(int((_bodem() - _water()) / 62.0), 3, 5) + mini(1, aantal / 8))

func _snel() -> float: return lerpf(TRAAG, VLUG, clampf(aantal / 14.0, 0.0, 1.0)) if haast else TRAAG * 0.8

## Een nieuwe vis, met een letter die er nog niet is. Elke vis heeft zijn eigen baan: zo zwemt er nooit een voor een ander langs.
func _erbij_vis(meteen := false) -> void:
	var er := _vissen.map(func(q: Dictionary) -> String: return q["wie"])
	var mag := ken().filter(func(l: String) -> bool: return not l in er)
	if aantal < LIJKEN_NA:
		var ver_ := mag.filter(func(l: String) -> bool: return not er.any(func(q: String) -> bool: return lijken(l, q)))
		if not ver_.is_empty(): mag = ver_
	if mag.is_empty(): return
	var banen := range(_hoeveel()).filter(func(i: int) -> bool: return not _vissen.any(func(q: Dictionary) -> bool: return q["baan"] == i))
	var baan: int = banen.pick_random() if not banen.is_empty() else _vissen.size()
	var rechts := randf() < 0.5
	var b := _maat().x
	var wie := kies(mag)
	_vissen.append({"wie": wie, "teken": wie + ("_begin" if aantal >= SMAL_NA and randf() < 0.45 and Schrijver.bron().has(wie + "_begin") else ""), "kleur": randi() % SpelBeeld.VISSEN.size(), "baan": baan, "rechts": rechts, "x": randf_range(46.0, b - 46.0) if meteen else (-46.0 if rechts else b + 46.0), "v": randf_range(0.85, 1.2), "golf": randf() * TAU, "stand": "zwemt", "t": 0.0})

func _y(q: Dictionary) -> float:
	var top := _water() + 34.0
	return top + (_bodem() - 24.0 - top) * (float(q["baan"]) + 0.5) / maxi(_hoeveel(), q["baan"] + 1) + 3.0 * sin(_t * 1.6 + q["golf"])
func _plek(q: Dictionary) -> Vector2: return Vector2(q["x"], _y(q))

func start() -> void: _volgende()

func _volgende() -> void:
	while _vissen.size() < _hoeveel(): _erbij_vis()
	var b := _maat().x
	var mag := _vissen.filter(func(q: Dictionary) -> bool: return q["stand"] == "zwemt" and q["wie"] != doel)
	if mag.is_empty(): return
	var zicht := mag.filter(func(q: Dictionary) -> bool: return q["x"] > 20.0 and q["x"] < b - 20.0)
	doel = kies((zicht if not zicht.is_empty() else mag).map(func(q: Dictionary) -> String: return q["wie"]))
	_zoekt = 0.0
	_mis = 0
	roep()

func roep() -> void:
	if doel == "": return
	_weer = -1.0
	_praat = 0.9
	zeg(doel)

func stop() -> void: _weer = -1.0

func _bord_vak() -> Rect2:
	var m := bordje_maat(doel)
	return Rect2(Vector2(vrij.position.x + vrij.size.x * 0.66 - m.x * 0.5, vrij.position.y + 14.0).round(), m)

func _gui_input(e: InputEvent) -> void:
	if not loopt or not Scherm.is_tik(e): return
	accept_event()
	tik(e.position)

func tik(p: Vector2) -> void:
	if doel != "" and _bord_vak().grow(10).has_point(p):
		_stip.hup()
		return roep()
	var beste_: Dictionary = {}
	var ver_ := 58.0
	for q: Dictionary in _vissen:
		var d := ((p / PX - _plek(q)) * Vector2(0.75, 1.0)).length()
		if q["stand"] == "zwemt" and d < ver_:
			ver_ = d
			beste_ = q
	if beste_.is_empty() or ver_ > 38.0:
		_bellen(p / PX, 5)
		Geluid.speel("plop", -12.0)
		return
	if beste_["wie"] == doel: _vang(beste_)
	else:
		_mis += 1
		beste_["stand"] = "schrikt"
		beste_["t"] = 0.0
		_bellen(_plek(beste_), 9)
		Geluid.speel("plonsje", -8.0)
		zeg(beste_["wie"])
		_weer = 1.3

func _vang(q: Dictionary) -> void:
	oefende(doel, zelf(_zoekt, _mis, HULP_S))
	q["stand"] = "vliegt"
	q["t"] = 0.0
	q["van"] = _plek(q)
	_zoekt = 0.0
	_weer = -1.0
	Geluid.speel("plons", -5.0)
	_bellen(q["van"], 12)
	spat(q["van"] * PX, 14)
	_straks = 0.55
	erbij.emit(q["van"] * PX)

func _bellen(p: Vector2, n: int) -> void:
	if Hoofd.rust: return
	for i in n: _bel.append({"p": p + Vector2(randf_range(-20, 20), randf_range(-8, 8)), "t": 0.0, "duur": randf_range(0.6, 1.4), "r": randi_range(1, 3)})

func _process(delta: float) -> void:
	var dt := minf(delta, 0.1)
	_t += dt
	_praat = maxf(0.0, _praat - dt)
	_emmer = maxf(0.0, _emmer - dt * 2.0)
	loop_spat(dt)
	var b := _maat().x
	for q: Dictionary in _vissen.duplicate():
		q["t"] += dt
		match q["stand"]:
			"vliegt": if q["t"] > 0.6 or Hoofd.rust:
				_vissen.erase(q)
				_emmer = 1.0
				_stip.doe("juich", 0.7)
				Geluid.speel("plop", -4.0)
			_:
				if q["stand"] == "schrikt" and q["t"] > 0.8: q["stand"] = "zwemt"
				q["x"] += (1.0 if q["rechts"] else -1.0) * _snel() * q["v"] * dt * (2.6 if q["stand"] == "schrikt" else 1.0)
				if q["x"] > b - 40.0 and q["rechts"] or q["x"] < 40.0 and not q["rechts"]:      # aan de rand keert hij om: elke vis blijft in beeld
					q["rechts"] = not q["rechts"]
					q["keert"] = 1.0
				q["keert"] = maxf(0.0, float(q.get("keert", 0.0)) - dt * 4.0)
	for q: Dictionary in _bel:
		q["t"] += dt
		q["p"].y -= 26.0 * dt
	_bel = _bel.filter(func(q: Dictionary) -> bool: return q["t"] < q["duur"] and q["p"].y > _water() + 4.0)
	if loopt:
		_zoekt += dt
		if _straks > 0.0:
			_straks -= dt
			if _straks <= 0.0: _volgende()
		if _weer > 0.0:
			_weer -= dt
			if _weer <= 0.0: roep()
		elif _zoekt > HULP_S and fmod(_zoekt, 6.0) < dt: roep()
		if randf() < dt * 1.5 and not _vissen.is_empty(): _bel.append({"p": _plek(_vissen.pick_random()) + Vector2(-20, -8), "t": 0.0, "duur": 1.6, "r": 1})
	_boot = Vector2(roundf(b * 0.27), _water() + 5.0 + roundf(1.5 * sin(_t * 1.3)))
	_stip.position = (_boot + Vector2(2, -13)) * PX
	queue_redraw()

var _zee: ImageTexture
var _zee_maat := Vector2i.ZERO
## De lucht en de zee: banen kleur, planten en zand. Een keer gemaakt voor deze maat.
func _maak_zee() -> void:
	var m := Vector2i(_maat())
	_zee_maat = m
	var p := Image.create_empty(m.x, m.y, false, Image.FORMAT_RGBA8)
	var w := int(_water())
	var lucht := [Color("8ccbe8"), Color("a8daee"), Color("c6e8ee"), Color("fbe6cf")]
	for y in w: p.fill_rect(Rect2i(0, y, m.x, 1), lucht[mini(3, y * 4 / w)])
	var zee := [Color("4fb3c4"), Color("3f9fba"), Color("338aad"), Color("2a769e"), Color("22628c"), Color("1d5179")]
	for y in range(w, m.y): p.fill_rect(Rect2i(0, y, m.x, 1), zee[clampi((y - w) * 6 / maxi(1, m.y - w), 0, 5)])
	var lot := RandomNumberGenerator.new()
	lot.seed = 5
	for i in 5:                                              # wolken
		var q := Vector2(lot.randf() * m.x, lot.randf_range(w * 0.25, w * 0.6))
		for k in 3: SpelBeeld._bol(p, q + Vector2(k * 9 - 9, 0 if k != 1 else -3), 9.0, 4.0, Color("fdf6ee"))
	for i in m.x * m.y / 900: p.fill_rect(Rect2i(lot.randi() % m.x, w + 8 + lot.randi() % maxi(1, m.y - w - 30), lot.randi_range(3, 9), 1), Color(1, 1, 1, 1).lerp(zee[2], 0.78))
	var bodem := int(_bodem())
	for x in m.x:
		var h := bodem + roundi(3.0 * sin(x * 0.045) + 2.0 * sin(x * 0.13))
		p.fill_rect(Rect2i(x, h, 1, m.y - h), Color("e6cf9a"))
		p.fill_rect(Rect2i(x, h, 1, 2), Color("f6e6b8"))
	for i in m.x / 26:
		var x := i * 26 + lot.randi_range(4, 20)
		var hoog := lot.randi_range(14, 40)
		var kleur := [Color("2f7d63"), Color("3b9a6c"), Color("b0567c")][lot.randi() % 3] as Color
		for y in hoog: p.fill_rect(Rect2i(x + roundi(2.5 * sin(y * 0.28 + i)), bodem + 3 - y, 3 if y < hoog - 4 else 2, 1), kleur)
	_zee = ImageTexture.create_from_image(p)

func _draw() -> void:
	if vrij.size.y < 50.0: return
	if _zee_maat != Vector2i(_maat()): _maak_zee()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(PX, PX))
	draw_texture(_zee, Vector2.ZERO)
	var w := _water()
	var sloep := Platen.ding("kade", "sloep#0")
	if sloep != null: draw_texture_rect(sloep.tex, Rect2((_boot - Vector2(sloep.maat().x * 0.5, sloep.maat().y - 12.0)).round(), sloep.maat()), false)
	for x in range(-8, int(_maat().x) + 8, 8):               # golfjes over de boot heen
		var y := w + 5.0 + roundf(1.5 * sin(_t * 2.0 + x * 0.2))
		draw_rect(Rect2(x, y, 9, 2), Color("bfe9ea"))
		draw_rect(Rect2(x, y + 2, 9, 4), Color("4fb3c4"))
	for q: Dictionary in _vissen:
		var tex := SpelBeeld.vis(q["teken"], q["kleur"], q["rechts"])
		var p := _plek(q)
		if q["stand"] == "vliegt":
			var e := smoothstep(0.0, 0.6, q["t"])
			p = (q["van"] as Vector2).lerp(_boot + Vector2(16, -16), e) - Vector2(0, sin(e * PI) * 34.0)
			var s := lerpf(1.0, 0.35, e)
			draw_set_transform(p * PX, (0.7 if q["rechts"] else -0.7) * sin(e * PI), Vector2(PX, PX) * s)
			draw_texture(tex, -tex.get_size() * 0.5)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(PX, PX))
			continue
		if q["wie"] == doel and loopt and hulp(_zoekt, _mis, HULP_S):      # hulp: hier is hij
			var r := 52.0 + 5.0 * sin(_t * 5.0)
			draw_texture_rect(TekenLicht.gloed(), Rect2(p - Vector2(r, r * 0.8), Vector2(r, r * 0.8) * 2.0), false, Color(1.0, 0.9, 0.45, 0.85))
		draw_set_transform((p * PX).round(), 0.0, Vector2(PX * maxf(0.25, 1.0 - float(q.get("keert", 0.0))), PX))      # hij draait zich om
		draw_texture(tex, -tex.get_size() * 0.5 + Vector2(0, roundf(sin(_t * 9.0 + q["golf"]) * 1.4) if q["stand"] == "schrikt" else 0.0))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(PX, PX))
	for q: Dictionary in _bel: draw_texture(Schrift.rondje(q["r"], Color(0.85, 0.97, 1.0, 0.75)), (q["p"] as Vector2).round())
	draw_set_transform(Vector2.ZERO)
	if doel != "": teken_bordje(self, _bord_vak(), doel, _t, _praat > 0.0)
	if loopt and hulp(_zoekt, _mis, HULP_S): for q: Dictionary in _vissen: if q["wie"] == doel and q["stand"] == "zwemt": teken_hand(self, _plek(q) * PX)
	teken_spat(self)

func vlakken() -> Dictionary:
	var uit := {"bordje": _bord_vak()} if doel != "" else {}
	for q: Dictionary in _vissen: if q["stand"] == "zwemt": uit["vis:" + str(q["wie"])] = Rect2(_plek(q) * PX - Vector2(20, 20), Vector2(40, 40))
	return uit
func stand() -> Dictionary: return {"doel": doel}
