# SPDX-License-Identifier: GPL-3.0-or-later
extends Node
## Plaatsvervanger: nog geen geluid. Later komt hier kern/geluid.gd van Leesspel, met dezelfde namen.
func speel(_naam: String, _db := 0.0) -> void: pass
func toon(_naam: String, _hoog := 0, _db := 0.0) -> void: pass
func stap() -> void: pass
func sfeer(_naam: String) -> void: pass
func stem(_id: String) -> bool: return false
func bestaat(_naam: String) -> bool: return false
