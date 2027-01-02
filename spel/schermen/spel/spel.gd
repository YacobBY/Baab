# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Een spelletje van het beginscherm: Hoofd.nu.ga("spel", {"spel": "vissen"}). Dit scherm houdt de tijd bij en telt; wat er te doen is staat in spelletjes/<naam>.gd (spelletjes/spelletje.gd).
## Eerst zegt Stip wat je doet, dan 3-2-1, en dan loopt de zon naar de maan. Is hij er, dan is de tijd om: je ziet hoeveel het er zijn, en of het er nog nooit zo veel waren. Je speelt alleen
## tegen jezelf: er is geen te weinig, en niemand zegt dat het beter kon. Met "zonder haast" ("Voor grote mensen") is er geen zon; dan is het uit als het kind op het vinkje tikt.

signal _beeld()                        ## elk beeld. Wie hierop wacht houdt vanzelf op als dit weg is: op een beeld of een timer van de boom wachten geeft dan een fout, en in de browser staat alles stil
const BALK := 60.0                     ## eenheden: de balk met de tijd
const LAATSTE_S := 10                  ## de laatste zoveel s tikt het zachtjes, en knippert de zon
const VEEL := 24                       ## zoveel plaatjes staan er hoogstens op het eind; het getal zegt de rest

var naam := ""
var spel: Spelletje
var fase := "uitleg"                   ## uitleg · aftel · speelt · klaar
var duur := 60.0
var over := 60.0
var aantal := 0
var nieuw_beste := false
var was_beste := 0

var _t := 0.0
var _tel := 3                          ## 3, 2, 1
var _balk := Control.new()
var _boven := Control.new()            ## Stip met haar ballon, de cijfers, en het eind
var _stip := Stipje.maak(Stipje.PLAAT, 0)
var _ballon := Ballon.maak("", 0.3, false)
var _beurt := 0
var _tik_door := false                 ## een tik slaat de uitleg over
var _hup := 0.0                        ## het getal in de balk springt even
var _getoond := 0                      ## op het eind: zoveel plaatjes staan er al
var _laatste_tik := -1
var _terug := Paneel.Knopje.maak("terug", "terug")
var _vinkje := Paneel.Knopje.maak("vinkje", "sluit")
var _nog := Paneel.Knopje.maak("nog_eens", "nogeens")
var _weg := Paneel.Knopje.maak("andere_spelletjes", "terug")

func begin(g: Dictionary) -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	naam = str(g.get("spel", "vissen"))
	if not Spelletje.ALLE.has(naam): naam = "vissen"
	duur = float(g.get("s", Spelletje.ALLE[naam]["s"]))
	over = duur
	was_beste = Spelletje.beste(naam)
	if Spelletje.ALLE[naam].get("race", false): _rondes = Spelletje.rondes()
	if _rondes.is_empty() and Spelletje.ALLE[naam].get("race", false): _rondes = ["vissen", "memory"]
	_maak(naam if _rondes.is_empty() else str(_rondes[0]))
	for c: Control in [_balk, _boven]:
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(c)
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_balk.draw.connect(_teken_balk)
	_boven.draw.connect(_teken_boven)
	_boven.mouse_filter = Control.MOUSE_FILTER_STOP
	_boven.gui_input.connect(func(e: InputEvent) -> void: if is_tik(e): _tik_door = true)
	_boven.add_child(_stip)
	_boven.add_child(_ballon)
	_ballon.hide()
	for k: Array in [[_terug, _naar_de_spelletjes], [_vinkje, _tijd_om], [_nog, _nog_eens], [_weg, _naar_de_spelletjes]]:
		k[0].pressed.connect(func() -> void: Geluid.speel("tik"))
		k[0].pressed.connect(k[1])
	for k: Control in [_terug, _vinkje]: add_child(k)
	for k: Control in [_nog, _weg]:
		k.size = Vector2(72, 72)
		_boven.add_child(k)
		k.hide()
	_vinkje.hide()
	Geluid.sfeer("zee" if speelt_nu == "vissen" else "")
	resized.connect(_leg)
	_leg()
	spel.klaarzetten()
	_speel()

