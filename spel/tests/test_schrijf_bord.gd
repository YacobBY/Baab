# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Schrijven in het bord zelf (ui/tekenvlak.gd met ui/tekenbord.gd): het hele woord ligt onder de hand, en het kind schrijft elke letter op zijn plek, in de vorm van die plek.

const MATEN := [Vector2(344, 352), Vector2(429, 383), Vector2(396, 352), Vector2(344, 300)]
const WOORDEN := ["naar", "ranaa", "naab", "baab"]
var _zei := []
var _uit := {}

func _vlak(woord: String, standen: Array, hoe := {}, maat := Vector2(344, 352)) -> TekenVlak:
	var v := TekenVlak.new()
	v.size = maat
	v.kent = PackedStringArray(["alif", "baa", "noen", "raa"])
	_vp.add_child(v)
	v.leg_bord(woord, standen, hoe)
	_luister(v)
	return v

func _luister(v: TekenVlak) -> void:
	_zei.clear()
	_uit = {}
	v.romp_af.connect(func() -> void: _zei.append("romp"))
	v.lichtje_geland.connect(func(_nr: int) -> void: _zei.append("lichtje"))
	v.niets.connect(func() -> void: _zei.append("niets"))
	v.andere.connect(func(soort: String, wie: String) -> void: _zei.append((soort + " " + wie).strip_edges()))
	v.klaar.connect(func(u: Dictionary) -> void:
		_uit = u
		_zei.append("klaar " + str(u["letter"])))

## Een vinger langs deze lijn, in eenheden op het vlak.
func _pen(v: TekenVlak, l: PackedVector2Array) -> void:
	v._neer(l[0], 2)
	for p in l: v._sleep(p)
	v._op()
func _wacht(v: TekenVlak, s: float) -> void: for i in int(s * 20.0): v._process(0.05)
## Zoals het moet: de romp, en dan de lichtjes.
func _schrijf(v: TekenVlak) -> void:
	_pen(v, v._punt)
	_wacht(v, 0.6)
	for p in v._gaten.duplicate(): if v._fase == "schrijft": _pen(v, PackedVector2Array([p]))
	_wacht(v, 1.6)

# ------------------------------------------------------------------ waar alles ligt

## De streek ligt midden op de letter van het bord, op elke plek van elk woord, en de letter past met zijn lichtjes helemaal op het bord.
func test_elke_letter_ligt_op_zijn_plek() -> void:
	await hoofd()
	for w: String in WOORDEN: for maat: Vector2 in MATEN:
		var v := _vlak(w, ["dof", "dof", "dof"], {}, maat)
		var ls: Array = Woorden.woord(w)["letters"]
		var s := Schrift.woord(w)
		for i in ls.size():
			var wat := "%s, letter %d, op %s" % [w, i, maat]
			v.vraag_letter(i, "gleuf")
			gelijk(v.teken, "%s_%s" % [ls[i]["wie"], ls[i]["vorm"]], wat)
			var hier := Rect2(v.bord.position + v.bord.vlak_van(i).position, v.bord.vlak_van(i).size)
			waar(Rect2(v.bord.position, v.bord.size).encloses(hier), wat + ": helemaal te zien: %s in %s" % [hier, v.bord.size])
			waar(hier.grow(2.0).encloses(Schrijver.kader([v._punt])), wat + ": de gleuf ligt op de letter")
			var vet := Rect2(v.bord.position + (Vector2(v.bord._doel) + s.vlak(i).position * v.bord._maat) * PixelVak.PX, s.vlak(i).size * v.bord._maat * PixelVak.PX)
			waar(vet.get_center().distance_to(hier.get_center()) < 22.0, wat + ": op dezelfde plek als in het lettertype (%s, %s)" % [vet, hier])
			for k in v._gaten.size(): waar(v._gaten[k].distance_to(v.bord.position + (Vector2(v.bord._doel) + s.lichtjes(i, v.bord._maat)[k]) * PixelVak.PX) < 5.0, wat + ": zijn lichtje ook")
			if v.bord.heeft_streepje(i):
				v.vraag_streepje(i, "gleuf")
				waar(Rect2(Vector2.ZERO, maat).grow(-12.0).encloses(Schrijver.kader([v._punt])), wat + ": de plek van zijn a-streepje ook")
				waar(Schrijver.kader([v._punt]).end.y < v._letter_onder().position.y + 4.0, wat + ": dat staat erboven")
		waar(v._schaal > 1.35, "%s op %s: groot genoeg voor een vinger (%.2f)" % [w, maat, v._schaal])
		v.free()
	ruim_op()

