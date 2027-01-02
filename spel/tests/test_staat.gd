# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
func test_letters() -> void:
	Staat.bewaart = false
	Staat.begin_opnieuw()
	gelijk(Staat.trede("baa"), 0, "nieuw")
	Staat.schreef("baa", "gleuf")
	gelijk(Staat.trede("baa"), 0, "alleen overgetrokken")
	Staat.schreef("baa", "pijlen")
	gelijk(Staat.trede("baa"), 1, "met pijlen")
	Staat.schreef("baa", "hoofd")
	gelijk(Staat.trede("baa"), 2, "uit het hoofd")
	Staat.thuis("baa")
	waar(Staat.is_thuis("baa"), "thuis")
	Staat.stel_in("ondertitel", "regel")
	Staat.begin_opnieuw()
	waar(not Staat.is_thuis("baa"), "opnieuw: niet meer thuis")
	gelijk(Staat.instelling("ondertitel"), "regel", "een instelling blijft")

## Wat er aan het begin van een hoofdstukje al is: ook voor wie er een oversloeg, of het nog eens speelt. Wat het kind kan schrijven blijft.
func test_het_begin_van_een_hoofdstukje() -> void:
	Staat.bewaart = false
	Staat.begin_opnieuw()
	Staat.schreef("raa", "hoofd")
	var hoort := {1: [[], []], 2: [["baa", "alif"], ["verf", "thee"]], 3: [["baa", "alif", "noen"], ["thee", "kwast"]], 4: [["baa", "alif", "noen", "raa"], ["kwast"]], 5: [["baa", "alif", "noen", "raa"], ["kwast"]]}
	for nr: int in [3, 1, 5, 2, 4]:
		Staat.begin_van(nr)
		gelijk([Staat.gegevens["thuis"], Staat.tas], hoort[nr], "hoofdstukje %d" % nr)
	gelijk(Staat.trede("raa"), 2, "schrijven verleer je niet")
	Staat.gegevens["tas"] = ["verf", "thee", "pet", "bananen"]
	Staat.begin_van(2)
	gelijk(Staat.tas, ["verf", "thee", "pet"], "wie de pet in hoofdstukje 1 vond heeft hem nog")
	Staat.gegevens["tas"] = ["thee", "bananen", "kwast"]
	Staat.begin_van(3)
	gelijk(Staat.tas, ["thee", "kwast", "bananen"], "en wie de bananen niet weggaf ook")
	Staat.gegevens["tas"].clear()
	gelijk(Staat.BEGIN[3]["tas"], ["thee", "kwast"], "de lijst zelf verandert niet mee")

## Wie een dag weg was krijgt bij elke letter de eerste keer een trede meer hulp, na een week twee. Daarna is het weer zoals het was. Een spel zonder datum, of van vandaag: niets.
func test_wie_later_terugkomt() -> void:
	Staat.bewaart = false
	var nu := int(Time.get_unix_time_from_system())
	var spel := {"hoofdstuk": 3.0, "klaar": [1.0, 2.0], "geschreven": {"baa": {"gleuf": 1.0, "hoofd": 1.0}, "noen": {"pijlen": 1.0}, "raa": {"gleuf": 1.0}}}
	for q: Array in [[0, [2, 1, 0]], [3600, [2, 1, 0]], [30 * 3600, [1, 0, 0]], [9 * 86400, [0, 0, 0]], [-1, [2, 1, 0]]]:
		var hier: Dictionary = spel.duplicate(true)
		if q[0] >= 0: hier["laatst"] = float(nu - q[0])
		Staat.neem(hier)
		gelijk(["baa", "noen", "raa"].map(Staat.trede), q[1], "%d uur weg" % (q[0] / 3600))
	Staat.neem(spel.merged({"laatst": float(nu - 9 * 86400)}))
	Staat.schreef("baa", "gleuf")
	gelijk(["baa", "noen"].map(Staat.trede), [2, 0], "wat het nu schreef is weer zoals het was, de rest nog niet")
	Staat.begin_opnieuw()
	Staat.gegevens["geschreven"] = {"baa": {"hoofd": 1.0}}
	gelijk(Staat.trede("baa"), 2, "wie opnieuw begint was niet weg")

