# SPDX-License-Identifier: GPL-3.0-or-later
extends Toneelproef
## Een letter in het midden van een woord (Noen in banaat): een tandje op een lijn, met aan twee kanten een arm. En Raa naast Daal: allebei een bocht, en alleen Daal heeft een hoek. Gemeten met de
## nagemaakte kinderhand (kinderhand.gd); de lotingen liggen vast.

const MIDDEN := ["baa_midden", "noen_midden", "taa_midden", "jaa_midden"]

func _deel(goed: int, van: int) -> float: return 100.0 * goed / maxi(van, 1)

## De armen mogen zo lang zijn als het kind wil, aan elke kant: hier tot drie keer zo lang als het tandje zelf. Gemeten, over 432: 92 %.
func test_twee_armen_van_elke_lengte() -> void:
	var h := KinderHand.new(51)
	var goed := 0
	var van := 0
	for t: String in MIDDEN: for rechts: float in [0.0, 40.0, 80.0]: for links: float in [0.0, 40.0, 80.0]: for i in 12:
		var l := Schrijver.romp(t)[0]
		var heel := PackedVector2Array(range(int(rechts / 3.0), 0, -1).map(func(k: int) -> Vector2: return l[0] + Vector2(3.0 * k, 0.0)))
		heel.append_array(l)
		for k in int(links / 3.0): heel.append(heel[-1] - Vector2(3.0, 0.0))
		var u := Schrijver.oordeel(t, h.hand([heel], Schrijver.puntjes(t)))
		goed += int(u["soort"] == "goed")
		van += 1
	print("      een tandje met twee armen: %.1f %% van %d" % [_deel(goed, van), van])
	waar(_deel(goed, van) >= 88.0, "met twee armen: %.1f %%" % _deel(goed, van))

## Een tandje mag laag, hoog, scheef of rond zijn. Maar een lijn zonder tandje, twee tandjes, een kuil of een punt zonder armen is er geen.
func test_wat_een_tandje_is() -> void:
	var punt := [PackedVector2Array([Vector2(35, -92)])]
	for q: Array in [["laag", "90,10 60,10 45,24 30,10 -20,10", true], ["hoog", "80,10 55,12 45,60 35,12 0,10", true], ["scheef", "80,-5 55,2 45,30 32,8 -10,20", true], ["een heuvel", "80,10 60,20 45,34 30,20 0,10", true], ["met een kras omhoog", "80,10 45,10 | 45,45 | 45,10 0,10", true],
			["een lijn", "90,10 40,11 -20,10", false], ["twee tandjes", "110,10 85,10 80,40 74,10 45,10 40,40 34,10 0,10", false], ["een kuil", "80,30 60,28 45,0 30,28 0,30", false], ["een punt zonder armen", "50,10 45,90 40,10", false], ["alleen de eerste helft", "90,10 60,10 45,40", false]]:
		var u := Schrijver.oordeel("noen_midden", Schrijver.lees(q[1]) + punt)
		gelijk(u["soort"] == "goed", q[2], "%s: %s" % [q[0], u["soort"]])

## Zoals het kind hem leerde (los), of zoals hij vooraan staat (met een arm), is op die plek ook goed.
func test_de_andere_vormen_op_een_plek_in_het_midden() -> void:
	await hoofd()
	for q: Array in [["noen_los", 78], ["noen_begin", 85], ["noen_midden", 88]]:
		var h := KinderHand.new(52)
		var goed := 0
		for i in 50:
			var v := TekenVlak.new()
			v.size = Vector2(344, 352)
			v.kent = PackedStringArray(["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa"])
			_vp.add_child(v)
			var uit := []
			v.klaar.connect(func(u: Dictionary) -> void: uit.append(u))
			v.leg_bord("banaat", ["goud", "weg", "dof", "dof"])
			v.vraag_letter(1, "pijlen")
			var l: Array = h.teken(q[0]).map(func(x: PackedVector2Array) -> PackedVector2Array: return v._op_vlak() * x)
			var k := Schrijver.kader(l)
			var past := minf(1.0, minf(v.size.x * 0.92 / k.size.x, v.size.y * 0.92 / k.size.y))
			var zet := Transform2D(0.0, Vector2.ONE * past, 0.0, k.get_center().clamp(k.size * past * 0.5, v.size - k.size * past * 0.5) - k.get_center() * past)
			for x: PackedVector2Array in l:
				_pen_neer(v, zet * x[0])
				for p in x: _pen_naar(v, zet * p)
				_pen_op(v)
			for n in 60: v._process(0.05)
			goed += int(not uit.is_empty() and uit[0]["letter"] == "noen" and uit[0]["keer"] == 1)
			v.free()
		print("      %s op de plek in het midden: %d van 50 de eerste keer" % [q[0], goed])
		waar(goed * 100 >= 50 * int(q[1]), "%s: %d van 50" % [q[0], goed])
	ruim_op()

