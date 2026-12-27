# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://tests/dierproef.gd"
## Wie er al was, in de nieuwe houdingen van verhaal 5, en het kleine leven (gereedschap/kunst/kern/dieren/nabil@broodkist.gd en de rest, onderdelen/figuren11.gd, beeld1/dolfijn.gd): is Nabil in de kist Faa,
## is Stip wit, is zijn tong zwart, en is iemand met iets erbij nog net zo groot als zonder?
const ZWART := ["rust", "knipper", "kijk", "praatA", "praatB", "tongA", "tongB", "tong_praatA", "tong_praatB", "liktA", "liktB", "dicht", "dicht_praatA", "dicht_praatB"]
const KIST := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "schrikA", "blaastA", "blaastB", "blaast_praatA", "broodjeA", "broodjeB", "broodje_praatA", "pet_rust", "pet_knipper", "pet_praatA", "pet_praatB"]
const LANTAARN := ["rust", "knipper", "kijk", "praatA", "praatB", "loopA", "loopM", "loopB", "blijA", "blijB", "hoog", "hoog_praatA", "hoog_praatB"]
const KOPJES := ["rust", "knipper", "kijk", "praatA", "praatB", "loopA", "loopM", "loopB", "blijA", "blijB", "geeft", "geeft_praatA", "geeft_praatB", "leeg", "leeg_praatA", "leeg_praatB"]
const MEEL := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "wijs", "hupA", "hupB", "hupC", "hupD"]
const SPONS := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "wijs", "loopA", "loopM", "loopB"]
const MAND := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "schrikA", "schrikB", "hap1", "hap2", "staartA", "staartB", "dicht", "leeg"]
const HOOPJE := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "juichA", "juichB", "trots", "trots_praatA", "trots_praatB", "schuiftA", "schuiftB", "schuift_praatA", "schuift_praatB"]
const LOS := ["krab/bordje#0", "krab/bordje#hoog", "krab/bordje#knip", "krab/loopt#0", "krab/loopt#1", "krab/leeg#0", "krab/leeg#blij", "vis/hangt#0", "vis/hangt#1", "vis/kijkt#0", "vis/kijkt#knipper", "vis/op#0", "vis/neer#0", "meeuw/slaapt#0", "meeuw/slaapt#1", "meeuw/wakker#0",
	"schildpad/poot#0", "schildpad/poot#1", "schildpad/poot#2", "schildpad/poot#pak0", "schildpad/poot#pak1", "schildpad/poot#pak2", "schildpad/poot_groot#0", "schildpad/poot_groot#pak2", "dana/bal#0", "dana/bal#1", "dana/bal#2", "dana/bal#3"]

static func _inkt(k: Color) -> bool: return k.v < 0.36 and k.b > k.r and k.b > k.g and k.s > 0.2
static func _grijs(k: Color) -> bool: return k.h > 0.55 and k.h < 0.68 and k.s < 0.35 and k.v > 0.5
static func _rood(k: Color) -> bool: return (k.h > 0.96 or k.h < 0.03) and k.s > 0.55
static func _zand(k: Color) -> bool: return k.h > 0.08 and k.h < 0.13 and k.s > 0.28 and k.s < 0.55 and k.v > 0.7

func test_elke_houding() -> void:
	_houdingen("nabil@zwart", ZWART, [0, 3])
	_houdingen("nabil@broodkist", KIST, [0, 3])
	_houdingen("nabil@lantaarn", LANTAARN + ["achter_om"], [0, 1, 2, 3])
	_houdingen("baba@kopjes", KOPJES, [0, 1, 2, 3])
	_houdingen("stip@meel", MEEL, [0, 1, 2, 3])
	_houdingen("stip@meel", ["niestA", "niestB", "schudA", "schudB"], [0, 3])
	_houdingen("konijn@spons", SPONS + ["veegtA", "veegtB"], [0, 1, 2, 3])
	_houdingen("rana@broodmand", MAND, [0, 3])
	_houdingen("rana@hoopje", HOOPJE, [0, 3])
	_houdingen("rana@roetsj", ["rust", "praatA", "praatB", "roetsjA", "roetsjB", "roetsj_praatA", "roetsj_praatB"], [0, 3])

## Met iets erbij is hij nog net zo groot: hij past dan op dezelfde staplekken.
func test_net_zo_groot() -> void:
	for q: Array in [["nabil", "nabil@zwart", 0], ["nabil", "nabil@lantaarn", 6], ["baba", "baba@kopjes", 4], ["stip", "stip@meel", 0], ["konijn", "konijn@spons", 4]]:
		for r: int in [0, 3]:
			var a := _rechthoek("dieren/" + q[0], q[0] + "/rust/%d" % r)
			var b := _vak(q[1], "rust", r)
			waar(absi(a.size.y - b.size.y) <= 7 and absi(a.end.y - b.end.y) <= 7, "%s is zo hoog als zonder, en staat op dezelfde vloer: %s en %s" % [q[1], a, b])
			if q[2] == 0: waar(absi(a.size.x - b.size.x) <= 2, "%s: %s en %s" % [q[1], a, b])

