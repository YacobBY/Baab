# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De haan van verhaal 3 (gereedschap/kunst/kern/dieren/haan.gd en onderdelen/figuren5.gd): kan hij alles wat het verhaal vraagt, staat hij op zijn poten, zie je dat hij roept, kraait en slaapt,
## en passen zijn losse platen op de wijzer en in de deur?

const GEWOON := ["rust", "knipper", "kijk", "zit", "slaaptA", "slaaptB", "blijA", "blijB", "sip", "schrikA", "schrikB", "juichA", "juichB", "praatA", "praatB", "wijs", "wuifA", "wuifB",
	"loopA", "loopM", "loopB", "hap1", "hap2", "slaapt", "blij", "schrik", "juich", "praat", "wuif", "hap"]
const EIGEN := ["openA", "openB", "kraaiA", "kraaiM", "kraaiB", "kraaitA", "kraaitB", "bord", "bord_praatA", "bord_praatB", "wijs_praatA", "wijs_praatB", "borstA", "borstB", "snavel", "kwispelA", "kwispelB", "vliegA", "vliegB"]
const GEVOEL := ["neutraal", "blij", "sip", "schrik", "denkt", "boos", "lacht", "slaap", "kraait", "duizelig"]
const OOG := Color("#4F3D37")
const KEEL := Color("#7A3340")
const MOND := Color("#6E3444")

static var _vel := {}

func _lees(pad: String) -> Array:
	if not _vel.has(pad):
		var img := Image.new()
		if img.load_png_from_buffer(FileAccess.get_file_as_bytes("res://beeld/%s.png" % pad)) != OK: fout(pad + ": geen plaatje")
		img.convert(Image.FORMAT_RGBA8)
		_vel[pad] = [img, JSON.parse_string(FileAccess.get_file_as_string("res://beeld/%s.json" % pad))]
	return _vel[pad]

func _plaat(vel: String, naam: String) -> Image:
	var q: Dictionary = _lees(vel)[1]["platen"].get(naam, {})
	if not q.is_empty(): return (_lees(vel)[0] as Image).get_region(Rect2i(q["x"], q["y"], q["b"], q["h"]))
	fout("%s: geen plaat '%s'" % [vel, naam])
	return Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)

func _vak(vel: String, naam: String) -> Rect2i:
	var q: Dictionary = _lees(vel)[1]["platen"].get(naam, {"dx": 0, "dy": 0, "b": 0, "h": 0})
	return Rect2i(q["dx"], q["dy"], q["b"], q["h"])

func _haan(houding: String, kant := 0) -> Image: return _plaat("dieren/haan", "haan/%s/%d" % [houding, kant])
func _los(naam: String) -> Image: return _plaat("figuren5", "haan/" + naam)
func _lvak(naam: String) -> Rect2i: return _vak("figuren5", "haan/" + naam)

func _tel(img: Image, f: Callable) -> int:
	var n := 0
	for y in img.get_height(): for x in img.get_width(): if img.get_pixel(x, y).a > 0.5 and f.call(img.get_pixel(x, y)): n += 1
	return n

static func _is(a: Color, b: Color, af := 0.02) -> bool: return absf(a.r - b.r) < af and absf(a.g - b.g) < af and absf(a.b - b.b) < af
static func _is_oog(k: Color) -> bool: return _is(k, OOG)
## Zo diep kijk je in zijn bek: die donkere kleur, in het licht of in de schaduw (zoals _toon in kern/dier_rond.gd).
static func _is_keel(k: Color) -> bool:
	return [KEEL.lerp(Color.WHITE, 0.2), KEEL.lerp(Color.WHITE, 0.1), KEEL * Color(0.97, 0.97, 0.97), KEEL * Color(0.90, 0.89, 0.92), KEEL * Color(0.82, 0.80, 0.88), KEEL * Color(0.74, 0.71, 0.81)].any(func(q: Color) -> bool: return _is(k, q, 0.008))
static func _is_rood(k: Color) -> bool: return (k.h < 0.03 or k.h > 0.97) and k.s > 0.55 and k.v > 0.6

# ------------------------------------------------------------------ de houdingen

