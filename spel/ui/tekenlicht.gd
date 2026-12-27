# SPDX-License-Identifier: GPL-3.0-or-later
class_name TekenLicht
extends RefCounted
## Het licht van het tekenvlak (ui/tekenvlak.gd): de plaatjes, de lijn van licht, de lichtjes die aanvliegen, en de sterren.
##   TekenLicht.goud("baa_los", 40.0)      de gouden letter als plaatje; roep hem aan als TekenVlak.plaat()
## Alles is getekend in kunstpixels: teken een plaatje PX keer zo groot.

const PX := PixelVak.PX
const DIK := 10.5                      ## halve dikte van de gouden letter, in letterhonderdsten
const GAT := 1.12                      ## een puntje is iets dikker dan de letter
const GOUD := {"rand": Color("b5611c"), "diep": Color("f09924"), "vol": Color("ffcc4d"), "licht": Color("ffec99"), "glans": Color("ffffff")}      ## dezelfde kleuren als in tekenvlak.gdshader
const LICHT := [Color("d9861c"), Color("ffc94d"), Color("ffe99a"), Color("fffdf0")]      ## een lichtje, van de rand naar het midden
const STER := [Color("ffffff"), Color("ffffff"), Color("fff0b8"), Color("ffdc7a"), Color("ffc14a")]
const GROEN := [Color("23482a"), Color("6cc05a"), Color("a9e88c")]

## Zo dik is dit teken, in letterhonderdsten: de oe-krul is dunner, anders loopt zijn lus dicht.
static func dik(teken: String) -> float: return Streken.DIK_KRUL if Schrijver.letter(teken) in Streken.FIJN_TEKEN else DIK

# ------------------------------------------------------------------ plaatjes, elk een keer gemaakt

# Er wordt gerekend met beelden in het geheugen, en pas wat klaar is gaat naar de grafische kaart. Een beeld daar weer uit teruglezen kost in de browser zoveel tijd dat het
# spel er steeds even van stilstond: dat gebeurt hier dus niet meer.
static var _goud := {}
static func goud(teken: String, hoog := 40.0, lichtjes := true) -> ImageTexture:
	var sleutel := "%s %d %s" % [teken, hoog, lichtjes]
	if not _goud.has(sleutel): _goud[sleutel] = ImageTexture.create_from_image(goud_beeld(teken, hoog, lichtjes))
	return _goud[sleutel]

static func goud_beeld(teken: String, hoog := 40.0, lichtjes := true) -> Image:
	var s := hoog / 100.0 / PX
	var gaten := Schrijver.puntjes(teken)
	var r := maxi(2, roundi(dik(teken) * s))
	var rond := maxi(2, roundi(DIK * GAT * s))
	var om := int(r <= 3)                                  # klein getekend krijgt een puntje ook een rand, en blijft het los van de letter en van elkaar: juist het puntje telt
	if om == 1 and gaten.size() > 1:
		var m := Schrijver.kader([gaten]).get_center()
		var ruim := maxf(1.0, (2.0 * (rond + om) + 2.0) / s / gaten[0].distance_to(gaten[1]))
		for i in gaten.size(): gaten[i] = m + (gaten[i] - m) * ruim
	var op := -1.0 if not gaten.is_empty() and Schrijver.staat_boven(teken, gaten[0], Schrijver.romp(teken)) else 1.0
	for keer in 16:
		if Array(gaten).all(func(g: Vector2) -> bool: return Schrijver.romp(teken).all(func(l: PackedVector2Array) -> bool: return g.distance_to(dichtst(g, l)) >= (r + rond + om + 1.5) / s)): break
		for i in gaten.size(): gaten[i].y += op / s
	var k := Schrijver.kader(Schrijver.romp(teken) + ([gaten] if not gaten.is_empty() else [])).grow(DIK * GAT + 3.0 / s)
	var beeld := Image.create_empty(ceili(k.size.x * s), ceili(k.size.y * s), false, Image.FORMAT_RGBA8)
	var fijn := PackedVector2Array()
	for l in Schrijver.romp(teken): for p in Schrijver.verdeel(l, maxi(2, roundi(Schrijver.lengte(l) * s))): fijn.append((p - k.position) * s)
	for q: Array in [[r, "rand", 0, 0], [r - 1, "diep", 0, 0], [r - 2, "vol", 0, -1], [r / 2 - 1, "licht", -r / 6, -r / 4]].slice(0, 4 if r > 5 else 3):
		for p in fijn: _stempel(beeld, q[0], GOUD[q[1]], Vector2i(p) + Vector2i(q[2], q[3]))
	var lot := RandomNumberGenerator.new()
	lot.seed = 7
	for p in fijn:                                         # hier en daar een sprankje
		var q := Vector2i(p) + Vector2i(lot.randi_range(-r / 2, r / 2), lot.randi_range(-r / 2, r / 2))
		if lot.randf() < (0.25 if r > 5 else 0.05) and beeld.get_pixelv(q).a > 0.0: beeld.set_pixelv(q, GOUD["glans"])
	if lichtjes and om == 1: for g in gaten: _stempel(beeld, rond + 1, GOUD["rand"], Vector2i((g - k.position) * s))
	if lichtjes: for g in gaten: _stempel_licht(beeld, rond, [1.0, 0.8, 0.55, 0.2], Vector2i((g - k.position) * s))      # niet te wit: het komt ook op een licht vlak
	return beeld

