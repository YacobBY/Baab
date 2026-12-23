# SPDX-License-Identifier: GPL-3.0-or-later
extends Node
## De brug tussen het spel en de pagina eromheen. Buiten de browser doet hij niets.  (Plaatsvervanger; van: pagina.)
signal bericht(soort: String, gegevens: Dictionary)
## Hoofd vult dit in: func() -> Dictionary, wat er nu te zien en te tikken is (voor de proefspeler).
var stand_van: Callable = Callable()
func aan() -> bool: return false
func stuur(_soort: String, _gegevens := {}) -> void: pass
func uit_adres(_naam: String) -> String: return ""
func breed() -> int: return 0
