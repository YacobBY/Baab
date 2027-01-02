# SPDX-License-Identifier: GPL-3.0-or-later
extends Spelletje
## De boot vertrekt: er komt een boot aan met een bord, en op dat bord slaapt een woord dat het kind al las. Een plaatje laat zien welk woord, en de stem zegt het. Op de kade staan de kisten met
## zijn letters door elkaar. Het kind tikt ze aan in de goede volgorde, van rechts naar links. Elke letter springt op het bord, past zich aan zijn plek aan en zegt wat hij daar zegt. Is het bord vol, dan leest de
## boot het woord voor, en vaart weg. Een kist die nog niet aan de beurt is wiebelt en zegt hoe hij heet. Later staan er kisten bij die er niet in horen.

const NIET := ["wajaaraa", "maadhaa", "dhahaba"]      ## geen plaatje dat zegt welk woord het is
const VAAR_S := 0.75                   ## s: zo lang vaart een boot binnen, en weer weg
const VLIEG_S := 0.3
const LEES_S := 1.5                    ## s: zo lang blijft een woord dat af is staan
const HULP_S := 6.0
const ROMP := Vector2i(150, 40)        ## kunstpixels

var woord := ""
var stap := ""                         ## komt · leg · lees · weg
var aan := 0                           ## deze letter van het woord is aan de beurt
var bord := Bord.new()
var _w := {}
var _kisten: Array = []                ## {wie, stand: ligt · vliegt · op, t, naar, schud, komt}
var _in := 0.0                         ## s sinds deze stap begon
var _zoekt := 0.0
var _mis := 0                          ## bij deze letter
var _gehad: Array = []
var _praat := 0.0
var _weer := -1.0
var _stip := Stipje.maak(Stipje.PLAAT, 0)

## De woorden die het kind in het verhaal las, met een plaatje en een opname, en niet te lang voor een boot (of voor een huis: post.gd).
static func woorden(minst := 3) -> Array:
	var tot := maxi(ver(), 10 if alles_open() else 0)
	var kent := ken()                                        # zo vallen woorden met een vorm die geen letter van zichzelf is vanzelf af: het vogeltje alleen, de opgerolde Taa
	var uit: Array = []
	for n: int in Staat.LEEST: if n <= tot: for w: String in Staat.LEEST[n]:
		var q := Woorden.woord(w)
		if q.has("woorden") or w in NIET or w in uit: continue
		var ls: Array = q["letters"].map(func(l: Dictionary) -> String: return l["wie"])
		if ls.size() < minst or ls.size() > 5 or not ls.all(func(l: String) -> bool: return l in kent): continue
		if Platen.heeft("licht", str(q.get("plaatje", ""))) and ResourceLoader.exists("res://stem/ar/woord_%s.ogg" % Woorden.id(q)): uit.append(w)
	return uit

func klaarzetten() -> void:
	bord.tikbaar = false
	bord.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bord)
	bord.add_child(_stip)
	_zet_boven()
	resized.connect(_leg)
	_nieuw()
	_leg()

# ------------------------------------------------------------------ waar alles staat

func _kade() -> float: return roundf(vrij.end.y - clampf(vrij.size.y * 0.36, 190.0, 300.0))
func _water() -> float: return _kade() - 34.0
func _bord_maat() -> Vector2: return Vector2(minf(vrij.size.x - 32.0, 460.0), clampf(vrij.size.y * 0.26, 130.0, 230.0)).round()

func _leg() -> void:
	if vrij.size.y < 100.0: return
	bord.size = _bord_maat()
	_stip.position = Vector2(34.0, 4.0)                    # op de lijst van het bord: daar staat ze nergens voor
	_zet_boot()

## Waar de boot nu is: 0 = hij ligt stil, 1 = rechts buiten beeld, -1 = links.
func _waar() -> float:
	if Hoofd.rust: return 0.0
	match stap:
		"komt": return 1.0 - smoothstep(0.0, 1.0, _in / VAAR_S) if _in < VAAR_S else 0.0
		"weg": return -pow(clampf(_in / VAAR_S, 0.0, 1.0), 2.0)
	return 0.0
