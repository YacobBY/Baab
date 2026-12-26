# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat op de markt los staat, op naam. Hoe het getekend is staat in de bestanden ernaast. De toren is die van het tuinhuis: met het schildpadje een raam lager.
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Toren := preload("res://plekken/tuinhuis/toren.gd")
const Kade := preload("res://plekken/kade/modellen.gd")
const Kraam := preload("res://plekken/markt/kraam.gd")
const Spul := preload("res://plekken/markt/spul.gd")
const Voor := preload("res://plekken/markt/voor.gd")
const Dolfijn := preload("res://beeld1/dolfijn.gd")
const Muis := preload("res://plekken/markt/muis.gd")
const R := preload("res://plekken/markt/rijen.gd")
const Maat := preload("res://plekken/markt/maten.gd")

## Niets: voor wat er pas staat als het verhaal dat zegt.
static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

static func tabel() -> Dictionary:
	return {"niets": niets, "toren": Toren.toren, "zwerm": Toren.Dak.zwerm, "glinster": glinster, "kraam": Kraam.kraam, "luik": Kraam.luik, "scherm": Kraam.scherm, "bord": Kraam.bord, "huisluiken": Kraam.huisluiken,
		"pan": Spul.pan, "vuurtje": Spul.vuurtje, "viskist": Spul.viskist, "doek": Spul.doek, "masker": Spul.masker, "dadels": Spul.dadels, "zakdadels": Spul.zak, "pit": Spul.pit, "kratten": Spul.kratten, "haanbord": Spul.haanbord,
		"mand": Spul.mand, "dana": Dolfijn.springt, "moenier": Muis.moenier, "kraamplankje": Muis.plankje, "meeuw": meeuw, "windmolens": windmolens, "slingers": Spul.slingers, "groente": Voor.groente, "pot": Voor.pot}

## Glinsteringen op het water, vier beeldjes. Voetpunt: de einder, helemaal links.
static func glinster(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(226, 80, false, Image.FORMAT_RGBA8)
	for y in range(2, 80):
		var breed := 3.0 + y / 9.0
		for x in 226:
			var s := floori((x + Ruis.heel(y, 7, 3) % 11) / breed)
			if Ruis.punt(s, y * 4 + (k + s % 3) % 4, 31) < 0.028 + 0.05 * maxf(0.0, 1.0 - absf(x - 200.0) / (16.0 + y * 0.7)): img.set_pixel(x, y, Color(Color("#FFFDF0"), 0.8))
	return Art.Plaat.new(img, 0, 0)

## De meeuw van de kade, in de vlucht: naar links omlaag, en met een vis in haar snavel naar rechts weer weg.
const VISJE := [".oo....o", "oabooooa", "owbbbbbo", ".obbbboa", "..ooo..o"]
static func meeuw(p := {}) -> Art.Plaat:
	var vis: bool = p.get("vis", false)
	var pl := Kade.meeuw({"doet": "vlieg" + str(p.get("vlieg", "A")), "kijkt": 0 if vis else 3})
	if not vis: return pl
	const RAND := 8
	var img := Image.create_empty(pl.img.get_width() + RAND * 2, pl.img.get_height() + RAND * 2, false, Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(RAND, RAND))
	# haar snavel is het geel dat het verst naar rechts zit: daar hangt de vis dwars in
	var punt := Vector2i.ZERO
	for y in pl.img.get_height(): for x in pl.img.get_width():
		var k := pl.img.get_pixel(x, y)
		if k.a > 0.9 and k.r > 0.85 and k.g > 0.5 and k.b < 0.5 and x > punt.x: punt = Vector2i(x, y)
	var kl := {"o": R.VIS[6], "a": R.VIS[4], "b": R.VIS[2], "w": R.VIS[8]}
	for j in VISJE.size(): for i in VISJE[j].length():
		if kl.has(VISJE[j][i]): img.set_pixelv(punt + Vector2i(RAND - 4 + i, RAND - 1 + j), kl[VISJE[j][i]])
	return Art.Plaat.new(img, pl.dx - RAND, pl.dy - RAND)

## Twee windmolens aan de overkant, heel ver weg. Ze draaien rustig: zes beeldjes, en dan staat er weer een wiek waar de vorige was. Voetpunt: onder de linker, op de einder.
static func windmolens(p := {}) -> Art.Plaat:
	const B := 34
	const H := 26
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	for q: Array in [[9, 14, 6.4, 0.0], [24, 11, 5.2, 0.9]]:
		for y in range(H - int(q[1]), H): img.set_pixel(q[0], y, Color("#E4EBEC") if y < H - 4 else Color("#CFDADD"))
		var m := Vector2(q[0] + 0.5, H - float(q[1]) + 0.5)
		for w in 3:
			var r := Vector2.from_angle(-PI / 2.0 + float(q[3]) + TAU * w / 3.0 + TAU / 3.0 * int(p.get("beeld", 0)) / 6.0)
			for i in range(1, int(float(q[2]) * 2.0)):
				var k := Vector2i((m + r * i * 0.5).floor())
				if Rect2i(0, 0, B, H).has_point(k): img.set_pixelv(k, Color("#FFFFFF"))
		img.set_pixelv(Vector2i(m.floor()), Color("#C3D0D6"))
	return Art.Plaat.new(img, -9, -H + 1)
