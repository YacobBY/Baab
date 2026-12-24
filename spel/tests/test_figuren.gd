# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Baba, Rana en Nabil (gemaakt door gereedschap/kunst/kern/dieren/ en onderdelen/figuren.gd): is elke houding er van alle kanten, beweegt wat hoort te bewegen, staan ze met
## hun voeten op de grond, zie je in een oogopslag wie wie is, passen de losse platen waar ze horen, en blijft het samen klein?

const WIE := ["baba", "rana", "nabil", "nabil@kaal"]
const GEWOON := ["rust", "knipper", "kijk", "zit", "slaaptA", "slaaptB", "blijA", "blijB", "sip", "schrikA", "schrikB", "juichA", "juichB", "praatA", "praatB", "wijs", "wuifA", "wuifB",
	"loopA", "loopM", "loopB", "hap1", "hap2"]
## Wat het verhaal van ieder vraagt, en wat er niet van achteren is.
const EIGEN := {
	"baba": ["staartwijs", "schildert", "schildertA", "schildertB", "lucifer", "luciferA", "luciferM", "luciferB", "theepot", "theepot_kijk", "theepot_praatA", "theepot_loopA", "theepot_loopM", "theepot_loopB"],
	"rana": ["springt", "glijdt", "duikt", "gaapt", "kwispelA", "kwispelB"],
	"nabil": ["achter_om", "leest", "pakt", "hap", "sjokA", "sjokB", "kruk"], "nabil@kaal": ["achter_om", "leest", "pakt", "hap", "sjokA", "sjokB"],
}
const VAN_VOREN := {"nabil": ["verlegenA", "verlegenB", "kruk_knipper", "kruk_kijk", "kruk_praatA", "kruk_wuifA", "kruk_wuifB", "kruk_pakt"], "nabil@kaal": ["verlegenA", "verlegenB"]}
const GEVOEL := ["neutraal", "blij", "sip", "schrik", "denkt", "boos", "lacht"]
const LOS := ["nabil/rand#0", "nabil/rand#knipper", "nabil/rand#blij", "nabil/rand_praat#0", "nabil/rand_praat#1", "nabil/rand_blij_praat#0", "nabil/rand_blij_praat#1",
	"nabil/rand_pakt#0", "nabil/rand_pakt#knipper", "nabil/rand_pakt#blij", "nabil/rand_pakt_praat#0", "nabil/rand_pakt_praat#1", "nabil/rand_pakt_blij_praat#0", "nabil/rand_pakt_blij_praat#1",
	"nabil/slurf", "nabil/slurf_mand", "nabil/slurf_kussens", "nabil/bord", "baba/raam#0", "baba/raam#knipper", "baba/raam#praat", "baba/raam#schrik", "baba/raam_praat#0", "baba/raam_praat#1",
	"rana/oren", "rana/kussens", "rana/staart", "rana/staart#0", "rana/staart#1", "rana/slaapt", "rana/slaapt#0", "rana/slaapt#1"]
const OOG := Color("#4F3D37")
const WIT := Color.WHITE

static var _vel := {}                  ## pad -> [Image, platen]: elk vel een keer lezen

func _lees(pad: String) -> Array:
	if not _vel.has(pad):
		var img := Image.new()
		if img.load_png_from_buffer(FileAccess.get_file_as_bytes("res://beeld/%s.png" % pad)) != OK: fout(pad + ": geen plaatje")
		img.convert(Image.FORMAT_RGBA8)
		_vel[pad] = [img, JSON.parse_string(FileAccess.get_file_as_string("res://beeld/%s.json" % pad))]
	return _vel[pad]

func _naam(wie: String, houding: String, kijkt: int) -> String: return "%s/%s/%d" % [wie, houding, kijkt]

## De plaat als los plaatje; leeg als hij er niet is.
func _plaat(vel: String, naam: String) -> Image:
	var v := _lees(vel)
	var q: Dictionary = v[1]["platen"].get(naam, {})
	if q.is_empty():
		fout("%s: geen plaat '%s'" % [vel, naam])
		return Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
	return (v[0] as Image).get_region(Rect2i(q["x"], q["y"], q["b"], q["h"]))