func test_zijn_tong_is_zwart() -> void:
	for r: int in [0, 3]:
		waar(_tel(_plaat("nabil@zwart", "tongA", r), _inkt) >= _tel(_plaat("nabil@zwart", "rust", r), _inkt) + 25, "je ziet hem, kant %d: %d" % [r, _tel(_plaat("nabil@zwart", "tongA", r), _inkt)])

func test_stip_is_wit() -> void:
	var licht := func(k: Color) -> bool: return k.v > 0.75 and k.s < 0.16
	waar(_tel(_plaat("stip@meel", "rust"), licht) > 3 * _tel(_rauw_stip(), licht), "veel witter dan anders")
	waar(Hup.kan("stip@meel"), "ze springt gewoon verder")
	for h: String in MEEL + ["niestA", "niestB", "schudA", "schudB"]:
		var a := Platen.anker("dieren", "stip@meel/" + h, "stip", 0)
		waar(a != Vector2.INF, h + ": het spel weet waar haar stip is")
		if a == Vector2.INF: continue
		var k := _plaat("stip@meel", h).get_pixelv(Vector2i(a) - _vak("stip@meel", h).position)
		waar(k.h > 0.09 and k.h < 0.17 and k.s > 0.35, "%s: en die is nog goud (%s)" % [h, k])

func _rauw_stip() -> Image: return _beeld("dieren/stip", "stip/rust/0")

# ------------------------------------------------------------------ Faa en Dhaal

## Faa past over Nabil in de kist: zijn kop om zijn oog heen, en zijn slurf plat over de rand. Zijn oog is het gaatje, en waar het lichtje hoort is niets: daar zweeft zijn pet.
func test_faa_past_over_nabil() -> void:
	var l: Array = _lees("dieren/nabil@broodkist")[1]["rollen"]["nabil@broodkist"]["letter"]
	var vak := Rect2(l[0], l[1], l[2], l[3])
	for h: String in ["rust", "praatA", "blaastA", "broodjeA"]:
		var punten := _letter_past("faa", vak, "dieren/nabil@broodkist", "nabil@broodkist/%s/0" % h)
		gelijk(punten.size(), 1, "een lichtje")
		waar(punten[0].y < _vak("nabil@broodkist", h).position.y + 4 or not _vak("nabil@broodkist", h).has_point(punten[0]) or _plaat("nabil@broodkist", h).get_pixelv(punten[0] - _vak("nabil@broodkist", h).position).a < 0.5, h + ": boven zijn kop is plaats voor de pet")

## Hij past in een kist van 76 breed: alles boven de rand, behalve een stukje slurf.
func test_nabil_in_de_kist() -> void:
	for h: String in KIST:
		var v := _vak("nabil@broodkist", h)
		waar(v.end.y <= 6, "%s: onder de rand zie je hem niet: %d" % [h, v.end.y])
		waar(v.position.x >= -44 and v.end.x <= 44, "%s: niet breder dan de kist: %s" % [h, v])
	waar(_vak("nabil@broodkist", "rust").position.y >= -50, "en niet te hoog")

func test_het_kleine_leven() -> void:
	for n: String in LOS: waar(_rechthoek("figuren11", n).size.x > 0, n)
	for p: Array in [["vis/hangt#0", "vis/hangt#1"], ["meeuw/slaapt#0", "meeuw/slaapt#1"], ["krab/loopt#0", "krab/loopt#1"], ["vis/kijkt#0", "vis/kijkt#knipper"]]: waar(_beeld("figuren11", p[0]).get_data() != _beeld("figuren11", p[1]).get_data(), "%s en %s verschillen" % p)
	gelijk(Platen.heeft("figuren", "krab/bordje#0"), true, "je vraagt ze gewoon bij `figuren`")
	waar(_rechthoek("figuren11", "schildpad/poot#2").end.x > _rechthoek("figuren11", "schildpad/poot#1").end.x and _rechthoek("figuren11", "schildpad/poot#1").end.x > _rechthoek("figuren11", "schildpad/poot#0").end.x, "de poot komt steeds verder uit het raam")
	waar(_tel(_beeld("figuren11", "schildpad/poot#pak0"), _rood) >= 5, "en hij neemt een pakje met een rode strik mee")
	gelijk(_tel(_beeld("figuren11", "schildpad/poot#0"), _rood), 0, "eerst is zijn poot leeg")

func test_in_de_wereld() -> void:
	var h := await hoofd()
	var w: Scherm = await h.ga("wereld", {"plek": "kade"}.merged(Reis.SPELERS))
	for q: Array in [["nabil", "nabil@broodkist", "blaast", 0], ["rana", "rana@broodmand", "staart", -1], ["rana", "rana@hoopje", "schuift", -1], ["rana", "rana@roetsj", "roetsj", -1]]:
		var n: Node2D = w.zet_dier({"id": q[0], "plaat": q[1], "staplek": "midden"})
		gelijk(n.atlas(), q[1], q[1] + " staat er")
		waar(n.vlak().encloses(n.gezicht()), q[1] + ": het spel weet waar de ogen zijn")
		n.houding = q[2]
		waar(n.beeld() in [q[2] + "A", q[2] + "B"], "%s: %s" % [q[1], n.beeld()])
		for k in 4:
			n.kijkt = k
			waar(n.kant() == 0 if q[3] == 0 else n.kant() in [0, 3], "%s, kijkt %d: kant %d" % [q[1], k, n.kant()])
	ruim_op()
