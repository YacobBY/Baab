# SPDX-License-Identifier: GPL-3.0-or-later
class_name Kiesspel
extends Spelletje
## De basis van de spelletjes van de tweede deur (docs/REEKS.md): er is een opgave (iets wat je hoort, of iets wat je leest), en er liggen twee of vier kaarten. Een tik op de goede: die springt,
## en er komt een nieuwe opgave. Een andere schudt, zegt wat hij zelf is als hij dat kan, en blijft liggen. Niemand zegt dat het fout was. Zocht het kind lang, of tikte het twee keer ernaast,
## dan gloeit de goede. Een spelletje zegt zelf wat de opgave is (`_opgave`) en hoe een kaart eruitziet (`_teken_kaart`, `_teken_boven`).

const HULP_S := 8.0
const KLAAR_S := 1.0                   ## s: zo lang zie je dat het goed was

var doel := -1
var _kaarten: Array = []               ## wat het spelletje erin zet, en: schud, wil (0 tot 1: hij springt)
var _op := {}                          ## de opgave: {"kaarten": [...], "doel": 0, "hoor": "ar/woord_x" (dat klinkt als vraag, of ""), "na": "ar/..." (dat klinkt als het goed was),
                                       ## "help": "ar/..." (een leesopgave: dat klinkt pas als het kind erom vraagt, ernaast tikte of lang zoekt)}
var _gevraagd := false
var _zoekt := 0.0
var _mis := 0
var _over := -1.0
var _weer := -1.0
var _stip := Stipje.maak(Stipje.PLAAT, 0)

func klaarzetten() -> void:
	add_child(_stip)
	_nieuw()

## Wat een spelletje invult.
func _opgave() -> Dictionary: return {}
func _teken_kaart(_i: int, _v: Rect2, _d: Dictionary) -> void: pass
func _teken_boven(_v: Rect2) -> void: pass
func _teken_achter() -> void: draw_rect(Rect2(Vector2.ZERO, size), Color("efd9b4"))
func _boven_hoog() -> float: return 96.0
func _kol() -> int: return 2

func _nieuw() -> void:
	_op = _opgave()
	_kaarten = _op.get("kaarten", [])
	for d: Dictionary in _kaarten: d.merge({"schud": 0.0, "wil": 0.0, "spring": 0.0})
	doel = int(_op.get("doel", -1))
	_zoekt = 0.0
	_mis = 0

func start() -> void: roep()
func stop() -> void: _weer = -1.0
func roep() -> void:
	_weer = -1.0
	if doel >= 0 and str(_op.get("hoor", "")) != "": Geluid.stem(str(_op["hoor"]))
	elif doel >= 0 and str(_op.get("help", "")) != "" and (_gevraagd or _mis > 0 or _zoekt > HULP_S): Geluid.stem(str(_op["help"]))
	_gevraagd = false

func _boven_vak() -> Rect2: return Rect2(vrij.position.x + 96.0, vrij.position.y + 6.0, vrij.size.x - 108.0, _boven_hoog() - 12.0)
func _vak(i: int) -> Rect2:
	var top := vrij.position.y + _boven_hoog()
	var kol := _kol()
	var rijen := ceili(_kaarten.size() / float(kol))
	var ruim := Vector2(minf(vrij.size.x, 560.0), vrij.end.y - top - 20.0)
	var stap := Vector2(ruim.x / kol, ruim.y / rijen)
	var m := Vector2(minf(stap.x - 18.0, 240.0), minf(stap.y - 16.0, 230.0))
	@warning_ignore("integer_division")
	return Rect2((Vector2(vrij.get_center().x + (i % kol - (kol - 1) * 0.5) * stap.x, top + (i / kol + 0.5) * stap.y) - m * 0.5).round(), m.round())

func vlakken() -> Dictionary:
	var uit := {"opgave": _boven_vak()}
	for i in _kaarten.size(): uit["kaart%d" % i] = _vak(i)
	return uit
func stand() -> Dictionary: return {"doel": doel, "kaarten": _kaarten.size(), "aantal": aantal}

func _gui_input(e: InputEvent) -> void:
	if not loopt or not Scherm.is_tik(e): return
	accept_event()
	tik(e.position)

func tik(p: Vector2) -> void:
	if doel < 0: return
	if _boven_vak().has_point(p):
		_stip.hup()
		_gevraagd = true
		return roep()
	if _over > 0.0: return
	for i in _kaarten.size(): if _vak(i).grow(8).has_point(p):
		var d: Dictionary = _kaarten[i]
		if i == doel: _goed(i)
		else:
			_mis += 1
			if _mis == 1 and _op.has("oefent"): oefende(str(_op["oefent"]), false)
			d["schud"] = 0.5
			Geluid.speel("klop", -8.0)
			if str(d.get("zegt", "")) != "": Geluid.stem(str(d["zegt"]))
			_weer = 1.6
		return

