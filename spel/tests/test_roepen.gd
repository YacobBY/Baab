# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
## Zelf een letter herkennen, met elk soort kind: het roept het goede, het oor kent zijn stem niet, het zegt niets, of er is geen microfoon. In de rust-stand.

var h: Hoofd
var r: Regie
var klonk: Array[String] = []
var zag := {}                          ## alles waar het verhaal op wachtte, en hoe het tekenvlak eruitzag

func _begin(antwoorden: Array, daarna := "goed", mag := true) -> void:
	Oor.set_script(load("res://kern/oor.gd"))
	Oor.set_script(load("res://tests/kind_oor.gd"))
	Oor.antwoorden = antwoorden
	Oor.daarna = daarna
	Oor.mag = mag
	Oor.toestand.connect(func(_n: String) -> void: if r != null and is_instance_valid(r) and r._wacht["soort"] == "roep": zag["roep"] = r._wacht)
	h = await hoofd()
	r = await RoepPlek.begin(h)
	klonk.clear()
	zag.clear()
	Geluid.stem_klaar.connect(_hoor)

func _hoor(id: String) -> void: klonk.append(id)

func _eind() -> void:
	Geluid.stem_klaar.disconnect(_hoor)
	h.stop_verhaal()
	await beelden(3)
	ruim_op()
	Oor.set_script(load("res://kern/oor.gd"))

## Speelt tot `f` klaar is, en schrijft wat er gevraagd wordt. `elke` = wat het kind intussen nog meer doet.
func _doe(f: Callable, elke := Callable()) -> Variant:
	var uit := []
	(func() -> void: uit.append(await f.call())).call()
	for i in 3000:
		if not uit.is_empty(): return uit[0]
		await beelden()
		var w: Dictionary = r._wacht
		if w["soort"] != "": zag[w["soort"]] = w
		if elke.is_valid(): elke.call()
		if w["soort"] == "schrijf" and r.vlak != null and is_instance_valid(r.vlak):
			zag["vlak"] = [r.vlak.stijl, r.vlak.stand()["hulp"], r.vlak.get_rect()]
			_schrijf(r.vlak)
	fout("dit komt niet klaar: %s" % r.stand())
	return null

# ------------------------------------------------------------------ een woord

## Gaat het kind een bord lezen, dan staat er in de ballon niet meer wat de laatste letter net zei ("naa" bij ranaa): dan vraagt Stip het even. Een zin van haar blijft wel staan.
func test_wat_er_in_de_ballon_staat_bij_het_lezen() -> void:
	await _begin([])
	Oor.tijdens = func() -> void: zag["ballon"] = r.paneel.tekst()
	for q: Array in [["klank_noen", "Nu jij."], ["die_ken_je_allemaal", "Die ken je allemaal. Lees maar hard!"]]:
		r.toon_bord("ranaa", ["goud", "goud", "goud"])
		if q[0].begins_with("klank_"): await r.klank(q[0])
		else: await r.zeg(q[0])
		waar(r.paneel.tekst() != "", "eerst staat er iets: %s" % r.paneel.tekst())
		gelijk(await _doe(r.lees.bind("ranaa", false)), "goed", "uitkomst")
		gelijk(zag["ballon"], q[1], "terwijl het kind leest, na " + q[0])
		gelijk(r.paneel.tekst(), "ranaa", "en dan zegt het bord het")
		r.sluit_bord()
	await _eind()

# ------------------------------------------------------------------ een letter

func test_het_goede() -> void:
	await _begin([])
	gelijk(await _doe(r.roepen.bind("baa")), "goed", "uitkomst")
	gelijk([klonk, Oor.gevraagd, Oor.seconden], [["ar/naam_baa"], [["naam_baa"]], [6.0]], "de letter zegt het nog eens, en er is een keer geluisterd")
	waar(not zag.has("schrijf"), "geen tekenvlak")
	gelijk([zag["roep"], Staat.gegevens["geteld"].get("roep_goed")], [{"soort": "roep", "wat": "baa"}, 1.0], "voor de proefspeler, en geteld")
	await _eind()

## De tweede stem telt altijd, en intussen zegt de letter zijn klank.
func test_een_onbekende_stem() -> void:
	await _begin(["stem", "stem"])
	gelijk(await _doe(r.roepen.bind("noen")), "stem", "uitkomst")
	gelijk(klonk, ["ar/klank_noen", "ar/naam_noen"], "eerst zacht zijn klank")
	await _eind()
	await _begin(["stem", "goed"])
	gelijk(await _doe(r.roepen.bind("noen")), "goed", "de tweede keer het goede")
	await _eind()
	await _begin(["stem", "stil", "stem"])
	gelijk([await _doe(r.roepen.bind("noen")), klonk], ["stem", ["ar/klank_noen", "ar/naam_noen", "ar/naam_noen"]], "ook met stilte ertussen")
	await _eind()

