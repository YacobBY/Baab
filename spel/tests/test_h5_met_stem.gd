# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 5 met een kind dat alles meteen goed roept: elke zin uit VERHAAL.md, in die volgorde, en niets dubbel.

const ZINNEN := ["het_is_donker", "baba_lichtjes_in_de_toren", "baba_ze_zien_ons_niet", "baba_schrijf_groot", "eerst_baa", "stip_stip_stip", "nu_noen", "nu_raa", "rana_mijn_letter", "en_alif", "daar_komen_ze",
	"vier_letters_thuis", "vier_bootjes_binnen", "nog_vierentwintig", "wie_staat_daar", "nabil_dat_bord", "nabil_slagtand", "nabil_niemand_schreef", "baba_een_bord_voor_nabil", "baba_van_mijn_leerling", "baba_kies_een_kleur",
	"nabil_schrijf_je_slagtand", "nabil_naab_dat_ben_ik", "dank_je_zegt_hij", "boven_zijn_kruk", "een_briefje", "baba_kan_het_niet_lezen", "baba_er_mist_te_veel", "wie_woont_daar", "lees_jij_hem_nog",
	"baba_morgen_zusjes", "baba_ook_een_bord", "baba_eerst_slapen"]

func test_van_begin_tot_eind() -> void:
	oor = "goed"
	var gezegd: Array[String] = []
	var hoor := func(id: String) -> void:
		var zin := id.trim_prefix("nl/").get_slice("-", 0)
		if id.begins_with("nl/") and (gezegd.is_empty() or gezegd[-1] != zin): gezegd.append(zin)
	Geluid.stem_klaar.connect(hoor)
	var stappen := await _volgt_de_hints(5)
	Geluid.stem_klaar.disconnect(hoor)
	gelijk(stappen, ["lucht", "donker", "lucht_baa", "lucht_noen", "lucht_raa", "lucht_alif", "boten", "rana_slaapt", "plof", "nabil", "verf", "bord", "bord_lezen", "dank", "papiertje", "briefje", "poort", "nacht", "klaar"], "de stappen")
	gelijk(gezegd.filter(func(z: String) -> bool: return z in ZINNEN), ZINNEN, "de zinnen, in de volgorde van het verhaal")
	gelijk(gezegd.filter(func(z: String) -> bool: return not z in ZINNEN and not z in ["en_zijn_lichtje", "stip", "nu_jij"]), [], "en meer zegt er niemand; bij het lezen van het bord alleen \"Nu jij.\"")
