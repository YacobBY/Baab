# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/beer_portret.gd"
## De beer met een kussen op zijn kop, hoort bij beer@kussen.gd: het hangt scheef, en er komt een oog onderuit. Sip en boos: dan zakt het over allebei zijn ogen.

func _op_zijn_kop() -> void:
	var laag := 6.0 if gevoel in ["sip", "boos"] else -5.0 if gevoel == "schrik" else 0.0
	var links := 60.0 + minf(laag, 2.0)
	var rechts := 46.0 + laag * 2.0
	var hoeken := [[6, links - 2], [10, 30 + laag * 0.5], [16, 13 + laag * 0.5], [30, 11 + laag * 0.5], [62, 8 + laag * 0.5], [78, 6 + laag * 0.5], [80, 20 + laag * 0.5], [83, rechts - 1], [66, rechts], [44, (links + rechts) * 0.5 - 1], [24, links - 2]]
	d.hoeken(hoeken, Beer.KUSSEN, {"glad": 1, "rand": 0.4, "rond": 7.0, "val": 3})
	for i in 3:
		var t := 0.24 + i * 0.25
		var boven := Vector2(lerpf(12, 80, t), lerpf(15, 10, t) + laag * 0.5)
		var onder := Vector2(lerpf(10, 82, t), lerpf(links, rechts, t) - 5)
		d.lijn(boven.x, boven.y, onder.x, onder.y, Beer.KUSSEN_S, 2)
