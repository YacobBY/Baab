# SPDX-License-Identifier: GPL-3.0-or-later
extends H28Echt
## Het kind gaat midden in hoofdstukje 28 weg, en het spel gaat dicht. Later komt het terug met alles zoals het was, en iemand zegt waar het verhaal was.

## Het spel gaat dicht en weer open: alles wat niet in het bestand staat is weg.
func _dicht_en_open() -> void:
	h.stop_verhaal()
	Staat.gegevens["hoofdstuk"] = 28
	Staat.bewaart = true
	Staat.bewaar()
	Staat.bewaart = false
	Staat.gegevens = Staat.LEEG.duplicate(true)
	Staat.laad()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Staat.BESTAND))
	Staat.gegevens["vlaggen"] = {"kent_stip": true, "weet_van_stip": true}
	await _s(1.0)
	zinnen.clear()
	h.speel(28)
	await _wacht(func() -> bool: return h.regie.paneel != null and not h._wisselt and h.regie._stap != "", "het spel gaat verder")

## Speelt door tot `stap` op `soort` wacht, en gaat dan weg. Daarna: [welke stap het is, wat er het eerst gezegd wordt, en waar het kind is].
func _weg_bij(stap: String, soort: String, daarna: Array) -> void:
	var wat := "weg bij %s %s" % [stap, soort]
	if not await _tot(stap, soort): return
	await _s(0.4)
	await _dicht_en_open()
	var r: Regie = h.regie
	await _wacht(func() -> bool: return not zinnen.is_empty() or r._wacht["soort"] != "", wat + ": het gaat verder")
	gelijk([r.wachten._hoofd.naam if r.wachten.wacht_nu and r.wachten._hoofd != null else r._stap, zinnen[0] if not zinnen.is_empty() else "", r.reis.plek], daarna, wat)
	var vest: bool = "touw" in r.reis.klaar
	for id: String in Reis.SPELERS: gelijk(r.wereld.dier(id).plaat.contains("zwemvest"), vest, "%s: %s heeft %s zwemvest aan" % [wat, id, "een" if vest else "geen"])

func test_op_de_steiger() -> void:
	_met_microfoon("goed")
	await _in(28)
	await _weg_bij("letters", "roep", ["letters", "wie_staat_erop", "steiger"])
	await _weg_bij("haa", "schrijf", ["haa", "wie_hoor_je_schrijf_hem", "steiger"])
	await _weg_bij("fataha", "roep", ["fataha", "die_letters_ken_je_allemaal", "steiger"])
	await _eind()

func test_op_zee() -> void:
	_met_microfoon("goed")
	await _in(28, H28Stand.van("bult"))
	await _weg_bij("oog", "schrijf", ["ajn", "hij_heet_ajn", "zee"])
	waar(not Staat.is_thuis("ajn"), "Ajn is nog niet thuis")
	await _weg_bij("woord", "schrijf", ["woord", "zijn_naam_is_ook_een_woord", "zee"])
	waar(Staat.is_thuis("ajn"), "en nu wel")
	await _weg_bij("met", "schrijf", ["met", "fluister:ma_a:touw", "zee"])
	await _weg_bij("sleep", "tik", ["sleep", "jij_mag_sturen", "zee"])
	var r: Regie = h.regie
	gelijk([r.wereld.dier("walvis").houding, str(r.wereld.ding("touw")["naam"]).rstrip("01")], ["trekt", "touw#strak"], "de walvis heeft het touw nog vast")
	await _tot("klaar")
	await _eind()
