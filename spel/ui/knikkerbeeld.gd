# SPDX-License-Identifier: GPL-3.0-or-later
class_name KnikkerBeeld
extends RefCounted
## Hoe de knikker, het gaatje en de pan van de knikkerbaan eruitzien (ui/knikkervlak.gd). Alles in kunstpixels, en elk plaatje wordt een keer gemaakt.
##   KnikkerBeeld.knikker(12, 3)      een glazen knikker van straal 12, een stukje gerold (0 tot FASEN)      KnikkerBeeld.gaatje(17)      KnikkerBeeld.pan()

const FASEN := 10
const GLAS := {"rand": Color("1c4a63"), "diep": Color("2b7c9c"), "vol": Color("3fa7c4"), "licht": Color("a8e6ee"), "sliert": Color("fff6dc"), "geel": Color("ffcf5c")}
const HOUT := {"rand": Color("c4955f"), "schaduw": Color("2a1814"), "bodem": Color("4d3024"), "licht": Color("7a5036")}
const KOPER := {"rand": Color("4a2320"), "diep": Color("a34f30"), "vol": Color("d9793f"), "licht": Color("f7b878"), "binnen": Color("6e3426"), "steel": Color("6a4630")}
const PAN_BREED := 58
const PAN_HOOG := 21

static var _kas := {}
static func _een_keer(sleutel: String, maak: Callable) -> ImageTexture:
	if not _kas.has(sleutel): _kas[sleutel] = ImageTexture.create_from_image(maak.call())
	return _kas[sleutel]

## Een glazen bol met een sliert erin, die meedraait: daaraan zie je dat hij rolt.
static func knikker(r: int, fase: int) -> ImageTexture:
	fase = posmod(fase, FASEN)
	return _een_keer("knikker %d %d" % [r, fase], func() -> Image:
		var b := Image.create_empty(r * 2 + 1, r * 2 + 1, false, Image.FORMAT_RGBA8)
		var hoek := fase * TAU / FASEN
		for y in range(-r, r + 1): for x in range(-r, r + 1):
			var d := Vector2(x, y).length() / (r + 0.35)
			if d > 1.0: continue
			var z := sqrt(1.0 - d * d)
			var q := Vector3(x, y, z * r).normalized().rotated(Vector3(0.8, 0.6, 0.0).normalized(), hoek)
			var om := atan2(q.z, q.x) + q.y * 1.6            # de sliert loopt schuin om de bol
			var strook := absf(wrapf(om, -PI / 2.0, PI / 2.0))
			var licht := Vector2(x + r * 0.4, y + r * 0.42).length() / r
			var kleur: Color = GLAS["rand"] if d > 1.0 - 1.1 / r else GLAS["sliert"] if strook < 0.24 else GLAS["geel"] if strook < 0.42 else GLAS["diep"] if licht > 1.0 else GLAS["vol"]
			if licht < 0.2 and r > 5: kleur = Color.WHITE
			elif d <= 1.0 - 1.1 / r and licht < 0.42 and strook >= 0.42: kleur = GLAS["licht"]
			b.set_pixel(x + r, y + r, kleur)
		return b)

static func schaduw(r: int) -> ImageTexture: return _een_keer("schaduw %d" % r, func() -> Image: return Schrift.schijf(r, Color(0.08, 0.04, 0.05, 0.42)))

## Een rond gaatje in het hout: linksboven de schaduw van de rand, rechtsonder een sikkel licht.
static func gaatje(r: int) -> ImageTexture:
	return _een_keer("gaatje %d" % r, func() -> Image:
		var b := Image.create_empty(r * 2 + 3, r * 2 + 3, false, Image.FORMAT_RGBA8)
		for y in b.get_height(): for x in b.get_width():
			var p := Vector2(x - r - 1, y - r - 1)
			if p.length() > r + 1.4: continue
			var schuin := (p + Vector2(0.10, 0.16) * r).length()
			b.set_pixel(x, y, HOUT["rand"] if p.length() > r + 0.4 else HOUT["licht"] if schuin > r * 0.98 else HOUT["bodem"] if schuin > r * 0.84 else HOUT["schaduw"])
		return b)

## De koperen pan onder de plank, met zijn steel naar opzij. Een knikker die erin ligt steekt er een stukje boven uit: de pan staat dus ervoor.
static func pan() -> ImageTexture:
	return _een_keer("pan", func() -> Image:
		var b := Image.create_empty(PAN_BREED, PAN_HOOG, false, Image.FORMAT_RGBA8)
		b.fill_rect(Rect2i(40, 5, 18, 5), KOPER["rand"])
		b.fill_rect(Rect2i(40, 6, 17, 3), KOPER["steel"])
		for y in range(3, PAN_HOOG):
			var in_: int = 0 if y < 15 else [1, 1, 2, 3, 4, 6][y - 15]
			for x in range(in_, 44 - in_):
				var rand: bool = x == in_ or x == 43 - in_ or y == 3 or y == PAN_HOOG - 1
				b.set_pixel(x, y, KOPER["rand"] if rand else KOPER["licht"] if y in [4, 5] or x - in_ in [5, 6] and y < 16 else KOPER["diep"] if x > 35 - in_ or y > 16 else KOPER["vol"])
		return b)
