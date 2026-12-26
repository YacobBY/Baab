# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## De plekjes van een letter (ui/plekjes.gd): elke letter op elke plek, slepen en tikken, wanneer ze open mogen, en dat het verhaal er nooit op wacht.

const ALLE := ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien"]
var r: Regie
var _getikt := []

func _toneel(nr := 9, maat := Vector2i(360, 640)) -> void:
	await _begin({"kent_stip": true, "weet_van_stip": true}, maat)
	Staat.nu = nr
	r = load("res://kern/regie.gd").new()
	r.nummer = nr
	h.regie = r
	h.add_child(r)
	await r.begin("kade", {"staplek": "speler"})
	Staat.gegevens["thuis"] = ALLE.slice(0, 8)              # die van verhaal 1 en 2: meer liggen er nooit op je tas
	r.paneel.leg()
	zinnen.clear()
	_getikt = [""]
	var wacht := func() -> void: _getikt[0] = await r.tik("sloep")
	wacht.call()
	await _s(0.3)

func _open(l: String) -> Plekjes:
	_tik_midden(r.paneel.vakje("speld/" + l))
	await _s(0.4)
	gelijk(Plekjes.in_beeld(r), null, "%s: de eerste tik blijft wat hij is" % l)
	_vaart(1.0)
	_tik_midden(r.paneel.vakje("speld/" + l))
	await _s(0.7)
	_vaart(SNEL)
	return Plekjes.in_beeld(r)

