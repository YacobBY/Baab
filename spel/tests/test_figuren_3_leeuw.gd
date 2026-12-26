# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
## De leeuw van verhaal 3 (gereedschap/kunst/kern/dieren/leeuw.gd, leeuw@deur.gd en leeuw@ogen.gd): kan hij alles wat het verhaal vraagt, praat hij in elke houding, staat hij netjes achter zijn
## balie, en gaan zijn ogen in het donker precies over in zijn gezicht?

const GEWOON := ["rust", "knipper", "kijk", "slaaptA", "slaaptB", "blijA", "blijB", "sip", "schrikA", "schrikB", "juichA", "juichB", "praatA", "praatB", "wijs", "wuifA", "wuifB", "hap1", "hap2",
	"slaapt", "blij", "schrik", "juich", "praat", "wuif", "hap"]
const EIGEN := ["sst", "wijs_op", "waaitA", "waaitB", "schrijftA", "schrijftB", "gaaptA", "gaaptB", "buigt", "buigt_blij", "tiktA", "tiktB", "pen", "om", "duikt", "slaapt_oog", "in_trommel", "reikt", "reikt_koek", "geeft", "kaartje", "ik", "denkt", "gooitA", "gooitB", "bladertA", "bladertB", "dadelA", "dadelB", "geeft_dadel"]
## Hierin praat hij ook: <houding>_praatA en _praatB.
const PRAAT := ["sst", "wijs", "wijs_op", "schrijft", "buigt", "buigt_blij", "reikt", "kaartje", "pen", "blij", "sip", "in_trommel", "ik", "denkt", "geeft", "geeft_dadel"]
const DEUR := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "wuifA", "wuifB", "sst", "sst_praatA", "sst_praatB", "wenkA", "wenkB", "donker"]
const OGEN := ["rust", "knipper", "kijk", "laag", "hoog", "praatA", "praatB", "kijk_praatA", "kijk_praatB", "laag_praatA", "laag_praatB", "blij", "groot", "smal", "dicht"]
const GEVOEL := ["neutraal", "blij", "sip", "schrik", "denkt", "boos", "lacht", "slaap", "sst"]
const GOUD := Color("#F2B63A")            ## zijn ogen, ook als het licht is
const VEST := Color("#4E9CA0")

static var _vel := {}

func _lees(pad: String) -> Array:
	if not _vel.has(pad):
		var img := Image.new()
		if img.load_png_from_buffer(FileAccess.get_file_as_bytes("res://beeld/%s.png" % pad)) != OK: fout(pad + ": geen plaatje")
		img.convert(Image.FORMAT_RGBA8)
		_vel[pad] = [img, JSON.parse_string(FileAccess.get_file_as_string("res://beeld/%s.json" % pad))]
	return _vel[pad]

func _heeft(wie: String, houding: String, kant := 0) -> bool: return _lees("dieren/" + wie)[1]["platen"].has("%s/%s/%d" % [wie, houding, kant])

func _plaat(vel: String, naam: String) -> Image:
	var q: Dictionary = _lees(vel)[1]["platen"].get(naam, {})
	if not q.is_empty(): return (_lees(vel)[0] as Image).get_region(Rect2i(q["x"], q["y"], q["b"], q["h"]))
	fout("%s: geen plaat '%s'" % [vel, naam])
	return Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)

func _vak(wie: String, houding: String, kant := 0) -> Rect2i:
	var q: Dictionary = _lees("dieren/" + wie)[1]["platen"].get("%s/%s/%d" % [wie, houding, kant], {"dx": 0, "dy": 0, "b": 0, "h": 0})
	return Rect2i(q["dx"], q["dy"], q["b"], q["h"])

func _dier(wie: String, houding: String, kant := 0) -> Image: return _plaat("dieren/" + wie, "%s/%s/%d" % [wie, houding, kant])

