# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 39, het vierde achter de tweede deur (docs/REEKS.md). Dit is: هٰذَا met een woord erachter, وَ (en) ervoor, en vandaag. Wat er gebeurt staat in docs/VERHAAL-8.md (hoofdstukje 4).
## Het speelt op de kade. Waar het om gaat: na وَ is ook de Alif van het lidwoord stil: wal-qamaroe.

const PLEK := "kade"
const DIT_DEUR := "haadhaa_baaboen"
const DIT_BOEK := "haadhaa_kitaaboen"
const EN_MAAN := "wal_qamaroe"
const ZON_EN_MAAN := "asj_sjamsoe_wal_qamaroe"
const EEN_DAG := "jawmoen"
const VANDAAG := "al_jawmoe"

var r: Regie
var ks: KopStaart

func speel(regie: Regie) -> void:
	r = regie
	ks = KopStaart.new(r)
	r.plekken = {PLEK: _kade}
	if r.van_voren():
		r.zet("nabil", "kade/nabil_kruk", {"plaat": "nabil@kruk"})
		r.beeld("kade/poort", "poort#open")
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("dit", PLEK, "tik:kist", _dit, ["hint_bij_nabil_op_de_kade"]).na("begin").zegt("nabil_ik_schrijf_alles_op").gloeit().anders_vanzelf(),
		r.taak("en", PLEK, "vanzelf", _en).na("dit"),
		r.taak("dag", PLEK, "vanzelf", _dag).na("en"),
	])
	await r.slot()

func _kade() -> void:
	r.sluit("plein", "dat_lees_je_zo")
	r.sluit("heuvel", "dat_lees_je_zo")
	r.grapjes = {"toren": [], "nabil": ["nabil_ik_schrijf_alles_op"]}

func _begin() -> void:
	r.houding("nabil", "wuif")
	await r.zeg("nabil_ik_schrijf_alles_op")
	r.houding("nabil", "")
	r.kijk_naar("kist")

func _dit() -> void:
	if not await ks.lees(DIT_DEUR, 1.0, 1, Color.WHITE, true): return
	await r.zeg("haadhaa_baaboen_dit_is_een_deur")
	await r.zeg("nabil_een_deur_die_ken_ik_nu")
	r.sluit_bord()
	if not await ks.lees(DIT_BOEK): return
	await r.zeg("haadhaa_kitaaboen_dit_is_een_boek")
	r.sluit_bord()

## Waaw ervoor: en. Nu is ook de Alif stil.
func _en() -> void:
	await r.zeg("nabil_hoe_schrijf_ik_en")
	if not await ks.ervoor(EN_MAAN, "", [["waaw_ervoor_dat_is_en"]]): return
	r.bord.wijs_letter(1)
	await r.zeg("nu_is_alif_ook_stil")
	if r.gestopt: return
	r.bord.wijs_niets()
	if not await ks.lees(EN_MAAN, 1.0, 1, Color.WHITE, true): return
	r.sluit_bord()
	if not await ks.lees(ZON_EN_MAAN, 1.0, 1, Color.WHITE, true): return
	await r.zeg("de_zon_en_de_maan")
	r.sluit_bord()

func _dag() -> void:
	if not await ks.een(EEN_DAG, true): return
	if not await ks.lees(EEN_DAG): return
	await r.zeg("jawmoen_een_dag")
	r.sluit_bord()
	if not await ks.de(VANDAAG): return
	if not await ks.lees(VANDAAG, 1.0, 1, Color(1.0, 0.9, 0.55)): return
	await r.zeg("al_jawmoe_vandaag")
	r.houding("nabil", "wuif")
	await r.zeg("nabil_vandaag_komt_er_nog_een_kist")
	r.houding("nabil", "")
	r.sluit_bord()

static func vooruit() -> Array[Callable]: return Reis.vooruit([PLEK], ["nabil"])
