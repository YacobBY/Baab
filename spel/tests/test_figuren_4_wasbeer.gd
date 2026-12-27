# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De wasbeer van het winkeltje en Zayn de bij (gereedschap/kunst/kern/dieren/wasbeer.gd, wasbeer@heel.gd en zayn.gd, en spel/ui/zayn.gd): kunnen ze wat hoofdstukje 3 vraagt, past ze achter haar toonbank,
## en is hij zo groot als een lichtje?
const Zayn := preload("res://ui/zayn.gd")

const ACHTER := ["rust", "knipper", "kijk", "praat", "praatA", "praatB", "blijA", "blijB", "sip", "schrikA", "schrikB", "juichA", "juichB", "wijs", "wijs_praatA", "wijs_praatB", "wuifA", "wuifB", "hap1", "hap2", "slaaptA", "poetstA", "poetstB", "poetst_praatA", "poetst_praatB",
	"orenA", "orenB", "oren_praatA", "oren_praatB", "schuim", "schuim_knipper", "schuim_praatA", "schuim_praatB", "veegtA", "veegtB", "schuift", "schuift_praatA", "schuift_praatB", "teltA", "teltB", "klaptA", "klaptB", "deeltA", "deeltB", "scheptA", "scheptB",
	"schenktA", "schenktB", "geeft", "geeft_praatA", "geeft_praatB", "geeft_ijs", "geeft_ijs_praatA", "geeft_ijs_praatB"]
const HEEL := ["rust", "knipper", "kijk", "praat", "praatA", "praatB", "blijA", "blijB", "wijs", "schuim", "schuim_praatA", "wuifA", "klaptA", "klaptB", "loopA", "loopM", "loopB", "duwtA", "duwtB"]
const GEVOEL := ["neutraal", "blij", "sip", "schrik", "denkt", "boos", "lacht", "slaap", "schuim"]
const OOG := Color("#2F2327")

static var _vel := {}

func _lees(pad: String) -> Array:
	if not _vel.has(pad):
		var img := Image.new()
		if img.load_png_from_buffer(FileAccess.get_file_as_bytes("res://beeld/%s.png" % pad)) != OK: fout(pad + ": geen plaatje")
		img.convert(Image.FORMAT_RGBA8)
		_vel[pad] = [img, JSON.parse_string(FileAccess.get_file_as_string("res://beeld/%s.json" % pad))]
	return _vel[pad]

func _q(wie: String, h: String, r := 0) -> Dictionary: return _lees("dieren/" + wie)[1]["platen"].get("%s/%s/%d" % [wie, h, r], {})
func _vak(wie: String, h: String, r := 0) -> Rect2i:
	var q := _q(wie, h, r)
	return Rect2i(q["dx"], q["dy"], q["b"], q["h"]) if not q.is_empty() else Rect2i()
func _plaat(wie: String, h: String, r := 0) -> Image:
	var q := _q(wie, h, r)
	return (_lees("dieren/" + wie)[0] as Image).get_region(Rect2i(q["x"], q["y"], q["b"], q["h"])) if not q.is_empty() else Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)

func _tel(img: Image, f: Callable) -> int:
	var n := 0
	for y in img.get_height(): for x in img.get_width(): if img.get_pixel(x, y).a > 0.5 and f.call(img.get_pixel(x, y)): n += 1
	return n
static func _is_oog(k: Color) -> bool: return absf(k.r - OOG.r) < 0.02 and absf(k.g - OOG.g) < 0.02 and absf(k.b - OOG.b) < 0.02
static func _is_geel(k: Color) -> bool: return k.h > 0.10 and k.h < 0.14 and k.s > 0.45 and k.v > 0.6

# ------------------------------------------------------------------ de wasbeer

func test_elke_houding() -> void:
	for h: String in ACHTER: for r: int in [0, 3]: waar(not _q("wasbeer", h, r).is_empty(), "wasbeer/%s van kant %d" % [h, r])
	for h: String in HEEL: for r in 4: waar(not _q("wasbeer@heel", h, r).is_empty(), "wasbeer@heel/%s van kant %d" % [h, r])
	for p: Array in [["poetstA", "poetstB"], ["orenA", "orenB"], ["praatA", "praatB"], ["rust", "kijk"], ["rust", "schuim"], ["scheptA", "scheptB"], ["schenktA", "schenktB"], ["deeltA", "deeltB"], ["klaptA", "klaptB"], ["teltA", "teltB"], ["veegtA", "veegtB"], ["geeft", "geeft_ijs"]]:
		waar(_plaat("wasbeer", p[0]).get_data() != _plaat("wasbeer", p[1]).get_data(), "%s en %s verschillen" % p)
	waar(_plaat("wasbeer@heel", "duwtA").get_data() != _plaat("wasbeer@heel", "duwtB").get_data(), "duwen gaat om en om")

## Achter de toonbank: hoogstens 46 hoog boven het blad, en smal genoeg voor de emmer en de ijskar. Wat eronder uitsteekt zijn alleen haar poten en wat ze vasthoudt.
func test_achter_de_toonbank() -> void:
	for h: String in ACHTER:
		var v := _vak("wasbeer", h)
		waar(v.position.y >= -46, "%s: %d hoog boven het blad" % [h, -v.position.y])
		waar(v.end.y <= 20, "%s: haar poten blijven op het blad: %d" % [h, v.end.y])
		var img := _plaat("wasbeer", h)
		waar(_tel(img.get_region(Rect2i(0, mini(-v.position.y, img.get_height() - 1), img.get_width(), maxi(1, v.end.y))), _is_geel) == 0, "%s: haar schort zit achter het blad" % h)
	for h: String in ["rust", "knipper", "praatA", "praatB", "blijA", "schuim"]: waar(_vak("wasbeer", h).size.x <= 54, "%s: %d breed" % [h, _vak("wasbeer", h).size.x])
	waar(_vak("wasbeer", "rust").end.y >= 6, "ze staat er met haar poten op")

