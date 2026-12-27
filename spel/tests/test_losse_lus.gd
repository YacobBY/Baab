# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Is het verhaal uit, of ging het kind weg, dan mag een lus van dat hoofdstukje nog een paar beelden nalopen: het script blijft tot de regie zelf weggaat.

const Lus := preload("res://tests/nep/losse_lus.gd")

func test_een_lus_loopt_na() -> void:
	Hoofd.boek = {3: "res://tests/nep/losse_lus.gd"}
	for weg: bool in [false, true]:
		Lus.geteld = 0
		var h := await hoofd()
		h.speel(3)
		if weg: h.stop_verhaal()
		await beelden(6)
		gelijk(Lus.geteld, 3, "hij liep af, %s" % ("ook toen het kind wegging" if weg else "ook al was het verhaal uit"))
		ruim_op()
	Hoofd.boek = {}
