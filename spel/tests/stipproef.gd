# SPDX-License-Identifier: GPL-3.0-or-later
class_name Stipproef
extends Hoofdstuk4Echt
## Voor de proeven test_stip_h1_echt.gd tot en met test_stip_h10_echt.gd. Aan haar staart zit een gouden stip, en in dit spel is elke gouden stip het puntje van een letter. Speelt een
## hoofdstukje in echte tijd, en kijkt elk beeld waar Stip staat:
##   - haar stip zit niet recht onder of boven een letter, dichterbij dan die letter hoog is, en niet op het hout van een bord;
##   - hij is te zien: helemaal in beeld, en niet achter een ding of een ander;
##   - niets van haar zit voor de ogen van een ander, en van voren zijn haar eigen ogen ook te zien.
## Op haar plank onder een bord telt hetzelfde voor de stip die eronder hangt. Wat ze doet terwijl ze springt telt niet mee: dat is voorbij voor je het ziet. Haar portret in de balk
## staat in test_stip_letters.gd.

const R := 5.5                         ## kunstpixels: de helft van haar stip, met zijn rand
const TE_LANG := 0.7                   ## s: zo lang mag iets er even niet goed bij staan: er loopt net iemand, of het beeld zoomt nog
const HOUT := 4.0                      ## kunstpixels: zoveel hout zit er om de letters van een bord heen
const OOG := Color("#4F3D37")

var _mis := {}                         ## wat er mis is -> hoe lang achter elkaar, het langst
var _loopt := {}                       ## en hoe lang nu
var _toen := 0.0
static var _oogjes := {}

## Het midden van haar stip, op het scherm. INF als deze houding er geen heeft.
static func stip_van(n: Node2D) -> Vector2:
	return n.get_parent().get_global_transform() * n.stip() if n.stip() != Vector2.INF else Vector2.INF

## Alles wat nu een letter is: [naam, vak op het scherm].
func _letters(r: Regie) -> Array:
	var uit: Array = []
	var t: Transform2D = r.wereld.toneel().get_global_transform()
	for f: Node in h.find_children("*", "Node2D", true, false):
		if f is LetterFiguur and f.is_visible_in_tree() and not f.is_queued_for_deletion() and f.modulate.a > 0.3: uit.append(["de letter " + f.letter, f.get_global_transform() * f.vlak()])
	for b: Variant in r.bootjes: if is_instance_valid(b) and b.is_visible_in_tree() and b.modulate.a > 0.3: uit.append(["het zeil van " + b.letter, t * Rect2(b.zeil() - b.zeil_maat() * 0.3, b.zeil_maat() * 0.6)])
	if r.vlak != null and is_instance_valid(r.vlak) and r.vlak.is_visible_in_tree(): uit.append(["de letter die het kind schrijft", r.vlak.letter_vak()])
	return uit

## Hangt dit bord er al? Boven de kruk van Nabil komt het er pas in hoofdstukje 5.
static func hangt_er(w: Scherm, bord: Dictionary) -> bool:
	return w.dingen().keys().any(func(id: String) -> bool: return "bord" in id and w.dingen()[id]["s"].visible and w.vlak_van(id).has_point(Vector2(bord["midden"][0], bord["midden"][1])))

## Op welk bord van de plek ligt hier een stip die zo groot is, in kunstpixels? "" = op geen.
func _op_bord(r: Regie, p: Vector2, straal := R) -> String:
	for naam: String in r.kade.get("borden", {}):
		var b: Dictionary = r.kade["borden"][naam]
		var q := p - Vector2(b["midden"][0], b["midden"][1])
		q.y -= float(b.get("helling", 0.0)) * q.x
		if absf(q.x) < b["breed"] * 0.5 + HOUT + straal - 1.0 and absf(q.y) < b["hoog"] * 0.5 + HOUT + straal - 1.0 and hangt_er(r.wereld, b): return naam
	return ""

## Waar de ogen van een dier zitten op dit plaatje, vanaf zijn voet.
static func _ogen(n: Node2D) -> Array:
	var s: Sprite2D = n.lijf()
	var a := s.texture as AtlasTexture
	if a == null: return []
	var sleutel := "%s %s" % [a.atlas.get_rid().get_id(), a.region]
	if not _oogjes.has(sleutel):
		var img := a.get_image()
		img.convert(Image.FORMAT_RGBA8)
		var uit: Array[Vector2] = []
		for y in img.get_height(): for x in img.get_width():
			var k := img.get_pixel(x, y)
			if k.a > 0.5 and absf(k.r - OOG.r) < 0.012 and absf(k.g - OOG.g) < 0.012 and absf(k.b - OOG.b) < 0.012: uit.append(Vector2(x, y))
		_oogjes[sleutel] = uit
	return _oogjes[sleutel]

