# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Stip, de springmuis (gereedschap/kunst/kern/dieren/stip.gd). Kan ze alles wat nodig is, zie je in elke houding haar ogen en de ronde stip aan haar staart, is ze niet te groot,
## staat ze stevig op haar voeten, springt ze in plaats van te lopen, luistert en telt ze, en is ze in de sloep helemaal te zien? Of die stip van de letters af blijft staat in
## test_stip_letters.gd. Deze proeven gelden voor elk uiterlijk (UITERLIJKEN in stip.gd): welk er gebakken is, en de kleur van haar stip, staan in haar eigen vel.

const KAN := ["rust", "knipper", "kijk", "praat", "praatA", "praatB", "wijs", "wuif", "wuifA", "wuifB", "blij", "blijA", "blijB", "juich", "juichA", "juichB", "schrik", "schrikA", "schrikB",
	"sip", "sjokA", "sjokB", "zit", "lig", "slaapt", "slaaptA", "slaaptB", "kwispelA", "kwispelB", "loopA", "loopM", "loopB", "hap1", "hap2",
	"hupA", "hupB", "hupC", "hupD", "wipA", "wipB", "luistert", "teltA", "teltB", "telt"]
const VOELT := ["neutraal", "blij", "sip", "schrik", "denkt", "boos", "lacht", "luistert"]
const OOG := Color("#4F3D37")          ## de kleur van haar ogen, op haar vel en op haar portret
const OGEN_DICHT := ["knipper", "blij", "juich", "slaapt", "lig", "hap2", "hapB", "sip", "sjok"]      ## daar zijn ze dicht, of half
const TINTEN := [Color(0.97, 0.97, 0.97), Color(0.90, 0.89, 0.92), Color(0.82, 0.80, 0.88), Color(0.74, 0.71, 0.81)]      ## zo wordt een kleur in het licht en in de schaduw
const LICHTER := [0.10, 0.16, 0.20]

static var _vel := {}                  ## pad -> [Image, platen]
static var _van_de_stip := {}

func _lees(pad: String) -> Array:
	if not _vel.has(pad):
		var img := Image.new()
		if img.load_png_from_buffer(FileAccess.get_file_as_bytes("res://beeld/%s.png" % pad)) != OK: fout(pad + ": geen plaatje")
		img.convert(Image.FORMAT_RGBA8)
		_vel[pad] = [img, JSON.parse_string(FileAccess.get_file_as_string("res://beeld/%s.json" % pad))["platen"]]
	return _vel[pad]

func _dier(wie: String, houding: String, kijkt: int) -> Image:
	var q: Dictionary = _lees("dieren/" + wie)[1]["%s/%s/%d" % [wie, houding, kijkt]]
	return (_lees("dieren/" + wie)[0] as Image).get_region(Rect2i(q["x"], q["y"], q["b"], q["h"]))

func _vak(wie: String, houding: String, kijkt: int) -> Rect2i:
	var q: Dictionary = _lees("dieren/" + wie)[1]["%s/%s/%d" % [wie, houding, kijkt]]
	return Rect2i(q["dx"], q["dy"], q["b"], q["h"])

static func _is(a: Color, b: Color, af := 0.01) -> bool: return a.a > 0.5 and absf(a.r - b.r) < af and absf(a.g - b.g) < af and absf(a.b - b.b) < af
static func _punten(img: Image, f: Callable) -> Array[Vector2i]:
	var uit: Array[Vector2i] = []
	for y in img.get_height(): for x in img.get_width(): if f.call(img.get_pixel(x, y)): uit.append(Vector2i(x, y))
	return uit

## Een letter, en de kleur van haar stip en van wat eromheen zit.
static func _uiterlijk() -> Dictionary: return JSON.parse_string(FileAccess.get_file_as_string("res://beeld/dieren/stip.json"))["rollen"]["stip"]

