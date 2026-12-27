# SPDX-License-Identifier: GPL-3.0-or-later
class_name LetterPlant
extends Opschrift
## Een letter die groeit (docs/VERHAAL-2.md, "Zo gaat groeien"). Hij hangt aan zijn stokje, als een vlag aan een stok: een dun rankje klimt langs het stokje tot waar het kind begon
## te schrijven, en vandaar loopt de stengel langs zijn eigen streek. Waar een lichtje hoort staat een bloem; een letter zonder lichtjes heeft alleen blaadjes. Hangt in het
## toneel: alle maten zijn kunstpixels.
##   var p := LetterPlant.van("noen", lijnen, r.kade["planten"]["1"])      lijnen = wat het tekenvlak gaf (`klaar`), in letterhonderdsten
##   r.wereld.toneel().add_child(p)
##   await p.groei()          van de aarde tot de bloem      p.wiebel()      p.dof() = blaadjes en bloemen dicht      p.wek(0) = weer open      p.verwelk() = hij gaat weg
##   LetterPlant.gewoon("noen")          de streken uit kern/letters.json, voor een plant die niemand schreef
## Het is een Opschrift met een letter: staat hij in r._opschriften, dan werken r.wek, r.wakker en r.brom vanzelf. Hij wordt een keer uitgerekend, en daarna zijn het plaatjes.

const GROEN := {"rand": Color("245233"), "diep": Color("47903f"), "vol": Color("6cbd4c"), "licht": Color("bfe97a")}
const RANK := {"donker": Color("2f6b3a"), "licht": Color("64a94a")}
## De kleur van zijn bloemblaadjes; het hart is altijd licht.
const BLOEM := {"noen": Color("fff6ff"), "baa": Color("ff9cc0"), "taa": Color("ffb24d"), "jaa": Color("8fbcff"), "": Color("d3a3f5")}
const HART := Color("fff0a0")
const DIK := 1                         ## de stengel is drie kunstpixels dik: een naar elke kant
const BREEDST := 31.0                  ## breder dan dit wordt een letter niet: dan raakt hij zijn buur niet
const HOOGST := 38.0                   ## en hoger ook niet: Ghajn heeft een lichtje erboven en een grote buik eronder
const NAAST := 4.0                     ## zo ver hangt hij naast het stokje
const ONDER := 0.62                    ## de regel ligt zoveel keer de hoogte van Alif boven de aarde: dan zweeft ook een staart er nog boven
const VRIJ := 3.0                      ## zoveel lucht zit er minstens tussen hem en de aarde
const OM_DE := 9.0                     ## zoveel kunstpixels stengel per blaadje
const RUIM := 7.0                      ## zo ver blijft een blaadje van een bloem
const KLIMT_S := 0.8                   ## s: zo lang klimt het rankje
const VAART := 42.0                    ## kunstpixels stengel per tel
const OPEN_S := 0.45                   ## s: zo lang gaat een bloem open
const SLAAPT := 0.13                   ## zoveel zakt een letter die slaapt, per kunstpixel van het stokje af

## Een bloem en een blaadje, klein en dan groter. r rand, p bloemblad, h hart, g en l groen.
const BLOEMEN := [[".r.", "rgr", ".r."], [".rrr.", "rpppr", "rgpgr", "rgggr", ".rrr."], [".rrr.", "rpppr", "rphpr", "rpppr", ".rrr."], [".rr.rr.", "rpprppr", "rpphppr", ".rhhhr.", "rpphppr", "rpprppr", ".rr.rr."]]
const DICHT := 1                       ## zo staat een bloem die slaapt
const BLADEN := [["rr", "rr"], [".rr", "rlr", "rr."], ["..rr", ".rlr", "rggr", "rrr."]]

