# SPDX-License-Identifier: GPL-3.0-or-later
extends Toneelproef
## Het grote boek (kern/regie/boek.gd): een bladzijde die slaapt wordt wakker geroepen, omslaan met een veeg en met het hoekje, elk woord dat het kind ooit las, en vrij bladeren.

const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(600, 800)]
const LAS := ["baab", "naar", "ranaa", "baabaa", "naab", "toet", "banaat", "nabaat", "daar", "noeraa", "jad", "jaaraa", "baried", "wajaaraa", "noer"]

func _met_boek(maat := Vector2i(360, 640)) -> Regie:
	var r := await _toneel(maat)
	r.nummer = 11
	Staat.begin_van(11)
	r.paneel.leg()
	r._leg()
	_gezegd.clear()
	return r

func _bezig(f: Callable) -> Array:
	var uit := [null, false]
	var loop := func() -> void:
		uit[0] = await f.call()
		uit[1] = true
	loop.call()
	return uit

func _tot(klaar: Callable, wat: String, n := 600) -> bool:
	for i in n:
		if klaar.call(): return true
		await beelden()
	fout("dit komt niet: %s" % wat)
	return false

func _vinger(g: GrootBoek, van: Vector2, naar: Vector2, stappen := 8) -> void:
	g._neer(van, 0)
	for i in stappen:
		g._sleep(van.lerp(naar, (i + 1.0) / stappen))
		await beelden()
	g._op()

# ------------------------------------------------------------------ wat het spel onthoudt

## Wie verhaal 1 en 2 al uit had voor het spel woorden onthield heeft ze toch allemaal, in de goede volgorde.
func test_elk_woord_dat_het_kind_las() -> void:
	Staat.bewaart = false
	Staat.begin_opnieuw()
	gelijk(Staat.woorden(), [], "nog niets gelezen")
	Staat.begin_van(11)
	gelijk(Staat.woorden(), LAS, "alles van verhaal 1 en 2")
	Staat.begin_opnieuw()
	for w: String in ["baab", "naar", "naar"]: Staat.las_woord(w)
	gelijk([Staat.woorden(), Staat.keer_gelezen("naar"), Staat.keer_gelezen("toet")], [["baab", "naar"], 2, 0], "in de volgorde waarin het ze las")
	Staat.las_woord("daar")                                  # het las iets van later, en begint dan aan hoofdstukje 5
	Staat.begin_van(5)
	gelijk(Staat.woorden(), ["baab", "naar", "ranaa", "baabaa", "daar"], "wat eerder hoort staat vooraan, en wat het al las blijft")
	gelijk(Staat.keer_gelezen("naar"), 2, "en hoe vaak ook")
	var uit_een_bestand: Dictionary = JSON.parse_string(JSON.stringify(Staat.gegevens))
	Staat.neem(uit_een_bestand)
	gelijk([Staat.woorden(), Staat.keer_gelezen("naar")], [["baab", "naar", "ranaa", "baabaa", "daar"], 2], "ook uit een bestand")
	for raar: Variant in ["baab", [["baab"]], [[1, 2]], {"baab": 1}]:
		var g: Dictionary = uit_een_bestand.duplicate(true)
		g["woorden"] = raar
		Staat.neem(g)
		gelijk(Staat.woorden(), [], "een bestand dat niet klopt: %s" % [raar])
	Staat.begin_opnieuw()

## Elk woord dat een hoofdstukje laat lezen staat in Staat.LEEST, bij dat hoofdstukje of eerder. Anders mist het een bladzijde voor wie dat hoofdstukje al uit had.
func test_geen_leeswoord_vergeten() -> void:
	var gehad := {}
	for nr in range(1, 100):
		var pad := "res://verhaal/hoofdstuk%d.gd" % nr
		for w: String in Staat.LEEST.get(nr, []): gehad[w] = true
		if not FileAccess.file_exists(pad): continue
		for stuk in FileAccess.get_file_as_string(pad).split("r.lees(\"").slice(1): waar(gehad.has(stuk.get_slice("\"", 0)), "hoofdstukje %d laat '%s' lezen, en dat staat niet in Staat.LEEST" % [nr, stuk.get_slice("\"", 0)])
	for w: String in gehad: waar(Woorden.woord(w).get("leesbaar", false), "%s is een leeswoord" % w)

