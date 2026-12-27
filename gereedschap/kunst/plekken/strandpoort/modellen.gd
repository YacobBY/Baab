# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat bij de strandpoort los staat, op naam. Hoe het getekend is staat in de bestanden ernaast. De toren is die van het tuinhuis: met het schildpadje een raam lager. Moenier is die van de markt.
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Toren := preload("res://plekken/tuinhuis/toren.gd")
const Muis := preload("res://plekken/markt/muis.gd")
const MarktVoor := preload("res://plekken/markt/voor.gd")
const Poort := preload("res://plekken/strandpoort/poort.gd")
const Pan := preload("res://plekken/strandpoort/pan.gd")
const Spul := preload("res://plekken/strandpoort/spul.gd")
const Voor := preload("res://plekken/strandpoort/voor.gd")
const M := preload("res://plekken/strandpoort/maten.gd")

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

static func tabel() -> Dictionary:
	return {"niets": niets, "toren": Toren.toren, "zwerm": Toren.Dak.zwerm, "glinster": glinster, "strandpoort": Poort.poort, "poortbord": Poort.bord, "zonlicht": Poort.zonlicht, "steelpan": Pan.pan, "vuurtje": Pan.vuurtje,
		"tafeltje": Spul.tafeltje, "krukje": Spul.krukje, "theepot": Spul.theepot, "glas": Spul.glas, "emmer": Spul.emmer, "lepel": Spul.lepel, "parasol": Spul.parasol, "strandparasol": Spul.strandparasol, "schaduw": Spul.schaduw,
		"moenier": moenier, "strandtas": Voor.strandtas, "pot": MarktVoor.pot}

## Moenier met zijn korstje. staart: false = die ligt nog achter de rand van de poort; hangt hij eroverheen, dan is hij Miem.
static func moenier(p := {}) -> Art.Plaat:
	var pl := Muis.moenier({"stand": p.get("stand", ""), "hap": "kruimel"})
	if p.get("staart", true): return pl
	var r := pl.img.get_region(Rect2i(0, 0, pl.img.get_width(), mini(pl.img.get_height(), 1 - pl.dy)))
	return Art.Plaat.new(r, pl.dx, pl.dy)

## Glinsteringen op de streep zee, vier beeldjes. Voetpunt: de einder, helemaal links.
static func glinster(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(270, 32, false, Image.FORMAT_RGBA8)
	for y in range(1, 32):
		for x in 270:
			var s := floori((x + Ruis.heel(y, 7, 3) % 11) / (3.0 + y / 8.0))
			if Ruis.punt(s, y * 4 + (k + s % 3) % 4, 31) < 0.03 + 0.12 * maxf(0.0, 1.0 - absf(x - 216.0) / (14.0 + y)): img.set_pixel(x, y, Color("#FFFEF0"))
	return Art.Plaat.new(img, 0, 0)
