# SPDX-License-Identifier: GPL-3.0-or-later
extends Toneelproef
## Je boekje (ui/boekje.gd, ui/paneel.gd): vier letters op een bladzijde, open in de balk, en het handschrift van het kind.

const ACHT := ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa"]
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(375, 667), Vector2i(390, 844), Vector2i(480, 640), Vector2i(600, 800)]

func _met_boekje(maat := Vector2i(360, 640)) -> Regie:
	var r := await _toneel(maat)
	r.nummer = 11
	Staat.begin_van(11)
	Staat.gegevens["thuis"] = ACHT.duplicate()
	Staat.gegevens["tas"] = ["kwast", "briefje", "boekje"]
	r.paneel.leg()
	r._leg()
	_gezegd.clear()
	return r

func test_wie_erin_staat() -> void:
	var r := await _met_boekje()
	gelijk([Boekje.hoeveel(), Boekje.op(0), Boekje.op(1), Boekje.bladzijde("jaa")], [2, ACHT.slice(0, 4), ACHT.slice(4), 1], "vier op een bladzijde")
	gelijk(Paneel.rijen()[0], [], "de letters van eerder liggen niet meer op de tas")
	var dingen: Array = r.paneel._rij.get_children().filter(func(k: Control) -> bool: return str(k.get_meta("wat")).begins_with("tas/")).map(func(k: Control) -> String: return str(k.get_meta("wat")))
	gelijk(dingen, ["tas/boekje", "tas/kwast", "tas/briefje"], "het boekje ligt vooraan")
	await _weg()

## Zonder boekje, in verhaal 1 en 2, is alles zoals het was. En in hoofdstukje 11, tot Baba het geeft, liggen de acht zoals ze lagen.
func test_zonder_boekje() -> void:
	var r := await _met_boekje()
	Staat.gegevens["tas"] = ["kwast"]
	gelijk(Paneel.rijen(), [ACHT.slice(0, 4), ACHT.slice(4)], "twee rijen van vier")
	r.paneel.leg()
	r.paneel.boekje_open("baa")
	gelijk([r.paneel.boekje_is_open(), r.paneel.vakje("tas/boekje")], [false, null], "er gaat niets open")
	Staat.nu = 7
	gelijk(Paneel.rijen(), [ACHT.slice(0, 4), ACHT.slice(4)], "verhaal 2")
	Staat.nu = 3
	gelijk(Paneel.rijen(), [ACHT], "verhaal 1")
	await _weg()

func test_open_in_de_balk() -> void:
	for maat in MATEN:
		var r := await _met_boekje(maat)
		var hoog := r.paneel.size.y
		r._op_paneel("tas:boekje")
		await beelden(2)
		waar(r.paneel.boekje_is_open(), "%s: een tik op het boekje" % maat)
		var b: Control = r.paneel._boekje
		gelijk(r.paneel.size.y, hoog, "%s: de balk blijft even hoog" % maat)
		waar(Rect2(Vector2.ZERO, r.paneel.size).encloses(b.get_rect()), "%s: het past in de balk: %s in %s" % [maat, b.get_rect(), r.paneel.size])
		for k: Control in [r.paneel._oor, r.paneel._deur, r.paneel.vakje("tas/boekje")]: waar(not b.get_rect().grow(-2.0).intersects(Rect2(k.global_position - r.paneel.global_position, k.size)), "%s: en niet over een knop: %s en %s" % [maat, b.get_rect(), Rect2(k.global_position - r.paneel.global_position, k.size)])
		for i in 4:
			waar(b._cel[i].size.x >= 44.0 and b._cel[i].size.y >= 48.0, "%s: een plekje is groot genoeg: %s" % [maat, b._cel[i].size])
			waar(Rect2(Vector2.ZERO, b.size).encloses(b._cel[i].get_rect()), "%s: en ligt erin" % maat)
		waar(b._cel[0].position.x > b._cel[1].position.x, "van rechts naar links")
		waar(b.size.x - Boekje.RUG * Boekje.PX - 4.0 * b._stap >= 36.0, "%s: plaats voor het hoekje" % maat)
		_tik_in(b, Vector2(12, 24))
		gelijk(b.blz, 1, "het hoekje slaat om")
		_tik_in(b, Vector2(12, 24))
		gelijk(b.blz, 0, "en na de laatste komt de eerste weer")
		var wie := []
		r.paneel.getikt.connect(func(w: String) -> void: wie.append(w))
		for i in 4: _tik_in(b, b._cel[i].get_rect().get_center())
		gelijk(wie, ACHT.slice(0, 4).map(func(l: String) -> String: return "speldje:" + l), "%s: een tik op een letter is een tik op zijn speldje" % maat)
		r._op_paneel("tas:boekje")
		await beelden(2)
		waar(not r.paneel.boekje_is_open(), "nog een tik, en het is dicht")
		await _weg()

func _tik_in(b: Control, p: Vector2) -> void:
	var e := InputEventScreenTouch.new()
	e.pressed = true
	e.position = p
	b._gui_input(e)

