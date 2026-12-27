# SPDX-License-Identifier: GPL-3.0-or-later
extends H30proef
## Rondkijken in de laatste nacht ("Waar je op kunt tikken" in VERHAAL-6.md, hoofdstukje 5): de fontein en haar straal, Chaira, de poort, de lijst, het hondje, de toren, de schelpen en de plank.

var hoort: Array[String] = []
func _hoor(naam: String, _db: float) -> void: hoort.append(naam.get_file())
func _klonk(wat: String) -> bool: return hoort.any(func(n: String) -> bool: return n.begins_with(wat))

func _wacht_op_tik(r: Regie, wat: String) -> bool:
	if not await _wacht(func() -> bool: return r._wacht["wat"] == wat, "het verhaal wacht op " + wat): return false
	await _uitgepraat()
	await _s(0.8)
	hoort.clear()
	zinnen.clear()
	return true

func test_het_plein() -> void:
	Geluid.begint.connect(_hoor)
	var r := await _na("pijp")
	if await _wacht_op_tik(r, "fontein"):
		gelijk(Geluid._plek_laag, "nacht", "de fontein klatert nog niet")
		_tik_op("bakkerluik")
		await _wacht(func() -> bool: return _beeld_van("chaira6").begins_with("chaira6#") and _beeld_van("chaira6") != "kurk6#weg", "Chaira steekt haar kop naar buiten")
		r.wereld.uitgang.emit("kade")
		await _wacht(func() -> bool: return "dicht_eerst_het_bord" in zinnen, "dicht: eerst het bord")
		gelijk([r.reis.plek, _beeld_van("fontein")], ["plein", "fontein6#open"], "je blijft op het plein, en er komt nog geen water")
	Geluid.begint.disconnect(_hoor)
	await _eind()

## Het hele stuk van de straal, met een vinger die hem alle kanten op trekt. Waar het water neerkomt gebeurt iets: Baba wordt nat, de ketel loopt vol, en achter de ramen zwaait een poot.
func test_de_straal() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640)]:
		var r := await _na("bord", maat)
		if await _wacht(func() -> bool: return r._wacht["wat"] == "straal", "%s: de straal" % maat):
			gelijk([_beeld_van("ketel6"), r.reis.dieren["baba"]["plaat"]], ["ketel6", "baba@rand"], "%s: de ketel is leeg, en Baba is droog" % maat)
			var s: RefCounted = r._zee_("straal")
			await _s(1.0)
			var v := func(p: Vector2) -> Vector2: return r.wereld.get_global_transform() * r.wereld.op_scherm(p)
			_vinger(0, v.call(s.beeld.vlak().get_center()), true)
			await _s(0.3)
			waar(s.beeld.stuurt(), "%s: het kind heeft hem vast" % maat)
			for x: float in [-28.0, -18.0, 60.0, -90.0]:
				var e := InputEventScreenDrag.new()
				e.index = 0
				e.position = v.call(s.beeld.voet + Vector2(x, -110.0))
				_vp.push_input(e, true)
				await _s(1.6)
			waar(r.reis.dieren["baba"]["plaat"] == "baba@druipt" and _beeld_van("ketel6") == "ketel6#vol", "%s: Baba is nat en de ketel is vol: %s" % [maat, [r.reis.dieren["baba"]["plaat"], _beeld_van("ketel6")]])
			gelijk(r.is_af("straal"), false, "%s: zolang het kind hem vasthoudt gaat het verhaal niet verder" % maat)
			_vinger(0, Vector2.ZERO, false)
			await _wacht(func() -> bool: return r.is_af("straal"), "%s: en daarna wel" % maat)
			for w: String in ["raam", "luik", "deur", "dak"]: waar(_beeld_van("poot6_" + w).begins_with("poot6_" + w), "%s: bij %s voelt een poot" % [maat, w])
			await _wacht(func() -> bool: return r._wacht["wat"] == "uitgang:kade", "%s: de poort is open" % maat)
			await _uitgepraat()
			await _s(1.0)
			_tik_op("fonteinbord")
			await _wacht(func() -> bool: return r.bord != null, "%s: haar bord leest zichzelf voor" % maat)
			await _wacht(func() -> bool: return r.bord == null, "%s: en gaat weer weg" % maat)
			waar(s.hangt(), "%s: de straal spuit nog" % maat)
			gelijk([Geluid._plek_laag, Geluid._lus_wil], ["plein", "straal"], "%s: en je hoort haar" % maat)
			await _uitgepraat()
			r.wachten._breng = true
			await _wacht(func() -> bool: return Geluid._plek_laag == "nacht", "%s: naar de kade" % maat)
			await _s(0.5)
			gelijk([r.reis.plek, Geluid._lus_wil], ["kade", ""], "%s: daar ruist er geen straal" % maat)
		await _eind()

func test_de_kade() -> void:
	Geluid.begint.connect(_hoor)
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(768, 1024)]:
		var r := await _na("bootjes", maat)
		if await _wacht_op_tik(r, "lijst6"):
			for q: Array in [["toren5", "klepper_ver", "welterusten_qamar"], ["plank6", "plank_piept", "daar_hoort_nog_iets_op"], ["dier:hond", "snurk", ""]]:
				hoort.clear()
				zinnen.clear()
				_tik_op(q[0])
				await _wacht(func() -> bool: return _klonk(q[1]), "%s: %s geeft geluid" % [maat, q[0]])
				if q[2] != "": await _wacht(func() -> bool: return q[2] in zinnen, "%s: %s" % [maat, q[2]])
				await _uitgepraat()
				await _s(0.8)
			gelijk(r._wacht["wat"], "lijst6", "%s: het verhaal wacht gewoon" % maat)
			_tik_op("schelpenmand")
			await _wacht(func() -> bool: return r._zee_("schelpen").leeft(), "%s: de schelpen" % maat)
		await _eind()
	Geluid.begint.disconnect(_hoor)

func test_de_lijst_erna() -> void:
	Geluid.begint.connect(_hoor)
	var r := await _na("lijst")
	if await _wacht_op_tik(r, "tas:briefje"):
		stemmen.clear()
		_tik_op("lijst6")
		await _wacht(func() -> bool: return "ar/woord_djaa_a" in stemmen or "woord_djaa_a" in zinnen or _klonk("pen_krast"), "de lijst zegt djaa'a")
		await _wacht(func() -> bool: return _klonk("pen_krast"), "en hij zet er een streepje bij")
	Geluid.begint.disconnect(_hoor)
	await _eind()

## Het belletje van verhaal 5 rinkelt bij wie het kreeg: bij Rana op het plein, bij Nabil op de kade, en heel zacht bij de toren. Kreeg niemand het, dan hoor je niets.
func test_het_belletje() -> void:
	Geluid.begint.connect(_hoor)
	for q: Array in [["belletje_rana", "pijp", true], ["belletje_rana", "bootjes", false], ["belletje_nabil", "bootjes", true], ["belletje_toren", "bootjes", true], ["", "bootjes", false]]:
		var r := await _na(q[1], Vector2i(360, 640), {q[0]: true} if q[0] != "" else {})
		if await _wacht_op_tik(r, "fontein" if q[1] == "pijp" else "lijst6"):
			await _s(16.0)
			gelijk(_klonk("belletje_klein"), q[2], "%s na %s" % q.slice(0, 2))
		await _eind()
	Geluid.begint.disconnect(_hoor)
