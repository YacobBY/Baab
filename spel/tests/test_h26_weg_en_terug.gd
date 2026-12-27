# SPDX-License-Identifier: GPL-3.0-or-later
extends H26Echt
## Het kind gaat midden in hoofdstukje 26 weg, en het spel gaat dicht. Later komt het terug met alles zoals het was, en iemand zegt waar het verhaal was.

## Het spel gaat dicht en weer open: alles wat niet in het bestand staat is weg.
func _dicht_en_open() -> void:
	h.stop_verhaal()
	Staat.gegevens["hoofdstuk"] = 26                         # verhaal 1 tot en met 5 zijn uit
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

## Speelt door tot `stap` op `soort` wacht, en gaat dan weg. Daarna: [welke stap het is, wat er het eerst gezegd wordt, wat er goud is op het bord van de poort, wie er is].
func _weg_bij(stap: String, soort: String, daarna: Array) -> void:
	var wat := "weg bij %s %s" % [stap, soort]
	if not await _tot(stap, soort): return
	await _s(0.4)
	await _dicht_en_open()
	var r: Regie = h.regie
	await _wacht(func() -> bool: return not zinnen.is_empty(), wat + ": er wordt iets gezegd")
	var o: Opschrift = r._opschriften["poort"]
	gelijk([r._stap, zinnen[0] if not zinnen.is_empty() else "", range(3).filter(func(i: int) -> bool: return o.is_wakker(i)),
		r.wereld.dieren().keys().filter(func(w: String) -> bool: return not w in ["speler", "maatje"])], daarna, wat)

func test_tot_de_poort() -> void:
	_met_microfoon("goed")
	await _in(26)
	await _weg_bij("wakker", "roep", ["wakker", "eerst_het_bord_twee_ken_je_al", [], ["baba"]])
	await _weg_bij("haak", "tik", ["haak", "hij_glimt_al_een_beetje", [0, 2], ["baba"]])
	gelijk(h.regie.wereld.ding("haak")["naam"], "haak#glimt", "en de haak glimt")
	await _weg_bij("adem", "roep", ["adem", "adem_maar_op_de_haak", [0, 2], ["baba"]])
	gelijk([h.regie.wereld.dier("baba").houding, h.regie.reis.dieren["baba"]["staplek"]], ["zit", "baba"], "Baba zit weer op zijn krukje")
	await _weg_bij("haa", "schrijf", ["haa", "een_streep_en_een_ronde_bocht", [0, 2], ["baba"]])
	waar(not Staat.is_thuis("haa_dik"), "de diepe Haa is nog niet thuis")
	await _weg_bij("schelpen", "tik", ["schelpen", "schelpen_er_zit_een_klank_in", [0, 2], ["baba"]])
	waar(Staat.is_thuis("haa_dik"), "en nu wel")
	await _eind()

func test_vanaf_de_poort() -> void:
	_met_microfoon("goed")
	await _met(TOT_DE_POORT)
	await _weg_bij("palm", "roep", ["palm", "nabil_ik_breng_eten", [0, 1, 2], ["nabil"]])
	await _weg_bij("honing", "tik", ["honing", "hier_zit_honing_in", [0, 1, 2], ["nabil"]])
	await _weg_bij("zeil", "schrijf", ["zeil", "fluister:nahnoe:boot", [0, 1, 2], ["nabil", "rana"]])
	gelijk(["zeepoort", "boot", "honingpot"].map(func(d: String) -> String: return h.regie.wereld.ding(d)["naam"]), ["zeepoort#leeg", "boot#zeil", "honingpot#licht"], "het zeil hangt er")
	await _tot("klaar")
	await _eind()
