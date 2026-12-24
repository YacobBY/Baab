# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Groot in de lucht, waar meer dan een letter goed is; en schilderen met de kwast, waar de streken blijven zoals het kind ze zette. Allebei zijn het standen van ui/tekenvlak.gd.

const VIER := ["baa", "noen", "raa", "alif"]
var _zei := []
var _uit := {}

func _luister(v: TekenVlak) -> void:
	_zei.clear()
	_uit = {}
	v.romp_af.connect(func() -> void: _zei.append("romp"))
	v.andere.connect(func(soort: String, wie: String) -> void: _zei.append((soort + " " + wie).strip_edges()))
	v.te_klein.connect(func() -> void: _zei.append("te klein"))
	v.klaar.connect(func(u: Dictionary) -> void:
		_uit = u
		_zei.append("klaar " + str(u["letter"])))

func _lucht(vraag: String, hulp := "hoofd", maat := Vector2(360, 474)) -> TekenVlak:
	var v := TekenVlak.new()
	v.stijl = "lucht"
	v.vlak = false
	v.size = maat
	v.binnen = Rect2(0, 0, maat.x, maat.y * 0.62)
	v.kent = PackedStringArray(VIER)
	_vp.add_child(v)
	v.vraag(vraag, "los", hulp)
	v.ook = Bordwerk._ook_goed([vraag] + VIER.filter(func(l: String) -> bool: return l != vraag))
	_luister(v)
	return v

func _pen(v: TekenVlak, l: PackedVector2Array) -> void:
	v._neer(l[0], 2)
	for p in l: v._sleep(p)
	v._op()
func _wacht(v: TekenVlak, s: float) -> void: for i in int(s * 20.0): v._process(0.05)

## Deze letter, zo groot, met zijn midden hier.
func _zet(t: String, midden: Vector2, maat: float) -> Transform2D: return Transform2D(0.0, Vector2.ONE * maat, 0.0, midden - Schrijver.kader(Schrijver.romp(t)).get_center() * maat)

# ------------------------------------------------------------------ in de lucht

## Welke van de vier het kind ook schrijft, waar in de lucht ook en hoe groot ook: het is goed, en `klaar` zegt welke het werd.
func test_elke_letter_is_goed() -> void:
	await hoofd()
	for vraag: String in VIER: for schreef: String in VIER: for q: Array in [[Vector2(180, 150), 1.4], [Vector2(230, 330), 0.9]]:
		var v := _lucht(vraag)
		var zet := _zet(schreef + "_los", q[0], q[1])
		_pen(v, zet * Schrijver.romp(schreef + "_los")[0])
		_wacht(v, 0.3)
		for p in Schrijver.puntjes(schreef + "_los"): _pen(v, PackedVector2Array([zet * p]))
		_wacht(v, 6.0)
		gelijk([_uit.get("letter"), _uit.get("hulp"), _uit.get("keer")], [schreef, "hoofd", 1], "%s gevraagd, %s geschreven, op %s" % [vraag, schreef, q[0]])
		if vraag != schreef: gelijk(v.teken, schreef + "_los", "het vlak is nu van die letter")
		v.free()
	ruim_op()

## Een halve Baa lijkt op een Raa. Dan gloeit eerst wat er aan Baa nog mist: gaat het kind verder, dan is het Baa; komt er niets meer, dan is het een Raa.
func test_een_halve_baa_krijgt_de_tijd() -> void:
	await hoofd()
	var l := Schrijver.romp("baa_los")[0]
	var zet := _zet("baa_los", Vector2(180, 150), 1.5)
	var v := _lucht("baa")
	_pen(v, zet * l.slice(0, l.size() / 2))
	_wacht(v, 2.2)
	gelijk([_zei, v._wenk.visible, v._straks.get("teken")], [[], true, "raa_los"], "er gloeit een stuk, en niemand zegt iets")
	_pen(v, zet * l.slice(l.size() / 2 - 1))
	_wacht(v, 0.6)
	gelijk([_zei, v._straks], [["romp"], {}], "het kind maakt hem af: Baa")
	_pen(v, PackedVector2Array([zet * Schrijver.puntjes("baa_los")[0]]))
	_wacht(v, 1.5)
	gelijk(_zei[-1], "klaar baa", "met zijn lichtje")
	v.free()
	v = _lucht("baa")
	_pen(v, zet * l.slice(0, l.size() / 2))
	_wacht(v, 5.4)
	gelijk(_zei[-1], "klaar raa", "en anders is het na vijf tellen een Raa")
	v.free()
	ruim_op()

