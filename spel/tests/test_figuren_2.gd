# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De figuren van verhaal 2 (gereedschap/kunst/kern/dieren/ en onderdelen/figuren2.gd): Noera, Yara en de tuinman, en Rana, Baba en Nabil met iets in hun armen. Is elke houding er,
## zie je aan haar strik, haar vacht en haar houding wie wie is, passen de losse koppen in de ramen en het bed, en past de letter Jaa over de hand van Yara?

const NIEUW := ["noera", "yara", "tuinman"]
const GEWOON := ["rust", "knipper", "kijk", "zit", "slaaptA", "slaaptB", "blijA", "blijB", "sip", "schrikA", "schrikB", "juichA", "juichB", "praatA", "praatB", "wijs", "wuifA", "wuifB",
	"loopA", "loopM", "loopB", "hap1", "hap2", "slaapt", "blij", "schrik", "juich", "praat", "wuif", "hap"]
## Wat er bij hoort, en van welke kanten.
const EIGEN := {"noera": ["springt", "glijdt", "duikt", "gaapt", "kwispelA", "kwispelB", "schudA", "schudB"], "yara": ["springt", "glijdt", "duikt", "gaapt", "kwispelA", "kwispelB", "schudA", "schudB"], "tuinman": ["gietA", "gietB", "giet_leeg", "buigt", "schort"]}
const VOL := ["rust", "knipper", "kijk", "praatA", "praatB", "loopA", "loopM", "loopB"]      ## wie iets vasthoudt kan in elk geval dit
## Wie iets vasthoudt: een eigen vel, en wat hij er nog meer mee kan.
const VAST := {"tuinman@thee": ["wijs", "blijA", "schrikA"], "tuinman@gieter": ["gietA", "gietB", "giet_leeg", "buigt", "wijs", "wuifA", "sip"], "rana@handdoeken": ["zit", "blijA", "sip"],
	"nabil@bankje": ["blijA", "sip", "wuifA", "wuifB"], "nabil@pakje": ["wiebeltA", "wiebeltB", "wuifA", "wuifB", "blijA", "sip"], "baba@verf": ["blijA", "sip"]}
const GEVOEL := ["neutraal", "blij", "sip", "schrik", "denkt", "boos", "lacht"]
const OOG := Color("#4F3D37")

static var _vel := {}

func _lees(pad: String) -> Array:
	if not _vel.has(pad):
		var img := Image.new()
		if img.load_png_from_buffer(FileAccess.get_file_as_bytes("res://beeld/%s.png" % pad)) != OK: fout(pad + ": geen plaatje")
		img.convert(Image.FORMAT_RGBA8)
		_vel[pad] = [img, JSON.parse_string(FileAccess.get_file_as_string("res://beeld/%s.json" % pad))]
	return _vel[pad]

func _heeft(vel: String, naam: String) -> bool: return _lees(vel)[1]["platen"].has(naam)

func _plaat(vel: String, naam: String) -> Image:
	var q: Dictionary = _lees(vel)[1]["platen"].get(naam, {})
	if not q.is_empty(): return (_lees(vel)[0] as Image).get_region(Rect2i(q["x"], q["y"], q["b"], q["h"]))
	fout("%s: geen plaat '%s'" % [vel, naam])
	return Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)

func _vak(vel: String, naam: String) -> Rect2i:
	var q: Dictionary = _lees(vel)[1]["platen"].get(naam, {"dx": 0, "dy": 0, "b": 0, "h": 0})
	return Rect2i(q["dx"], q["dy"], q["b"], q["h"])

func _dier(wie: String, houding: String, kant := 0) -> Image: return _plaat("dieren/" + wie, "%s/%s/%d" % [wie, houding, kant])

func _tel(img: Image, f: Callable) -> int:
	var n := 0
	for y in img.get_height(): for x in img.get_width(): if img.get_pixel(x, y).a > 0.5 and f.call(img.get_pixel(x, y)): n += 1
	return n