## De gleuf van Noen in het midden loopt van de arm van Baa tot aan Alif, en Baa reikt tot aan Noen: zo zit alles aan elkaar.
func test_alles_zit_aan_elkaar() -> void:
	await hoofd()
	for w: String in ["banaat", "nabaat"]:
		var v := TekenVlak.new()
		v.size = Vector2(344, 352)
		_vp.add_child(v)
		v.leg_bord(w, ["dof", "dof", "dof", "dof"])
		var eind := Vector2.ZERO
		for i in 3:
			v.vraag_letter(i, "gleuf")
			var begin: Vector2 = v._op_vlak().affine_inverse() * v._punt[0]
			if i > 0: waar(eind.distance_to(v.bord.past(i) * begin - v.bord.past(i).origin + v.bord.schrift().nul(i) * Schrift.HONDERD * v.bord.schaal()) < 2.0, "%s: letter %d begint waar de vorige ophoudt" % [w, i])
			eind = v._punt[-1] - v._nul + v.bord.schrift().nul(i) * Schrift.HONDERD * v.bord.schaal()
			_schrijf(v)
			for n in 20: v._process(0.05)
			if not v._gaten.is_empty():
				_schrijf(v)
				for n in 20: v._process(0.05)
			gelijk(v.stand()["fase"], "af", "%s, letter %d is te schrijven" % [w, i])
		v.free()
	ruim_op()

# ------------------------------------------------------------------ Raa en Daal

## Gemeten, over 300: een Daal bij Daal 97 %, een Raa bij Raa 95 %, een Raa bij Daal 11 % en een Daal bij Raa 10 %. Sinds Daal plat op zijn voet ligt (25 december 2026) lijkt hij meer op Raa:
## ook met alle punten van de streek erbij gaat het in 6 van de 100 mis. Dan gaat voor wat er gevraagd werd: een kind dat het goed doet krijgt geen andere letter terug.
## Met de voet die eerst schuin wegzakte (`OUD`): wie Daal zo leerde schrijft hem nog goed.
const OUD := "44,88 58,69 80,43 67,19 34,14 12,4"
func test_raa_naast_daal() -> void:
	for q: Array in [["daal_los", "daal_los", 95, 100], ["raa_los", "raa_los", 94, 100], ["daal_los", "raa_los", 0, 13], ["raa_los", "daal_los", 0, 12], ["daal_los", "oud", 94, 100]]:
		var goed := 0
		for i in 300: goed += int(Schrijver.oordeel(q[0], KinderHand.new(i * 11 + 3).hand(Schrijver.lees(OUD)) if q[1] == "oud" else KinderHand.new(i * 11 + 3).teken(q[1]))["soort"] == "goed")
		print("      gevraagd %s, geschreven %s: %.1f %% goed" % [q[0], q[1], _deel(goed, 300)])
		waar(_deel(goed, 300) >= q[2] and _deel(goed, 300) <= q[3], "gevraagd %s, geschreven %s: %.1f %%" % [q[0], q[1], _deel(goed, 300)])

## Kent het kind Daal nog niet, dan is een Raa met een hoekje gewoon een Raa: zo blijft het in verhaal 1 zoals het was.
func test_wie_daal_niet_kent() -> void:
	var goed := 0
	for i in 200:
		var u := Schrijver.oordeel("raa_los", KinderHand.new(i * 11 + 3).teken("daal_los"), Transform2D(), [], ["waaw", "daal", "jaa"])
		waar(u["letter"] != "daal", "Daal bestaat nog niet")
		goed += int(u["soort"] == "goed")
	waar(goed > 120, "van 200 hoekige bochten zijn er %d een Raa" % goed)
	await hoofd()
	var v := TekenVlak.new()
	v.size = Vector2(344, 352)
	_vp.add_child(v)
	for q: Array in [[["baa", "alif", "noen", "raa"], "goed"], [["baa", "alif", "noen", "raa", "taa", "waaw", "daal"], "ander"]]:
		v.kent = PackedStringArray(q[0])
		v.vraag("raa", "los", "pijlen")
		gelijk(v._oordeel([v._op_vlak() * Schrijver.romp("daal_los")[0]])["soort"], q[1], "het vlak weet wie het kind kent: %s" % [q[0]])
	v.free()
	ruim_op()

## In de lucht zijn de vier nieuwe letters goed. Schrijft het kind een Raa, dan is dat geen slordige Daal: die is al thuis, en komt even kijken.
func test_een_raa_in_de_lucht_is_geen_daal() -> void:
	var ook := ["waaw_los", "daal_los", "jaa_los", "taa_begin", "jaa_begin"]
	var raa := 0
	var toch := 0
	var daal := 0
	for i in 100:
		var u := Schrijver.oordeel("taa_los", KinderHand.new(i * 11 + 3).teken("raa_los"), Transform2D(), ook)
		raa += int(u["soort"] == "ander" and u["letter"] == "raa")
		toch += int(u["soort"] == "goed")
		u = Schrijver.oordeel("taa_los", KinderHand.new(i * 11 + 3).teken("daal_los"), Transform2D(), ook)
		daal += int(u["soort"] == "goed" and u["letter"] == "daal")
	waar(raa >= 60 and toch <= 14, "Raa herkend: %d van 100, en %d keer toch goedgekeurd" % [raa, toch])
	waar(daal >= 90, "Daal goedgekeurd: %d van 100" % daal)