## Een beeldpunt van haar stip.
static func _stip(k: Color) -> bool:
	if _van_de_stip.is_empty():
		var kleur := Color(str(_uiterlijk()["stip"]))
		for q: Color in TINTEN: _van_de_stip[(kleur * q).to_rgba32()] = true
		for f: float in LICHTER: _van_de_stip[kleur.lerp(Color.WHITE, f).to_rgba32()] = true
	if k.a < 0.5: return false
	for c: int in _van_de_stip: if _is(k, Color.hex(c), 0.006): return true
	return false

## Het grootste stuk dat aan elkaar zit: een enkel puntje van dezelfde kleur ergens anders telt dan niet mee.
static func _grootste(punten: Array[Vector2i]) -> Array[Vector2i]:
	var over := {}
	for p in punten: over[p] = true
	var beste: Array[Vector2i] = []
	while not over.is_empty():
		var stuk: Array[Vector2i] = [over.keys()[0]]
		over.erase(stuk[0])
		var i := 0
		while i < stuk.size():
			for af: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]: if over.erase(stuk[i] + af): stuk.append(stuk[i] + af)
			i += 1
		if stuk.size() > beste.size(): beste = stuk
	return beste

# ------------------------------------------------------------------ haar vel

func test_alles_wat_ze_moet_kunnen() -> void:
	var heeft: Dictionary = _lees("dieren/stip")[1]
	for h: String in KAN: for r in 4: waar(heeft.has("stip/%s/%d" % [h, r]), "%s, van kant %d" % [h, r])
	for g: String in VOELT: for m: String in ["0", "1", "2", "dicht"]: waar(_lees("portretten/stip")[1].has("stip/%s/%s" % [g, m]), "portret %s, mond %s" % [g, m])

## Wat er in het spel zit is het uiterlijk dat gekozen is, en niet een dat iemand alleen even bekeek.
func test_het_gekozen_uiterlijk() -> void:
	var bron := ProjectSettings.globalize_path("res://").path_join("../gereedschap/kunst/kern/dieren/stip.gd")
	if not FileAccess.file_exists(bron): return
	var letter := str(_uiterlijk()["uiterlijk"])
	waar('const UITERLIJK := "%s"' % letter in FileAccess.get_file_as_string(bron), "in het spel zit uiterlijk %s, en in stip.gd is een ander gekozen: draai gereedschap/kunst/keur.sh dier stip" % letter)

## Van voren zie je in elke houding allebei haar ogen helemaal: geen oor, poot of staart ervoor.
func test_haar_ogen() -> void:
	var is_oog := func(k: Color) -> bool: return _is(k, OOG)
	for r: int in [0, 3]:
		var heel := _punten(_dier("stip", "rust", r), is_oog).size()
		waar(heel >= 36, "rust, kant %d: grote ogen (%d punten)" % [r, heel])
		for n: String in _lees("dieren/stip")[1]:
			var d := n.split("/")
			if int(d[2]) != r or "@" in n or "_staart" in n: continue
			var dicht := OGEN_DICHT.any(func(q: String) -> bool: return d[1].trim_prefix("plank_").begins_with(q))
			var zag := _punten(_dier("stip", d[1], r), is_oog).size()
			waar(zag >= (14 if dicht else int(heel * 0.78)), "%s: haar ogen zijn te zien (%d van de %d punten)" % [n, zag, heel])