func test_lezen_geeft_een_bladzijde() -> void:
	var r := await _toneel()
	r.toon_bord("naab", ["goud", "goud", "goud"])
	await _kind(r, r.lees.bind("naab", false))
	gelijk(Staat.woorden(), ["naab"], "r.lees onthoudt het woord")
	await _weg()

# ------------------------------------------------------------------ een bladzijde

func test_wakker_roepen() -> void:
	for maat in MATEN:
		var r := await _met_boek(maat)
		gelijk(await r.boek_open("noer", {"slaapt": true}), true, "open")
		var g: GrootBoek = r.boek().ui
		var b := g.blad()
		gelijk([b.bord.stand()["standen"], b._licht, r.bord == b.bord], [["dof", "dof", "dof"], 0.0, true], "%s: alles slaapt, de lijst is leeg, en r.bord is het bord van de bladzijde" % maat)
		waar(Rect2(Vector2.ZERO, Vector2(r.wereld.size.x, r.paneel.position.y)).encloses(g._vak), "%s: de bladzijde past: %s" % [maat, g._vak])
		waar(Rect2(Vector2.ZERO, b.size).encloses(Rect2(b.bord.position, b.bord.size)) and Rect2(Vector2.ZERO, b.size).encloses(b.lijst()), "%s: met alles erop" % maat)
		waar(b.lijst().end.y <= b.bord.position.y and b.bord.position.y + b.bord.size.y <= b.strook() - 20.0, "%s: de lijst staat boven het bord, en eronder kan Stip lopen" % maat)
		waar(b.bord._maat >= 44, "%s: de letters zijn groot genoeg: %d" % [maat, b.bord._maat])
		var goed: Variant = await _kind(r, r.boek_wek.bind(["noen", "waaw", "raa"]))
		gelijk([goed, r.boek().ui.blad().bord.stand()["standen"], r.boek().ui.blad()._licht], [true, ["goud", "goud", "goud"], 1.0], "%s: alles is wakker, en de tekening staat er" % maat)
		waar(_gezegd.has("schrijf_in_de_lucht"), "zonder microfoon schreef het kind er een")
		gelijk(Staat.keer_gelezen("noer"), 2, "en het is een bladzijde die blijft")
		r.boek_weg()
		await beelden(2)
		gelijk([r.bord, r.stip, r.leg_anders.is_valid(), r.roep.waar_groot.is_valid(), r.wereld.dier("maatje").visible], [null, null, false, false, true], "dicht: alles is weer gewoon")
		await _weg()

## De letter die gloeit staat op de bladzijde zelf: het kind moet hem kunnen blijven lezen als het hem in de lucht schrijft. Daarna wordt het hele woord goud.
func test_de_letter_die_gloeit() -> void:
	for maat in MATEN:
		var r := await _met_boek(maat)
		await r.boek_open("daar", {"gloeit": 2})
		var zag := []
		var hoe: Variant = await _kind(r, r.boek_roep, func(r_: Regie, v: TekenVlak) -> bool:
			if zag.is_empty(): zag.append_array([r_.boek().vak(2), Rect2(v.position, v.size), r_.boek().ui.blad().krap, r_.boek().ui.blad().bord._maat])
			return false)
		gelijk(hoe, "hand", "zonder microfoon schrijft het kind")
		if zag.is_empty(): fout("er kwam geen tekenvlak")
		else:
			waar(zag[0].has_area() and zag[0].end.y <= zag[1].position.y + 1.0, "%s: de letter blijft boven het tekenvlak te lezen: %s en %s" % [maat, zag[0], zag[1]])
			waar(zag[2] and zag[3] >= 44, "%s: met alleen het bord, zo groot als het kan: %s" % [maat, zag])
		gelijk(r.boek().ui.blad().bord.stand()["standen"], ["goud", "goud", "goud"], "het hele woord in een keer")
		waar(not r.boek().ui.blad().krap, "%s: en de bladzijde staat er weer helemaal" % maat)
		await _weg()