func test_ruilen() -> void:
	Staat.begin_opnieuw()
	for d: String in ["thee", "ketel", "kwast"]: Staat.pak(d)
	Staat.ruil("ketel", "ketel_vol")
	gelijk(Staat.tas, ["thee", "ketel_vol", "kwast"], "op dezelfde plek")
	Staat.ruil("ketel", "ketel_vol")
	gelijk(Staat.tas, ["thee", "ketel_vol", "kwast"], "nog eens doet niets")

## Midden in het ene hoofdstukje, en dan een ander: van allebei blijft bewaard waar het kind was. De deur gaat naar waar het het laatst was.
func test_midden_in_twee_hoofdstukjes() -> void:
	Staat.begin_opnieuw()
	Staat.gegevens["hoofdstuk"] = 3
	gelijk(Staat.waar_verder(), 3, "nog nergens middenin: het eerste dat niet uit is")
	Staat.leg_vast({"hoofdstuk": 3, "tot": "ketel"})
	Staat.kies(1)
	gelijk(Staat.gegevens["gebleven"], {}, "hoofdstukje 1 begint vooraan")
	gelijk(Staat.waar_verder(), 3, "wie dan meteen weggaat komt in 3 terug")
	Staat.leg_vast({"hoofdstuk": 1, "tot": "baa"})
	gelijk(Staat.waar_verder(), 1, "nu is het midden in 1")
	Staat.kies(3)
	gelijk([Staat.gegevens["gebleven"]["tot"], Staat.gegevens["bewaard"].keys()], ["ketel", ["1"]], "3 is er nog, en 1 ligt klaar")
	Staat.uit(3)
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["hoofdstuk"], Staat.gegevens["gebleven"], Staat.gegevens["bewaard"].keys()], [[3], 4, {}, ["1"]], "3 is uit, en 1 is er nog")
	Staat.kies(1)
	gelijk(Staat.gegevens["gebleven"]["tot"], "baa", "verder in 1")
	Staat.uit(1)
	gelijk(Staat.gegevens["hoofdstuk"], 4, "wie 1 nog eens uitspeelt verliest niets")

## Een oud bewaarbestand, van voor er meer hoofdstukjes waren.
func test_een_oud_bestand() -> void:
	Staat.begin_opnieuw()
	var f := FileAccess.open(Staat.BESTAND, FileAccess.WRITE)
	f.store_string('{"versie": 1, "hoofdstuk": 2, "klaar": [1], "tas": ["pet", "verf", "thee"], "thuis": ["baa", "alif"], "gebleven": {"hoofdstuk": 1, "tot": "baa", "s": 61.5}, "vlaggen": {"kent_stip": true}}')
	f.close()
	Staat.laad()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Staat.BESTAND))
	gelijk([Staat.waar_verder(), Staat.gegevens["bewaard"], Staat.gegevens["klaar"]], [1, {}, [1]], "alles wat er was, en leeg wat er nog niet was")
	Staat.begin_van(2)
	gelijk(Staat.tas, ["verf", "thee", "pet"], "zijn pet gaat mee naar hoofdstukje 2")

## Bewaren, het spel dicht, en weer open. Een getal komt als 1.0 uit het bestand terug, en dan was het raampje van een hoofdstukje dat af is weer dicht.
func test_weer_open() -> void:
	Staat.begin_opnieuw()
	Staat.gegevens["klaar"] = [1]
	Staat.gegevens["hoofdstuk"] = 2
	Staat.schreef("baa", "pijlen")
	Staat.bewaart = true
	Staat.bewaar()
	Staat.bewaart = false
	Staat.gegevens = Staat.LEEG.duplicate(true)
	Staat.laad()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Staat.BESTAND))
	var was := Staat.gegevens
	var h := await hoofd()                                                 # die begint opnieuw: zet terug wat er geladen was
	Staat.gegevens = was
	await h.ga("titel")
	var open := range(1, 6).filter(func(nr: int) -> bool: return h.scherm.get_node("raam%d" % nr).nr in Staat.gegevens["klaar"])
	gelijk(open, [1], "het eerste raampje staat open")
	gelijk([Staat.gegevens["hoofdstuk"], Staat.trede("baa")], [2, 1], "en de rest is er ook nog")
	ruim_op()