func _dier(wie: String, houding: String, kijkt := 0) -> Image: return _plaat("dieren/" + wie, _naam(wie, houding, kijkt))
func _vak(vel: String, naam: String) -> Rect2i:
	var q: Dictionary = _lees(vel)[1]["platen"][naam]
	return Rect2i(q["dx"], q["dy"], q["b"], q["h"])

## Hoeveel beeldpunten `f(kleur)` waar maken.
func _tel(img: Image, f: Callable) -> int:
	var n := 0
	for y in img.get_height(): for x in img.get_width():
		var k := img.get_pixel(x, y)
		if k.a > 0.5 and f.call(k): n += 1
	return n

static func _is(a: Color, b: Color, af := 0.02) -> bool: return absf(a.r - b.r) < af and absf(a.g - b.g) < af and absf(a.b - b.b) < af
static func _blauw(k: Color) -> bool: return k.b > 0.62 and k.b - k.r > 0.27                 ## het schort, de verf en de bol van de pet; een olifant is veel grijzer
static func _rood(k: Color) -> bool: return k.r > 0.60 and k.r - k.g > 0.38 and k.r - k.b > 0.34

# ------------------------------------------------------------------ de dieren

func test_elke_houding_van_alle_kanten() -> void:
	for wie: String in WIE:
		var pl: Dictionary = _lees("dieren/" + wie)[1]["platen"]
		for h: String in GEWOON + EIGEN[wie]: for r in 4: waar(pl.has(_naam(wie, h, r)), "%s heeft %s van kant %d" % [wie, h, r])
		for h: String in VAN_VOREN.get(wie, []): for r: int in [0, 3]: waar(pl.has(_naam(wie, h, r)), "%s heeft %s van voren (%d)" % [wie, h, r])
		waar(Platen.loop(wie, []).size() == 3, wie + " weet hoe hard hij loopt")

func test_beweegt() -> void:
	for wie: String in WIE:
		for p: Array in [["rust", "knipper"], ["rust", "kijk"], ["rust", "sip"], ["rust", "wijs"], ["rust", "zit"], ["loopA", "loopB"], ["loopA", "loopM"], ["loopM", "loopB"], ["praatA", "praatB"], ["wuifA", "wuifB"],
				["juichA", "juichB"], ["schrikA", "schrikB"], ["slaaptA", "slaaptB"], ["blijA", "blijB"], ["hap1", "hap2"]]:
			waar(_dier(wie, p[0]).get_data() != _dier(wie, p[1]).get_data(), "%s: %s en %s verschillen" % [wie, p[0], p[1]])
		for p: Array in [["loopA", "loopB"], ["loopA", "loopM"]]: waar(_dier(wie, p[0], 1).get_data() != _dier(wie, p[1], 1).get_data(), "%s loopt ook van achteren" % wie)

## Slank en niet te groot, en met de voeten op de grond: op dezelfde hoogte als die van het konijn.
func test_maat_en_voeten() -> void:
	var maat := {"baba": Vector2i(54, 68), "rana": Vector2i(44, 52), "nabil": Vector2i(78, 76), "nabil@kaal": Vector2i(78, 76)}
	var konijn := _vak("dieren/konijn", "konijn/rust/0")
	for wie: String in WIE:
		for r in 4:
			var v := _vak("dieren/" + wie, _naam(wie, "rust", r))
			waar(v.size.x <= maat[wie].x and v.size.y <= maat[wie].y, "%s is niet te groot: %s van kant %d" % [wie, v.size, r])
		for h: String in ["rust", "loopA", "loopB", "praatA", "wuifA", "sip"]:
			var onder := _vak("dieren/" + wie, _naam(wie, h, 0)).end.y
			waar(onder >= 2 and onder <= konijn.end.y + 12, "%s staat bij %s op de grond: %d" % [wie, h, onder])
	var baba := _vak("dieren/baba", "baba/rust/0").size
	var rana := _vak("dieren/rana", "rana/rust/0").size
	waar(baba.y > rana.y * 1.35, "Baba is een kop groter dan Rana: %d en %d" % [baba.y, rana.y])
	waar(baba.y >= konijn.size.y and rana.y < konijn.size.y, "jij zit daar tussenin")