func _zet_boot() -> void:
	var wieg := 0.0 if Hoofd.rust else roundf(sin(_t * 1.6) * 1.5) * PX
	bord.position = Vector2(vrij.get_center().x - bord.size.x * 0.5 + _waar() * (size.x + 60.0), _water() - 40.0 - bord.size.y + wieg).round()

func _kist_vak(i: int) -> Rect2:
	var n := _kisten.size()
	var m := Vector2(vrij.size.x - 16.0, vrij.end.y - _kade() - 26.0)
	var kol := n if vrij.size.x > 520.0 else mini(4, n) if n != 5 and n != 6 else 3
	var rijen := ceili(n / float(kol))
	var z := floorf(minf(minf(m.x / kol, m.y / rijen) - 10.0, 92.0 if vrij.size.x < 520.0 else 116.0))
	var rij := i / kol
	var in_rij := mini(kol, n - rij * kol)
	return Rect2(Vector2(vrij.get_center().x + (i % kol - (in_rij - 1) * 0.5) * (z + 10.0) - z * 0.5, _kade() + 20.0 + rij * (z + 10.0) + (m.y - rijen * (z + 10.0)) * 0.5).round(), Vector2(z, z))

# ------------------------------------------------------------------ hoe het gaat

func _nieuw() -> void:
	var lengte := 3 if aantal < 2 else 4 if aantal < 6 else 5
	var alle := woorden()
	var mag := alle.filter(func(w: String) -> bool: return not w in _gehad and Woorden.woord(w)["letters"].size() <= lengte)
	if mag.is_empty():
		_gehad = [woord]
		mag = alle.filter(func(w: String) -> bool: return w != woord and Woorden.woord(w)["letters"].size() <= lengte)
	if mag.is_empty(): mag = alle
	woord = _kies_woord(mag)
	_gehad.append(woord)
	_w = Woorden.woord(woord)
	bord.zet(woord, _w["letters"].map(func(_l: Dictionary) -> String: return "gat"))
	bord.toon_plaatje(str(_w["plaatje"]))
	aan = 0
	_mis = 0
	_zoekt = 0.0
	var ls: Array = _w["letters"].map(func(l: Dictionary) -> String: return l["wie"])
	var ander := ken().filter(func(l: String) -> bool: return not l in ls)
	for i in (0 if aantal < 3 else 1 if aantal < 7 else 2): if not ander.is_empty():      # kisten die er niet in horen
		var l: String = ander.pick_random()
		ander.erase(l)
		ls.append(l)
	ls.shuffle()
	_kisten = []
	for i in ls.size(): _kisten.append({"wie": ls[i], "stand": "ligt", "t": 0.0, "schud": 0.0, "komt": -0.05 * i})
	_ga("komt")

## Een woord met letters die het kind nog niet zo goed kent komt vaker.
static func _kies_woord(van: Array) -> String:
	var zwaar := func(w: String) -> float: return Woorden.woord(w)["letters"].reduce(func(m: float, l: Dictionary) -> float: return maxf(m, 1.2 - kan(l["wie"])), 0.0)
	var tot := 0.0
	for w: String in van: tot += zwaar.call(w)
	var r := randf() * tot
	for w: String in van:
		r -= zwaar.call(w)
		if r <= 0.0: return w
	return van[-1]

func _ga(naar: String) -> void:
	stap = naar
	_in = 0.0

func start() -> void: if stap != "komt": roep()
func stop() -> void: _weer = -1.0
func nog_even() -> bool: return stap == "leg" and aan > 0

func roep() -> void:
	_weer = -1.0
	_praat = 1.0
	Geluid.stem("ar/woord_" + Woorden.id(_w))

func _gui_input(e: InputEvent) -> void:
	if not loopt or not Scherm.is_tik(e): return
	accept_event()
	tik(e.position)

func tik(p: Vector2) -> void:
	if stap == "leg" and bord.get_rect().grow_individual(0, 90, 0, 30).has_point(p):
		_stip.hup()
		return roep()
	for i in _kisten.size(): if _kisten[i]["stand"] == "ligt" and _kist_vak(i).grow(5).has_point(p):
		if stap in ["komt", "leg"] and aan < _w["letters"].size(): _tik_kist(i)
		return

