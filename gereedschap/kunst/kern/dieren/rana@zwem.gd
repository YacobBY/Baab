# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/rana.gd"
## Rana in haar badpak met een roesje, en met een duikbril op (verhaal 4, hoofdstukje 4). Het badpak is dat van de waslijn (plekken/strand/waslijn.gd). Alles wat ze anders doet doet ze zo ook.
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "loopA", "loopM", "loopB", "blijA", "blijB", "juichA", "juichB", "wijs", "wuifA", "wuifB", "sip", "schrikA", "schrikB", "zit", "springt", "kwispelA", "kwispelB"]
const PAK := Color("#EE8073")
const ROESJE := Color("#FFF6E8")
const BRIL := {"b": Color("#2F8E99"), "l": Color("#C9F0F2")}

func gegevens() -> Dictionary:
	var g := super()
	for n: String in g["eigen"].keys(): if not n in HEEFT: g["eigen"].erase(n)
	g["los"] = {}
	return g

func houdingen() -> Array: return HEEFT

func _kleed() -> void:
	super()
	_T = Transform3D.IDENTITY
	var h: Vector3 = S["heup"]
	var b: Vector3 = S["borst"]
	var op := (b - h).normalized()
	var dwars := Vector3(0, 0, 1)
	var m := (h + b) * 0.5
	var lang := h.distance_to(b) * 0.5
	_T = Transform3D(Basis(op, dwars.cross(op).normalized(), dwars), m)
	_kleur(Vector3(-0.4, 0, 0), Vector3(lang + 1.4, 12, 12), PAK, "lijf")
	_kleur(Vector3(-lang - 0.9, 0, 0), Vector3(0.9, 12, 12), ROESJE, "lijf")
	_kleur(Vector3(lang + 0.5, 0, 0), Vector3(0.6, 12, 12), ROESJE, "lijf")
	_T = Transform3D.IDENTITY

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	_erop(img, z, "oog", ["..bbbbb..", ".b.....b.", "b.....l.b", "b......lb", "b.......b", "b.......b", "b.......b", ".b.....b.", "..bbbbb.."], BRIL, o, spiegel, Vector2i.ZERO)
	_erop(img, z, "oog_ver", ["..bbbb.", ".b....b", "b......", "b......", "b......", "b......", "b......", ".b....b", "..bbbb."], BRIL, o, spiegel, Vector2i.ZERO)