## Wie zijn buur vasthoudt heeft een gleuf die daar tegenaan loopt; een theedrinker niet.
func test_een_hand_naar_de_buur() -> void:
	await hoofd()
	for q: Array in [["naar", 0, true], ["naar", 1, false], ["ranaa", 0, false], ["ranaa", 1, true], ["baab", 0, true]]:
		var v := _vlak(q[0], ["dof", "dof", "dof"])
		v.vraag_letter(q[1], "gleuf")
		var eind := v._punt[-1]
		var buur: Vector2 = v.bord.past(q[1] + 1) * Schrijver.romp("%s_%s" % [v.bord.letter(q[1] + 1)["wie"], v.bord.letter(q[1] + 1)["vorm"]])[0][0]
		gelijk(eind.distance_to(buur) < 1.0, q[2], "%s, letter %d" % [q[0], q[1]])
		v.free()
	ruim_op()

# ------------------------------------------------------------------ schrijven

## Een heel woord, met elke hulp: elke letter komt op zijn bord te liggen, eerst zonder a-streepje, en dat schrijft het kind daarna.
func test_een_heel_woord() -> void:
	await hoofd()
	for w: String in WOORDEN: for hulp: String in ["gleuf", "pijlen", "hoofd"]:
		var v := _vlak(w, ["dof", "dof", "dof"])
		var ls: Array = Woorden.woord(w)["letters"]
		for i in ls.size():
			var wat := "%s %s, letter %d" % [w, hulp, i]
			v.vraag_letter(i, hulp)
			gelijk(v.bord.letter_stand(i), "weg", wat + ": zijn plek is open")
			_schrijf(v)
			gelijk([_uit.get("letter"), _uit.get("hulp"), _uit.get("keer")], [ls[i]["wie"], hulp, 1], wat)
			var streep: bool = v.bord.heeft_streepje(i)
			gelijk(v.bord.letter_stand(i), "kaal" if streep else "goud", wat + ": hij ligt in het bord")
			gelijk([v._lichtjes.size(), v._licht.visible], [0, false], wat + ": en het bord heeft hem overgenomen")
			if not streep: continue
			v.vraag_streepje(i, hulp)
			_schrijf(v)
			gelijk([_uit.get("letter"), v.bord.letter_stand(i)], ["streepje", "goud"], wat + ": en zijn streepje")
		v.free()
	ruim_op()

## Een nagedaan kind, met pijlen: gemeten 98 % de eerste keer goed, en 93 % als het anderhalf keer zo slordig is. In de gleuf mag een vinger er 10 eenheden naast zitten.
func test_een_kind_in_het_bord() -> void:
	await hoofd()
	var h := KinderHand.new(77)
	for q: Array in [[1.0, 94], [1.5, 84]]:
		h.slof = q[0]
		var goed := 0
		var van := 0
		for plek: Array in [["naar", 0], ["naar", 1], ["naar", 2], ["ranaa", 0], ["ranaa", 1], ["naab", 2]]: for i in 12:
			var v := _vlak(plek[0], ["goud", "goud", "goud"])
			v.vraag_letter(plek[1], "pijlen")
			var l: Array = h.teken(v.teken).map(func(x: PackedVector2Array) -> PackedVector2Array: return v._op_vlak() * x)
			var k := Schrijver.kader(l)
			var past := minf(1.0, minf(v.size.x * 0.92 / k.size.x, v.size.y * 0.92 / k.size.y))
			var zet := Transform2D(0.0, Vector2.ONE * past, 0.0, k.get_center().clamp(k.size * past * 0.5, v.size - k.size * past * 0.5) - k.get_center() * past)      # een kind schrijft op het bord, en niet ernaast
			for x: PackedVector2Array in l: _pen(v, zet * x)
			_wacht(v, 3.0)
			goed += int(_uit.get("keer", 0) == 1)
			van += 1
			v.free()
		print("      in het bord, slordigheid %.1f: %d van %d de eerste keer" % [q[0], goed, van])
		waar(goed * 100 >= van * int(q[1]), "slordigheid %.1f: %d van %d" % [q[0], goed, van])
	var mis := 0
	for plek: Array in [["naar", 0], ["naar", 1], ["ranaa", 0], ["baab", 0]]: for i in 10:
		var v := _vlak(plek[0], ["goud", "goud", "goud"])
		v.vraag_letter(plek[1], "gleuf")
		var naast := Vector2(h.r.randfn(0.0, 5.0), h.r.randfn(0.0, 5.0))
		var f := h.r.randf() * TAU
		var lijn := PackedVector2Array(range(0, v._punt.size(), 3).map(func(k: int) -> Vector2: return v._punt[k] + naast + Vector2(sin(k * 0.12 + f), cos(k * 0.1 + f)) * 7.0) + [v._punt[-1]])
		_pen(v, lijn)
		mis += int(not v._romp and _uit.is_empty())
		v.free()
	waar(mis <= 1, "in de gleuf ging het %d van de 40 keer mis" % mis)
	ruim_op()