## Zo staat hij op zijn bordje: x = de streek, o = de hoek linksboven van een lichtje (2 bij 2).
const BORDJE := {
	"baa": ["xx.........xx", "xx.........xx", "xxx.......xxx", ".xxxxxxxxxxx.", ".............", ".....o.......", "............."],
	"taa": ["....o..o.....", ".............", "xx.........xx", "xx.........xx", "xxx.......xxx", ".xxxxxxxxxxx."],
	"noen": ["....o.....", "..........", "xx......xx", "xx......xx", "xx......xx", "xxx....xxx", ".xxxxxxxx.", "..xxxxxx.."],
	"alif": ["xx", "xx", "xx", "xx", "xx", "xx", "xx", "xx"],
	"raa": [".....xx", ".....xx", ".....xx", "....xxx", "...xxx.", "xxxxx..", "xxx...."],
	"waaw": ["...xxxx.", "..xx..xx", "..xx..xx", "...xxxxx", ".....xxx", "....xxx.", "xxxxxx..", "xxxx...."],
	"daal": ["..xx...", "...xx..", "....xx.", "....xxx", ".....xx", "xx..xxx", "xxxxxx.", ".xxxx.."],
	"jaa": ["......xxxx", "xx...xx...", "xx...xxxx.", "xx.....xxx", ".xxxxxxxx.", "..........", "..o..o....", ".........."],
}

signal volgroeid()
signal bloeit(waar: Vector2)           ## er ging net een bloem open, hier in de plek

var letter := ""
var slaapt: bool:
	get: return standen[0] == "dof"
var _s := 0.16                         ## kunstpixels per letterhonderdste
var _stok := Vector2.ZERO              ## waar het stokje in de aarde staat, vanaf het midden van de letter
var _stam: Array[Vector2i] = []        ## de stengel, kunstpixel voor kunstpixel, van het begin naar het eind
var _rank: Array[Vector2i] = []        ## en het rankje daarvoor
var _blad: Array = []                  ## [bij welk stukje stengel, waar, kant] per blaadje
var _bloem: Array[Vector2] = []
var _plaat: ImageTexture               ## de hele stengel ...
var _hoek := Vector2i.ZERO             ## ... met zijn linkerbovenhoek hier
var _klein: ImageTexture               ## en wat er op zijn bordje staat, klein ...
var _klein_op := Vector2.ZERO          ## ... met zijn midden hier
var staat := true                      ## false = alleen zijn bordje is er nog
var _klok := INF                       ## s sinds hij begon te groeien; INF = hij staat er al
var _bloeide := 0                      ## zoveel bloemen gingen er al open
var _open := 1.0                       ## 0 = blaadjes en bloemen dicht, 1 = open
var _rekt := 0.0                       ## s: zo lang rekt hij zich nog uit, of wiebelt hij
var _welkt := 0.0                      ## van 0 naar 1 verdwijnt hij
var _wieg := randf() * TAU
var _beeld_nu: Array = []              ## zo staat hij nu getekend

static var _bordjes := {}
static var _bladen := {}
static var _bloemen := {}

# ------------------------------------------------------------------ maken

## `plek` = <plek>.json, planten.<nr>: voet, hoog en bordje.
static func van(letter_: String, lijnen: Array, plek: Dictionary) -> LetterPlant:
	var p := LetterPlant.new()
	p.letter = letter_
	p.woord = letter_
	p.letters = [letter_]
	p.standen = ["goud"]
	p._was = ["goud"]
	p.gegevens = plek
	p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	p._bouw(lijnen)
	return p

## Zoals het tekenvlak hem vraagt, voor wie er zelf geen schreef.
static func gewoon(letter_: String) -> Array:
	var t := letter_ + "_los"
	return Array(Schrijver.romp(t)) + Array(Schrijver.puntjes(t)).map(func(q: Vector2) -> PackedVector2Array: return PackedVector2Array([q]))

## Zo groot en op die plaats als de letter hoort te staan; de vorm blijft die van het kind. Geeft de romp, en waar zijn lichtjes in deze tekening horen.
static func pas(letter_: String, lijnen: Array) -> Dictionary:
	var t := letter_ + "_los"
	var romp: Array = Schrijver.splits(t, lijnen)["romp"].filter(func(l: PackedVector2Array) -> bool: return l.size() > 1)
	if romp.is_empty(): romp = Array(Schrijver.romp(t))
	var hoort := Schrijver.kader(Schrijver.romp(t))
	var k := Schrijver.kader(romp)
	var maat := hoort.size.length() / maxf(k.size.length(), 1.0)
	var zet := Transform2D(0.0, Vector2(maat, maat), 0.0, hoort.get_center() - k.get_center() * maat)
	romp = romp.map(func(l: PackedVector2Array) -> PackedVector2Array: return zet * l)
	return {"romp": romp, "lichtjes": Schrijver.horen(t, romp) if not Schrijver.puntjes(t).is_empty() else PackedVector2Array()}

