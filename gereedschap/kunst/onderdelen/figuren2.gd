# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Losse platen van de zusjes, de tuinman en Nabil voor waar je maar een stukje van ze ziet: spel/beeld/figuren2.png + .json. `bak.sh figuren2`
## Vraag ze gewoon bij `figuren`: Platen.plaat("figuren", "noera/bed#0") en Kijkgat.los(r.wereld, "noera/bed#0", punt) kijken vanzelf ook in dit vel.
##   rana/bed  noera/bed  yara/bed     (0, 0) = midden onder haar kin, tussen de blaadjes. #0 #knipper #praat #nat, en _praat#0 en #1 om en om
##   noera/raam  yara/raam             (0, 0) = midden op de vensterbank: haar kop erboven, haar poten hangen er 3 overheen. #0 #knipper #praat, en _praat#0 en #1
##   zusjes/raam                       drie koppen in een raam, hetzelfde punt. #0 #praat #slaap (slaperig), en _praat#0 en #1, _slaap_praat#0 en #1
##   yara/hand                         haar hand van dichtbij, met de twee jojo's eronder: de letter Jaa past eroverheen (kern/dieren/_hand.gd). #0 #gloeit. (0, 0) = midden
##                                     onder de jojo's; haar arm loopt naar rechts het beeld uit. In de json staat bij "hand" waar de letter ligt (`vak`), en waar de jojo's hangen
##   tuinman/kruiwagen                 op zijn rug, wat er boven de rand uitsteekt: (0, 0) = midden op die rand. #0 #1 (zijn buik gaat op en neer) #schrik
##   tuinman/billen                    hij zit vast in het deurtje: (0, 0) = de vloer, midden in de opening. #0 #wiebel
##   nabil/pet                         alleen zijn pet, boven een muur: (0, 0) = midden op de rand
const Art := preload("res://kern/art.gd")
const Atlas := preload("res://kern/gasten_atlas.gd")
const Dier := preload("res://kern/dier.gd")
const Fig := preload("res://onderdelen/figuren.gd")
const Hand := preload("res://kern/dieren/_hand.gd")

const KOP := ["kop", "oor-1", "oor1", "strik", "knoop"]
const NIETS := Rect2i()

static func bak(uit: String) -> void:
	var at := Atlas.new()
	for wie: String in ["rana", "noera", "yara"]: _bed(at, wie)
	for wie: String in ["noera", "yara"]: _raam(at, wie)
	_drie(at)
	_tuinman(at)
	_pet(at)
	for q: String in ["0", "gloeit"]:
		var h: Array = Hand.maak(q == "gloeit")
		_zet(at, "yara/hand#" + q, h[0], h[1], h[2])
	at.bewaar(uit, "figuren2", 384, {"hand": {"yara/hand": Hand.punten()}})

# ------------------------------------------------------------------ gereedschap

## De kop van een poesje, recht van voren. Geeft [plaat, midden tussen haar ogen].
static func _kop(d: Object, houding: String, ook: Array = []) -> Array:
	d.oogkaart = Fig.RECHT
	var pl: Art.Plaat = Fig._beeld(d, houding, func(_px: Vector2, _q: Vector3, g: String) -> bool: return not g in KOP + ook)
	var oog: Vector3 = (d._naar(d._punt["oog"], 0) + d._naar(d._punt["oog_ver"], 0)) * 0.5
	return [pl, Vector2i(roundi(oog.x), roundi(oog.y))]

static func _stempel(img: Image, rijen: Array, kl: Dictionary, x: int, y: int) -> void:
	for j in rijen.size():
		for i in (rijen[j] as String).length():
			if kl.has(rijen[j][i]) and Rect2i(Vector2i.ZERO, img.get_size()).has_point(Vector2i(x + i, y + j)): img.set_pixel(x + i, y + j, kl[rijen[j][i]])

## Een groter vel om een plaat heen, zodat er iets bij past: [vel, dx, dy].
static func _ruim(pl: Art.Plaat, rand: int) -> Array:
	var img := Image.create_empty(pl.img.get_width() + rand * 2, pl.img.get_height() + rand * 2, false, Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(rand, rand))
	return [img, pl.dx - rand, pl.dy - rand]

