# SPDX-License-Identifier: GPL-3.0-or-later
extends Spelletje
## Deurtjes open: vier deurtjes in een muur, met op elk een letter en zijn klinkerteken. De stem zegt "boe", en het kind tikt op het deurtje waar boe op staat. Dat zwaait open, en er kijkt een dier naar buiten.
## Er zijn steeds twee letters en twee klinkertekens: wie alleen naar de letter kijkt, of alleen naar het streepje, weet het nog niet. Zo leer je op allebei letten. Een ander deurtje rammelt, zegt wat er op
## hem staat, en blijft dicht.

const KLINKERS := ["streepje", "krul", "istreepje"]
const LIJKEN_NA := 8                   ## na zoveel deurtjes mogen de letters op elkaar lijken
const HULP_S := 7.0
const OPEN_S := 1.1                    ## s: zo lang kijkt het dier naar buiten
const HOUT := [["1f6f78", "2f97a0", "56b9bd"], ["a8433a", "cf6450", "e58d74"], ["2f6b3f", "4f9a5c", "86c78a"], ["54468a", "7a69b5", "a093d4"]]

var doel := -1                         ## dit deurtje
var _deuren: Array = []                ## {letter, teken, klank, tekst, open: 0 tot 1, wil, schud, dier, kleur}
var _in := 0.0                         ## s sinds deze vier er zijn
var _zoekt := 0.0
var _mis := 0
var _weer := -1.0
var _over := -1.0                      ## s tot de volgende vier
var _praat := 0.0
var _was := ""
var _stip := Stipje.maak(Stipje.PLAAT, 0)

func klaarzetten() -> void:
	add_child(_stip)
	_nieuw()

## Alle klanken die er zijn: een letter die het kind kent met een klinkerteken dat het kent, als er een opname van is. {letter: [teken, ...]}
static func klanken() -> Dictionary:
	var tot := maxi(ver(), 10 if alles_open() else 0)
	var kent: Array = Staat.BEGIN[clampi(tot + 1, 1, Staat.BEGIN.size())]["tekens"]
	var uit := {}
	for l: String in ken(): if l != "alif":
		var hier := KLINKERS.filter(func(t: String) -> bool: return t in kent and ResourceLoader.exists("res://stem/ar/%s.ogg" % _klank(l, t)["hokjes"][0]["klank"]))
		if hier.size() >= 2: uit[l] = hier
	return uit
static func _klank(l: String, t: String) -> Dictionary: return Schrift.klank(l, false, t)
static func _maat_op_deur(s: Schrift, v: Rect2) -> int: return mini(s.past(Vector2(v.size.x - 26.0, v.size.y - 30.0) / PX), int(v.size.y / PX * 0.62))

func _nieuw() -> void:
	var er := klanken()
	if er.size() < 2: return
	var a := kies(er.keys())
	var delen := func(l: String) -> Array: return er[a].filter(func(t: String) -> bool: return t in er[l])      # de klinkertekens die ze allebei hebben: twee is genoeg
	var alle := er.keys().filter(func(l: String) -> bool: return l != a and delen.call(l).size() >= 2)
	var mag := alle.filter(func(l: String) -> bool: return aantal >= LIJKEN_NA or not lijken(l, a))
	var b := kies(mag if not mag.is_empty() else alle)
	var samen: Array = delen.call(b)
	samen.shuffle()
	var dieren := Staat.DIEREN.duplicate()
	dieren.shuffle()
	var kleur := randi() % HOUT.size()
	_deuren = []
	for l: String in [a, b]: for t: String in samen.slice(0, 2):
		var w := _klank(l, t)
		_deuren.append({"letter": l, "teken": t, "klank": w["hokjes"][0]["klank"], "tekst": w["latijn"], "w": w, "open": 0.0, "wil": 0.0, "schud": 0.0, "dier": dieren[_deuren.size()], "kleur": kleur})
	_deuren.shuffle()
	var klinker := kies(samen.slice(0, 2))
	doel = range(4).filter(func(i: int) -> bool: return _deuren[i]["klank"] != _was and _deuren[i]["teken"] == klinker).pick_random()
	_was = _deuren[doel]["klank"]
	_in = 0.0
	_zoekt = 0.0
	_mis = 0

func start() -> void: roep()
func stop() -> void: _weer = -1.0

func roep() -> void:
	if doel < 0: return
	_weer = -1.0
	_praat = 0.9
	Geluid.stem("ar/" + str(_deuren[doel]["klank"]))

func _bord_vak() -> Rect2:
	var m := bordje_maat("", str(_deuren[doel]["tekst"]))
	return Rect2(Vector2(vrij.get_center().x - m.x * 0.5, vrij.position.y + 12.0).round(), m)

