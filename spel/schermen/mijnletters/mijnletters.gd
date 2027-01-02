# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Mijn letters: Hoofd.nu.ga("mijnletters"), van het kiesscherm van de spelletjes. Alle letters die het kind kent staan op een heuvel. Wie lang niet geschreven of geoefend is, is in slaap gevallen
## (Spelletje.wakker). Een tik op een slaper, en het kind schrijft hem: dan wordt hij wakker, en wordt het een stukje lichter. Is iedereen wakker, dan is het dag, en dansen ze. Hier is geen tijd, en
## niemand valt in slaap waar het kind bij is. Zo komt elke letter op tijd terug, ook als een kind een week niet speelde.

signal _beeld()                        ## elk beeld. Wie hierop wacht houdt vanzelf op als dit weg is
const BOVEN := 64.0                    ## eenheden: de knop terug
const ONDER := 84.0                    ## en Stip op haar heuvel

var schrijft := ""                     ## deze letter is het kind nu aan het schrijven
var vlak: TekenVlak
var _kent: Array = []
var _figuren := {}                     ## letter -> LetterFiguur
var _licht := 0.0                      ## 0 = nacht, 1 = dag; loopt achter `_deel()` aan
var _t := 0.0
var _beurt := 0
var _stip := Stipje.maak(Stipje.PLAAT, 0)
var _ballon := Ballon.maak("", 0.3, false)
var _terug := Paneel.Knopje.maak("terug", "terug")
var _voor := Control.new()             ## het schrijven, over alles heen
var _spat: Array = []

func begin(_g: Dictionary) -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	Geluid.sfeer("")
	_kent = Spelletje.ken()
	_licht = _deel()
	add_child(_stip)
	add_child(_ballon)
	_ballon.mouse_filter = Control.MOUSE_FILTER_IGNORE         # een tik op de ballon is voor wat eronder staat
	_ballon.hide()
	_voor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_voor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_voor)
	_voor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_voor.draw.connect(_teken_voor)
	_terug.pressed.connect(func() -> void:
		Geluid.speel("tik")
		terug())
	add_child(_terug)
	resized.connect(_leg)
	_leg()
	_zet_neer()
	_zeg("letters_wakker" if _slapers().is_empty() else "letters_slapen")

func _slapers() -> Array: return _kent.filter(func(l: String) -> bool: return not Spelletje.wakker(l))
func _deel() -> float: return 1.0 - _slapers().size() / float(maxi(1, _kent.size()))

# ------------------------------------------------------------------ waar alles staat

func _kol() -> int:
	var v := veilig()
	var ruim_ := Vector2(v.size.x - 12.0, v.size.y - BOVEN - ONDER)
	var beste := 3
	var groot := 0.0
	for k in range(3, 8):
		var z := minf(ruim_.x / k, ruim_.y / ceilf(_kent.size() / float(k)))
		if z > groot + 0.5:
			groot = z
			beste = k
	return beste

## Het vak van letter i: van rechts naar links, zoals je leest.
func vak(i: int) -> Rect2:
	var v := veilig()
	var kol := _kol()
	var rijen := ceili(_kent.size() / float(kol))
	var stap := Vector2(minf((v.size.x - 12.0) / kol, 130.0), minf((v.size.y - BOVEN - ONDER) / rijen, 130.0))
	var rij := i / kol
	var in_rij := mini(kol, _kent.size() - rij * kol)
	var m := Vector2(v.get_center().x - (i % kol - (in_rij - 1) * 0.5) * stap.x, v.position.y + BOVEN + (v.size.y - BOVEN - ONDER - rijen * stap.y) * 0.5 + (rij + 0.5) * stap.y)
	return Rect2(m - stap * 0.5, stap)

func _leg() -> void:
	var v := veilig()
	_terug.position = v.position + Vector2(8, 8)
	_stip.position = Vector2(v.position.x + 48.0, v.end.y - 14.0).round()
	for i in _kent.size(): if _figuren.has(_kent[i]): _figuren[_kent[i]].position = vak(i).get_center().round()
	if is_instance_valid(vlak): _leg_vlak()
	queue_redraw()

## Een letter uitrekenen duurt op een trage telefoon even: dus een voor een, elk beeld een.
func _zet_neer() -> void:
	for i in _kent.size():
		var l: String = _kent[i]
		var q := vak(i)
		var k := Schrijver.kader(Schrijver.romp(l + "_los") + [Schrijver.puntjes(l + "_los")]).size
		var f := LetterFiguur.maak(l, roundf(minf(minf(q.size.y * 0.6 / maxf(k.y, 60.0), q.size.x * 0.68 / maxf(k.x, 60.0)) * 102.0, 62.0)))
		f.position = q.get_center().round()
		f.vrij_boven = q.size.y * 0.5
		_figuren[l] = f
		_zet_stand(l)
		add_child(f)
		move_child(f, 0)
		if not Hoofd.rust: await _beeld

