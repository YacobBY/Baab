# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De beer van verhaal 4 (gereedschap/kunst/kern/dieren/beer.gd en beer@*.gd): kan hij alles wat hoofdstukje 2 en 3 vragen, past hij op de vloer voor zijn bed, in dat bed en op de krukken,
## blijft het bordje van de kruk vrij, en zie je dat hij slaapt, praat, zijn neus dichtknijpt en zijn tong tussen zijn tanden heeft?
const Beest := preload("res://schermen/wereld/dier.gd")

const GEWOON := ["rust", "knipper", "kijk", "zit", "slaaptA", "slaaptB", "blijA", "blijB", "sip", "schrikA", "schrikB", "juichA", "juichB", "praatA", "praatB", "wijs", "wuifA", "wuifB",
	"loopA", "loopM", "loopB", "hap1", "hap2", "slaapt", "blij", "schrik", "juich", "praat", "wuif", "hap"]
## Wat het verhaal van hem vraagt, per plek waar hij is.
const KAN := {
	"beer": ["gaaptA", "gaaptB", "zuchtA", "zuchtB", "knikA", "knikB", "neus", "neus_praatA", "neus_praatB", "streng", "streng_praatA", "streng_praatB", "streng_neus", "streng_neus_praatA", "streng_neus_praatB", "zon", "zon_praatA", "zon_praatB"],
	"beer@vloer": ["rust", "zit", "knipper", "kijk", "praat", "praatA", "praatB", "blijA", "blijB", "sip", "schrikA", "schrikB", "gaaptA", "gaaptB", "zuchtA", "zuchtB", "knikA", "knikB", "thA", "thB", "likA", "likB", "ijs", "ijs_knipper", "ijs_praatA", "ijs_praatB", "slaaptA", "slaaptB", "wijs"],
	"beer@kussen": ["rust", "knipper", "kijk", "zakt", "oog", "oog_knipper", "oog_praatA", "oog_praatB", "oog_blij", "praatA", "praatB", "praat", "knikA", "knikB"],
	"beer@bed": ["rust", "snurkA", "snurkB", "slaaptA", "slaaptB", "wakker", "wakker_praatA", "wakker_praatB", "praatA", "praatB", "praat", "knipper"],
	"beer@overeind": ["rust", "knipper", "kijk", "praatA", "praatB", "praat", "neus", "neus_praatA", "neus_praatB", "sip", "schrikA", "gaaptA"],
	"beer@sloffen": ["rust", "knipper", "kijk", "praatA", "praatB", "praat", "zon", "zon_praatA", "zon_praatB", "loopA", "loopM", "loopB"],
	"beer@kruk": ["rust", "knipper", "kijk", "praatA", "praatB", "praat", "sip"],
	"beer@krukken": ["rust", "knipper", "kijk", "praatA", "praatB", "praat", "blijA", "blijB", "thA", "thB", "likA", "likB", "ijs", "ijs_knipper", "ijs_praatA", "ijs_praatB", "slaaptA", "slaaptB", "wijs", "wuifA"],
}
const GEVOEL := ["neutraal", "blij", "sip", "schrik", "denkt", "boos", "lacht", "slaap", "th", "neus"]
const OOG := Color("#46332E")
const TONG_ := Color("#EE93A0")
const TAND := Color("#FFFDF4")

static var _vel := {}

func _lees(pad: String) -> Array:
	if not _vel.has(pad):
		var img := Image.new()
		if img.load_png_from_buffer(FileAccess.get_file_as_bytes("res://beeld/%s.png" % pad)) != OK: fout(pad + ": geen plaatje")
		img.convert(Image.FORMAT_RGBA8)
		_vel[pad] = [img, JSON.parse_string(FileAccess.get_file_as_string("res://beeld/%s.json" % pad))]
	return _vel[pad]

## beer@vloer en beer@sloffen staan in het vel van beer zelf.
func _bij(wie: String) -> Array: return _lees("dieren/" + (wie if FileAccess.file_exists("res://beeld/dieren/%s.json" % wie) else "beer"))
func _q(wie: String, h: String, r := 0) -> Dictionary: return _bij(wie)[1]["platen"].get("%s/%s/%d" % [wie, h, r], {})
func _vak(wie: String, h: String, r := 0) -> Rect2i:
	var q := _q(wie, h, r)
	if q.is_empty(): fout("%s/%s/%d is er niet" % [wie, h, r]); return Rect2i()
	return Rect2i(q["dx"], q["dy"], q["b"], q["h"])
func _plaat(wie: String, h: String, r := 0) -> Image:
	var q := _q(wie, h, r)
	return (_bij(wie)[0] as Image).get_region(Rect2i(q["x"], q["y"], q["b"], q["h"])) if not q.is_empty() else Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)

static func _is(a: Color, b: Color, af := 0.02) -> bool: return a.a > 0.5 and absf(a.r - b.r) < af and absf(a.g - b.g) < af and absf(a.b - b.b) < af
func _tel(img: Image, k: Color) -> int:
	var n := 0
	for y in img.get_height(): for x in img.get_width(): if _is(img.get_pixel(x, y), k): n += 1
	return n

