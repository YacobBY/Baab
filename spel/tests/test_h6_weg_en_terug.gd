# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Het kind gaat midden in hoofdstukje 6 weg, en het spel gaat dicht. Later komt het terug op de goede plek, met alles zoals het was, en iemand zegt waar het verhaal was.

const VIER := ["baa", "alif", "noen", "raa"]
const DRIE := {"noera": {"plek": "heuvel", "staplek": "noera_muur"}, "yara": {"plek": "heuvel", "staplek": "yara_muur"}, "rana": {"plek": "heuvel", "staplek": "rana_muur"}, "nabil": {"plek": "kade", "staplek": "nabil_kruk", "plaat": "nabil@kruk"}}
const TOT := ["boot_1", "noen", "raa", "koffer", "doek", "boot_2", "hut", "staart", "karretje", "rana"]

func _tik_op(wat: String) -> void:
	if not wat.begins_with("bootje:"): return super(wat)
	if h.regie.vlakken().has(wat): _tik(h.regie.wereld.get_global_transform() * h.regie.vlakken()[wat].get_center())

## Het spel gaat dicht en weer open: alles wat niet in het bestand staat is weg.
func _dicht_en_open() -> void:
	h.stop_verhaal()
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

## Speelt door tot `stap` op `soort` wacht, en gaat dan weg. Daarna: [welke stap het is, waar, wat er in de tas zit, en wat er het eerst gezegd wordt].
func _weg_bij(stap: String, soort: String, daarna: Array) -> void:
	var wat := "weg bij %s %s" % [stap, soort]
	if not await _tot(stap, soort): return
	await _s(0.4)
	await _dicht_en_open()
	var r: Regie = h.regie
	await _wacht(func() -> bool: return not zinnen.is_empty(), wat + ": er wordt iets gezegd")
	gelijk([r._stap, r.reis.plek, Staat.tas, zinnen[0] if not zinnen.is_empty() else ""], daarna, wat)
	for id: String in ["speler", "maatje"]: waar(r.wereld.dier(id) != null and r.wereld.dier(id).houding != "slaapt", "%s: %s is er, en is wakker" % [wat, id])

func _boten() -> Array: return h.regie.bootjes.map(func(b: Bootje) -> Array: return [b.letter, b.lading])

func test_op_de_kade() -> void:
	_met_microfoon("goed")
	await _in(6)
	await _weg_bij("koffer", "tik", ["koffer", "kade", ["kwast", "briefje"], "yara_onze_koffer"])
	gelijk(_boten(), [["alif", "leeg"], ["baa", "leeg"], ["raa", "doek"], ["noen", "koffer"]], "de koffer ligt nog aan dek, en er ligt een doek over wat er bij Raa is")
	waar(h.regie.wereld.dier("noera") != null and h.regie.wereld.dier("yara") != null, "en de zusjes staan aan wal")
	await _weg_bij("boot_2", "", ["boot_2", "kade", ["kwast", "briefje", "koffer"], "daar_wacht_er_nog_een"])
	gelijk(_boten()[3], ["noen", "leeg"], "de koffer is van boord")
	await _weg_bij("doek", "tik", ["doek", "kade", ["kwast", "briefje", "koffer"], "wat_zit_eronder"])
	gelijk([_boten()[2], h.regie.bootjes[2].position.y > 115.0], [["raa", "doek"], true], "het bootje ligt aan de kade, met het doek er nog over")
	await _weg_bij("hut", "", ["hut", "kade", ["kwast", "briefje", "koffer"], "yara_voor_onze_hut"])
	gelijk(h.regie.wereld.ding("bankje")["naam"], "bankje", "het bankje staat bij Nabil")
	await _weg_bij("staart", "tik", ["staart", "kade", ["kwast", "briefje", "koffer"], "hint_bij_de_poort"])
	waar(h.regie.wereld.dier("noera") == null, "de zusjes zijn al door de poort")
	await _weg_bij("karretje", "tik", ["karretje", "heuvel", ["kwast", "briefje", "koffer"], "wie_staat_daar"])
	gelijk(h.regie.reis.dieren["rana"]["staplek"], "rana_karretje", "en Rana zit nog achter het karretje")
	await _eind()

