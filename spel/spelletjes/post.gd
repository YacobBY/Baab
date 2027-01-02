# SPDX-License-Identifier: GPL-3.0-or-later
extends Spelletje
## De post: Nabil heeft een pakje met een plaatje erop, en zegt welk woord dat is. Op elk huis hangt een bordje met een woord. Het kind leest de bordjes en tikt op het goede huis: het pakje vliegt erheen, het
## licht gaat aan, en het huis leest zijn bordje voor. Bij een ander huis zegt dat huis wie het wel is. Eerst zijn er twee huizen, later vier, en dan staan er ook woorden bij die op elkaar lijken.

const HULP_S := 8.0
const KLAAR_S := 1.3                   ## s: zo lang brandt het licht voor het volgende pakje komt
const VLIEG_S := 0.45
const VAAG := ["vraagteken", "vraaguitroep", "pijlen", "pijlomhoog", "hij", "zij", "dieren", "potenvast", "doosin", "opdeplank", "goudenpuntje", "lijn", "bolletjes", "kaartje"]      ## wat er op zo'n plaatje staat zegt niet welk woord het is
const HUIZEN := [["e0a583", "a34f45"], ["8fb7c9", "3f6f8c"], ["d9b46a", "8a5a2c"], ["b7a0d0", "6a4f8c"]]      ## muur, dak

var doel := ""
var _huizen: Array = []                ## {woord, kleur, schud, aan}
var _goed := -1                        ## dit huis is het
var _in := 0.0                         ## s sinds dit pakje er is
var _vlucht := -1.0                    ## s sinds het pakje wegvloog
var _zoekt := 0.0
var _mis := 0
var _weer := -1.0
var _praat := 0.0
var _gehad: Array = []

## Dezelfde woorden als op de boot, en ook de korte van twee letters: hier hoeft het kind ze alleen te lezen.
static func woorden() -> Array: return load("res://spelletjes/boot.gd").woorden(2).filter(func(w: String) -> bool: return not str(Woorden.woord(w)["plaatje"]) in VAAG)

func klaarzetten() -> void: _nieuw()

func _nieuw() -> void:
	var alle := woorden()
	var mag := alle.filter(func(w: String) -> bool: return not w in _gehad)
	if mag.is_empty():
		_gehad = [doel]
		mag = alle.filter(func(w: String) -> bool: return w != doel)
	doel = load("res://spelletjes/boot.gd")._kies_woord(mag)
	_gehad.append(doel)
	var ander := anderen(doel)
	ander.shuffle()
	if aantal >= 5: ander.sort_custom(func(a: String, b: String) -> bool: return _samen(a) > _samen(b))      # eerst wat er het meest op lijkt
	var n := mini(2 if aantal < 3 else 3 if aantal < 8 else 4, ander.size() + 1)
	var ws: Array = [doel] + ander.slice(0, n - 1)
	ws.shuffle()
	var kleur := randi() % HUIZEN.size()
	_huizen = []
	for w: String in ws: _huizen.append({"woord": w, "kleur": (kleur + _huizen.size()) % HUIZEN.size(), "schud": 0.0, "aan": 0.0})
	_goed = ws.find(doel)
	_in = 0.0
	_vlucht = -1.0
	_zoekt = 0.0
	_mis = 0

## Wat er op de andere huizen mag staan. Twee woorden met hetzelfde plaatje kan niet: dan is er geen goed huis.
static func anderen(bij: String) -> Array:
	var plaatje := str(Woorden.woord(bij)["plaatje"])
	return woorden().filter(func(w: String) -> bool: return w != bij and str(Woorden.woord(w)["plaatje"]) != plaatje)

## Zoveel letters heeft dit woord samen met het woord op het pakje, met een klein beetje toeval.
func _samen(w: String) -> float:
	var ls := func(q: String) -> Array: return Woorden.woord(q)["letters"].map(func(l: Dictionary) -> String: return l["wie"])
	var hier: Array = ls.call(doel)
	var n := 0.0
	for l: String in ls.call(w): if l in hier:
		hier.erase(l)
		n += 1.0
	return n + (hash(w + doel) % 100) / 101.0

func start() -> void: roep()
func stop() -> void: _weer = -1.0