## Los, zoals het kind hem leerde, op een smalle plek: dat is dezelfde letter, en op het bord wordt hij smal. En een Alif zonder haakje.
func test_de_losse_vorm_wordt_smal() -> void:
	await hoofd()
	for q: Array in [["naar", 0, "noen_los"], ["baab", 0, "baa_los"], ["naar", 1, "alif_los"]]:
		var v := _vlak(q[0], ["goud", "goud", "goud"])
		v.vraag_letter(q[1], "pijlen")
		var k := Schrijver.kader(Schrijver.romp(q[2]))
		var maat := 190.0 / maxf(k.size.x, k.size.y)
		var zet := Transform2D(0.0, Vector2.ONE * maat, 0.0, v.size * 0.5 - k.get_center() * maat)
		_pen(v, zet * Schrijver.romp(q[2])[0])
		_wacht(v, 0.6)
		for p in Schrijver.puntjes(q[2]): _pen(v, PackedVector2Array([zet * p]))
		_wacht(v, 3.0)
		gelijk([_uit.get("letter"), _uit.get("vorm"), _uit.get("keer")], [Schrijver.letter(q[2]), "begin" if q[1] == 0 else "eind", 1], "%s op de plek van %s" % [q[2], v.teken])
		v.free()
	ruim_op()

## Een andere letter hoort niet in dit bord: hij komt kijken, en het vak is weer open.
func test_een_andere_letter() -> void:
	await hoofd()
	var v := _vlak("naar", ["goud", "goud", "goud"])
	v.vraag_letter(0, "pijlen")
	_pen(v, v._op_vlak() * Schrijver.romp("noen_begin")[0])
	_pen(v, PackedVector2Array([v._op_vlak() * Schrijver.puntjes("baa_begin")[0]]))
	_wacht(v, 2.2)
	gelijk([_zei[-1], v.stand()["fase"], v.stand()["lijnen"], v.bord.letter_stand(0)], ["bekend baa", "schrijft", 0, "weg"], "met zijn lichtje onder is het Baa")
	v.free()
	ruim_op()

# ------------------------------------------------------------------ het a-streepje

func test_het_streepje() -> void:
	await hoofd()
	var v := _vlak("ranaa", ["kaal", "dof", "dof"])
	v.vraag_streepje(0, "gleuf")
	_pen(v, PackedVector2Array([v._punt[-1], v._punt[0]]))
	gelijk(_zei, ["niets"], "in de gleuf begint het bij de pijl")
	_pen(v, v._punt)
	_wacht(v, 0.3)
	gelijk(_uit.get("letter"), "streepje", "en dan staat het er")
	for hulp: String in ["pijlen", "hoofd"]:
		v.bord.zet_letter(0, "kaal", true)
		v.vraag_streepje(0, hulp)
		_uit = {}
		var r := v._letter_onder()
		_pen(v, PackedVector2Array([Vector2(r.position.x + 10, r.end.y - 4), Vector2(r.end.x - 10, r.end.y - 14)]))
		_wacht(v, 2.2)
		gelijk([_uit, v.stand()["lijnen"], v.stand()["fase"]], [{}, 0, "schrijft"], hulp + ": eronder telt niet, en het mag gewoon nog eens")
		_pen(v, PackedVector2Array([Vector2(r.position.x + 10, r.position.y - 34), Vector2(r.end.x - 20, r.position.y - 40)]))
		_wacht(v, 1.0)
		gelijk([_uit.get("letter"), v.bord.letter_stand(0)], ["streepje", "goud"], hulp + ": plat, van links naar rechts, erboven")
	v.free()
	ruim_op()

