# SPDX-License-Identifier: GPL-3.0-or-later
extends H2Zwerver
## Tien kinderen die ergens midden in het verhaal verdergaan, en dan alles door elkaar doen.
const VANAF := ["", "nabil", "raam", "nest", "wek", "muur", "deur", "pet", "pet", "baba"]
var vanaf := ""

func _begin(zaad: int) -> Hoofd:
	var h := await super(zaad)
	if vanaf != "": Staat.gegevens["gebleven"] = H2Kind.stand(vanaf, ["bananen"] if zaad % 2 == 0 else [])
	return h

func test_tien_kinderen_die_verdergaan() -> void:
	for i in VANAF.size():
		vanaf = VANAF[i]
		grillig = [0.75, 0.5][i / 2 % 2]
		await _zwerf(2, 20 + i)
	vanaf = ""
