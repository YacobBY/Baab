# SPDX-License-Identifier: GPL-3.0-or-later
extends H13proef
## De dadelkraam: een of twee lichtjes (stap 5 van hoofdstukje 13). Met een staat er weer een luipaard, met twee staan er dadels, en geen van de twee is fout. En de hints: waar je kunt kijken, niet wie het is.

## Drie keer een lichtje te weinig: de haan roept het om, het masker heeft elke keer een gekkere bek, na de tweede keer komt Taa kijken, en na de derde gloeit er iets.
func test_drie_keer_een_luipaard() -> void:
	_met_microfoon("goed")
	var r := await _na("nee")
	for keer in 3:
		if not await _zet_lichtjes(1): break
		await _wacht(func() -> bool: return r._spreekt == "haan_verse_luipaard", "Luipaard! (%d)" % (keer + 1))
		gelijk(r.bord.woord, "namir", "er staat weer een luipaard")
		await _wacht(func() -> bool: return _naam("masker") == "masker#bek%d" % (keer + 1), "het masker, met bek %d" % (keer + 1))
		await _wacht(func() -> bool: return r.bord.modulate.a < 0.05 and r.wereld._zoom.z == 2.0, "het grote bord hangt er niet meer voor")
		gelijk(gevaar(r), [], "en verder niets")
		if keer == 0: await _wacht(func() -> bool: return r._spreekt == "stuk_ta", "je hoort de dadels nog eens")
		if keer == 1:
			await _wacht(func() -> bool: return r._spreekt == "kijk_eens_naar_taa", "Kijk eens naar Taa")
			var b: Node2D = r.bordwerk()._erbij
			waar(b is LetterFiguur and b.letter == "taa", "hij staat naast het bord")
		await _wacht(func() -> bool: return r.vlak != null and is_instance_valid(r.vlak) and r.vlak._fase == "schrijft", "de lichtjes zweven weer")
		gelijk(r.vlak.wenk, keer == 2, "pas na de derde keer gloeien er plekjes")
		await _wacht(func() -> bool: return r.bord.modulate.a > 0.95, "en het bord is er weer")
	await _zet_lichtjes(2)
	await _wacht(func() -> bool: return "tamr_dat_zijn_dadels" in zinnen, "dadels")
	gelijk(zinnen.count("kijk_eens_naar_taa"), 1, "een keer")
	await _eind()

## Eronder: dat is Baa. Die komt even hallo zeggen, en het vlak vraagt het nog eens. Op het bord komt hij niet.
func test_een_lichtje_eronder() -> void:
	_met_microfoon("goed")
	var r := await _na("nee")
	if await _zet_lichtjes(-1):
		await _wacht(func() -> bool: return "hoi_baa_kijken" in zinnen or "bord_wacht_op_taa" in zinnen, "Baa komt kijken")
		gelijk([r.bord.woord, "haan_verse_luipaard" in zinnen], ["tamr", false], "er verandert niets op het bord, en de haan roept niets")
		gelijk(gevaar(r), [], "en er staat niets geks")
		await _zet_lichtjes(2)
		await _wacht(func() -> bool: return "tamr_dat_zijn_dadels" in zinnen, "dadels")
	await _eind()

## Eerst een, en na drie tellen de tweede: het vlak wacht vijf tellen.
func test_het_vlak_wacht_op_het_tweede() -> void:
	_met_microfoon("goed")
	var r := await _na("nee")
	if await _wacht(func() -> bool: return r.vlak != null and is_instance_valid(r.vlak) and r.vlak._fase == "schrijft" and r.vlak._romp, "de lichtjes zweven"):
		await _s(0.5)
		var v := r.vlak
		for i in 2:
			_pen_neer(v, v.bord.past(0) * Schrijver.puntjes("taa_begin")[i])
			_pen_op(v)
			if i == 0: await _s(3.0)
		await _wacht(func() -> bool: return "tamr_dat_zijn_dadels" in zinnen, "samen maken ze Taa")
		waar(not "haan_verse_luipaard" in zinnen, "en geen luipaard")
	await _eind()

## Doet het kind niets, dan zegt Stip waar het te vinden is. Haar tweede hint noemt nog steeds geen naam.
func test_de_hints() -> void:
	var r := await _na("nee")
	if await _wacht(func() -> bool: return r.vlak != null and is_instance_valid(r.vlak) and r.vlak._fase == "schrijft", "de lichtjes zweven") and await _uitgepraat():
		await _wacht(func() -> bool: return r._spreekt == "hint_in_je_boekje", "Kijk eens in je boekje")
		waar(r.paneel.boekje_is_open(), "het gaat open")
		await _wacht(func() -> bool: return r._spreekt == "hint_letters_met_lichtjes_boven", "Bij de letters met lichtjes boven")
	await _eind()

## "Wie hoor je hier?" Wie stil is hoort de dadels nog eens, voor de eerste hint: anders moet een kind onthouden wat het net hoorde.
func test_je_hoort_de_dadels_nog_eens() -> void:
	var r := await _na("nee")
	if await _wacht(func() -> bool: return r.vlak != null and is_instance_valid(r.vlak) and r.vlak._fase == "schrijft", "de lichtjes zweven") and await _uitgepraat():
		zinnen.clear()
		await _wacht(func() -> bool: return r._spreekt == "stuk_ta", "ta, nog eens")
		waar(not "hint_in_je_boekje" in zinnen, "en dat is voor de eerste hint")
	await _eind()

## En met een tik op haar meteen.
func test_een_tik_op_stip() -> void:
	var r := await _na("nee")
	if await _wacht(func() -> bool: return r.vlak != null and is_instance_valid(r.vlak) and r.vlak._fase == "schrijft", "de lichtjes zweven") and await _uitgepraat():
		zinnen.clear()
		for zin: String in ["hint_in_je_boekje", "hint_letters_met_lichtjes_boven"]:
			r._op_paneel("ballon")
			r.paneel.getikt.emit("ballon")
			await _wacht(func() -> bool: return zin in zinnen, zin)
			await _uitgepraat()
	await _eind()