# ------------------------------------------------------------------ het bord schuift

func test_het_bord_schuift() -> void:
	await hoofd()
	Hoofd.rust = false
	var v := _vlak("naab", ["goud", "dof", "dof"])
	v.vraag_letter(1, "gleuf")
	_wacht(v, 0.1)
	var van := v.bord._nul
	v.bord.zet_letter(1, "goud", true)
	v.vraag_letter(2, "gleuf")
	gelijk([v.stand()["fase"], v._licht.visible], ["schuift", false], "de vorige gaat weg, de volgende komt")
	v.bord._process(0.2)
	waar(v.bord._nul.x > van.x + 5.0 and v.bord._nul.x < v.bord._doel.x, "het schuift, rustig aan")
	gelijk(v.zet(), {}, "de proefspeler wacht zolang")
	v._neer(v._punt[0], 1)
	gelijk([v.stand()["fase"], v.bord._nul, v._pen], ["schrijft", v.bord._doel, true], "wie al begint hoeft niet te wachten: dan ligt het er meteen")
	for p in v._punt: v._sleep(p)
	v._op()
	gelijk(_zei, ["romp"], "en die streek telt gewoon")
	v.free()
	ruim_op()

## Alif houdt zijn glas thee naast zijn kop. Schuift het bord op naar de volgende letter, dan is dat glas nog helemaal te zien: Stip zegt juist dan dat hij niet graag morst.
func test_het_glas_thee_blijft_heel() -> void:
	await hoofd()
	for maat: Vector2 in MATEN:
		var v := _vlak("naar", ["goud", "goud", "dof"], {}, maat)
		v.bord.geef_thee(1)
		v.vraag_letter(2, "pijlen")
		var b: Vector2 = (v.bord.size / PixelVak.PX).floor()
		var glas := Rect2(v.bord._glas_plek(1), Vector2(Bord.GLAS[0].length(), Bord.GLAS.size()) * 2.0)
		var raa: Rect2 = v.bord.vlak_van(2)
		waar(Rect2(Vector2.ZERO, b).encloses(glas), "%s: het glas van Alif staat op het bord: %s op %s" % [maat, glas, b])
		waar(not glas.intersects(Rect2(raa.position / PixelVak.PX, raa.size / PixelVak.PX)), "%s: en niet voor Raa: %s, %s" % [maat, glas, raa])
		v.free()
	ruim_op()

## De tablet draait midden in een letter: het bord ligt opnieuw, en wat het kind al schreef staat nog op zijn plek.
func test_draaien_in_het_bord() -> void:
	await hoofd()
	for hulp: String in ["gleuf", "pijlen"]:
		var v := _vlak("naar", ["goud", "dof", "dof"])
		v.vraag_letter(1, hulp)
		var n := v._punt.size()
		_pen(v, v._punt.slice(0, n / 2))
		v.size = Vector2(429, 383)
		waar(v._lijnen[0][-1].distance_to(v._punt[n / 2 - 1]) < 6.0, hulp + ": de halve letter ligt nog in het vak: %s, %s" % [v._lijnen[0][-1], v._punt[n / 2 - 1]])
		_pen(v, v._punt.slice(n / 2 - 2))
		_wacht(v, 0.8)
		gelijk(_uit.get("letter"), "alif", hulp + ": en is af te maken")
		v.free()
	ruim_op()

# ------------------------------------------------------------------ waar hoort het lichtje