static func _zet(at: Object, naam: String, img: Image, dx: int, dy: int) -> void:
	var uit := img.get_used_rect()
	at.zet(naam, img.get_region(uit), dx + uit.position.x, dy + uit.position.y)

# ------------------------------------------------------------------ tussen de bloemen

const KIN := 12                    ## zover onder haar ogen ligt (0, 0): een paar rijen onder haar kin, tussen de blaadjes
## De bloem op haar hoofd: een kleine pioen in dezelfde kleuren als de bloem met haar strik in de tuin (plekken/tuin/bed.gd). Zo zie je dat zij het was.
const PIOEN := ["..aaba..", ".abbabb.", "ababcbba", "abbcbabb", "babbbcbc", ".bbcbbc.", "..cbcc.."]
const BLOEMEN := {"rana": [Color("#FFF9E6"), Color("#FBEFDC"), Color("#DCCBCB"), Color("#897DA0")], "noera": [Color("#CDB6EC"), Color("#B196DB"), Color("#7C66AC"), Color("#53477A")], "yara": [Color("#FFCFD9"), Color("#F485AD"), Color("#C34F8B"), Color("#7D3E6C")]}
const WATER := [Color("#E2F6F4"), Color("#A4DAE8"), Color("#589AC2")]
const DRUP := [[".d.", "dbd", "bwb", ".b."], ["d", "b"], [".d", "db", "wb"], ["d.", "bd", "bw"]]

static func _bloem(img: Image, wie: String, x: int, y: int) -> void:
	var kl: Array = BLOEMEN[wie]
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: _stempel(img, PIOEN, {"a": kl[3], "b": kl[3], "c": kl[3]}, x + d.x, y + d.y)
	_stempel(img, PIOEN, {"a": kl[0], "b": kl[1], "c": kl[2]}, x, y)

## Splasj: het water loopt van haar kop, in straaltjes langs de rand, en er spatten druppels af.
static func _nat(img: Image, oog: Vector2i) -> void:
	var van := img.duplicate() as Image
	for x in img.get_width():
		var top := 0
		while top < img.get_height() and van.get_pixel(x, top).a < 0.5: top += 1
		if top > oog.y - 2: continue
		var lang: int = [1, 3, 2, 0, 1, 4, 2, 0, 3, 1, 0, 2][posmod(x * 5 + 3, 12)]      # hier en daar een straaltje
		for y in lang: img.set_pixel(x, top + 1 + y, WATER[0] if y == 0 else WATER[1])
	for q: Array in [[-15, -14, 0], [12, -17, 0], [-9, -25, 1], [3, -26, 2], [17, -8, 3], [-18, -4, 2], [-13, 7, 1], [13, 6, 0], [8, -23, 1], [-3, -23, 3]]:
		_stempel(img, DRUP[q[2]], {"w": WATER[0], "b": WATER[1], "d": WATER[2]}, oog.x + q[0], oog.y + q[1])

static func _bed(at: Object, wie: String) -> void:
	var d: Object = Dier.laad(wie)
	for q: Array in [["#0", "bed"], ["#knipper", "bed_knipper"], ["#praat", "bed_praat"], ["#nat", "bed_nat"]]:
		var k := _kop(d, q[1])
		var r := _ruim(k[0], 12)
		var img: Image = r[0]
		var oog: Vector2i = k[1] - Vector2i(r[1], r[2])
		var nat: bool = q[0] == "#nat"
		if nat: _nat(img, oog)
		_bloem(img, wie, oog.x - 1, oog.y - (17 if not nat else 14))
		_zet(at, wie + "/bed" + q[0], img, r[1] - k[1].x, r[2] - k[1].y - KIN)
	at.ook(wie + "/bed_praat#0", wie + "/bed#praat")
	at.ook(wie + "/bed_praat#1", wie + "/bed#0")

# ------------------------------------------------------------------ in een raam

const BANK := 7                    ## zover onder haar ogen ligt de vensterbank: haar poten hangen er 3 overheen