static func _dicht(s: Sprite2D, p: Vector2) -> bool:
	if s.texture == null or not s.is_visible_in_tree(): return false
	var img: Image = _beeld_van(s.texture)
	var q := Vector2i((s.get_global_transform().affine_inverse() * p - s.offset + (s.texture.get_size() * 0.5 if s.centered else Vector2.ZERO)).floor())
	if s.flip_h: q.x = img.get_width() - 1 - q.x
	return Rect2i(Vector2i.ZERO, img.get_size()).has_point(q) and img.get_pixelv(q).a > 0.5

static var _beelden := {}
static func _beeld_van(t: Texture2D) -> Image:
	var sleutel: Variant = t if not t is AtlasTexture else "%s %s" % [(t as AtlasTexture).atlas.get_rid().get_id(), (t as AtlasTexture).region]
	if not _beelden.has(sleutel):
		var img := t.get_image()
		if img.is_compressed(): img.decompress()
		_beelden[sleutel] = img
	return _beelden[sleutel]

## Haar stip onder de plank: ook daar niet vlak onder of boven een letter, en niet op een bord van de plek erachter.
func _onder_de_plank(r: Regie) -> Array[String]:
	var uit: Array[String] = []
	if not is_instance_valid(r.stip) or not r.stip.visible or r.stip.modulate.a < 0.9 or r.stip._sprong < 1.0: return uit
	for id: String in r.wereld.dieren():
		var a: Node2D = r.wereld.dieren()[id]
		if not a.is_visible_in_tree() or a.beeld() == "snuif": continue      # die zit even met zijn neus op de grond
		var ogen := _ogen(a)
		var weg := ogen.filter(func(o: Vector2) -> bool: return _voor_de_plank(r.stip, a.lijf().get_global_transform() * (a.lijf().offset + o + Vector2(0.5, 0.5)))).size()
		if weg > ogen.size() * 0.1: uit.append("Stip op haar plank hangt voor de ogen van %s (%d van %d punten)" % [id, weg, ogen.size()])
		var hout := Rect2(r.plank.position - Vector2(r.plank.breed * 0.5, 0.0), Vector2(r.plank.breed, 7.0 * PixelVak.PX))
		weg = ogen.filter(func(o: Vector2) -> bool: return hout.has_point(a.lijf().get_global_transform() * (a.lijf().offset + o + Vector2(0.5, 0.5)))).size()
		if weg > ogen.size() * 0.1: uit.append("haar plank hangt voor de ogen van %s (%d van %d punten)" % [id, weg, ogen.size()])
	var p: Vector2 = r.stip.get_global_transform() * r.stip.stip()
	if not p.is_finite(): return uit
	uit.append_array(_bij_letters(r, p, PixelVak.PX))
	var bord := _op_bord(r, r.wereld.toneel().get_global_transform().affine_inverse() * p, R * PixelVak.PX / r.wereld.maat())
	if bord != "": uit.append("haar stip onder de plank ligt op het bord %s" % bord)
	return uit

## Zit er op dit punt van het scherm iets van Stip zoals ze op haar plank staat?
static func _voor_de_plank(s: Stipje, p: Vector2) -> bool:
	var st: Array = s._stand()
	var q := Platen.dier(s.plaat, st[0], s.kijkt)
	var hier := Vector2i((s.get_global_transform().affine_inverse() * p / PixelVak.PX - q.schuif + Vector2(0.0, roundf(st[1]))).floor())
	var img := _beeld_van(q.tex)
	return Rect2i(Vector2i.ZERO, img.get_size()).has_point(hier) and img.get_pixelv(hier).a > 0.5

## Zit dit punt op het scherm recht onder of boven een letter, dichterbij dan die hoog is?
func _bij_letters(r: Regie, p: Vector2, maat: float) -> Array[String]:
	var uit: Array[String] = []
	for q: Array in _letters(r):
		var v: Rect2 = q[1]
		if p.x < v.position.x - R * maat or p.x > v.end.x + R * maat: continue
		var gat := maxf(v.position.y - p.y, p.y - v.end.y) - R * maat
		if gat < v.size.y: uit.append("haar stip zit onder of boven %s (%d kunstpixels ertussen, en hij is %d hoog)" % [q[0], gat / maat, v.size.y / maat])
	return uit