func _zeg_woord(w: String) -> void: Geluid.stem("ar/woord_" + Woorden.id(Woorden.woord(w)))
func roep() -> void:
	if doel == "": return
	_weer = -1.0
	_praat = 1.0
	_zeg_woord(doel)

# ------------------------------------------------------------------ waar alles staat

func _straat() -> float: return vrij.position.y + clampf(vrij.size.y * 0.28, 132.0, 210.0)
func _pakje() -> Rect2:
	var z := minf(_straat() - vrij.position.y - 34.0, 132.0)
	return Rect2((Vector2(vrij.get_center().x + 24.0, _straat() - 14.0 - z)).round(), Vector2(z * 1.12, z).round())
func _nabil() -> Rect2:
	var z := minf(_straat() - vrij.position.y - 22.0, 150.0)
	return Rect2(Vector2(vrij.get_center().x - z - 4.0, _straat() - z + 2.0).round(), Vector2(z, z).round())

## Huis i: naast elkaar en onder elkaar, twee op een rij.
func _huis(i: int) -> Rect2:
	var n := _huizen.size()
	var rijen := ceili(n / 2.0)
	var top := _straat() + 8.0
	var ruim := Vector2(minf(vrij.size.x, 600.0), vrij.end.y - top - 14.0)
	var stap := Vector2(ruim.x * 0.5, minf(ruim.y / rijen, 270.0))
	var in_rij := 1 if n % 2 == 1 and i == n - 1 else 2
	var m := Vector2(minf(stap.x - 16.0, 260.0), stap.y - 14.0)
	var x := vrij.get_center().x + ((i % 2 - 0.5) * stap.x if in_rij == 2 else 0.0)
	return Rect2(Vector2(x - m.x * 0.5, top + (ruim.y - rijen * stap.y) * 0.5 + (i / 2) * stap.y + 10.0).round(), m.round())
func _bordje(v: Rect2) -> Rect2: return Rect2(v.position + Vector2(8.0, v.size.y * 0.3), Vector2(v.size.x - 16.0, v.size.y * 0.42)).abs()

func _gui_input(e: InputEvent) -> void:
	if not loopt or not Scherm.is_tik(e): return
	accept_event()
	tik(e.position)

func tik(p: Vector2) -> void:
	if _vlucht >= 0.0: return
	if _pakje().grow(10).has_point(p) or _nabil().has_point(p): return roep()
	for i in _huizen.size(): if _huis(i).grow(4).has_point(p):
		var h: Dictionary = _huizen[i]
		if i == _goed:
			if _mis == 0: for l: Dictionary in Woorden.woord(doel)["letters"]: if l["wie"] in ken(): oefende(l["wie"], zelf(_zoekt, _mis, HULP_S))
			_vlucht = 0.0
			_weer = -1.0
			Geluid.speel("zwiep", -6.0)
		else:
			_mis += 1
			h["schud"] = 0.5
			Geluid.speel("klop", -8.0)
			_zeg_woord(h["woord"])
			_weer = 1.6
		return

func _process(delta: float) -> void:
	var dt := minf(delta, 0.1)
	_t += dt
	_in += dt
	_praat = maxf(0.0, _praat - dt)
	loop_spat(dt)
	for h: Dictionary in _huizen: h["schud"] = maxf(0.0, h["schud"] - dt)
	if _vlucht >= 0.0:
		var was := _vlucht
		_vlucht += dt if not Hoofd.rust else 1.0
		if was < VLIEG_S and _vlucht >= VLIEG_S:
			_huizen[_goed]["aan"] = 1.0
			Geluid.speel("lantaarn", -4.0)
			Geluid.speel("glinster", -6.0)
			_zeg_woord(doel)
			var m := _huis(_goed).get_center()
			spat(m, 16)
			erbij.emit(m)
		if _vlucht >= VLIEG_S + KLAAR_S and loopt:
			_nieuw()
			Geluid.speel("zwiep", -12.0)
			roep()
	elif loopt:
		_zoekt += dt
		if _weer > 0.0:
			_weer -= dt
			if _weer <= 0.0: roep()
		elif _zoekt > HULP_S and fmod(_zoekt, 6.0) < dt: roep()
	queue_redraw()

# ------------------------------------------------------------------ tekenen