func test_op_de_heuvel() -> void:
	_met_microfoon("goed")
	await _in(6, {"af": TOT, "plek": "heuvel", "tas": ["kwast", "briefje", "koffer"], "thuis": VIER, "dieren": DRIE, "dicht": {"tuin": ["dicht_eerst_het_bord"]}, "beelden": {"heuvel/kasraam": ["kasraam#schaduw", true]}})
	await _weg_bij("raam", "tik", ["raam", "heuvel", ["kwast", "briefje", "koffer"], "veeg_het_raam"])
	await _weg_bij("raam", "schrijf", ["raam", "heuvel", ["kwast", "briefje", "koffer"], "veeg_het_raam"])
	waar(not Staat.is_thuis("taa"), "Taa is nog niet thuis: het stuk begint opnieuw")
	await _weg_bij("tak", "tik", ["tak", "heuvel", ["kwast", "briefje", "koffer"], "iemand_in_die_bes"])
	waar(Staat.is_thuis("taa") and str(h.regie.wereld.ding("tak")["naam"]).begins_with("tak#wiebel"), "Taa is thuis, en de bes wiebelt")
	await _weg_bij("toeter", "schrijf", ["toeter", "heuvel", ["kwast", "briefje", "koffer"], "rana_alleen_maar_pfff"])
	gelijk([h.regie.wereld.ding("tak")["naam"], Staat.is_thuis("waaw")], ["tak#zonder", true], "Waaw is thuis, en de bes is leeg")
	await _weg_bij("deur", "tik", ["deur", "heuvel", ["kwast", "briefje", "koffer"], "nu_de_deur"])
	gelijk([h.regie.wereld.ding("kleintje")["naam"], h.regie.grapjes.has("toeter")], ["kleintje#0", true], "het kleintje zit weer op de muur, en de toeter is van het kind")
	await _eind()

## Midden in het bord: wat er staat, staat er nog, en het gaat verder met de volgende letter. En bij de thee staat de deur open, met de tuinman erin.
func test_bij_het_bord_en_de_thee() -> void:
	_met_microfoon("goed")
	await _in(6, {"af": TOT + ["raam", "tak", "toeter", "deur"], "plek": "heuvel", "tas": ["kwast", "briefje", "koffer"], "thuis": VIER + ["taa", "waaw"], "dieren": DRIE, "dicht": {"tuin": []}, "beelden": {"heuvel/tak": ["tak#zonder"], "heuvel/kleintje": ["kleintje#0"]}})
	var r: Regie = h.regie
	if await _wacht(func() -> bool:
			if r._wacht["soort"] == "schrijf" and r._wacht["wat"] == "waaw" and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
			return r._wacht["wat"] == "taa", "Waaw staat erop"):
		await _dicht_en_open()
		r = h.regie
		if await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf", "schrijven"):
			gelijk([r._stap, r._wacht["wat"], r.bord.stand()["standen"].slice(0, 2), zinnen[0]], ["bord", "taa", ["goud", "goud"], "fluister:toet:tuindeur"], "Taa en Waaw staan er nog, en nu de laatste Taa")
	await _weg_bij("thee", "tik", ["thee", "heuvel", ["kwast", "briefje", "koffer"], "tuinman_bezoek"])
	r = h.regie
	gelijk([r.wereld.ding("tuindeur")["naam"], r.wereld.ding("tuindeurbord")["naam"], r.wereld.dier("tuinman").plaat, r.wereld._zoom.z > 1.0], ["tuindeur#open", "tuindeurbord#licht", "tuinman@thee", true], "de deur staat open, en de tuinman houdt je een glas voor, van dichtbij")
	_tik_op("dier:noera")                                    # het kind tikt eerst nog op een zusje: dan loopt je dier daarheen, en Stip ook
	await _s(3.0)
	if await _tot("rennen"):
		var jij: Vector2 = r.wereld.dier("speler").voet()
		var zij: Vector2 = r.wereld.dier("maatje").voet()
		waar(absf(jij.x - zij.x) > 40.0, "Stip staat naast je, en niet voor je neus: jij op %s, en zij op %s" % [jij, zij])
	await _tot("klaar")
	await _eind()