func _goed(i: int) -> void:
	if _mis == 0 and _op.has("oefent"): oefende(str(_op["oefent"]), zelf(_zoekt, _mis, HULP_S))
	_kaarten[i]["wil"] = 1.0
	_over = KLAAR_S
	_weer = -1.0
	_stip.doe("juich", 0.8)
	Geluid.speel("glinster", -6.0)
	if str(_op.get("na", "")) != "": Geluid.stem(str(_op["na"]))
	spat(_vak(i).get_center(), 14)
	erbij.emit(_vak(i).get_center())

func _process(delta: float) -> void:
	var dt := minf(delta, 0.1)
	_t += dt
	loop_spat(dt)
	for d: Dictionary in _kaarten:
		d["spring"] = move_toward(d["spring"], d["wil"], dt / 0.3) if not Hoofd.rust else d["wil"]
		d["schud"] = maxf(0.0, d["schud"] - dt)
	if loopt:
		_zoekt += dt
		if _over > 0.0:
			_over -= dt
			if _over <= 0.0:
				_nieuw()
				Geluid.speel("zwiep", -12.0)
				roep()
		elif _weer > 0.0:
			_weer -= dt
			if _weer <= 0.0: roep()
		elif _zoekt > HULP_S and fmod(_zoekt, 6.0) < dt: roep()
	_stip.position = Vector2(vrij.position.x + 52.0, vrij.position.y + 66.0)
	queue_redraw()

func _draw() -> void:
	if vrij.size.y < 100.0: return
	_teken_achter()
	_teken_boven(_boven_vak())
	for i in _kaarten.size():
		var d: Dictionary = _kaarten[i]
		var v := _vak(i)
		v.position += Vector2(sin(_t * 40.0) * 4.0 * minf(1.0, d["schud"] * 4.0), -sin(float(d["spring"]) * PI) * 16.0).round()
		if loopt and i == doel and _over < 0.0 and hulp(_zoekt, _mis, HULP_S): draw_texture_rect(TekenLicht.gloed(), v.grow(24.0 + 4.0 * sin(_t * 5.0)), false, Color(1.0, 0.9, 0.45, 1.0))
		_teken_kaart(i, v, d)
		if voordoen() and loopt and i == doel and _over < 0.0 and _zoekt > VOORDOEN_S: teken_hand(self, v.get_center() + Vector2(8, 14))
	teken_spat(self)

# ------------------------------------------------------------------ wat alle drie gebruiken

## Een houten bordje met een woord erop, in goud. `aan`: het licht op.
func teken_woordbord(v: Rect2, woord: String, hout := Color("8a5a33"), aan := false) -> void:
	draw_rect(v.grow(3), hout.darkened(0.45))
	draw_rect(v, hout)
	draw_rect(Rect2(v.position, Vector2(v.size.x, 4)), hout.lightened(0.18))
	if aan: draw_rect(v.grow(-3), hout.lightened(0.12))
	var s := Schrift.grootst(Woorden.woord(woord), (v.size - Vector2(20, 18)) / PX)      # een zin staat op twee regels als de letters dan groter kunnen
	var tex := s.beeld(s.past((v.size - Vector2(20, 18)) / PX), "goud")
	var maat := Vector2(tex.get_size()) * PX
	draw_texture_rect(tex, Rect2((v.get_center() - maat * 0.5).round(), maat), false)

## Een plaatje van licht in een donker vak, zo groot (0 tot 1 van wat er past).
func teken_plaatje(v: Rect2, naam: String, keer := 1.0, tint := Color.WHITE) -> void:
	draw_rect(v.grow(3), Color("2a2340"))
	draw_rect(v, Color("3a2f5c"))
	if not Platen.heeft("licht", naam): return
	var q := Platen.plaat("licht", naam)
	var m := q.maat()
	var s := minf((v.size.x - 12.0) / m.x, (v.size.y - 12.0) / m.y) * keer
	draw_texture_rect(q.tex, Rect2((Vector2(v.get_center().x, v.end.y - 8.0) - Vector2(m.x * 0.5, m.y) * s).round(), m * s), false, tint)

## De woorden van de tweede deur die er zijn, met hun opname: {grondwoord: {regel: woord}}, uit kern/woorden.json.
static func vormen() -> Dictionary:
	var uit := {}
	var alle: Dictionary = Woorden.bron()["woorden"]
	for id: String in alle:
		var w: Dictionary = alle[id]
		if w.has("regel") and ResourceLoader.exists("res://stem/ar/woord_%s.ogg" % id):
			if not uit.has(w["grond"]): uit[w["grond"]] = {}
			uit[w["grond"]][w["regel"]] = id
	return uit
