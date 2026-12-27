# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Een kind dat alles door elkaar doet, en midden in een stuk wegloopt en terugkomt, in het trapgat en bij de deur van de lamp (tests/nep/hoofdstuk34.gd).

func test_door_elkaar() -> void:
	Hoofd.boek = {34: "res://tests/nep/hoofdstuk34.gd"}
	for z in 4: await _zwerf(34, z)
	Hoofd.boek = {}