static func _is(a: Color, b: Color, af := 0.02) -> bool: return absf(a.r - b.r) < af and absf(a.g - b.g) < af and absf(a.b - b.b) < af
static func _is_oog(k: Color) -> bool: return _is(k, OOG)
## Een strik: de kleur van een van de drie potten, in het licht of in de schaduw.
static func _geel(k: Color) -> bool: return k.h > 0.10 and k.h < 0.15 and k.s > 0.60
static func _blauw(k: Color) -> bool: return k.h > 0.56 and k.h < 0.64 and k.s > 0.50
static func _rood(k: Color) -> bool: return (k.h < 0.03 or k.h > 0.97) and k.s > 0.55 and k.v > 0.5

# ------------------------------------------------------------------ de houdingen

func test_elke_houding_van_alle_kanten() -> void:
	for wie: String in NIEUW:
		for h: String in GEWOON + EIGEN[wie]: for r in 4: waar(_heeft("dieren/" + wie, "%s/%s/%d" % [wie, h, r]), "%s heeft %s van kant %d" % [wie, h, r])
		waar(Platen.loop(wie, []).size() == 3, wie + " weet hoe hard hij loopt")
	for h: String in ["jojoA", "jojoB"]: for r: int in [0, 3]: waar(_heeft("dieren/yara", "yara/%s/%d" % [h, r]), "yara heeft %s van voren (%d)" % [h, r])
	for wie: String in VAST:
		for h: String in VOL + VAST[wie]: for r in 4: waar(_heeft("dieren/" + wie, "%s/%s/%d" % [wie, h, r]), "%s heeft %s van kant %d" % [wie, h, r])
		waar(Platen.loop(wie, []).size() == 3, wie + " weet hoe hard hij loopt")

func test_beweegt() -> void:
	for wie: String in NIEUW + VAST.keys():
		for p: Array in [["loopA", "loopB"], ["loopA", "loopM"], ["praatA", "praatB"], ["rust", "kijk"], ["wuifA", "wuifB"], ["schrikA", "schrikB"], ["gietA", "gietB"], ["gietA", "giet_leeg"], ["wiebeltA", "wiebeltB"], ["jojoA", "jojoB"], ["schudA", "schudB"], ["slaaptA", "slaaptB"], ["hap1", "hap2"], ["rust", "schort"], ["rust", "buigt"]]:
			if _heeft("dieren/" + wie, "%s/%s/0" % [wie, p[0]]) and _heeft("dieren/" + wie, "%s/%s/0" % [wie, p[1]]):
				waar(_dier(wie, p[0]).get_data() != _dier(wie, p[1]).get_data(), "%s: %s en %s verschillen" % [wie, p[0], p[1]])
		if not wie in ["baba@verf"]: waar(_dier(wie, "rust").get_data() != _dier(wie, "knipper").get_data(), wie + " knippert")
	gelijk(_dier("baba@verf", "rust").get_data() == _dier("baba@verf", "knipper").get_data(), true, "Baba heeft zijn ogen al dicht")
	waar(_dier("baba@verf", "rust").get_data() != _dier("baba@verf", "kijk").get_data(), "en af en toe doet hij er een open")

## Slank en niet te groot, met de voeten op de grond.
func test_maat_en_voeten() -> void:
	var maat := {"noera": Vector2i(43, 47), "yara": Vector2i(43, 47), "tuinman": Vector2i(52, 64), "tuinman@thee": Vector2i(52, 64), "tuinman@gieter": Vector2i(58, 64), "rana@handdoeken": Vector2i(46, 56), "nabil@bankje": Vector2i(94, 96), "nabil@pakje": Vector2i(82, 82), "baba@verf": Vector2i(74, 74)}
	var konijn := _vak("dieren/konijn", "konijn/rust/0")
	for wie: String in maat:
		for r in 4:
			var v := _vak("dieren/" + wie, "%s/rust/%d" % [wie, r])
			waar(v.size.x <= maat[wie].x and v.size.y <= maat[wie].y, "%s is niet te groot: %s van kant %d" % [wie, v.size, r])
		for h: String in ["rust", "loopA", "loopB", "praatA"]:
			var onder := _vak("dieren/" + wie, "%s/%s/0" % [wie, h]).end.y
			waar(onder >= 2 and onder <= konijn.end.y + 14, "%s staat bij %s op de grond: %d" % [wie, h, onder])
	waar(-_vak("dieren/nabil@bankje", "nabil@bankje/rust/0").position.y <= 75, "het bankje op Nabils rug blijft onder de borden: %d" % -_vak("dieren/nabil@bankje", "nabil@bankje/rust/0").position.y)
	for wie: String in ["noera", "yara"]:
		var klein := _tel(_dier(wie, "zit"), func(_k: Color) -> bool: return true)
		var rana := _tel(_dier("rana", "zit"), func(_k: Color) -> bool: return true)
		waar(klein * 1.12 < rana, "%s is kleiner dan Rana: %d en %d beeldpunten" % [wie, klein, rana])
	waar(_vak("dieren/tuinman", "tuinman/rust/0").size.y < _vak("dieren/baba", "baba/rust/0").size.y + 4, "de tuinman is niet groter dan Baba")