static func _raam(at: Object, wie: String) -> void:
	var d: Object = Dier.laad(wie)
	for q: Array in [["#0", "raam"], ["#knipper", "raam_knipper"], ["#praat", "raam_praat"]]:
		var k := _kop(d, q[1], ["poot2", "poot3"])
		_zet(at, wie + "/raam" + q[0], k[0].img, k[0].dx - k[1].x, k[0].dy - k[1].y - BANK)
	at.ook(wie + "/raam_praat#0", wie + "/raam#praat")
	at.ook(wie + "/raam_praat#1", wie + "/raam#0")

## Drie koppen naast elkaar, tegen elkaar aan gedrukt: Rana vooraan in het midden, haar zusjes half achter haar. Niet hoger dan een raam, want daarboven hangt een bord. Yara staat
## gespiegeld: dan zit haar strik aan de buitenkant.
const PLEK := {"noera": Vector2i(-13, -3), "yara": Vector2i(13, -3), "rana": Vector2i(0, 1)}
const LIJF := Vector2i(45, 60)     ## waar de vensterbank ligt op het vel

static func _drie(at: Object) -> void:
	for q: Array in [["raam#0", {"rana": "raam", "noera": "raam", "yara": "raam"}], ["raam#knipper", {"rana": "raam_knipper", "noera": "raam_knipper", "yara": "raam_knipper"}], ["raam#praat", {"rana": "raam_praat", "noera": "raam_praat", "yara": "raam_praat"}],
			["raam#slaap", {"rana": "raam_droom", "noera": "raam_slaap", "yara": "raam_slaap"}], ["raam_slaap_praat#0", {"rana": "raam_droom", "noera": "raam_slaap", "yara": "raam_slaap_praat"}]]:
		var img := Image.create_empty(LIJF.x * 2, 80, false, Image.FORMAT_RGBA8)
		for wie: String in PLEK:
			var k := _kop(Dier.laad(wie), q[1][wie], ["poot2", "poot3"])
			var pl: Art.Plaat = k[0]
			var dx: int = pl.dx - k[1].x
			if wie == "yara":
				pl.img.flip_x()
				dx = -dx - pl.img.get_width()
			img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), LIJF + PLEK[wie] + Vector2i(dx, pl.dy - k[1].y - BANK))
		_zet(at, "zusjes/" + str(q[0]), img, -LIJF.x, -LIJF.y)
	at.ook("zusjes/raam_praat#0", "zusjes/raam#praat")
	at.ook("zusjes/raam_praat#1", "zusjes/raam#0")
	at.ook("zusjes/raam_slaap_praat#1", "zusjes/raam#slaap")

# ------------------------------------------------------------------ de tuinman, en een pet

const RAND := 5                    ## zoveel van hem ligt er onder de rand van de kruiwagen ...
const MIDDEL := 16                 ## ... en zoveel als hij overeind schiet

static func _tuinman(at: Object) -> void:
	var d: Object = Dier.laad("tuinman")
	var heel := func(_px: Vector2, _q: Vector3, _g: String) -> bool: return false
	for q: Array in [["#0", "kruiwagen"], ["#1", "kruiwagen_adem"]]:
		var pl: Art.Plaat = Fig._beeld(d, q[1], func(px: Vector2, _w: Vector3, _g: String) -> bool: return px.y > -RAND)
		at.zet("tuinman/kruiwagen" + q[0], pl.img, pl.dx, pl.dy + RAND)
	var op: Art.Plaat = Fig._beeld(d, "kruiwagen_schrik", func(px: Vector2, _w: Vector3, _g: String) -> bool: return px.y > -MIDDEL)
	at.zet("tuinman/kruiwagen#schrik", op.img, op.dx, op.dy + MIDDEL)
	for q: Array in [["#0", "billen"], ["#wiebel", "billen_om"]]:
		var pl: Art.Plaat = Fig._beeld(d, q[1], heel)
		at.zet("tuinman/billen" + q[0], pl.img, pl.dx, pl.dy)

static func _pet(at: Object) -> void:
	var pl: Art.Plaat = Fig._beeld(Dier.laad("nabil"), "petje", func(_px: Vector2, _q: Vector3, g: String) -> bool: return g == "kop")
	at.zet("nabil/pet", pl.img, -pl.img.get_width() / 2, 1 - pl.img.get_height())
