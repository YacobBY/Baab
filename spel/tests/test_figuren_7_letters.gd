# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://tests/dierproef.gd"
## Sabir de slak, de trommel en Zafir (verhaal 7; gereedschap/kunst/kern/dieren/slak.gd, trommel.gd en zafir.gd): past Saad over de slak en de dikke Taa over de trommel, hangt hun lichtje waar dat van Daad en van
## de dikke Dhaa hoort, en zijn ze klein genoeg?
const SLAK := ["rust", "rustB", "wiegA", "wiegB", "knipper", "kijkA", "kijkB", "krult", "in1", "in2", "letter", "lichtje", "lichtje_knipper", "lichtje_letter", "drup", "zitA", "zitB", "zit_knipper", "zit_in2"]
const TROMMEL := ["rust", "tokA", "tokB", "drup", "zonder", "stok", "lichtje", "drupje"]
const ZAFIR := ["rust", "hangtA", "hangtB", "blijA", "blijB", "knipper", "lichtA", "lichtB", "zit", "zit_blij", "zit_dicht"]

static func _goud(k: Color) -> bool: return k.h > 0.10 and k.h < 0.17 and k.s > 0.15 and k.v > 0.95
static func _pupil(k: Color) -> bool: return k.v < 0.32

func _vak_van(wie: String, naam: String) -> Rect2:
	var l: Array = _lees("dieren/" + wie)[1]["rollen"][wie][naam]
	return Rect2(l[0], l[1], l[2], l[3])

func test_elke_houding() -> void:
	_houdingen("slak", SLAK, [0, 3])
	_houdingen("trommel", TROMMEL, [0, 3])
	_houdingen("zafir", ZAFIR, [0, 3])

func test_saad_past_over_de_slak() -> void:
	for h: String in ["rust", "kijkA", "krult", "in2", "letter", "lichtje"]: gelijk(_letter_past("saad", _vak_van("slak", "letter"), "dieren/slak", "slak/%s/0" % h).size(), 0, "Saad heeft geen lichtje")

func test_de_dikke_taa_past_over_de_trommel() -> void:
	for h: String in ["rust", "tokA", "lichtje"]:
		gelijk(_letter_past("taa_dik", _vak_van("trommel", "letter"), "dieren/trommel", "trommel/%s/0" % h).size(), 0, "de dikke Taa heeft geen lichtje")
	# zijn stok is een tweede streek: die ligt op de stok, en zonder stok ligt hij in de lucht
	var vak := _vak_van("trommel", "letter")
	var raak := func(naam: String) -> float:
		var f := LetterFiguur.maak("taa_dik", 110.0)
		var om := Rect2(f._om)
		var s: float = 110.0 / 102.0 / PixelVak.PX
		var stok := Array(Schrijver.romp("taa_dik_los")[1])
		var img := _plaat("trommel", naam)
		return float(stok.filter(func(u: Vector2) -> bool:
			var z := Vector2i((vak.position + (u * s - om.position) / om.size * vak.size - Vector2(_vak("trommel", naam).position)).floor())
			return Rect2i(Vector2i.ZERO, img.get_size()).has_point(z) and img.get_pixelv(z).a > 0.95).size()) / stok.size()
	waar(raak.call("rust") > 0.98, "de stok van de letter ligt op de stok: %.2f" % raak.call("rust"))
	waar(raak.call("zonder") < 0.4, "en zonder stok niet: %.2f" % raak.call("zonder"))

## Hun lichtje hangt waar dat van de letter hoort, en is er alleen als het moet.
func test_het_lichtje() -> void:
	for q: Array in [["slak", "daad", "letter_daad", "drup"], ["trommel", "dhaa_dik", "letter_dhaa", "drupje"]]:
		var punten := _letter_past(q[1], _vak_van(q[0], q[2]), "dieren/" + q[0], q[0] + "/lichtje/0")
		gelijk(punten.size(), 1, q[1] + " heeft een lichtje")
		waar(_vak(q[0], q[3]).has_point(punten[0]), "%s: het losse lichtje hangt daar: %s in %s" % [q[1], punten[0], _vak(q[0], q[3])])
		var o: Vector2i = punten[0] - _vak(q[0], "lichtje").position
		waar(_goud(_plaat(q[0], "lichtje").get_pixelv(o)), q[1] + ": daar brandt het")
		var r: Vector2i = punten[0] - _vak(q[0], "rust").position
		waar(not _vak(q[0], "rust").has_point(punten[0]) or _plaat(q[0], "rust").get_pixelv(r).a < 0.5, q[1] + ": en zonder lichtje is het daar leeg")

