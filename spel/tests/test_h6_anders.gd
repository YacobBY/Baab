# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabel "Als het anders loopt" bij hoofdstukje 1 in docs/VERHAAL-2.md: door de poort voor de bootjes er zijn, Raa eerst, en de tak voor het raam. En wie terugloopt naar de kade.

const VOOR_HET_RAAM := ["boot_1", "noen", "raa", "koffer", "doek", "boot_2", "hut", "staart", "karretje", "rana"]

## Een oor dat steeds de laatste hoort van wat er mag: bij de bootjes dus Raa.
class Eigenwijs extends "res://tests/nep_oor.gd":
	func beurt(verwacht: PackedStringArray, s: float) -> Dictionary:
		var uit := await super(verwacht, s)
		return uit.merged({"wie": verwacht[-1]}, true)

var zei: Array[String] = []
var _spreekt := ""
func _kijk_na(r: Regie) -> void:
	super(r)
	_schrijf_op(r)

func _schrijf_op(r: Regie) -> void:
	if r._spreekt != _spreekt and r._spreekt != "": zei.append(r._spreekt)
	_spreekt = r._spreekt

## Deze zinnen klinken in deze volgorde; wat er verder tussendoor komt mag.
func _in_volgorde(wil: Array, wat: String) -> void:
	var i := 0
	for z: String in wil:
		var hier := zei.find(z, i)
		if hier < 0: return fout("%s: '%s' komt niet na '%s'. Er klonk: %s" % [wat, z, zei[maxi(0, i - 1)], zei.slice(maxi(0, i - 1), i + 14)])
		i = hier + 1

func _doe_iets(h: Hoofd, r: Regie, gril: float) -> void:
	_schrijf_op(r)
	super(h, r, gril)

func test_raa_eerst() -> void:
	oor = "goed"
	grillig = 0.0
	var h := await _begin(2)
	Oor.set_script(Eigenwijs)
	h.speel(6)
	zei.clear()
	for i in BEELDEN:
		await beelden()
		var r: Regie = h.regie
		if r == null or r.paneel == null or h._wisselt: continue
		if r._stap == "raam": break
		_doe_iets(h, r, 0.0)
	gelijk(h.regie.reis.klaar.slice(0, 8), ["raa", "boot_1", "doek", "noen", "boot_2", "koffer", "hut", "staart"], "eerst het bankje, dan de zusjes met hun koffer")
	_in_volgorde(["zie_je_die_bootjes", "wat_zit_eronder", "nabil_bankje_op_een_boot", "daar_wacht_er_nog_een", "noera_ik_ben_noera", "yara_onze_koffer", "nabil_baba_komt_vanavond", "yara_voor_onze_hut", "nabil_waar_is_die_hut", "noera_die_zoeken_we_nog", "hoor_je_dat_rana"],
		"wat de zusjes over het bankje zeggen, zeggen ze als ze aan wal staan")
	gelijk(zei.count("yara_voor_onze_hut"), 1, "en maar een keer")
	await _eind(h)

func test_door_de_poort_voor_ze_er_zijn() -> void:
	oor = "goed"
	grillig = 0.0
	var h := await _begin(2)
	h.speel(6)
	if await _tot_rust(h):
		var r: Regie = h.regie
		gelijk([r._stap, r._wacht["wat"]], ["koffer", "bootje:noen"], "Yara vraagt of jij de koffer draagt")
		zei.clear()
		r.wereld._tik_uitgang("heuvel")
		for i in 60:
			await beelden()
			_schrijf_op(r)
		gelijk([zei, r.reis.plek], [["eerst_de_zusjes"], "kade"], "de poort is nog niet aan de beurt")
	await _eind(h)