## Wat er nu niet goed is.
func _kijk(r: Regie) -> Array[String]:
	var uit: Array[String] = []
	if not r.op_plek() or h._wisselt: return uit
	uit.append_array(_onder_de_plank(r))
	var w: Scherm = r.wereld
	var n: Node2D = w.dier("maatje")
	if n == null or not n.is_visible_in_tree() or n.loopt() or n.offset_lucht != Vector2.ZERO or n.modulate.a < 0.5: return uit
	if r.vlak != null and is_instance_valid(r.vlak) and r.vlak.stijl != "lucht" and r.vlak.get_global_rect().intersects(w.toneel().get_global_transform() * n.vlak().grow(-4.0)): return uit      # er ligt een tekenvlak overheen
	if is_instance_valid(r.groot) and r.groot is StrooiVlak and r.groot.get_global_rect().intersects(w.toneel().get_global_transform() * n.vlak().grow(-4.0)): return uit      # of de bakplaat
	var beeld := Rect2(0.0, 0.0, w.size.x, r.paneel.position.y)
	var maat: float = w.maat()
	var p := stip_van(n)
	var lijf: Rect2 = w.toneel().get_global_transform() * n.vlak()
	var deel := lijf.intersection(beeld).get_area() / lijf.get_area()
	if deel < 0.04: return uit                               # van dichtbij kijkt het beeld naar iets anders, en is ze er niet bij
	if deel < 0.6: return uit + (["er steekt alleen een stukje van haar in beeld"] as Array[String])
	if p != Vector2.INF and not beeld.grow(-R * maat + 1.5 * maat).has_point(p): uit.append("haar stip valt buiten beeld")
	if p != Vector2.INF: uit.append_array(_bij_letters(r, p, maat))
	var hier: Vector2 = w.toneel().get_global_transform().affine_inverse() * p
	var bord := _op_bord(r, hier) if p != Vector2.INF else ""
	if bord != "": uit.append("haar stip ligt op het bord %s" % bord)
	var achter := func(s: Sprite2D) -> bool: return p != Vector2.INF and [Vector2.ZERO, Vector2(4, 0), Vector2(-4, 0), Vector2(0, 4), Vector2(0, -4)].filter(func(af: Vector2) -> bool: return _dicht(s, p + af * maat)).size() >= 2
	for id: String in w.dingen():
		var s: Sprite2D = w.dingen()[id]["s"]
		if s.z_index > n.z_index and achter.call(s): uit.append("haar stip zit achter %s" % id)
	for id: String in w.dieren():
		var a: Node2D = w.dieren()[id]
		if a == n or not a.is_visible_in_tree(): continue
		if a.z_index > n.z_index and achter.call(a.lijf()): uit.append("haar stip zit achter %s" % id)
		for paar: Array in [[n, a, "Stip", id], [a, n, id, "Stip"]]:      # wie zit er voor de ogen van wie
			if paar[0].z_index < paar[1].z_index or paar[0].z_index == paar[1].z_index and paar[0].get_index() < paar[1].get_index(): continue
			if paar[1].beeld() == "snuif": continue          # die zit even met zijn neus op de grond
			var ogen := _ogen(paar[1])
			var weg := 0
			for o: Vector2 in ogen: weg += int(_dicht(paar[0].lijf(), paar[1].lijf().get_global_transform() * (paar[1].lijf().offset + o + Vector2(0.5, 0.5))))
			if weg > ogen.size() * 0.1: uit.append("%s zit voor de ogen van %s (%d van %d punten)" % [paar[2], paar[3], weg, ogen.size()])
	var mijn := _ogen(n)
	var buiten := mijn.filter(func(o: Vector2) -> bool: return not beeld.has_point(n.lijf().get_global_transform() * (n.lijf().offset + o + Vector2(0.5, 0.5)))).size()
	if buiten > 0: uit.append("haar ogen vallen buiten beeld")
	for id: String in w.dingen():
		var s: Sprite2D = w.dingen()[id]["s"]
		if s.z_index <= n.z_index or not s.is_visible_in_tree(): continue
		if mijn.any(func(o: Vector2) -> bool: return _dicht(s, n.lijf().get_global_transform() * (n.lijf().offset + o + Vector2(0.5, 0.5)))): uit.append("%s zit voor haar ogen" % id)
	return uit

