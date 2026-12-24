# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
## Een kind speelde al, met een vorige uitgave, en krijgt deze. De bestanden in tests/oud/ zijn echt: de uitgaven van 23 en 24 december 2026, met alleen hoofdstukje 1, schreven ze zo.
## Alles is er nog, de deur gaat naar waar het kind was, en daarna gaat het door naar hoofdstukje 2.

const OUD := "res://tests/oud/%s.json"

## Hetzelfde, in welke volgorde het er ook staat.
func _zelfde(kreeg: Variant, verwacht: Variant, wat: String) -> void: gelijk(JSON.stringify(kreeg), JSON.stringify(verwacht), wat)

func _open(tekst: String) -> void:
	var f := FileAccess.open(Staat.BESTAND, FileAccess.WRITE)
	f.store_string(tekst)
	f.close()
	Staat.gegevens = Staat.LEEG.duplicate(true)
	Staat.laad()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Staat.BESTAND))

func _door_de_deur(h: Hoofd) -> Regie:
	h.scherm._op_deur()
	return await _begint(h)

func _begint(h: Hoofd) -> Regie:
	for i in 300: if h.regie == null or h.regie.paneel == null or h._wisselt: await beelden()
	return h.regie

func test_verder_in_de_nieuwe_uitgave() -> void:
	for q: Array in [                                        # het bestand, waar de deur heen gaat, en waar het verhaal daar begint
			["net_binnen", 1, "film_nacht"], ["in_de_film", 1, "film_nacht"], ["voor_baa", 1, "opening"], ["baa_af", 1, "paal"], ["baa_af_met_pet", 1, "paal"], ["alif_af", 1, "bord"], ["midden_in_het_bord", 1, "bord"],
			["nog_eens_halverwege", 1, "paal"], ["opnieuw_begonnen", 1, "film_nacht"], ["uit_met_pet", 2, "roep_1"], ["uit_zonder_pet", 2, "roep_1"]]:
		var h := await hoofd()
		var tekst := FileAccess.get_file_as_string(OUD % q[0])
		var was: Dictionary = JSON.parse_string(tekst)
		_open(tekst)
		was.merge({"hoofdstuk": int(was["hoofdstuk"]), "klaar": was["klaar"].map(func(n: float) -> int: return int(n))}, true)
		if not was["gebleven"].is_empty(): was["gebleven"].merge({"tas": was["tas"], "thuis": was["thuis"]})      # dat staat er nu bij: anders neemt het straks de letters van een ander hoofdstukje mee
		for k: String in was: _zelfde(Staat.gegevens[k], was[k], "%s: %s is er nog" % [q[0], k])
		await h.ga("titel")
		gelijk(h.scherm.get_node_or_null("raam1") != null, not was["klaar"].is_empty(), "%s: raampjes" % q[0])
		var r := await _door_de_deur(h)
		for i in 100: if r.stappen.is_empty(): await beelden()
		gelijk([r.nummer, r.stappen[0]], q.slice(1), "%s: hier gaat het verder" % q[0])
		if r.nummer == 1:                                    # speelt het uit, en gaat dan door
			await _speel(h)
			h.scherm._kies("verder")
			r = await _begint(h)
			gelijk(r.nummer, 2, "%s: en dan hoofdstukje 2" % q[0])
		gelijk([Staat.gegevens["thuis"], Staat.tas], [["baa", "alif"], ["verf", "thee"] + (["pet"] if "pet" in was["tas"] else [])], "%s: met de letters, en wat er in de tas zat" % q[0])
		_zelfde(Staat.gegevens["instellingen"], was["instellingen"], "%s: de instellingen zijn er nog" % q[0])
		gelijk([Staat.gegevens["klaar"], Staat.gegevens["hoofdstuk"]], [[1], 2], "%s: hoofdstukje 1 is uit" % q[0])
		h.stop_verhaal()
		await beelden(3)
		ruim_op()

