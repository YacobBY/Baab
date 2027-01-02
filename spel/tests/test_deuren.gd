# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De deuren (docs/REEKS.md): elk een eigen spel in hetzelfde bestand. Wie Baab speelt merkt er niets van, en wat een kind achter de ene deur deed blijft staan als het achter de andere speelt.

func _begin(klaar: Array = [], wijzer := 1) -> void:
	Staat.bewaart = false
	Staat.gegevens = Staat.LEEG.duplicate(true)
	Staat.gegevens["klaar"] = klaar.duplicate()
	Staat.gegevens["hoofdstuk"] = wijzer
	Staat.deur = 1

func test_baab_merkt_er_niets_van() -> void:
	_begin()
	gelijk([Hoofd.verhaal_nu(), Hoofd.achter_de_deur()], [1, 1], "een nieuw kind: verhaal 1, hoofdstukje 1")
	_begin(range(1, 13), 13)
	gelijk([Hoofd.verhaal_nu(), Hoofd.achter_de_deur()], [3, 13], "midden in verhaal 3")
	_begin(range(1, 36), 36)                                 # zo staat een spel dat Baab uit heeft in het bestand van altijd
	gelijk([Hoofd.verhaal_nu(), Hoofd.achter_de_deur()], [7, 31], "alles uit: de deur van verhaal 7, zoals het was voor er meer deuren waren")
	gelijk(Staat.aan_de_beurt(), 36, "de wijzer van Baab blijft wat er in het bestand staat")

func test_de_tweede_deur() -> void:
	_begin(range(1, 8), 8)
	waar(Straat.is_er(2), "de tweede deur is er")
	waar(Straat.is_er(3), "de derde ook")
	waar(Straat.is_er(4), "en de vierde")
	waar(Straat.is_er(5), "en de vijfde")
	waar(Straat.is_er(6), "en de zesde")
	Staat.kies_deur(2)
	gelijk([Hoofd.verhaal_nu(), Hoofd.achter_de_deur(), Staat.aan_de_beurt()], [8, 36, 36], "wie daar voor het eerst komt begint bij hoofdstukje 36, ook zonder Baab uit te hebben")
	Staat.begin_van(36)
	gelijk(Staat.gegevens["thuis"].size(), 28, "daar zijn alle 28 letters thuis")
	waar(not "oenkrullen" in Staat.tekens(), "de twee krullen kent het kind in 36 nog niet")
	Staat.uit(36)
	gelijk([Staat.aan_de_beurt(), Hoofd.achter_de_deur()], [37, 37], "36 is uit: 37 is aan de beurt")
	gelijk(int(Staat.gegevens["hoofdstuk"]), 8, "en de wijzer van Baab staat waar hij stond")
	Staat.begin_van(37)
	waar("oenkrullen" in Staat.tekens(), "in 37 kent het ze")
	Staat.kies_deur(1)
	gelijk([Hoofd.verhaal_nu(), Hoofd.achter_de_deur()], [2, 8], "terug voor de eerste deur: verhaal 2, hoofdstukje 8")
	for nr in range(37, 41): Staat.uit(nr)
	gelijk(int(Staat.gegevens["hoofdstuk"]), 8, "ook na het hele verhaal achter de tweede deur")
	Staat.kies_deur(2)
	gelijk(Hoofd.verhaal_nu(), 8, "alles achter de tweede deur is uit: het laatste verhaal dat er is")
	waar(Staat.in_deur(Hoofd.achter_de_deur()), "en de deur gaat naar een hoofdstukje van deze deur (%d)" % Hoofd.achter_de_deur())

func test_de_deur_blijft_bewaard() -> void:
	_begin(range(1, 6), 6)
	Staat.kies_deur(2)
	var bewaard: Dictionary = JSON.parse_string(JSON.stringify(Staat.gegevens))
	Staat.deur = 1
	Staat.neem(bewaard)
	gelijk(Staat.deur, 2, "uit het bestand: het kind staat weer voor de tweede deur")
	bewaard["instellingen"]["deur"] = 99.0
	Staat.neem(bewaard)
	gelijk(Staat.deur, Staat.DEUREN.size(), "een deur die er niet is wordt de laatste")
	bewaard["instellingen"].erase("deur")
	Staat.neem(bewaard)
	gelijk(Staat.deur, 1, "een bestand van voor er deuren waren: de eerste")

func test_elke_deur_zijn_eigen_spelletjes() -> void:
	_begin(range(1, 36), 36)
	waar("vissen" in Spelletje.lijst() and not "zon_maan" in Spelletje.lijst(), "voor de eerste deur: de spelletjes van Baab")
	Staat.kies_deur(2)
	waar("zon_maan" in Spelletje.lijst() and not "vissen" in Spelletje.lijst(), "voor de tweede: die van de tweede")
	for naam: String in Spelletje.lijst(): waar(ResourceLoader.exists("res://spelletjes/%s.gd" % naam), naam + " bestaat")
	Staat.kies_deur(1)

## Elke vorm die een hoofdstukje achter de tweede deur leest staat in de woordenlijst, met zijn grondwoord en zijn regel.
func test_de_woorden_van_de_tweede_deur() -> void:
	for nr in range(36, 41): for w: String in Staat.LEEST[nr]:
		var woord := Woorden.woord(w)
		waar(not woord.is_empty() and bool(woord.get("leesbaar", false)), "%d: %s staat in de woordenlijst" % [nr, w])
	gelijk([Woorden.woord("baaboen").get("grond"), Woorden.woord("baaboen").get("regel")], ["baab", "een"], "een deur komt van deur")
	gelijk(Woorden.woord("baaboen")["letters"][-1]["klinker"], "oenkrullen", "op de laatste letter staan de twee krullen")
	var zon: Array = Woorden.woord("asj_sjamsoe")["letters"]
	gelijk([zon[1]["zegt"], zon[1]["tekst"], zon[2]["klinker"]], ["naam_laam", "", "dubbel"], "voor een zonletter zegt de Laam niets, en de letter erna heeft het dubbel-teken")
	var maan: Array = Woorden.woord("al_qamaroe")["letters"]
	gelijk([maan[1]["zegt"], maan[1]["klinker"]], ["klank_laam", "rondje"], "voor een maanletter hoor je hem, met zijn rondje")
	gelijk(Woorden.woord("wal_qamaroe")["letters"][1]["tekst"], "", "na Waaw is de Alif van het lidwoord stil")
