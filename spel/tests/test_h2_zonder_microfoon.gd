# SPDX-License-Identifier: GPL-3.0-or-later
extends H2Kind
## Er is geen microfoon: dan schrijft het kind meer, en mist het niets van het verhaal.
func test_zonder_microfoon() -> void:
	var u := await _speel_2("geen")
	gelijk(u["telt"]["schrijf_keer"], 6.0, "bij elk rijtje een letter, en de eerste van het woord")
	gelijk([u["tas"], u["thuis"], u["klaar"]], [["thee", "kwast"], ["baa", "alif", "noen"], [2]], "alles is er")
	for z: String in ["bananen_voor_nabil", "kist_met_niks", "nabil_slagtand_twee", "baba_kan_er_niet_uit", "noen_is_thuis", "nabil_baab_een_deur", "dank_je_zegt_hij", "baba_mijn_leerling", "baba_rana_waar"]: waar(z in u["zei"], z + " klinkt")

## Een kind zonder microfoon tikt op het zeil van Alif: dan mag het die schrijven, en die komt het eerst.
func test_een_ander_zeil() -> void:
	await _start("geen")
	_h.speel(2)
	var getikt := [false]
	var eerst := [""]
	await _speel_door(func() -> bool: return _h.regie.is_af("boot_baa") and _h.regie.is_af("boot_alif"), func(r: Regie) -> bool:
		if eerst[0] == "" and r._stap.begins_with("boot_"): eerst[0] = r._stap
		if getikt[0] or not r.roep.in_de_lucht() or r.vlak == null or r.vlak.stand()["fase"] != "schrijft": return false
		getikt[0] = true
		for b: Bootje in r.bootjes: if b.letter == "alif": r._tik_eerst(b.zeil(), false)
		return true)
	gelijk([getikt[0], eerst[0]], [true, "boot_alif"], "het bootje van Alif komt het eerst")
	await _klaar()