func test_het_blijft_stil() -> void:
	await _begin([], "stil")
	gelijk(await _doe(r.roepen.bind("baa")), "hand", "uitkomst")
	gelijk(klonk, ["ar/naam_baa", "nl/schrijf_in_de_lucht", "nl/en_zijn_lichtje", "nl/stip", "ar/naam_baa"], "zacht zijn naam, dan schrijven in de lucht, en dan roept hij zichzelf")
	gelijk(zag["vlak"].slice(0, 2), ["nacht", "pijlen"], "het tekenvlak")
	waar(zag["vlak"][2].size.y <= 300.0 and zag["vlak"][2].end.y <= r.paneel.position.y, "is klein, en staat boven de balk: %s" % zag["vlak"][2])
	gelijk([Staat.gegevens["geschreven"]["baa"], r.stil_geroepen], [{"gleuf": 0, "pijlen": 1, "hoofd": 0}, 1], "en het schrijven telt")
	waar(r.vlak == null and not r.roep.in_de_lucht(), "daarna is het weg")
	await _eind()
	await _begin(["stil", "goed"])
	gelijk([await _doe(r.roepen.bind("baa")), r.stil_geroepen], ["goed", 0], "wie na het voorzeggen roept hoeft niet te schrijven")
	await _eind()

func test_zonder_microfoon() -> void:
	await _begin([], "goed", false)
	gelijk(await _doe(r.roepen.bind("raa")), "hand", "uitkomst")
	gelijk([Oor.gevraagd, zag.keys(), zag["zelf"]["wat"]], [[], ["zelf", "schrijf", "vlak"], "raa"], "eerst tijd om het zelf te zeggen, dan het tekenvlak")
	gelijk(klonk, ["nl/schrijf_in_de_lucht", "ar/naam_raa"], "niemand zegt het voor")
	await _eind()

func test_de_microfoon_valt_weg() -> void:
	await _begin(["stil", "geen"])
	gelijk([await _doe(r.roepen.bind("baa")), zag.has("schrijf")], ["hand", true], "dan doet de hand het")
	await _eind()

## Er kwam iets tussen (de app was even weg): gewoon nog een keer, en dat telt niet als stil.
func test_even_weg() -> void:
	await _begin(["weg", "weg", "goed"])
	gelijk([await _doe(r.roepen.bind("baa")), Oor.gevraagd.size(), klonk], ["goed", 3, ["ar/naam_baa"]], "drie keer geluisterd")
	await _eind()

## Wie in dit hoofdstukje al twee keer stil bleef krijgt een korte beurt, tot het weer iets zegt.
func test_een_korte_beurt() -> void:
	await _begin(["stil", "stil", "stil", "stil", "stil", "goed", "goed"])
	for l: String in ["baa", "alif", "noen"]: await _doe(r.roepen.bind(l))
	gelijk(Oor.seconden, [6.0, 6.0, 6.0, 6.0, 2.5], "de derde keer kort, en maar een keer")
	await _doe(r.roepen.bind("raa"))
	await _doe(r.roepen.bind("baa"))
	gelijk(Oor.seconden.slice(5), [2.5, 6.0], "en na het goede weer gewoon")
	await _eind()

## Een tik op Stip haalt de volgende hulp naar voren: eerst zegt de letter zijn naam, en dan komt het tekenvlak.
func test_een_tik_op_stip() -> void:
	await _begin([], "weg")
	Oor.tijdens = func() -> void: r._op_dier("maatje")
	gelijk(await _doe(r.roepen.bind("baa")), "hand", "uitkomst")
	gelijk(klonk.slice(0, 2), ["ar/naam_baa", "nl/schrijf_in_de_lucht"], "wat er klonk")
	await _eind()

func test_weggaan() -> void:
	for wanneer: String in ["roep", "schrijf"]:
		await _begin([], "stil")
		var uit := []
		(func() -> void: uit.append(await r.roepen("baa"))).call()
		for i in 600:
			await beelden()
			if r._wacht["soort"] == wanneer: break
		h.stop_verhaal()
		await beelden(5)
		gelijk(uit, [""], "weg tijdens %s: het houdt meteen op" % wanneer)
		await _eind()

# ------------------------------------------------------------------ een rijtje letters wekken

func test_letters_wekken() -> void:
	await _begin([])
	await _doe(r.wek.bind(["baa", "alif"]))
	gelijk(RoepPlek.wakker(r), {"a": "baa", "b": "alif", "c": "alif", "d": "alif baa"}, "alleen Baa en Alif zijn wakker, op elk bord")
	gelijk(klonk, ["ar/naam_baa", "ar/naam_alif"], "ze zeggen hun naam")
	waar(r.figuur == null and r.roep._groot == "", "de letter zit weer op de tas")
	await _eind()

## Is de volgende letter aan de beurt, dan staat de naam van de vorige niet meer in de ballon, maar wat Stip vroeg.
func test_wat_er_in_de_ballon_staat() -> void:
	await _begin(["goed", "stil", "goed"])
	await r.zeg("roep_ze_wakker")
	var stond := []
	Oor.tijdens = func() -> void: stond.append(r.paneel.tekst())
	await _doe(r.wek.bind(["baa", "alif"]))
	gelijk(stond, ["Roep ze wakker!", "Roep ze wakker!", "alif"], "terwijl het oor luistert; na zes tellen stil zegt Alif het voor")
	await _eind()