## Ligt de letter met ogen op hem, dan heeft hij er zelf geen: anders kijken er vier.
func test_zonder_ogen() -> void:
	waar(_tel(_plaat("slak", "rust"), _pupil) > _tel(_plaat("slak", "letter"), _pupil), "rust %d, letter %d" % [_tel(_plaat("slak", "rust"), _pupil), _tel(_plaat("slak", "letter"), _pupil)])

## Rechts van de rand rust zijn huisje op de steen; links hangt hij erover, en zijn kop komt weer omhoog.
func test_hij_hangt_over_de_rand() -> void:
	var img := _plaat("slak", "letter")
	var o := _vak("slak", "letter").position
	var onder := func(x0: int, x1: int) -> int:
		var uit := -99
		for x in range(x0, x1): for y in img.get_height(): if x - o.x >= 0 and x - o.x < img.get_width() and img.get_pixel(x - o.x, y).a > 0.5: uit = maxi(uit, y + o.y)
		return uit
	waar(onder.call(8, 22) <= 2, "zijn huisje zakt niet door de richel: %d" % onder.call(8, 22))
	waar(onder.call(-18, -6) >= 12, "zijn lijf hangt diep: %d" % onder.call(-18, -6))
	waar(o.y <= -16, "en zijn huisje steekt erboven uit: %d" % o.y)

## Klein leven: niet groter dan jij, en Zafir niet groter dan een kers.
func test_klein() -> void:
	waar(_vak("slak", "rust").size.x <= 56 and _vak("slak", "rust").size.y <= 42, "de slak: %s" % _vak("slak", "rust"))
	waar(_vak("zafir", "rust").size.x <= 18 and _vak("zafir", "rust").size.x > _rechthoek("dieren/zayn", "zayn/rust/0").size.x, "Zafir is iets dikker dan Zayn: %s" % _vak("zafir", "rust"))
	waar(_vak("trommel", "rust").size.x <= 56, "de trommel: %s" % _vak("trommel", "rust"))
	var s := _rechthoek("figuren20", "schaduw/hommel#0")
	waar(s.size.x > 80 and s.size.y > 60, "en zijn schaduw is zo groot als een kast: %s" % s)

func test_zafir_vliegt_zoals_zayn() -> void:
	var h := await hoofd()
	var w: Scherm = await h.ga("wereld", {"plek": "kade"}.merged(Reis.SPELERS))
	var z = load("res://ui/zayn.gd").maak(w, Vector2(120, 90), INF, "zafir")
	gelijk(z.texture.region if z.texture is AtlasTexture else z.texture, Platen.plaat("dieren", "zafir/hangtA/0").tex.region if z.texture is AtlasTexture else Platen.plaat("dieren", "zafir/hangtA/0").tex, "hij hangt")
	z.licht = true
	gelijk(z.texture.region if z.texture is AtlasTexture else z.texture, Platen.plaat("dieren", "zafir/lichtA/0").tex.region if z.texture is AtlasTexture else Platen.plaat("dieren", "zafir/lichtA/0").tex, "met een lichtje onder zijn buik")
	await z.vliegt(Vector2(60, 60), 0.2)
	gelijk(z.plek(), Vector2(60, 60), "hij komt aan")
	var b = load("res://ui/zayn.gd").maak(w, Vector2(20, 20))
	gelijk(b.wie, "zayn", "zonder naam is het nog steeds Zayn")
	ruim_op()

func test_in_de_wereld() -> void:
	var h := await hoofd()
	var w: Scherm = await h.ga("wereld", {"plek": "kade"}.merged(Reis.SPELERS))
	for wie: String in ["slak", "trommel"]:
		var n: Node2D = w.zet_dier({"id": wie, "plaat": wie, "staplek": "midden"})
		waar(not n.mag_wippen(), wie + " wipt niet op: hij zit vast aan zijn rand")
		for k in 4:
			n.kijkt = k
			gelijk(n.kant(), 0, wie + " draait niet om: dan stond de letter in spiegelbeeld")
	ruim_op()
