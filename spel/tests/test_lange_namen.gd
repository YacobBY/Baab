# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
## Van twee letters die in het Nederlands hetzelfde heten krijgt de dikke er _dik achter: taa en taa_dik, haa en haa_dik, dhaa_dik. Ze komen pas in verhaal 6 en 7, maar hun opnames zijn er al.
## In een opname (naam_taa_dik) en in de streken (taa_dik_los) zitten dan twee streepjes, en de naam moet heel blijven.

const LANG: Array[String] = ["taa_dik", "haa_dik", "dhaa_dik", "saad", "daad", "ajn", "sjien", "baa"]

func test_over_welke_letter_gaat_een_opname() -> void:
	for l in LANG:
		waar(Zinnen.is_er("ar/naam_" + l), "van %s is er een opname" % l)
		gelijk([Woorden.wie("naam_" + l), Woorden.wie("ar/naam_" + l), Woorden.wie("klank_" + l)], [l, l, l], l)

## Wat er in de ballon staat terwijl een opname klinkt. Een dikke letter schrijf je in een hokje net als zijn dunne broer, maar het is een andere opname (stuk_sa_dik).
func test_zo_zeg_je_het() -> void:
	for q: Array in [["naam_baa", "baa"], ["klank_baa", "b"], ["klank_alif", "aa"], ["stuk_ba", "ba"], ["stuk_sa_dik", "sa"], ["woord_ranaa", "ranaa"]]: gelijk(Woorden.zo_zeg_je(q[0]), q[1], q[0])
	for w: Dictionary in Woorden.bron()["woorden"].values(): for h: Dictionary in w["hokjes"]:
		var ls: Array = w["letters"]
		var na: int = h["letters"][-1] + 1
		var kort: bool = na < ls.size() and ls[na]["wie"] == "jaa" and str(h["tekst"]).ends_with("ie") and ls[na]["vorm"] in ["midden", "eind", "begin"]      # thie-jaab, ha-dij-ja: Jaa zegt zelf iets, dus de i ervoor is kort. Zo klinkt hij ook, en onder het bord staat ie: "ij" lees je anders
		var tekst := str(h["tekst"]).trim_suffix("-")          # het streepje van het lidwoord (al-baaboe: "l-") hoor je niet
		gelijk(Woorden.zo_zeg_je(h["klank"]), tekst.trim_suffix("e") if kort else tekst, "%s: wat er klinkt staat ook in het hokje" % w["latijn"])

func test_letter_en_vorm() -> void:
	for l in LANG: for v: String in ["los", "begin", "midden", "eind"]:
		gelijk([Schrijver.letter(l + "_" + v), Schrijver.vorm(l + "_" + v)], [l, v], "%s_%s" % [l, v])
	gelijk([Schrijver.letter("streepje_boven"), Schrijver.vorm("streepje_boven")], ["streepje", "boven"], "het a-streepje")
	gelijk([Schrijver.letter(""), Schrijver.vorm("")], ["", ""], "en niets blijft niets")

## Twee letters die hetzelfde heten staan er allebei. De ballon laat zien hoe die ene heet, en alleen zijn eigen mond gaat; en het kind schrijft hem, en hij landt in het bord.
func test_twee_letters_met_bijna_dezelfde_naam() -> void:
	var letters: Dictionary = Woorden.bron()["letters"]
	letters["taa_dik"] = {"ar": "ط", "naam": "TAA", "hokje": "TT", "puntjes": 0, "waar": ""}
	Schrijver.bron()["taa_dik_los"] = Schrijver.bron()["alif_los"]
	var h := await hoofd()
	var r := await RoepPlek.begin(h, false)
	for q: Array in [["taa_dik", "TAA", "TT"], ["taa", letters["taa"]["naam"], letters["taa"]["hokje"]]]:
		for ander: String in ["taa", "taa_dik"]:
			r.weg_met_figuur()
			r.figuur = LetterFiguur.maak(ander, 40.0)
			r.wereld.toneel().add_child(r.figuur)
			var zag := []
			var kijk := func(id: String) -> void: zag.append([id, r.paneel.tekst(), r.figuur.praat])
			Geluid.stem_klaar.connect(kijk)
			await r.klank("naam_" + q[0])
			await r.klank("klank_" + q[0])
			Geluid.stem_klaar.disconnect(kijk)
			gelijk(zag, [["ar/naam_" + q[0], q[1], ander == q[0]], ["ar/klank_" + q[0], q[2], ander == q[0]]], "%s praat, en %s staat er" % [q[0], ander])
	r.weg_met_figuur()
	var uit := [{}]
	var schrijf := func() -> void: uit[0] = await r.schrijf("taa_dik", "los", "gleuf")
	schrijf.call()
	for i in 300:
		await beelden()
		if not uit[0].is_empty(): break
		if r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
	gelijk([uit[0].get("letter"), uit[0].get("vorm"), Staat.gegevens["geschreven"].keys()], ["taa_dik", "los", ["taa_dik"]], "het kind schreef hem, en zo wordt het onthouden")
	h.stop_verhaal()
	await beelden(3)
	ruim_op()
	letters.erase("taa_dik")
	Schrijver.bron().erase("taa_dik_los")
	Schrijver._boek.erase("taa_dik_los")