func test_een_lege_bladzijde() -> void:
	var r := await _met_boek()
	await r.boek_open("ranaa", {"leeg": true})
	gelijk([r.boek().ui.blad().bord, r.bord], [null, null], "er staat nog niemand op")
	gelijk(await r.boek_vul(), true, "de letters springen erop")
	gelijk([r.boek().ui.blad().bord.woord, r.boek().ui.blad().wakker(), Staat.keer_gelezen("ranaa")], ["ranaa", true, 2], "en nu wel")
	gelijk(await r.boek_naar("baabaa", {"terug": true}), true, "omslaan")
	gelijk([r.bord.woord, r.boek().ui.slaat_om()], ["baabaa", false], "daar ligt de andere")
	await _weg()

## Het kleine woord bovenaan: slaapt het, dan zegt het boek het niet. Las het kind het, dan is het op elke bladzijde wakker, en komt het eerst.
func test_het_kleine_woord() -> void:
	var r := await _met_boek()
	await r.boek_open("daar", {"kop": "jad"})
	gelijk([r.boek().ui.blad().kop, r.boek().ui.blad().kop_stand], ["jad", "dof"], "het slaapt")
	await _kind(r, r.boek_zeg)
	waar(not "woord_jad" in _gezegd, "en wordt niet gezegd: %s" % [_gezegd])
	_gezegd.clear()
	await r.boek_naar("noer", {"kop": "jad", "kop_stand": "goud"})
	var klaar := _bezig(r.boek_zeg)
	for i in 80:
		if r._spreekt != "" and not r._spreekt in _gezegd: _gezegd.append(r._spreekt)
		if klaar[1]: break
		await beelden()
	waar(klaar[1] and "woord_jad" in _gezegd, "is het wakker, dan zegt het boek het eerst: %s" % [_gezegd])
	_gezegd.clear()
	await r.boek_naar("asad", {"kop": "jad", "kop_stand": "goud"})
	klaar = _bezig(r.boek_zeg)
	for i in 80:
		if r._spreekt != "" and not r._spreekt in _gezegd: _gezegd.append(r._spreekt)
		if klaar[1]: break
		await beelden()
	waar(klaar[1] and not "woord_jad" in _gezegd, "behalve bij de leeuw: %s" % [_gezegd])
	await _weg()

# ------------------------------------------------------------------ bladeren

func _vrij(maat := Vector2i(360, 640)) -> Array:
	var r := await _met_boek(maat)
	var verhaal := _bezig(r.tik.bind("sloep", ["hint_water"]))
	await beelden(2)
	var speelt := _bezig(r.boek_vrij)
	await _tot(func() -> bool: return r.boek().is_open() and r.boek().ui.vrij, "het boek is open")
	return [r, verhaal, speelt]