func _bouw(lijnen: Array) -> void:
	var l := pas(letter, lijnen)
	var om := Schrijver.kader(l["romp"])
	var alles := om if l["lichtjes"].is_empty() else om.merge(Schrijver.kader([l["lichtjes"]]))
	var hoog := float(gegevens["hoog"])
	_s = minf(minf(hoog / 150.0, (BREEDST - 2.0 * DIK - 3.0) / alles.size.x), (HOOGST - 2.0 * DIK - 3.0) / alles.size.y)
	var hart := alles.get_center()                           # (0, 0) van de plant is het midden van de letter
	var voet := Vector2(gegevens["voet"][0], gegevens["voet"][1])
	var hier := Vector2(voet.x - NAAST - alles.size.x * 0.5 * _s, voet.y - ONDER * hoog + hart.y * _s).round()
	position = hier
	_stok = voet - hier
	for streek: PackedVector2Array in l["romp"]:
		var p := Transform2D(0.0, Vector2(_s, _s), 0.0, -hart * _s) * streek
		for q in Schrijver.verdeel(p, maxi(2, ceili(Schrijver.lengte(p) * 1.6))):
			if _stam.is_empty() or _stam[-1] != Vector2i(q.round()): _stam.append(Vector2i(q.round()))
	_zet_bloemen(PackedVector2Array(Array(l["lichtjes"]).map(func(q: Vector2) -> Vector2: return (q - hart) * _s)))
	_til_op(voet)
	_zet_rank()
	_zet_bladen()
	var vorm: Array[Rect2i] = []
	for q in _stam: vorm.append(Rect2i(q - Vector2i(DIK, DIK), Vector2i.ONE * (2 * DIK + 1)))
	var ruim := vorm[0]
	for q in vorm: ruim = ruim.merge(q)
	ruim = ruim.grow(2)
	var b := Schrift.relief(vorm, ruim, GROEN)
	b[0].blit_rect_mask(b[1], b[1], Rect2i(Vector2i.ZERO, ruim.size), Vector2i.ZERO)
	_plaat = ImageTexture.create_from_image(b[0])
	_hoek = ruim.position
	_zet_op_het_bordje()

## Op zijn bordje staat dezelfde letter, klein. Van 19 bij 10 kunstpixels blijft er van een echte streek niets over: deze zijn met de hand getekend. Een letter die er niet bij staat
## komt uit het lettertype.
func _zet_op_het_bordje() -> void:
	var g: Dictionary = gegevens["bordje"]
	_klein_op = Vector2(g["midden"][0], g["midden"][1]) - position
	if not BORDJE.has(letter):
		_klein = Opschrift._beeld(letter, int(g["breed"]), int(g["hoog"]), 0.0, ["goud"])
		return
	if not _bordjes.has(letter):
		var rijen: Array = BORDJE[letter]
		var om := Rect2i(-1, -1, rijen[0].length() + 2, rijen.size() + 2)
		var vorm: Array[Rect2i] = []
		var stippen: Array[Vector2i] = []
		for y in rijen.size(): for x in rijen[y].length():
			if rijen[y][x] == "x": vorm.append(Rect2i(x, y, 1, 1))
			elif rijen[y][x] == "o": stippen.append(Vector2i(x, y))
		var b := Schrift.relief(vorm, om, Schrift.STIJL["goud"])
		b[0].blit_rect_mask(b[1], b[1], Rect2i(Vector2i.ZERO, om.size), Vector2i.ZERO)
		for q in stippen: Opschrift._stip(b[0], q - om.position)
		_bordjes[letter] = ImageTexture.create_from_image(b[0])
	_klein = _bordjes[letter]