## In elke houding, van elke kant: een ronde stip aan haar staart. Daar heet ze naar. En in haar .json staat waar hij is: het spel laat hem daar glinsteren. Op haar plank hangt haar
## staart eronder: die is een eigen plaat, en op de andere is geen stip.
func test_de_stip() -> void:
	for n: String in _lees("dieren/stip")[1]:
		var d := n.split("/")
		if "@" in n: continue
		var p := _grootste(_punten(_dier("stip", d[1], int(d[2])), _stip))
		if d[1].begins_with("plank_") and not d[1].begins_with("plank_staart"):
			waar(p.size() < 6 and Platen.anker("dieren", "stip/" + d[1], "stip", int(d[2])) == Vector2.INF, "%s: zonder staart, dus ook zonder stip (%d punten)" % [n, p.size()])
			continue
		if p.is_empty():
			fout(n + ": geen stip")
			continue
		var doos := Rect2i(p[0], Vector2i.ONE)
		for q in p: doos = doos.expand(q)
		doos.size += Vector2i.ONE                             # expand telt de laatste rij niet mee
		waar(p.size() >= 34 and mini(doos.size.x, doos.size.y) >= 7, "%s: de stip is te zien: %d punten, %s" % [n, p.size(), doos.size])
		waar(absi(doos.size.x - doos.size.y) <= 1 and p.size() >= doos.get_area() * 0.68, "%s: en hij is rond: %d punten in %s" % [n, p.size(), doos.size])
		var hier := Vector2(doos.position + _vak("stip", d[1], int(d[2])).position) + Vector2(doos.size) * 0.5
		var a := Platen.anker("dieren", "%s/%s" % [d[0], d[1]], "stip", int(d[2]))
		if a == Vector2.INF: waar(d[1] in ["blij", "hap", "hapA", "hapB", "juich", "lig", "praat", "schrik", "slaapt", "telt", "wip", "wuif"], "%s is geen andere naam, en in de .json staat niet waar haar stip is" % n)
		else: waar((a + Vector2(0.5, 0.5)).distance_to(hier) <= 1.6, "%s: en hij is waar de .json zegt: %s" % [n, hier])
	for g: String in VOELT:                                  # in de balk zie je van haar portret de bovenste 80 rijen
		var q: Dictionary = _lees("portretten/stip")[1]["stip/%s/0" % g]
		var p := _grootste(_punten((_lees("portretten/stip")[0] as Image).get_region(Rect2i(q["x"], q["y"], q["b"], q["h"])), _stip))
		waar(p.size() > 80 and p.all(func(v: Vector2i) -> bool: return v.y < 80), "portret %s: haar stip valt binnen de balk (%d punten). Is het portret ook opnieuw gebakken?" % [g, p.size()])
		var som := Vector2.ZERO
		for v in p: som += Vector2(v)
		waar(Platen.anker("portretten", "stip/" + g, "stip").distance_to(som / maxi(1, p.size())) <= 1.6, "portret %s: en hij is waar de .json zegt" % g)

## Slank, en een kop kleiner dan het konijn: ook met haar grote oren.
func test_niet_te_groot() -> void:
	var vol := func(k: Color) -> bool: return k.a > 0.5
	for r in 4:
		var k := _vak("konijn", "rust", r)
		var s := _vak("stip", "rust", r)
		waar(s.size.y <= 48 and s.size.y <= k.size.y - 8 and s.size.x <= 54, "kant %d: %s, en het konijn %s" % [r, s.size, k.size])
		waar(_punten(_dier("stip", "rust", r), vol).size() < _punten(_dier("konijn", "rust", r), vol).size() * 0.9, "kant %d: en ze is minder vol dan het konijn" % r)
	var som := 0
	for m: String in ["dieren", "portretten"]: for e: String in ["png", "json"]: som += FileAccess.get_file_as_bytes("res://beeld/%s/stip.%s" % [m, e]).size()
	waar(som < 122000, "alles samen onder de 122 kB: %d" % som)

## Ze valt niet om en ze zweeft niet: van elke kant staan haar voeten op de vloer, met haar voetpunt (0, 0) ertussenin. Daar ligt haar schaduw.
func test_ze_staat() -> void:
	for h: String in ["rust", "kijk", "praatA", "wijs", "wuifA", "luistert", "teltA", "wipB"]: for r in 4:
		var v := _vak("stip", h, r)
		var voeten := _punten(_dier("stip", h, r), func(k: Color) -> bool: return k.a > 0.5).map(func(p: Vector2i) -> Vector2i: return p + v.position).filter(func(p: Vector2i) -> bool: return p.y >= -3)
		var som := 0.0
		for p: Vector2i in voeten: som += p.x
		waar(v.end.y >= 2 and v.end.y <= 5, "%s/%d: onderaan op rij %d" % [h, r, v.end.y])
		waar(not voeten.is_empty() and absf(som / voeten.size()) < 3.0, "%s/%d: haar voeten staan onder haar: %.1f beeldpunten ernaast" % [h, r, som / maxi(1, voeten.size())])

