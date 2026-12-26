# SPDX-License-Identifier: GPL-3.0-or-later
extends H9proef
## Het hele hoofdstukje in echte tijd, met een vinger op het glas. Alles wat er in docs/VERHAAL-2.md gezegd wordt klinkt, en in die volgorde.

const KIJKT := 19.5                    ## s: langer kijkt het kind nooit alleen maar. Daarom mag het op de pet tikken, Yara aanwijzen, en het pakje zelf openmaken. Het was 18: de rustige "a" op de toeter en de zin over Yasmin kwamen er samen bij, en nu is het 18,8
const STIL := 8.0                      ## s: langer zegt er nooit niemand iets

func test_van_begin_tot_eind() -> void:
	_met_microfoon("goed")
	var r := await _na("")
	Geluid.mist.clear()
	var meest := [[]]
	var stil := [0.0, 0.0, tijd, ""]   # nu, de langste, en waar
	var k := Kijkt.new()
	if await _tot("klaar", "", func(r_: Regie) -> void:
			k.van(r_, tijd)
			if _dieren(r_).size() > meest[0].size(): meest[0] = _dieren(r_)
			stil[0] = 0.0 if r_._spreekt != "" or r_._wacht["soort"] != "" or r_._bord_praat else stil[0] + minf(tijd - stil[2], 0.5)
			stil[2] = tijd
			if stil[0] > stil[1]:
				stil[1] = stil[0]
				stil[3] = r_._stap):
		print("het duurt %.0f tellen; de langste stilte is %.1f, bij %s; het kind kijkt hoogstens %.1f tellen achter elkaar, tot in %s" % [r._gespeeld, stil[1], stil[3], k.langst, k.waar])
		waar(k.langst < KIJKT, "het kind kan steeds gauw weer iets doen: %.1f tellen niet, tot in %s" % [k.langst, k.waar])
		waar(stil[1] < STIL, "er is altijd gauw weer iemand aan het woord: %.1f tellen niemand bij %s" % [stil[1], stil[3]])
		waar(r._gespeeld > 90.0 and r._gespeeld < 360.0, "hoogstens zes minuten: %.0f tellen" % r._gespeeld)
		var hoort := _uit_het_verhaal()
		gelijk(hoort.size(), 44, "zoveel zinnen staan er in VERHAAL-2.md")
		hoort.erase("kijk_naar_hun_lichtjes")              # dat zegt Stip terwijl het kind al mag schrijven: wie meteen begint hoort het niet
		var i := 0
		for z in zinnen: if i < hoort.size() and z == hoort[i]: i += 1
		if i < hoort.size(): fout("«%s» klinkt niet, of niet op zijn plaats. Dit klonk: %s" % [Zinnen.tekst(hoort[i]), zinnen])
		meest[0].sort()
		gelijk(meest[0], ["nabil", "noera", "yara"], "nooit meer dan Nabil en de zusjes naast jou en Stip")
		gelijk(Geluid.mist.filter(func(g: String) -> bool: return not g.begins_with("stem/ar/") and not g.begins_with("ar/")), [], "elk geluid is er (het Arabisch van verhaal 2 komt nog)")
		gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"]], [[9], {}], "uit")
		waar("jaa" in Staat.gegevens["thuis"] and Staat.tas == ["kwast", "briefje"], "Jaa is thuis, en het pakje is bezorgd: %s" % [Staat.tas])
		var ding := func(naam: String) -> String: return r.wereld.ding(naam)["naam"]
		gelijk(["wegwijzerbord", "brievenbusbord", "yarabord", "noerabord", "huisbord", "bankje", "cadeau"].map(ding), ["wegwijzerbord#licht", "brievenbusbord#licht", "yarabord#licht", "noerabord#licht", "huisbord#licht", "bankje", "cadeau#open"], "alle borden geven licht, en de lantaarn is uitgepakt")
		for b: String in ["wegwijzer", "brievenbus", "yara"]: waar(r._opschriften[b].standen.all(func(s: String) -> bool: return s == "goud"), "op %s is alles goud: %s" % [b, r._opschriften[b].standen])
		gelijk(Avondzon._hier(r.wereld).hoe, 1.0, "de zon raakt de zee")
		waar(await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/verder") != null, "de knoppen"), "en dan de knoppen")
	await _eind()

## Alle zinnen uit "Stap voor stap" van dit hoofdstukje (in VERHAAL-2.md is het nummer 4), in volgorde, als id.
func _uit_het_verhaal() -> Array:
	var tekst := FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../docs/VERHAAL-2.md"))
	var stuk := tekst.get_slice("\n## Hoofdstukje 4", 1).get_slice("\n## ", 0).get_slice("### Stap voor stap", 1).get_slice("\n### ", 0)
	var id := {}
	for z: String in Zinnen.alle(): if int(Zinnen.van(z).get("vanaf", 1)) <= 9: id[Zinnen.tekst(z)] = z
	var uit := []
	for q: String in stuk.split("«").slice(1):
		var zin := q.get_slice("»", 0)
		if id.has(zin): uit.append(id[zin])
		else: fout("«%s» staat in VERHAAL-2.md en niet in zinnen.json" % zin)
	return uit
