# SPDX-License-Identifier: GPL-3.0-or-later
extends Node
## Alle geluid: losse geluidjes, de zee, en de stemmen.  (Plaatsvervanger, zonder geluid; van: geluid.)
signal stem_klaar(id: String)
var _over := 0.0
var _id := ""
func speel(_naam: String, _db := 0.0) -> void: pass
func toon(_naam: String, _hoog := 0, _db := 0.0) -> void: pass
func stap() -> void: pass
func sfeer(_naam: String) -> void: pass
func bestaat(_naam: String) -> bool: return false
func demp(_ja: bool) -> void: pass
## "nl/<zin-id>" of "ar/<klank>". false = die opname is er niet; stem_klaar komt dan ook, na ongeveer zo lang als het zou duren.
func stem(id: String) -> bool:
	_id = id
	_over = 0.5 if id.begins_with("ar/") else 1.6
	return false
func stem_duur() -> float: return _over
func praat() -> bool: return _over > 0.0
func zwijg() -> void:
	if _id == "": return
	var was := _id
	_id = ""
	_over = 0.0
	stem_klaar.emit(was)
func _process(delta: float) -> void:
	if _over <= 0.0: return
	_over -= delta
	if _over <= 0.0: zwijg()