const HALF := '{"gebleven":{"hoofdstuk":3,"tot":"ketel","af":["binnen","wand"],"plek":"werkplaats","tas":["thee","ketel"],"thuis":["baa","alif","noen","raa"],"dieren":{"baba":{"plek":"werkplaats","staplek":"baba"}},"beelden":{"werkplaats/ketel":[""],"werkplaats/mand":["mand#0",false]},"dicht":{"dak":["baba_eerst_thee"]},"boten":{"kade/noen":{"nr":0,"lading":"leeg"}}},"bewaard":{"1":{"hoofdstuk":1,"tot":"baa","s":12.5}},"geschreven":{"baa":{"gleuf":2,"pijlen":1,"hoofd":0}},"gelezen":{"baa":2},"geteld":{"keer_1":1},"hoofdstuk":3,"instellingen":{"ondertitel":"regel","achtergrond":false},"klaar":[1,2],"laatst":1798120434,"tas":["thee","ketel"],"thuis":["baa","alif","noen","raa"],"versie":1,"vlaggen":{"kent_stip":true},"wakker":{"plein":{"baa":2}},"eigen_borden":{"nabil":{"woord":"naab","kleur":"rood","letters":[]}}}'

## Een bestand dat half geschreven is, leeg, of van iets heel anders: dan begint het spel vooraan. Is er een stuk van raar, dan is alleen dat stuk weg. Zo ook met iets van een latere
## uitgave: wat hij niet kent laat hij staan.
func test_een_kapot_bestand() -> void:
	_open(HALF)
	var heel := Staat.gegevens.duplicate(true)
	gelijk([heel["gebleven"]["tot"], heel["bewaard"]["1"]["tot"], heel["klaar"], heel["wakker"]["plein"].keys(), heel["eigen_borden"].keys()], ["ketel", "baa", [1, 2], ["baa"], ["nabil"]], "een heel bestand is er helemaal")
	for tekst: String in ["", "  \n", "{", "null", "[]", "5", "\"hoi\"", HALF.left(HALF.length() / 2), HALF.left(HALF.length() - 1), HALF + "ue}}"]:
		_open(tekst)
		_zelfde(Staat.gegevens, Staat.LEEG, "'%s...' begint vooraan" % tekst.left(20))
	for k: String in Staat.HOORT:
		for raar: Variant in [null, [null], {"x": null}, "x", 5, true]:
			if Staat._past(raar, Staat.HOORT[k]): continue
			var d: Dictionary = JSON.parse_string(HALF)
			d[k] = raar
			_open(JSON.stringify(d))
			for ander: String in heel: _zelfde(Staat.gegevens.get(ander), heel[ander] if ander != k else Staat.LEEG.get(k), "%s is %s: %s" % [k, raar, ander])
	for q: Array in [["af", {}], ["plek", null], ["tas", [5]], ["thuis", {}], ["dieren", {"baba": null}], ["beelden", {"werkplaats/ketel": []}], ["dicht", {"dak": "x"}], ["boten", {"kade/noen": 3}], ["tot", 7]]:
		var d: Dictionary = JSON.parse_string(HALF)
		d["gebleven"][q[0]] = q[1]
		_open(JSON.stringify(d))
		gelijk([Staat.gegevens["gebleven"], Staat.gegevens["thuis"]], [{}, heel["thuis"]], "waar het kind was klopt niet (%s): dan begint dat hoofdstukje opnieuw, en de rest is er nog" % q[0])
	_open(HALF.replace('"versie":1', '"versie":7,"iets_nieuws":{"x":[1]}').replace('"klaar":[1,2]', '"klaar":%s' % [range(1, 98)]).replace('"hoofdstuk":3,"instell', '"hoofdstuk":99,"instell').replace('"hoofdstuk":3,"tot"', '"hoofdstuk":98,"tot"'))
	gelijk([Staat.gegevens["iets_nieuws"], Hoofd.is_er(Hoofd.achter_de_deur())], [{"x": [1.0]}, true], "van een latere uitgave: wat hier niet is blijft staan, en de deur gaat naar iets wat er wel is")
	Staat.begin_opnieuw()
