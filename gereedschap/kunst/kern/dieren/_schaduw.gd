# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De schaduwdans op de stadsmuur, in de laatste nacht (docs/VERHAAL-7.md, hoofdstukje 5, stap 5). onderdelen/figuren20.gd zet ze in spel/beeld/figuren20. Vraag ze gewoon bij `figuren`: schaduw/<wie>#0 tot #3.
## Iedereen uit alle zeven verhalen, als silhouet, anderhalf keer zo groot als in het echt. #0 en #1 zijn twee passen van de dans, #2 en #3 dezelfde in spiegelbeeld: 0 1 2 3 om en om, op de maat, en ze dansen. (0, 0) = de vloer, midden onder hen.
## Een kleur, zonder doorzichtigheid (KLEUR): zet zelf modulate.a op ongeveer 0.55, en zet er drie tot vijf tegelijk op de muur, zo groot als je wilt.
## De platen komen van de dieren zelf (kern/dieren/): verandert er een, bak dit dan opnieuw. Wie erbij komt krijgt een regel in WIE.
const Art := preload("res://kern/art.gd")
const Dier := preload("res://kern/dier.gd")
const KLEUR := Color("#2B2146")
const MAAT := 1.5
## naam -> [dier, pas A, pas B, 1 = van opzij, zoals je hem van achteren tekent: dan zie je zijn hals en zijn schild]
const WIE := {
	"jij": ["konijn@zwemvest", "juichA", "wuifB"], "stip": ["stip", "juichA", "kwispelB"], "baba": ["baba", "juichA", "wuifB"], "nabil": ["nabil", "leest", "juichA", 1],
	"rana": ["rana", "juichA", "juichB"], "noera": ["noera", "juichA", "juichB"], "yara": ["yara", "juichB", "juichA"], "tuinman": ["tuinman@gieter", "gietA", "wuifA", 1],
	"haan": ["haan", "juichA", "wuifB"], "leeuw": ["leeuw@deur", "wuifA", "wuifB"], "beer": ["beer", "juichA", "wuifB"], "wasbeer": ["wasbeer@heel", "blijA", "wuifB", 1],
	"bakker": ["bakker@heel", "juichA", "wuifB"], "goudsmid": ["goudsmid@hoopje", "wuifA", "wuifB"], "qamar": ["ooievaar", "klepperA", "juichB"], "hondje": ["hondje", "blijA", "kwispeltB"], "wachter": ["wachter@bril", "juichA", "wuifB", 1], "oma": ["oma", "blijA", "wuifB"],
}

## Alle platen: naam -> Plaat. Elk dier rekent op een eigen kern: samen duurt het een tel of tien.
static func alle() -> Dictionary:
	var namen := WIE.keys()
	var uit: Array = []
	uit.resize(namen.size())
	var dieren := namen.map(func(wie: String) -> RefCounted: return _dier(WIE[wie][0], MAAT))      # laden doen we hier: dat mag niet op zes kernen tegelijk
	var hondje := _dier("hondje", MAAT * 0.9)
	var een := func(n: int) -> void:
		var wie: String = namen[n]
		var d: RefCounted = dieren[n]
		var hond: RefCounted = hondje if wie == "nabil" else null
		uit[n] = range(4).map(func(i: int) -> Art.Plaat:
			var pl := _vlek(d, WIE[wie][1 + i % 2], (0 if i < 2 else 3) if WIE[wie].size() < 4 else (1 if i < 2 else 2))
			return pl if hond == null else _met_hond(pl, _vlek(hond, ["zit", "blaftA"][i % 2], 1 if i < 2 else 2), i))
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(een, namen.size(), 6))
	var platen := {}
	for n in namen.size(): for i in 4: platen["schaduw/%s#%d" % [namen[n], i]] = uit[n][i]
	return platen

static func _dier(id: String, maat: float) -> RefCounted:
	var d = Dier.laad(id)
	d.groot *= maat
	return d

## Een dier als een vlek van een kleur, `maat` keer zo groot. Het wordt opnieuw gerekend, en niet opgeblazen: zo blijft de rand glad.
static func silhouet(id: String, houding: String, rot: int, maat: float) -> Art.Plaat: return _vlek(_dier(id, maat), houding, rot)

static func _vlek(d: RefCounted, houding: String, rot: int) -> Art.Plaat:
	if not houding in d.houdingen(): push_error("%s heeft geen %s" % [d.id, houding])
	var pl: Art.Plaat = d.plaat(houding, rot)
	var img := pl.img.duplicate() as Image
	img.convert(Image.FORMAT_RGBA8)
	for y in img.get_height(): for x in img.get_width(): img.set_pixel(x, y, KLEUR if img.get_pixel(x, y).a > 0.5 else Color(0, 0, 0, 0))
	return Art.Plaat.new(img, pl.dx, pl.dy)

## Het hondje op de kop van Nabil: op het hoogste punt van zijn pet.
static func _met_hond(pl: Art.Plaat, h: Art.Plaat, i: int) -> Art.Plaat:
	var top := Vector2i.ZERO
	for y in pl.img.get_height():
		for x in range(roundi(pl.img.get_width() * (0.36 if i < 2 else 0.44)), roundi(pl.img.get_width() * (0.56 if i < 2 else 0.64))): if pl.img.get_pixel(x, y).a > 0.5: top = Vector2i(x + pl.dx, y + pl.dy); break
		if top != Vector2i.ZERO: break
	var plek := Rect2i(top.x + h.dx, top.y + h.dy + 5, h.img.get_width(), h.img.get_height())
	var om := Rect2i(pl.dx, pl.dy, pl.img.get_width(), pl.img.get_height()).merge(plek)
	var img := Image.create_empty(om.size.x, om.size.y, false, Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(pl.dx, pl.dy) - om.position)
	img.blend_rect(h.img, Rect2i(Vector2i.ZERO, h.img.get_size()), plek.position - om.position)
	return Art.Plaat.new(img, om.position.x, om.position.y)
