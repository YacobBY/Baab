# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/spul16.png + .json (verhaal 6, hoofdstukje 27):
##   ruit/honing      270 x 270: wat er achter het beslagen glas van de honingpot zit: goudgele honing met belletjes, een stuk raat en een houten lepel. Voor `r.veeg("haa_dik", {"beeld": "ruit/honing"})`
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Doek := preload("res://beeld1/doek.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const R := preload("res://plekken/steiger/rijen.gd")

static func _licht(_x: int, _y: int) -> float: return 0.0

static func honing() -> Art.Plaat:
	var v := Vel.new(270, 270)
	# de honing: licht waar de zon erdoor schijnt, rechts boven, en donkerder naar onderen
	for y in 270: for x in 270:
		var af := (Vector2(x, y) - Vector2(178, 84)).length() / 190.0
		v.zet(x, y, R.HONING, clampi(Doek.trap(1.2 + 3.0 * af + (Ruis.vlek(x * 0.6, y * 1.0, 26.0, 5) - 0.5) * 1.1, x, y), 0, 6))
	# een stuk raat, onderin: zeshoekjes in rijen
	for rij in 5: for i in 8:
		var m := Vector2(28 + i * 23 + (11.5 if rij % 2 else 0.0), 184 + rij * 20)
		if (m - Vector2(96, 262)).length() > 104.0: continue
		var zes: Array = []
		for k in 6: zes.append([m.x + 11.6 * cos(deg_to_rad(30 + 60 * k)), m.y + 11.6 * sin(deg_to_rad(30 + 60 * k))])
		v.vh(zes, R.HONING, 2 + (i + rij) % 2, {"lijn": false})
		v.ov(m.x, m.y + 0.5, 7.6, 7.6, R.HONING, 5 if (i * 3 + rij) % 4 else 3, {"lijn": false, "kant": false})
		v.ov(m.x + 2.5, m.y - 2.5, 2.2, 1.8, R.HONING, 1, {"lijn": false, "kant": false})
	# de lepel, met ribbels, schuin van rechts boven
	var a := Vector2(252, 10)
	var z := Vector2(186, 118)
	v.st([[a.x, a.y], [z.x, z.y]], 11.0, R.HOUT, 3)
	v.st([[a.x + 2, a.y], [z.x + 2, z.y]], 2.0, R.HOUT, 1, {"lijn": false, "kant": false})
	var langs := (z - a).normalized()
	for k in 6:
		var m := z + langs * (6.0 + k * 9.0)
		var half: float = [13.0, 19.0, 22.0, 22.0, 18.0, 11.0][k]
		var dwars := langs.orthogonal() * half
		v.st([[m.x - dwars.x, m.y - dwars.y], [m.x + dwars.x, m.y + dwars.y]], 7.4, R.HOUT, 2 + k % 2)
	# belletjes die langzaam omhoog gaan
	for q: Array in [[60, 58, 7], [88, 96, 4], [38, 122, 5], [120, 40, 3], [230, 170, 6], [214, 214, 4], [142, 150, 5], [72, 150, 3], [246, 236, 3], [24, 30, 4], [150, 92, 3], [108, 124, 2.5]]:
		v.ov(q[0], q[1], q[2], q[2], R.HONING, 1, {"kant": false})
		v.ov(q[0], q[1], q[2] - 1.4, q[2] - 1.4, R.HONING, 2, {"lijn": false, "kant": false})
		v.ov(q[0] + q[2] * 0.35, q[1] - q[2] * 0.4, 1.4, 1.2, R.HONING, 0, {"lijn": false, "kant": false})
	return v.plaat(Vector2i(135, 135), _licht)

static func bak(uit: String) -> void:
	var at := Teken.atlas({"ruit/honing": honing()})
	Teken.bewaar(at[0], uit + "/spul16.png")
	load("res://kern/bak.gd")._schrijf(uit + "/spul16.json", {"platen": at[1]})