static func dichtst(p: Vector2, l: PackedVector2Array) -> Vector2:
	var best := l[0]
	for q in l: if q.distance_squared_to(p) < best.distance_squared_to(p): best = q
	return best

static var _schijven := {}
static func _stempel(op: Image, r: int, kleur: Color, p: Vector2i) -> void:
	r = maxi(r, 1)
	var sleutel := [r, kleur]
	if not _schijven.has(sleutel): _schijven[sleutel] = Schrift.schijf(r, kleur)
	op.blend_rect(_schijven[sleutel], Rect2i(0, 0, r * 2 + 1, r * 2 + 1), p - Vector2i(r, r))

static func _stempel_licht(op: Image, r: int, delen: Array, p: Vector2i) -> void: for i in 4: if r * delen[i] >= 0.8: _stempel(op, roundi(r * delen[i]), LICHT[i], p)

static var _bolletjes := {}
## Een lichtje van straal r: warm licht, wit in het midden.
static func bolletje(r: int) -> ImageTexture:
	if not _bolletjes.has(r):
		var b := Image.create_empty(r * 2 + 3, r * 2 + 3, false, Image.FORMAT_RGBA8)
		_stempel_licht(b, r, [1.0, 0.86, 0.68, 0.44], Vector2i(r + 1, r + 1))
		_bolletjes[r] = ImageTexture.create_from_image(b)
	return _bolletjes[r]

static var _gloed: ImageTexture
## Een zachte gloed, in trapjes.
static func gloed() -> ImageTexture:
	if _gloed == null:
		var b := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
		for y in 64: for x in 64: b.set_pixel(x, y, Color(1, 1, 1, roundf(pow(maxf(0.0, 1.0 - Vector2(x - 31.5, y - 31.5).length() / 32.0), 1.7) * 10.0) / 10.0))
		_gloed = ImageTexture.create_from_image(b)
	return _gloed

static var _kwasten := {}
## Een kwast met deze verf eraan: de punt zit linksonder, de steel wijst schuin omhoog. Zo steekt hij onder een vinger uit.
static func kwast(verf: Color, diep: Color, rand: Color) -> ImageTexture:
	if not _kwasten.has(verf):
		var b := Image.create_empty(56, 62, false, Image.FORMAT_RGBA8)
		var kant := Vector2(0.66, -0.75)
		for laag in 3: for i in 72:                            # eerst alle randen, dan de kleur, dan het licht erop
			var r := 1.6 + minf(i, 11.0) * 0.45 if i < 16 else 5.6 if i < 22 else 3.4 - (i - 22) * 0.035
			var c: Array = [rand if i < 14 else Color("3f2a1f"), diep if i < 14 else Color("c99a3c") if i < 22 else Color("a5683a"), verf if i < 14 else Color("f3d47a") if i < 22 else Color("d79a5f")]
			_stempel(b, maxi(1, roundi([r + 1.0, r, r * 0.55][laag])), c[laag], Vector2i(Vector2(4.0, 57.0) + kant * i * 0.98 - Vector2(r, r) * (0.3 if laag == 2 else 0.0)))
		_kwasten[verf] = ImageTexture.create_from_image(b)
	return _kwasten[verf]

