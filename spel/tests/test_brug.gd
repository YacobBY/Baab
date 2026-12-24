# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De Godot-kant van de brug. De andere kant (web/brug.js) loopt mee in gereedschap/spel/speel.mjs en bezoek.mjs.

var gehoord: Array = []

func _hoor(soort: String, gegevens: Dictionary) -> void: gehoord.append([soort, gegevens])

func test_bericht_komt_aan() -> void:
	Brug.bericht.connect(_hoor)
	Brug.ontvang('{"soort": "oor.uitslag", "gegevens": {"soort": "goed", "wie": "naam_baa"}}')
	Brug.ontvang('{"soort": "terug"}')
	Brug.bericht.disconnect(_hoor)
	gelijk(gehoord, [["oor.uitslag", {"soort": "goed", "wie": "naam_baa"}], ["terug", {}]], "soort van het bericht en soort van de uitslag blijven uit elkaar")

func test_een_voor_een_en_pas_in_het_volgende_beeld() -> void:
	Brug.bericht.connect(_hoor)
	for nr in 3: Brug._van_js(['{"soort": "ping", "gegevens": {"nr": %d}}' % nr])
	gelijk(gehoord.size(), 0, "midden in het werk van de pagina gebeurt er nog niets")
	await beelden(2)
	Brug.bericht.disconnect(_hoor)
	gelijk(gehoord.map(func(b: Array) -> int: return int(b[1]["nr"])), [0, 1, 2], "op volgorde")

## De pagina praat al terwijl het spel nog binnenkomt: waar het cameragat zit, en dat het tweede pakket er ligt. Dat mag niet verloren gaan.
func test_wat_de_pagina_te_vroeg_zegt_komt_toch_aan() -> void:
	Brug._wacht = true
	Brug._van_js(['{"soort": "randen", "gegevens": {"vier": [0, 48, 0, 24], "breed": 360, "maat": 0}}'])
	await beelden(3)
	gelijk(Hoofd.randen, [0.0, 0.0, 0.0, 0.0], "er is nog niemand die luistert")
	var h := await hoofd()
	await beelden(2)
	gelijk(Hoofd.randen, [0.0, 48.0, 0.0, 24.0], "en nu weet het spel waar het cameragat zit")
	gelijk(h.scherm.veilig().position.y, 48.0, "daar blijft het onder")
	Brug._wacht = false
	Hoofd.randen.fill(0.0)
	ruim_op()

func test_onleesbaar_doet_niets() -> void:
	Brug.bericht.connect(_hoor)
	for tekst: String in ["geen json", "[1, 2]", '{"soort": 3}']: Brug.ontvang(tekst)
	Brug.bericht.disconnect(_hoor)
	gelijk(gehoord, [], "onleesbaar")

func test_zonder_pagina() -> void:
	waar(not Brug.aan(), "er is geen pagina")
	Brug.stuur("scherm", {"naam": "titel"})
	gelijk(Brug.uit_adres("oor"), "", "geen adres")
	gelijk(Brug.breed(), 0, "geen breedte")

func test_randen_worden_eenheden() -> void:
	var h := await hoofd()
	Brug.ontvang('{"soort": "randen", "gegevens": {"vier": [0, 48, 0, 24], "breed": 720, "maat": 0}}')
	gelijk(Hoofd.randen, [0.0, 24.0, 0.0, 12.0], "720 css-pixels is 360 eenheden")
	gelijk(h.scherm.veilig(), Rect2(0, 24, 360, 604), "het deel zonder cameragat en veegbalk")
	Hoofd.randen.fill(0.0)
	ruim_op()