## Zonder gaatje: het kind zet het lichtje waar het wil. Onder is het Baa, boven is het Noen, en dat mag hier ook. Twee is Taa, en die komt later.
func test_het_lichtje_kiest_wie_het_is() -> void:
	await hoofd()
	var hoe := {"schrijft": [0], "ook": ["noen_begin"]}
	for q: Array in [["onder", 1, "klaar baa"], ["boven", -1, "klaar noen"]]:
		for opzij: float in [-30.0, 0.0, 26.0]:
			var v := _vlak("baab", ["dof", "goud", "goud"], hoe)
			v.gaatje = false
			v.vraag_letter(0, "gleuf")
			v.ook = ["noen_begin"]
			var bij: Vector2 = v._op_vlak() * Schrijver.puntjes("noen_begin")[0]
			waar(Rect2(v.bord.position, v.bord.size).encloses(Rect2(bij, Vector2.ZERO).grow(16.0)) and Rect2(v.bord.position, v.bord.size).encloses(Rect2(v._gaten[0], Vector2.ZERO).grow(16.0)), "boven en onder is er plaats op het bord")
			_pen(v, v._punt)
			var k := Schrijver.kader([v._punt])
			_pen(v, PackedVector2Array([Vector2(k.get_center().x + opzij, k.end.y + 40.0 if q[1] > 0 else k.position.y - 36.0)]))
			_wacht(v, 0.6)
			gelijk(_zei[-1], q[2], "%s, %d opzij" % [q[0], opzij])
			gelijk(v.bord.letter_stand(0), "kaal" if q[1] > 0 else "weg", "alleen Baa komt in dit bord")
			v.free()
	var v := _vlak("baab", ["dof", "goud", "goud"], hoe)
	v.gaatje = false
	v.vraag_letter(0, "gleuf", true)
	v.ook = ["noen_begin"]
	gelijk([v.stand()["romp"], v.beurt().x, _zei], [true, -1, []], "de tweede keer staat het tandje er nog")
	for x: float in [14.0, -16.0]: _pen(v, PackedVector2Array([v._op_vlak() * (Vector2(20.0, -118.0) + Vector2(x, 0.0))]))
	_wacht(v, 0.6)
	gelijk(_zei[-1], "later taa", "twee boven")
	gelijk([v.stand()["romp"], v.stand()["lichtjes"], v.stand()["fase"]], [true, 0, "schrijft"], "het tandje blijft staan, de lichtjes gaan weer weg")
	v.free()
	ruim_op()

## Mag er ook een ander staan, dan past diens lichtje er ook bij. Op een langer bord blijft de letter zelf groot genoeg voor een vinger, en schuift het bord mee; bij de deur van Baba wil de
## regie het hele woord zien.
func test_er_is_plaats_voor_het_andere_lichtje() -> void:
	await hoofd()
	for maat: Vector2 in MATEN:
		var v := _vlak("nabaat", ["goud", "dof", "goud", "goud"], {"schrijft": [1], "ook": ["noen_midden"]}, maat)
		v.vraag_letter(1, "gleuf")
		var bord := Rect2(v.bord.position, v.bord.size)
		for t: String in ["baa_midden", "noen_midden"]: waar(bord.encloses(Rect2(v._op_vlak() * Schrijver.puntjes(t)[0], Vector2.ZERO).grow(v._dik * 1.4)), "nabaat op %s: het lichtje van %s past op het bord" % [maat, t])
		var los := _vlak("nabaat", ["goud", "dof", "goud", "goud"], {"schrijft": [1]}, maat)
		waar(v.bord._maat >= 0.7 * los.bord._maat, "nabaat op %s: het tandje blijft groot: %d, en anders %d" % [maat, v.bord._maat, los.bord._maat])
		v.free()
		los.free()
		var deur := _vlak("baab", ["dof", "goud", "goud"], {"schrijft": [0], "ook": ["noen_begin"], "heel": true}, maat)
		var past := (deur.bord.size / PixelVak.PX).floor() - Vector2.ONE * 2.0 * TekenBord.RUIM
		var woord: Vector2 = deur.bord._alles().size
		gelijk(deur.bord._maat, floori(minf(past.x / woord.x, past.y / woord.y)), "de deur van Baba op %s: het hele woord" % maat)
		deur.free()
	ruim_op()

## Een lichtje dat al boven het bord hangt vliegt naar waar het kind het wil; er komt er geen bij van de toren.
func test_het_lichtje_dat_er_al_zweeft() -> void:
	await hoofd()
	Hoofd.rust = false
	var v := _vlak("baab", ["dof", "goud", "goud"])
	v.vraag_letter(0, "gleuf", true)
	_wacht(v, 0.6)
	v.laat_zweven(Vector2(90, 60))
	var z := v._zwever
	for i in 10: z._process(0.1)
	waar(z.position.distance_to(Vector2(90, 60)) < 14.0, "het zweeft op zijn plek: %s" % z.position)
	_pen(v, PackedVector2Array([v._gaten[0]]))
	gelijk([v._zwever, v._lichtjes], [null, [z]], "dit lichtje is het")
	for i in 30: z._process(0.05)
	waar(z.ligt() and z.position.distance_to(v._gaten[0]) < 1.0, "en het landt waar het hoort")
	v.free()
	ruim_op()