static var _pijlen := {}
## De groene pijl, in deze richting.
static func pijl(hoek: float) -> ImageTexture:
	var trap := roundi(hoek / TAU * 72.0)
	if not _pijlen.has(trap):
		var b := Image.create_empty(37, 37, false, Image.FORMAT_RGBA8)
		for y in 37: for x in 37:
			var q := Vector2(x - 18, y - 18)
			var d := _buiten_pijl(q.rotated(-trap / 72.0 * TAU))
			if d < 1.6: b.set_pixel(x, y, GROEN[0] if d > 0.0 else GROEN[2] if _buiten_pijl((q - Vector2(1.2, 1.8)).rotated(-trap / 72.0 * TAU)) > 0.0 else GROEN[1])
		_pijlen[trap] = ImageTexture.create_from_image(b)
	return _pijlen[trap]

## Hoe ver ligt q buiten een pijl met ronde hoeken die naar rechts wijst?
static func _buiten_pijl(q: Vector2) -> float:
	const PUNT: Array[Vector2] = [Vector2(-1, -8.5), Vector2(8.5, 0), Vector2(-1, 8.5)]
	var steel := Vector2(absf(q.x + 6.0) - 5.0, absf(q.y) - 2.4).max(Vector2.ZERO).length()
	var kop := INF
	for i in 3: kop = minf(kop, q.distance_to(Geometry2D.get_closest_point_to_segment(q, PUNT[i], PUNT[(i + 1) % 3])))
	return minf(steel, -kop if Geometry2D.is_point_in_polygon(q, PackedVector2Array(PUNT)) else kop) - 1.5

## Tekent een plaatje met zijn midden op p, netjes op de kunstpixels.
static func plak(op: CanvasItem, t: Texture2D, p: Vector2, s := 1.0) -> void: op.draw_texture_rect(t, Rect2(((p / PX).round() - t.get_size() * 0.5 * s) * PX, t.get_size() * PX * s), false)

## Een plaatje waar alleen een stuk van getekend wordt. Wat erbuiten ligt is leeg, en hoeft dan ook niet uitgerekend te worden: dat scheelt het meest als het hele scherm het vlak is.
class Stuk extends Control:
	var plaat: Texture2D
	var keer := 1.0                            ## zoveel keer zo groot getekend
	var vak := Rect2i():                       ## dit stuk, in beeldpunten van het plaatje
		set(w):
			if w == vak: return
			vak = w
			queue_redraw()

	func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void: if plaat != null and vak.has_area(): draw_texture_rect_region(plaat, Rect2(Vector2(vak.position) * keer, Vector2(vak.size) * keer), Rect2(vak))

# ------------------------------------------------------------------ de lijn van licht