func test_ogen() -> void:
	for wie: String in WIE:
		for r: int in [0, 3]:
			for h: String in ["rust", "praatA", "loopA", "wuifA", "sip"]:
				var img := _dier(wie, h, r)
				waar(_tel(img, func(k: Color) -> bool: return _is(k, OOG)) >= 12 and _tel(img, func(k: Color) -> bool: return _is(k, WIT, 0.004)) >= 2, "%s heeft ogen bij %s, kant %d" % [wie, h, r])
			waar(_tel(_dier(wie, "schrikA", r), func(k: Color) -> bool: return _is(k, WIT, 0.004)) >= 16, "%s zet bij schrik grote ogen op" % wie)
		waar(_tel(_dier(wie, "rust", 1), func(k: Color) -> bool: return _is(k, OOG)) == 0, wie + " heeft geen ogen in zijn achterhoofd")

## Nabil met zijn rug naar ons: kijkt hij om of praat hij, dan zie je zijn gezicht; staat hij stil, dan niet.
func test_nabil_kijkt_om() -> void:
	for wie: String in ["nabil", "nabil@kaal"]:
		for r: int in [1, 2]:
			for h: String in ["achter_om", "praatA", "praatB"]: waar(_tel(_dier(wie, h, r), func(k: Color) -> bool: return _is(k, OOG)) >= 12, "%s kijkt om bij %s, kant %d" % [wie, h, r])
			gelijk(_tel(_dier(wie, "leest", r), func(k: Color) -> bool: return _is(k, OOG)), 0, "wie het bord leest kijkt niet om")
			waar(_vak("dieren/" + wie, _naam(wie, "leest", r)).position.y < _vak("dieren/" + wie, _naam(wie, "rust", r)).position.y - 12, "zijn slurf gaat omhoog naar het bord")

# ------------------------------------------------------------------ wie is wie

func test_wie_is_wie() -> void:
	for h: String in GEWOON:
		for r: int in [0, 1]:
			var rood := _tel(_dier("rana", h, r), _rood)
			waar(rood >= 25, "Rana heeft haar rode strik bij %s, kant %d: %d" % [h, r, rood])
			waar(_tel(_dier("baba", h, r), _blauw) >= 30, "Baba heeft zijn schort en de verf bij %s, kant %d" % [h, r])
			var pet := _tel(_dier("nabil", h, r), _blauw)
			waar(pet >= 120, "Nabil heeft zijn pet op bij %s, kant %d: %d" % [h, r, pet])
			gelijk(_tel(_dier("nabil@kaal", h, r), _blauw), 0, "zonder pet is er niets blauws, bij %s, kant %d" % [h, r])
	gelijk(_tel(_dier("rana", "rust"), _blauw), 0, "Rana heeft geen schort")
	waar(_tel(_dier("baba", "rust"), _rood) * 4 < _tel(_dier("rana", "rust"), _rood), "Baba heeft geen strik, hooguit een spat rode verf")

## Vader en dochter: dezelfde rossige vacht, de hare iets lichter. [tint, helderheid] van alles wat vacht is, gemiddeld.
func _vacht(wie: String) -> Array:
	var img := _dier(wie, "rust")
	var som := [0.0, 0.0, 0]
	for y in img.get_height(): for x in img.get_width():
		var k := img.get_pixel(x, y)
		if k.a > 0.5 and k.h > 0.05 and k.h < 0.12 and k.s > 0.25: som = [som[0] + k.h, som[1] + k.get_luminance(), som[2] + 1]
	return [som[0] / maxi(1, som[2]), som[1] / maxi(1, som[2]), som[2]]