## Welke kleur je ziet op (x, y) vanaf zijn voetpunt.
func _op(wie: String, houding: String, x: int, y: int, kant := 0) -> Color:
	var p := Vector2i(x, y) - _vak(wie, houding, kant).position
	var img := _dier(wie, houding, kant)
	return img.get_pixelv(p) if Rect2i(Vector2i.ZERO, img.get_size()).has_point(p) else Color(0, 0, 0, 0)

func _tel(img: Image, f: Callable) -> int:
	var n := 0
	for y in img.get_height(): for x in img.get_width(): if img.get_pixel(x, y).a > 0.5 and f.call(img.get_pixel(x, y)): n += 1
	return n

static func _is(a: Color, b: Color, af := 0.02) -> bool: return absf(a.r - b.r) < af and absf(a.g - b.g) < af and absf(a.b - b.b) < af
static func _is_goud(k: Color) -> bool: return _is(k, GOUD, 0.01)
static func _is_vest(k: Color) -> bool: return absf(k.h - VEST.h) < 0.04 and k.s > 0.30

# ------------------------------------------------------------------ de houdingen

func test_elke_houding() -> void:
	for r: int in [0, 3]:
		for h: String in GEWOON + EIGEN: waar(_heeft("leeuw", h, r), "%s van kant %d" % [h, r])
		for h: String in PRAAT: for k: String in ["A", "B"]: waar(_heeft("leeuw", h + "_praat" + k, r), "hij praat ook bij %s (%s, %d)" % [h, k, r])
		for h: String in DEUR: waar(_heeft("leeuw@deur", h, r), "in de deur: %s van kant %d" % [h, r])
		for h: String in OGEN: waar(_heeft("leeuw@ogen", h, r), "zijn ogen: %s van kant %d" % [h, r])
	for n: String in ["recht#0", "recht#knipper", "recht_praat#0", "recht_praat#1", "opzij#0", "opzij_praat#0", "opzij_praat#1", "omlaag#0", "omlaag_praat#0", "omlaag_praat#1", "dicht#0", "blij#0"]: waar(Platen.heeft("dieren", "leeuw@ogen/" + n), "los: " + n)

func test_beweegt() -> void:
	var paren := [["rust", "knipper"], ["rust", "kijk"], ["slaaptA", "slaaptB"], ["slaaptA", "slaapt_oog"], ["blijA", "blijB"], ["schrikA", "schrikB"], ["juichA", "juichB"], ["praatA", "praatB"], ["wuifA", "wuifB"], ["hap1", "hap2"], ["rust", "sst"], ["rust", "sip"],
		["wijs", "wijs_op"], ["waaitA", "waaitB"], ["schrijftA", "schrijftB"], ["gaaptA", "gaaptB"], ["buigt", "buigt_blij"], ["tiktA", "tiktB"], ["gooitA", "gooitB"], ["bladertA", "bladertB"], ["reikt", "reikt_koek"], ["dadelA", "dadelB"], ["geeft", "geeft_dadel"], ["hap1", "dadelA"], ["rust", "om"], ["rust", "ik"], ["rust", "denkt"]]
	for h: String in PRAAT: paren.append([h + "_praatA", h + "_praatB"])
	for p: Array in paren: waar(_dier("leeuw", p[0]).get_data() != _dier("leeuw", p[1]).get_data(), "%s en %s verschillen" % p)
	for p: Array in [["rust", "knipper"], ["praatA", "praatB"], ["rust", "sst"], ["sst_praatA", "sst_praatB"], ["wenkA", "wenkB"], ["rust", "donker"]]: waar(_dier("leeuw@deur", p[0]).get_data() != _dier("leeuw@deur", p[1]).get_data(), "in de deur verschillen %s en %s" % p)
	for p: Array in [["rust", "knipper"], ["rust", "kijk"], ["rust", "laag"], ["praatA", "praatB"], ["laag_praatA", "laag_praatB"], ["kijk_praatA", "kijk_praatB"], ["rust", "groot"]]: waar(_dier("leeuw@ogen", p[0]).get_data() != _dier("leeuw@ogen", p[1]).get_data(), "zijn ogen verschillen bij %s en %s" % p)