## Dit spelletje komt er nu te staan. In een race is dat elke ronde een ander, en telt het gewoon door: hoe verder, hoe lastiger.
var speelt_nu := ""
var _rondes: Array = []                ## alleen in een race
var _ronde := 0
func _maak(wie: String) -> void:
	if is_instance_valid(spel):
		remove_child(spel)
		spel.queue_free()
	speelt_nu = wie
	spel = load("res://spelletjes/%s.gd" % wie).new()
	spel.haast = bool(Staat.instelling("haast", true))
	spel.eerste_keer = _rondes.is_empty() and int(Staat.gegevens["geteld"].get("spel_" + naam, 0)) == 0
	spel.aantal = aantal
	add_child(spel)
	move_child(spel, 0)
	spel.erbij.connect(_erbij)

## De volgende ronde: zijn plaatje springt groot in beeld, en dan gaat het meteen verder. Zolang staat de zon stil.
const WISSEL_S := 1.1
const ZONDER_TIJD := 4                 ## zonder haast is er geen zon: dan is een ronde uit na zoveel sterren
var _in_ronde := 0
var _straks := -1.0                    ## s tot de volgende ronde, zonder haast
func _wissel() -> void:
	fase = "wissel"
	spel.loopt = false
	spel.stop()
	Geluid.zwijg()
	Geluid.speel("vondst", -6.0)
	_ronde += 1
	_in_ronde = 0
	_maak(_rondes[_ronde])
	_leg()
	spel.klaarzetten()
	Geluid.sfeer("zee" if speelt_nu == "vissen" else "")
	_sinds = 0.0
	await _wacht(WISSEL_S)
	if fase != "wissel": return
	fase = "speelt"
	_boven.queue_redraw()
	spel.loopt = true
	spel.start()
var _sinds := 0.0                      ## s sinds deze ronde in beeld sprong

func _leg() -> void:
	spel.position = Vector2.ZERO
	spel.size = size
	var v := veilig()
	spel.vrij = Rect2(v.position.x, v.position.y + BALK, v.size.x, v.size.y - BALK)
	_terug.position = v.position + Vector2(6, 6)
	_vinkje.position = Vector2(v.end.x - 54.0, v.end.y - 54.0)
	var m := _paneel()
	_nog.position = Vector2(m.get_center().x + 12.0, m.end.y - 90.0)
	_weg.position = Vector2(m.get_center().x - 84.0, m.end.y - 90.0)
	_leg_stip()
	for c: Control in [_balk, _boven]: c.queue_redraw()

func _leg_stip() -> void:
	var v := veilig()
	_stip.scale = Vector2(1.5, 1.5) if fase == "uitleg" else Vector2.ONE
	_stip.position = (Vector2(v.get_center().x, v.get_center().y + 90.0) if fase == "uitleg" else Vector2(_paneel().position.x + 46.0, _paneel().position.y + 6.0)).round()

## Het vel van het eind.
func _paneel() -> Rect2:
	var v := veilig()
	var b := minf(v.size.x - 32.0, 380.0)
	var m := Vector2(b, 262.0 + 34.0 * ceilf(mini(aantal, VEEL) / float(_in_een_rij(b))))
	return Rect2((v.get_center() - m * 0.5 + Vector2(0, 20)).round(), m)

static func _in_een_rij(breed: float) -> int: return mini(8, int((breed - 40.0) / 40.0))

# ------------------------------------------------------------------ hoe het loopt

func _speel() -> void:
	await _zeg(str(Spelletje.ALLE[naam]["zin"]))
	if fase != "uitleg": return
	fase = "aftel"
	_stip.hide()
	_ballon.hide()
	Geluid.zwijg()
	for n: int in [3, 2, 1]:
		_tel = n
		Geluid.toon("klop", 3 - n, -4.0)
		_boven.queue_redraw()
		await _wacht(0.7)
	fase = "speelt"
	Geluid.speel("vondst", -4.0)
	_boven.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boven.queue_redraw()
	_vinkje.visible = not spel.haast
	spel.loopt = true
	spel.start()