## De muis die ze eerst was zit niet meer in het spel: elk vel dat er niet hoort kost een kind laadtijd.
func test_de_oude_muis_is_weg() -> void:
	for m: String in ["dieren", "portretten"]: for e: String in ["png", "json"]: waar(not FileAccess.file_exists("res://beeld/%s/muis.%s" % [m, e]), "%s/muis.%s is er niet" % [m, e])

## Het beginscherm hoeft niet op haar te wachten: haar vel komt binnen terwijl het kind nog op het wachtvel speelt.
func test_ze_is_er_meteen() -> void:
	waar("res://beeld/dieren/%s.png" % Stipje.PLAAT in load("res://start.gd").STUKKEN, "start.gd haalt het vel van Stip op")

# ------------------------------------------------------------------ springen

func test_een_sprong() -> void:
	var zag: Array[String] = []
	for i in 101: if zag.is_empty() or zag[-1] != Hup.beeld(i / 100.0): zag.append(Hup.beeld(i / 100.0))
	gelijk(zag, ["hupD", "hupA", "hupB", "hupC", "hupD"], "landen, afzetten, zweven, de poten naar voren, en weer landen")
	gelijk([Hup.boog(0.0), Hup.boog(0.1), Hup.boog(0.95), Hup.boog(1.0)], [0.0, 0.0, 0.0, 0.0], "landen en afzetten doet ze op de vloer")
	waar(Hup.boog(0.52) > 0.99, "en in het midden is ze op haar hoogst")
	waar(Hup.kan("stip") and not Hup.kan("rana") and not Hup.kan("konijn"), "alleen Stip springt zo")

## Ze springt naar waar ze heen moet, en landt daar ook: hij komt nooit halverwege een sprong aan.
func test_ze_springt_ernaartoe() -> void:
	var h := await hoofd()
	var w: Scherm = await h.ga("wereld", {"plek": "kade", "speler": "konijn", "maatje": Stipje.PLAAT})
	Hoofd.rust = false
	for id: String in ["maatje", "speler"]:
		var n: Node2D = w.dier(id)
		n.set_process(false)
		for ver: float in [7.0, 20.0, 46.0]:
			var naar: Vector2 = n.voxel + Vector2(ver, -ver * 0.2)
			n.ga(PackedVector2Array([naar]))
			var zag := {}
			var laagst := 0.0
			var hoogst := 0.0
			for i in 400:
				if not n.loopt(): break
				n._loop(0.02)
				if n.loopt(): zag[n.beeld()] = true
				laagst = maxf(laagst, n.lijf().position.y)
				hoogst = minf(hoogst, n.lijf().position.y)
			gelijk(n.voxel, naar, "%s is er, na %d voxels" % [id, ver])
			gelijk(n.lijf().position, Vector2.ZERO, "%s staat weer op de vloer" % id)
			waar(laagst <= 0.0, "en zakte er niet doorheen")
			if id == "speler":
				waar(not zag.keys().any(func(q: String) -> bool: return q.begins_with("hup")), "het konijn loopt zoals het liep: %s" % [zag.keys()])
				continue
			gelijk(zag.keys(), ["hupD", "hupA", "hupB", "hupC"], "alle vier de beeldjes, op volgorde, bij %d voxels" % ver)
			gelijk(fmod(n._gang, 1.0), 0.0, "ze landt precies")
			waar(hoogst < -6.0, "en kwam echt van de vloer: %d" % hoogst)
			gelijk([n.beeld(), n._rij.size()], ["hupD", 1], "ze veert nog even na")
	var m: Node2D = w.dier("maatje")
	m.doe("wip", 900)
	gelijk(m._rij.map(func(q: Array) -> String: return q[0]), ["wipA", "wipB", "wipA", "wipA", "wipB", "wipA"], "twee wipjes op de plaats")
	Hoofd.rust = true
	ruim_op()