# ------------------------------------------------------------------ de houdingen

func test_elke_houding() -> void:
	for h: String in GEWOON: for r in 4 if h != "zit" else 1: waar(not _q("beer", h, r).is_empty(), "beer/%s van kant %d" % [h, r])
	for wie: String in KAN: for h: String in KAN[wie]: for r: int in [0, 3]: waar(not _q(wie, h, r).is_empty(), "%s/%s van kant %d" % [wie, h, r])
	for h: String in ["rust", "loopA", "loopM", "loopB", "praatA"]: for r in 4: waar(not _q("beer@sloffen", h, r).is_empty(), "op zijn sloffen loopt hij alle kanten op: %s %d" % [h, r])
	for p: Array in [["beer", "loopA", "loopB"], ["beer", "praatA", "praatB"], ["beer", "rust", "kijk"], ["beer", "rust", "knipper"], ["beer", "streng", "streng_neus"], ["beer@vloer", "likA", "likB"], ["beer@vloer", "thA", "thB"],
			["beer@kussen", "rust", "oog"], ["beer@kussen", "rust", "zakt"], ["beer@kussen", "oog_praatA", "oog_praatB"], ["beer@bed", "snurkA", "snurkB"], ["beer@bed", "rust", "wakker"], ["beer@bed", "wakker_praatA", "wakker_praatB"],
			["beer@overeind", "rust", "neus"], ["beer@overeind", "neus_praatA", "neus_praatB"], ["beer@kruk", "praatA", "praatB"], ["beer@krukken", "praatA", "praatB"], ["beer@krukken", "zuchtA", "zuchtB"]]:
		waar(_plaat(p[0], p[1]).get_data() != _plaat(p[0], p[2]).get_data(), "%s: %s en %s verschillen" % p)

## Heel groot, maar hij past: naast jou en Stip op een telefoon, voor zijn bed, erin, en op de krukken zonder voor de wasbeer te komen.
func test_maten() -> void:
	var konijn: Dictionary = _lees("dieren/konijn")[1]["platen"]["konijn/rust/0"]
	for r in 4:
		var v := _vak("beer", "rust", r)
		waar(v.size.x <= 66 and v.size.y <= 82, "staand is hij %s van kant %d" % [v.size, r])
		waar(v.size.y > konijn["h"] + 12 and v.size.x > konijn["b"] + 4, "en toch veel groter dan jij: %s" % v.size)
		waar(v.end.y >= 2 and v.end.y <= 14, "hij staat op de grond: %d" % v.end.y)
	for h: String in KAN["beer@vloer"]:
		var v := _vak("beer@vloer", h)
		waar(v.size.x <= 88 and v.position.y >= -80, "op de vloer: %s %s" % [h, v])
	for h: String in KAN["beer@kussen"]:
		var v := _vak("beer@kussen", h)
		waar(v.size.x <= 88 and v.size.y <= 100, "met zijn kussen: %s %s" % [h, v.size])
	for h: String in KAN["beer@bed"]:
		var v := _vak("beer@bed", h)
		waar(v.size.x <= 60 and v.position.y >= -44, "in bed blijft hij onder het bord: %s %s" % [h, v])
	for h: String in KAN["beer@overeind"]:
		var v := _vak("beer@overeind", h)
		waar(v.size.x <= 78 and v.position.y >= -76, "rechtop in bed: %s %s" % [h, v])
	for wie: String in ["beer@kruk", "beer@krukken"]:
		for h: String in KAN[wie]:
			if h in ["wijs", "wuifA"]: continue
			var v := _vak(wie, h)
			waar(v.size.x <= 86 and v.position.y >= -68, "%s: %s %s" % [wie, h, v])

## Onder de zitting hangt het bordje dat het kind leest: 30 breed, vanaf vier rijen onder de zitting. Zijn benen steken ernaast of erboven, nooit ervoor. (De plek zegt waar hij zit: 10 en 19 links van het midden van die kruk.)
func test_het_bordje_van_de_kruk_blijft_vrij() -> void:
	for q: Array in [["beer@kruk", 10], ["beer@krukken", 19]]:
		for h: String in KAN[q[0]]:
			var v := _vak(q[0], h)
			var img := _plaat(q[0], h)
			var n := 0
			for y in range(maxi(5, v.position.y), v.end.y): for x in range(q[1] - 15, q[1] + 15):
				if v.has_point(Vector2i(x, y)) and img.get_pixel(x - v.position.x, y - v.position.y).a > 0.5: n += 1
			waar(n <= 6, "%s/%s: %d beeldpunten van hem voor het bordje" % [q[0], h, n])

# ------------------------------------------------------------------ wat je ziet