func _tik_kist(i: int) -> void:
	var k: Dictionary = _kisten[i]
	var l: Dictionary = _w["letters"][aan]
	if k["wie"] != l["wie"]:
		_mis += 1
		k["schud"] = 0.5
		Geluid.speel("klop", -10.0)
		zeg(k["wie"])
		return
	oefende(k["wie"], zelf(_zoekt, _mis, HULP_S))
	k["stand"] = "vliegt"
	k["t"] = 0.0
	k["naar"] = aan
	aan += 1
	_mis = 0
	_zoekt = 0.0
	_weer = -1.0
	Geluid.speel("zwiep", -8.0)

func _landt(k: Dictionary) -> void:
	k["stand"] = "op"
	var i: int = k["naar"]
	bord.zet_letter(i, "goud")
	if i > 0 and bord.geeft_hand(i - 1): bord.hup(i - 1)      # ze houden elkaar vast
	spat(bord.vak(i).get_center() - global_position, 8)
	Geluid.stem("ar/" + str(_w["letters"][i]["zegt"]))
	if _kisten.all(func(q: Dictionary) -> bool: return q["stand"] != "vliegt") and aan >= _w["letters"].size(): _ga("lees")

func _process(delta: float) -> void:
	var dt := minf(delta, 0.1)
	_t += dt
	var was := _in
	_in += dt
	_praat = maxf(0.0, _praat - dt)
	loop_spat(dt)
	for k: Dictionary in _kisten:
		k["schud"] = maxf(0.0, k["schud"] - dt)
		k["komt"] += dt
		if k["stand"] == "vliegt":
			k["t"] += dt
			if k["t"] >= VLIEG_S or Hoofd.rust: _landt(k)
	match stap:
		"komt": if _in >= VAAR_S or Hoofd.rust:
			_ga("leg")
			if loopt: roep()
		"leg": if loopt:
			_zoekt += dt
			if _zoekt > HULP_S and fmod(_zoekt, HULP_S) < dt: roep()
		"lees":
			if was < 0.45 and _in >= 0.45:                      # eerst zegt de laatste letter nog wat hij zegt
				bord.wijs_woord(0)
				roep()
				_stip.doe("juich", 1.0)
				Geluid.speel("glinster", -4.0)
				spat(bord.position + Vector2(bord.size.x * 0.5, -30.0), 18)
				erbij.emit(bord.position + Vector2(bord.size.x * 0.5, 20.0))
			if _in >= 0.45 + LEES_S and loopt:
				_ga("weg")
				bord.wijs_niets()
				Geluid.speel("toeter_kort", -9.0)
		"weg": if _in >= VAAR_S or Hoofd.rust: _nieuw()
	_zet_boot()
	bord.licht_vak(aan if stap == "leg" and aan < _w["letters"].size() else -1)
	queue_redraw()

# ------------------------------------------------------------------ tekenen

