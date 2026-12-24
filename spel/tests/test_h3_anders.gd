# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabellen van hoofdstukje 3 in docs/VERHAAL.md: "Waar je op kunt tikken", "Als het anders loopt" en "Hints".

const VOOR := ["binnen", "wand", "eerst_thee", "rana", "leuning", "raa", "ding", "fluistert", "fornuis"]      ## wat er allemaal af is voor het halen begint
const HAAL := VOOR + ["lijstje"]
var _h: Hoofd

func _ga(af: Array, plek: String, tas: Array) -> Regie:
	Staat.gegevens["gebleven"] = {"hoofdstuk": 3, "tot": af[-1], "af": af, "plek": plek, "tas": tas, "thuis": ["baa", "alif", "noen"] + (["raa"] if "leuning" in af else []),
		"dieren": {"baba": {"plek": "werkplaats", "staplek": "baba_fornuis"}, "nabil": {"plek": "kade", "staplek": "nabil_kruk", "plaat": "nabil@kruk"}}, "beelden": {} if not "ketel" in af else {"werkplaats/ketel": [""]},
		"dicht": {"dak": [] if not "leuning" in af else ["dicht_eerst_het_bord"] if not "fornuis" in af else ["baba_eerst_thee"]}}
	_h.speel(3)
	await _tot_rust(_h)
	return _h.regie

## Wat er gezegd wordt na een tik hierop. `waar_`: een punt van de plek, voor iets met een gat in het midden (door de bocht van de leuning heen raak je de kast).
func _na_een_tik(r: Regie, knop: String, waar_ := Vector2.INF) -> Array:
	var gezegd: Array[String] = []
	var hoor := func(id: String) -> void: if not id.trim_prefix("nl/") in gezegd: gezegd.append(id.trim_prefix("nl/"))
	Geluid.stem_klaar.connect(hoor)
	r._zei_bij.clear()
	if r.wereld.vlakken().has(knop): r.wereld.tik(r.wereld.vlakken()[knop].get_center() if waar_ == Vector2.INF else r.wereld.op_scherm(waar_))
	else: fout("%s is niet te tikken op %s" % [knop, r.reis.plek])
	await beelden(4)
	await _tot_rust(_h)
	Geluid.stem_klaar.disconnect(hoor)
	return gezegd

func test_als_het_anders_loopt() -> void:
	oor = "goed"
	_h = await _begin(1)
	for q: Array in [
			[HAAL, "plein", ["thee", "kwast"], "ding:fontein", ["waar_doen_we_het_water_in"], "de fontein zonder ketel"],
			[HAAL + ["ketel", "water"], "werkplaats", ["thee", "ketel_vol"], "dier:baba", ["baba_water_heb_ik", "hint_op_de_kade"], "bij Baba met water, zonder lucifers"],
			[HAAL + ["lucifers"], "werkplaats", ["thee", "lucifers"], "dier:baba", ["baba_vuur_heb_ik", "hint_bij_het_fornuis"], "bij Baba met lucifers, zonder water"],
			[HAAL, "werkplaats", ["thee"], "dier:baba", ["baba_nu_nog_lucifers", "baba_ketel_is_leeg", "hint_bij_het_fornuis"], "bij Baba met niets"],
			[HAAL + ["ketel"], "werkplaats", ["thee", "ketel"], "dier:baba", ["baba_nu_nog_lucifers", "baba_ketel_is_leeg", "hint_op_het_plein"], "bij Baba met een lege ketel"]]:
		var r := await _ga(q[0], q[1], q[2])
		var af: Array = r.reis.klaar.duplicate()
		gelijk(await _na_een_tik(r, q[3]), q[4], q[5])
		gelijk([r.reis.klaar, r.reis.plek], [af, q[1]], q[5] + ": er is verder niets gebeurd")
	# op de kade voor het bord van het fornuis licht geeft: Nabil groet, en de zee is nog leeg
	for af: Array in [VOOR.slice(0, 4), VOOR.slice(0, 7)]:
		var r := await _ga(af, "plein", ["thee", "kwast"])
		r.wereld.tik(r.wereld.vlakken()["uitgang:kade"].get_center())
		await beelden(4)
		await _tot_rust(_h)
		gelijk(r.praten.laatste.get("nabil", ""), "groet:nabil:marhaban", "Nabil groet")
		gelijk(r.bootjes, [], "de zee is nog leeg")
		gelijk(r.wereld.dier("nabil").plaat, "nabil@kruk", "hij zit op zijn kruk, met zijn pet op")
		waar(not r.wereld.ding("pet")["s"].visible, "en die ligt dus niet meer op de kruk")
	# en wie met het ene terugkomt hoeft Baba niet eens aan te tikken
	for q: Array in [["water", "baba_water_heb_ik"], ["lucifers", "baba_vuur_heb_ik"]]:
		var r := await _ga(HAAL + ["ketel"] + [q[0]], "plein", ["thee"])
		r.wereld.tik(r.wereld.vlakken()["uitgang:werkplaats"].get_center())
		await beelden(4)
		await _tot_rust(_h)
		gelijk([r.reis.plek, r.praten.laatste.get("baba", "")], ["werkplaats", q[1]], "Baba zegt zelf wat er nog mist, na %s" % q[0])
	await _eind(_h)

