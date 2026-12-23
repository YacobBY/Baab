# SPDX-License-Identifier: GPL-3.0-or-later
class_name Leven
extends Node2D
## Plaatsvervanger: geen kleine beestjes en geen weer.
var weer: Node
static func leg(_wereld: Control) -> Leven: return null
static func bek(n: Node2D) -> Vector2: return Vector2(8 if n.kijkt in [0, 1] else -8, -14)
func tik(_px: Vector2, _doel: Variant) -> bool: return false
func belletje(_n: Variant) -> void: pass
func zet_weer(_soort: String, _in_s: float) -> void: pass
func stand() -> Dictionary: return {}