func test_bladeren_met_een_veeg_en_het_hoekje() -> void:
	for maat in MATEN:
		var q := await _vrij(maat)
		var r: Regie = q[0]
		var g: GrootBoek = r.boek().ui
		var m := g._vak.get_center()
		gelijk([g.blad().inhoud["woord"], r.bord.woord], ["baab", "baab"], "het begint vooraan")
		await _vinger(g, m - Vector2(100, 0), m + Vector2(100, 10))      # van links naar rechts, midden over het bord heen
		await beelden(2)
		gelijk(r.bord.woord, "naar", "%s: een veeg naar rechts is de volgende" % maat)
		await _vinger(g, m + Vector2(100, 0), m - Vector2(100, 10))
		await beelden(2)
		gelijk(r.bord.woord, "baab", "%s: en naar links de vorige" % maat)
		await _vinger(g, m + Vector2(100, 0), m - Vector2(100, 10))
		await beelden(2)
		gelijk(r.bord.woord, "baab", "voor de eerste is er niets")
		await _vinger(g, m - Vector2(30, 0), m + Vector2(8, 0), 60)      # langzaam: een vlugge veeg telt ook als hij kort is
		await beelden(2)
		gelijk(r.bord.woord, "baab", "een klein stukje: hij valt weer terug")
		for w: String in LAS.slice(1):
			_tik_op(g, g._hoek.get_rect().get_center())
			await beelden(2)
			gelijk(r.bord.woord, w, "%s: het hoekje" % maat)
		_gezegd.clear()
		_tik_op(g, g._hoek.get_rect().get_center())
		await _tot(func() -> bool: return r._spreekt == "die_slapen_nog" or "die_slapen_nog" in r._tussendoor, "na de laatste slaapt de rest", 20)
		await beelden(3)
		gelijk(r.bord.woord, "noer", "en die blijft open")
		gelijk([q[1][1], q[2][1]], [false, false], "het verhaal wacht gewoon door")
		await _weg()

func _tik_op(g: GrootBoek, p: Vector2) -> void:
	g._neer(p, 0)
	g._op()

## Klaar met bladeren: het vinkje, naast het boek, of het verhaal gaat verder. Daarna mag het meteen weer, en dan ligt het open waar het was.
func test_klaar_met_bladeren() -> void:
	for hoe: String in ["vinkje", "ernaast", "verhaal"]:
		var q := await _vrij()
		var r: Regie = q[0]
		var g: GrootBoek = r.boek().ui
		_tik_op(g, g._hoek.get_rect().get_center())
		await beelden(2)
		match hoe:
			"vinkje": g.get_node("toeter_klaar").pressed.emit()
			"ernaast": _tik_op(g, Vector2(g.size.x * 0.5, g.size.y - 2.0))
			"verhaal": r.wachten.getikt("tik", "sloep")
		await _tot(func() -> bool: return q[2][1], "%s: het boek gaat dicht" % hoe)
		await beelden(2)
		gelijk([r.boek().is_open(), r.bord, q[1][1]], [false, null, hoe == "verhaal"], hoe)
		if hoe == "vinkje":
			_bezig(r.boek_vrij)
			await _tot(func() -> bool: return r.boek().is_open() and r.bord != null, "nog eens")
			gelijk(r.bord.woord, "naar", "waar het was")
		await _weg()

## Een tik op het bord leest voor, zoals overal; een tik op het papier ook.
func test_tikken_leest_voor() -> void:
	var q := await _vrij()
	var r: Regie = q[0]
	var g: GrootBoek = r.boek().ui
	var hoorde := []
	r.bord.zegt.connect(func(l: String) -> void: if l != "": hoorde.append(l))
	_tik_op(g, g._vak.position + g.blad().bord.position + Vector2(30, 20))
	await beelden(4)
	waar("baab" in hoorde and "baa" in hoorde, "het bord: de namen, de stukjes, het woord: %s" % [hoorde])
	hoorde.clear()
	_tik_op(g, g._vak.position + g.blad().lijst().get_center())
	await beelden(4)
	gelijk(hoorde, ["baab"], "de tekening: het woord")
	await _weg()

# ------------------------------------------------------------------ het toestel, en weglopen

func test_het_toestel_draait() -> void:
	var r := await _met_boek()
	await r.boek_open("noer", {"slaapt": true})
	for maat: Vector2i in [Vector2i(600, 800), Vector2i(480, 640), Vector2i(390, 844), Vector2i(360, 640)]:
		_vp.size = maat
		await beelden(4)
		var g: GrootBoek = r.boek().ui
		waar(Rect2(Vector2.ZERO, Vector2(r.wereld.size.x, r.paneel.position.y)).encloses(g._vak), "%s: de bladzijde past: %s" % [maat, g._vak])
		gelijk(g.blad().size, g._vak.size, "%s: en zij is net zo groot" % maat)
		waar(g._vak.grow(8.0).has_point(r.stip.position), "%s: Stip staat erop" % maat)
	await _weg()

