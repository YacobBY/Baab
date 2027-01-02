# SPDX-License-Identifier: GPL-3.0-or-later
extends Spelletje
## Lichtjes erop: een letter slaapt, want zijn lichtjes zijn weg. De stem zegt wie hij is. Een tik boven hem, en er komt een lichtje boven; een tik onder hem, en er komt er een onder. Kloppen ze, dan
## wordt hij wakker. Is het nu een andere letter, dan zegt die hoe hij zelf heet, en gaan de lichtjes weer weg: elk aantal is iemand, en niets is fout.

signal _beeld()                        ## elk beeld; is dit weg, dan komt het ook niet meer
const TEL_S := 1.0                     ## s na het laatste lichtje: komt er nog een bij? Zo niet, dan kijkt de letter wie hij is
const GOED_S := 0.35                   ## staat het al goed, dan hoeft dat niet zo lang
const HULP_S := 7.0

var doel := ""
var _teken := ""                       ## zoals hij er ligt: taa_begin, of noen_los
var _figuur: LetterFiguur
var _boven := 0
var _onder := 0
var _lichtjes: Array = []              ## {p, naar, boven}
var _wacht := -1.0
var _bezig := false                    ## hij wordt wakker, of er kijkt een ander
var _praat := 0.0
var _mis := 0
var _zoekt := 0.0

func klaarzetten() -> void: pass

## Letters met lichtjes die het kind kent. Op een tandje (vooraan in een woord) hebben Baa, Taa, Thaa, Noen en Jaa precies dezelfde vorm: daar zeggen alleen de lichtjes wie het is.
static func opgaven() -> Array:
	var uit: Array = []
	for l: String in ken():
		for v: String in (["begin", "los"] if l in ["baa", "taa", "thaa", "noen", "jaa"] else ["los"]):
			var t := "%s_%s" % [l, v]
			if Schrijver.bron().has(t) and not Schrijver.puntjes(t).is_empty(): uit.append(t)
	return uit

func start() -> void: _volgende()

func _volgende() -> void:
	var alle := opgaven().filter(func(t: String) -> bool: return Schrijver.letter(t) != doel)
	if alle.is_empty(): alle = opgaven()
	if alle.is_empty(): return
	var tand := alle.filter(func(t: String) -> bool: return t.ends_with("_begin"))
	var mag := tand if not tand.is_empty() and randf() < 0.6 else alle
	doel = kies(mag.map(func(t: String) -> String: return Schrijver.letter(t)))
	_teken = mag.filter(func(t: String) -> bool: return Schrijver.letter(t) == doel).pick_random()
	_mis = 0
	_leeg()
	_zet_figuur(_teken, false)
	roep()

func roep() -> void:
	if doel == "": return
	_praat = 0.9
	_zoekt = 0.0
	zeg(doel)

func _leeg() -> void:
	_boven = 0
	_onder = 0
	_lichtjes = []
	_wacht = -1.0
	_bezig = false

func _plek() -> Rect2: return Rect2(vrij.position + Vector2(10, 66), vrij.size - Vector2(20, 76))
func _midden() -> Vector2: return _plek().get_center()

## Waar zijn romp is, om de figuur heen: zonder de lichtjes. Die staat precies in het midden, met boven en onder even veel plaats: anders verklapt de letter zelf waar zijn lichtjes horen.
var _romp := Rect2()
func _meet_romp(teken: String) -> void:
	var alles := Schrijver.kader(Schrijver.romp(teken) + [Schrijver.puntjes(teken)])
	var romp := Schrijver.kader(Schrijver.romp(teken))
	var s := _figuur.vlak().size.x / (alles.size.x + LetterFiguur.DIK * 2.0)
	_romp = Rect2((romp.position - alles.get_center()) * s, romp.size * s).grow(LetterFiguur.DIK * s)