## Is een letter van eerder aan de beurt, dan gaat het boekje open bij zijn bladzijde, en komt hij daaruit. Zolang hij eruit is blijft het open.
func test_een_letter_springt_eruit() -> void:
	var r := await _met_boekje()
	gelijk(r.paneel.vakje("speld/daal"), r.paneel.vakje("tas/boekje"), "dicht: hij zit in het boekje")
	r.paneel.hup("speld/daal")
	waar(r.paneel.boekje_is_open() and r.paneel._boekje.blz == 1, "het gaat open bij zijn bladzijde")
	gelijk(r.paneel.vakje("speld/daal"), r.paneel._boekje._cel[2], "en dit is zijn plekje")
	r.paneel._boekje._s = 100.0
	r.roep._groot = "daal"
	await beelden(2)
	waar(r.paneel.boekje_is_open(), "hij is er nog uit: dan blijft het open")
	r.roep._groot = ""
	r.paneel._boekje._s = 100.0
	await beelden(3)
	waar(not r.paneel.boekje_is_open(), "na tien tellen niets gaat het dicht")
	gelijk(r.paneel._blz, 1, "en het weet nog waar het was")
	await _weg()

## Vraagt het tekenvlak een letter die erin staat, dan gaat het bij die bladzijde open.
func test_mist_er_een_letter() -> void:
	var r := await _met_boekje()
	r._zet_wacht("schrijf", "jaa")
	r._op_paneel("tas:boekje")
	gelijk(r.paneel._boekje.blz, 1, "daar staat Jaa")
	r._zet_wacht("")
	await _weg()

func test_je_eigen_handschrift() -> void:
	var r := await _met_boekje()
	Boekje.goud_tot = 5
	gelijk([Boekje.is_goud("raa"), Boekje.is_goud("waaw")], [true, false], "wie het al had staat er in goud in")
	var eerst := Boekje.plaat("waaw")
	gelijk(await _kind(r, r.schrijf_in_boekje.bind("waaw", "pijlen", [])), true, "geschreven")
	waar(Staat.gegevens["handschrift"].has("waaw"), "en bewaard")
	waar(r.paneel.boekje_is_open() and r.paneel._boekje.blz == 1 and r.paneel._boekje.leeg == "", "het staat er")
	waar(Boekje.plaat("waaw") != eerst, "zoals het kind het schreef")
	gelijk(r.vlak, null, "het papier is weg")
	var uit_een_bestand: Dictionary = JSON.parse_string(JSON.stringify(Staat.gegevens))
	var was := Boekje.plaat("waaw").get_image().get_data()
	Staat.neem(uit_een_bestand)
	gelijk(Boekje.plaat("waaw").get_image().get_data() == was, true, "ook uit een bestand")
	Boekje.goud_tot = 10
	await _weg()

## Elke letter blijft op zijn plekje, ook van een hand die trilt, en zijn lichtjes zijn te tellen.
func test_elke_hand_past() -> void:
	Staat.bewaart = false
	Staat.begin_opnieuw()
	for l: String in ACHT: for zaad in 12:
		Boekje.bewaar(l, KinderHand.new(zaad).teken(l + "_los"))
		var m: Vector2i = Boekje.plaat(l).get_image().get_size()
		waar(m.x <= Boekje.BREED + 2.0 and m.y <= Boekje.HOOG + 2.0 and maxi(m.x, m.y) >= 12, "%s van hand %d: %s" % [l, zaad, m])
	Staat.begin_opnieuw()

func test_krijgen() -> void:
	var r := await _toneel()
	r.nummer = 11
	Staat.begin_van(11)
	Staat.gegevens["thuis"] = ACHT.duplicate()
	r.paneel.leg()
	waar(not "boekje" in Staat.tas, "nog niet")
	await r.krijg_boekje("speler")
	gelijk([Staat.tas[-1], Paneel.rijen()[0]], ["boekje", []], "en nu wel, met de letters erin")
	await r.boekje_open("taa")
	waar(r.paneel.boekje_is_open(), "open")
	r.boekje_dicht()
	await beelden(2)
	waar(not r.paneel.boekje_is_open(), "dicht")
	await _weg()

## Ging het kind weg met zijn boekje open, dan is het verhaal er eerder niet meer dan het boekje. Dat vraagt dan niets meer aan het verhaal, en gaat gewoon dicht.
func test_het_verhaal_is_eerder_weg() -> void:
	var r := await _met_boekje()
	await r.boekje_open("taa")
	var p: Paneel = r.paneel
	Hoofd.nu.stop_verhaal()
	r.free()
	for i in 40: await beelden()
	waar(p.boekje_is_open(), "het ligt er nog")
	waar(not p._boekje.wie_is_eruit.is_valid(), "en het vraagt niets meer aan een verhaal dat er niet is")
	p._boekje._s = 100.0
	await beelden(3)
	waar(not p.boekje_is_open(), "na tien tellen gaat het dicht")
	ruim_op()