## Vroeg een ander dan Stip het, of zei er daarna nog iemand iets (het kind tikte op een donker bord): zolang het oor open is staat er wat er gevraagd werd, met de kop van Stip ernaast.
func test_de_vraag_blijft_staan() -> void:
	for q: Array in [["nabil_roep_jij_ze", ""], ["roep_zijn_naam", "die_slapen_nog"], ["nabil_roep_jij_ze", "die_slapen_nog"]]:
		await _begin([])
		await r.zeg(q[0])
		if q[1] != "":
			r.tussendoor([q[1]])
			for i in 60: if r.paneel.tekst() != Zinnen.tekst(q[1]): await beelden()
			gelijk(r.paneel.tekst(), Zinnen.tekst(q[1]), "eerst staat de opmerking er")
		var stond := []
		Oor.tijdens = func() -> void: stond.append([r.paneel.hoofd.wie, r.paneel.tekst()])
		await _doe(r.roepen.bind("baa"))
		gelijk(stond, [["stip", Zinnen.tekst(q[0])]], "terwijl het oor luistert, na %s" % [q])
		await _eind()

## En ook als het kind ergens op tikt terwijl het mag roepen: zegt iemand daar iets over, dan staat de vraag er daarna weer, met de kop van Stip. Het oor is nog steeds open.
func test_een_opmerking_terwijl_het_oor_open_is() -> void:
	for opmerking: String in ["die_slapen_nog", "nabil_waar_is_mijn_pet"]:
		await _begin([], "wacht")
		await r.zeg("roep_zijn_naam")
		(func() -> void: await r.roepen("baa")).call()
		for i in 200: if r._wacht["soort"] != "roep": await beelden()
		var stond := []
		var kijk := func() -> void: if stond.is_empty() or stond[-1] != [r.paneel.hoofd.wie, r.paneel.tekst()]: stond.append([r.paneel.hoofd.wie, r.paneel.tekst()])
		kijk.call()
		r.tussendoor([opmerking])
		for i in 60:
			await beelden()
			kijk.call()
		var vraag := ["stip", "Roep zijn naam!"]
		gelijk([stond, r._wacht["soort"]], [[vraag, [str(Zinnen.van(opmerking)["wie"]), Zinnen.tekst(opmerking)], vraag], "roep"], "na %s" % opmerking)
		await _eind()

## Schreef een stil kind er al een, dan mag het bij de volgende weer roepen: dan staat er niet meer dat het moet schrijven. En vroeg niemand iets, dan staat er niets.
func test_de_vraag_staat_er_weer() -> void:
	for mag: bool in [true, false]:
		for vraag: String in ["roep_ze_wakker", ""]:
			await _begin([], "stil", mag)
			if vraag != "": await r.zeg(vraag)
			var stond := {}
			await _doe(r.wek.bind(["baa", "alif", "noen"]), func() -> void:
				if r._wacht["soort"] in ["roep", "zelf"] and r._wacht["wat"] != "baa": stond[r.paneel.tekst()] = true)
			var goed := "Roep ze wakker!" if vraag != "" else ""
			gelijk(stond.keys(), [goed], "bij Alif en Noen, met een microfoon: %s" % mag)
			stond.clear()
			await _doe(r.roepen.bind("raa"), func() -> void: if r._wacht["soort"] in ["roep", "zelf"] and stond.is_empty(): stond[r.paneel.tekst()] = true)
			await _doe(r.roep_bootjes.bind(["alif", "raa"]), func() -> void: if r._wacht["soort"] in ["roep", "zelf"]: stond[r.paneel.tekst()] = true)
			gelijk(stond.keys(), [goed], "en bij het volgende rijtje, als er niets nieuws gevraagd is")
			await _eind()

## Schrijft een stil kind in de lucht, dan staat de grote letter erboven, vlak onder de rand. Als hij stuitert blijven zijn ogen in beeld.
func test_de_grote_letter_blijft_in_beeld() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640), Vector2i(576, 768)]:
		for l: String in ["baa", "noen", "raa"]:
			await _begin([], "stil")
			_vp.size = maat
			await beelden(3)
			var hoogst := [INF]
			await _doe(r.roepen.bind(l), func() -> void:
				if not r.roep.in_de_lucht() or r.figuur == null or not is_instance_valid(r.figuur): return
				var f := r.figuur
				hoogst[0] = minf(hoogst[0], r.wereld.op_scherm(f.position).y + f.ruimte().position.y - minf(f.hoog * 0.42 * PixelVak.PX, f.vrij_boven)))
			waar(hoogst[0] >= r.wereld.veilig().position.y, "%s op %s: het hoogste punt van zijn ogen is %.0f" % [l, maat, hoogst[0]])
			await _eind()

