# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/leeuw.gd"
## De leeuw in de boekdeur onder de grote trap: helemaal te zien, en zijn manen vullen haar (de opening is 59 breed en 106 hoog). (0, 0) = midden op de drempel.
## Hij staat hier verder weg dan achter zijn balie, en is dus wat kleiner.
##   donker    alleen zijn ogen en zijn omtrek, voor hij in het licht stapt. In de .json staat bij `anker` waar het midden tussen zijn ogen is (`ogen`): leeuw@ogen past daar precies overheen
##   sst       een poot op zijn lippen;  wenkA en wenkB: kom maar binnen
const HOOG := 17.0                         ## zoveel staat hij hoger dan achter zijn balie
const NACHT := Color("#2B2440")
const OPEN := 29.0                         ## de helft van de opening van de deur

func _init() -> void:
	groot = 0.84
	_verweg = true
	_lijf = Transform3D(Basis(Vector3.UP, -RECHT), Vector3(0, HOOG, 0))

func gegevens() -> Dictionary:
	return super().merged({"eigen": {"sst": {"mond": 6}, "sst_praatA": {"mond": 6}, "sst_praatB": {"mond": 7}, "wenkA": {"mond": 1}, "wenkB": {"mond": 1}, "donker": {}, "slaaptA": {"oog": 3}, "slaaptB": {"oog": 3}}}, true)

const HIER := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "wuifA", "wuifB", "sst", "sst_praatA", "sst_praatB", "wenkA", "wenkB", "donker"]
func houdingen_van(_eigen: Dictionary) -> Array: return HIER

func _achter_de_rand(_deel: String) -> bool: return false

func _stand() -> Dictionary:
	var s := super()
	s["knik"] += 0.10                      # hij kijkt naar beneden, naar jou
	if absf(s["draai"]) < 0.2: s["draai"] = 0.0      # recht naar voren: dan staan zijn ogen precies waar die in het donker stonden
	var hangt := [[Vector3(-1.0, 3.4, -12.0), Vector3(7.6, -0.6, -5.4), Vector3(0.7, -0.2, 0.7)], [Vector3(-1.0, 3.4, 12.0), Vector3(7.6, -0.6, 5.4), Vector3(0.7, -0.2, -0.7)]]
	if _naam.begins_with("wuif"): s["arm"][1] = hangt[1]
	elif _naam.begins_with("sst"): s["arm"][0] = hangt[0]
	else: s["arm"] = hangt
	if _naam.begins_with("wenk"): s["arm"][0] = [Vector3(5, 7, -20), Vector3(13, 13, -16) if _naam == "wenkA" else Vector3(11, 17, -13), Vector3(0.3, 1, 0.4)]
	return s

func model() -> void:
	super()
	_T = Transform3D(_lijf.basis, Vector3.ZERO)
	for kant: float in [-1.0, 1.0]:
		var g := "been%d" % kant
		_staf(Vector3(-6.0, 9.0, kant * 7.4), Vector3(-2.0, 4.6, kant * 8.2), 5.4, 4.8, C["b"], g)
		_bol(Vector3(3.2, 2.8, kant * 8.8), Vector3(6.4, 3.4, 5.2), C["b"], g, 1.4)
		for t: float in [-1.0, 0.0, 1.0]: _bol(Vector3(8.4 - absf(t) * 1.0, 2.0, kant * 8.8 + t * 3.0), Vector3(2.0, 2.0, 1.9), C["l"], g, 0.6)

func plaat(naam: String, rot: int) -> Art.Plaat:
	var pl := super(naam, rot)
	if naam != "donker": return pl
	for y in pl.img.get_height():
		for x in pl.img.get_width():
			var k := pl.img.get_pixel(x, y)
			if k.a == 0.0: continue
			if y + pl.dy > -3 or absf(x + pl.dx + 0.5) > OPEN: pl.img.set_pixel(x, y, Color.TRANSPARENT); continue      # in het donker steekt er niets buiten de opening uit
			var helder := k.get_luminance()
			pl.img.set_pixel(x, y, NACHT.lerp(Color("#5A4A6E"), clampf((helder - 0.25) * 0.55, 0.0, 0.45)))
	var m := _ogen()
	for links: bool in [true, false]: InHetDonker.zet(pl.img, "rust", links, m + Vector2i((-1 if links else 1) * InHetDonker.AF - pl.dx, -pl.dy))
	var over := pl.img.get_used_rect()
	return Art.Plaat.new(pl.img.get_region(over), pl.dx + over.position.x, pl.dy + over.position.y)

const InHetDonker := preload("res://kern/dieren/leeuw@ogen.gd")

## Het midden tussen zijn ogen, vanaf (0, 0).
func _ogen() -> Vector2i:
	var a := _naar(_punt["oog"], 0)
	var b := _naar(_punt["oog_ver"], 0)
	return Vector2i(roundi((a.x + b.x) * 0.5), floori((a.y + b.y) * 0.5))

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	var m := _ogen()
	uit["ogen"] = [[m.x, m.y], [m.x, m.y], [-m.x, m.y], [-m.x, m.y]]
	return uit