## Hij is de grootste van allemaal, en hij past achter zijn balie: 116 breed, een blad van 12 rijen.
func test_reusachtig() -> void:
	var v := _vak("leeuw", "rust")
	var konijn: Dictionary = _lees("dieren/konijn")[1]["platen"]["konijn/rust/0"]
	waar(-v.position.y > int(konijn["h"]) * 1.6, "van zijn balie tot zijn manen is hij veel hoger dan jij: %d en %d" % [-v.position.y, konijn["h"]])
	waar(v.position.x >= -46 and v.end.x <= 46 and v.position.y >= -104, "en hij past: %s" % v)
	for h: String in GEWOON + EIGEN:
		var onder := _vak("leeuw", h).end.y
		waar(onder <= (26 if h.begins_with("tikt") else 20 if h.begins_with("slaapt") else 18), "%s: hij hangt niet ver over de voorkant van de balie: %d" % [h, onder])

## Zijn vest houdt recht op bij de achterrand van het blad; zijn poten liggen erop.
func test_achter_de_balie() -> void:
	for h: String in ["rust", "praatA", "blijA", "sip", "kijk"]:
		for r: int in [0, 3]:
			for x in range(-6, 7): waar(_op("leeuw", h, x, 1, r).a == 0.0, "%s: onder de rand is hij weg (%d, kant %d)" % [h, x, r])
			waar(range(-10, 11).any(func(x: int) -> bool: return _op("leeuw", h, x, -2, r).a > 0.5), "%s: en erboven is hij er" % h)
			for kant: int in [-1, 1]: waar(range(4, 12).all(func(y: int) -> bool: return _op("leeuw", h, kant * 22, y, r).a > 0.5), "%s: een poot op het blad, aan kant %d" % [h, kant])
	waar(_tel(_dier("leeuw", "duikt"), _is_vest) < 120, "duikt hij weg, dan zie je bijna niets van zijn vest: %d" % _tel(_dier("leeuw", "duikt"), _is_vest))

func test_gouden_ogen() -> void:
	for h: String in ["rust", "praatA", "praatB", "kijk", "sst", "wijs", "buigt", "schrijftA", "duikt", "ik", "denkt"]:
		for r: int in [0, 3]: waar(_tel(_dier("leeuw", h, r), _is_goud) >= 10, "%s: goud in zijn ogen: %d" % [h, _tel(_dier("leeuw", h, r), _is_goud)])
	for h: String in ["knipper", "slaaptA", "slaaptB", "blijA", "waaitA", "gaaptA"]: gelijk(_tel(_dier("leeuw", h), _is_goud), 0, h + ": zijn ogen zijn dicht")
	var een := _tel(_dier("leeuw", "slaapt_oog"), _is_goud)
	waar(een >= 8 and een < _tel(_dier("leeuw", "rust"), _is_goud), "slaapt_oog: er gaat er maar een open: %d" % een)

## Zijn manen waaien naar een kant: daar wapperen ze ver uit, en aan de andere kant liggen ze plat.
func test_manen_waaien_plat() -> void:
	for r: int in [0, 3]:
		var stil := _vak("leeuw", "rust", r)
		for h: String in ["waaitA", "waaitB"]:
			var om := _vak("leeuw", h, r)
			var uit := stil.position.x - om.position.x if r == 0 else om.end.x - stil.end.x
			waar(uit >= 6, "%s van kant %d: ze wapperen %d verder" % [h, r, uit])
			var kant := 1 if r == 0 else -1                                  # aan de windkant is er naast zijn wang niets meer over van zijn krans
			waar(range(-70, -40).all(func(y: int) -> bool: return _op("leeuw", h, kant * 38, y, r).a == 0.0), "%s van kant %d: en daar liggen ze plat" % [h, r])
			waar(range(-70, -40).any(func(y: int) -> bool: return _op("leeuw", "rust", kant * 38, y, r).a > 0.5), "zonder wind zitten ze daar wel")