## Wat er niet bij hoort: Baa als die er al was (dan komt hij kijken), Taa (die komt later), en gekrabbel.
func test_wat_in_de_lucht_niet_goed_is() -> void:
	await hoofd()
	var v := _lucht("noen")
	v.ook = Bordwerk._ook_goed(["noen", "alif"])
	var zet := _zet("baa_los", Vector2(180, 150), 1.4)
	_pen(v, zet * Schrijver.romp("baa_los")[0])
	_pen(v, PackedVector2Array([zet * Schrijver.puntjes("baa_los")[0]]))
	_wacht(v, 2.2)
	gelijk([_zei, v.stand()["lijnen"]], [["bekend baa"], 0], "Baa was al thuis")
	_zei.clear()
	_pen(v, zet * Schrijver.romp("baa_los")[0])
	for p in Schrijver.puntjes("taa_los"): _pen(v, PackedVector2Array([zet * p]))
	_wacht(v, 2.2)
	gelijk([_zei, v.hulp], [["later taa"], "pijlen"], "Taa komt later; en na twee keer komt er een pijl")
	v.free()
	ruim_op()

## Een letter zo klein als een duim zie je van ver niet. Hij blijft eerst staan: er komt een lichtje van de toren, dat halverwege rondkijkt. Dan gaat het terug, waait de letter weg, en licht
## hij op zo groot als hij hoort. Eerst was hij zomaar weg.
func test_te_klein_om_van_ver_te_zien() -> void:
	for maat: Vector2 in [Vector2(360, 474), Vector2(540, 560)]: for t: String in ["baa_los", "alif_los", "raa_los"]:
		await hoofd()
		Hoofd.rust = false
		var v := _lucht(t.get_slice("_", 0), "hoofd", maat)
		v.vandaan = Vector2(30, 230)
		var toren := v._hier_vandaan()
		var zet := _zet(t, Vector2(maat.x * 0.7, 120), 0.45 * v._schaal * 0.6)
		_pen(v, zet * Schrijver.romp(t)[0])
		_wacht(v, 1.7)
		gelijk([_zei, v._zoeker], [[], null], "%s: eerst mag het kind nog verder schrijven" % t)
		_wacht(v, 0.3)
		waar(is_instance_valid(v._zoeker), "%s: er komt een lichtje" % t)
		var daar: Vector2 = v._zoeker.naar
		waar(daar.distance_to(toren) > 30.0 and daar.distance_to(zet * Schrijver.kader(Schrijver.romp(t)).get_center()) > 30.0, "%s: tot halverwege, en niet tot bij de letter: %s" % [t, daar])
		gelijk([_zei, v.stand()["lijnen"]], [[], 1], "%s: zolang staat de letter er nog" % t)
		_wacht(v, 1.9)
		gelijk([_zei, v.stand()["lijnen"], v._zoeker, v.teken], [["te klein"], 0, null, t], "%s: het gaat terug, en de lucht is weer leeg" % t)
		_wacht(v, 0.5)
		waar(v._letter.visible, "%s: de letter licht op, zo groot als hij hoort" % t)
		v.free()
		ruim_op()