## Wat het kind schrijft, als kaart in kunstpixels voor tekenvlak.gdshader: rood = hoe dicht bij het midden van de lijn, groen = hoe ver langs de lijn.
class Inkt extends Stuk:
	const GLOED := 17                          ## pixels: zo ver om de lijn heen valt zijn licht nog
	const KANTEN := 16                         ## richtingen waarvan we de voorkant van de afdruk weten
	const STAP := 2.5                          ## pixels van afdruk tot afdruk
	static var _koppen := {}                   ## straal en breedte van de kaart -> [de hele afdruk, de voorkant per richting]: waar elke pixel ligt vanaf het midden, en hoe hoog
	var rand := 0                              ## zoveel pixels steekt de kaart rondom uit: dan past een afdruk altijd
	var _maat := Vector2i.ONE                  ## van de kaart, met die rand
	var _kaart := PackedByteArray()
	var _kop := []
	var _waas: ImageTexture                    ## dezelfde kaart, vier keer zo klein, voor de gloed
	var _vuil := false
	var _waar := Rect2i()                      ## hier staat iets, zonder de gloed

	## Maakt de kaart klaar voor een lijn met straal r. Geeft de knoppen van de shader.
	func begin(maat: Vector2i, r: int) -> Dictionary:
		rand = r + 1
		_maat = maat + Vector2i(rand, rand) * 2
		_kaart.resize(_maat.x * _maat.y * 2)
		_kaart.fill(0)
		if not _koppen.has([r, _maat.x]): _koppen[[r, _maat.x]] = range(-1, KANTEN).map(func(k: int) -> Array: return _afdruk(r, _maat.x, Vector2.ZERO if k < 0 else Vector2.from_angle(TAU * k / KANTEN)))
		_kop = _koppen[[r, _maat.x]]
		var b := _beeld()
		plaat = ImageTexture.create_from_image(b)
		_waas = ImageTexture.create_from_image(_klein(b))
		position = -Vector2(rand, rand)
		size = _maat
		_waar = Rect2i()
		hide()
		return {"inkt": true, "maat": Vector2(_maat), "waas": _waas, "rijp": 0.0, "helder": 1.0}

	static func _afdruk(r: int, breed: int, kant: Vector2) -> Array:
		var waar := PackedInt32Array()
		var hoog := PackedByteArray()
		for y in range(-r, r + 1): for x in range(-r, r + 1):
			var h := int(255.0 * (1.0 - Vector2(x, y).length() / (r + 0.5)))
			if h <= 0 or Vector2(x, y).dot(kant) < -2.0: continue
			waar.append((y * breed + x) * 2)
			hoog.append(h)
		return [waar, hoog]

	func leeg() -> void:
		if visible or _vuil: _kaart.fill(0)
		_vuil = false
		_waar = Rect2i()
		hide()

	## Van a naar b, in kunstpixels; `langs` = hoe ver de lijn al is. Is a gelijk aan b, dan is het een druppel.
	func lijn(a: Vector2, b: Vector2, langs: float) -> void:
		var hier := Rect2i(Rect2(a, Vector2.ZERO).expand(b)).grow(rand + 1)
		hier.position += Vector2i(rand, rand)
		_waar = hier if not _waar.has_area() else _waar.merge(hier)
		var ver := a.distance_to(b)
		var n := ceili(ver / STAP)
		if n == 0: _druk(b, int(langs) % 256, _kop[0])
		else:
			var voorkant: Array = _kop[1 + posmod(roundi((b - a).angle() / TAU * KANTEN), KANTEN)]      # wat erachter ligt was al hoger
			for i in range(1, n + 1): _druk(a.lerp(b, float(i) / n), int(langs + ver * i / n) % 256, voorkant)
		_vuil = true

	## Alleen deze lijnen, in eenheden op het vlak. Wat er stond blijft staan tot bij(): zo is er geen beeld zonder lijn.
	func teken(lijnen: Array) -> void:
		_kaart.fill(0)
		_waar = Rect2i()
		_vuil = true
		for l: PackedVector2Array in lijnen:
			lijn(l[0] / PX, l[0] / PX, 0.0)
			var langs := 0.0
			for i in range(1, l.size()):
				lijn(l[i - 1] / PX, l[i] / PX, langs)
				langs += l[i - 1].distance_to(l[i]) / PX

	## Waar lijnen over elkaar gaan wint de hoogste: dan vloeien ze in elkaar.
	func _druk(p: Vector2, fase: int, afdruk: Array) -> void:
		var waar: PackedInt32Array = afdruk[0]
		var hoog: PackedByteArray = afdruk[1]
		var midden := (clampi(int(p.y) + rand, rand, _maat.y - rand - 1) * _maat.x + clampi(int(p.x) + rand, rand, _maat.x - rand - 1)) * 2
		for i in waar.size():
			var k := midden + waar[i]
			if hoog[i] > _kaart[k]:
				_kaart[k] = hoog[i]
				_kaart[k + 1] = fase

	## Elk beeld een keer: naar de grafische kaart, als er iets veranderde.
	func bij() -> void:
		if not _vuil: return
		_vuil = false
		var b := _beeld()
		(plaat as ImageTexture).update(b)
		_waas.update(_klein(b))
		vak = _waar.grow(GLOED).intersection(Rect2i(Vector2i.ZERO, _maat))
		show()

	func _beeld() -> Image: return Image.create_from_data(_maat.x, _maat.y, false, Image.FORMAT_RG8, _kaart)

	static func _klein(b: Image) -> Image:
		for i in 2: b.shrink_x2()
		return b