# ------------------------------------------------------------------ in de deur en in het donker

## Zijn ogen gaan omhoog tot aan `ogen` van leeuw@deur: dan staan ze op het beeldpunt gelijk met die van zijn omtrek, en met die van zijn gezicht.
func test_van_ogen_naar_leeuw() -> void:
	var a: Array = _lees("dieren/leeuw@deur")[1]["anker"]["leeuw@deur/donker"]["ogen"][0]
	gelijk(a, _lees("dieren/leeuw@deur")[1]["anker"]["leeuw@deur/rust"]["ogen"][0], "in het donker en in het licht op dezelfde plaats")
	var ogen := _dier("leeuw@ogen", "rust")
	var hoek := _vak("leeuw@ogen", "rust").position
	var mis := 0
	for y in ogen.get_height(): for x in ogen.get_width(): if ogen.get_pixel(x, y).a > 0.5 and not _is(ogen.get_pixel(x, y), _op("leeuw@deur", "donker", int(a[0]) + hoek.x + x, int(a[1]) + hoek.y + y), 0.004): mis += 1
	gelijk(mis, 0, "elk beeldpunt van zijn ogen past")
	for kant: int in [-1, 1]: waar(range(-4, 5).any(func(d: int) -> bool: return _is_goud(_op("leeuw@deur", "rust", int(a[0]) + kant * 9 + d, int(a[1])))), "en in het licht zit daar ook een gouden oog")
	waar(_vak("leeuw@deur", "donker").end.y <= 0, "in het donker steekt er niets over de drempel")

## Zoals in plekken/grotetrap: het luikje is van binnen 30 bij 14, de deur 59 bij 104.
func test_past_in_luikje_en_deur() -> void:
	var j := Platen.punten("grotetrap") if ResourceLoader.exists("res://plekken/grotetrap/achter.png") else {}
	var luik: Dictionary = j.get("luikje", {"breed": 30, "hoog": 14})
	for h: String in OGEN:
		for r: int in [0, 3]:
			var v := _vak("leeuw@ogen", h, r)
			waar(v.position.x >= -int(luik["breed"]) / 2 and v.end.x <= int(luik["breed"]) / 2 and v.position.y >= -int(luik["hoog"]) / 2 and v.end.y <= int(luik["hoog"]) / 2, "%s past in het luikje: %s" % [h, v])
	var gat: Array = j.get("deur", {}).get("gat", [101, 190, 59, 104])
	var voet: Array = j.get("deur", {}).get("leeuw", [130, 296])
	var leeuw := _vak("leeuw@deur", "rust")
	waar(leeuw.position.y + int(voet[1]) >= int(gat[1]) - 2, "hij past onder de bovenkant van de deur: %s" % leeuw)
	waar(leeuw.position.x + int(voet[0]) <= int(gat[0]) and leeuw.end.x + int(voet[0]) >= int(gat[0]) + int(gat[2]), "en zijn manen vullen haar helemaal: %s" % leeuw)

# ------------------------------------------------------------------ in het spel