func test_familie() -> void:
	var baba := _vacht("baba")
	var rana := _vacht("rana")
	waar(baba[2] > 500 and rana[2] > 300, "allebei rossig: %d en %d beeldpunten" % [baba[2], rana[2]])
	waar(absf(baba[0] - rana[0]) < 0.015, "even rossig: %.3f en %.3f" % [baba[0], rana[0]])
	waar(rana[1] > baba[1] + 0.01, "en zij is iets lichter: %.3f en %.3f" % [baba[1], rana[1]])
	waar(_vacht("nabil")[2] < 60, "Nabil is een heel ander dier")

# ------------------------------------------------------------------ iets vasthouden, ergens op zitten

## baba@theepot en nabil@kruk doen in de wereld mee als elk ander dier: ze staan, praten, knipperen en (Baba) lopen, zonder dat het spel er iets van hoeft te weten.
func test_theepot_en_kruk() -> void:
	for q: Array in [["baba", "theepot", "rust", "theepot"], ["baba", "theepot", "loopA", "theepot_loopA"], ["baba", "theepot", "loopM", "theepot_loopM"], ["baba", "theepot", "loopB", "theepot_loopB"], ["baba", "theepot", "praatA", "theepot_praatA"],
			["baba", "theepot", "kijk", "theepot_kijk"], ["nabil", "kruk", "rust", "kruk"], ["nabil", "kruk", "praatA", "kruk_praatA"], ["nabil", "kruk", "wuifB", "kruk_wuifB"], ["nabil", "kruk", "pakt", "kruk_pakt"]]:
		var a := Platen.dier(q[0], q[2], 0, q[1])
		var b := Platen.dier(q[0], q[3], 0)
		waar(a != null and b != null and a.tex.region == b.tex.region and a.schuif == b.schuif, "%s@%s/%s is %s" % q)
	waar(Platen.dier("baba", "loopA", 0, "theepot").tex.region != Platen.dier("baba", "loopA", 0).tex.region, "met de theepot loopt hij anders")
	waar(Platen.dier("nabil", "loopA", 1, "kruk").tex.region == Platen.dier("nabil", "kruk", 1).tex.region, "wat er op de kruk niet is wordt gewoon zitten")
	var h := await hoofd()
	var w: Scherm = await h.ga("wereld", {"plek": "kade", "speler": "konijn", "maatje": Stipje.PLAAT})
	var n: Node2D = w.zet_dier({"id": "baba", "plaat": "baba@theepot", "staplek": "poort"})
	gelijk(n.atlas(), "baba@theepot", "het spel kent hem zo")
	await n.ga(PackedVector2Array([Vector2(40, 60)]))
	n.houding = "praat"
	waar(n.beeld() in ["praatA", "praatB"], "en hij praat ermee: " + n.beeld())
	n = w.zet_dier({"id": "nabil", "plaat": "nabil@kaal", "staplek": "poort", "kijkt": 2, "houding": "achter_om"})
	gelijk([n.atlas(), n.beeld(), n.kijkt], ["nabil@kaal", "achter_om", 2], "Nabil zonder pet, met zijn hoofd om")
	for r: Array in [["rana", "glijdt"], ["rana", "springt"], ["rana", "duikt"], ["baba", "staartwijs"], ["baba", "schildert"], ["nabil", "pakt"], ["nabil", "hap"]]:
		n = w.zet_dier({"id": r[0], "plaat": r[0], "staplek": "midden", "houding": r[1]})
		waar(n.beeld().begins_with(r[1]), "%s staat er als %s: %s" % [r[0], r[1], n.beeld()])
	ruim_op()

## De zitting van de kruk op de kade ligt 23 kunstpixels boven zijn voet: daar begint Nabil, en zijn voeten raken de grond niet.
func test_kruk() -> void:
	var v := _vak("dieren/nabil", "nabil/kruk/0")
	waar(v.end.y < 0 or v.end.y <= 6, "zijn voeten hangen boven de grond: %d" % v.end.y)
	var img := _dier("nabil", "kruk", 1)                    # van achteren zie je hem zitten: de onderkant van zijn rug
	var q := _vak("dieren/nabil", "nabil/kruk/1")
	var laagst := -999
	for x in range(-8, 3):                                  # niet zijn staart, en niet zijn been
		for y in range(img.get_height() - 1, -1, -1):
			if img.get_pixel(clampi(x - q.position.x, 0, img.get_width() - 1), y).a > 0.5:
				laagst = maxi(laagst, y + q.position.y)
				break
	waar(laagst > -30 and laagst < -14, "hij zit op de zitting: %d" % laagst)