func test_elke_houding_van_alle_kanten() -> void:
	for h: String in GEWOON + EIGEN: for r in 4: waar(_lees("dieren/haan")[1]["platen"].has("haan/%s/%d" % [h, r]), "%s van kant %d" % [h, r])
	for p: Array in [["loopA", "loopB"], ["loopA", "loopM"], ["praatA", "praatB"], ["rust", "kijk"], ["rust", "knipper"], ["rust", "openA"], ["openA", "openB"], ["kraaiA", "kraaiM"], ["kraaiM", "kraaiB"], ["kraaitA", "kraaitB"], ["rust", "bord"], ["wijs", "bord"], ["bord_praatA", "bord_praatB"], ["wijs_praatA", "wijs_praatB"], ["borstA", "borstB"],
			["schrikA", "schrikB"], ["slaaptA", "slaaptB"], ["wuifA", "wuifB"], ["vliegA", "vliegB"], ["kwispelA", "kwispelB"], ["juichA", "juichB"], ["hap1", "hap2"], ["zit", "rust"], ["sip", "rust"]]:
		waar(_haan(p[0]).get_data() != _haan(p[1]).get_data(), "%s en %s verschillen" % p)

## Slank, niet groter dan jij, en zijn poten zijn smal genoeg voor een krat en voor de pijl.
func test_maat_en_voeten() -> void:
	var konijn := _vak("dieren/konijn", "konijn/rust/0")
	for r in 4:
		var v := _vak("dieren/haan", "haan/rust/%d" % r)
		waar(v.size.x <= 54 and v.size.y <= 60, "niet te groot: %s van kant %d" % [v.size, r])
	waar(_vak("dieren/haan", "haan/rust/0").size.y <= konijn.size.y + 2, "niet groter dan jij")
	for h: String in ["rust", "openA", "praatA", "bord", "kraaiB", "slaaptA", "loopA", "loopB"]:
		var onder := _vak("dieren/haan", "haan/%s/0" % h).end.y
		waar(onder >= 2 and onder <= konijn.end.y + 4, "%s: hij staat op de grond: %d" % [h, onder])
	var img := _haan("rust")
	var v := _vak("dieren/haan", "haan/rust/0")
	var links := 99
	var rechts := -99
	for y in range(img.get_height() - 8, img.get_height()): for x in img.get_width():
		if img.get_pixel(x, y).a > 0.5: links = mini(links, x + v.position.x); rechts = maxi(rechts, x + v.position.x)
	waar(links >= -11 and rechts <= 13, "zijn poten passen op een krat en op de pijl: %d tot %d" % [links, rechts])
	waar(_vak("dieren/haan", "haan/vliegA/0").end.y < 0, "in de lucht is hij van de grond")

## Zijn ogen en zijn kam: altijd te zien van voren, en geen ogen in zijn achterhoofd.
func test_ogen_en_kam() -> void:
	for r: int in [0, 3]:
		for h: String in ["rust", "openA", "praatA", "praatB", "bord", "wijs", "loopA", "loopB", "blijB", "hap1"]: waar(_tel(_haan(h, r), _is_oog) >= (9 if h != "blijB" else 6), "%s heeft ogen, kant %d: %d" % [h, r, _tel(_haan(h, r), _is_oog)])
	gelijk(_tel(_haan("rust", 1), _is_oog), 0, "geen ogen in zijn achterhoofd")
	for h: String in GEWOON.slice(0, 23) + EIGEN: for r: int in [0, 1]: waar(_tel(_haan(h, r), _is_rood) >= 40, "%s: zijn kam en zijn lellen, kant %d: %d" % [h, r, _tel(_haan(h, r), _is_rood)])

## Zo staat hij al drie dagen: van ver zie je dat zijn snavel wijd open is. En als hij roept ook.
func test_zijn_snavel_gaat_open() -> void:
	gelijk(_tel(_haan("rust"), _is_keel), 0, "dicht is dicht")
	for h: String in ["openA", "openB", "praatA", "bord_praatA", "wijs_praatA", "kraaiB", "kraaitA"]: for r: int in [0, 3]: waar(_tel(_haan(h, r), _is_keel) >= 8, "%s: je kijkt in zijn keel, kant %d: %d" % [h, r, _tel(_haan(h, r), _is_keel)])
	waar(_tel(_haan("praatB"), _is_keel) < _tel(_haan("praatA"), _is_keel), "en als hij praat gaat hij open en dicht")