func test_praat_in_elke_houding() -> void:
	var h := await hoofd()
	var r: Regie = await RoepPlek.begin(h, true)
	r.wereld.haal_weg("nabil")
	var d: Node2D = r.wereld.zet_dier({"id": "nabil", "plaat": "leeuw", "staplek": "midden"})      # hij staat er in plaats van Nabil: zo heeft elke zin een opname
	for q: String in [""] + PRAAT:
		d.houding = q
		r.praten.begin("nabil", "nabil_kan_niet_weg")
		r.praten.mond(true)
		gelijk(d.houding, "praat" if q == "" else q + "_praat", "hij praat terwijl hij %s" % (q if q != "" else "gewoon staat"))
		waar(d.beeld().begins_with(d.houding), "en dat zie je: " + d.beeld())
		r.praten.mond(false)
		gelijk(d.houding, q, "daarna staat hij weer zo")
	for q: Array in [["leeuw@ogen", "leeuw@ogen"], ["leeuw@deur", "leeuw"], ["leeuw", "leeuw"]]:      # wie er praat weet je pas als je hem ziet
		r.wereld.zet_dier({"id": "leeuw", "plaat": q[0], "staplek": "midden"})
		gelijk([r.praten.begin("leeuw", "leeuw_sst"), PratendPortret.portret(q[1])], [q[1], q[1]], "%s: zo staat hij naast de ballon" % q[0])
	r.wereld.haal_weg("leeuw")
	d.houding = "slaapt"
	r.praten.begin("nabil", "nabil_kan_niet_weg")
	Hoofd.rust = false
	r.praten.mond(true)
	Hoofd.rust = true
	gelijk([d.houding, r.praten._wipt == null], ["slaapt", true], "slapend praat hij niet, en hij wipt ook niet van zijn boek")
	r.praten.mond(false)
	h.stop_verhaal()
	await beelden(3)
	ruim_op()

## Achter zijn balie wipt hij niet op: dan zou je onder hem door kijken. In de deur mag het.
func test_wipt_niet() -> void:
	var h := await hoofd()
	var w: Scherm = await h.ga("wereld", {"plek": "kade"}.merged(Reis.SPELERS))
	Hoofd.rust = false
	for q: Array in [["leeuw", true], ["leeuw@deur", false]]:
		var d: Node2D = w.zet_dier({"id": "leeuw", "plaat": q[0], "staplek": "midden"})
		d.doe("blij", 600)
		var hoogst := 0.0
		for i in 14:
			d._leef(0.04)
			hoogst = minf(hoogst, d.lijf().position.y)
		gelijk(hoogst == 0.0, q[1], "%s: %.1f omhoog" % [q[0], hoogst])
		for k in 4:                                                         # en hij staat altijd naar ons toe, ook als hij omhoog of achterom moet kijken
			d.draai(k)
			gelijk(d.kant(), 0 if k < 2 else 3, "%s van voren bij %d" % [q[0], k])
			waar(d.lijf().texture != null and d.gezicht().has_area(), "en je ziet zijn gezicht")
	Hoofd.rust = true
	ruim_op()

func test_portretten() -> void:
	for q: Array in [["leeuw", GEVOEL], ["leeuw@ogen", GEVOEL.slice(0, 7)]]:
		var wie: String = q[0]
		for g: String in q[1]:
			for m: String in ["0", "1", "2", "dicht"]: gelijk(_plaat("portretten/" + wie, "%s/%s/%s" % [wie, g, m]).get_size(), Vector2i(88, 97), "%s %s %s" % [wie, g, m])
			var een := _plaat("portretten/" + wie, "%s/%s/0" % [wie, g])
			var twee := _plaat("portretten/" + wie, "%s/%s/1" % [wie, g])
			waar(een.get_data() != twee.get_data(), "%s praat bij %s" % [wie, g])
			gelijk(een.get_region(Rect2i(0, 0, 88, 30)).get_data() == twee.get_region(Rect2i(0, 0, 88, 30)).get_data(), true, "%s %s: het hoofd wiebelt niet" % [wie, g])
	gelijk([PratendPortret.plaat("leeuw"), PratendPortret.portret("leeuw")], ["leeuw", "leeuw"], "het spel kent hem")
	gelijk(PratendPortret.portret("leeuw@ogen"), "leeuw@ogen", "en zolang je alleen zijn ogen ziet staat het luikje naast de ballon")

func test_klein() -> void:
	var som := 0
	for m: String in ["dieren/leeuw", "dieren/leeuw@deur", "dieren/leeuw@ogen", "portretten/leeuw", "portretten/leeuw@ogen"]: for e: String in ["png", "json"]: som += FileAccess.get_file_as_bytes("res://beeld/%s.%s" % [m, e]).size()
	waar(som < 420000, "samen onder de 420 kB: %d" % som)