## Waar het spel iets bij zijn slurf tekent.
func test_slurf_pakt() -> void:
	for wie: String in ["nabil", "nabil@kaal"]:
		var a: Array = _lees("dieren/" + wie)[1]["anker"][wie + "/pakt"]["bek"]
		for r: int in [0, 3]:
			var v := _vak("dieren/" + wie, _naam(wie, "pakt", r))
			waar(v.grow(2).has_point(Vector2i(a[r][0], a[r][1])), "het puntje van zijn slurf ligt op de plaat")
			waar(absi(int(a[r][0])) > 18, "en ver genoeg van zijn lijf om er iets aan te geven: %d" % a[r][0])

# ------------------------------------------------------------------ portretten en losse platen

func test_portretten() -> void:
	for wie: String in WIE:
		var alle := {}
		for g: String in GEVOEL:
			for m: String in ["0", "1", "2", "dicht"]:
				var img := _plaat("portretten/" + wie, "%s/%s/%s" % [wie, g, m])
				gelijk(img.get_size(), Vector2i(88, 97), "%s %s %s" % [wie, g, m])
				var s := img.get_data()
				if alle.has(s) and not (g == "lacht" and m == "dicht"): fout("%s: %s/%s is hetzelfde als %s" % [wie, g, m, alle[s]])
				alle[s] = g + "/" + m
		# praten doet hij met zijn mond: van de bovenste helft verandert er niets
		for g: String in GEVOEL: gelijk(_plaat("portretten/" + wie, "%s/%s/0" % [wie, g]).get_region(Rect2i(0, 0, 88, 40)).get_data() == _plaat("portretten/" + wie, "%s/%s/2" % [wie, g]).get_region(Rect2i(0, 0, 88, 40)).get_data(), true, "%s %s: zijn hoofd wiebelt niet" % [wie, g])
	for m: String in ["0", "1", "2"]:                       # Baba komt de trap op en praat met zijn ogen dicht: geen glans in zijn ogen
		gelijk(_tel(_plaat("portretten/baba", "baba/slaap/" + m).get_region(Rect2i(20, 45, 48, 22)), func(k: Color) -> bool: return _is(k, WIT, 0.004)), 0, "Baba praat met zijn ogen dicht")
		waar(m == "0" or _plaat("portretten/baba", "baba/slaap/0").get_data() != _plaat("portretten/baba", "baba/slaap/" + m).get_data(), "en zijn mond beweegt")
	waar(_tel(_plaat("portretten/rana", "rana/neutraal/0"), _rood) > 100, "Rana's strik staat ook op haar portret")
	waar(_tel(_plaat("portretten/nabil", "nabil/neutraal/0"), _blauw) > 300, "de pet ook")
	gelijk(_tel(_plaat("portretten/nabil@kaal", "nabil@kaal/neutraal/0"), _blauw), 0, "en zonder pet is hij weg")