# ------------------------------------------------------------------ luisteren en tellen

func test_luistert_en_telt() -> void:
	var h := await hoofd()
	var r := await RoepPlek.begin(h)
	var m: Node2D = r.wereld.dier("maatje")
	gelijk([m.plaat, r.paneel.hoofd.wie], ["stip", "stip"], "Stip, op de plek en in de balk")
	r._stip_luistert(true)
	r.paneel.luistert = true
	await beelden(2)
	gelijk([m.houding, m.beeld(), r.paneel.hoofd.rechtop], ["luistert", "luistert", true], "het oor is open: haar oren gaan rechtop")
	waar(r.paneel.hoofd._plaat.texture.region == Platen.plaat("portretten", "stip/luistert/0").tex.region, "ook op haar portret")
	r._stip_luistert(false)
	r.paneel.luistert = false
	await beelden(2)
	gelijk([m.houding, m.beeld(), r.paneel.hoofd.rechtop], ["", "rust", false], "en daarna staat ze weer gewoon")
	m.houding = "zit"
	r._stip_luistert(true)
	r._stip_luistert(false)
	gelijk(m.houding, "zit", "zit ze op het bankje, dan blijft ze zitten")
	h.stop_verhaal()
	await beelden(2)
	var s := Stipje.maak(Stipje.PLAAT)
	s.luister(true)
	gelijk(s._stand(), ["luistert", 0.0], "van dichtbij, onder een bord")
	s.luister(false)
	gelijk(s._stand()[0], "rust", "en weer uit")
	s.doe("telt", 2.0)
	waar(s._stand()[0] in ["teltA", "teltB"], "ze telt: %s" % s._stand()[0])
	s.free()
	var ander := Stipje.maak("konijn")
	ander.luister(true)
	gelijk(ander.houding, "kijk", "wie niet zo kan luisteren kijkt goed")
	ander.free()
	ruim_op()

# ------------------------------------------------------------------ in de sloep

## De film: haar hele hoofd steekt boven de rand uit, het konijn zit er niet voor, en ook de stip aan haar staart is in beeld als de sloep aanlegt.
func test_in_de_sloep() -> void:
	var img := Film._passagiers().texture.get_image()
	var vol := _dier("stip", "rust", 3)
	var af := (Film.ZIT["maatje"] as Vector2i) + _vak("stip", "rust", 3).position + Vector2i(Film.RUIM, Film.RUIM)
	var kin := 0
	for p in _punten(vol, func(k: Color) -> bool: return _is(k, OOG)): kin = maxi(kin, p.y + 4)      # vier rijen onder haar ogen: haar neus en haar mond
	var weg := _punten(vol, func(k: Color) -> bool: return k.a > 0.5).filter(func(p: Vector2i) -> bool: return p.y <= kin and not img.get_pixelv(p + af).is_equal_approx(vol.get_pixelv(p)))
	gelijk(weg.size(), 0, "van haar oren tot haar neus is alles te zien; niet: %s" % [weg])
	for p in _grootste(_punten(vol, _stip)): waar(img.get_pixelv(p + af).is_equal_approx(vol.get_pixelv(p)), "haar stip ook, op %s" % p)
	var plek := Platen.plek("kade")
	var d: Dictionary = plek["dingen"].filter(func(x: Dictionary) -> bool: return x["id"] == "sloep")[0]
	var links := Platen.op_plek(plek, d["x"], d["z"], d["y"]).x + Platen.ding("kade", "sloep#0").schuif.x - Film.RUIM + Film.AAN.x
	var rechts := 0
	for q in _punten(img, func(k: Color) -> bool: return k.a > 0.5): rechts = maxi(rechts, q.x)
	waar(links + rechts < plek["maat"][0] - 1, "en rechts blijft er een randje over: %d" % (links + rechts))
