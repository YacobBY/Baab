# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 35, en het kind gaat op elk moment weg: bij de deur, in de lamp, op de leuning, onder de dans, met de kwast in zijn hand, in bed, en in het laatste beeld. Er blijft niets lopen dat nog aan de plek komt.
## In drie bestanden, die naast elkaar draaien: samen elk drieëndertigste beeld.
func test_weg_op_elk_beeld() -> void:
	tot_beeld = 3200
	await _weg_op_elk_beeld(35, 99, 34)