## Waar de lichtjes horen, maar los van de stengel en van elkaar: juist het aantal telt.
func _zet_bloemen(p: PackedVector2Array) -> void:
	if p.is_empty(): return
	var stam := PackedVector2Array(_stam.map(func(q: Vector2i) -> Vector2: return Vector2(q)))
	if p.size() == 2 and p[0].distance_to(p[1]) < 9.0:
		var m := (p[0] + p[1]) * 0.5
		for i in 2: p[i] = m + (p[i] - m).normalized() * 4.5
	var t := letter + "_los"
	var op := -1.0 if Schrijver.staat_boven(t, Schrijver.puntjes(t)[0], Schrijver.romp(t)) else 1.0
	for keer in 12:
		if Array(p).all(func(q: Vector2) -> bool: return q.distance_to(TekenLicht.dichtst(q, stam)) >= DIK + 5.5): break
		for i in p.size(): p[i].y += op
	for q in p: _bloem.append(q.round())

## Hangt een staart of een bloem tot in de aarde (de twee van Jaa), dan hangt de hele letter wat hoger.
func _til_op(voet: Vector2) -> void:
	var laagst := -INF
	for q in _stam: laagst = maxf(laagst, q.y + DIK + 1.0)
	for q in _bloem: laagst = maxf(laagst, q.y + 4.0)
	var te_diep := maxf(0.0, position.y + laagst + VRIJ - voet.y)
	position.y -= te_diep
	_stok.y += te_diep

## Van de aarde langs het stokje omhoog, er losjes omheen, tot naast het begin van de streek, en dan erheen.
func _zet_rank() -> void:
	var begin := Vector2(_stam[0])
	var top := minf(begin.y, _stok.y - 6.0)
	for i in range(0, int(_stok.y - top) + 1): _rank.append(Vector2i(roundi(_stok.x + sin(i * 0.62) * 2.2), roundi(_stok.y - i)))
	var los := Vector2(_rank[-1])                            # hier laat hij het stokje los
	var n := int(los.distance_to(begin))
	for i in range(1, n): _rank.append(Vector2i(los.lerp(begin, float(i) / n).round()))

## Blaadjes om en om langs de stengel, nooit bij een bloem, en nooit waar de letter dan dichtgroeit.
func _zet_bladen() -> void:
	var om_de := OM_DE if not _bloem.is_empty() else OM_DE - 2.0
	var af := om_de * 0.6
	var kant := 1.0
	for i in range(2, _stam.size() - 2):
		af -= Vector2(_stam[i] - _stam[i - 1]).length()
		if af > 0.0: continue
		var langs := Vector2(_stam[mini(i + 3, _stam.size() - 1)] - _stam[maxi(i - 3, 0)]).normalized()
		for poging in 2:
			var naar := langs.orthogonal() * kant
			kant = -kant
			var p := Vector2(_stam[i]) + naar * (DIK + 1.0)
			if _bloem.any(func(q: Vector2) -> bool: return q.distance_to(p) < RUIM): continue
			if range(_stam.size()).any(func(k: int) -> bool: return absi(k - i) > 6 and Vector2(_stam[k]).distance_to(p) < 6.0): continue
			_blad.append([i, p.round(), Vector2(signf(naar.x + langs.x * 0.4) if naar.x + langs.x * 0.4 != 0.0 else 1.0, -1.0 if naar.y < 0.35 else 1.0)])
			af = om_de
			break

# ------------------------------------------------------------------ groeien en verwelken

func groeit() -> bool: return _klok != INF
func duur() -> float: return KLIMT_S + _stam.size() / VAART + OPEN_S * (_bloem.size() * 0.6 + 0.6)

func groei() -> void:
	staat = true
	queue_redraw()
	if Hoofd.rust or not is_inside_tree(): return
	_klok = 0.0
	_bloeide = 0
	await volgroeid

## Zijn bordje waait leeg, en hij gaat weg.
func verwelk() -> void:
	if not Hoofd.rust and is_inside_tree():
		var t := create_tween()
		t.tween_method(func(d: float) -> void:
			_welkt = d
			queue_redraw(), 0.0, 1.0, 0.5)
		await t.finished
	queue_free()