func test_zijn_gezicht() -> void:
	for wie: String in ["beer", "beer@vloer", "beer@overeind", "beer@sloffen", "beer@kruk", "beer@krukken"]:
		for h: String in ["rust", "praatA", "praatB"]: waar(_tel(_plaat(wie, h), OOG) >= 14, "%s/%s heeft ogen: %d" % [wie, h, _tel(_plaat(wie, h), OOG)])
	gelijk(_tel(_plaat("beer", "rust", 1), OOG), 0, "geen ogen in zijn achterhoofd")
	gelijk(_tel(_plaat("beer@kussen", "rust"), OOG), 0, "onder zijn kussen zie je zijn ogen niet")
	var een := _tel(_plaat("beer@kussen", "oog"), Color.WHITE)
	waar(_tel(_plaat("beer@kussen", "oog"), OOG) >= 8, "en dan komt er een oog onderuit: %d" % een)
	for wie: String in ["beer@vloer", "beer@krukken"]: for h: String in ["thA", "thB", "likA"]:
		waar(_tel(_plaat(wie, h), TAND) >= 4 and _tel(_plaat(wie, h), TONG_) >= 6, "%s/%s: zijn tong zit tussen zijn tanden (%d wit, %d roze)" % [wie, h, _tel(_plaat(wie, h), TAND), _tel(_plaat(wie, h), TONG_)])
	for h: String in ["snurkA", "snurkB"]: waar(_tel(_plaat("beer@bed", h), TONG_) >= 3, "hij snurkt met zijn tong: %s %d" % [h, _tel(_plaat("beer@bed", h), TONG_)])
	gelijk(_tel(_plaat("beer@bed", "snurkA"), Color.WHITE), 0, "met zijn ogen dicht")

func test_portret() -> void:
	for wie: String in ["beer", "beer@kussen"]:
		var alle := {}
		for g: String in GEVOEL if wie == "beer" else GEVOEL.slice(0, 7):
			for m: String in ["0", "1", "2", "dicht"]:
				var q: Dictionary = _lees("portretten/" + wie)[1]["platen"].get("%s/%s/%s" % [wie, g, m], {})
				waar(not q.is_empty(), "%s: portret %s %s" % [wie, g, m])
				if q.is_empty(): continue
				gelijk(Vector2i(q["b"], q["h"]), Vector2i(88, 97), "%s %s" % [g, m])
				if m in ["0", "2"]:
					var s := (_lees("portretten/" + wie)[0] as Image).get_region(Rect2i(q["x"], q["y"], 88, 97)).get_data()
					waar(not alle.has(s), "%s: %s/%s is hetzelfde als %s" % [wie, g, m, alle.get(s, "")])
					alle[s] = g + "/" + m

# ------------------------------------------------------------------ in het spel

func test_in_de_wereld() -> void:
	var h := await hoofd()
	var w: Scherm = await h.ga("wereld", {"plek": "kade"}.merged(Reis.SPELERS))
	gelijk(PratendPortret.portret("beer"), "beer", "hij heeft een eigen portret")
	gelijk(PratendPortret.portret("beer@kussen"), "beer@kussen", "en een met zijn kussen")
	gelijk(PratendPortret.portret("beer@krukken"), "", "op zijn krukken is hij voor de ballon gewoon de beer: die naam staat niet bij de figuren")
	for wie: String in KAN:
		var n: Node2D = w.zet_dier({"id": "beer", "plaat": wie, "staplek": "midden"})
		gelijk(n.atlas(), wie, wie + ": hij staat er zo")
		n.houding = "praat"
		waar(n.beeld() in ["praatA", "praatB"], "%s praat: %s" % [wie, n.beeld()])
		n.houding = ""
		for k in 4:                                                                      # welke kant het verhaal hem ook op laat kijken: er is een plaat, en je ziet zijn gezicht
			n.kijkt = k
			n.houding = "knipper"
			n.houding = ""
			waar(Platen.heeft("dieren", "%s/%s/%d" % [n.atlas(), n.beeld(), n.kant()]), "%s kijkt %d: plaat %s/%d" % [wie, k, n.beeld(), n.kant()])
			if wie in ["beer@bed", "beer@kruk", "beer@krukken"]: gelijk(n.kant(), 0, wie + " draait niet om")
		n.kijkt = 0
		waar(n.vlak().encloses(n.gezicht().grow(-4)), "%s: het spel weet waar zijn ogen zijn: %s in %s" % [wie, n.gezicht(), n.vlak()])
	var bed: Node2D = w.zet_dier({"id": "beer", "plaat": "beer@bed", "staplek": "midden"})
	bed.houding = "snurk"
	waar(bed.beeld() in ["snurkA", "snurkB"], "snurken gaat om en om: " + bed.beeld())
	var zit: Node2D = w.zet_dier({"id": "beer", "plaat": "beer@krukken", "staplek": "midden"})
	waar(not zit.mag_wippen(), "op een kruk wipt hij niet op")
	waar(zit.heeft("ijs_praatA"), "hij kan praten met zijn ijsje in zijn poot")
	ruim_op()