## Zelf een letter herkennen: het kind ziet welke. Hij komt groot uit de tas, en gaat er weer in. Staat hij al ergens, dan blijft hij daar.
## Vraagt Stip bij het tweede bootje iets nieuws, dan staat dat er terwijl het kind roept, ook als Nabil het eerste vroeg. Vraagt niemand iets, dan staat de eerste vraag er weer, en niet wat Nabil intussen zei.
func test_de_vraag_bij_het_tweede_bootje() -> void:
	for q: Array in [["roep_eerst_de_bootjes", "daar_wacht_er_nog_een"], ["nabil_roep_jij_ze", "daar_wacht_er_nog_een"], ["roep_eerst_de_bootjes", ""], ["roep_eerst_de_bootjes", "nabil_lucifers_voor_baba"]]:
		await _begin([])
		await r.zeg(q[0])
		var een: String = await _doe(r.roep_bootjes.bind(["alif", "raa"]))
		if q[1] != "": await r.zeg(q[1])
		var stond := []
		Oor.tijdens = func() -> void: stond.append(r.paneel.tekst())
		await _doe(r.roep_bootjes.bind(["alif", "raa"].filter(func(l: String) -> bool: return l != een)))
		gelijk(stond, [Zinnen.tekst(q[1] if q[1] == "daar_wacht_er_nog_een" else q[0])], "terwijl het oor luistert, na %s" % [q])
		await _eind()

func test_welke_letter_het_is() -> void:
	for q: Array in [[null, true], [Rect2(130, 60, 100, 140), false]]:
		await _begin([], "stil", false)
		var zag_hem := [0, 0]
		gelijk(await _doe(r.roepen.bind("raa", q[0]), func() -> void:
			if r._wacht["soort"] == "": return
			zag_hem[0] += 1
			zag_hem[1] += int(is_instance_valid(r.figuur) and r.figuur.letter == "raa" and not r.figuur.is_queued_for_deletion())), "hand", "geschreven")
		waar(zag_hem[0] > 1 and zag_hem[1] == (zag_hem[0] if q[1] else 0), "%s: hij stond er in %d van de %d beelden" % [q, zag_hem[1], zag_hem[0]])
		gelijk([r.figuur, r.roep._groot], [null, ""], "en daarna zit hij weer in de tas")
		await _eind()
	await _begin([])
	var f := LetterFiguur.maak("raa", 58.0)
	r.wereld.toneel().add_child(f)
	r.figuur = f
	await _doe(r.roepen.bind("raa"))
	waar(r.figuur == f and is_instance_valid(f), "een letter met ogen die er al is blijft staan")
	await _eind()

## In een rijtje schrijft een stil kind een letter; de andere roepen dan zelf, na een korte beurt.
func test_een_stil_kind_schrijft_er_een() -> void:
	for mag: bool in [true, false]:
		await _begin([], "stil", mag)
		await _doe(r.wek.bind(["baa", "alif", "noen"]))
		gelijk(Staat.gegevens["geteld"].get("schrijf_keer"), 1.0, "een keer geschreven, met een microfoon: %s" % mag)
		gelijk(RoepPlek.wakker(r), {"a": "baa", "b": "noen alif", "c": "alif", "d": "alif baa"}, "en alles is wakker")
		gelijk(klonk.filter(func(k: String) -> bool: return k.begins_with("ar/")), (["ar/naam_baa"] if mag else []) + ["ar/naam_baa", "ar/naam_alif", "ar/naam_noen"], "elke letter roept")
		if mag: gelijk(Oor.seconden, [6.0, 6.0, 3.5, 2.5], "zo lang wordt er geluisterd")
		await _eind()

## In een volgend rijtje schrijft het weer.
func test_het_volgende_rijtje() -> void:
	await _begin([], "stil")
	await _doe(r.wek.bind(["baa", "alif"]))
	await _doe(r.wek.bind(["noen"]))
	gelijk(Staat.gegevens["geteld"].get("schrijf_keer"), 2.0, "twee rijtjes, twee letters")
	await _eind()

## Het kind schreef de letter net: het mag meeroepen, en hij roept zichzelf toch, met zijn klank erbij.
func test_wekken_na_het_schrijven() -> void:
	for daarna: String in ["goed", "stem", "stil"]:
		await _begin([], daarna)
		await _doe(func() -> void:
			await r.schrijf("noen", "los", "pijlen")
			await r.wek(["noen"], true))
		gelijk(Staat.gegevens["geteld"].get("schrijf_keer"), 1.0, daarna + ": niet dubbel")
		gelijk(klonk.slice(-2), ["ar/naam_noen", "ar/klank_noen"], daarna + ": hij roept zichzelf")
		gelijk([RoepPlek.wakker(r), r.vlak], [{"b": "noen"}, null], daarna)
		await _eind()

## Is er hier geen bord met die letter, dan gaat het verhaal gewoon door.
func test_een_letter_die_nergens_staat() -> void:
	await _begin([])
	await _doe(r.wek.bind(["raa"]))
	gelijk([RoepPlek.wakker(r), klonk], [{}, ["ar/naam_raa"]], "Raa")
	await _eind()

## Wie er wakker is, is dat nog als het kind straks terugkomt, ook als het spel dicht was. Wie het hoofdstukje van voren af aan speelt vindt ze weer slapend.
func test_wakker_blijft_wakker() -> void:
	await _begin([])
	await _doe(r.wek.bind(["baa"]))
	r.af("wakker")
	var bewaard: Dictionary = JSON.parse_string(JSON.stringify(Staat.gegevens))
	ruim_op()
	h = await hoofd()
	Staat.gegevens.merge(bewaard, true)
	r = await RoepPlek.begin(h)
	gelijk(RoepPlek.wakker(r), {"a": "baa", "d": "baa"}, "verder waar het was")
	Staat.gegevens["gebleven"] = {}
	r = await RoepPlek.begin(h)
	gelijk(RoepPlek.wakker(r), {}, "van voren af aan")
	Staat.gegevens["wakker"] = {"kade": {"alif": 1}}
	r = await RoepPlek.begin(h)
	gelijk(RoepPlek.wakker(r), {"b": "alif", "c": "alif", "d": "alif"}, "wat in een vorig hoofdstukje wakker werd blijft")
	await _eind()