## De browser was zijn opslag even kwijt, en zegt dat hij het weer doet (web/opslag.js). Dan schrijft het spel meteen alles nog eens: wat er intussen gebeurde staat er anders niet in.
func test_de_opslag_doet_het_weer() -> void:
	var pad := ProjectSettings.globalize_path(Staat.BESTAND)
	Staat.begin_opnieuw()
	Staat.pak("kwast")
	await beelden(2)                                                       # het gewone bewaren is geweest
	if FileAccess.file_exists(Staat.BESTAND): DirAccess.remove_absolute(pad)
	Staat.bewaart = true
	Brug.ontvang('{"soort": "bewaar"}')
	Staat.bewaart = false
	waar(FileAccess.file_exists(Staat.BESTAND), "er staat weer een bestand")
	gelijk(JSON.parse_string(FileAccess.get_file_as_string(Staat.BESTAND)).get("tas"), ["kwast"], "met alles erin")
	DirAccess.remove_absolute(pad)

## De proefspeler begint waar hij eerder was: wat hij bewaarde kwam door JSON, en daar is elk getal een kommagetal.
func test_verder_waar_de_proefspeler_was() -> void:
	Staat.begin_opnieuw()
	Staat.begin_van(6)
	Staat.uit(5)
	Staat.leg_vast({"hoofdstuk": 6, "tot": "bootjes", "af": ["bootjes"], "plek": "heuvel", "tas": ["kwast"], "thuis": ["baa"], "s": 12.5})
	var was: Dictionary = JSON.parse_string(JSON.stringify(Staat.gegevens))
	Staat.begin_opnieuw()
	Staat.neem(was)
	gelijk([Staat.gegevens["gebleven"]["tot"], Staat.waar_verder(), 5 in Staat.gegevens["klaar"], Staat.gegevens["hoofdstuk"]], ["bootjes", 6, true, 6], "alles is er weer")
	Staat.neem({"tas": 5, "klaar": [1.0]})
	gelijk([Staat.tas, Staat.gegevens["klaar"]], [[], [1]], "en wat er vreemd uitziet niet")
	Staat.begin_opnieuw()

## Verhaal 2: hoofdstukje 6 tot en met 10. Wat er al is staat in docs/VERHAAL-2.md, en welke klinkertekens het kind kent.
func test_het_tweede_verhaal() -> void:
	gelijk(range(1, 11).map(func(nr: int) -> int: return Staat.verhaal(nr)), [1, 1, 1, 1, 1, 2, 2, 2, 2, 2], "elk vijf hoofdstukjes")
	Staat.begin_opnieuw()
	var tekens: Array = []
	for nr in range(1, 11):
		Staat.begin_van(nr)
		tekens.append(Staat.tekens())
		waar(Staat.tas.size() <= 3, "%d: hoogstens drie spullen in de tas" % nr)
	gelijk(tekens, [[], [], [], ["streepje"], ["streepje"], ["streepje"], ["streepje", "krul"], ["streepje", "krul"], ["streepje", "krul"], ["streepje", "krul", "istreepje"]], "de tekens, per hoofdstukje")
	gelijk([Staat.gegevens["thuis"], Staat.tas], [["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa"], ["kwast", "briefje"]], "in 10 zijn er acht letters thuis")
	Staat.begin_van(6)
	Staat.schreef("krul", "gleuf")
	gelijk(Staat.tekens(), ["streepje", "krul"], "een teken dat het kind net schreef kent het")
	Staat.begin_van(4)
	gelijk(Staat.tekens(), ["streepje"], "maar in het eerste verhaal is er alleen het streepje")
	Staat.gegevens["planten"] = {"1": {"wie": "noen", "lijnen": ["1,2 3,4"]}}
	Staat.begin_van(8)
	waar(Staat.gegevens.has("planten"), "de planten blijven staan")
	Staat.begin_van(7)
	waar(not Staat.gegevens.has("planten"), "tot het kind ze opnieuw laat groeien")
	Staat.begin_opnieuw()
	_verhaal_3()
	_verhaal_4()
	_verhaal_5()
	_verhaal_6()
	_verhaal_7()
	for q: Array in [[{"1": {"wie": "noen", "lijnen": ["1,2 3,4"]}, "los": {"wie": "taa", "lijnen": []}}, true], [{"1": 5}, false], [{"1": {"wie": 3}}, false], [{"1": {"wie": "noen", "lijnen": [[1]]}}, false]]:
		gelijk(Staat._past(q[0], Staat.HOORT["planten"]), q[1], "planten uit een bestand: %s" % [q[0]])
	Staat.begin_opnieuw()

