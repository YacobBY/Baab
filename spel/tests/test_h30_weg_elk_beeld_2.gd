# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 30, en het kind gaat op elk moment weg: bij de fontein, onder de straal, in de lucht, bij de lijst, het briefje, je eigen bord, en in het laatste beeld. Er blijft niets lopen dat nog aan de plek komt.
## In drie bestanden, die naast elkaar draaien: samen elk drieëndertigste beeld.
func test_weg_op_elk_beeld() -> void:
	tot_beeld = 3200                                         # vijf letters op je eigen bord, en de diepe Haa wacht telkens even of er nog een lichtje komt
	await _weg_op_elk_beeld(30, 99, 34)