## Het kind pakt dat lichtje op en sleept het naar zijn plek. Het gaat mee met de vinger, en waar het losgelaten wordt telt net als een tik daar. Alleen een tikje erop, of losgelaten
## op de letter zelf: dan springt het terug, en is er niets gekozen.
func test_het_lichtje_oppakken() -> void:
	await hoofd()
	Hoofd.rust = false
	for q: Array in [["onder", Vector2(20.0, 74.0), "baa"], ["boven", Vector2(20.0, -120.0), "noen"], ["op de letter", Vector2.INF, ""], ["ver weg", Vector2.INF, ""], ["een tikje", Vector2.ZERO, ""]]:
		for maat: Vector2 in MATEN:
			var v := _vlak("baab", ["dof", "goud", "goud"], {"schrijft": [0], "ook": ["noen_begin"]}, maat)
			v.gaatje = false
			v.vraag_letter(0, "gleuf", true)
			v.ook = ["noen_begin"]
			_wacht(v, 0.6)
			var hier := Vector2(v.bord.vlak_van(0).get_center().x - 74.0, 46.0) + v.bord.position      # zoals bordwerk.gd het neerhangt
			v.laat_zweven(v.global_position + hier)
			var z := v._zwever
			for i in 7: z._process(0.1)
			var naar: Vector2 = {"op de letter": v._punt[v._punt.size() / 2], "ver weg": Vector2(60, maat.y - 40.0), "een tikje": z.position + Vector2(4, 3)}.get(q[0], v._op_vlak() * q[1])
			v._neer(z.position + Vector2(12, -9), 2)
			for i in 12:
				v._sleep((hier + Vector2(12, -9)).lerp(naar, (i + 1) / 12.0))
				z._process(0.03)
				if i == 6 and q[0] != "een tikje": waar(z.position.distance_to(v._lijnen[-1][-1]) < 1.0, "%s: het gaat mee met de vinger" % q[0])
			v._op()
			if q[2] == "":
				gelijk([v._zwever == z, v._lichtjes.size(), v._lijnen.size()], [true, 0, 0], "%s op %s: er is niets gekozen" % [q[0], maat])
				for i in 20: z._process(0.05)
				waar(z.position.distance_to(hier) < 14.0, "%s op %s: het hangt weer waar het hing: %s" % [q[0], maat, z.position - hier])
			else:
				gelijk([v._zwever, v._lichtjes], [null, [z]], "%s op %s: dit lichtje is het" % [q[0], maat])
				for i in 30: z._process(0.05)
				_wacht(v, 2.5)
				gelijk(_uit.get("letter", ""), q[2], "%s op %s" % [q[0], maat])
			v.free()
			_uit = {}
	ruim_op()

# ------------------------------------------------------------------ voor de proefspeler

func test_de_proefspeler_schrijft_een_heel_bord() -> void:
	await hoofd()
	for w: String in WOORDEN: for hulp: String in ["gleuf", "pijlen", "hoofd"]:
		var v := _vlak(w, ["dof", "dof", "dof"])
		for i in 3: for streep: bool in [false, true]:
			if streep and not v.bord.heeft_streepje(i): continue
			if streep: v.vraag_streepje(i, hulp)
			else: v.vraag_letter(i, hulp)
			var n := 0
			while v.stand()["fase"] != "af" and n < 40:
				n += 1
				if v.zet().is_empty():
					_wacht(v, 0.3)
					continue
				var k := v.vlakken()
				_pen(v, PackedVector2Array([k["pen_van"].get_center(), k["pen_naar"].get_center()]))
			gelijk([v.stand()["fase"], v.stand()["keer"]], ["af", 1], "%s %s, letter %d%s, in %d halen" % [w, hulp, i, " streepje" if streep else "", n])
		v.free()
	ruim_op()