## Verhaal 3: hoofdstukje 11 tot en met 15 (docs/VERHAAL-3.md, "Wat er aan het begin al is"). Naast het boekje liggen er hoogstens drie dingen in de tas.
func _verhaal_3() -> void:
	gelijk(range(10, 17).map(func(nr: int) -> int: return Staat.verhaal(nr)), [2, 3, 3, 3, 3, 3, 4], "elk vijf hoofdstukjes")
	var zo: Array = []
	for nr in range(11, 16):
		Staat.begin_van(nr)
		zo.append([Staat.gegevens["thuis"].slice(8), Staat.tas.filter(func(d: String) -> bool: return not d in ["kwast", "briefje"]), Staat.tekens().slice(3)])
		gelijk(Staat.gegevens["thuis"].slice(0, 8), Staat.BEGIN[10]["thuis"], "%d: de acht van ervoor zijn thuis" % nr)
		waar(Staat.tas.filter(func(d: String) -> bool: return d != "boekje").size() <= 3 and (Staat.tas.find("boekje") == 0) == (nr > 11), "%d: het boekje ligt vooraan, en daarnaast hoogstens drie dingen: %s" % [nr, Staat.tas])
	gelijk(zo, [[[], [], []], [["kaaf"], ["boekje"], []], [["kaaf", "laam"], ["boekje", "deksel"], ["rondje"]], [["kaaf", "laam", "miem", "sien"], ["boekje"], ["rondje"]],
		[["kaaf", "laam", "miem", "sien"], ["boekje", "leeuwenbord"], ["rondje", "vogeltje"]]], "wat er in 11 tot en met 15 bij kwam")

## Verhaal 4: hoofdstukje 16 tot en met 20 (docs/VERHAAL-4.md, "Wat er aan het begin al is").
func _verhaal_4() -> void:
	gelijk(range(15, 22).map(func(nr: int) -> int: return Staat.verhaal(nr)), [3, 4, 4, 4, 4, 4, 5], "elk vijf hoofdstukjes")
	var zo: Array = []
	for nr in range(16, 21):
		Staat.begin_van(nr)
		gelijk(Staat.gegevens["thuis"].slice(0, 12), Staat.BEGIN[15]["thuis"], "%d: de twaalf van ervoor zijn thuis" % nr)
		gelijk(Staat.tas.slice(0, 3), ["boekje", "kwast", "briefje"], "%d: het boekje ligt vooraan" % nr)
		zo.append([Staat.gegevens["thuis"].slice(12), Staat.tas.slice(3), "dubbel" in Staat.tekens()])
	gelijk(zo, [[[], [], false], [["sjien"], [], false], [["sjien", "thaa"], ["ijsbakje"], false], [["sjien", "thaa", "zaaj"], [], true], [["sjien", "thaa", "zaaj", "haa"], [], true]], "wat er in 16 tot en met 20 bij kwam")
	Staat.begin_van(15)
	Staat.schreef("dubbel", "gleuf")
	waar(not "dubbel" in Staat.tekens(), "wie verhaal 3 nog eens speelt vindt daar geen dubbel-teken")