## Slapen: op een poot, ineengedoken, met zijn ogen dicht.
func test_slapen() -> void:
	waar(_vak("dieren/haan", "haan/slaaptA/0").size.y < _vak("dieren/haan", "haan/rust/0").size.y - 2, "hij zakt in elkaar")
	waar(_tel(_haan("slaaptA"), func(k: Color) -> bool: return k == Color.WHITE) < 2, "zijn ogen zijn dicht")
	var breed := func(h: String) -> int:                                  # zo breed zijn zijn poten op de onderste drie rijen
		var img := _haan(h)
		var van := 99
		var tot := -1
		for y in range(img.get_height() - 3, img.get_height()): for x in img.get_width(): if img.get_pixel(x, y).a > 0.5: van = mini(van, x); tot = maxi(tot, x)
		return tot - van + 1
	waar(breed.call("slaaptA") < 14, "hij staat op een poot: %d breed" % breed.call("slaaptA"))

# ------------------------------------------------------------------ in het spel

func test_in_de_wereld() -> void:
	var h := await hoofd()
	var w: Scherm = await h.ga("wereld", {"plek": "kade"}.merged(Reis.SPELERS))
	gelijk(PratendPortret.plaat("haan"), "haan", "hij heeft een eigen vel")
	gelijk(PratendPortret.portret("haan"), "haan", "en een eigen portret")
	var n: Node2D = w.zet_dier({"id": "haan", "plaat": "haan", "staplek": "midden"})
	gelijk(n.atlas(), "haan", "hij staat er")
	for q: Array in [["open", "open"], ["praat", "praat"], ["kraait", "kraait"], ["slaapt", "slaapt"], ["bord", "bord"]]:
		n.houding = q[0]
		waar(n.beeld().begins_with(q[1]), "%s: %s" % [q[0], n.beeld()])
	n.houding = ""
	waar(n.gezicht().has_point(n.position + Vector2(0, -34)), "het spel weet waar zijn ogen zijn: %s" % n.gezicht())
	Hoofd.rust = false                                                    # anders staat hij stil
	# kraaien: eerst een teug, dan omhoog, dan alles eruit, en dan staat hij weer gewoon
	n.doe("kraai", 1200)
	var gezien := []
	for i in 40:
		n._leef(0.04)
		if gezien.is_empty() or gezien[-1] != n.beeld(): gezien.append(n.beeld())
	gelijk(gezien.slice(0, 3), ["kraaiA", "kraaiM", "kraaiB"], "kraaien gaat in drie stappen")
	waar(not n.beeld().begins_with("kraai"), "en dan is het om: " + n.beeld())
	# wegvliegen: klapperend omhoog, en dan is hij er niet meer
	w.vlieg_weg("haan", Vector2(120, -330), 0.2)
	waar(n.beeld() in ["vliegA", "vliegB"], "hij klappert: " + n.beeld())
	waar(w.dier("haan") == null, "en de wereld rekent niet meer op hem")
	await boom().create_timer(0.6).timeout
	waar(not is_instance_valid(n), "weg is hij")
	ruim_op()

func test_portret() -> void:
	var alle := {}
	for g: String in GEVOEL:
		for m: String in ["0", "1", "2", "dicht"]:
			var img := _plaat("portretten/haan", "haan/%s/%s" % [g, m])
			gelijk(img.get_size(), Vector2i(88, 97), "%s %s" % [g, m])
			var s := img.get_data()
			if alle.has(s) and not (g in ["lacht", "slaap", "kraait"] and m == "dicht") and not (g == "slaap" and m == "0"): fout("%s/%s is hetzelfde als %s" % [g, m, alle[s]])
			alle[s] = g + "/" + m
		var dicht := _plaat("portretten/haan", "haan/%s/0" % g)
		var open_ := _plaat("portretten/haan", "haan/%s/2" % g)
		var diep := func(k: Color) -> bool: return _is(k, MOND, 0.01)
		waar(_tel(open_, diep) >= _tel(dicht, diep) + (30 if g != "slaap" else 8), "%s: zijn snavel gaat open: %d en %d" % [g, _tel(dicht, diep), _tel(open_, diep)])
		if not g in ["kraait", "duizelig"]: gelijk(dicht.get_region(Rect2i(0, 0, 88, 40)).get_data() == open_.get_region(Rect2i(0, 0, 88, 40)).get_data(), true, g + ": het hoofd wiebelt niet")

# ------------------------------------------------------------------ op de wijzer, en om de deur

