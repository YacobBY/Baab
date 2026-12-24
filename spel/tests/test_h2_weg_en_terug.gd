# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Het kind gaat midden in een stuk weg, naar het beginscherm, en komt later terug; het spel is intussen ook dicht geweest. Dan staat alles er zoals het was, en begint dat stuk opnieuw.

## Naar het beginscherm, het spel gaat dicht en weer open, en terug door de deur.
func _weg_en_terug() -> Regie:
	h.stop_verhaal()
	h.ga("titel")
	await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "het beginscherm")
	Staat.bewaar()
	Staat.gegevens = Staat.LEEG.duplicate(true)
	Staat.laad()
	h.speel(2)
	await _wacht(func() -> bool: return h.regie.paneel != null and not h._wisselt, "terug in het verhaal")
	return h.regie

func _bij_het_begin(stuk: String, erbij: Array = []) -> void:
	if stuk == "roep_1": await _in(2)
	else: await _in(2, H2Kind.stand(stuk, erbij))
	Staat.bewaart = true

func _klaar() -> void:
	Staat.bewaart = false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Staat.BESTAND))
	await _eind()

const H2 := preload("res://verhaal/hoofdstuk2.gd")
func _wie_is_wakker() -> Array: return Staat.gegevens.get("wakker", {}).get("plein", {}).keys()

## [stuk, wat er dan net gebeurt, wat er daarna weer als eerste klinkt, in de tas]
func test_midden_in_elk_stuk() -> void:
	_met_microfoon("goed")
	for q: Array in [
			["nabil", func(r: Regie) -> bool: return r.bord != null and r._bord_praat, "", []],
			["raam", func(r: Regie) -> bool: return r._spreekt == "baba_kan_er_niet_uit", "zie_je_dat_raam", []],
			["nest", func(r: Regie) -> bool: return r.vlak != null and r.vlak._romp, "wie_heeft_er_een_boven", []],
			["wek", func(r: Regie) -> bool: return r.roep._groot == "alif", "overal_slapen_letters", []],
			["muur", func(r: Regie) -> bool: return r.vlak != null and r.vlak.stand()["fase"] == "schrijft", "noen_schrijf_je_groot", []],
			["deur", func(r: Regie) -> bool: return r.vlak != null and r.vlak._romp, "hier_hoort_baa", []],
			["pet", func(r: Regie) -> bool: return r._spreekt == "groet:nabil:sjoekran", "nabil_waar_is_mijn_pet", ["pet", "bananen"]],
			["baba", func(r: Regie) -> bool: return r._spreekt == "baba_mijn_leerling", "wie_staat_daar", []],
			["kwast", func(r: Regie) -> bool: return r._stap == "kwast" and r.wachten.wacht_nu, "baba_jouw_kwast", []],
			["verf", func(r: Regie) -> bool: return r._spreekt == "groet:rana@weg:anaa_hoenaa", "baba_en_verf", []]]:
		await _bij_het_begin(q[0], q[3])
		var was := [false]
		if await _tot(q[0], "", func(_r: Regie) -> void: pass):
			var tot := Time.get_ticks_msec() + GENOEG
			var straks := 0.0
			while not q[1].call(h.regie) and Time.get_ticks_msec() < tot:
				var s: Dictionary = h.regie.stand()
				if s["wacht"]["soort"] == "schrijf" and h.regie.vlak != null: _schrijf(h.regie.vlak)
				elif s["wacht"]["soort"] == "tik" and tijd > straks:
					straks = tijd + 3.0
					_tik_op(str(s["wacht"]["wat"]))
				await _beeld()
			was[0] = q[1].call(h.regie)
		waar(was[0], "%s: het kind was er middenin" % q[0])
		var wakker := _wie_is_wakker()
		zinnen.clear()
		var r := await _weg_en_terug()
		var stand := H2Kind.stand(q[0], q[3])
		gelijk([r.reis.plek, Staat.tas, Staat.gegevens["thuis"]], [stand["plek"], stand["tas"], stand["thuis"]], "%s: dezelfde plek, dezelfde tas en dezelfde speldjes" % q[0])
		gelijk(r.reis.klaar, stand["af"], "%s: en wat er af was" % q[0])
		gelijk(_wie_is_wakker(), wakker, "%s: wie er wakker was is dat nog" % q[0])
		var n: Node2D = r.wereld.dier("nabil")
		if q[0] in ["baba", "kwast", "verf"]: waar(n == null, "Nabil is al weg")
		else: gelijk([n.plaat, n.voxel], ["nabil@kaal", r.wereld.staplek(stand["dieren"]["nabil"]["staplek"])], "%s: Nabil staat waar hij stond, zonder pet" % q[0])
		var raam := H2Kind.STUKKEN.find(q[0]) > H2Kind.STUKKEN.find("raam")
		if q[0] in ["kwast", "verf"]: gelijk([r.wereld.dier("baba").voxel, str(r.wereld.ding("deur")["naam"])], [r.wereld.staplek("baba_deur"), "deur#open"], "%s: Baba staat voor zijn open deur" % q[0])
		else: gelijk(is_instance_valid(r.wereld.toneel().get_children().filter(func(k: Node) -> bool: return k is Kijkgat.Stuk).pop_back()), raam and q[0] != "baba", "%s: Baba hangt uit zijn raam, of nog niet, of hij staat al achter de deur" % q[0])
		gelijk(r.wereld.toneel().get_children().filter(func(k: Node) -> bool: return k is H2.Voorgehouden).size(), int(q[0] == "kwast"), "%s: de kwast houdt hij alleen voor als het kind hem mag pakken" % q[0])
		if q[2] != "" and await _wacht(func() -> bool: return not zinnen.is_empty(), "%s: er wordt weer gepraat" % q[0]): gelijk(zinnen[0], q[2], "%s: dit klinkt het eerst" % q[0])
		await _klaar()
