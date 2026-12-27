# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat bij de zeepoort los staat, op naam. Hoe het getekend is staat in de bestanden ernaast. Moenier is die van de markt.
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Muis := preload("res://plekken/markt/muis.gd")
const Poort := preload("res://plekken/zeepoort/poort.gd")
const Boot := preload("res://plekken/zeepoort/boot.gd")
const Kar := preload("res://plekken/zeepoort/kar.gd")
const Spul := preload("res://plekken/zeepoort/spul.gd")
const Voor := preload("res://plekken/zeepoort/voor.gd")

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

static func tabel() -> Dictionary:
	return {"niets": niets, "toren": Spul.toren, "zwerm": Spul.lichtjes, "zeepoort": Poort.poort, "poortbord": Poort.bord, "haak": Poort.haak, "adem": Poort.adem, "plas": Poort.plas, "zonlicht": Poort.zonlicht,
		"boot": Boot.boot, "kar": Kar.kar, "honingpot": Kar.pot, "dadel": Kar.dadel, "moenier": moenier, "schelpen": Spul.schelpen, "krukje": Spul.krukje, "theeglas": Spul.theeglas, "schaduw": Spul.schaduw, "glinster": glinster, "touw": Voor.touw, "boei": Voor.boei}

## Moenier op de grond, met zijn staart achter zich: zittend, met een dadel in zijn poten.
static func moenier(p := {}) -> Art.Plaat:
	var pl := Muis.moenier({"stand": p.get("stand", ""), "hap": p.get("hap", "dadel")})
	return Art.Plaat.new(pl.img.get_region(Rect2i(0, 0, pl.img.get_width(), mini(pl.img.get_height(), 1 - pl.dy))), pl.dx, pl.dy)

## Een paar trage glinsteringen op de grijze zee, vier beeldjes. Voetpunt: de einder, helemaal links.
static func glinster(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(270, 32, false, Image.FORMAT_RGBA8)
	for y in range(1, 32):
		for x in 270:
			var s := floori((x + Ruis.heel(y, 7, 3) % 11) / (4.0 + y / 7.0))
			if Ruis.punt(s, y * 4 + (k + s % 3) % 4, 31) < 0.022: img.set_pixel(x, y, Color("#EEF4F7"))
	return Art.Plaat.new(img, 0, 0)