## Begint het kind al opnieuw terwijl het lichtje nog zoekt, dan schrijft het gewoon: niemand zegt iets, en het kleine telt niet mee.
func test_meteen_groter() -> void:
	await hoofd()
	Hoofd.rust = false
	var v := _lucht("alif")
	_pen(v, PackedVector2Array([Vector2(200, 60), Vector2(201, 84), Vector2(200, 104)]))
	_wacht(v, 2.4)
	waar(is_instance_valid(v._zoeker), "het lichtje zoekt")
	_pen(v, PackedVector2Array(range(24).map(func(i: int) -> Vector2: return Vector2(100, 40 + i * 9))))
	gelijk([v._zoeker, v.stand()["lijnen"]], [null, 1], "het gaat terug, en alleen wat het kind nu schrijft staat er")
	Hoofd.rust = true
	_wacht(v, 3.0)
	gelijk(_zei, ["klaar alif"], "en dat is Alif")
	v.free()
	ruim_op()

## Een tikje op de lucht is geen letter: daar komt geen lichtje voor kijken.
func test_een_tikje_is_geen_letter() -> void:
	await hoofd()
	Hoofd.rust = false
	var v := _lucht("baa")
	_pen(v, PackedVector2Array([Vector2(200, 60)]))
	_wacht(v, 2.2)
	gelijk([_zei, v._zoeker, v.stand()["lijnen"]], [[], null, 0], "niemand zegt iets, en de lucht is weer leeg")
	v.free()
	ruim_op()

## Er loopt geen uitgerekend licht waar niets te zien is: uit het hoofd en met pijlen is de laag van de gleuf uit, en van de lijn wordt alleen het stuk waar hij loopt getekend.
func test_er_wordt_niets_voor_niets_getekend() -> void:
	await hoofd()
	var v := _lucht("alif")
	_wacht(v, 0.2)
	gelijk([v._letter.visible, v._inkt.visible], [false, false], "een lege lucht")
	_pen(v, PackedVector2Array([Vector2(200, 60), Vector2(202, 140), Vector2(200, 220)]))
	_wacht(v, 0.1)
	var r := Rect2(v._inkt.vak)
	waar(v._inkt.visible and r.size.x < 70.0 and r.size.y < 180.0 and r.has_point(Vector2(200, 140) / PixelVak.PX + Vector2.ONE * v._inkt.rand), "alleen om de lijn heen: %s" % r)
	v.licht_op()
	_wacht(v, 0.3)
	waar(v._letter.visible, "licht de letter op, dan wel")
	v.free()
	ruim_op()

# ------------------------------------------------------------------ met de kwast

func _schilder(kleur := "blauw") -> Array:
	var v := TekenVlak.new()
	v.size = Vector2(344, 352)
	v.stijl = "kaal"
	v.kent = PackedStringArray(VIER)
	v.kwast = EigenBord.KLEUR[kleur]
	_vp.add_child(v)
	var s := Streken.leeg(Woorden.woord("naab"), EigenBord.KLEUR[kleur])
	v.leg_bord("naab", ["weg", "weg", "weg"], {"letters": s})
	_luister(v)
	return [v, s]

## De streek die blijft staan is precies die van het kind, ook als hij wiebelt; hij staat in letterhonderdsten van het hele woord.
func test_de_streken_blijven_van_het_kind() -> void:
	await hoofd()
	var q := _schilder()
	var v: TekenVlak = q[0]
	var s: Streken = q[1]
	v.vraag_letter(0, "hoofd")
	var l := PackedVector2Array(range(v._punt.size()).map(func(i: int) -> Vector2: return v._punt[i] + Vector2(6.0 * sin(i * 0.5), 5.0 * cos(i * 0.4))))
	_pen(v, l)
	_wacht(v, 0.6)
	_pen(v, PackedVector2Array([v._gaten[0] + Vector2(-14, 4)]))
	_wacht(v, 1.6)
	gelijk([_uit.get("letter"), v.bord.letter_stand(0), s.staat(0), s.lijnen[0].size()], ["noen", "kaal", true, 1], "Noen staat er")
	var ver := 0.0
	var terug := v.bord.past(0) * s.van_letter(0).affine_inverse()
	for p: Vector2 in s.lijnen[0][0]: ver = maxf(ver, (terug * p).distance_to(TekenLicht.dichtst(terug * p, v._lijnen[0])))
	waar(ver < 0.6, "nergens verder dan een halve eenheid van waar de vinger was: %.2f" % ver)
	waar((terug * (s.letters[0]["lichtjes"][0] * Schrift.HONDERD)).distance_to(v._gaten[0] + Vector2(-14, 4)) < 3.0, "en het lichtje ligt waar het kind het zette")
	v.free()
	ruim_op()

