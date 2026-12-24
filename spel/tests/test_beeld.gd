# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De losse beelden van hoofdstukje 1 (gemaakt door gereedschap/kunst/onderdelen/titel.gd, kijkje.gd, licht.gd, spul.gd en beeld1/web.sh): is alles er, klopt de maat, en
## staat wat telt op het stuk dat op elk scherm te zien is?

func _beeld(pad: String) -> Image:
	var img := Image.new()
	if img.load_png_from_buffer(FileAccess.get_file_as_bytes(pad)) != OK: fout("%s: geen plaatje" % pad)
	return img

func _json(atlas: String) -> Dictionary: return JSON.parse_string(FileAccess.get_file_as_string("res://beeld/%s.json" % atlas))

## Een plaat uit een atlas als losse Image.
func _plaat(atlas: String, naam: String) -> Image:
	var q: Dictionary = _json(atlas)["platen"].get(naam, {})
	if q.is_empty():
		fout("%s: geen plaat '%s'" % [atlas, naam])
		return Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
	return _beeld("res://beeld/%s.png" % atlas).get_region(Rect2i(q["x"], q["y"], q["b"], q["h"]))

func _maat(atlas: String, naam: String, maat: Vector2i) -> void: gelijk(_plaat(atlas, naam).get_size(), maat, "%s: maat van %s" % [atlas, naam])

func test_titel() -> void:
	for n: String in ["dicht", "open"]: _maat("titel", n, Vector2i(270, 600))
	waar(_plaat("titel", "dicht").get_data() != _plaat("titel", "open").get_data(), "open ziet er anders uit dan dicht")
	var d := _json("titel")
	for n: String in ["kier#0", "kier#1", "kier#2", "gloed"]:                                  # ligt over `dicht` heen, op zijn eigen plek
		var q: Dictionary = d["platen"][n]
		waar(Rect2i(0, 0, 270, 600).encloses(Rect2i(q["dx"], q["dy"], q["b"], q["h"])), n + " valt binnen het plaatje")
	for n: String in ["dicht", "nu", "open"]: waar(d["platen"].has("raam#" + n), "raampje " + n)
	var vlak: Dictionary = d["vlak"]
	var zicht := Rect2(0, 120, 270, 360)                                 # meer ziet een staande tablet niet
	var los: Array[Rect2] = []
	for n: String in ["deur", "bord", "stoep", "knop"]: los.append(_vak(vlak[n]))
	gelijk(vlak["raampjes"].size(), 5, "een raampje per hoofdstukje")
	for r: Array in vlak["raampjes"]:
		var v := _vak(r)
		for a: Rect2 in los: waar(a == _vak(vlak["deur"]) or not a.intersects(v), "raampje %s ligt vrij" % v)
		los.append(v)
	for v: Rect2 in los: waar(zicht.encloses(v), "op een tablet te zien: %s" % v)
	waar(_vak(vlak["deur"]).size.x * PixelVak.PX >= 48.0 and _vak(vlak["deur"]).encloses(_vak(vlak["knop"])), "de deur is groot genoeg om aan te tikken, met de knop erin")
	waar(vlak["raampjes"][0][0] > vlak["raampjes"][4][0], "het eerste raampje zit rechts")

func _vak(r: Array) -> Rect2: return Rect2(r[0], r[1], r[2], r[3])

func test_kijkje_en_licht() -> void:
	_maat("kijkje", "plein", Vector2i(270, 360))
	for n: String in ["deur", "slagtand", "vlam"]:
		_maat("licht", n, Vector2i(90, 90))
		var img := _plaat("licht", n)
		gelijk(img.get_pixel(0, 0).a, 0.0, n + ": doorzichtig in de hoek")
		waar(range(90).any(func(i: int) -> bool: return img.get_pixel(i, 45).a > 0.1 and img.get_pixel(i, 45).a < 0.6), n + ": een gloed om de lijnen")

## Wat je door de poort ziet is het plein van hoofdstukje 2 zelf: hetzelfde huis, hetzelfde bankje. Veranderde het plein, draai dan gereedschap/kunst/bak.sh kijkje.
func test_door_de_poort_zie_je_het_echte_plein() -> void:
	var kijk := _plaat("kijkje", "plein")
	var plein: Image = Platen.beeld("plein", "achter").get_image()
	var n := 0
	var zelfde := 0
	for y in range(100, 330, 7): for x in range(40, 232, 7):
		n += 1
		zelfde += int(kijk.get_pixel(x, y).is_equal_approx(plein.get_pixel(x - 26, y - 37)))
	waar(zelfde > n * 0.6, "%d van de %d punten zijn gelijk; op de rest staat iets, zoals Nabil" % [zelfde, n])

func test_spul() -> void:
	for n: String in ["pet", "verf", "thee"]: _maat("spul", "tas/" + n, Vector2i(28, 28))
	_maat("spul", "tas/vak", Vector2i(36, 36))
	_maat("spul", "mic", Vector2i(150, 110))
	var tas := _plaat("spul", "tas/tas")
	for r: Array in _json("spul")["speldjes"]: for q: Vector2 in [_vak(r).position, _vak(r).end - Vector2.ONE]: gelijk(tas.get_pixelv(q).a, 1.0, "een speldje ligt helemaal op de tas")
	for n: String in ["oor", "oor_uit", "groot", "terug", "nogeens", "verder", "geluid", "stil", "sluit", "scherm"]:
		_maat("spul", "knop/" + n, Vector2i(24, 24))
		var img := _plaat("spul", "knop/" + n)
		for y in 24: for x in 24:
			var k := img.get_pixel(x, y)
			if k.a > 0.5 and k.r > 0.7 and k.g < 0.45 and k.b < 0.45: fout("knop/%s heeft rood op (%d, %d)" % [n, x, y])

func test_pagina() -> void:
	for m: int in [192, 512]: gelijk(_beeld("res://web/icoon-%d.png" % m).get_size(), Vector2i(m, m), "icoon")
	var wacht := _beeld("res://web/wacht.png")
	var r: Array = _json("titel")["vlak"]["wacht"]
	gelijk(wacht.get_size(), Vector2i(r[2], r[3]), "het wachtbeeld is zo groot als zijn plek op de titel")
	var dicht := _plaat("titel", "dicht").get_region(Rect2i(r[0], r[1], r[2], r[3]))
	var mis := 0
	for y in range(0, int(r[3]), 3): for x in range(0, int(r[2]), 3):
		var a := wacht.get_pixel(x, y)
		if a.a > 0.5 and absf(a.r - dicht.get_pixel(x, y).r) + absf(a.g - dicht.get_pixel(x, y).g) + absf(a.b - dicht.get_pixel(x, y).b) > 0.12: mis += 1
	waar(mis < 40, "het wachtbeeld gaat zonder sprong over in de titel: %d van de %d punten anders" % [mis, int(r[2] * r[3] / 9)])

func test_klein() -> void:
	var som := 0
	for pad: String in ["beeld/titel", "beeld/kijkje", "beeld/licht", "beeld/spul", "web/icoon-192", "web/icoon-512", "web/wacht"]: som += FileAccess.get_file_as_bytes("res://%s.png" % pad).size()
	waar(som < 250000, "samen onder 250 kB: %d" % som)