func test_ogen() -> void:
	for wie: String in NIEUW + VAST.keys():
		if wie == "baba@verf": continue
		for r: int in [0, 3]: for h: String in ["rust", "praatA", "loopA"]: waar(_tel(_dier(wie, h, r), _is_oog) >= 9, "%s heeft ogen bij %s, kant %d: %d" % [wie, h, r, _tel(_dier(wie, h, r), _is_oog)])
		if not wie.begins_with("nabil"): gelijk(_tel(_dier(wie, "rust", 1), _is_oog), 0, wie + " heeft geen ogen in het achterhoofd")
	gelijk(_tel(_dier("baba@verf", "rust").get_region(Rect2i(0, 0, 74, 34)), func(k: Color) -> bool: return k == Color.WHITE), 0, "Baba loopt met zijn ogen dicht")

# ------------------------------------------------------------------ wie is wie

## Haar strik is er altijd, van alle kanten, en in haar eigen kleur: die van de pot die het kind straks kiest.
func test_de_strik() -> void:
	var is_van := {"rana": _rood, "noera": _geel, "yara": _blauw}
	for wie: String in is_van:
		for h: String in GEWOON:
			for r: int in [0, 1]:
				for kleur: String in is_van:
					var n := _tel(_dier(wie, h, r), is_van[kleur])
					if kleur == wie: waar(n >= 22, "%s heeft haar strik bij %s, kant %d: %d" % [wie, h, r, n])
					elif not (wie == "rana" and kleur == "noera"): waar(n <= 14, "en geen kleur van %s: %s, kant %d: %d" % [kleur, h, r, n])
	for q: Array in [["noera", "geel"], ["yara", "blauw"]]:
		var pot: Color = EigenBord.KLEUR[q[1]]["vol"] * Color(0.97, 0.97, 0.97)
		waar(_tel(_dier(q[0], "rust"), func(k: Color) -> bool: return _is(k, pot, 0.012)) >= 2, "de strik van %s is zo %s als de verf" % q)

## Drie zusjes, drie vachten: ook als je de strik weglaat, of als het beeld klein is, haal je ze niet door elkaar.
func _vacht(wie: String, kant: int) -> Color:
	var img := _dier(wie, "rust", kant)
	var som := Vector3.ZERO
	var n := 0
	for y in img.get_height(): for x in img.get_width():
		var k := img.get_pixel(x, y)
		if k.a < 0.5 or k.get_luminance() < 0.30 or _rood(k) or _blauw(k) or wie == "noera" and _geel(k): continue
		som += Vector3(k.r, k.g, k.b)
		n += 1
	som /= maxf(1.0, n)
	return Color(som.x, som.y, som.z)

func test_drie_vachten() -> void:
	for kant: int in [0, 1]:
		var v := {"rana": _vacht("rana", kant), "noera": _vacht("noera", kant), "yara": _vacht("yara", kant)}
		for p: Array in [["rana", "noera"], ["rana", "yara"], ["noera", "yara"]]:
			var a: Color = v[p[0]]
			var b: Color = v[p[1]]
			var af := Vector3(a.r - b.r, a.g - b.g, a.b - b.b).length()
			waar(af > 0.12, "%s en %s zien er van kant %d anders uit: %.2f" % [p[0], p[1], kant, af])
		waar(v["noera"].s < 0.14 and v["rana"].s > 0.28, "Noera is grijs en Rana rossig, van kant %d: %.2f en %.2f" % [kant, v["noera"].s, v["rana"].s])
	waar(_tel(_dier("yara", "rust"), func(k: Color) -> bool: return k.h > 0.05 and k.h < 0.10 and k.s > 0.40) > 60, "Yara heeft rossige vlekken")

