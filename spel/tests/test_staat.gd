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
