# SPDX-License-Identifier: GPL-3.0-or-later
class_name Dal
extends RefCounted
## Plaatsvervanger: wat over verhalen heen blijft. Nog niets.
static func nummer() -> int: return 1
static func vul(tekst: String) -> String: return tekst
static func vul_alles(w: Variant) -> Variant: return w