func wiebel() -> void:
	_rekt = 0.0 if Hoofd.rust else 0.9
	queue_redraw()

# ------------------------------------------------------------------ slapen en wakker worden

func _zet(_wie: Array, stand: String, s: float) -> void:
	standen = ["dof" if stand == "dof" else "goud"]
	var naar := float(stand != "dof")
	if _gaat != null: _gaat.kill()
	if Hoofd.rust or s <= 0.0 or not is_inside_tree(): _open = naar
	else:
		if naar > 0.0: _rekt = 0.9
		_gaat = create_tween()
		_gaat.tween_property(self, "_open", naar, s + 0.35)
	queue_redraw()

func brom() -> void: if slaapt: wiebel()
func maak_klaar(_erbij: Array) -> void: pass
func midden(_i: int) -> Vector2: return position
func lichtjes(_i := -1) -> Array[Vector2]: return []        # zijn bloemen zijn er al: er hoeft er geen aan te komen vliegen

## Waar hij te tikken is, in kunstpixels van de plek: de hele plant.
func vlak() -> Rect2:
	var r := Rect2(position + Vector2(_hoek), _plaat.get_size()).expand(position + _stok)
	for q in _bloem: r = r.merge(Rect2(position + q - Vector2(4, 4), Vector2(8, 8)))
	return r

# ------------------------------------------------------------------ tekenen

func _process(delta: float) -> void:
	_t += delta
	if _rekt > 0.0:
		_rekt = maxf(0.0, _rekt - delta)
		queue_redraw()
	if _klok != INF:
		_klok += delta
		while _bloeide < _bloem.size() and _klok > KLIMT_S + _stam.size() / VAART + (_bloeide * 0.6 + 0.5) * OPEN_S:
			bloeit.emit(position + _bloem[_bloeide])
			_bloeide += 1
		if _klok >= duur():
			_klok = INF
			volgroeid.emit()
		queue_redraw()
	if _staat() != _beeld_nu: queue_redraw()

## Zo staat hij erbij: alleen als dat verandert wordt hij opnieuw getekend.
func _staat() -> Array: return [int(_open * 6.0), int(sin(_t * 0.9 + _wieg) * 2.4) if not Hoofd.rust else 0]

## Zoveel kunstpixels zakt of waait de letter bij x: hij zit vast aan zijn stokje, en hoe verder ervandaan hoe meer.
func _zak(x: float) -> float:
	var ver := maxf(0.0, _stok.x - NAAST - x)
	var uit := ver * SLAAPT * (1.0 - _open)
	if _rekt > 0.0: uit += sin((0.9 - _rekt) * 15.0) * _rekt * ver * 0.16
	elif _open >= 1.0 and not Hoofd.rust: uit += _staat()[1] * ver / 60.0
	return roundf(uit)

