# SPDX-License-Identifier: GPL-3.0-or-later
extends Spelletje
## Zoek de twee: kaartjes op hun kop, en van elke letter zijn er twee. Draait er een om, dan zegt hij hoe hij heet. Zijn het dezelfde, dan blijven ze liggen, en is er een paar bij.
## Liggen ze allemaal open, dan komt er een nieuw tafeltje. Vanaf het tweede staat bij een deel van de paren de ene letter zoals hij vooraan in een woord staat: smal, met zijn arm. Het is dezelfde letter, en
## hij heet ook zo: dat hoort het kind als het hem omdraait.

const KIJK_S := 0.95                   ## s: zo lang liggen er twee open die niet hetzelfde zijn
const KEER_S := 0.22                   ## s: een kaartje draait om

var _kaarten: Array = []               ## {wie, open: 0 tot 1, wil, gevonden, vak, t}
var _open: Array = []                  ## welke er nu omgedraaid liggen
var _dicht_over := -1.0
var _nieuw_over := -1.0
var _deel_in := 0.0                    ## s sinds er een nieuw tafeltje kwam

func klaarzetten() -> void: _deel()

func _deel() -> void:
	var ls: Array = []                                       # wat lastig is ligt vaker op tafel
	while ls.size() < ken().size(): ls.append(kies(ken(), ls))
	var n := mini(6, ls.size())
	var gekozen: Array = []
	for l: String in ls: if gekozen.size() < n and (aantal >= 6 or not gekozen.any(func(q: String) -> bool: return lijken(l, q))): gekozen.append(l)
	for l: String in ls: if gekozen.size() < n and not l in gekozen: gekozen.append(l)
	var twee := gekozen + gekozen
	var smal := gekozen.filter(func(l: String) -> bool: return Schrijver.bron().has(l + "_begin")).slice(0, 0 if aantal < n else 2 if aantal < n * 2 else 6)      # van deze is een van de twee smal
	_kaarten = []
	for i in twee.size(): _kaarten.append({"wie": twee[i], "teken": twee[i] + ("_begin" if i >= n and twee[i] in smal else "_los"), "open": 0.0, "wil": 0.0, "gevonden": false, "t": 0.0})
	_kaarten.shuffle()
	_open = []
	_deel_in = 0.0
	Geluid.speel("zwiep", -10.0)

func _vak(i: int) -> Rect2:
	var n := _kaarten.size()
	var kol := 4 if vrij.size.x > vrij.size.y * 0.95 else 3 if n % 3 == 0 else 2
	var rijen := ceili(n / float(kol))
	var ruim := vrij.grow(-10.0)
	var stap := Vector2(minf(ruim.size.x / kol, 150.0), minf(ruim.size.y / rijen, 160.0))
	stap.y = minf(stap.y, stap.x * 1.25)
	var hoek := ruim.get_center() - Vector2(stap.x * kol, stap.y * rijen) * 0.5
	return Rect2(hoek + Vector2(i % kol, i / kol) * stap + Vector2(5, 5), stap - Vector2(10, 10))

func _gui_input(e: InputEvent) -> void:
	if not loopt or not Scherm.is_tik(e): return
	accept_event()
	tik(e.position)

func tik(p: Vector2) -> void:
	if _nieuw_over > 0.0: return
	for i in _kaarten.size(): if _vak(i).grow(4).has_point(p):
		var k: Dictionary = _kaarten[i]
		if k["gevonden"]:
			zeg(k["wie"])
			k["t"] = 0.5
			return
		if i in _open: return zeg(k["wie"])
		if _open.size() >= 2: _keer_terug()                  # het kind is vlugger dan de tijd om te kijken: dat mag
		k["wil"] = 1.0
		_open.append(i)
		Geluid.speel("zwiep", -6.0)
		zeg(k["wie"])
		if _open.size() == 2: _twee()
		return