func test_haar_gezicht() -> void:
	for wie: String in ["wasbeer", "wasbeer@heel"]: for h: String in ["rust", "praatA", "praatB", "schuim"]: for r: int in [0, 3]:
		waar(_tel(_plaat(wie, h, r), _is_oog) >= 24, "%s/%s heeft ogen, kant %d: %d" % [wie, h, r, _tel(_plaat(wie, h, r), _is_oog)])
	gelijk(_tel(_plaat("wasbeer@heel", "rust", 1), func(k: Color) -> bool: return k == Color.WHITE), 0, "geen ogen in haar achterhoofd")

func test_maat_heel() -> void:
	for r in 4:
		var v := _vak("wasbeer@heel", "rust", r)
		waar(v.size.x <= 60 and v.size.y <= 62 and v.end.y >= 2 and v.end.y <= 12, "ze staat op de vloer: %s van kant %d" % [v, r])

func test_portret() -> void:
	var alle := {}
	for g: String in GEVOEL: for m: String in ["0", "1", "2", "dicht"]:
		var q: Dictionary = _lees("portretten/wasbeer")[1]["platen"].get("wasbeer/%s/%s" % [g, m], {})
		waar(not q.is_empty() and Vector2i(q["b"], q["h"]) == Vector2i(88, 97), "portret %s %s" % [g, m])
		if q.is_empty() or not m in ["0", "2"]: continue
		var s := (_lees("portretten/wasbeer")[0] as Image).get_region(Rect2i(q["x"], q["y"], 88, 97)).get_data()
		waar(not alle.has(s), "%s/%s is hetzelfde als %s" % [g, m, alle.get(s, "")])
		alle[s] = g + "/" + m

func test_in_de_wereld() -> void:
	var h := await hoofd()
	var w: Scherm = await h.ga("wereld", {"plek": "kade"}.merged(Reis.SPELERS))
	gelijk(PratendPortret.portret("wasbeer"), "wasbeer", "ze heeft een eigen portret")
	var n: Node2D = w.zet_dier({"id": "wasbeer", "plaat": "wasbeer", "staplek": "midden"})
	gelijk(n.atlas(), "wasbeer", "ze staat er")
	waar(not n.mag_wippen(), "achter haar toonbank wipt ze niet op")
	for k in 4:
		n.kijkt = k
		n.houding = "poetst"
		waar(n.beeld() in ["poetstA", "poetstB"] and Platen.heeft("dieren", "wasbeer/%s/%d" % [n.beeld(), n.kant()]), "poetsen, kijkt %d: %s/%d" % [k, n.beeld(), n.kant()])
	n.houding = "telt"
	waar(n.beeld() in ["teltA", "teltB"], "ze telt de lichtjes na: " + n.beeld())
	n.houding = ""
	waar(n.vlak().encloses(n.gezicht()), "het spel weet waar haar ogen zijn")
	var heel: Node2D = w.zet_dier({"id": "wasbeer", "plaat": "wasbeer@heel", "staplek": "midden"})
	gelijk(heel.atlas(), "wasbeer@heel", "en voor de toonbank langs")
	waar(heel.mag_wippen(), "daar wel")
	ruim_op()

# ------------------------------------------------------------------ Zayn

## Een lichtje van Zaaj is op de knikkerbaan 9 tot 13 breed: zo groot is hij ook, met zijn vleugels erboven.
func test_zayn_is_zo_groot_als_een_lichtje() -> void:
	for naam: String in ["hangtA", "hangtB", "blijA", "blijB"]:
		var v := _vak("zayn", naam)
		waar(v.size.x >= 11 and v.size.x <= 14 and v.size.y <= 13, "%s: %s" % [naam, v.size])
		waar(v.end.y == 4 and v.has_point(Vector2i.ZERO), "%s: (0, 0) is het midden van zijn lijf: %s" % [naam, v])
	for naam: String in ["zit", "zit_blij", "zit_dicht"]: gelijk(_vak("zayn", naam).end.y, 0, naam + ": hij zit erop, en niet erin")
	waar(_plaat("zayn", "hangtA").get_data() != _plaat("zayn", "hangtB").get_data(), "zijn vleugels gaan")

func test_zayn_op_een_plek() -> void:
	var h := await hoofd()
	var w: Scherm = await h.ga("wereld", {"plek": "kade"}.merged(Reis.SPELERS))
	var bij: Node = Zayn.maak(w, Vector2(100, 120))
	gelijk(bij.position, Vector2(100, 120), "hij hangt waar je het zegt")
	waar(bij.vlak().size.x >= 36 and bij.vlak().has_point(Vector2(100, 120)), "een vinger raakt hem makkelijk")
	await bij.vliegt(Vector2(60, 90))
	gelijk(bij.plek(), Vector2(60, 90), "in de rust-stand is hij er meteen")
	bij.zit(Vector2(60, 95))
	waar(bij.zittend, "hij zit")
	waar(bij.texture != null, "en je ziet hem")
	Hoofd.rust = false
	bij.kijkt = 1.0
	bij.vliegt(Vector2(20, 90), 0.2)
	await boom().create_timer(0.5).timeout
	gelijk(bij.plek().round(), Vector2(20, 90), "anders vliegt hij erheen")
	gelijk(bij.kijkt, -1.0, "en kijkt de kant op die hij op gaat")
	waar(not bij.zittend, "hij hangt weer")
	ruim_op()
