# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/ooievaar.gd"
## Qamar in haar nest, boven op de toren (verhaal 6). Het nest van takken zit in het plaatje. (0, 0) = midden onder het nest.
##   klepper (A en B), praat, blij, wuif, slaapt (A en B, met haar kop op de rand);  leeg  alleen het nest
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "wuifA", "wuifB", "klepperA", "klepperB", "slaaptA", "slaaptB", "leeg"]
const TAK := Color("#B98A54")
const TAK_D := Color("#8C6240")
const TAK_L := Color("#D9B27A")
const STRO := Color("#EFD596")

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"klepperA": {"oog": 1}, "klepperB": {"oog": 1}, "leeg": {}}
	g["ook"] = {"klepper": "klepperA"}
	return g

func houdingen() -> Array: return HEEFT

func model() -> void:
	if str(p["naam"]) == "leeg": Zet.zonder_kop(self)
	else:
		super()
		_vorm = _vorm.filter(func(v: Dictionary) -> bool: return not (v["g"] as String) in ["poot-1", "poot1", "kaart", "touwtje"])
		Zet.om(self, Transform3D(Basis.IDENTITY, Vector3(-1.4, -11.4 if not str(p["naam"]).begins_with("slaapt") else -12.4, 1.0)))
	_nest()

func _nest() -> void:
	_T = Transform3D.IDENTITY
	for rij in 4:
		var ro: float = [6.6, 8.4, 9.6, 9.8][rij]
		var y: float = [1.4, 3.6, 5.8, 7.6][rij]
		for i in 11:
			var a := TAU * (i + rij * 0.4) / 11.0
			var b := a + 0.86
			var s1 := sin(i * 2.7 + rij) * 0.7
			_staf(Vector3(cos(a) * ro, y + s1, sin(a) * ro), Vector3(cos(b) * ro, y - s1 * 0.6, sin(b) * ro), 1.15, 0.8, [TAK, TAK_D, TAK_L][(i + rij) % 3], "tak%d" % ((i + rij * 2) % 4), 0.3)
	_bus(Vector3(0, 3.4, 0), 3.2, 5.4, 8.4, TAK_D, "bak", 0.6)
	_bus(Vector3(0, 6.4, 0), 0.5, 8.2, 8.2, STRO, "stro", 0.3)
	for i in 5:                                        # een paar takken steken uit
		var a := 0.3 + i * 1.32
		_staf(Vector3(cos(a) * 9.0, 6.6, sin(a) * 9.0), Vector3(cos(a + 0.35) * 12.6, 8.2 + (i % 2) * 1.6, sin(a + 0.35) * 12.6), 0.75, 0.4, TAK_L if i % 2 else TAK, "uit%d" % i)

func ankerpunten(naam: String) -> Dictionary:
	_punt["kaart"] = Vector3.ZERO
	return {} if naam == "leeg" else super(naam)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void: if str(p["naam"]) != "leeg": super(img, z, o, spiegel)