func _wacht(s: float) -> void:
	var t := 0.0
	while t < s:
		await _beeld
		t += get_process_delta_time() if not Hoofd.rust else s

func _erbij(waar: Vector2) -> void:
	if fase != "speelt": return
	aantal += 1
	spel.aantal = aantal
	_in_ronde += 1
	if not _rondes.is_empty() and not spel.haast and _in_ronde == ZONDER_TIJD: _straks = 1.2
	_hup = 1.0
	_vliegt.append({"p": waar, "t": 0.0})
	_balk.queue_redraw()
var _vliegt: Array = []                ## sterren onderweg naar het getal

func _tijd_om() -> void:
	if fase != "speelt": return
	fase = "klaar"
	spel.loopt = false
	spel.stop()
	Geluid.speel("einde", -4.0)
	Staat.tel("spel_" + naam)
	nieuw_beste = Spelletje.onthoud(naam, aantal)
	_vinkje.hide()
	_terug.hide()
	_boven.mouse_filter = Control.MOUSE_FILTER_STOP
	_leg()
	_stip.show()
	_stip.doe("juich", 2.0)
	_getoond = 0
	var tot := mini(aantal, VEEL)
	await _wacht(0.5)
	for i in tot:
		_getoond = i + 1
		Geluid.toon("tinkel", mini(i, 14), -8.0)
		_boven.queue_redraw()
		await _wacht(clampf(1.8 / tot, 0.06, 0.2))
	_getoond = aantal
	for k: Control in [_nog, _weg]: k.show()
	_boven.queue_redraw()
	if nieuw_beste and was_beste > 0:
		Geluid.speel("vondst")
		_zeg_los("spel_beste")
	else: _zeg_los("spel_klaar" if aantal > 0 else "spel_nog_eens")

func _nog_eens() -> void:
	Hoofd.nu.ga("spel", {"spel": naam, "s": duur})

func _naar_de_spelletjes() -> void:
	Geluid.zwijg()
	Hoofd.nu.ga("spelletjes")

func terug() -> bool:
	_naar_de_spelletjes()
	return true

func _process(delta: float) -> void:
	_beeld.emit()
	var dt := minf(delta, 0.1)
	if Hoofd.nu != null and Hoofd.nu.blad() != null: return
	_t += dt
	_hup = maxf(0.0, _hup - dt * 2.5)
	for q: Dictionary in _vliegt: q["t"] += dt * 1.9
	_vliegt = _vliegt.filter(func(q: Dictionary) -> bool: return q["t"] < 1.0)
	if fase == "speelt" and spel.haast:
		over -= dt
		spel.deel = clampf(1.0 - over / duur, 0.0, 1.0)
		var s := ceili(over)
		if s <= LAATSTE_S and s > 0 and s != _laatste_tik:
			_laatste_tik = s
			Geluid.toon("klik", 0 if s > 3 else 4, -10.0 if s > 3 else -5.0)
		if not _rondes.is_empty() and _ronde + 1 < _rondes.size() and duur - over >= duur / _rondes.size() * (_ronde + 1): _wissel()
		elif over <= 0.0 and (not spel.nog_even() or over < -Spelletje.NOG_EVEN_S): _tijd_om()
	_balk.queue_redraw()
	_sinds += dt
	if _straks > 0.0 and fase == "speelt":
		_straks -= dt
		if _straks <= 0.0:
			if _ronde + 1 < _rondes.size(): _wissel()
			else: _tijd_om()
	if fase in ["klaar", "wissel"]: _boven.queue_redraw()

# ------------------------------------------------------------------ Stip