# ------------------------------------------------------------------ een lichtje

## Komt aanvliegen met een boog en een staart van sterren, landt, en ligt dan zacht te gloeien; of zweeft weer weg.
class Lichtje extends Node2D:
	var straal := 15                           ## in kunstpixels
	var sterren: Sterren
	var naar := Vector2.INF
	var _van := Vector2.ZERO
	var _boog := Vector2.ZERO
	var _duur := 0.0                           ## 0 = het ligt
	var _klok := 0.0
	var _klap := 0.0                           ## van 1 naar 0: net geland
	var _weg := false
	var _zweeft := Vector2.INF                 ## hier hangt het rond, tot het ergens heen mag
	var _vast := false                         ## een vinger houdt het vast
	var _zoekt := Vector2.INF                  ## hier vloog het heen, en nu kijkt het rond
	var _dan := Callable()

	func ligt() -> bool: return _duur == 0.0

	func vlieg(naar_: Vector2, s: float, dan := Callable()) -> void:
		_van = position
		naar = naar_
		_boog = _van.lerp(naar, 0.45) - Vector2(0.0, 40.0 + _van.distance_to(naar) * 0.22)
		_duur = s
		_klok = 0.0
		_zweeft = Vector2.INF
		_zoekt = Vector2.INF
		_vast = false
		_dan = dan
		if Hoofd.rust: _land()

	## Blijft rondhangen waar het nu is.
	func zweef() -> void: _zweeft = position

	## Er moet hier toch iets zijn? Het schiet heen en weer, en kijkt om zich heen.
	func zoek() -> void:
		_zoekt = position
		_klok = 0.0

	## Een vinger pakt het op: het gaat mee, en waar het hing weet het nog.
	func pak(p: Vector2) -> void:
		_vast = true
		_klap = 1.0
		position = p

	## Losgelaten waar het niets betekent: het springt terug naar waar het hing, en zweeft daar weer.
	func terug() -> void:
		var thuis := _zweeft
		vlieg(thuis, 0.45, func(_l: Lichtje) -> void: zweef())

	func ga_weg() -> void:
		_weg = true
		_klok = 0.0
		if Hoofd.rust: queue_free()

	func _land() -> void:
		position = naar
		_duur = 0.0
		_klap = 0.0 if Hoofd.rust else 1.0
		for i in 14: sterren.spat(naar + Vector2.from_angle(i / 14.0 * TAU) * 8.0, naar)
		if _dan.is_valid(): _dan.call(self)

	func _process(delta: float) -> void:
		_klok += delta
		_klap = maxf(0.0, _klap - delta * 2.2)
		if _weg:
			position += Vector2(sin(_klok * 5.0) * 26.0, -70.0 - 160.0 * _klok) * delta
			modulate.a = 1.0 - smoothstep(0.4, 1.1, _klok)
			sterren.een(position, Vector2(0, 20), 1)
			if _klok > 1.1: queue_free()
		elif _vast: sterren.een(position, Vector2(0, 20), 1)
		elif _zoekt != Vector2.INF:
			position = _zoekt + Vector2(sin(_klok * 5.5) * 30.0, -10.0 * absf(sin(_klok * 5.5)))
			if randf() < 0.4: sterren.een(position, Vector2(0, 20), 1)
		elif _zweeft != Vector2.INF: position = _zweeft + Vector2(sin(_klok * 1.1) * 9.0, sin(_klok * 1.9) * 5.0)
		elif _duur > 0.0:
			var t := minf(1.0, _klok / _duur)
			t = lerpf(t, t * t * (3.0 - 2.0 * t), 0.5)
			var was := position
			position = _van.lerp(_boog, t).lerp(_boog.lerp(naar, t), t)
			for i in 3: sterren.een(was.lerp(position, i / 3.0) + Vector2.from_angle(randf() * TAU) * randf() * 7.0, (was - position) * 1.5 + Vector2.from_angle(randf() * TAU) * 12.0, randi_range(0, 3))
			if _klok >= _duur: _land()
		queue_redraw()

	## Hoe ver zijn gloed komt, in stralen.
	func gloed() -> float: return 2.9 + 1.6 * _klap + (0.0 if Hoofd.rust else 0.2 * sin(_klok * 3.0))

	func _draw() -> void:
		var stralen := 0.0 if Hoofd.rust or not ligt() else maxf(0.0, sin(_klok * 1.7)) * 0.6 + _klap      # af en toe een twinkeling
		for q: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]: for i in int(straal * 0.7 * stralen):
			draw_rect(Rect2((q * (straal + 2 + i) - Vector2(0.5, 0.5)) * PX, Vector2(PX, PX)), Color(LICHT[2], maxf(0.0, 1.0 - i / (straal * 0.7))))
		TekenLicht.plak(self, TekenLicht.bolletje(straal if ligt() else maxi(4, straal * 2 / 3)), Vector2.ZERO, 1.0 + 0.35 * _klap * sin(_klap * 9.0))