func test_losse_platen() -> void:
	var pl: Dictionary = _lees("figuren")[1]["platen"]
	for n: String in LOS: waar(pl.has(n), "figuren: " + n)
	for n: String in LOS.filter(func(q: String) -> bool: return q.begins_with("nabil/") and q != "nabil/bord"):
		var v := _vak("figuren", n)
		waar(v.end.y >= 0 and v.end.y <= 1 and v.position.y < -20, "%s staat op de rand en steekt er niet onderuit: %s" % [n, v])
		if n.contains("rand"): waar(absi(v.position.x + v.end.x) <= 6, "%s staat er midden boven: %s" % [n, v])
		else: waar(v.position.x > -14 and v.end.x > 24, "%s komt over de rand en buigt opzij: %s" % [n, v])
	var oren := _vak("figuren", "rana/oren")
	waar(oren.end.y <= 1 and oren.position.y < -18 and absi(oren.position.x + oren.end.x) <= 8, "haar oren staan recht boven haar plek: %s" % oren)
	for n: String in ["baba/raam#0", "baba/raam#knipper", "baba/raam#praat", "baba/raam#schrik"]:
		var v := _vak("figuren", n)
		waar(v.position.y < -25 and v.end.y > 2 and v.end.y < 14, "%s: zijn poten hangen over de vensterbank: %s" % [n, v])
	for n: String in ["nabil/rand#0", "nabil/rand_praat#0", "nabil/rand_pakt#0", "nabil/rand_pakt_praat#0"]: waar(_tel(_plaat("figuren", n), func(k: Color) -> bool: return _is(k, OOG)) >= 24, "%s: je ziet allebei zijn ogen, ook met zijn slurf ertussen" % n)
	for p: Array in [["nabil/rand#0", "nabil/rand#knipper"], ["nabil/rand#blij", "nabil/rand#knipper"], ["nabil/rand_praat#0", "nabil/rand_praat#1"], ["nabil/rand_blij_praat#0", "nabil/rand_blij_praat#1"], ["nabil/rand_pakt_praat#0", "nabil/rand_pakt_praat#1"],
			["nabil/rand_pakt_blij_praat#0", "nabil/rand_pakt_blij_praat#1"], ["baba/raam_praat#0", "baba/raam_praat#1"], ["baba/raam#0", "baba/raam#knipper"], ["baba/raam#praat", "baba/raam#schrik"], ["rana/staart", "rana/staart#1"], ["rana/slaapt", "rana/slaapt#1"]]:
		waar(_plaat("figuren", p[0]).get_data() != _plaat("figuren", p[1]).get_data(), "%s en %s verschillen" % p)

## Waar het puntje van zijn slurf is: boven zijn pet, en daar komt zijn bord.
func test_slurf_boven_de_rand() -> void:
	var a: Dictionary = _lees("figuren")[1]["anker"]
	gelijk(a["nabil/rand_pakt"], [4.0, -35.0], "boven zijn pet, bijna in het midden: zo staat het ook in BOUW.md")
	for n: String in ["nabil/rand_pakt", "nabil/slurf"]:
		var v := _vak("figuren", n if n == "nabil/slurf" else n + "#0")
		waar(v.has_point(Vector2i(a[n][0], a[n][1])), n + ": het puntje ligt op de plaat")

## Het bord dat hij krijgt: zijn onderkant ligt op dat puntje, en van binnen is het net zo groot als dat boven zijn kruk, want daar komen dezelfde streken op.
func test_zijn_bord() -> void:
	var v := _vak("figuren", "nabil/bord")
	waar(v.end.y == 1 and v.position.x + v.end.x == 0, "(0, 0) is het midden van de onderkant: %s" % v)
	var img := _plaat("figuren", "nabil/bord")
	var leeg := Rect2i()
	for y in img.get_height(): for x in img.get_width():
		if img.get_pixel(x, y).a > 0.5 and img.get_pixel(x, y).get_luminance() < 0.37: leeg = Rect2i(x, y, 1, 1) if leeg.size == Vector2i.ZERO else leeg.merge(Rect2i(x, y, 1, 1))
	var kruk: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/kade/kade.json"))["borden"].get("kruk", {"breed": 42, "hoog": 18})
	gelijk(leeg.size, Vector2i(kruk["breed"], kruk["hoog"]), "het lege hout")
	gelijk(leeg.get_center() + v.position, Vector2i(0, -12), "daar komt het midden van zijn letters")