func _zeg(id: String) -> void:
	_beurt += 1
	var b := _beurt
	_stip.show()
	_ballon.show()
	_ballon.pas(Zinnen.tekst(id), minf(size.x - 50.0, 280.0))
	_ballon.position = Vector2(clampf(_stip.position.x - _ballon.size.x * 0.45, 12.0, size.x - _ballon.size.x - 12.0), _stip.position.y - 74.0 * _stip.scale.y - _ballon.size.y).round()
	_stip.doe("praat", INF)
	var klaar_ := [false]
	var af := func(uit: String) -> void: if uit == "nl/" + id: klaar_[0] = true
	Geluid.stem_klaar.connect(af)
	Geluid.stem("nl/" + id)
	var t := 0.0
	while not klaar_[0] and t < 9.0 and not _tik_door:
		await _beeld
		if b != _beurt: break
		t += get_process_delta_time()
	Geluid.stem_klaar.disconnect(af)
	if b == _beurt:
		_stip.doe("rust", 0.0)
		if not _tik_door: await _wacht(0.25)

func _zeg_los(id: String) -> void:
	await _zeg(id)
	if fase == "klaar": _ballon.hide()

# ------------------------------------------------------------------ tekenen

func _spoor() -> Rect2:
	var v := veilig()
	return Rect2(v.position.x + 74.0, v.position.y + 22.0, v.size.x - 74.0 - 104.0, 16.0)

func _teken_balk() -> void:
	var v := veilig()
	if fase == "uitleg" or fase == "aftel": pass
	if spel.haast:
		var b := _spoor()
		_balk.draw_rect(b.grow(4), Color("4b3f52"))
		_balk.draw_rect(b.grow(2), Color("fff7ec"))
		var e := clampf(1.0 - over / duur, 0.0, 1.0)
		for i in 12:                                             # van dag naar nacht
			var x := b.position.x + b.size.x * i / 12.0
			_balk.draw_rect(Rect2(x, b.position.y, ceilf(b.size.x / 12.0), b.size.y), Color("9fd8ec").lerp(Color("f2a65a"), clampf(i / 7.0, 0, 1)).lerp(Color("2a3060"), clampf((i - 6) / 5.0, 0, 1)))
		_balk.draw_rect(Rect2(b.position, Vector2(b.size.x * e, b.size.y)), Color(0.12, 0.1, 0.25, 0.45))
		_plak(_balk, SpelBeeld.maan(), Vector2(b.end.x + 2.0, b.get_center().y), 1.6)
		var knip := fase == "speelt" and over < LAATSTE_S and fmod(_t, 0.5) > 0.32
		if not knip: _plak(_balk, SpelBeeld.zon(), Vector2(b.position.x + (b.size.x - 14.0) * e, b.get_center().y), 1.6 + (0.25 * absf(sin(_t * 5.0)) if fase == "speelt" and over < LAATSTE_S else 0.0))
	var vak := Rect2(v.end.x - 88.0, v.position.y + 8.0, 80.0, 44.0)
	_balk.draw_rect(vak, Color("6b5876"))
	_balk.draw_rect(vak.grow(-3), Stijl.PAPIER)
	_plak(_balk, SpelBeeld.ster(7), Vector2(vak.position.x + 20.0, vak.get_center().y), 1.5)
	var tekst := str(aantal)
	var maat := 26 + int(8.0 * sin(_hup * PI))
	_balk.draw_string(Stijl.KNOP, Vector2(vak.position.x + 38.0, vak.get_center().y + 9.0), tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, maat, Stijl.INKT)
	for q: Dictionary in _vliegt:
		var naar := Vector2(vak.position.x + 20.0, vak.get_center().y)
		var e2 := smoothstep(0.0, 1.0, q["t"])
		_plak(_balk, SpelBeeld.ster(7), (q["p"] as Vector2).lerp(naar, e2) - Vector2(0, sin(e2 * PI) * 40.0), 2.4 - 0.9 * e2)