func _draw() -> void:
	_beeld_nu = _staat()
	var op := 1.0 - _welkt
	draw_texture(_klein, (_klein_op - _klein.get_size() * 0.5).round(), Color(1, 1, 1, op))
	if not staat: return
	var klimt := _rank.size() if _klok == INF else int(_rank.size() * clampf(_klok / KLIMT_S, 0.0, 1.0))
	var tot := _stam.size() if _klok == INF else clampi(int((_klok - KLIMT_S) * VAART), 0, _stam.size())
	for i in klimt:
		var q := _rank[i]
		if i < int(_stok.y - _stam[0].y) and sin(i * 0.62) < -0.35: continue      # hier loopt hij achter het stokje langs
		draw_rect(Rect2(q.x, q.y, 2, 1), Color(RANK["donker"], op))
		draw_rect(Rect2(q.x, q.y, 1, 1), Color(RANK["licht"], op))
		if i % 9 == 5: draw_rect(Rect2(q.x + (2 if (i / 9) % 2 == 0 else -2), q.y - 1, 2, 2), Color(RANK["licht"], op))
	if tot == 0: return
	var b := _blad.filter(func(q: Array) -> bool: return q[0] < tot)
	for q: Array in b:
		var jong: float = 1.0 if _klok == INF else clampf(((_klok - KLIMT_S) * VAART - q[0]) / 14.0, 0.0, 1.0)
		_teken_blad(q[1], q[2], mini(int(jong * _open * 2.6), 2), op)
	if _klok == INF: _teken_stam(op)
	else:                                                    # het stuk dat er al is, een vlekje per kunstpixel stengel
		var maat := Vector2(2 * DIK + 3, 2 * DIK + 3)
		for i in tot:
			var p := Vector2(_stam[i]) - Vector2(DIK + 1, DIK + 1)
			draw_texture_rect_region(_plaat, Rect2(p, maat), Rect2(p - Vector2(_hoek), maat), Color(1, 1, 1, op))
		if tot < _stam.size(): _teken_blad(Vector2(_stam[tot - 1]), Vector2(-1, -1), 1, op)      # het groeipuntje
	for i in _bloem.size():
		var stap := BLOEMEN.size() - 1
		if _klok != INF:
			var d := (_klok - KLIMT_S - _stam.size() / VAART - i * OPEN_S * 0.6) / OPEN_S
			if d <= 0.0: continue
			stap = clampi(int(d * BLOEMEN.size()), 0, BLOEMEN.size() - 1)
		else: stap = clampi(DICHT + int(_open * (BLOEMEN.size() - DICHT - 0.01)), 0, BLOEMEN.size() - 1)
		var t := _bloem_plaat(stap, BLOEM.get(letter, BLOEM[""]))
		draw_texture(t, _bloem[i] + Vector2(0.0, _zak(_bloem[i].x)) - (t.get_size() * 0.5).floor(), Color(1, 1, 1, op))

## De hele stengel, kolom voor kolom verschoven als hij waait of slaapt.
func _teken_stam(op: float) -> void:
	var m := Vector2i(_plaat.get_size())
	var begin := 0
	for x in range(1, m.x + 1):
		if x < m.x and _zak(_hoek.x + x) == _zak(_hoek.x + begin): continue
		draw_texture_rect_region(_plaat, Rect2(_hoek.x + begin, _hoek.y + _zak(_hoek.x + begin), x - begin, m.y), Rect2(begin, 0, x - begin, m.y), Color(1, 1, 1, op).lerp(Color(0.80, 0.90, 0.92, op), 1.0 - _open))
		begin = x

func _teken_blad(p: Vector2, kant: Vector2, stap: int, op: float) -> void:
	var t := _blad_plaat(stap, kant.x < 0.0, kant.y > 0.0)
	var m := t.get_size()
	draw_texture(t, p + Vector2(0.0, _zak(p.x)) - Vector2(m.x * 0.5 - kant.x * (m.x * 0.5 - 1.0), m.y * 0.5 - kant.y * (m.y * 0.5 - 1.0)).round(), Color(1, 1, 1, op))

static func _uit_tekst(rijen: Array, kleuren: Dictionary) -> Image:
	var b := Image.create_empty(rijen[0].length(), rijen.size(), false, Image.FORMAT_RGBA8)
	for y in rijen.size(): for x in rijen[y].length(): if rijen[y][x] != ".": b.set_pixel(x, y, kleuren[rijen[y][x]])
	return b

static func _bloem_plaat(stap: int, kleur: Color) -> ImageTexture:
	if not _bloemen.has([stap, kleur]): _bloemen[[stap, kleur]] = ImageTexture.create_from_image(_uit_tekst(BLOEMEN[stap], {"r": GROEN["rand"].lerp(kleur, 0.18), "p": kleur, "h": HART, "g": GROEN["vol"]}))
	return _bloemen[[stap, kleur]]

## Een blaadje wijst schuin omhoog en opzij; `spiegel` = de andere kant op, `omlaag` = naar beneden.
static func _blad_plaat(stap: int, spiegel: bool, omlaag: bool) -> ImageTexture:
	var k := [stap, spiegel, omlaag]
	if not _bladen.has(k):
		var b := _uit_tekst(BLADEN[stap], {"r": GROEN["rand"], "g": GROEN["vol"], "l": GROEN["licht"]})
		if spiegel: b.flip_x()
		if omlaag: b.flip_y()
		_bladen[k] = ImageTexture.create_from_image(b)
	return _bladen[k]