func _twee() -> void:
	var a: Dictionary = _kaarten[_open[0]]
	var b: Dictionary = _kaarten[_open[1]]
	if a["wie"] != b["wie"]:
		_dicht_over = KIJK_S if haast else KIJK_S * 1.8
		return
	for i: int in _open:
		_kaarten[i]["gevonden"] = true
		_kaarten[i]["t"] = 0.6
		spat(_vak(i).get_center(), 12)
	Geluid.speel("glinster", -3.0)
	erbij.emit(_vak(_open[1]).get_center())
	_open = []
	if _kaarten.all(func(k: Dictionary) -> bool: return k["gevonden"]): _nieuw_over = 1.0

func _keer_terug() -> void:
	for i: int in _open: _kaarten[i]["wil"] = 0.0
	_open = []
	_dicht_over = -1.0

func _process(delta: float) -> void:
	var dt := minf(delta, 0.1)
	_t += dt
	_deel_in += dt
	loop_spat(dt)
	for k: Dictionary in _kaarten:
		k["open"] = move_toward(k["open"], k["wil"], dt / KEER_S) if not Hoofd.rust else k["wil"]
		k["t"] = maxf(0.0, k["t"] - dt)
	if _dicht_over > 0.0:
		_dicht_over -= dt
		if _dicht_over <= 0.0: _keer_terug()
	if _nieuw_over > 0.0 and loopt:
		_nieuw_over -= dt
		if _nieuw_over <= 0.0: _deel()
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("7a4a2c"))      # een houten tafel
	for i in ceili(size.x / 56.0):
		draw_rect(Rect2(i * 56.0, 0, 54, size.y), Color("a66c3f") if i % 2 == 0 else Color("9f653a"))
		for y in range(int(i * 71) % 90, int(size.y), 118): draw_rect(Rect2(i * 56.0 + 10.0 + (y % 23), y, 18, 2), Color("8a5531"))
	for i in _kaarten.size():
		var k: Dictionary = _kaarten[i]
		var v := _vak(i)
		var m := Vector2i((v.size / PX).floor())
		if m.x < 16 or m.y < 16: continue
		var open_: float = k["open"]
		SpelBeeld.kaartje(k["teken"], m)                         # alvast, om de beurt: dan staat het beeld niet stil als hij omgaat
		var tex := SpelBeeld.kaartje(k["teken"] if open_ > 0.5 else "", m, k["gevonden"] and open_ > 0.5)
		if tex == null: tex = SpelBeeld.kaartje(k["teken"], m)
		if tex == null: continue
		var op := clampf((_deel_in - i * 0.04) / 0.25, 0.0, 1.0) if not Hoofd.rust else 1.0      # ze vallen een voor een op tafel
		if op <= 0.0: continue
		var breed := maxf(0.06, absf(open_ * 2.0 - 1.0))
		var s := Vector2(breed, 1.0) * PX * (1.0 + 0.35 * (1.0 - op) + 0.08 * sin(k["t"] * PI / 0.6 * 2.0))
		draw_set_transform(v.get_center() + Vector2(0, 5), 0.0, s)
		draw_rect(Rect2(-Vector2(m) * 0.5 + Vector2(1, 1), Vector2(m)), Color(0.2, 0.1, 0.05, 0.35 * op))
		draw_set_transform(v.get_center() - Vector2(0, 8.0 * sin(open_ * PI)), 0.0, s)
		draw_texture(tex, -Vector2(m) * 0.5, Color(1, 1, 1, op))
	draw_set_transform(Vector2.ZERO)
	teken_spat(self)

func vlakken() -> Dictionary:
	var uit := {}
	for i in _kaarten.size(): if not _kaarten[i]["gevonden"]: uit["kaart:%d" % i] = _vak(i)
	return uit
func stand() -> Dictionary: return {"kaarten": _kaarten.map(func(k: Dictionary) -> String: return k["wie"]), "open": _open}