func test_hints() -> void:
	oor = "goed"
	_h = await _begin(1)
	for q: Array in [
			[VOOR.slice(0, 3), "werkplaats", ["hint_achterin", "hint_bij_de_trap"], "verfkast"],
			[VOOR.slice(0, 4), "werkplaats", ["hint_achterin", "hint_bij_de_trap"], "leuning"],
			[VOOR.slice(0, 4), "kade", ["hint_in_de_werkplaats", "hint_achterin", "hint_bij_de_trap"], "uitgang:plein"],
			[VOOR.slice(0, 7), "werkplaats", ["hint_het_ding_weet_het", "hint_tik_op_het_fornuis"], "fornuis"],
			[HAAL, "werkplaats", ["hint_bij_het_fornuis", "hint_iets_dat_rammelt"], "ketel"],
			[HAAL + ["ketel", "lucifers"], "werkplaats", ["hint_op_het_plein", "hint_bij_de_fontein"], "uitgang:plein"],
			[HAAL + ["ketel", "lucifers"], "plein", ["hint_bij_de_fontein"], "fontein"],
			[HAAL + ["ketel", "water"], "werkplaats", ["hint_op_de_kade", "hint_bootjes_op_zee"], "uitgang:plein"],
			[HAAL + ["ketel", "water"], "plein", ["hint_op_de_kade", "hint_bootjes_op_zee"], "uitgang:kade"],
			[HAAL + ["ketel", "water", "lucifers", "laarzen"], "kade", ["hint_in_de_werkplaats", "hint_bij_baba"], "uitgang:plein"],
			[HAAL + ["ketel", "water", "lucifers"], "werkplaats", ["hint_bij_baba"], "dier:baba"]]:
		var r := await _ga(q[0], q[1], ["thee", "ketel"])
		gelijk([r._hints, r._wacht["wat"]], [q[2], q[3]], "%s, op %s" % [q[0][-1], q[1]])
	await _eind(_h)

## Een donker bord bromt, het fornuis fluistert vanaf dat Stip het zegt, en na Raa gaat Rana bij elke tik op de leuning nog eens.
func test_waar_je_op_kunt_tikken() -> void:
	oor = "goed"
	_h = await _begin(1)
	var r := await _ga(VOOR.slice(0, 4), "werkplaats", ["thee", "kwast"])
	gelijk(await _na_een_tik(r, "ding:wand"), ["die_slapen_nog"], "een donker bord")
	gelijk(await _na_een_tik(r, "ding:fornuisbord"), ["die_slapen_nog"], "dat van het fornuis ook")
	gelijk(await _na_een_tik(r, "ding:fornuis"), [], "het fornuis zegt nog niets")
	r = await _ga(HAAL, "werkplaats", ["thee", "kwast"])
	for d: String in ["fornuis", "fornuisbord"]: gelijk(await _na_een_tik(r, "ding:" + d), ["ar/stuk_naa", "ar/klank_raa"], "%s fluistert zijn woord" % d)
	for keer in 2:
		gelijk(await _na_een_tik(r, "ding:leuning", Vector2(187, 142)), ["rana_nog_een_keer"] if keer == 0 else [], "Rana gaat nog eens, keer %d" % (keer + 1))
		gelijk([r.wereld.dier("rana").hoogte > 0.0, r.reis.dieren["rana"]["staplek"]], [true, "rana_trap"], "en zit dan weer boven")
	for d: String in ["verfkast", "mand"]: gelijk([await _na_een_tik(r, "ding:" + d), r.wereld._grapje_van(d)], [[], {}], "in de %s zit niemand meer" % d)
	gelijk([r.wereld.ding("verfkast")["naam"], r.wereld.ding("mand")["naam"]], ["verfkast#leeg", "mand#0"], "de kast is leeg, en er steekt geen staart meer uit de mand")
	gelijk(await _na_een_tik(r, "uitgang:dak"), ["baba_eerst_thee"], "de trap naar het dak: eerst thee")
	r = await _ga(HAAL, "plein", ["thee", "kwast"])
	for d: String in ["raambord", "bakkerbord", "fonteinbord"]: gelijk(await _na_een_tik(r, "ding:" + d), ["die_slapen_nog"], "een donker bord op het plein: " + d)
	gelijk(await _na_een_tik(r, "ding:nest"), ["ar/naam_noen", "ar/klank_noen"], "het nest is Noen")
	await _eind(_h)

## Liep het kind weg voor het bootje met de laarzen, dan kan het toch thee zetten. En Baba zwaait: het heeft alles.
func test_zonder_laarzen() -> void:
	oor = "goed"
	_h = await _begin(1)
	var r := await _ga(HAAL + ["ketel", "water", "lucifers"], "werkplaats", ["thee", "kwast", "ketel_vol", "lucifers"])
	waar(r.wereld.dier("baba").wacht_op_je, "Baba zwaait")
	r.wereld.tik(r.wereld.vlakken()["dier:baba"].get_center())
	await beelden(4)
	await _tot_rust(_h)
	gelijk([r._stap, Staat.tas], ["klaar", ["kwast"]], "er is thee, en het hoofdstukje is uit")
	await _eind(_h)

## De leuning is dun. Wie op de treden tikt terwijl hij gloeit, of in de bocht (daar zie je de kast), bedoelt hem ook.
func test_vlak_naast_de_leuning_tikken() -> void:
	oor = "geen"
	_h = await _begin(1)
	for q: Array in [["op het hout", Vector2(187, 142)], ["op de treden", Vector2(214, 160)], ["in de bocht", Vector2(150, 125)], ["in het midden", Vector2(165, 135)]]:
		var r := await _ga(VOOR.slice(0, 4), "werkplaats", ["thee", "kwast"])
		gelijk(r._wacht["wat"], "leuning", "het verhaal wacht op de leuning")
		r.wereld.tik(r.wereld.op_scherm(q[1]))
		await beelden(4)
		waar(not r.wachten.wacht_nu, "%s: Raa komt" % q[0])
	await _eind(_h)