func test_losse_platen() -> void:
	for k in 8: for n: String in ["haan/draai#%d" % k, "haan/draai_praat#%d" % k, "haan/draai_duizelig#%d" % k]: waar(Platen.heeft("figuren", n), n)
	for n: String in ["jamien", "jasaar"]: for wat: String in ["#0", "#knipper", "_praat#0", "_praat#1", "_moe#0", "_moe_praat#0", "_moe_praat#1", "_slaap#0", "_slaap#1"]: waar(Platen.heeft("figuren", "haan/" + n + wat), n + wat)
	for n: String in ["deur_rechts", "deur_links"]: for wat: String in ["_komt#0", "_komt#1", "#0", "#knipper", "_praat#0", "_praat#1", "_schrik#0"]: waar(Platen.heeft("figuren", "haan/" + n + wat), n + wat)

## Hoe ver zijn snavel naar rechts of naar links wijst: het midden van alles wat oranje is, boven zijn poten.
func _snavel(naam: String) -> float:
	var img := _los(naam)
	var v := _lvak(naam)
	var som := 0.0
	var n := 0
	for y in img.get_height(): for x in img.get_width():
		var k := img.get_pixel(x, y)
		if k.a < 0.5 or y + v.position.y > -24 or not (k.h > 0.082 and k.h < 0.091 and k.s > 0.58 and k.v > 0.7): continue
		som += x + v.position.x
		n += 1
	return som / n if n > 0 else INF

## Acht standen, een achtste slag per keer: 0 kijkt naar rechts, 2 naar je toe, 4 naar links, 6 van je af. Zo draait hij gelijk met de pijl.
func test_draaien() -> void:
	for n: String in ["draai", "draai_praat", "draai_duizelig"]:
		for k in 8:
			var v := _lvak("%s#%d" % [n, k])
			waar(v.size.y >= 46 and v.size.y <= 60 and v.end.y >= 1 and v.end.y <= 6, "%s#%d: hij staat op de pijl: %s" % [n, k, v])
			waar(_los("%s#%d" % [n, k]).get_data() != _los("%s#%d" % [n, (k + 1) % 8]).get_data(), "%s#%d is een andere stand dan de volgende" % [n, k])
		waar(_snavel(n + "#0") > 10.0, "stand 0 kijkt naar rechts: %.1f" % _snavel(n + "#0"))
		waar(_snavel(n + "#4") < -10.0, "stand 4 naar links: %.1f" % _snavel(n + "#4"))
		waar(absf(_snavel(n + "#2")) < 4.0, "stand 2 naar jou: %.1f" % _snavel(n + "#2"))
		waar(_snavel(n + "#1") > 3.0 and _snavel(n + "#3") < -3.0, "1 en 3 ertussenin: %.1f en %.1f" % [_snavel(n + "#1"), _snavel(n + "#3")])
	for k: int in [1, 2, 3]: waar(_tel(_los("draai#%d" % k), _is_oog) >= 9, "van voren zie je zijn ogen (%d)" % k)
	for k: int in [5, 6, 7]: gelijk(_tel(_los("draai#%d" % k), func(q: Color) -> bool: return q == Color.WHITE), 0, "van achteren niet (%d)" % k)
	for k: int in [0, 1, 2, 3, 4]: waar(_tel(_los("draai_duizelig#%d" % k), func(q: Color) -> bool: return q == Color.WHITE) >= 12, "duizelig: er draait iets in zijn ogen (%d)" % k)

## Hij wijst met zijn snavel de kant op die er staat, en valt dan in slaap, ook naar links onder de vleugel die je ziet.
func test_wijzen_en_slapen() -> void:
	for h: String in ["#0", "_praat#0"]:
		waar(_snavel("jamien" + h) > 14.0, "jamien%s: %.1f" % [h, _snavel("jamien" + h)])
		waar(_snavel("jasaar" + h) < -14.0, "jasaar%s: %.1f" % [h, _snavel("jasaar" + h)])
	for n: String in ["jamien", "jasaar"]:
		waar(_lvak(n + "_slaap#0").size.y < _lvak(n + "#0").size.y - 4, n + ": hij zakt in elkaar")
		waar(_tel(_los(n + "_slaap#0"), _is_oog) in range(4, 16), "%s: een oog, en dat is dicht: %d" % [n, _tel(_los(n + "_slaap#0"), _is_oog)])
		waar(_los(n + "_slaap#0").get_data() != _los(n + "_slaap#1").get_data(), n + ": hij ademt")