## De letter, slapend en zonder lichtjes, of wakker en heel.
func _zet_figuur(teken: String, wakker: bool) -> void:
	if is_instance_valid(_figuur): _figuur.queue_free()
	var q := _plek()
	var kort := teken.ends_with("_begin")
	_figuur = LetterFiguur.maak(Schrijver.letter(teken), clampf(minf(q.size.x * 0.36, q.size.y * 0.26), 60.0, 170.0) * (1.2 if kort else 0.9), Schrijver.vorm(teken))
	_figuur.toont = -1 if wakker else 0
	_figuur.slaapt = not wakker
	_meet_romp(teken)
	_figuur.position = _midden() - _romp.get_center()
	add_child(_figuur)
	move_child(_figuur, 0)
	if wakker: _figuur.doe("stuiter")

func _gui_input(e: InputEvent) -> void:
	if not loopt or not Scherm.is_tik(e): return
	accept_event()
	tik(e.position)

func tik(p: Vector2) -> void:
	if doel != "" and _bord_vak().grow(8).has_point(p): return roep()
	if _bezig or not _plek().grow(10).has_point(p): return
	if _lichtjes.size() >= 4: return
	var boven := p.y < _midden().y
	if boven: _boven += 1
	else: _onder += 1
	_lichtjes.append({"p": p, "boven": boven, "naar": p})
	_schik()
	Geluid.toon("lichtje_land", _lichtjes.size() * 2, -2.0)
	_wacht = GOED_S if _is_nu() == doel else TEL_S
	_zoekt = 0.0

## Wie is dit nu? "" = zo'n letter bestaat niet.
func _is_nu() -> String: return Schrijver.letter_van(_teken, _boven, _onder)

## De lichtjes gaan staan zoals bij de letter die dit nu is, en anders netjes naast elkaar.
func _schik() -> void:
	for boven: bool in [true, false]:
		var rij := _lichtjes.filter(func(q: Dictionary) -> bool: return q["boven"] == boven)
		for i in rij.size():
			var y := (_romp.size.y * 0.5 + 34.0) * (-1.0 if boven else 1.0)
			rij[i]["naar"] = _midden() + Vector2((i - (rij.size() - 1) * 0.5) * 40.0, y + (-22.0 if rij.size() == 3 and i == 1 and boven else 0.0))

func _kijk() -> void:
	_wacht = -1.0
	_bezig = true
	var wie := _is_nu()
	if wie == doel:
		oefende(doel, zelf(_zoekt, _mis, HULP_S))
		_lichtjes = []
		_zet_figuur(_teken, true)
		_figuur.praat = true
		Geluid.speel("vondst", -6.0)
		zeg(doel)
		spat(_midden(), 18)
		erbij.emit(_midden())
		await _even(0.85)
		if loopt: _volgende()
		return
	_mis += 1
	if wie != "" and wie in ken():                           # dit is ook iemand: die zegt even wie hij is
		_lichtjes = []
		_zet_figuur("%s_%s" % [wie, Schrijver.vorm(_teken)], true)
		zeg(wie)
		await _even(1.2)
	else:
		Geluid.speel("lichtje_vlieg", -4.0)
		for q: Dictionary in _lichtjes: q["naar"] = q["p"] + Vector2(randf_range(-60, 60), -size.y * 0.5)
		await _even(0.5)
	if not loopt: return
	_leeg()
	_zet_figuur(_teken, false)
	roep()

func _even(s: float) -> void:
	var t := 0.0
	while t < s:
		await _beeld
		t += get_process_delta_time() if not Hoofd.rust else s

func _bord_vak() -> Rect2:
	var m := bordje_maat(doel)
	return Rect2(Vector2(vrij.get_center().x - m.x * 0.5, vrij.position.y + 10.0).round(), m)

