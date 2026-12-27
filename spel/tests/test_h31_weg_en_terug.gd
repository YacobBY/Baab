# SPDX-License-Identifier: GPL-3.0-or-later
extends H31Echt
## Het kind gaat midden in hoofdstukje 31 weg, en het spel gaat dicht. Later komt het terug met alles zoals het was, en iemand zegt waar het verhaal was.

## Het spel gaat dicht en weer open: alles wat niet in het bestand staat is weg.
func _dicht_en_open() -> void:
	h.stop_verhaal()
	Staat.gegevens["hoofdstuk"] = 31                         # de verhalen hiervoor zijn uit
	Staat.bewaart = true
	Staat.bewaar()
	Staat.bewaart = false
	Staat.gegevens = Staat.LEEG.duplicate(true)
	Staat.laad()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Staat.BESTAND))
	Staat.gegevens["vlaggen"] = {"kent_stip": true, "weet_van_stip": true}
	await _s(1.0)
	zinnen.clear()
	h.speel(Staat.waar_verder())
	await _wacht(func() -> bool: return h.regie.paneel != null and not h._wisselt and h.regie._stap != "", "het spel gaat verder")

## Speelt door tot `stap` op `soort` wacht, en gaat dan weg. Daarna: [welke stap het is, wat er het eerst gezegd wordt, waar het kind is, wie er is].
func _weg_bij(stap: String, soort: String, daarna: Array) -> void:
	var wat := "weg bij %s %s" % [stap, soort]
	if not await _tot(stap, soort): return
	await _s(0.4)
	await _dicht_en_open()
	var r: Regie = h.regie
	await _wacht(func() -> bool: return not zinnen.is_empty(), wat + ": er wordt iets gezegd")
	var wie: Array = r.wereld.dieren().keys().filter(func(w: String) -> bool: return not w in ["speler", "maatje"])
	wie.sort()
	gelijk([r._stap, zinnen[0] if not zinnen.is_empty() else "", r.reis.plek, wie], daarna, wat)

func test_op_de_rots() -> void:
	_met_microfoon("goed")
	await _in(31)
	await _weg_bij("bootjes", "roep", ["bootjes", "daar_zijn_twee_bootjes", "rots", ["baba"]])
	await _weg_bij("deur", "tik", ["deur", "dicht_eerst_het_bord", "rots", ["baba", "hond", "nabil"]])
	await _weg_bij("hij", "tik", ["hij", "groet:wachter:marhaban", "rots", ["hond", "nabil", "wachter"]])
	await _weg_bij("duwtje", "tik", ["duwtje", "wachter_dat_moet_je_boven_zien", "rots", ["hond", "nabil", "wachter"]])
	await _weg_bij("mand", "tik", ["mand", "nabil_dit_duurt_te_lang", "rots", ["hond", "nabil", "wachter"]])
	await _weg_bij("mee", "tik", ["mee", "wachter_neem_mijn_lampje_mee", "rots", ["hond", "nabil", "wachter"]])
	waar(h.regie.wereld.dier("wachter").offset_lucht.y < -60.0, "hij hangt nog naast het bord")
	await _eind()

func test_in_de_toren() -> void:
	_met_microfoon("goed")
	await _met(TOT_DE_MAND)
	await _weg_bij("lampje", "tik", ["lampje", "hint_een_rondje_met_je_vinger", "trapgat", ["baba"]])
	gelijk(h.regie.wereld.dier("speler").plaat, "konijn", "binnen zijn de zwemvesten uit")
	await _weg_bij("slak", "tik", ["slak", "kijk_een_slak", "trapgat", ["baba"]])
	await _weg_bij("saad", "schrijf", ["saad", "hij_heet_saad", "trapgat", ["baba"]])
	waar(not Staat.is_thuis("saad"), "Saad is nog niet thuis")
	await _weg_bij("zomer", "tik", ["zomer", "hint_kijk_op_de_trap", "trapgat", ["baba"]])
	waar(Staat.is_thuis("saad"), "en nu wel")
	await _weg_bij("sajf", "schrijf", ["sajf", "fluister:sajf:zomerbord", "trapgat", ["baba"]])
	await _weg_bij("boven", "tik", ["boven", "regent_het_binnen", "trapgat", ["baba"]])
	gelijk(h.regie.wereld.dier("baba").houding, "zit", "Baba zit in de warmte")
	await _tot("klaar")
	await _eind()

## Is de mand weg, dan mag het kind terug naar de rots, en weer naar binnen: ook als het spel intussen dicht was.
func test_heen_en_weer_door_de_torendeur() -> void:
	_met_microfoon("goed")
	await _met(TOT_DE_ZOMER)
	var r: Regie = h.regie
	if await _tot("zomer", "tik"):
		_tik(r.wereld.vlakken()["uitgang:rots"].get_center())
		await _wacht(func() -> bool: return r.reis.plek == "rots" and not h._wisselt, "naar de rots")
		await _s(1.0)
		await _dicht_en_open()
		r = h.regie
		gelijk([r.reis.plek, r.reis.is_open("trapgat")], ["rots", true], "het is buiten, en de torendeur is open")
		await _wacht(func() -> bool: return r.wereld.vlakken().has("uitgang:trapgat"), "er is een weg terug")
		_tik(r.wereld.vlakken()["uitgang:trapgat"].get_center())
		await _wacht(func() -> bool: return r.reis.plek == "trapgat" and not h._wisselt, "en weer naar binnen")
	await _tot("klaar")
	await _eind()