func _draw() -> void:
	if vrij.size.y < 100.0: return
	var laat := clampf(deel * 1.15 - 0.15, 0.0, 1.0) if haast else 0.0
	var w := _water()
	var lucht := [Color("8ccbe8"), Color("a8daee"), Color("c6e8ee"), Color("fbe6cf"), Color("ffd9b0")]
	var avond := [Color("3d4a86"), Color("66589a"), Color("a86a94"), Color("e58f7e"), Color("ffbd82")]
	for i in 5: draw_rect(Rect2(0, roundf(w * i / 5.0), size.x, ceilf(w / 5.0) + 1.0), (lucht[i] as Color).lerp(avond[i], laat))
	for i in 4:                                              # wolken, heel langzaam
		var q := Vector2(fposmod(i * 131.0 + _t * (3.0 + i), size.x + 120.0) - 60.0, vrij.position.y + 18.0 + (i * 47) % 90).round()
		for s: Array in [[-22, 0, 44, 10], [-12, -8, 26, 10], [8, -4, 24, 12]]: draw_rect(Rect2(q + Vector2(s[0], s[1]), Vector2(s[2], s[3])), Color("fdf6ee").lerp(Color("e9b7b0"), laat))
	draw_rect(Rect2(0, w, size.x, _kade() - w + 4.0), Color("4fb3c4").lerp(Color("4c5f9e"), laat))
	# de boot: zijn mast en zijn romp, achter en onder het bord
	var x := bord.position.x + bord.size.x * 0.5
	var y := bord.position.y + bord.size.y
	var romp := _romp()
	var schaal := Vector2(maxf(PX, (bord.size.x + 26.0) / ROMP.x), PX)
	for kant: float in [-1.0, 1.0]: draw_rect(Rect2(roundf(x + kant * bord.size.x * 0.34 - 4.0), y - 8.0, 8, 26), Color("6b4227"))
	draw_texture_rect(romp, Rect2(Vector2(x - ROMP.x * schaal.x * 0.5, y + 4.0).round(), Vector2(ROMP) * schaal), false)
	for i in range(-1, ceili(size.x / 32.0) + 1):               # golfjes voor de boot langs
		var g := roundf(2.0 * sin(_t * 1.8 + i * 0.9)) if not Hoofd.rust else 0.0
		draw_rect(Rect2(i * 32.0, w + 10.0 + g, 32, _kade() - w), Color("3f9fba").lerp(Color("3a4a86"), laat))
		draw_rect(Rect2(i * 32.0 + 4.0, w + 10.0 + g, 22, 3), Color("bfe9ea").lerp(Color("c79cb8"), laat))
	# de kade
	draw_rect(Rect2(0, _kade(), size.x, size.y - _kade()), Color("b67c48").lerp(Color("7f5a55"), laat))
	for i in ceili((size.y - _kade()) / 36.0):
		var ky := _kade() + 12.0 + i * 36.0
		draw_rect(Rect2(0, ky, size.x, 3), Color("8f5a33").lerp(Color("5f4247"), laat))
		for k in ceili(size.x / 130.0) + 1: draw_rect(Rect2(k * 130.0 - (i % 2) * 65.0, ky, 3, 36), Color("8f5a33").lerp(Color("5f4247"), laat))
	draw_rect(Rect2(0, _kade(), size.x, 6), Color("e9c48c").lerp(Color("b98a80"), laat))
	draw_rect(Rect2(0, _kade() + 6.0, size.x, 4), Color("8f5a33").lerp(Color("5f4247"), laat))
	_hand = Vector2.INF
	for i in _kisten.size(): if _kisten[i]["stand"] == "ligt": _teken_kist(i)
	if _hand != Vector2.INF: teken_hand(self, _hand)

var _hand := Vector2.INF
## De kist waar het handje op wijst. Zijn er twee met dezelfde letter, dan de eerste.
func _wijst() -> int:
	for i in _kisten.size(): if _kisten[i]["stand"] == "ligt" and _kisten[i]["wie"] == stand()["doel"]: return i
	return -1

## Boven het bord: de letters die onderweg zijn, en de sterren.
var _boven := Control.new()
func _zet_boven() -> void:
	_boven.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boven.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_boven)
	_boven.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_boven.draw.connect(_teken_boven)
	draw.connect(_boven.queue_redraw)

func _teken_boven() -> void:
	for i in _kisten.size(): if _kisten[i]["stand"] == "vliegt":
		var k: Dictionary = _kisten[i]
		var e := smoothstep(0.0, 1.0, k["t"] / VLIEG_S)
		var v := _kist_vak(i)
		var naar: Vector2 = bord.vak(k["naar"]).get_center() - global_position
		var p := v.get_center().lerp(naar, e) - Vector2(0, sin(e * PI) * 46.0)
		var tex := SpelBeeld.letter(str(k["wie"]) + "_los", (v.size / PX * 0.8).floor(), SpelBeeld.GOUD, 2)
		var s := PX * lerpf(1.0, 0.7, e)
		_boven.draw_set_transform(p.round(), 0.0, Vector2(s, s))
		_boven.draw_texture(tex, -tex.get_size() * 0.5)
	_boven.draw_set_transform(Vector2.ZERO)
	teken_spat(_boven)

