# SPDX-License-Identifier: GPL-3.0-or-later
class_name Verhaal
extends Node
## Plaatsvervanger: er loopt nog geen verhaal.
static var nu: Verhaal
var afl: RefCounted
func bezig() -> bool: return false
