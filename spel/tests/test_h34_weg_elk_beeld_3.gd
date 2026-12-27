# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 34, en het kind gaat op elk moment weg: in het donker, bij het krijt, het briefje, het bordje, en als het lichtje niet komt. Er blijft niets lopen dat nog aan de plek komt.
## In drie bestanden, en samen op elk negende beeld: het bordje van Stip duurt lang, en elke keer speelt het kind dat weer tot daar.
func test_weg_op_elk_beeld() -> void:
	tot_beeld = 4000                     # het bordje van Stip heeft vier letters, en wordt in een keer geschilderd
	await _weg_op_elk_beeld(34, 27, 19)