## Deurtje i: twee naast elkaar, twee onder elkaar.
func _vak(i: int) -> Rect2:
	var top := vrij.position.y + 78.0
	var ruim := Vector2(minf(vrij.size.x, 560.0), vrij.end.y - top - 34.0)
	var stap := Vector2(ruim.x * 0.5, ruim.y * 0.5)
	var m := Vector2(minf(stap.x - 34.0, 210.0), 0.0)
	m.y = minf(stap.y - 26.0, m.x * 1.3)
	m.x = minf(m.x, m.y * 0.95)
	return Rect2((Vector2(vrij.get_center().x + (i % 2 - 0.5) * stap.x, top + (i / 2 + 0.5) * stap.y) - m * 0.5).round(), m.round())

func _gui_input(e: InputEvent) -> void:
	if not loopt or not Scherm.is_tik(e): return
	accept_event()
	tik(e.position)

func tik(p: Vector2) -> void:
	if doel < 0: return
	if _bord_vak().grow(12).has_point(p):
		_stip.hup()
		return roep()
	if _over > 0.0: return
	for i in _deuren.size(): if _vak(i).grow(12).has_point(p):
		var d: Dictionary = _deuren[i]
		if i == doel: _gaat_open(i)
		else:
			_mis += 1
			if _mis == 1:
				var goed: Dictionary = _deuren[doel]
				if d["letter"] != goed["letter"]: oefende(goed["letter"], false)
				if d["teken"] != goed["teken"]: oefende(goed["teken"], false)
			d["schud"] = 0.5
			Geluid.speel("klop", -8.0)
			Geluid.stem("ar/" + str(d["klank"]))
			_weer = 1.2
		return

func _gaat_open(i: int) -> void:
	var d: Dictionary = _deuren[i]
	if _mis == 0: for wat: String in ["letter", "teken"]: oefende(d[wat], zelf(_zoekt, _mis, HULP_S))
	d["wil"] = 1.0
	_over = OPEN_S
	_weer = -1.0
	_stip.doe("juich", 0.8)
	Geluid.speel("kast_open", -8.0)
	Geluid.speel("glinster", -6.0)
	Geluid.stem("ar/" + str(d["klank"]))
	_praat = 0.6
	spat(_vak(i).get_center(), 14)
	erbij.emit(_vak(i).get_center())

func _process(delta: float) -> void:
	var dt := minf(delta, 0.1)
	_t += dt
	_in += dt
	_praat = maxf(0.0, _praat - dt)
	loop_spat(dt)
	for d: Dictionary in _deuren:
		d["open"] = move_toward(d["open"], d["wil"], dt / 0.25) if not Hoofd.rust else d["wil"]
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
		elif _zoekt > HULP_S and fmod(_zoekt, 5.0) < dt: roep()
	_stip.position = Vector2(vrij.position.x + 52.0, vrij.position.y + 66.0)
	queue_redraw()

# ------------------------------------------------------------------ tekenen

func _draw() -> void:
	if vrij.size.y < 100.0: return
	var laat := clampf(deel, 0.0, 1.0) if haast else 0.0
	var muur := Color("f0cda4").lerp(Color("7d6590"), laat * 0.8)
	draw_rect(Rect2(Vector2.ZERO, size), muur)
	var lot := RandomNumberGenerator.new()
	lot.seed = 11
	for i in 34:                                             # hier en daar een steen in de muur
		var q := Vector2(lot.randf() * size.x, lot.randf() * size.y).snapped(Vector2(8, 8))
		draw_rect(Rect2(q, Vector2(lot.randi_range(12, 34), 10)), muur.darkened(lot.randf_range(0.03, 0.08)))
	draw_rect(Rect2(0, vrij.position.y + 66.0, size.x, 6), muur.darkened(0.22))      # de richel waar Stip op zit
	draw_rect(Rect2(0, vrij.position.y + 64.0, size.x, 3), muur.lightened(0.35))
	draw_rect(Rect2(0, vrij.end.y - 14.0, size.x, size.y), Color("a98a9c").lerp(Color("4a4068"), laat))
	draw_rect(Rect2(0, vrij.end.y - 14.0, size.x, 4), Color("c9afb8").lerp(Color("6a5c88"), laat))
	for i in _deuren.size(): _teken_deur(i, laat)
	if doel >= 0: teken_bordje(self, _bord_vak(), "", _t, _praat > 0.0, str(_deuren[doel]["tekst"]))
	if loopt and doel >= 0 and _over <= 0.0 and hulp(_zoekt, _mis, HULP_S): teken_hand(self, _vak(doel).get_center() + Vector2(0, _vak(doel).size.y * 0.22))
	teken_spat(self)