func _sleep(p: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = 1
	e.position = p
	_vp.push_input(e, true)

## Elke letter op elk plekje: in beeld, in de goede vorm, en hij houdt vast wie hij kan vasthouden. Er staat nooit een woord: er is maar een letter, en de tandjes hebben geen lichtje.
func test_alle_letters_op_elke_plek() -> void:
	await _toneel()
	for l: String in ALLE:
		waar(Plekjes.kan(l), "%s heeft al zijn vormen" % l)
		for maat: Vector2 in [Vector2(360, 640), Vector2(390, 844), Vector2(768, 1024), Vector2(480, 640)]:
			var p := Plekjes.maak(l)
			p.size = maat
			r._boven.add_child(p)
			var vak: Rect2 = Regie.maten(maat)["vlak"]
			p.leg(vak)
			var linker: bool = not l in ["alif", "raa", "waaw", "daal"]
			var hoort := {"begin": ["begin", 1], "midden": ["midden", 2], "eind": ["eind", 1], "": ["los", 0]} if linker else {"begin": ["los", 0], "midden": ["eind", 1], "eind": ["eind", 1], "": ["los", 0]}
			for q: String in hoort:
				p.plek = q
				p.leg(vak)
				var hier := Rect2(p.hij.position + p.hij.vlak().position, p.hij.vlak().size)
				gelijk([p.hij.vorm, p.houdt_vast()], hoort[q], "%s op '%s'" % [l, q])
				waar(vak.grow(1.0).encloses(hier), "%s op '%s' past, op %s: %s in %s" % [l, q, maat, hier, vak])
				if q != "": waar(p.vak(q).size.x >= 44.0 and p.vak(q).size.y >= 44.0, "%s: %s is groot genoeg voor een vinger: %s" % [l, q, p.vak(q)])
			waar(p._s * 21.0 >= 7.0, "%s: niet te klein, op %s: %.2f" % [l, maat, p._s])
			p.free()
	await _eind()

func test_slepen_en_tikken() -> void:
	await _toneel()
	var p := await _open("baa")
	if p != null:
		gelijk([p.plek, p.letter, Staat.heeft("plekjes_gezien")], ["", "baa", true], "hij staat op de grond")
		await _wacht(func() -> bool: return "zet_hem_maar_neer" in zinnen, "Stip zegt het een keer")
		_tik(p.vak("midden").get_center())
		await _wacht(func() -> bool: return p.plek == "midden" and p.houdt_vast() == 2, "een tik op een plekje")
		await _wacht(func() -> bool: return "klank_baa" in zinnen, "en hij zegt zijn klank")
		_vaart(1.0)
		var van := p.hij.position + p.hij.vlak().get_center()
		_vinger(1, van, true)
		for k in 6: _sleep(van.lerp(p.vak("eind").get_center(), (k + 1) / 6.0))
		await _s(0.3)
		gelijk([p._sleept, p.hij.vorm, p.houdt_vast()], [true, "eind", 0], "hij verandert al onder je vinger")
		_vinger(1, p.vak("eind").get_center(), false)
		await _s(0.6)
		gelijk([p.plek, p.houdt_vast()], ["eind", 1], "los: hij staat achteraan")
		van = p.hij.position + p.hij.vlak().get_center()
		_vinger(1, van, true)
		for k in 6: _sleep(van.lerp(p.vak("").get_center(), (k + 1) / 6.0))
		_vinger(1, p.vak("").get_center(), false)
		await _s(0.6)
		gelijk([p.plek, p.hij.vorm], ["", "los"], "terug op de grond is hij weer los")
		_vaart(SNEL)
		_tik(Vector2(180, 20))
		await _s(0.5)
		gelijk(Plekjes.in_beeld(r), null, "een tik ernaast doet hem dicht")
		gelijk(_getikt[0], "", "en telt nergens anders voor")
	zinnen.clear()
	p = await _open("daal")
	waar(p != null and p.letter == "daal", "en een andere letter")
	await _s(3.0)
	waar(not "zet_hem_maar_neer" in zinnen, "Stip zegt het maar een keer")
	await _eind()

## Waar het kind hem loslaat, daar staat hij: van elk plekje naar elk ander, en langs de andere heen. Zijn midden verschuift als hij van vorm verandert, en dat mag niets uitmaken.
func test_waar_je_hem_loslaat() -> void:
	await _toneel()
	for l: String in ["baa", "jaa", "daal", "alif"]:
		var p := await _open(l)
		if p == null: continue
		_vaart(2.0)
		for q: String in ["begin", "eind", "midden", "", "eind", "begin", ""]:
			var van := p.hij.position + p.hij.vlak().get_center()
			_vinger(1, van, true)
			for k in 8:
				_sleep(van.lerp(p.vak(q).get_center(), (k + 1) / 8.0))
				await _s(0.05)
			_vinger(1, p.vak(q).get_center(), false)
			await _s(0.6)
			gelijk([p.plek, p.hij.vorm], [q, Plekjes.vorm(l, q)], "%s naar '%s'" % [l, q])
		_vaart(SNEL)
		p.sluit()
		await _s(0.5)
	await _eind()

## Acht tellen niets, en hij is dicht; nog een tik op zijn speldje ook. Draait het kind zijn toestel, dan staat hij nog waar hij stond.
func test_dicht_en_draaien() -> void:
	await _toneel()
	var p := await _open("jaa")
	if p != null:
		p.zet("eind")
		await _s(0.6)
		_vp.size = Vector2i(640, 480)
		await _s(0.5)
		gelijk([Plekjes.in_beeld(r) == p, p.plek], [true, "eind"], "gedraaid")
		waar(Rect2(Vector2.ZERO, h.size).encloses(Rect2(p.hij.position + p.hij.vlak().position, p.hij.vlak().size)), "en in beeld")
		await _wacht(func() -> bool: return Plekjes.in_beeld(r) == null, "vanzelf dicht")
	p = await _open("jaa")
	waar(p != null, "weer open")
	_tik_midden(r.paneel.vakje("speld/jaa"))
	await _s(0.5)
	gelijk(Plekjes.in_beeld(r), null, "een tik op hetzelfde speldje")
	await _eind()

## Gaat het verhaal verder, dan is hij weg.
func test_het_verhaal_gaat_door() -> void:
	await _toneel()
	var p := await _open("noen")
	waar(p != null, "open")
	r.wachten.getikt("tik", "sloep")
	await _s(0.6)
	gelijk([_getikt[0], Plekjes.in_beeld(r)], ["sloep", null], "het verhaal gaat door, en de plank is dicht")
	await _eind()

## Vraagt het verhaal iets anders (schrijven, roepen, een bord), of is baab nog niet af, dan blijft een tik een hint.
func test_wanneer_niet() -> void:
	await _toneel()
	r.toon_bord("naar", ["goud", "goud", "goud"])
	for _k in 2: r._op_paneel("speldje:baa")
	await _s(0.5)
	gelijk(Plekjes.in_beeld(r), null, "niet over een bord")
	r.sluit_bord()
	await _s(0.5)
	r._op_paneel("speldje:baa")
	await boom().create_timer((Plekjes.TWEEDE_S + 0.3) * Engine.time_scale).timeout
	r._op_paneel("speldje:baa")
	await _s(0.5)
	gelijk(Plekjes.in_beeld(r), null, "na vier tellen is het weer een eerste tik")
	r._op_paneel("speldje:noen")
	await _s(0.5)
	gelijk(Plekjes.in_beeld(r), null, "en een andere letter ook")
	await _eind()
	await _toneel(1)
	for _k in 2: r._op_paneel("speldje:baa")
	await _s(0.5)
	gelijk(Plekjes.in_beeld(r), null, "baab is nog niet af")
	Staat.gegevens["klaar"] = [1]
	for _k in 2: r._op_paneel("speldje:baa")
	await _s(0.5)
	waar(Plekjes.in_beeld(r) != null, "en nu wel")
	await _eind()

## In verhaal 3 zitten de letters van eerder in je boekje: twee tikken daar, en zijn plekjes gaan ook open.
func test_uit_je_boekje() -> void:
	await _toneel(12)
	Staat.gegevens["tas"] = ["boekje"]
	r.paneel.leg()
	r.paneel.boekje_open("daal")
	await _s(0.5)
	for _k in 2:
		var cel: Control = r.paneel._boekje.cel("daal") if r.paneel.boekje_is_open() else null
		waar(cel != null, "Daal staat in het boekje")
		if cel != null: _tik_midden(cel)
		await _s(0.4)
	var p := Plekjes.in_beeld(r)
	waar(p != null and p.letter == "daal", "de plekjes van Daal")
	await _eind()

func test_in_de_rust() -> void:
	await _toneel()
	Hoofd.rust = true
	for _k in 2: r._op_paneel("speldje:taa")
	await _s(0.2)
	var p := Plekjes.in_beeld(r)
	waar(p != null, "open")
	if p != null:
		p.zet("midden")
		gelijk([p.hij.vorm, p.hij.position, p.houdt_vast()], ["midden", p.hoort("midden"), 2], "meteen op zijn plek")
	Hoofd.rust = false
	await _eind()