## Verhaal 5: hoofdstukje 21 tot en met 25 (docs/VERHAAL-5.md, "Wat er aan het begin al is").
func _verhaal_5() -> void:
	gelijk(range(20, 27).map(func(nr: int) -> int: return Staat.verhaal(nr)), [4, 5, 5, 5, 5, 5, 6], "elk vijf hoofdstukjes")
	var zo: Array = []
	for nr in range(21, 26):
		Staat.begin_van(nr)
		gelijk(Staat.gegevens["thuis"].slice(0, 16), Staat.BEGIN[20]["thuis"], "%d: de zestien van ervoor zijn thuis" % nr)
		gelijk(Staat.tas.slice(0, 3), ["boekje", "kwast", "briefje"], "%d: het boekje ligt vooraan" % nr)
		zo.append([Staat.gegevens["thuis"].slice(16), Staat.tas.slice(3), "marboeta" in Staat.tekens()])
	gelijk(zo, [[[], [], false], [["chaa"], ["broodmand"], false], [["chaa", "djiem"], [], false], [["chaa", "djiem", "dhaal"], ["goudverf"], false], [["chaa", "djiem", "dhaal", "faa"], ["goudverf"], true]], "wat er in 21 tot en met 25 bij kwam")
	Staat.begin_van(24)
	Staat.schreef("marboeta", "gleuf")
	waar("marboeta" in Staat.tekens() and not "marboeta" in Staat.gegevens["thuis"], "wie de opgerolde Taa in 24 schreef kent hem meteen, maar hij is geen van de 28")
	Staat.begin_van(20)
	waar(not "marboeta" in Staat.tekens(), "wie verhaal 4 nog eens speelt vindt hem daar niet")

## Verhaal 6: hoofdstukje 26 tot en met 30 (docs/VERHAAL-6.md, "Wat er aan het begin al is").
func _verhaal_6() -> void:
	gelijk(range(25, 32).map(func(nr: int) -> int: return Staat.verhaal(nr)), [5, 6, 6, 6, 6, 6, 7], "elk vijf hoofdstukjes")
	var zo: Array = []
	for nr in range(26, 31):
		Staat.begin_van(nr)
		gelijk(Staat.gegevens["thuis"].slice(0, 20), Staat.BEGIN[25]["thuis"], "%d: de twintig van ervoor zijn thuis" % nr)
		gelijk(Staat.tas.slice(0, 3), ["boekje", "kwast", "briefje"], "%d: het boekje ligt vooraan" % nr)
		zo.append([Staat.gegevens["thuis"].slice(20), Staat.tas.slice(3), Staat.tekens().slice(7)])
	gelijk(zo, [[[], [], []], [["haa_dik"], ["honingpot"], []], [["haa_dik", "qaaf"], [], ["anstreepjes"]], [["haa_dik", "qaaf", "ajn"], [], ["anstreepjes"]], [["haa_dik", "qaaf", "ajn", "ghajn"], [], ["anstreepjes", "hamza"]]], "wat er in 26 tot en met 30 bij kwam")
	Staat.begin_van(25)
	waar(not "anstreepjes" in Staat.tekens(), "wie verhaal 5 nog eens speelt vindt ze daar niet")

## Verhaal 7: hoofdstukje 31 tot en met 35 (docs/VERHAAL-7.md, "Wat er aan het begin al is"). Daarna zijn alle achtentwintig letters thuis.
func _verhaal_7() -> void:
	gelijk(range(30, 36).map(func(nr: int) -> int: return Staat.verhaal(nr)), [6, 7, 7, 7, 7, 7], "elk vijf hoofdstukjes")
	var zo: Array = []
	for nr in range(31, 36):
		Staat.begin_van(nr)
		gelijk(Staat.gegevens["thuis"].slice(0, 24), Staat.BEGIN[30]["thuis"], "%d: de vierentwintig van ervoor zijn thuis" % nr)
		gelijk(Staat.tas.slice(0, 3), ["boekje", "kwast", "briefje"], "%d: het boekje ligt vooraan" % nr)
		zo.append([Staat.gegevens["thuis"].slice(24), Staat.tas.slice(3), Staat.tekens().slice(9)])
	gelijk(zo, [[[], [], []], [["saad"], ["lampje"], []], [["saad", "taa_dik"], ["lampje"], []], [["saad", "taa_dik", "dhaa_dik"], ["lampje"], ["jaa_kaal"]], [["saad", "taa_dik", "dhaa_dik", "daad"], ["lampje"], ["jaa_kaal"]]], "wat er in 31 tot en met 35 bij kwam")
	Staat.begin_van(33)
	Staat.schreef("jaa_kaal", "gleuf")
	waar("jaa_kaal" in Staat.tekens() and not "jaa_kaal" in Staat.gegevens["thuis"], "wie Jaa zonder lichtjes in 33 schreef kent hem meteen, maar hij is geen van de 28")
	Staat.begin_van(30)
	waar(not "jaa_kaal" in Staat.tekens(), "wie verhaal 6 nog eens speelt vindt hem daar niet")