## Alleen zijn kop om de deur: niets komt over de rand, en hij past in een opening van 38 breed.
func test_om_de_deur() -> void:
	waar(_lvak("deur_rechts_komt#0").size.x < _lvak("deur_rechts_komt#1").size.x - 5 and _lvak("deur_rechts_komt#1").size.x < _lvak("deur_rechts#0").size.x - 3, "hij komt in stappen tevoorschijn")
	for h: String in ["_komt#0", "_komt#1", "#0", "#knipper", "_praat#0", "_praat#1", "_schrik#0"]:
		var r := _lvak("deur_rechts" + h)
		var l := _lvak("deur_links" + h)
		waar(r.end.x <= 1 and r.position.x >= -34, "deur_rechts%s blijft links van de rand: %s" % [h, r])
		waar(l.position.x >= -1 and l.end.x <= 34, "deur_links%s blijft rechts van de rand: %s" % [h, l])
		waar(r.end.y <= -8 and l.end.y <= -7 and r.position.y > -60 and l.position.y > -60, "%s: je ziet geen poten, en hij past onder de bovenkant: %s %s" % [h, r, l])
	for n: String in ["deur_rechts#0", "deur_links#0"]: waar(_tel(_los(n), _is_oog) >= 24, "%s: je ziet allebei zijn ogen: %d" % [n, _tel(_los(n), _is_oog)])

# ------------------------------------------------------------------ Rana en Nabil, op de markt en in de leeszaal

## Rana heeft bolle wangen en een masker op haar kop, en haar portret ook. Nabil zakt steeds verder door zijn poten, en krijgt een kaartje op zijn pet.
func test_rana_en_nabil() -> void:
	for id: String in ["rana@vol", "nabil@kaartje"]:
		gelijk(PratendPortret.portret(id), id, id + " heeft een eigen portret")
		gelijk(PratendPortret.plaat(id), id, "en een eigen vel")
		for g: String in ["neutraal", "blij", "sip", "schrik", "lacht"]: for m: String in ["0", "1", "2", "dicht"]: waar(_lees("portretten/" + id)[1]["platen"].has("%s/%s/%s" % [id, g, m]), "%s: %s %s" % [id, g, m])
	var breed := func(vel: String, naam: String) -> int:                 # hoe breed het gezicht is ter hoogte van de wangen
		var img := _plaat(vel, naam)
		return range(88).filter(func(x: int) -> bool: return img.get_pixel(x, 76).a > 0.5).size()
	waar(breed.call("portretten/rana@vol", "rana@vol/neutraal/0") >= breed.call("portretten/rana", "rana/neutraal/0") + 10, "bolle wangen")
	for h: String in ["sjouw", "sjouwA", "sjouwM", "sjouwB", "sjouw_praatA", "sjouw_praatB"]: for r in 4: waar(_lees("dieren/nabil@kist")[1]["platen"].has("nabil@kist/%s/%d" % [h, r]), "nabil@kist: %s van kant %d" % [h, r])
	var pet := func(h: String) -> int:                                   # de bovenste rij van zijn pet, vanaf de grond
		var img := _plaat("dieren/nabil@kist", "nabil@kist/%s/0" % h)
		var v := _vak("dieren/nabil@kist", "nabil@kist/%s/0" % h)
		for y in img.get_height(): for x in range(maxi(0, 8 - v.position.x), mini(img.get_width(), 20 - v.position.x)): if _is(img.get_pixel(x, y), Color("#6FA3DC").lerp(Color.WHITE, 0.10), 0.03): return y + v.position.y
		return 0
	waar(pet.call("rust") < pet.call("sip") and pet.call("sip") < pet.call("sjouw"), "steeds krommer: %d, %d en %d" % [pet.call("rust"), pet.call("sip"), pet.call("sjouw")])
	var kaart := func(k: Color) -> bool: return _is(k, Color("#FFF6E2"), 0.03)
	for r: int in [0, 3]: waar(_tel(_plaat("dieren/nabil@kaartje", "nabil@kaartje/rust/%d" % r), kaart) >= 30, "het kaartje is te zien, kant %d" % r)

func test_klein() -> void:
	var som := 0
	for f: String in ["dieren/haan", "portretten/haan", "figuren5"]: for e: String in ["png", "json"]: som += FileAccess.get_file_as_bytes("res://beeld/%s.%s" % [f, e]).size()
	waar(som < 230000, "samen onder de 230 kB: %d" % som)