func _zet_stand(l: String) -> void:
	var w := Spelletje.wakker(l)
	_figuren[l].slaapt = not w
	_figuren[l].goud = w

# ------------------------------------------------------------------ wat het kind doet

func _gui_input(e: InputEvent) -> void:
	if not is_tik(e): return
	accept_event()
	tik(e.position)

func tik(p: Vector2) -> void:
	if schrijft != "": return
	for i in _kent.size(): if vak(i).has_point(p) and _figuren.has(_kent[i]):
		var l: String = _kent[i]
		if Spelletje.wakker(l):
			Geluid.stem("ar/" + Woorden.naam_van("naam_" + l))
			_figuren[l].doe(LetterFiguur.EIGEN.get(l, "stuiter"))
		else: _schrijf(l)
		return

func _schrijf(l: String) -> void:
	_beurt += 1
	_ballon.hide()
	_stip.doe("rust", 0.0)
	schrijft = l
	Geluid.speel("tik")
	vlak = TekenVlak.new()
	vlak.stijl = "nacht"
	vlak.kent = PackedStringArray(_kent)
	_voor.add_child(vlak)
	vlak.klaar.connect(_geschreven)
	_leg_vlak()
	vlak.vraag(l, "los", ["gleuf", "pijlen", "hoofd"][Staat.trede(l)])
	_voor.queue_redraw()
	Geluid.stem("ar/" + Woorden.naam_van("naam_" + l))

func _bord_vak() -> Rect2:
	var v := veilig()
	var m := Spelletje.bordje_maat(schrijft)
	return Rect2(Vector2(v.get_center().x - m.x * 0.5, v.position.y + 78.0).round(), m)
func _leg_vlak() -> void:
	var v := veilig()
	var b := minf(v.size.x - 16.0, 520.0)
	var h := minf(b * 1.15, v.size.y - 78.0 - 60.0 - 12.0)
	vlak.size = Vector2(b, h).round()
	vlak.position = Vector2(v.get_center().x - b * 0.5, v.position.y + 78.0 + 60.0).round()
	vlak.vandaan = global_position + Vector2(size.x * 0.5, v.position.y + 20.0)

func _geschreven(u: Dictionary) -> void:
	var l := schrijft
	Staat.schreef(str(u["letter"]), str(u["hulp"]))
	Spelletje.maak_wakker(l, str(u["hulp"]))
	Staat.bewaar()
	_sluit()
	_zet_stand(l)
	_figuren[l].doe("stuiter")
	Geluid.speel("glinster", -3.0)
	Geluid.stem("ar/" + Woorden.naam_van("naam_" + l))
	for i in 16: _spat.append({"p": _figuren[l].position, "v": Vector2.from_angle(i * TAU / 16.0) * randf_range(60, 130), "t": 0.0})
	if _slapers().is_empty(): _feest()

func _sluit() -> void:
	schrijft = ""
	if is_instance_valid(vlak): vlak.queue_free()
	vlak = null
	_voor.queue_redraw()

## Iedereen is wakker: het is dag.
func _feest() -> void:
	await _wacht(0.9)
	Geluid.speel("vondst")
	_stip.doe("juich", 2.0)
	for l: String in _kent: if _figuren.has(l):
		_figuren[l].doe("zwaai")
		await _wacht(0.05)
	_zeg("letters_wakker")

func _wacht(s: float) -> void:
	var t := 0.0
	while t < s:
		await _beeld
		t += get_process_delta_time() if not Hoofd.rust else s

func terug() -> bool:
	if schrijft != "":                                       # eerst het schrijven weg: de letter slaapt gewoon verder
		_sluit()
		return true
	Geluid.zwijg()
	Hoofd.nu.ga("spelletjes")
	return true

func _zeg(id: String) -> void:
	_beurt += 1
	var b := _beurt
	_ballon.show()
	_ballon.pas(Zinnen.tekst(id), minf(size.x - 120.0, 250.0))
	_ballon.position = Vector2(84.0, minf(_stip.position.y - 34.0 - _ballon.size.y * 0.5, veilig().end.y - 8.0 - _ballon.size.y)).round()
	_stip.doe("praat", INF)
	var klaar_ := [false]
	var af := func(uit: String) -> void: if uit == "nl/" + id: klaar_[0] = true
	Geluid.stem_klaar.connect(af)
	Geluid.stem("nl/" + id)
	var t := 0.0
	while not klaar_[0] and t < 8.0:
		await _beeld
		if b != _beurt: break
		t += get_process_delta_time()
	Geluid.stem_klaar.disconnect(af)
	if b != _beurt: return
	_stip.doe("rust", 0.0)
	_ballon.hide()

func _process(delta: float) -> void:
	_beeld.emit()
	var dt := minf(delta, 0.1)
	_t += dt
	_licht = move_toward(_licht, _deel(), dt * 0.4) if not Hoofd.rust else _deel()
	for q: Dictionary in _spat:
		q["t"] += dt
		q["p"] += q["v"] * dt
	_spat = _spat.filter(func(q: Dictionary) -> bool: return q["t"] < 0.7)
	queue_redraw()
	if schrijft != "" or not _spat.is_empty(): _voor.queue_redraw()

