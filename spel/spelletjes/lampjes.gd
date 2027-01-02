# SPDX-License-Identifier: GPL-3.0-or-later
extends Spelletje
## Lampjes aan: het wordt avond, en in de straat is het nog donker. Elke letter die het kind schrijft gaat aan in een raam. Hoeveel ramen branden er als het nacht is?
## Het schrijven is het gewone tekenvlak, met net zoveel hulp als het kind bij die letter nodig heeft. Was het bezig toen de tijd om was, dan mag die letter nog af.

const IN_DE_RIJ := 6
const RIJEN := 2

var doel := ""
var vlak: TekenVlak
var _ramen: Array = []                 ## {wie, t}: aan, van links naar rechts
var _al := 0                           ## zoveel ramen van een vorige straat
var _praat := 0.0
var _bezig := false                    ## het kind schreef al iets van deze letter
var _vlieg := {}                       ## {van, naar, t, wie}: het licht vliegt naar het raam
var _stil := 0.0

func klaarzetten() -> void:
	vlak = TekenVlak.new()
	vlak.stijl = "nacht"
	vlak.kent = PackedStringArray(ken())
	add_child(vlak)
	vlak.klaar.connect(_af)
	resized.connect(_leg)
	_leg()
	vlak.modulate.a = 0.0

func _straat_hoog() -> float: return roundf(clampf(vrij.size.y * 0.34, 150.0, 260.0))
func _bord_vak() -> Rect2:
	var m := bordje_maat(doel)
	return Rect2(Vector2(vrij.get_center().x - m.x * 0.5, vrij.position.y + _straat_hoog() + 4.0).round(), m)
func _leg() -> void:
	if vlak == null or vrij.size.y < 100.0: return
	var y := vrij.position.y + _straat_hoog() + 58.0
	var b := minf(vrij.size.x - 16.0, 520.0)
	vlak.position = Vector2(roundf(vrij.get_center().x - b * 0.5), y)
	vlak.size = Vector2(roundf(b), roundf(vrij.end.y - y - 8.0))
	vlak.vandaan = global_position + Vector2(size.x * 0.5, vrij.position.y + 40.0)

func start() -> void:
	vlak.modulate.a = 1.0
	_volgende()

func _volgende() -> void:
	doel = kies(ken(), [doel])
	var hulp: String = ["gleuf", "pijlen", "hoofd"][Staat.trede(doel)]
	_bezig = false
	_stil = 0.0
	vlak.vraag(doel, "los", hulp)
	roep()

func roep() -> void:
	if doel == "": return
	_praat = 0.9
	_stil = 0.0
	zeg(doel)

func nog_even() -> bool: return _bezig
func stop() -> void: vlak.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _af(u: Dictionary) -> void:
	Staat.schreef(str(u["letter"]), str(u["hulp"]))
	if u["hulp"] != "gleuf": oefende(str(u["letter"]), true)      # overtrekken zegt nog niet of het kind hem kent
	if not loopt: return
	if _ramen.size() >= IN_DE_RIJ * RIJEN:                   # deze straat is vol: de volgende
		_al += _ramen.size()
		_ramen = []
	var van := vlak.letter_vak().get_center() - global_position
	_vlieg = {"van": van, "nr": _ramen.size(), "t": 0.0, "wie": str(u["letter"])}
	_ramen.append({"wie": str(u["letter"]), "t": -0.45})
	_bezig = false
	erbij.emit(global_position + _raam(_ramen.size() - 1).get_center())
	_volgende()

func _gui_input(e: InputEvent) -> void:
	if not loopt or not Scherm.is_tik(e): return
	accept_event()
	tik(e.position)
func tik(p: Vector2) -> void:
	if doel != "" and _bord_vak().grow(10).has_point(p): return roep()
	for i in _ramen.size(): if _raam(i).grow(4).has_point(p):
		_ramen[i]["t"] = 0.0
		return zeg(_ramen[i]["wie"])

## Raam i van de straat, in eenheden: twee rijen van zes, twee ramen per huis.
func _raam(i: int) -> Rect2:
	var b := minf(vrij.size.x, 560.0)
	var stap := b / IN_DE_RIJ
	var x := vrij.get_center().x - b * 0.5 + stap * (i % IN_DE_RIJ + 0.5)
	var m := Vector2(minf(stap - 14.0, 64.0), minf(_straat_hoog() * 0.29, 62.0))
	var grond := vrij.position.y + _straat_hoog() - 8.0
	return Rect2(Vector2(x - m.x * 0.5, grond - (m.y + 9.0) * (RIJEN - i / IN_DE_RIJ)).round(), m.round())

func _process(delta: float) -> void:
	var dt := minf(delta, 0.1)
	_t += dt
	_praat = maxf(0.0, _praat - dt)
	loop_spat(dt)
	for q: Dictionary in _ramen:
		var was: float = q["t"]
		q["t"] += dt
		if was < 0.0 and q["t"] >= 0.0:
			Geluid.speel("lantaarn", -3.0)
			spat(_raam(_ramen.find(q)).get_center(), 12)
	if not _vlieg.is_empty():
		_vlieg["t"] += dt / 0.45
		if _vlieg["t"] >= 1.0: _vlieg = {}
	if loopt and is_instance_valid(vlak):
		if vlak._pen or vlak._raak.count(1) > 0 or not vlak._lijnen.is_empty(): _bezig = true
		_stil = 0.0 if vlak._pen else _stil + dt
		if _stil > 9.0: roep()
	queue_redraw()

