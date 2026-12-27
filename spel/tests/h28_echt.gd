# SPDX-License-Identifier: GPL-3.0-or-later
class_name H28Echt
extends Echtproef
## Een proef in echte tijd in hoofdstukje 28. Hier wacht het verhaal ook op een tik op Stips snuit, en op zee op een vinger op het water: die liggen op het glas, en niet op de plek.

func _tik_op(wat: String) -> void:
	var r: Regie = h.regie
	if wat in ["snuit", "water"] and is_instance_valid(r.groot): _tik_midden(r.groot)
	elif wat == "toeter_klaar": _tik_midden(r.groot.get_node(wat))
	else: super(wat)