func _draw() -> void:
	if vrij.size.y < 100.0: return
	var laat := clampf(deel, 0.0, 1.0) if haast else 0.0
	var top := _straat()
	var lucht := [Color("8ccbe8"), Color("a8daee"), Color("c6e8ee"), Color("fbe6cf")]
	var avond := [Color("3d4a86"), Color("66589a"), Color("a86a94"), Color("e58f7e")]
	for i in 4: draw_rect(Rect2(0, floorf(top * i / 4.0), size.x, ceilf(top / 4.0) + 1.0), (lucht[i] as Color).lerp(avond[i], laat))
	for i in 7:                                              # de stad in de verte
		var b := size.x / 7.0
		var h := 26.0 + (i * 37 % 34)
		draw_rect(Rect2(i * b, top - h, b + 1.0, h), Color("e9c4a6").lerp(Color("6b5688"), laat * 0.9))
		for k in 3: draw_rect(Rect2(i * b - 2.0 + k * 5.0, top - h - 3.0 - k * 3.0, b + 4.0 - k * 10.0, 3), Color("c77f6a").lerp(Color("5a4478"), laat * 0.9))
	draw_rect(Rect2(0, top, size.x, size.y - top), Color("cbb59a").lerp(Color("5d5074"), laat))
	draw_rect(Rect2(0, top, size.x, 5), Color("efdcc2").lerp(Color("7d6c92"), laat))
	for i in 40: draw_rect(Rect2(fmod(i * 97.0, size.x), top + 14.0 + fmod(i * 61.0, size.y - top), 14 + i % 3 * 6, 6), Color(0.35, 0.25, 0.3, 0.07))
	for i in _huizen.size(): _teken_huis(i, laat)
	var n := _nabil()
	var kop := Spelerplaatje.plaat("olifant")
	if kop != null: draw_texture_rect(kop, Rect2(n.position + Vector2(0, roundf(3.0 * sin(_t * 9.0)) if _praat > 0.0 and not Hoofd.rust else 0.0), n.size), false)
	_teken_pakje()
	if loopt and _vlucht < 0.0 and hulp(_zoekt, _mis, HULP_S): teken_hand(self, _huis(_goed).get_center() + Vector2(0, _huis(_goed).size.y * 0.3))
	teken_spat(self)

func _teken_pakje() -> void:
	var q := _pakje()
	if _vlucht >= VLIEG_S: return
	var s := 1.0
	var m := q.get_center() + Vector2(0, 0.0 if Hoofd.rust else roundf(3.0 * sin(_t * 2.2)) - 40.0 * (1.0 - smoothstep(0.0, 0.25, _in)))
	if _vlucht >= 0.0:
		var e := smoothstep(0.0, 1.0, _vlucht / VLIEG_S)
		m = m.lerp(_huis(_goed).get_center() + Vector2(0, _huis(_goed).size.y * 0.3), e) - Vector2(0, sin(e * PI) * 50.0)
		s = lerpf(1.0, 0.3, e)
	draw_set_transform(m, 0.0, Vector2(s, s))
	var r := Rect2(-q.size * 0.5, q.size)
	draw_rect(r.grow(2), Color("5f3d22"))
	draw_rect(r, Color("c99a62"))
	draw_rect(Rect2(r.position, Vector2(r.size.x, 5)), Color("e2bd8a"))
	draw_rect(r.grow(-9), Color("3a2f5c"))                    # een donkere sticker: daar is het plaatje van licht goed op te zien
	draw_rect(Rect2(-5, r.position.y, 10, 9), Color("d9665a"))
	draw_rect(Rect2(-5, r.end.y - 9.0, 10, 9), Color("d9665a"))
	var plaat := Platen.plaat("licht", str(Woorden.woord(doel)["plaatje"]))
	if plaat != null:
		var maat := plaat.maat()
		var k := minf((r.size.x - 22.0) / maat.x, (r.size.y - 22.0) / maat.y)
		draw_texture_rect(plaat.tex, Rect2((-maat * k * 0.5).round(), (maat * k).round()), false)
	draw_set_transform(Vector2.ZERO)

