# SPDX-License-Identifier: GPL-3.0-or-later
extends Spelletje
## Bordjes schrijven: er hangt een leeg bordje boven een winkel, met een plaatje erbij, en de stem zegt welk woord het moet worden. Het kind schrijft het letter voor letter, in de vorm die de letter in dat woord
## heeft: het bord ligt onder zijn vinger en schuift mee. Elke letter is een ster, en is het woord af, dan leest het bordje het voor, en gaan de lampen van de winkel aan. Klinkertekens springen er vanzelf op.
## Dit is lampjes.gd, maar dan met hele woorden.

const LEES_S := 1.5                    ## s: zo lang blijft een bordje dat af is hangen
const STIL_S := 9.0

var woord := ""
var aan := 0                           ## deze letter schrijft het kind nu
var vlak: TekenVlak
var bord := Bord.new()
var _w := {}
var _bezig := false                    ## het kind schreef al iets van deze letter
var _af_al := false                    ## deze letter staat er; nu komt zijn klinkerteken
var _stil := 0.0
var _praat := 0.0
var _gehad: Array = []
var _klaar_over := -1.0                ## s tot het volgende bordje
var _licht := 0.0                      ## de lampen van de winkel
var _winkel := 0                       ## elke winkel zijn eigen kleur
var _stip := Stipje.maak(Stipje.PLAAT, 0)

static func woorden() -> Array: return load("res://spelletjes/boot.gd").woorden(2)

func klaarzetten() -> void:
	bord.tikbaar = false
	bord.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bord)
	add_child(_stip)
	vlak = TekenVlak.new()
	vlak.stijl = "hout"
	vlak.kent = PackedStringArray(ken())
	add_child(vlak)
	vlak.klaar.connect(_af)
	resized.connect(_leg)
	_kies()
	_leg()
	vlak.modulate.a = 0.0

func _gevel() -> float: return vrij.position.y + clampf(vrij.size.y * 0.42, 200.0, 340.0)
func _leg() -> void:
	if vlak == null or vrij.size.y < 100.0: return
	var g := _gevel()
	bord.size = Vector2(minf(vrij.size.x - 76.0, 380.0), clampf((g - vrij.position.y) * 0.45, 96.0, 160.0)).round()
	bord.position = Vector2(vrij.get_center().x - bord.size.x * 0.5 + 14.0, g - bord.size.y - 22.0).round()
	_stip.position = Vector2(bord.position.x - 10.0, g - 6.0).round()
	var b := minf(vrij.size.x - 16.0, 560.0)
	vlak.position = Vector2(roundf(vrij.get_center().x - b * 0.5), g + 10.0)
	vlak.size = Vector2(roundf(b), roundf(vrij.end.y - g - 18.0))
	vlak.vandaan = global_position + Vector2(size.x * 0.5, vrij.position.y + 40.0)

func _kies() -> void:
	var lengte := 3 if aantal < 6 else 4 if aantal < 16 else 5
	var alle := woorden().filter(func(w: String) -> bool: return Woorden.woord(w)["letters"].size() <= lengte)
	var mag := alle.filter(func(w: String) -> bool: return not w in _gehad)
	if mag.is_empty():
		_gehad = [woord]
		mag = alle.filter(func(w: String) -> bool: return w != woord)
	woord = load("res://spelletjes/boot.gd")._kies_woord(mag if not mag.is_empty() else alle)
	_gehad.append(woord)
	_w = Woorden.woord(woord)
	aan = 0
	_licht = 0.0
	_winkel += 1
	bord.zet(woord, _w["letters"].map(func(_l: Dictionary) -> String: return "gat"))
	bord.toon_plaatje(str(_w["plaatje"]))

func start() -> void:
	vlak.modulate.a = 1.0
	_begin_bord()
	roep()

func _begin_bord() -> void:
	vlak.leg_bord(woord, _w["letters"].map(func(_l: Dictionary) -> String: return "dof"))
	_vraag()

func _vraag() -> void:
	_bezig = false
	_af_al = false
	_stil = 0.0
	bord.licht_vak(aan)
	vlak.vraag_letter(aan, "gleuf" if Staat.trede(_w["letters"][aan]["wie"]) == 0 else "pijlen")

func roep() -> void:
	_praat = 1.0
	_stil = 0.0
	Geluid.stem("ar/woord_" + Woorden.id(_w))

func nog_even() -> bool: return _bezig
func stop() -> void: vlak.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _af(u: Dictionary) -> void:
	if _af_al or aan >= _w["letters"].size() or u["letter"] != _w["letters"][aan]["wie"]: return
	_af_al = true
	var l: Dictionary = _w["letters"][aan]
	Staat.schreef(l["wie"], str(u["hulp"]))
	if not loopt: return
	if u["hulp"] != "gleuf": oefende(l["wie"], true)
	_bezig = false
	bord.zet_letter(aan, "goud")
	Geluid.speel("lantaarn", -7.0)
	Geluid.stem("ar/" + str(l["zegt"]))
	erbij.emit(bord.vak(aan).get_center() - global_position)
	if vlak.bord != null and vlak.bord.heeft_streepje(aan): await vlak.streepje_erbij(aan)
	if not loopt or not is_instance_valid(vlak): return
	aan += 1
	if aan < _w["letters"].size(): return _vraag()
	bord.licht_vak(-1)
	_klaar_over = LEES_S + 0.35
	_bezig = false

