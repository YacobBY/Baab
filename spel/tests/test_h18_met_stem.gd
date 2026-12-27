# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 18 met een kind dat alles meteen goed roept: elke zin uit VERHAAL-4.md, in die volgorde, en niets dubbel.

const STAPPEN := ["begin", "thaa", "raa", "bij", "kathier", "kabier", "beer", "kruk", "doebb", "lik", "jij", "smaak", "rana", "klaar"]
const ZINNEN := ["wasbeer_niet_aankomen", "we_willen_een_ijsje", "wasbeer_ik_was_mijn_oren", "wasbeer_schrijf_maar_op", "drie_bollen_dat_is_thaa", "en_zijn_lichtjes", "stip_stip_stip", "roep_zijn_naam",
	"wasbeer_aha_drie_bollen", "wasbeer_knikkerbaan_is_stuk", "die_ken_je_roep_hem", "wasbeer_hij_valt_er_af", "een_bij_dat_is_zayn", "dit_is_raa", "met_een_lichtje_zaaj", "net_als_een_bij",
	"maak_een_baan", "lichtje_een_boven", "stip", "wasbeer_hij_blijft_liggen", "zaaj_is_thuis", "die_letters_ken_je_allemaal", "kathier_dat_is_veel", "wasbeer_veel_ijs", "dat_is_te_veel",
	"stip", "wie_hoor_je_nu", "nu_jij", "kabier_dat_is_groot", "beer_ik_rook_ijs", "wasbeer_op_elke_kruk", "dit_teken_twee_kuiltjes", "zeg_de_letter_twee_keer", "nu_jij",
	"doebb_dat_is_een_beer", "wasbeer_dubbel", "beer_ik_tel_dubbel", "en_jij_vraagt_ze", "banaan_of_amandel", "daar_is_de_bij_weer", "en_zijn_lichtje", "stip", "nu_jij",
	"mawz_dat_zijn_bananen", "wasbeer_een_bananenijs", "maar_waar_is_hier"]
const GROETEN := ["groet:wasbeer:marhaban", "groet:beer:sjoekran", "groet:wasbeer:wa_anta", "groet:rana@weg:anaa_hoenaa"]
var groeten: Array[String] = []
var _was := ""

func _kijk_na(r: Regie) -> void:
	super(r)
	if r._spreekt.begins_with("groet:") and r._spreekt != _was: groeten.append(r._spreekt)
	_was = r._spreekt

func test_van_begin_tot_eind() -> void:
	oor = "goed"
	var gezegd: Array[String] = []
	var hoor := func(id: String) -> void:
		var zin := id.trim_prefix("nl/").get_slice("-", 0)
		if id.begins_with("nl/") and (gezegd.is_empty() or gezegd[-1] != zin): gezegd.append(zin)
	Geluid.stem_klaar.connect(hoor)
	var stappen := await _volgt_de_hints(18)
	Geluid.stem_klaar.disconnect(hoor)
	gelijk(stappen, STAPPEN, "de stappen")
	gelijk(gezegd.filter(func(z: String) -> bool: return z != "die_komt_later"), ZINNEN, "de zinnen, in de volgorde van het verhaal, en meer zegt er niemand")
	gelijk(groeten, GROETEN, "en de groeten")
	gelijk([Staat.tas, Staat.gegevens["thuis"].slice(-1)], [Staat.BEGIN[19]["tas"], ["zaaj"]], "de wasbeer heeft het bakje, en Zaaj is thuis")
	for w: String in ["kathier", "kabier", "doebb", "mawz"]: waar(w in Staat.woorden(), "en het kind las %s: %s" % [w, Staat.woorden()])