## Een lichtje dat los in beeld rondzweeft, met zijn eigen sterren, buiten een tekenvlak.
##   var z := TekenLicht.Zwever.new()     r._boven.add_child(z)     z.kom(van, naar)     z.ga_weg()
class Zwever extends Node2D:
	var licht := Lichtje.new()
	var _sterren := Sterren.new()

	func _init() -> void:
		licht.straal = 10
		licht.sterren = _sterren
		for n: Node in [_sterren, licht]: add_child(n)

	## Van hier naar daar, en dan blijft het hangen.
	func kom(van: Vector2, naar: Vector2, s := 0.8) -> void:
		licht.position = van
		licht.vlieg(naar, s, func(l: Lichtje) -> void: l.zweef())

	func plek() -> Vector2: return licht.position

	func ga_weg() -> void:
		licht.ga_weg()
		if Hoofd.rust: queue_free()
		else: get_tree().create_timer(1.6).timeout.connect(queue_free)

	func _process(delta: float) -> void: _sterren.stap(delta)

# ------------------------------------------------------------------ sterren

## Alle sterren van het vlak in een knoop: vaste rijen, een plaatje, dus een oude tablet tekent ze in een keer.
class Sterren extends Node2D:
	const N := 170
	const VORM := 9
	static var _vel: ImageTexture
	var p := PackedVector2Array()
	var v := PackedVector2Array()
	var doel := PackedVector2Array()
	var t := PackedFloat32Array()              ## verstreken; negatief = nog even wachten
	var duur := PackedFloat32Array()           ## 0 = vrij
	var kleur := PackedColorArray()
	var groot := PackedByteArray()
	var soort := PackedByteArray()             ## 0 = zweeft · 1 = vliegt naar doel · 2 = waait weg
	var _nr := 0
	var _levend := 0
	var _over := 0.0

	func _init() -> void:
		for rij: Variant in [p, v, doel, t, duur, kleur, groot, soort]: rij.resize(N)
		duur.fill(0.0)
		if _vel == null: _vel = _maak()

	static func _maak() -> ImageTexture:
		var img := Image.create_empty(VORM * 5, VORM, false, Image.FORMAT_RGBA8)
		for f in 5:
			for i in range(-f, f + 1):
				for q: Vector2i in [Vector2i(i, 0), Vector2i(0, i)]: img.set_pixelv(Vector2i(f * VORM + 4, 4) + q, Color(1, 1, 1, 1.0 if absi(i) < f or f < 2 else 0.6))
			if f >= 2: for q: Vector2i in [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]: img.set_pixelv(Vector2i(f * VORM + 4, 4) + q, Color(1, 1, 1, 0.75))
		return ImageTexture.create_from_image(img)

	func weg() -> void:
		duur.fill(0.0)
		queue_redraw()

	func _nieuw(plek: Vector2, vaart: Vector2, s: float, maat: int, soort_ := 0, na := 0.0) -> int:
		if Hoofd.rust: return 0
		var i := _nr
		_nr = (_nr + 1) % N
		p[i] = plek
		v[i] = vaart
		t[i] = -na
		duur[i] = s
		kleur[i] = STER[randi() % STER.size()]
		groot[i] = maat
		soort[i] = soort_
		_levend = maxi(_levend, 1)
		return i

	func een(plek: Vector2, vaart: Vector2, maat: int) -> void: _nieuw(plek, vaart + Vector2(randf_range(-6, 6), randf_range(-6, 6)), randf_range(0.45, 0.9), maat)

	## Druppels langs een stukje lijn: ongeveer een per zeven eenheden.
	func spoor(a: Vector2, b: Vector2) -> void:
		_over += a.distance_to(b)
		while _over > 7.0:
			_over -= 7.0
			_nieuw(a.lerp(b, randf()) + Vector2(randf_range(-10, 10), randf_range(-10, 10)), Vector2(randf_range(-14, 14), randf_range(-26, 4)), randf_range(0.4, 1.2), [1, 1, 2, 2, 3][randi() % 5])

	func vlieg(a: Vector2, b: Vector2, na: float, s: float) -> void: doel[_nieuw(a, (b - a).orthogonal() * randf_range(-0.35, 0.35) + Vector2(0, -30), s, randi_range(2, 3), 1, na)] = b

	func waai(plekken: PackedVector2Array) -> void: for q in plekken: _nieuw(q, Vector2(randf_range(-30, 30), randf_range(-90, -30)), randf_range(0.7, 1.3), randi_range(1, 2), 2, randf() * 0.25)

	func spat(q: Vector2, midden: Vector2) -> void: _nieuw(q, (q - midden).normalized().rotated(randf_range(-0.5, 0.5)) * randf_range(40, 150), randf_range(0.5, 1.0), 3)

	func stap(dt: float) -> void:
		if _levend == 0: return
		_levend = 0
		for i in N:
			if duur[i] <= 0.0: continue
			_levend += 1
			t[i] += dt
			if t[i] >= duur[i]: duur[i] = 0.0
			elif t[i] > 0.0 and soort[i] != 1:
				p[i] += v[i] * dt
				if soort[i] == 0: v[i] = v[i] * (1.0 - 2.2 * dt) + Vector2(0, 26.0 * dt)
				else: v[i] += Vector2(sin(t[i] * 7.0 + i) * 90.0, -50.0) * dt
		queue_redraw()

	func _draw() -> void:
		for i in N:
			if duur[i] <= 0.0 or t[i] < 0.0 and soort[i] == 0: continue
			var x := clampf(t[i] / duur[i], 0.0, 1.0)
			var q := p[i]
			var f := int(groot[i] * minf(1.0, minf(x * 6.0 + 0.4, (1.0 - x) * 2.6)) + 0.5)
			if soort[i] == 1:
				var y := x * x * (3.0 - 2.0 * x)
				q = p[i].lerp(doel[i], y) + v[i] * sin(x * PI)
				f = groot[i]
			q = (q / PX).round() * PX
			draw_texture_rect_region(_vel, Rect2(q - Vector2(4, 4) * PX, Vector2(VORM, VORM) * PX), Rect2(f * VORM, 0, VORM, VORM), kleur[i])
