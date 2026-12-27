# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/wachter.gd"
## De wachter vanaf het midden van hoofdstukje 3: zijn bril staat op zijn neus, en hij ziet je. Verder is hij dezelfde, met alle houdingen; het lampje op zijn glas (glim) springt dan over zijn ene glas.
func _bril_op_neus() -> bool: return true

func _bril(t: Transform3D) -> void:
	super(t)
	_T = t
	_wijs("glans", Vector3(4.2, 2.6, 4.0))
	for kant: float in [-1.0, 1.0]: _staf(Vector3(3.6, 1.6, kant * 4.3), Vector3(-1.6, 1.8, kant * 4.5), 0.34, 0.32, BRIL, "poot%d" % kant)
