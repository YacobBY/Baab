# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 24, en het kind gaat op elk moment weg: brood dat uit de oven springt, het deksel dat wipt, Nabil die uit de kist schiet, Taa die zich oprolt, het vlaggetje in de lucht. Er blijft
## niets lopen dat nog aan de plek komt. In drie bestanden, anders duurt het te lang (_2 en _3).
func test_weg_op_elk_beeld() -> void:
	tot_beeld = 3000                                         # in de winkel bakt het kind drie broden, een voor een
	await _weg_op_elk_beeld(24, 9, 1)
