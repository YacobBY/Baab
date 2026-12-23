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