## Hoeveel beeldpunten van deze plaat je echt ziet als hij op dit punt van de plek staat ([x, y, laag, kant], zie dak.json), en hoeveel het er zijn. Alleen waar `f(kleur)`
## klopt, en boven rij `tot` vanaf zijn voet.
func _te_zien(w: Scherm, naam: String, punt: Array, f := Callable(), tot := 99) -> Array:
	var img := _plaat("figuren", naam)
	var hoek := Vector2(_vak("figuren", naam).position)
	var om: bool = punt.size() > 3 and punt[3] < 0
	var z: int = w.laag(Vector2(punt[0], punt[2] if punt.size() > 2 else punt[1]))
	var voor: Array = w.dingen().values().map(func(d: Dictionary) -> Sprite2D: return d["s"]).filter(func(s: Sprite2D) -> bool: return s.visible and s.texture != null and s.z_index > z)
	var n := [0, 0]
	for y in img.get_height(): for x in img.get_width():
		var k := img.get_pixel(x, y)
		var p := hoek + Vector2(x + 0.5, y + 0.5)
		if k.a < 0.5 or p.y > tot or f.is_valid() and not f.call(k): continue
		n[1] += 1
		p = Vector2(punt[0], punt[1]) + Vector2(-p.x if om else p.x, p.y)
		if not voor.any(func(s: Sprite2D) -> bool: return w._raakt_plaat(s, p)): n[0] += 1
	return n

## Op de punten waar het verhaal ze zet: niemand verdwijnt achter het nest, de toeter, de stad of het laken.
func test_op_hun_plek() -> void:
	var h := await hoofd()
	var w: Scherm = await h.ga("wereld", {"plek": "dak", "speler": "", "maatje": ""})
	await beelden(3)                                        # dan staan alle dingen er
	var dak: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/dak/dak.json"))
	var is_oog := func(k: Color) -> bool: return _is(k, OOG)
	for n: String in ["nabil/rand#0", "nabil/rand_praat#0", "nabil/rand_pakt#0", "nabil/rand_pakt_praat#0"]:
		var zag := _te_zien(w, n, dak["rand"]["hoofd"], is_oog)
		waar(zag[1] >= 24 and zag[0] == zag[1], "%s: allebei zijn ogen zijn te zien: %s" % [n, zag])
		zag = _te_zien(w, n, dak["rand"]["hoofd"], _blauw)
		waar(zag[0] * 10 > zag[1] * 9, "%s: en zijn pet: %s" % [n, zag])
	for n: String in ["nabil/slurf", "nabil/slurf_mand", "nabil/slurf_kussens"]:
		var zag := _te_zien(w, n, dak["rand"]["slurf"])
		waar(zag[0] * 20 > zag[1] * 19, "%s: er staat niets voor: %s" % [n, zag])
	for laken: String in ["hut#los0", "hut#los1", "hut#los2", "hut#los3", "hut#vast"]:
		w.zet_beeld("hut", laken)
		await beelden()
		var zag := _te_zien(w, "rana/oren", dak["hut"]["oren"], Callable(), -10)
		waar(zag[0] * 20 > zag[1] * 19, "bij %s steken haar oren en haar strik boven het laken uit: %s" % [laken, zag])
	w.zet_beeld("kussens", "kussens")
	await beelden()
	var kop := _te_zien(w, "rana/kussens", dak["hut"]["kussens"])
	gelijk(kop[0], kop[1], "haar kop komt voor uit de kussens")
	w = await h.ga("wereld", {"plek": "plein", "speler": "", "maatje": ""})
	w.zet_beeld("raam", "raam#open")
	await beelden(3)
	var plein: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/plein/plein.json"))
	var baba := _te_zien(w, "baba/raam#0", plein["raam"]["wie"])
	gelijk(baba[0], baba[1], "Baba hangt voor de bloemen langs uit zijn raam")
	ruim_op()

# ------------------------------------------------------------------ klein

func test_klein() -> void:
	var som := 0
	for wie: String in WIE: for m: String in ["dieren", "portretten"]: for e: String in ["png", "json"]: som += FileAccess.get_file_as_bytes("res://beeld/%s/%s.%s" % [m, wie, e]).size()
	for e: String in ["png", "json"]: som += FileAccess.get_file_as_bytes("res://beeld/figuren." + e).size()
	waar(som < 600000, "samen onder de 600 kB: %d" % som)
