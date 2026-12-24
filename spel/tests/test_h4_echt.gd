# SPDX-License-Identifier: GPL-3.0-or-later
extends Hoofdstuk4Echt
## Het hele hoofdstukje in echte tijd, met een vinger op het glas. Alles wat er in docs/VERHAAL.md gezegd wordt klinkt, en in die volgorde.

const KIJKT := 25.0                    ## s: langer kijkt het kind nooit alleen maar. Aan het eind was dat 43 tellen, met zestien zinnen: nu doet het zelf het luik open, en drinkt het mee

func test_van_begin_tot_eind() -> void:
	_met_microfoon("goed")
	await _in(4)
	var meest := [0]
	var k := Kijkt.new()
	if await _tot("klaar", "", func(r: Regie) -> void:
			k.van(r, tijd)
			meest[0] = maxi(meest[0], r.wereld.dieren().keys().filter(func(id: String) -> bool: return not id in ["speler", "maatje"]).size())):
		print("het duurt %.0f tellen; het kind kijkt hoogstens %.1f tellen achter elkaar, tot in %s" % [h.regie._gespeeld, k.langst, k.waar])
		waar(k.langst < KIJKT, "het kind kan steeds gauw weer iets doen: %.1f tellen niet, tot in %s" % [k.langst, k.waar])
		var hoort := _uit_het_verhaal()
		gelijk(hoort.size(), 44, "zoveel zinnen staan er in VERHAAL.md")
		var i := 0
		for z in zinnen: if i < hoort.size() and z == hoort[i]: i += 1
		if i < hoort.size(): fout("«%s» klinkt niet, of niet op zijn plaats. Dit klonk: %s" % [Zinnen.tekst(hoort[i]), zinnen])
		gelijk(meest[0], 2, "hoogstens twee dieren naast jou en Stip")
		var r: Regie = h.regie
		gelijk([r.wereld.avond, Geluid._plek_laag], [true, "nacht"], "het is nacht")
		gelijk(Staat.gegevens["klaar"], [4], "en hoofdstukje 4 is uit")
		if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/verder") != null, "de knoppen aan het eind"):
			_tik_midden(r._boven.get_node("slot/nogeens"))
			var vorige := r.get_instance_id()                # niet r zelf: die is op een drukke computer al weg voor het verhaal weer begint
			await _wacht(func() -> bool: return h.regie != null and h.regie.get_instance_id() != vorige and h.regie.paneel != null and not h._wisselt, "nog eens")
			gelijk([h.regie.stappen, h.regie.wereld.avond, h.regie.bootjes.size()], [["hallo"], false, 2], "dan is het weer middag, en wachten de bootjes op zee")
	await _eind()

## Alle zinnen uit "Stap voor stap" van hoofdstukje 4, in volgorde, als id.
func _uit_het_verhaal() -> Array:
	var tekst := FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../docs/VERHAAL.md"))
	var stuk := tekst.get_slice("\n## Hoofdstukje 4", 1).get_slice("\n## ", 0).get_slice("### Stap voor stap", 1).get_slice("\n### ", 0)
	var id := {}
	for z: String in Zinnen.alle(): if int(Zinnen.van(z).get("vanaf", 1)) <= 4: id[Zinnen.tekst(z)] = z
	var uit := []
	for q: String in stuk.split("«").slice(1):
		var zin := q.get_slice("»", 0)
		if id.has(zin): uit.append(id[zin])
		else: fout("«%s» staat in VERHAAL.md en niet in zinnen.json" % zin)
	return uit