## Noera staat stil, Yara niet: haar staart staat overeind, en ze doet vaker iets uit zichzelf.
func test_rustig_en_druk() -> void:
	var hoog := func(wie: String) -> int:                                  # de bovenste rij van haar staart: links van haar kop
		var img := _dier(wie, "rust")
		for y in img.get_height(): for x in 8: if img.get_pixel(x, y).a > 0.5: return y + _vak("dieren/" + wie, wie + "/rust/0").position.y
		return 99
	waar(hoog.call("yara") < hoog.call("noera") - 8, "Yara's staart staat overeind, die van Noera hangt: %d en %d" % [hoog.call("yara"), hoog.call("noera")])
	var Beest: GDScript = load("res://schermen/wereld/dier.gd")
	waar(Beest.RUSTIG["yara"] < 0.7 and Beest.RUSTIG["noera"] > 1.3, "Yara doet vaker iets uit zichzelf dan Noera")

## Met een glas in elke poot: allebei te zien, met een blaadje munt, en zonder witte kraag erop.
func test_twee_glazen_thee() -> void:
	var thee := func(k: Color) -> bool: return k.h > 0.04 and k.h < 0.09 and k.s > 0.55 and k.v > 0.55
	for h: String in ["rust", "praatA", "loopA", "wijs"]:
		for r: int in [0, 3]:
			var img := _dier("tuinman@thee", h, r)
			var kolommen := {}
			for y in img.get_height(): for x in img.get_width(): if img.get_pixel(x, y).a > 0.5 and thee.call(img.get_pixel(x, y)): kolommen[x] = kolommen.get(x, 0) + 1
			var xs := kolommen.keys().filter(func(x: int) -> bool: return kolommen[x] >= 3)
			xs.sort()
			var gaten := range(1, xs.size()).filter(func(i: int) -> bool: return xs[i] - xs[i - 1] > 3).size()
			gelijk(gaten, 1, "twee glazen naast elkaar bij %s, kant %d (%s)" % [h, r, xs])
			for x: int in xs:
				for y in range(1, img.get_height()):
					if not thee.call(img.get_pixel(x, y)): continue
					waar(not _is(img.get_pixel(x, y - 1), Color("#FFFDF6"), 0.05), "geen wit bovenop de thee bij %s, kant %d" % [h, r])
					break

# ------------------------------------------------------------------ in het spel

## Het spel vindt ze vanzelf: een ander vel, een ander beeld, en Baba's sprong uit zijn tweede vel.
func test_in_de_wereld() -> void:
	var h := await hoofd()
	var w: Scherm = await h.ga("wereld", {"plek": "kade"}.merged(Reis.SPELERS))
	for wie: String in NIEUW:
		gelijk(PratendPortret.plaat(wie), wie, wie + " heeft een eigen vel")
		gelijk(PratendPortret.portret(wie), wie, "en een eigen portret")
		waar(w.zet_dier({"id": wie, "plaat": wie, "staplek": "midden"}).atlas() == wie, wie + " staat er")
	for wie: String in VAST:
		var n: Node2D = w.zet_dier({"id": wie.get_slice("@", 0), "plaat": wie, "staplek": "midden"})
		gelijk(n.atlas(), wie, "het spel kent " + wie)
		n.houding = "praat"
		waar(n.beeld() in ["praatA", "praatB"], wie + " praat zo: " + n.beeld())
		await n.ga(PackedVector2Array([Vector2(40, 60)]))
		waar(n.heeft("loopA") and n.heeft("loopM"), wie + " loopt zo")
	for q: Array in [["baba", "baba", "springt"], ["rana", "rana", "schud"], ["noera", "noera", "schud"], ["yara", "yara", "schud"], ["yara", "yara", "jojo"], ["nabil", "nabil@pakje", "wiebelt"], ["tuinman", "tuinman@gieter", "giet"], ["tuinman", "tuinman@gieter", "giet_leeg"], ["tuinman", "tuinman", "buigt"], ["tuinman", "tuinman", "schort"]]:
		var n: Node2D = w.zet_dier({"id": q[0], "plaat": q[1], "staplek": "midden", "houding": q[2]})
		waar(n.heeft(q[2]) or n.heeft(q[2] + "A"), "%s kan %s" % [q[1], q[2]])
		waar(n.beeld().begins_with(q[2]), "%s staat er als %s: %s" % [q[1], q[2], n.beeld()])
		waar(n.lijf().texture != null and n.lijf().texture.region != Platen.dier(q[0], "rust", 0, q[1].get_slice("@", 1) if q[1].contains("@") else "").tex.region, "en dat is een ander plaatje dan stilstaan")
	ruim_op()