const ONRUST := [3, 4.0]               ## zo vaak om en om in zoveel tellen, terwijl ze gewoon stilstaat, is onrustig: een bootje deint, en haar stip hangt net op de grens
var _omgedraaid := {}                  ## wie -> [hoe hij erbij staat, wanneer hij omging]

## Draait er iemand steeds om en om, terwijl er verder niets verandert?
func _onrust(r: Regie) -> void:
	if not r.op_plek() or h._wisselt: return
	for wie: String in ["speler", "maatje"]:
		var n: Node2D = r.wereld.dier(wie)
		if n == null: continue
		var staat := [n.voet(), n.kijkt, n.houding, n.beeld() == "wijs", r.wereld._zoom.z, r._spreekt, n.loopt()]      # wijst ze iets aan, dan draait ze daar even voor om
		var zo := [n.om, n.staart_weg]
		var was: Array = _omgedraaid.get(wie, [staat, zo, []])
		if was[0] != staat: was = [staat, zo, []]
		if was[1] != zo: was = [staat, zo, was[2].filter(func(t: float) -> bool: return tijd - t < ONRUST[1]) + [tijd]]
		_omgedraaid[wie] = was
		if was[2].size() == ONRUST[0]:
			fout("%s, %s: %s draait steeds om en om, op %s" % [r._stap, r._spreekt, wie, n.voet()])
			was[2] = []

## Elk beeld, uit _tot().
func _volg(r: Regie) -> void:
	_onrust(r)
	var s := clampf(tijd - _toen, 0.0, 0.5)
	_toen = tijd
	var nu := {}
	for wat: String in _kijk(r): nu["%s · %s · %s" % [r._stap, r._spreekt if r._spreekt != "" else r._wacht["soort"] + ":" + str(r._wacht["wat"]), wat.get_slice(" (", 0)]] = wat
	for k: String in _loopt.keys(): if not nu.has(k): _loopt.erase(k)
	for k: String in nu:
		_loopt[k] = _loopt.get(k, 0.0) + s
		if _loopt[k] > _mis.get(k, [0.0])[0]: _mis[k] = [_loopt[k], nu[k], r.wereld.dier("maatje").beeld(), str(r.wereld.dier("maatje").kijkt) + ("*" if r.wereld.dier("maatje").om else ""), r.wereld.dier("maatje").voet(), r.wereld.dier("speler").voet() if r.wereld.dier("speler") != null else Vector2.ZERO, r.wereld._zoom.z, "%s/%d" % [r.wereld.dier("speler").beeld(), r.wereld.dier("speler").kant()] if r.wereld.dier("speler") != null else ""]

const GAT_EN_BALK := [0.0, 43.0, 0.0, 31.0]      ## een lange telefoon met een cameragat en een veegbalk: dan ligt alles net wat anders dan in een browser

## Speelt hoofdstukje `nr` van begin tot eind, op deze maat, en noemt alles wat er te lang niet goed bij stond.
## `anders`: dat hoort zo. `randen`: zoveel is er langs de kanten van het scherm niet vrij.
func _heel(nr: int, maat: Vector2i, anders := [], randen := [0.0, 0.0, 0.0, 0.0]) -> void:
	Hoofd.randen.assign(randen)
	_mis.clear()
	_loopt.clear()
	_met_microfoon("goed")
	if nr == 1: await _vanaf("", maat)
	else: await _in(nr, {}, maat)
	_toen = tijd
	await _tot("klaar" if nr > 1 else "kijkje", "", _volg)
	if nr > 1:                                               # en aan het eind komen de letters zwaaien
		var klaar := [0.0]
		await _wacht(func() -> bool:
			_volg(h.regie)
			if klaar[0] == 0.0 and h.regie._boven.get_node_or_null("slot/verder") != null: klaar[0] = tijd
			return klaar[0] > 0.0 and tijd > klaar[0] + 1.5, "het slot")
	for k: String in _mis:
		var q: Array = _mis[k]
		if q[0] < TE_LANG or anders.any(func(a: String) -> bool: return a in k): continue
		fout("hoofdstukje %d op %s, %.1f s: %s   [%s/%s op %s, het konijn op %s, %dx, %s]" % [nr, maat, q[0], k + (" (" + str(q[1]).get_slice(" (", 1) if " (" in str(q[1]) else ""), q[2], q[3], q[4], q[5], q[6], q[7]])
	await _eind()
	Hoofd.randen.assign([0.0, 0.0, 0.0, 0.0])