func _teken_kist(i: int) -> void:
	var k: Dictionary = _kisten[i]
	var v := _kist_vak(i)
	var e := clampf(k["komt"] / 0.25, 0.0, 1.0) if not Hoofd.rust else 1.0
	if e <= 0.0: return
	var helpt: bool = loopt and stap == "leg" and hulp(_zoekt, _mis, HULP_S) and aan < _w["letters"].size() and k["wie"] == _w["letters"][aan]["wie"]
	if helpt: draw_texture_rect(TekenLicht.gloed(), v.grow(22.0 + 4.0 * sin(_t * 5.0)), false, Color(1.0, 0.9, 0.45, 0.95))
	var m := Vector2i((v.size / PX).floor())
	var p := v.get_center() + Vector2(roundf(sin(k["schud"] * 40.0) * 5.0) if k["schud"] > 0.0 and not Hoofd.rust else 0.0, (1.0 - e) * 30.0 - (6.0 * absf(sin(_t * 4.0)) if helpt and not Hoofd.rust else 0.0))
	draw_rect(Rect2(p - v.size * 0.5 + Vector2(4, 8), v.size), Color(0.2, 0.1, 0.05, 0.3))
	draw_set_transform(p.round(), 0.0, Vector2(PX, PX))
	draw_texture(kist(str(k["wie"]), m), -Vector2(m) * 0.5, Color(1, 1, 1, e))
	draw_set_transform(Vector2.ZERO)
	if helpt and i == _wijst(): _hand = p

## Een houten kist met een letter op een stuk papier.
static func kist(wie: String, m: Vector2i) -> ImageTexture:
	return SpelBeeld._een_keer("kist %s %s" % [wie, m], func() -> Image:
		var p := SpelBeeld._leeg(m)
		p.fill_rect(Rect2i(0, 0, m.x, m.y), Color("5f3d22"))
		p.fill_rect(Rect2i(1, 1, m.x - 2, m.y - 2), Color("c98d52"))
		p.fill_rect(Rect2i(1, 1, m.x - 2, 1), Color("e6b67c"))
		for x: int in [1, m.x - 5]: p.fill_rect(Rect2i(x, 1, 4, m.y - 2), Color("a8713f"))
		for x: int in [2, m.x - 4]: for y: int in [3, m.y - 5]: p.fill_rect(Rect2i(x, y, 2, 2), Color("5f3d22"))
		p.fill_rect(Rect2i(6, 3, m.x - 12, m.y - 6), Color("8f5a33"))
		p.fill_rect(Rect2i(7, 4, m.x - 14, m.y - 8), Color("fffaf0"))
		SpelBeeld.druk(p, wie + "_los", Rect2(6, 4, m.x - 12, m.y - 8), {"rand": Color("fffaf0"), "vol": Color("4a2f63"), "stip": Color("f08a1c"), "stip_rand": Color("4a2f63"), "lijn": Color("b09cb8")}, 1)
		return p)

static func _romp() -> ImageTexture:
	return SpelBeeld._een_keer("romp", func() -> Image:
		var p := SpelBeeld._leeg(ROMP)
		for y in ROMP.y:
			var e := float(y) / ROMP.y
			var in_ := int(pow(e, 1.8) * 26.0)
			p.fill_rect(Rect2i(in_, y, ROMP.x - 2 * in_, 1), Color("5a2a2a"))
			var k := Color("f4dcae") if y < 5 else Color("d8b27a") if y < 7 else Color("c2553f") if y < 17 else Color("fff3dc") if y < 21 else Color("a8433a") if y < 32 else Color("8a3634")
			p.fill_rect(Rect2i(in_ + 1, y, ROMP.x - 2 * in_ - 2, 1), k)
		for i in 3: SpelBeeld._bol(p, Vector2(50 + i * 25, 12), 4.0, 4.0, Color("5a2a2a")); SpelBeeld._bol(p, Vector2(50 + i * 25, 12), 3.0, 3.0, Color("ffe6a0"))
		return p)

func vlakken() -> Dictionary:
	var uit := {"bord": bord.get_rect()}
	for i in _kisten.size(): if _kisten[i]["stand"] == "ligt": uit["kist:%d" % i] = _kist_vak(i)
	return uit
func stand() -> Dictionary: return {"woord": woord, "stap": stap, "aan": aan, "doel": _w["letters"][aan]["wie"] if stap == "leg" and aan < _w["letters"].size() else "", "kisten": _kisten.map(func(k: Dictionary) -> String: return k["wie"])}