func test_portretten() -> void:
	for wie: String in NIEUW:
		var alle := {}
		for g: String in GEVOEL:
			for m: String in ["0", "1", "2", "dicht"]:
				var img := _plaat("portretten/" + wie, "%s/%s/%s" % [wie, g, m])
				gelijk(img.get_size(), Vector2i(88, 97), "%s %s %s" % [wie, g, m])
				var s := img.get_data()
				if alle.has(s) and not (g == "lacht" and m == "dicht"): fout("%s: %s/%s is hetzelfde als %s" % [wie, g, m, alle[s]])
				alle[s] = g + "/" + m
			gelijk(_plaat("portretten/" + wie, "%s/%s/0" % [wie, g]).get_region(Rect2i(0, 0, 88, 40)).get_data() == _plaat("portretten/" + wie, "%s/%s/2" % [wie, g]).get_region(Rect2i(0, 0, 88, 40)).get_data(), true, "%s %s: het hoofd wiebelt niet" % [wie, g])
	waar(_tel(_plaat("portretten/noera", "noera/neutraal/0"), _geel) > 90, "Noera's strik staat ook op haar portret")
	waar(_tel(_plaat("portretten/yara", "yara/neutraal/0"), _blauw) > 90, "en die van Yara")

# ------------------------------------------------------------------ losse stukjes

const LOS := ["rana/bed", "noera/bed", "yara/bed", "noera/raam", "yara/raam"]

func test_losse_platen() -> void:
	for n: String in LOS: for wat: String in ["#0", "#knipper", "#praat", "_praat#0", "_praat#1"]: waar(Platen.heeft("figuren", n + wat), n + wat)
	for n: String in ["rana/bed#nat", "noera/bed#nat", "yara/bed#nat", "zusjes/raam#0", "zusjes/raam#knipper", "zusjes/raam#praat", "zusjes/raam#slaap", "zusjes/raam_praat#0", "zusjes/raam_praat#1", "zusjes/raam_slaap_praat#0", "zusjes/raam_slaap_praat#1", "yasmin/groot#0", "yasmin/groot#gloeit",
			"tuinman/kruiwagen#0", "tuinman/kruiwagen#1", "tuinman/kruiwagen#schrik", "tuinman/billen#0", "tuinman/billen#wiebel", "nabil/pet"]: waar(Platen.heeft("figuren", n), n)
	for p: Array in [["noera/bed#0", "noera/bed#praat"], ["noera/bed#0", "noera/bed#nat"], ["yara/raam#0", "yara/raam#praat"], ["zusjes/raam#0", "zusjes/raam#praat"], ["zusjes/raam#slaap", "zusjes/raam_slaap_praat#0"], ["zusjes/raam#0", "zusjes/raam#slaap"],
			["tuinman/kruiwagen#0", "tuinman/kruiwagen#1"], ["tuinman/billen#0", "tuinman/billen#wiebel"], ["yasmin/groot#0", "yasmin/groot#gloeit"]]:
		waar(_plaat("figuren2", p[0]).get_data() != _plaat("figuren2", p[1]).get_data(), "%s en %s verschillen" % p)

