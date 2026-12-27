# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/goudsmid.gd"
## De goudsmid stevig op zijn krukje, met zijn schone bril: hij gaat niet meer weg. Het krukje zit in het plaatje. (0, 0) = de vloer, midden onder het krukje.
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "wuifA", "wuifB", "wijs", "watA", "watB", "geeft", "geeft_praatA", "geeft_praatB", "gooitA", "gooitB", "schrikA", "schrikB", "sip"]
const Zet := preload("res://kern/dieren/_zet.gd")
const ZITTING := 7.6
func houdingen() -> Array: return HEEFT
func gegevens() -> Dictionary: return super().merged({"alleen_voor": HEEFT}, true)
func houding(naam: String) -> Dictionary: return super(naam).merged({"zit": 1, "hop": 0, "stap": 0}, true)
func model() -> void:
	super()
	Zet.om(self, Transform3D(Basis.IDENTITY, Vector3(0, ZITTING - 0.4, 0)))
	_T = Transform3D.IDENTITY
	_bus(Vector3(0, ZITTING - 0.6, 0), 0.9, 5.6, 5.8, HOUT, "kruk", 0.5)
	for q: Array in [[3.4, 3.4], [3.4, -3.4], [-3.4, 3.4], [-3.4, -3.4]]: _staf(Vector3(q[0], ZITTING - 1.4, q[1]), Vector3(q[0] * 1.35, 0.8, q[1] * 1.35), 1.0, 0.9, HOUT.darkened(0.14), "poot%d%d" % [int(q[0]), int(q[1])])
