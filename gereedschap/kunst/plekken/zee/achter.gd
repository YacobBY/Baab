# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De lucht en de zee op een heldere dag, en in de nacht met de maan. Van links naar rechts loopt de zee precies rond (de linkerkant past aan de rechterkant): het spel laat haar langs de boot
## schuiven (spel/plekken/zee/stroom.gd). Zet hier dus niets in de zee wat stil moet liggen.
##   Achter.lucht(x, y, nacht) -> Color      onder nul voor de lucht boven het beeld
##   Achter.zee(x, y, nacht) -> Color
const Doek := preload("res://beeld1/doek.gd")
const Ruis := preload("res://kern/ruis.gd")
const M := preload("res://plekken/zee/maten.gd")

const HEMEL: Array = [Color("#5AA6E0"), Color("#68B1E5"), Color("#79BDE9"), Color("#8DC9EC"), Color("#A3D4EF"), Color("#B9DFF0"), Color("#CEE9F1"), Color("#E1F1F0"), Color("#F0F6EC")]
const HEMEL_N: Array = [Color("#10163C"), Color("#151B46"), Color("#1A2251"), Color("#202A5C"), Color("#283568"), Color("#324274"), Color("#3F5181"), Color("#50628E"), Color("#66769B")]
const ZEE: Array = [Color("#E9FAF6"), Color("#BFEAEA"), Color("#94D8E1"), Color("#70C3D7"), Color("#54ACCB"), Color("#4195BB"), Color("#377FA8"), Color("#2F6B92")]
const ZEE_N: Array = [Color("#C9CFE0"), Color("#7F8EB4"), Color("#566897"), Color("#42548A"), Color("#35467A"), Color("#2B3A6A"), Color("#24305B"), Color("#1D274D")]
const MAAN := Vector2(150, 44)
const BREEDTES := [27, 18, 15, 10, 9, 6, 5]      ## delers van 270: dan past de zee aan zichzelf

static func lucht(x: int, y: int, nacht := false) -> Color:
	var t := 8.3 * pow(maxf(0.0, y) / M.EINDER, 1.5) + minf(0.0, y) / 60.0
	if nacht:
		var af := (Vector2(x + 0.5, y + 0.5) - MAAN).length()
		if af < 11.4: return Color("#FFF9DF") if (Vector2(x, y) - MAAN - Vector2(-3, 2)).length() > 3.0 else Color("#F0E6C8")
		if af < 34.0: t = maxf(t, lerpf(5.4, minf(5.4, t), (af - 11.0) / 23.0))
		return HEMEL_N[clampi(Doek.trap(t, x, y), 0, 8)]
	return HEMEL[clampi(Doek.trap(t, x, y), 0, 8)]

static func zee(x: int, y: int, nacht := false) -> Color:
	var rij := ZEE_N if nacht else ZEE
	var diep := y - M.EINDER
	if diep == 0: return rij[1]
	var u := x / 270.0 * TAU
	var t := 2.0 + 3.6 * pow(clampf(diep / 190.0, 0.0, 1.0), 0.8) + 0.45 * sin(u * 2.0 + y * 0.21) + 0.35 * sin(u * 5.0 - y * 0.34)
	# lange platte streepjes, zoals op water dat bijna stil is: dichtbij breder
	var breed: int = BREEDTES[clampi(6 - diep / 28, 0, 6)]
	var s := posmod(x + Ruis.heel(y, 1, 3) % 270, 270) / breed
	var golf := Ruis.punt(s, y, 8)
	var baan := 0.0 if not nacht else 0.34 * maxf(0.0, 1.0 - absf(x - MAAN.x) / (9.0 + diep * 0.16))      # het maanlicht op het water: dat zie je ook op een tablet, waar de maan zelf buiten beeld valt
	if golf > 0.965 - baan: t -= 1.9 + baan * 4.0
	elif golf > 0.90: t -= 0.9
	elif golf < 0.05: t += 0.9
	return rij[clampi(Doek.trap(t, x, y), 0, 7)]

static func ster(x: int, y: int) -> bool: return y < M.EINDER - 14 and Ruis.punt(x, y, 61) > 0.9972