func _gui_input(e: InputEvent) -> void:
	if not loopt or not Scherm.is_tik(e): return
	accept_event()
	tik(e.position)
func tik(p: Vector2) -> void:
	if p.y < _gevel():
		_stip.hup()
		roep()

func _process(delta: float) -> void:
	var dt := minf(delta, 0.1)
	_t += dt
	_praat = maxf(0.0, _praat - dt)
	loop_spat(dt)
	if _klaar_over > 0.0:
		var was := _klaar_over
		_klaar_over -= dt
		_licht = minf(1.0, _licht + dt * 3.0)
		if was > LEES_S and _klaar_over <= LEES_S:              # eerst zegt de laatste letter nog wat hij zegt
			bord.wijs_woord(0)
			roep()
			_stip.doe("juich", 1.0)
			Geluid.speel("glinster", -4.0)
			spat(bord.get_rect().get_center(), 18)
		if _klaar_over <= 0.0 and loopt:
			_kies()
			_begin_bord()
			roep()
	elif loopt and is_instance_valid(vlak):
		if vlak._pen or vlak._raak.count(1) > 0 or not vlak._lijnen.is_empty(): _bezig = true
		_stil = 0.0 if vlak._pen else _stil + dt
		if _stil > STIL_S: roep()
	queue_redraw()

const GEVELS := [["e8b48c", "2f8f8f"], ["b9cfd8", "c2553f"], ["e3c98e", "6a4f8c"], ["d9a9b4", "4f7f4a"]]      ## muur, luifel
func _draw() -> void:
	if vrij.size.y < 100.0: return
	var laat := clampf(deel, 0.0, 1.0) if haast else 0.3
	var g := _gevel()
	var k: Array = GEVELS[_winkel % GEVELS.size()].map(func(s: String) -> Color: return Color(s))
	var muur: Color = (k[0] as Color).lerp(Color("4a3f6a"), laat * 0.5)
	draw_rect(Rect2(0, 0, size.x, g), (Color("8ccbe8") as Color).lerp(Color("2c2f62"), laat))
	var top := vrij.position.y + 10.0
	draw_rect(Rect2(0, top, size.x, g - top), muur)
	draw_rect(Rect2(0, top, size.x, 6), muur.lightened(0.25))
	for y in range(int(top) + 22, int(g), 22): for x in range((y / 22 % 2) * 24, int(size.x), 48): draw_rect(Rect2(x, y, 24, 2), muur.darkened(0.07))
	var v := bord.get_rect()
	if _licht > 0.0: draw_texture_rect(TekenLicht.gloed(), v.grow(70.0), false, Color(1.0, 0.85, 0.45, 0.85 * _licht))
	for kant: float in [-1.0, 1.0]:                          # twee lampen boven het bordje
		var p := Vector2(v.get_center().x + kant * v.size.x * 0.38, v.position.y - 16.0)
		draw_rect(Rect2(p + Vector2(-2, -14), Vector2(4, 14)), Color("4b3f52"))
		draw_rect(Rect2(p + Vector2(-9, 0), Vector2(18, 6)), Color("4b3f52"))
		draw_rect(Rect2(p + Vector2(-6, 6), Vector2(12, 6)), Color("6d5f7a").lerp(Color("ffe9a0"), _licht))
	for i in ceili(size.x / 32.0):                            # de luifel, onder het bordje
		var c: Color = (k[1] as Color if i % 2 == 0 else Color("fff3dc")).lerp(Color("2f2648"), laat * 0.4)
		draw_rect(Rect2(i * 32.0, g - 16.0, 32, 14), c)
		draw_rect(Rect2(i * 32.0 + 4.0, g - 2.0, 24, 5), c)
	draw_rect(Rect2(0, g + 3.0, size.x, size.y - g), Color("5a4334").lerp(Color("2b2140"), laat))
	draw_rect(Rect2(0, g + 3.0, size.x, 4), Color("3d2c22").lerp(Color("1c1630"), laat))
	teken_spat(self)

func vlakken() -> Dictionary:
	var uit := {"bordje": bord.get_rect()}
	if is_instance_valid(vlak) and _klaar_over <= 0.0:
		var pen := vlak.vlakken()
		for n: String in pen: uit[n] = Rect2(pen[n].position + vlak.position, pen[n].size)
	return uit
func stand() -> Dictionary: return {"woord": woord, "aan": aan, "doel": _w["letters"][aan]["wie"] if aan < _w["letters"].size() else "", "hulp": vlak.hulp if is_instance_valid(vlak) else ""}