## Ook hoofdstukje 1 begint slapend, wat er ook bewaard is.
func test_een_hoofdstukje_van_voren_af_aan() -> void:
	await _begin([])
	for gebleven: Dictionary in [{}, {"hoofdstuk": 1, "tot": "alif"}]:
		Staat.gegevens["wakker"] = {"kade": {"baa": 1}}
		Staat.gegevens["gebleven"] = gebleven
		Staat.gegevens["vlaggen"]["zag_film"] = true
		h.speel(1)
		r = h.regie
		for i in 200:
			await beelden()
			if r._opschriften.has("poort"): break
		gelijk(r._opschriften["poort"].is_wakker(0), not gebleven.is_empty(), "van voren af aan slaapt Baa, en wie halverwege was vindt hem wakker: %s" % gebleven)
		h.stop_verhaal()
		await beelden(30)
	await _eind()

## Een bord dat al (deels) wakker is als het kind binnenkomt, en een ander woord op hetzelfde bord.
func test_een_bord_dat_al_licht_geeft() -> void:
	await _begin([])
	r.kade["borden"]["deur"] = {"midden": [200, 200], "breed": 42, "hoog": 14, "helling": 0.0}
	r.opschrift("deur", "naab", "alles")
	var oud: Opschrift = r._opschriften["deur"]
	waar(oud.is_wakker(), "het hele woord")
	r.opschrift("deur", "baab", ["alif"])
	gelijk([r._opschriften["deur"].standen, oud.is_queued_for_deletion(), r.borden().size()], [["dof", "goud", "dof"], true, 6], "alleen Alif, en het oude bord is weg")
	await _eind()

## Het bord dat het kind straks zelf schrijft slaapt door, nu en als het terugkomt.
func test_een_bord_dat_het_kind_zelf_schrijft() -> void:
	await _begin([])
	r.opschrift("a", "naar", "zelf")
	await _doe(r.wek.bind(["noen", "alif"]))
	gelijk([r._opschriften["a"].standen, r._opschriften["c"].is_wakker(1)], [["dof", "dof", "dof"], true], "de andere borden zijn wel wakker")
	r.opschrift("a", "naar", "zelf")
	gelijk(r._opschriften["a"].standen, ["dof", "dof", "dof"], "ook bij het terugkomen")
	r.wakker("a")
	waar(r._opschriften["a"].is_wakker(), "en het verhaal maakt het zelf goud")
	await _eind()

## Het kind loopt weg terwijl de letter van zijn tas groot in beeld staat, of terwijl er een tekenvlak in de lucht ligt. Daarna is er niets van over: het volgende roepmoment
## begint schoon, en een andere letter op de plek blijft liggen waar hij ligt.
func test_midden_in_een_rijtje_weg() -> void:
	for op: String in ["roep", "schrijf"]:
		await _begin([], "wacht" if op == "roep" else "stil", op == "roep")
		var klaar := [false]
		(func() -> void:
			await r.wek(["baa", "alif"])
			klaar[0] = true).call()
		for i in 200:
			await beelden()
			if r._wacht["soort"] == op: break
		gelijk([r._wacht["soort"], r.figuur != null], [op, true], op + ": Baa staat groot in beeld")
		await RoepPlek.breek_af(r, beelden)
		gelijk([klaar[0], r.roep.keus, r.roep._groot, r.roep.in_de_lucht()], [true, [], "", false], op + ": het rijtje is weg")
		Oor.antwoorden = []
		Oor.daarna = "goed"
		Oor.mag = true
		gelijk([await _doe(r.roepen.bind("raa")), r.figuur], ["goed", null], op + ": Raa roepen, zonder de grote Baa")
		var f := LetterFiguur.maak("noen", 58.0)
		r.wereld.toneel().add_child(f)
		r.figuur = f
		f.position = Vector2(50, 60)
		r._leg()
		gelijk(f.position, Vector2(50, 60), op + ": een letter van het verhaal ligt nog waar hij lag")
		await _eind()

## Het verhaal is gestopt en de plek is weg, maar het script loopt nog even leeg: dan doet niets meer iets, en gaat er niets stuk.
func test_na_het_stoppen() -> void:
	await _begin([])
	var oud := r
	h.stop_verhaal()
	await h.ga("titel")
	await beelden(3)
	waar(not is_instance_valid(oud.paneel) and is_instance_valid(oud), "de balk is weg, en het script loopt nog")
	klonk.clear()
	gelijk([await oud.roepen("baa"), await oud.roepen("baa", Rect2(1, 1, 9, 9)), await oud.roep_bootjes(["alif", "raa"])], ["", "", ""], "roepen")
	for f: Callable in [oud.wek.bind(["baa", "alif"]), oud.wek.bind(["noen"], true), oud.maak_wakker.bind("baa"), oud.groet.bind("nabil", "marhaban"), oud.fluister.bind("naar", "sloep")]: await f.call()
	gelijk([klonk, oud.vlakken(), oud.borden()], [[], {}, []], "en het is stil")
	await _eind()