func _plak(op: CanvasItem, tex: Texture2D, m: Vector2, s := PixelVak.PX) -> void:
	var g := tex.get_size() * s
	op.draw_texture_rect(tex, Rect2((m - g * 0.5).round(), g), false)

func _midden_in(tekst: String, m: Vector2, maat: int, kleur: Color, rand := Color(0, 0, 0, 0)) -> void:
	var b := Stijl.KNOP.get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x
	var p := Vector2(m.x - b * 0.5, m.y + maat * 0.36).round()
	if rand.a > 0.0: _boven.draw_string_outline(Stijl.KNOP, p, tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, maat, 14, rand)
	_boven.draw_string(Stijl.KNOP, p, tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, maat, kleur)

func _teken_boven() -> void:
	if fase == "speelt": return
	_boven.draw_rect(Rect2(Vector2(0, 0 if fase == "klaar" else int(veilig().position.y + BALK)), size), Color(0.1, 0.08, 0.22, 0.5 if fase != "aftel" else 0.25))
	if fase == "aftel":
		_midden_in(str(_tel), veilig().get_center(), 150, Color("ffe9a8"), Color("4b3f52"))
		return
	if fase == "wissel" or fase == "uitleg" and not _rondes.is_empty():      # het plaatje van deze ronde, en zoveel rondes zijn er: de lampjes eronder
		var m := veilig().get_center() - Vector2(0, 40.0) if fase == "wissel" else Vector2(veilig().get_center().x, veilig().position.y + BALK + 76.0)
		var tex := SpelBeeld.icoon(speelt_nu if fase == "wissel" else naam)
		if tex != null:
			var groei := 1.0 if Hoofd.rust or fase == "uitleg" else 1.0 + 0.35 * maxf(0.0, 1.0 - _sinds / 0.25)
			var g := Vector2(tex.get_size()) * (2.6 if fase == "wissel" else 1.8) * groei
			_boven.draw_rect(Rect2((m - g * 0.5).round(), g).grow(8), Color("6b5876"))
			_boven.draw_rect(Rect2((m - g * 0.5).round(), g).grow(5), Stijl.PAPIER)
			_boven.draw_texture_rect(tex, Rect2((m - g * 0.5).round(), g), false)
		if fase == "wissel": for i in _rondes.size(): _plak(_boven, SpelBeeld.ster(7, i <= _ronde), Vector2(m.x + (i - (_rondes.size() - 1) * 0.5) * 34.0, m.y + 116.0), 1.5)
	if fase != "klaar": return
	var q := _paneel()
	_boven.draw_rect(q.grow(4), Color("6b5876"))
	_boven.draw_rect(q, Stijl.PAPIER)
	var getal := mini(_getoond, aantal)
	_midden_in(str(getal), q.position + Vector2(q.size.x * 0.5, 62.0), 84, Stijl.INKT)
	var rij := _in_een_rij(q.size.x)
	var n := mini(getal, VEEL)
	for i in n:
		var in_rij := mini(rij, n - (i / rij) * rij)
		_plak(_boven, SpelBeeld.ster(8), Vector2(q.get_center().x + (i % rij - (in_rij - 1) * 0.5) * 38.0, q.position.y + 134.0 + (i / rij) * 34.0), 1.6)
	if _nog.visible:                                         # het beste tot nu, met een beker van sterren
		var m := Vector2(q.get_center().x, q.end.y - 112.0)
		if nieuw_beste:
			var e := 0.5 + 0.5 * sin(_t * 5.0)
			_boven.draw_rect(Rect2(m - Vector2(70, 15), Vector2(140, 28)), Color("ffe9a8").lerp(Color("ffd35a"), e))
		_midden_in("Beste: %d" % Spelletje.beste(naam), m, 20, Stijl.INKT)

func stand() -> Dictionary: return {"spel": {"naam": naam, "fase": fase, "over": over, "aantal": aantal, "beste": Spelletje.beste(naam), "nu": speelt_nu}.merged(spel.stand())}
func vlakken() -> Dictionary: return spel.vlakken() if fase == "speelt" else {}