func test_weglopen_middenin() -> void:
	for f: String in ["wek", "roep", "vul", "naar", "ritselt", "zeg", "vrij", "schrijf"]:
		for na: int in [0, 1, 2, 4, 7]:
			var r := await _met_boek()
			Staat.pak("boekje")
			r.paneel.leg()
			if f != "vrij" and f != "schrijf": await r.boek_open("daar", {"wek": {"slaapt": true}, "roep": {"gloeit": 2}, "vul": {"leeg": true}}.get(f, {}))
			var uit := _bezig({"wek": r.boek_wek.bind(["daal", "alif", "raa"]), "roep": r.boek_roep, "vul": r.boek_vul, "naar": r.boek_naar.bind("noer"), "ritselt": r.boek_ritselt, "zeg": r.boek_zeg, "vrij": r.boek_vrij, "schrijf": r.schrijf_in_boekje.bind("waaw")}[f])
			await beelden(na)
			await _weg()
			await beelden(3)
			waar(uit[1], "%s: na %d beelden weg, en het is uit" % [f, na])

## Van het papier springen de letters op een ander bord: het tweede woord van jouw eigen bord. Gaat het kind intussen weg, dan blijft er niets hangen.
func test_letters_springen_van_het_papier() -> void:
	var r := await _met_boek()
	await r.boek_open("naab")
	r.boek_weg(true)
	r.toon_bord("naab", ["goud", "dof", "dof"])
	gelijk(r.boek()._los.size(), 3, "drie letters in de lucht")
	r.boek()._los.pop_front().queue_free()
	await r.boek_letters_landen(1)
	gelijk([r.bord.stand()["standen"], r.boek()._los], [["goud", "goud", "goud"], []], "en ze landen vanaf de tweede")
	await _weg()

## Het kind bladert, en het verhaal heeft het boek zelf nodig. Dan gaat het bladeren dicht en ligt het boek open bij wat het verhaal wil, op welk moment dat ook komt.
func test_het_verhaal_neemt_het_boek_over() -> void:
	for na: int in [0, 1, 2, 5]:
		var r := await _met_boek()
		var verhaal := _bezig(r.tik.bind("sloep", ["hint_water"]))
		await beelden(2)
		var speelt := _bezig(r.boek_vrij)
		await beelden(na)
		r.wachten.getikt("tik", "sloep")
		await _tot(func() -> bool: return verhaal[1], "het verhaal gaat verder")
		var hier := _bezig(r.boek_open.bind("noer", {"slaapt": true}))
		await _tot(func() -> bool: return hier[1] and speelt[1], "na %d beelden: het verhaal heeft het boek" % na)
		await beelden(4)
		gelijk([hier[0], r.boek().is_open(), r.bord.woord if r.bord != null else "", r.boek().ui.vrij if r.boek().is_open() else null], [true, true, "noer", false], "na %d beelden" % na)
		await _weg()

## Komt er een gewoon bord terwijl het boek nog open is, dan gaat het boek dicht. En wie dan het bord sluit, sluit ook het boek.
func test_een_ander_bord() -> void:
	var r := await _met_boek()
	await r.boek_open("noer")
	r.toon_bord("baab", ["goud", "goud", "goud"])
	await beelden(3)
	gelijk([r.boek().is_open(), r.bord.woord, r.plank != null], [false, "baab", true], "alleen het gewone bord")
	r.sluit_bord()
	await r.boek_open("noer")
	r.sluit_bord()
	await beelden(3)
	gelijk([r.boek().is_open(), r.bord, r.wereld.dier("maatje").visible], [false, null, true], "en alles is dicht")
	await _weg()