## Hoe groot ze zijn, vanaf het punt waar ze hangen: [links, boven, rechts, onder].
func test_maten_van_de_losse_platen() -> void:
	var past := {"noera/raam#0": [-15, -28, 16, 4], "yara/raam#0": [-15, -28, 16, 4], "noera/bed#0": [-16, -33, 16, 0], "zusjes/raam#0": [-28, -30, 28, 6], "zusjes/raam#slaap": [-28, -30, 28, 6], "tuinman/kruiwagen#0": [-32, -22, 24, 2], "tuinman/kruiwagen#schrik": [-22, -42, 24, 2],
		"tuinman/billen#0": [-18, -36, 18, 4], "nabil/pet": [-18, -15, 18, 2]}
	for n: String in past:
		var v := _vak("figuren2", n)
		var p: Array = past[n]
		waar(v.position.x >= p[0] and v.position.y >= p[1] and v.end.x <= p[2] and v.end.y <= p[3], "%s past: %s in %s" % [n, v, p])
	for n: String in ["rana/bed#0", "noera/bed#0", "yara/bed#0", "noera/raam#0", "yara/raam#0", "zusjes/raam#0"]:
		var ogen := _tel(_plaat("figuren2", n), _is_oog)
		waar(ogen >= (48 if n.begins_with("zusjes") else 24), "%s: je ziet de ogen: %d" % [n, ogen])

## Rana, Noera en Yara naast elkaar in een raam: alle drie de strikken zijn te zien.
func test_drie_koppen() -> void:
	for n: String in ["zusjes/raam#0", "zusjes/raam#praat", "zusjes/raam#slaap"]:
		var img := _plaat("figuren2", n)
		for q: Array in [["rood", _rood], ["geel", _geel], ["blauw", _blauw]]: waar(_tel(img, q[1]) >= 22, "%s: de strik is er in het %s: %d" % [n, q[0], _tel(img, q[1])])

## Jaa past over Yasmin: overal waar het kind schrijft is haar snavel, haar kop, haar hals of haar buik (en geen water), en zijn twee lichtjes liggen op de jojo's.
func test_jaa_past_over_yasmin() -> void:
	var bij: Dictionary = _lees("figuren2")[1]["eend"]["yasmin/groot"]
	var vak := Rect2(bij["vak"][0], bij["vak"][1], bij["vak"][2], bij["vak"][3])
	var f := LetterFiguur.maak("jaa", 110.0)
	waar(absf(f.vlak().size.x / f.vlak().size.y - vak.size.x / vak.size.y) < 0.03, "het vak heeft de vorm van de letter: %s en %s" % [f.vlak().size, vak.size])
	var om := Rect2(f._om)
	var s: float = 110.0 / 102.0 / PixelVak.PX
	for n: String in ["yasmin/groot#0", "yasmin/groot#gloeit"]:
		var img := _plaat("figuren2", n)
		var hoek := Vector2(_vak("figuren2", n).position)
		var kleur := func(p: Vector2) -> Color:                    # p in kunstpixels van de letter
			var z := Vector2i((vak.position + (p - om.position) / om.size * vak.size - hoek).floor())
			return img.get_pixelv(z) if Rect2i(Vector2i.ZERO, img.get_size()).has_point(z) else Color(0, 0, 0, 0)
		var lijn := Schrijver.romp("jaa_los")[0]
		var raak := Array(lijn).filter(func(u: Vector2) -> bool: return kleur.call(u * s).a > 0.95 and (kleur.call(u * s).h < 0.2 or kleur.call(u * s).v < 0.4 or kleur.call(u * s).s < 0.15)).size()
		waar(float(raak) / lijn.size() > 0.98, "%s: de letter ligt op haar (%d van %d punten)" % [n, raak, lijn.size()])
		gelijk(f._punten.size(), 2, "twee lichtjes")
		for p: Vector2 in f._punten:
			for d: Vector2 in [Vector2.ZERO, Vector2(4, 0), Vector2(-4, 0), Vector2(0, 4), Vector2(0, -4)]:
				var k: Color = kleur.call(p + d)
				waar(k.a > 0.95 and (k.h > 0.10 and k.h < 0.16 or k.s < 0.05 if n.ends_with("gloeit") else k.h > 0.54 and k.h < 0.64 or k.s < 0.05), "%s: een lichtje ligt op een jojo (%s: %s)" % [n, d, k])
	f.free()

