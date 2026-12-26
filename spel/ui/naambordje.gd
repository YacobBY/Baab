# SPDX-License-Identifier: GPL-3.0-or-later
class_name Naambordje
extends Bord
## Een klein bord van licht, naast een dier dat een letter is: daar staat zijn naam op (kern/regie/naambord.gd). Het leest zichzelf voor, net als een houten bord. Er hangt geen groene
## pijl aan: het kind hoeft hier niets.

const NACHT := Color(0.13, 0.11, 0.25, 0.94)      ## donker, dan geven de letters licht
const RAND := Color("ffd98a")
const LAAG := 158.0                    ## eenheden: zo hoog is het. Lager, en de tekens boven en onder de letters vallen dicht
const LETTER := 36.0                   ## en zoveel breedte krijgt elke letter

static func maat(letters: int, breed: float) -> Vector2: return Vector2(minf(breed, 56.0 + LETTER * maxi(3, letters)), LAAG).round()

func _teken_hout() -> void:
	var n := (_lagen["hout"] as Node2D).get_canvas_item()
	var b := (size / PX).floor() * PX
	PixelVak._vorm(n, Rect2(Vector2(-3, -3) * PX, b + Vector2(6, 6) * PX), Color(RAND, 0.22), 6)
	PixelVak._vorm(n, Rect2(Vector2.ZERO, b), RAND, 5)
	PixelVak._vorm(n, Rect2(Vector2(2, 2) * PX, b - Vector2(4, 4) * PX), NACHT, 4)

func _pijl_breed(_b: Vector2) -> float: return -PIJL_LOS
func _teken_pijl(_n: Node2D) -> void: pass