func _teken_huis(i: int, laat: float) -> void:
	var h: Dictionary = _huizen[i]
	var v := _huis(i)
	if h["schud"] > 0.0 and not Hoofd.rust: v.position.x += roundf(sin(h["schud"] * 44.0) * 4.0)
	var op := smoothstep(0.0, 0.2, _in - i * 0.06) if not Hoofd.rust else 1.0      # ze komen een voor een
	if op <= 0.0: return
	v.position.y += roundf((1.0 - op) * 24.0)
	if loopt and i == _goed and _vlucht < 0.0 and hulp(_zoekt, _mis, HULP_S): draw_texture_rect(TekenLicht.gloed(), v.grow(26.0 + 5.0 * sin(_t * 5.0)), false, Color(1.0, 0.9, 0.45, 1.0))
	var muur := Color(HUIZEN[h["kleur"]][0]).lerp(Color("4a3f6a"), laat * 0.45)
	var dak := Color(HUIZEN[h["kleur"]][1]).lerp(Color("2f2648"), laat * 0.45)
	var hoog := roundf(v.size.y * 0.24)
	var treden := maxi(3, int(hoog / 8.0))
	for k in treden:                                         # een puntdak, in treden
		var b := v.size.x + 6.0 - (treden - 1 - k) * (v.size.x * 0.62 / treden)
		draw_rect(Rect2(roundf(v.get_center().x - b * 0.5), v.position.y + k * hoog / treden, roundf(b), ceilf(hoog / treden)), dak if k % 2 == 0 else dak.lightened(0.08))
	var lijf := Rect2(v.position.x + 4.0, v.position.y + hoog, v.size.x - 8.0, v.size.y - hoog)
	draw_rect(lijf, muur.darkened(0.35))
	draw_rect(lijf.grow_individual(-2, 0, -2, -2), muur)
	var bord := _bordje(v)
	# de deur met zijn brievenbus, onder het bordje
	var d := Vector2(minf(v.size.x * 0.26, 52.0), v.end.y - bord.end.y - 8.0)
	var deur := Rect2(Vector2(v.get_center().x - d.x * 0.5, v.end.y - d.y).round(), d.round())
	draw_rect(deur.grow_individual(3, 3, 3, 0), Color("4b3f52"))
	draw_rect(deur, Color("ffe6a0") if h["aan"] > 0.0 else Color("2f7f8a").lerp(Color("234a66"), laat * 0.6))
	if h["aan"] <= 0.0: draw_rect(Rect2(deur.get_center() - Vector2(9, 3), Vector2(18, 5)), Color("ffd35a"))
	for kant: float in [-1.0, 1.0]:                          # en twee raampjes ernaast
		var r := Rect2(Vector2(v.get_center().x + kant * v.size.x * 0.3 - 13.0, deur.position.y + 4.0).round(), Vector2(26, maxf(10.0, minf(26.0, d.y - 14.0))))
		draw_rect(r.grow(2), Color("4b3f52"))
		draw_rect(r, Color("ffe6a0") if h["aan"] > 0.0 else Color("8fb3cc").lerp(Color("2b3560"), laat))
		draw_rect(Rect2(r.get_center().x - 1.0, r.position.y, 2, r.size.y), Color("4b3f52"))
	if h["aan"] > 0.0: draw_texture_rect(TekenLicht.gloed(), v.grow(18.0), false, Color(1.0, 0.85, 0.45, 0.6))
	for q: Array in [[0.0, "4d3428"], [2.0, "b07c4c"], [4.0, "8a5a35"], [6.0, "a8713f"]]: draw_rect(bord.grow(-q[0]), Color(q[1]))
	var s := Schrift.woord(str(h["woord"]))
	var tex := s.beeld(s.past((bord.size - Vector2(22, 16)) / PX), "goud")
	draw_texture_rect(tex, Rect2((bord.get_center() - Vector2(tex.get_size()) * PX * 0.5).round(), Vector2(tex.get_size()) * PX), false)

func vlakken() -> Dictionary:
	var uit := {"pakje": _pakje()}
	for i in _huizen.size(): uit["huis:%d" % i] = _huis(i)
	return uit
func stand() -> Dictionary: return {"doel": _goed, "woord": doel, "huizen": _huizen.map(func(h: Dictionary) -> String: return h["woord"]), "bezig": _vlucht >= 0.0}