# ------------------------------------------------------------------ op hun plek

## Hoeveel beeldpunten van deze plaat je echt ziet als hij op dit punt staat, en hoeveel het er zijn; alleen waar `f(kleur)` klopt.
func _te_zien(w: Scherm, naam: String, punt: Array, f: Callable) -> Array:
	var img := _plaat("figuren2", naam)
	var hoek := Vector2(_vak("figuren2", naam).position)
	var z: int = w.laag(Vector2(punt[0], punt[2] if punt.size() > 2 else punt[1]))
	var voor: Array = w.dingen().values().map(func(d: Dictionary) -> Sprite2D: return d["s"]).filter(func(s: Sprite2D) -> bool: return s.visible and s.texture != null and s.z_index > z)
	var n := [0, 0]
	for y in img.get_height(): for x in img.get_width():
		if img.get_pixel(x, y).a < 0.5 or not f.call(img.get_pixel(x, y)): continue
		n[1] += 1
		var p := Vector2(punt[0], punt[1]) + hoek + Vector2(x + 0.5, y + 0.5)
		if not voor.any(func(s: Sprite2D) -> bool: return w._raakt_plaat(s, p)): n[0] += 1
	return n

## Tussen de bloemen: hun ogen en hun strik blijven te zien.
func test_in_het_bed() -> void:
	var bed: Dictionary = Platen.punten("tuin").get("bed", {})
	if bed.is_empty(): return
	var h := await hoofd()
	var w: Scherm = await h.ga("wereld", {"plek": "tuin", "speler": "", "maatje": ""})
	await beelden(3)
	for q: Array in [["rana", _rood], ["noera", _geel], ["yara", _blauw]]:
		for stand: String in ["#0", "#praat", "#nat"]:
			var ogen := _te_zien(w, q[0] + "/bed" + stand, bed[q[0]], _is_oog)
			waar(ogen[0] * 20 >= ogen[1] * 19, "%s/bed%s: haar ogen zijn te zien: %s" % [q[0], stand, ogen])
			var strik := _te_zien(w, q[0] + "/bed" + stand, bed[q[0]], q[1])
			waar(strik[1] >= 22 and strik[0] * 10 >= strik[1] * 9, "%s/bed%s: en haar strik: %s" % [q[0], stand, strik])
	ruim_op()

## In de ramen van hun huis: niet hoger dan het raam, want daarboven hangt een bord.
func test_in_de_ramen() -> void:
	var j := Platen.punten("tuinhuis")
	if not j.has("ramen"): return
	for q: Array in [["noera/raam#0", "noera", "noera"], ["yara/raam#0", "yara", "yara"], ["zusjes/raam#0", "zusjes", "noera"]]:
		var punt: Array = j["ramen"][q[1]]
		var bord: Dictionary = j["borden"][q[2]]
		var top: int = punt[1] + _vak("figuren2", q[0]).position.y
		waar(top >= bord["midden"][1] + bord["hoog"] * 0.5, "%s komt niet voor het bord van %s: %d onder %.1f" % [q[0], q[2], top, bord["midden"][1] + bord["hoog"] * 0.5])

# ------------------------------------------------------------------ klein

## Wat bij verhaal 1 hoort is niet veranderd van maat, en wat erbij kwam blijft klein.
func test_klein() -> void:
	var som := 0
	for wie: String in NIEUW: for m: String in ["dieren", "portretten"]: for e: String in ["png", "json"]: som += FileAccess.get_file_as_bytes("res://beeld/%s/%s.%s" % [m, wie, e]).size()
	for wie: String in VAST.keys() + ["baba2", "rana2"]: for e: String in ["png", "json"]: som += FileAccess.get_file_as_bytes("res://beeld/dieren/%s.%s" % [wie, e]).size()
	for e: String in ["png", "json"]: som += FileAccess.get_file_as_bytes("res://beeld/figuren2." + e).size()
	waar(som < 620000, "samen onder de 620 kB: %d" % som)
