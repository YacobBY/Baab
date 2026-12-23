# SPDX-License-Identifier: GPL-3.0-or-later
class_name Kleren
extends Node
## Plaatsvervanger: niemand kleedt zich om; een dier komt gewoon uit beeld/dieren.
signal veranderd(wie: String)
static var nu: Kleren
static func drager_van(_plaat: String) -> String: return ""
static func plaat(_drager: String, _soort: String, _houding: String, _kijkt: int) -> Platen.Plaat: return null