# ------------------------------------------------------------------ bootjes

## Het bootje dat het oor hoorde vaart binnen.
func test_welk_bootje() -> void:
	await _begin(["goed:naam_raa", "goed"])
	gelijk(await _doe(r.roep_bootjes.bind(["alif", "raa"])), "raa", "het oor hoorde Raa")
	gelijk([Oor.gevraagd[0], zag["roep"]], [["naam_alif", "naam_raa"], {"soort": "roep", "wat": "alif", "keus": ["alif", "raa"]}], "het kent ze allebei")
	gelijk(await _doe(r.roep_bootjes.bind(["alif"])), "alif", "en dan de andere")
	gelijk(klonk, ["ar/naam_raa", "ar/naam_alif"], "ze roepen terug")
	await _eind()

func test_een_onbekende_stem_bij_de_bootjes() -> void:
	await _begin(["stem", "stem"])
	gelijk([await _doe(r.roep_bootjes.bind(["alif", "raa"])), klonk], ["alif", ["ar/klank_alif", "ar/naam_alif"]], "dan komt die het verhaal nodig heeft")
	await _eind()

## Een stil kind schrijft er een, en de volgende roept zichzelf. Dat is hetzelfde rijtje.
func test_een_stil_kind_bij_de_bootjes() -> void:
	for mag: bool in [true, false]:
		await _begin([], "stil", mag)
		var eerst: String = await _doe(r.roep_bootjes.bind(["alif", "raa"]))
		var toen: String = await _doe(r.roep_bootjes.bind(["raa"]))
		gelijk([eerst, toen, Staat.gegevens["geteld"].get("schrijf_keer")], ["alif", "raa", 1.0], "met een microfoon: %s" % mag)
		await _doe(r.roep_bootjes.bind(["raa", "alif"]))
		gelijk(Staat.gegevens["geteld"].get("schrijf_keer"), 2.0, "een nieuw rijtje")
		await _eind()

## Tikt het op een ander zeil, dan mag het die schrijven; ook als het tekenvlak er al staat.
func test_een_ander_zeil() -> void:
	for wanneer: String in ["zelf", "schrijf"]:
		await _begin([], "stil", false)
		var getikt := [false]
		var tik := func() -> void:
			if getikt[0] or r._wacht["soort"] != wanneer or wanneer == "schrijf" and r.vlak == null: return
			getikt[0] = true
			waar(r._tik_eerst(r.bootjes[1].zeil(), false), "de tik is voor het bootje")
		gelijk(await _doe(r.roep_bootjes.bind(["alif", "raa"]), tik), "raa", "getikt tijdens %s" % wanneer)
		gelijk([getikt[0], Staat.gegevens["geschreven"].keys()], [true, ["raa"]], "en alleen die is geschreven")
		await _eind()

## Staat de letter er al, dan verandert een tik op een ander zeil niets meer: wat het schreef komt binnen.
func test_een_ander_zeil_te_laat() -> void:
	await _begin([], "stil", false)
	var getikt := [false]
	var tik := func() -> void:                             # meteen als er geschreven is
		if getikt[0] or not Staat.gegevens["geschreven"].has("alif"): return
		getikt[0] = true
		r._tik_eerst(r.bootjes[1].zeil(), false)
	Staat.veranderd.connect(tik)
	gelijk([await _doe(r.roep_bootjes.bind(["alif", "raa"])), getikt[0]], ["alif", true], "Alif geschreven, dan komt Alif")
	Staat.veranderd.disconnect(tik)
	await _eind()

## Vroeg het tekenvlak om Alif, en schrijft het kind de letter van het andere zeil: dan komt dat bootje.
func test_het_andere_zeil_geschreven() -> void:
	await _begin([], "stil", false)
	var een := [false]
	var schrijft_raa := func() -> void:
		if een[0] or r._wacht["soort"] != "schrijf" or r.vlak == null: return
		een[0] = true
		r.vlak.andere.emit("bekend", "raa")
	gelijk(await _doe(r.roep_bootjes.bind(["alif", "raa"]), schrijft_raa), "raa", "dan is het die")
	waar(not klonk.any(func(k: String) -> bool: return k.begins_with("nl/hoi") or k.begins_with("nl/bord_wacht")), "en niemand zegt er iets van: %s" % [klonk])
	await _eind()

## Een letter die er niet bij is komt wel kijken; maar in de lucht wacht er geen bord.
func test_een_andere_letter_in_de_lucht() -> void:
	await _begin([], "stil", false)
	var een := [false]
	await _doe(r.roepen.bind("baa"), func() -> void:
		if een[0] or r._wacht["soort"] != "schrijf" or r.vlak == null or r._spreekt != "": return
		een[0] = true
		r.vlak.andere.emit("bekend", "alif"))
	waar(klonk.any(func(k: String) -> bool: return k.begins_with("nl/hoi_alif_kijken")), "Hoi Alif: %s" % [klonk])      # misschien in stukjes, met de letter ertussen
	waar(not klonk.any(func(k: String) -> bool: return k.begins_with("nl/bord_wacht_op_")), "hier is geen bord")
	await _eind()