func _draw() -> void:
	if vrij.size.y < 100.0: return
	var nacht := clampf(deel, 0.0, 1.0) if haast else 0.5
	var onder := vrij.position.y + _straat_hoog()
	var boven_ := [Color("6fb0d8"), Color("4a4a8f"), Color("161a3c")]
	var laag := [Color("ffd9a0"), Color("ef8f6a"), Color("3a3f7d")]
	var k := func(l: Array) -> Color: return (l[0] as Color).lerp(l[1], clampf(nacht * 2.0, 0, 1)).lerp(l[2], clampf(nacht * 2.0 - 1.0, 0, 1))
	var hoog := ceili(onder / 12.0)
	for i in hoog: draw_rect(Rect2(0, i * 12.0, size.x, 12), (k.call(boven_) as Color).lerp(k.call(laag), float(i) / hoog))
	for i in 26:                                             # sterren, een voor een
		var a := clampf(nacht * 2.2 - 0.7 - (i % 7) * 0.1, 0.0, 1.0) * (0.7 + 0.3 * sin(_t * 2.0 + i))
		if a > 0.0: draw_rect(Rect2(fmod(i * 97.0, size.x), vrij.position.y + fmod(i * 53.0, _straat_hoog() * 0.45), 3, 3), Color(1, 0.96, 0.75, a))
	var b := minf(vrij.size.x, 560.0)
	var x0 := vrij.get_center().x - b * 0.5
	var muur := [Color("e0a583"), Color("cfb08a"), Color("c98f9a")]
	for h in 3:                                              # drie huizen, met twee ramen naast elkaar
		var v := Rect2(x0 + b / 3.0 * h, _raam(0).position.y - 14.0, b / 3.0, onder - _raam(0).position.y + 14.0)
		var kleur: Color = (muur[(h + _al / 12) % 3] as Color).lerp(Color("2c2b52"), nacht * 0.72)
		for i in 7: draw_rect(Rect2(v.position + Vector2(-4 + i * 8.0, -4 - i * 4.0), Vector2(v.size.x + 8.0 - i * 16.0, 4)), Color("a34f45").lerp(Color("2a2140"), nacht * 0.6))
		draw_rect(v.grow_individual(-1, 0, -1, 0), kleur)
		draw_rect(Rect2(v.position + Vector2(1, 0), Vector2(v.size.x - 2.0, 4)), kleur.darkened(0.2))
	for i in IN_DE_RIJ * RIJEN:
		var r := _raam(i)
		var aan: bool = i < _ramen.size() and _ramen[i]["t"] >= 0.0
		if aan: draw_texture_rect(TekenLicht.gloed(), r.grow(22.0), false, Color(1.0, 0.8, 0.4, 0.75))
		draw_rect(r.grow(3), Color("5a3f3a").lerp(Color("1c1a36"), nacht * 0.5))
		draw_rect(r, Color("ffe6a0") if aan else Color("6d86a8").lerp(Color("20244a"), nacht))
		if aan:
			var tex := SpelBeeld.letter(str(_ramen[i]["wie"]) + "_los", (r.size / PX).floor(), {"rand": Color("ffe6a0"), "vol": Color("5a2f18"), "stip": Color("f08a1c"), "stip_rand": Color("5a2f18"), "lijn": Color("d9a95c")}, 1)
			draw_texture_rect(tex, Rect2(r.position, Vector2(tex.get_size()) * PX), false)
		else:
			draw_rect(Rect2(r.get_center().x - 1.0, r.position.y, 2, r.size.y), Color("5a3f3a").lerp(Color("1c1a36"), nacht * 0.5))
			draw_rect(Rect2(r.position.x, r.get_center().y - 1.0, r.size.x, 2), Color("5a3f3a").lerp(Color("1c1a36"), nacht * 0.5))
	draw_rect(Rect2(0, onder - 8.0, size.x, 8), Color("8f7a86").lerp(Color("2a2747"), nacht))      # de stoep
	draw_rect(Rect2(0, onder, size.x, size.y - onder), Color("5c4a78").lerp(Color("1b1a3a"), nacht))
	if not _vlieg.is_empty():
		var e := smoothstep(0.0, 1.0, _vlieg["t"])
		var p := (_vlieg["van"] as Vector2).lerp(_raam(_vlieg["nr"]).get_center(), e) - Vector2(0, sin(e * PI) * 40.0)
		draw_texture_rect(TekenLicht.gloed(), Rect2(p - Vector2(30, 30), Vector2(60, 60)), false, Color(1, 0.85, 0.4, 1))
	if doel != "": teken_bordje(self, _bord_vak(), doel, _t, _praat > 0.0)
	teken_spat(self)

func vlakken() -> Dictionary:
	var uit := {"bordje": _bord_vak()} if doel != "" else {}
	if is_instance_valid(vlak):
		var pen := vlak.vlakken()
		for k: String in pen: uit[k] = Rect2(pen[k].position + vlak.position, pen[k].size)
	return uit
func stand() -> Dictionary: return {"doel": doel, "hulp": vlak.hulp if is_instance_valid(vlak) else ""}