# ------------------------------------------------------------------ tekenen

func _draw() -> void:
	var v := veilig()
	var nacht := [Color("1d2050"), Color("2b2c66"), Color("3d3a7c"), Color("544a8e"), Color("6d5a9c")]
	var dag := [Color("7cc3e6"), Color("9ad3ec"), Color("bfe4ef"), Color("fbe9cf"), Color("ffd9a8")]
	for i in 5: draw_rect(Rect2(0, floorf(size.y * i / 5.0), size.x, ceilf(size.y / 5.0) + 1.0), (nacht[i] as Color).lerp(dag[i], _licht))
	for i in 44:                                             # de sterren gaan een voor een uit
		var a := clampf(1.6 - _licht * 2.4 - (i % 9) * 0.07, 0.0, 1.0) * (0.55 + 0.35 * sin(_t * 1.8 + i * 1.7))
		if a > 0.0: draw_rect(Rect2(fmod(i * 137.0, size.x), fmod(i * 89.0, size.y * 0.8), 3, 3), Color(1, 0.96, 0.78, a))
	var o := v.end.y - 58.0
	if _licht > 0.02:                                        # de zon komt op achter de heuvel
		var z := SpelBeeld.zon()
		var g := Vector2(z.get_size()) * 5.0
		draw_texture_rect(TekenLicht.gloed(), Rect2(Vector2(size.x * 0.78, o - 70.0 * _licht) - g, g * 2.0), false, Color(1.0, 0.85, 0.5, 0.7 * _licht))
		draw_texture_rect(z, Rect2((Vector2(size.x * 0.78, o + 60.0 - 100.0 * _licht) - g * 0.5).round(), g), false)
	var gras := Color("2c4a58").lerp(Color("7fbf6a"), _licht)
	for x in range(0, int(size.x) + 8, 8):
		var y := roundf(o + 10.0 * sin(x * 0.011 + 0.6) + 4.0 * sin(x * 0.031))
		draw_rect(Rect2(x, y, 8, size.y - y), gras)
		draw_rect(Rect2(x, y, 8, 4), gras.lightened(0.22))
	for i in _kent.size():                                   # een wolkje onder elke letter; en zzz bij wie slaapt
		var q := vak(i)
		var m := q.get_center() + Vector2(0, q.size.y * 0.36)
		var b := q.size.x * 0.32
		for k: Array in [[-b, 0.0, b * 2.0, 8.0], [-b * 0.7, -5.0, b * 1.4, 6.0], [-b * 0.8, 7.0, b * 1.6, 4.0]]: draw_rect(Rect2((m + Vector2(k[0], k[1])).round(), Vector2(k[2], k[3]).round()), Color("5d5a9a").lerp(Color("fffaf2"), _licht * 0.8))
		if _figuren.has(_kent[i]) and _figuren[_kent[i]].slaapt: for k in 3:
			var e := fmod(_t * 0.45 + k / 3.0 + i * 0.21, 1.0) if not Hoofd.rust else 0.25 + k * 0.25
			var p := q.get_center() + Vector2(q.size.x * 0.24 + e * 12.0 + 3.0 * sin(e * 9.0), -q.size.y * (0.14 + 0.3 * e))
			_z(p.round(), 2.0 if k % 2 == 0 else 3.0, Color(1, 1, 1, 0.85 * sin(e * PI)))

func _z(p: Vector2, s: float, kleur: Color) -> void:
	for q: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(2, 0), Vector2(3, 0), Vector2(2, 1), Vector2(1, 2), Vector2(0, 3), Vector2(1, 3), Vector2(2, 3), Vector2(3, 3)]: draw_rect(Rect2(p + q * s, Vector2(s, s)), kleur)

func _teken_voor() -> void:
	if schrijft != "":
		_voor.draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.07, 0.2, 0.72))
		Spelletje.teken_bordje(_voor, _bord_vak(), schrijft, _t, Geluid.praat())
	for q: Dictionary in _spat:
		var r: float = 6.0 * (1.0 - q["t"] / 0.7) + 1.0
		_voor.draw_rect(Rect2((q["p"] - Vector2(r, r) * 0.5).round(), Vector2(r, r).ceil()), Color("ffe07a"))

func stand() -> Dictionary: return {"mijnletters": {"slapen": _slapers(), "schrijft": schrijft, "er": _figuren.size()}}
func vlakken() -> Dictionary:
	var uit := {}
	if schrijft == "":
		for i in _kent.size(): if _figuren.has(_kent[i]): uit["letter:" + str(_kent[i])] = vak(i).grow(-6.0)
	elif is_instance_valid(vlak):
		var pen := vlak.vlakken()
		for k: String in pen: uit[k] = Rect2(pen[k].position + vlak.position, pen[k].size)
	return uit