## Een bootje ver weg is klein. Zolang het kind mag roepen is zijn zeil zo groot dat de letter te lezen is, en dan ook aan te tikken.
func test_een_bootje_ver_weg() -> void:
	await _begin([])
	var b: Bootje = r.bootjes[0]
	b.maat = 0.5
	r.zoom("zee")
	await beelden(2)
	gelijk(b.zeil_maat(), Vector2(14, 12), "klein")
	var breed := [0.0]
	var zeilen := [{}]
	Oor.tijdens = func() -> void:
		breed[0] = b.zeil_maat().x * r.wereld.maat()
		zeilen[0] = r.vlakken()
	await _doe(r.roep_bootjes.bind(["alif", "raa"]))
	waar(breed[0] >= 69.9, "terwijl het mag roepen: %.0f eenheden breed" % breed[0])
	gelijk(zeilen[0].keys(), ["zeil:alif", "zeil:raa"], "de proefspeler weet waar ze zijn")
	waar(zeilen[0].values().all(func(q: Rect2) -> bool: return q.size.x >= 48.0 and q.size.y >= 48.0 and Rect2(Vector2.ZERO, r.wereld.size).encloses(q)), "groot genoeg om op te tikken, en in beeld: %s" % zeilen[0])
	gelijk(r.vlakken(), {}, "en daarna is er niets meer te kiezen")
	gelijk(b.zeil_maat(), Vector2(14, 12), "en daarna weer klein")
	await b.vaar([[200, 150], [150, 170, 1.0]], 1.0)
	gelijk([b.maat, b.position], [1.0, Vector2(150, 170)], "dichterbij wordt het groter")
	await _eind()

## Vier bootjes ver weg, zoals op het dak: de zeilen bollen op zo ver als er plaats is. Er steekt er geen uit beeld en er valt er geen over zijn buurman, en ze zijn groot genoeg om
## op te tikken, ook als het kind schrijft.
func test_vier_bootjes_ver_weg() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(540, 720)]:
		await _begin([], "stil", false)
		r.wereld.size = Vector2(maat)
		for b in r.bootjes: b.queue_free()
		r.bootjes.clear()
		var wacht := [[158, 199], [56, 199], [124, 195], [90, 195]]
		r.kade["boot"].merge({"maat": 0.5, "wacht": wacht}, true)
		r.kade["zoom"]["zee"] = [107, 2.0, 112, 100]
		for i in 4: RoepPlek.bootje(r, ["alif", "raa", "baa", "noen"][i], "nacht", i)
		var zag := [{}]
		await _doe(r.roep_bootjes.bind(["alif", "raa", "baa", "noen"]), func() -> void:
			if r._wacht["soort"] != "schrijf": return
			for b in r.bootjes: zag[0][b.letter] = [b.reikt(b.groot), b.zeil_maat() * r.wereld.maat()])
		var van: float = r.wereld.van_scherm(Vector2.ZERO).x
		var tot: float = r.wereld.van_scherm(r.wereld.size).x
		var rij: Array = zag[0].values().map(func(q: Array) -> Vector2: return q[0])
		rij.sort()
		gelijk(rij.size(), 4, "%s: vier zeilen" % maat)
		for i in rij.size(): waar(rij[i].x >= (rij[i - 1].y if i > 0 else van) and rij[i].y <= tot, "%s: zeil %d staat vrij: %s, in beeld van %.0f tot %.0f" % [maat, i, rij, van, tot])
		waar(zag[0].values().all(func(q: Array) -> bool: return q[1].x >= 48.0), "%s: groot genoeg: %s" % [maat, zag[0]])
		waar(r.bootjes.all(func(b: Bootje) -> bool: return b.zeil_maat() == Vector2(14, 12)), "%s: en daarna zijn ze allemaal weer klein" % maat)
		await _eind()

## Er is weinig plaats onder de zeilen: dan schuift het beeld een stukje omhoog als het tekenvlak komt, blijft elke letter te lezen, en schuift het daarna weer terug. Is er
## plaats genoeg, dan niet.
func test_het_tekenvlak_past_onder_de_zeilen() -> void:
	for y: int in [240, 199]:
		await _begin([], "stil", false)
		for b in r.bootjes: b.queue_free()
		r.bootjes.clear()
		r.kade["boot"].merge({"maat": 0.5, "wacht": [[158, y], [90, y]]}, true)
		r.kade["zoom"]["zee"] = [124, 2.0, 100, 100]
		for i in 2: RoepPlek.bootje(r, ["alif", "raa"][i], "leeg", i)
		var onder := [0.0, 0.0]
		await _doe(r.roep_bootjes.bind(["alif", "raa"]), func() -> void:
			if r._wacht["soort"] != "schrijf": return
			onder[1] = r.wereld._zoom_op
			for b in r.bootjes: onder[0] = maxf(onder[0], r.wereld.op_scherm(b.zeil() + b.zeil_maat() * 0.5).y))
		waar(onder[0] > 0.0 and onder[0] <= zag["vlak"][2].position.y, "bootjes op %d: de zeilen komen tot %.0f, en het tekenvlak begint op %.0f" % [y, onder[0], zag["vlak"][2].position.y])
		gelijk([onder[1] > 100.0, r.wereld._zoom_op], [y == 240, 100.0], "bootjes op %d: het beeld schuift alleen als het moet, en daarna staat het weer goed" % y)
		await _eind()