## Het raam en de tak mogen in elke volgorde. Dan komt de toeter, en Stip vraagt steeds om wat er nog is.
func test_de_tak_voor_het_raam() -> void:
	for eerst: String in ["tak", "raam"]:
		oor = "goed"
		var h := await _begin(2)
		Staat.begin_van(6)
		Staat.gegevens["gebleven"] = {"hoofdstuk": 6, "tot": "rana", "af": VOOR_HET_RAAM, "plek": "heuvel", "tas": ["kwast", "briefje", "koffer"], "thuis": Staat.BEGIN[6]["thuis"], "dicht": {"tuin": ["dicht_eerst_het_bord"]},
			"dieren": {"noera": {"plek": "heuvel", "staplek": "noera_muur"}, "yara": {"plek": "heuvel", "staplek": "yara_muur"}, "rana": {"plek": "heuvel", "staplek": "rana_muur"}}}
		h.speel(6)
		await _tot_rust(h)
		var r: Regie = h.regie
		gelijk(r._wacht["wat"], "kasraam", "Stip vraagt eerst om het raam")
		zei.clear()
		var ding := "kasraam" if eerst == "raam" else "tak"
		r.wereld.tik(r.wereld.vlakken()["ding:" + ding].get_center())
		for i in 3000:
			await beelden()
			_schrijf_op(r)
			if r._wacht["soort"] == "schrijf" and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
			if r.is_af(eerst) and r.wachten.wacht_nu and r._spreekt == "": break
		gelijk(Staat.gegevens["thuis"].slice(-1), ["waaw" if eerst == "tak" else "taa"], eerst + " eerst")
		if eerst == "tak":
			gelijk(zei[0], "iemand_in_die_bes", "Stip zegt alsnog wat er in die bes zit")
			gelijk([zei[-1], r._wacht["wat"], r.wereld.ding("tak")["naam"]], ["veeg_het_raam", "kasraam", "tak#zonder"], "en dan vraagt ze om het raam")
		else: gelijk([zei[-1], r._wacht["wat"], r.wereld.ding("tak")["naam"].begins_with("tak#wiebel")], ["iemand_in_die_bes", "tak", true], "dan wiebelt de bes, en vraagt ze daarnaar")
		waar(not r.is_af("toeter") and r.toeter_in_beeld() == null, "de toeter komt pas als ze allebei thuis zijn")
		await _eind(h)

## Terug naar de kade mag, zo vaak als het kind wil: Nabil zit er met het bankje, en alle bootjes liggen er. Op de heuvel staat iedereen er daarna nog.
func test_heen_en_weer() -> void:
	oor = "goed"
	grillig = 0.0
	var h := await _begin(2)
	h.speel(6)
	for i in BEELDEN:
		await beelden()
		var r_: Regie = h.regie
		if r_ == null or r_.paneel == null or h._wisselt: continue
		if r_._stap == "raam" and r_.wachten.wacht_nu: break
		_doe_iets(h, r_, 0.0)
	await _tot_rust(h)
	var r: Regie = h.regie
	for keer in 2:
		await r.reis.ga("kade")
		await _tot_rust(h)
		gelijk(r.wereld.dieren().keys().filter(func(w: String) -> bool: return not w in ["speler", "maatje"]), ["nabil"], "op de kade zit alleen Nabil nog")
		gelijk(r.wereld.ding("bankje")["naam"], "bankje", "met het bankje naast hem")
		waar(r.bootjes.size() == 4 and r.bootjes.all(func(b: Bootje) -> bool: return b.lading == "leeg" and not b.doek and b.position.y > 115.0), "vier lege bootjes aan de kade")
		await r.reis.ga("heuvel")
		await _tot_rust(h)
		var daar: Array = r.wereld.dieren().keys().filter(func(w: String) -> bool: return not w in ["speler", "maatje"])
		daar.sort()
		gelijk([daar, r._wacht["wat"], r.wereld.ding("kasraam")["naam"].begins_with("kasraam#schaduw")], [["noera", "rana", "yara"], "kasraam", true], "en op de heuvel wachten de zusjes, en beweegt er iemand achter het raam")
	await _eind(h)