func _teken_deur(i: int, laat: float) -> void:
	var d: Dictionary = _deuren[i]
	var v := _vak(i)
	var k: Array = HOUT[d["kleur"]].map(func(s: String) -> Color: return Color(s))
	if d["schud"] > 0.0 and not Hoofd.rust: v.position.x += roundf(sin(d["schud"] * 44.0) * 4.0)
	if loopt and i == doel and _over <= 0.0 and hulp(_zoekt, _mis, HULP_S):
		draw_texture_rect(TekenLicht.gloed(), v.grow(30.0 + 5.0 * sin(_t * 5.0)), false, Color(1.0, 0.9, 0.45, 1.0))
	draw_rect(v.grow(9), Color("4b3f52"))                     # een stenen lijst
	draw_rect(v.grow(7), Color("cdbcc6").lerp(Color("85799c"), laat * 0.7))
	draw_rect(Rect2(v.position + Vector2(-7, -7), Vector2(v.size.x + 14.0, 3)), Color("efe4ea").lerp(Color("a99cc0"), laat * 0.7))
	draw_rect(Rect2(v.position + Vector2(-13, v.size.y + 5.0), Vector2(v.size.x + 26.0, 8)), Color("b7a3b0").lerp(Color("6f6388"), laat * 0.7))
	var open_: float = smoothstep(0.0, 1.0, d["open"])
	draw_rect(v, Color("3a2438"))
	if open_ > 0.0:                                           # warm licht, en wie er woont
		draw_rect(v.grow(-2), Color("ffd98a"))
		draw_rect(Rect2(v.position + Vector2(2, v.size.y * 0.62), Vector2(v.size.x - 4.0, v.size.y * 0.38 - 2.0)), Color("f0b45e"))
		var kop := Spelerplaatje.plaat(str(d["dier"]))
		if kop != null:
			var z := minf(v.size.x, v.size.y) * 0.86
			var op := (1.0 - open_) * z * 0.5 + 4.0 * sin(_t * 7.0) * float(not Hoofd.rust)
			var hier := Rect2((v.get_center() + Vector2(-z * 0.5, v.size.y * 0.5 - 2.0 - z + op)).round(), Vector2(z, z).round())
			var deel_ := clampf((v.end.y - 2.0 - hier.position.y) / hier.size.y, 0.0, 1.0)      # hij komt van onderen omhoog: wat nog onder het deurtje zit zie je niet
			if deel_ > 0.0: draw_texture_rect_region(kop.atlas, Rect2(hier.position, hier.size * Vector2(1.0, deel_)), Rect2(kop.region.position, kop.region.size * Vector2(1.0, deel_)))
	var breed := v.size.x * (1.0 - 0.86 * open_)              # het deurtje zwaait open, om zijn linkerkant
	var b := Rect2(v.position, Vector2(breed, v.size.y))
	if _in < 0.05 * i and not Hoofd.rust: return              # een nieuwe vier: ze vallen een voor een dicht
	draw_rect(b, k[0].darkened(0.3))
	draw_rect(b.grow(-2), k[1].lerp(k[0], 0.5 * open_ + laat * 0.25))
	if open_ < 0.5:
		var planken := 4
		for q in range(1, planken): draw_rect(Rect2(roundf(b.position.x + breed * q / planken), b.position.y + 2.0, 2, v.size.y - 4.0), k[0])
		draw_rect(Rect2(b.position + Vector2(2, 2), Vector2(breed - 4.0, 3)), k[2])
		var s := Schrift.van(d["w"])
		var tex := s.beeld(_maat_op_deur(s, v), "goud")
		var maat := Vector2(tex.get_size()) * PX * Vector2(1.0 - 0.86 * open_, 1.0)
		var bordje := Rect2(v.position + Vector2(9.0 * (breed / v.size.x), 12), Vector2(breed - 18.0 * (breed / v.size.x), v.size.y - 24.0))
		draw_rect(bordje, k[0].darkened(0.42))
		draw_rect(bordje.grow(-2), k[0].darkened(0.22))
		var hier := Rect2((b.get_center() - maat * 0.5).round(), maat)
		draw_rect(Rect2(bordje.position.x + 5.0, hier.position.y + s.lijn(_maat_op_deur(s, v)) * PX, bordje.size.x - 10.0, 2), k[0].darkened(0.22).lerp(Color("ffe9a8"), 0.38))      # de schrijflijn: da staat erop, ra zakt erdoorheen
		draw_texture_rect(tex, hier, false)
	draw_rect(Rect2(b.end.x - 9.0, b.get_center().y - 5.0, 6, 10), Color("ffd35a"))      # de knop

func vlakken() -> Dictionary:
	var uit := {}
	if doel >= 0: uit["bordje"] = _bord_vak()
	for i in _deuren.size(): uit["deurtje:%d" % i] = _vak(i)
	return uit
func stand() -> Dictionary: return {"doel": doel, "klanken": _deuren.map(func(d: Dictionary) -> String: return d["klank"]), "bezig": _over > 0.0}
