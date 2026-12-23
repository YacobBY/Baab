# SPDX-License-Identifier: GPL-3.0-or-later
class_name Regie
extends Node
## Speelt een hoofdstukje.  (Plaatsvervanger.)
func speel(_hoofdstuk: int) -> void: Hoofd.nu.ga("wereld", {"plek": "kade", "speler": "konijn", "maatje": "muis"})
func stand() -> Dictionary: return {}
func vlakken() -> Dictionary: return {}