## Zo breed is het zeil met zijn ra ook echt in de tekening; daar rechts naast hangt alleen de lantaarn.
func test_het_zeil_in_de_tekening() -> void:
	var boot: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/kade/kade.json"))["boot"]
	for lading: String in ["leeg", "doek", "nacht"]:
		var q := Platen.plaat("bootjes", "boot/%s#0" % lading)
		var voet := int(boot["zeil"][1] + boot["zeil_hoog"] * 0.5 + 1.0 - q.schuif.y)
		var b := q.tex.get_image()
		b.convert(Image.FORMAT_RGBA8)
		var naast := int(Bootje.TUIG[1] - q.schuif.x) + 1
		var zeil := b.get_region(Rect2i(0, 0, naast, voet)).get_used_rect()
		waar(zeil.position.x + q.schuif.x >= Bootje.TUIG[0] and zeil.end.x + q.schuif.x <= Bootje.TUIG[1] + 1.0, "%s: van %d tot %d" % [lading, zeil.position.x + q.schuif.x, zeil.end.x + q.schuif.x])
		gelijk(b.get_region(Rect2i(naast, 0, b.get_width() - naast, voet)).get_used_rect().has_area(), lading == "nacht", lading + ": ernaast")
	for k in 4:                                             # de lantaarn blijft klein als het zeil opbolt: hij moet dus precies hier hangen
		var q := Platen.plaat("bootjes", "boot/nacht#%d" % k)
		var b := q.tex.get_image()
		b.convert(Image.FORMAT_RGBA8)
		var deint := Vector2(0.0, boot["deint"][k]) - q.schuif
		var dekt := func(van: Vector2, tot: Vector2) -> int:
			var n := 0
			for y in range(int(van.y + deint.y), int(tot.y + deint.y)): for x in range(int(van.x + deint.x), int(tot.x + deint.x)): if b.get_pixel(x, y).a > 0.8: n += 1
			return n
		var l: Array = Bootje.LAMP
		gelijk(dekt.call(Vector2(l[0], l[1]), Vector2(l[2], l[1] + 3.0)), 12, "beeld %d: het dakje van de lantaarn hangt voor de hoek van het zeil" % k)
		gelijk(dekt.call(Vector2(l[2], l[3]), Vector2(q.maat().x + q.schuif.x, l[1])), 0, "beeld %d: erboven is alleen schijnsel" % k)
		waar(dekt.call(Vector2(l[0], l[3]), Vector2(l[2], l[1])) >= 20, "beeld %d: en links daarvan het zeil" % k)

## Waar alles laag staat (het dak) schuift het beeld ook op een telefoon omhoog: het vierde getal van zoom. Anders alleen op een tablet: het derde.
func test_inzoomen_op_een_telefoon() -> void:
	await _begin([])
	r.kade["zoom"]["dak"] = [107, 2.0, 112, 100]
	var op := []
	for wat: String in ["dak", "zee"]:
		r.zoom(wat)
		op.append(r.wereld._zoom_op)
	gelijk(op, [100.0, 0.0], "zoveel kunstpixels omhoog op een telefoon")
	await _eind()

## Legt een ander het beeld nu, zoals de toeter van dichtbij, dan hoort die dat er een tekenvlak komt en waar, en dat het weer weg is. Dan kan hij plaats maken.
func test_wie_het_beeld_legt_maakt_plaats() -> void:
	await _begin([], "stil", false)
	var hoorde := []
	r.leg_anders = func() -> void: hoorde.append(r.roep.lucht_vak() if r.roep.in_de_lucht() else Rect2())
	gelijk(await _doe(r.roepen.bind("raa", Rect2(8, 88, 344, 340))), "hand", "geschreven")
	r.leg_anders = Callable()
	waar(not hoorde.is_empty() and hoorde[0].size.y >= 200.0 and hoorde[0] == zag["vlak"][2], "eerst waar het tekenvlak komt: %s, en daar kwam het: %s" % [hoorde, zag["vlak"][2]])
	gelijk(hoorde[-1], Rect2(), "en dan dat het weer weg is")
	await _eind()

## De letter staat ergens anders op het scherm (het leitje van de toeter): dat blijft vrij als het tekenvlak komt.
func test_een_letter_op_een_leitje() -> void:
	await _begin([], "stil", false)
	var leitje := Control.new()
	leitje.position = Vector2(130, 60)
	leitje.size = Vector2(100, 140)
	r._boven.add_child(leitje)
	gelijk(await _doe(r.roepen.bind("raa", leitje)), "hand", "geschreven")
	waar(zag["vlak"][2].position.y >= 200.0, "het tekenvlak begint onder het leitje: %s" % zag["vlak"][2])
	await _eind()