## Schrijft het kind veel te groot, of ver naast zijn plek, dan schuift de letter erheen; de vorm blijft dezelfde. Anders wordt het geen woord.
func test_ver_ernaast_schuift_op_zijn_plek() -> void:
	await hoofd()
	var q := _schilder()
	var v: TekenVlak = q[0]
	var s: Streken = q[1]
	v.vraag_letter(1, "hoofd")
	var zet := _zet("alif_eind", Vector2(70, 170), 2.1)
	_pen(v, zet * Schrijver.romp("alif_eind")[0])
	_wacht(v, 1.0)
	var k := Schrijver.kader(s.lijnen[1])
	var hoort := s.van_letter(1) * Schrijver.kader(Schrijver.romp("alif_eind"))
	waar(k.get_center().distance_to(hoort.get_center()) < 17.0, "bij zijn plek: %s, %s" % [k, hoort])
	waar(k.size.y > hoort.size.y * 1.15 and k.size.y < hoort.size.y * 1.25, "groot mag, maar niet te: %.0f tegen %.0f" % [k.size.y, hoort.size.y])
	waar(absf(k.size.x / k.size.y - hoort.size.x / hoort.size.y) < 0.02, "de vorm is dezelfde")
	v.free()
	ruim_op()

## Noen en Alif schreef het kind los van elkaar. Is er een gat tussen, dan komt er een arm bij in dezelfde verf.
func test_ze_pakken_elkaars_hand() -> void:
	var s := Streken.leeg(Woorden.woord("naab"), EigenBord.KLEUR["geel"])
	s.zet(0, [s.van_letter(0) * Schrijver.romp("noen_begin")[0].slice(0, 30)])
	s.geef_hand(0)
	gelijk(s.lijnen[0].size(), 1, "zijn buur is er nog niet")
	s.zet(1, [s.van_letter(1) * Schrijver.romp("alif_eind")[0].slice(4)])
	s.geef_hand(1)
	gelijk([s.lijnen[0].size(), s.lijnen[1].size()], [2, 1], "nu wel: Noen steekt zijn arm uit")
	s.zet(2, [s.van_letter(2) * Schrijver.romp("baa_los")[0]])
	s.geef_hand(2)
	gelijk([s.lijnen[1].size(), s.lijnen[2].size()], [1, 1], "Alif geeft de volgende geen hand")

## Met de kwast blijft staan wat er staat, dus daar moet de vorm wel kloppen: is hij los in plaats van smal, dan licht de smalle even op.
func test_los_waar_smal_hoort() -> void:
	await hoofd()
	var v: TekenVlak = _schilder()[0]
	v.vraag_letter(0, "hoofd")
	var zet := _zet("noen_los", Vector2(172, 190), 1.7)
	_pen(v, zet * Schrijver.romp("noen_los")[0])
	_pen(v, PackedVector2Array([zet * Schrijver.puntjes("noen_los")[0]]))
	_wacht(v, 0.8)
	gelijk([_uit, v.stand()["lijnen"], v._letter.visible], [{}, 0, true], "het bord is weer leeg, en de smalle Noen licht op")
	v.free()
	ruim_op()
