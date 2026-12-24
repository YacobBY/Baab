# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Voor het dak: het theeblad met twee glazen, en het briefje uit de toren. Werkt als beeld1/spullen.gd: een regel in MATEN en een functie die zo heet.
##   theeblad       50 x 40   de vorm van ت: een ondiep blad met twee opgekrulde einden, en twee glazen erop
##   briefje        92 x 68   het briefje van dichtbij, met drie doffe vormen. In de tas heet het tas/briefje
##   papiertje#0..3 16 x 14   zo dwarrelt het uit de toren
const Penseel := preload("res://tas/penseel.gd")
const Palet := preload("res://kern/palet.gd")

const MATEN := {"theeblad": [50, 40], "briefje": [92, 68], "papiertje#0": [16, 14], "papiertje#1": [16, 14], "papiertje#2": [16, 14], "papiertje#3": [16, 14]}
const DOF: Array = [Color("#AAA2BD"), Color("#8D84A3"), Color("#746A8C"), Color("#54486A")]      ## de doffe letters van het spel (kern/schrift.gd, STIJL)
const PAPIER: Array = Palet.PLEISTER
const KOPER: Array = [Color("#FFF6DC"), Color("#FFDDB0"), Color("#FBBB85"), Color("#EC9866"), Color("#D17853"), Color("#AF5E49"), Color("#8B4A43")]      ## het koper van het dak (plekken/dak/rijen.gd): daar staat hetzelfde blad

static func maak(naam: String) -> Image:
	var m: Array = MATEN[naam]
	var t := Penseel.new(m[0], m[1])
	var q := naam.split("#")
	if q.size() > 1: load("res://beeld1/dakspul.gd").call(q[0], t, int(q[1]))
	else: load("res://beeld1/dakspul.gd").call(naam, t)
	var img := t.klaar()
	if naam == "theeblad": _damp(img)
	return img

## Damp heeft geen rand: losse punten boven elk glas, naar boven toe zachter.
static func _damp(img: Image) -> void:
	for x: int in [16, 21, 30, 35]:
		var laag := 10 if x in [16, 30] else 9
		for i in 9: if laag - i >= 0: img.set_pixel(x + [0, 0, 1, 1, 1, 0, 0, -1, -1][(i + laag) % 9], laag - i, Color(1, 1, 1, 0.85 - i * 0.08))

static func theeblad(t: Penseel) -> void:
	t.ov(25, 29.6, 21.6, 5.0, KOPER, {"toon": 5})
	t.ov(25, 29.2, 19.4, 3.6, KOPER, {"toon": 4, "lijn": false, "glad": true})
	for x: float in [18.4, 32.0]: _glas(t, x)
	t.vh([[1.0, 27.0], [1.4, 21.4], [3.8, 17.6], [6.0, 18.4], [4.4, 22.6], [4.8, 27.4], [8.4, 31.0], [15.0, 33.2], [25.0, 34.0], [35.0, 33.2], [41.8, 31.0], [44.6, 27.0], [43.6, 21.6], [45.6, 15.6], [48.2, 19.6], [48.8, 26.0], [46.8, 32.0], [41.6, 36.6], [33.0, 38.8], [17.0, 38.8], [8.2, 36.6], [2.8, 32.4]], KOPER, {"toon": 2})
	t.st([[8.0, 34.6], [16.0, 36.6], [25.0, 37.0]], 1.0, [KOPER[0]], {"op": true, "glad": true})

## Een glas thee op een voetje, met een gouden rand en een blaadje munt.
static func _glas(t: Penseel, x: float) -> void:
	t.vh([[x - 5.8, 12.6], [x + 5.8, 12.6], [x + 4.2, 20.0], [x + 5.2, 25.4], [x + 3.8, 30.2], [x - 3.8, 30.2], [x - 5.2, 25.4], [x - 4.2, 20.0]], Palet.WATER, {"toon": 0})
	t.vh([[x - 5.0, 15.6], [x + 5.0, 15.6], [x + 3.4, 20.2], [x + 4.4, 25.4], [x + 3.2, 28.4], [x - 3.2, 28.4], [x - 4.4, 25.4], [x - 3.4, 20.2]], Palet.HERFST, {"toon": 3, "lijn": false})
	t.st([[x + 3.0, 16.6], [x + 2.2, 20.0], [x + 3.0, 24.6]], 1.2, [Palet.HERFST[1]], {"op": true, "glad": true})
	t.vh([[x - 3.6, 15.4], [x - 1.6, 13.4], [x + 1.4, 14.2], [x + 0.4, 16.8]], Palet.LOOF, {"toon": 3, "lijn": false})
	t.st([[x - 5.4, 12.8], [x + 5.4, 12.8]], 1.2, [Palet.GEEL[2]], {"op": true, "glad": true})

## De lijnen van ضَوْء (woorden.tsv: licht) zonder lichtje en zonder tekens, langs het lettertype van de borden gelegd: ص, و en ء. In 181 x 81 punten.
const LIJNEN := [
	[[131, 33], [141, 21], [153, 12], [166, 8], [175, 12], [175, 21], [165, 30], [149, 36], [131, 38], [113, 38], [98, 38], [84, 38]],
	[[113, 38], [112, 30], [112, 24]],
	[[84, 38], [84, 26], [79, 15], [73, 15], [68, 26], [68, 34], [75, 38], [84, 38], [82, 50], [74, 62], [62, 70], [50, 71], [41, 68]],
	[[29, 23], [27, 14], [19, 13], [10, 21], [7, 30], [11, 38], [20, 40], [31, 38], [41, 33]],
	[[36, 42], [20, 49], [5, 57]]]

static func briefje(t: Penseel) -> void:
	t.vh([[4, 9], [30, 6], [47, 7], [84, 3], [88, 34], [87.4, 55], [76, 64], [46, 62], [7, 65], [5, 38]], PAPIER, {"toon": 0})
	t.vh([[87.4, 55], [76, 64], [75, 53.6]], PAPIER, {"toon": 3})
	t.st([[46.4, 8], [48.4, 34], [46.4, 61]], 1.4, [PAPIER[2]], {"op": true, "glad": true})
	t.st([[6, 36.6], [48, 34.2], [87, 33.6]], 1.4, [PAPIER[2]], {"op": true, "glad": true})
	for l: Array in LIJNEN: t.slinger(l.map(func(q: Array) -> Array: return [13.0 + q[0] * 0.37, 21.0 + q[1] * 0.37]), 3.6, DOF, {"toon": 1, "lijn": false})

## Een velletje dat valt: plat, schuin, op zijn kant, en weer schuin.
static func papiertje(t: Penseel, k: int) -> void:
	t.vh([[[1.6, 5.4], [13.6, 3.4], [14.6, 9.4], [2.6, 11.4]], [[2.6, 9.6], [11.4, 3.0], [14.4, 5.0], [5.4, 11.8]], [[1.6, 7.6], [7.6, 6.0], [14.4, 7.2], [14.2, 8.8], [7.8, 7.8], [1.8, 9.4]], [[1.6, 5.0], [4.6, 3.0], [13.4, 9.6], [10.4, 11.8]]][k], PAPIER, {"toon": 0})
	if k == 0: t.st([[5.0, 8.4], [11.4, 7.2]], 1.1, [DOF[1]], {"op": true, "glad": true})