func _process(delta: float) -> void:
	var dt := minf(delta, 0.1)
	_t += dt
	_praat = maxf(0.0, _praat - dt)
	loop_spat(dt)
	_beeld.emit()
	for q: Dictionary in _lichtjes: q["p"] = (q["p"] as Vector2).lerp(q["naar"], 1.0 - exp(-dt * 14.0)) if not Hoofd.rust else q["naar"]
	if loopt and not _bezig:
		if _wacht > 0.0:
			_wacht -= dt
			if _wacht <= 0.0: _kijk()
		else:
			_zoekt += dt
			if _zoekt > HULP_S: roep()
	if is_instance_valid(_figuur): _figuur.position = _midden() - _romp.get_center()
	queue_redraw()

func _draw() -> void:
	var n := ceili(size.y / 16.0)
	for i in n: draw_rect(Rect2(0, i * 16.0, size.x, 16), Color("3a3478").lerp(Color("171539"), float(i) / n))
	for i in 40:
		var a := 0.35 + 0.3 * sin(_t * 1.7 + i * 1.3)
		draw_rect(Rect2(fmod(i * 131.0, size.x), fmod(i * 83.0, size.y), 3, 3), Color(1, 0.96, 0.78, a))
	if doel == "" or not is_instance_valid(_figuur): return
	_hand = Vector2.INF
	if not _bezig:                                           # boven en onder kan er een lichtje komen: daar gloeit het zacht. Lukt het een paar keer niet, dan gloeit het alleen waar het hoort
		var helpt := _mis >= 2 or voordoen()
		var goed_boven := Schrijver.staat_boven(_teken, Schrijver.puntjes(_teken)[0], Schrijver.romp(_teken))
		for boven: bool in [true, false]:
			if helpt and boven != goed_boven: continue
			var m := _midden() + Vector2(0, (_romp.size.y * 0.5 + 40.0) * (-1.0 if boven else 1.0))
			var r := Vector2(maxf(_romp.size.x * 0.62, 90.0), 50.0) * (1.0 + 0.05 * sin(_t * 3.0 + int(boven)))
			draw_texture_rect(TekenLicht.gloed(), Rect2(m - r, r * 2.0), false, Color(0.75, 0.8, 1.0, 0.5) if not helpt else Color(1.0, 0.85, 0.4, 0.8))
			if helpt and _lichtjes.size() < Schrijver.puntjes(_teken).size(): _hand = m
			if _lichtjes.is_empty():                             # een leeg rondje: hier kan er een. Bij helpt zijn het er zoveel als er horen
				var g := Schrijver.puntjes(_teken).size() if helpt else 1
				for i in g: draw_texture_rect(Schrift.lichtje(6)["leeg"], Rect2(m + Vector2((i - (g - 1) * 0.5) * 40.0 - 13.0, -13.0), Vector2(26, 26)), false, Color(1, 1, 1, 0.65 + 0.35 * sin(_t * 3.0)))
	for q: Dictionary in _lichtjes:
		draw_set_transform((q["p"] as Vector2).round(), 0.0, Vector2(PX, PX))
		Schrift.teken_lichtje(self, Vector2.ZERO, 7, _t)
	draw_set_transform(Vector2.ZERO)
	teken_bordje(self, _bord_vak(), doel, _t, _praat > 0.0)
	if _hand != Vector2.INF: teken_hand(self, _hand)
	teken_spat(self)

var _hand := Vector2.INF

func vlakken() -> Dictionary:
	if doel == "": return {}
	var q := _plek()
	return {"bordje": _bord_vak(), "boven": Rect2(q.get_center().x - 30.0, q.position.y + q.size.y * 0.2, 60, 40), "onder": Rect2(q.get_center().x - 30.0, q.end.y - q.size.y * 0.2 - 40.0, 60, 40)}
func stand() -> Dictionary:
	if doel == "": return {"doel": ""}
	var g := Schrijver.puntjes(_teken)
	return {"doel": doel, "teken": _teken, "moet": g.size(), "boven": Schrijver.staat_boven(_teken, g[0], Schrijver.romp(_teken)), "bezig": _bezig, "er": _lichtjes.size()}
