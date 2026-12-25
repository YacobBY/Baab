# SPDX-License-Identifier: GPL-3.0-or-later
class_name Meekijkers
extends RefCounted
## Een lang bord schrijven is werk. Daarom gebeurt er iets kleins als er een letter landt: wie eromheen staat kijkt op, schrikt (hij landt hard, en het bord schommelt), of juicht. Het verhaal
## wacht er nooit op.
##   await r.schrijf_bord("daar", {.., "kijkers": ["schrik", "op", "juich"]})      per letter wat ze doen als die landt; "" = niets
##   var m := Meekijkers.new(r)      m.landt("op")      m.weg()                    zo doet bordwerk.gd het
## Wie naast het tekenvlak te zien is doet het waar hij staat. Op een telefoon ligt het vlak voor iedereen: dan komen ze erachter omhoog, en kijken ze over de rand, links en rechts van het
## kleine bord, even groot als ze op de plek zijn. Dat zijn er hoogstens twee, en nooit jij of Stip. Wie daar niet past (Nabil, op een kleine tablet) blijft waar hij is.

const BOVEN := 9.0                     ## kunstpixels: zo ver komen hun ogen boven de rand uit ...
const WIP := 7.0                       ## ... en zoveel hoger als ze schrikken of juichen. Hun poten blijven altijd achter het vlak: wie klein is (Noera) komt minder hoog
const KOP := 20.0                      ## zo hoog is hun kop boven hun ogen, met de oren erbij
const OOG := 5.0                       ## zoveel kunstpixels blijven zijn ogen minstens van het kleine bord af
const KANT := 6.0                      ## eenheden: zo ver blijven ze van de hoeken van het vlak
const NAAR := Vector2(0.0, 1.2)        ## zo schudt de plek als er een letter hard landt

var r: Regie
var koppen := {}                       ## wie er nu over de rand kijkt: id -> Stipje
var _rand: Control                     ## daaronder is niets te zien: daar begint het tekenvlak
var _maat := 1.0                       ## zoveel eenheden is een kunstpixel op de plek

func _init(regie: Regie) -> void: r = regie

## Er landt een letter op het kleine bord. `plof`: het mag te horen zijn dat hij hard landt. Zegt het bord meteen wat er staat, dan niet: onder een plof is de eerste klank niet te horen.
func landt(wat: String, plof := false) -> void:
	if wat == "" or r.gestopt or Hoofd.rust or not r.op_plek() or r.bord == null or not is_instance_valid(r.bord) or r.vlak == null or not is_instance_valid(r.vlak): return
	if wat == "schrik": _schommel()
	if wat == "schrik" and plof: r.hoor("plof", -4.0)
	var erachter: Array = []
	for id: String in r.wereld.dieren():
		var n: Node2D = r.wereld.dieren()[id]
		if not n.visible: continue
		if _is_te_zien(n): _doet(n, wat)
		elif not id in ["speler", "maatje"]: erachter.append(n)
	erachter.sort_custom(func(a: Node2D, b: Node2D) -> bool: return a.voet().x < b.voet().x)
	var rechts: Array = erachter.filter(func(n: Node2D) -> bool: return not _plek(n, false).is_empty())
	if not rechts.is_empty() and (erachter.size() > 1 or rechts[-1].voet().x >= 135.0): _kijkt_over_de_rand(rechts[-1], false, wat)
	else: rechts = []
	var links: Array = erachter.filter(func(n: Node2D) -> bool: return not _plek(n, true).is_empty() and (rechts.is_empty() or n != rechts[-1]))
	if not links.is_empty(): _kijkt_over_de_rand(links[0], true, wat)

## Het bord is af: iedereen duikt weer weg.
func weg() -> void:
	for id: String in koppen:
		if not is_instance_valid(koppen[id]): continue
		var s: Stipje = koppen[id]
		_stop(s)
		var t := s.create_tween()
		t.tween_property(s, "position:y", _onder(s), 0.12)
		t.tween_callback(s.queue_free)
	koppen = {}

# ------------------------------------------------------------------ waar hij staat

## Zie je zijn gezicht, of zit er iets voor?
func _is_te_zien(n: Node2D) -> bool:
	var g: Rect2 = n.gezicht() if n.gezicht().has_area() else n.vlak()
	var p: Vector2 = r.wereld.op_scherm(g.get_center())
	return Rect2(Vector2.ZERO, Vector2(r.wereld.size.x, r.paneel.position.y)).grow(-6.0).has_point(p) and not r.vlak.get_rect().grow(6.0).has_point(p) and not (r.bord.get_global_transform() * Rect2(Vector2.ZERO, r.bord.size)).has_point(p)

func _doet(n: Node2D, wat: String) -> void:
	if n.loopt() or n.houding != "": return
	n.kijk_naar(r.wereld.van_scherm(r.bord.get_global_transform() * (r.bord.size * 0.5)), true)
	n.doe({"op": "kijk"}.get(wat, wat), 900)

# ------------------------------------------------------------------ over de rand

## De ruimte boven de rand van het vlak, naast het kleine bord: [van, tot] op het scherm. Hangt dat bord een heel eind hoger (een grote tablet), dan is er plaats tot het midden.
func _naast(links: bool) -> Vector2:
	var b: Rect2 = r.bord.get_global_transform() * Rect2(Vector2.ZERO, r.bord.size)
	var v := _tussen()
	if b.end.y < r.vlak.position.y - (BOVEN + WIP + KOP) * r.wereld.maat(): b = Rect2(v.x + (v.y - v.x) * 0.5, 0.0, 0.0, 0.0)
	return Vector2(v.x, b.position.x) if links else Vector2(b.end.x, v.y)

## Van waar tot waar je iemand boven de rand kunt zien. Op een telefoon is het vlak zo breed als het scherm.
func _tussen() -> Vector2:
	var v: Rect2 = r.vlak.get_rect()
	return Vector2(v.position.x + KANT, v.end.x - KANT) if v.position.x > 16.0 else Vector2(0.0, r.wereld.size.x)

## Hoe ver hij links en rechts van zijn voet uitsteekt als hij deze kant op kijkt, wat hij ook doet.
func _breed(plaat: String, kijkt: int) -> Vector2:
	var uit := Vector2.ZERO
	for zo: String in ["kijk", "schrikA", "schrikB", "juichA", "juichB", "blijA", "blijB"]:      # met zijn poten in de lucht is hij het breedst
		var q := Platen.dier(plaat, zo, kijkt)
		if q != null: uit = Vector2(minf(uit.x, q.schuif.x), maxf(uit.y, q.schuif.x + q.maat().x))
	return uit * r.wereld.maat()

## Waar hij over de rand kijkt: [welke kant hij op kijkt, x van zijn voet op het scherm], of [] als hij daar niet past. Het liefst kijkt hij naar het bord toe. Is daar te weinig plaats voor,
## dan staat hij achter het bord, en steekt alleen zijn kop opzij uit. Rechts zit soms al iemand op de rand (Taa), of er hangt een plaatje.
func _plek(n: Node2D, links: bool) -> Array:
	if not links and is_instance_valid(r.bordwerk()._erbij): return []
	var q := _naast(links)
	for naar_het_bord: bool in [true, false]:
		var kijkt := 0 if links == naar_het_bord else 3
		var uit := _breed(n.plaat, kijkt)
		var over := q.y - q.x - uit.y + uit.x
		var x := q.x + clampf(over * 0.5, 0.0, 24.0) - uit.x if links else q.y - clampf(over * 0.5, 0.0, 24.0) - uit.y
		var oog: float = x + (n.OGEN.get(n.soort, Vector2(12.0, -16.0)) as Vector2).x * r.wereld.maat() * (1.0 if kijkt == 0 else -1.0)
		if over >= 0.0 or not naar_het_bord and absf(oog - (q.y if links else q.x)) > OOG * r.wereld.maat() and oog > q.x and oog < q.y: return [kijkt, x]
	return []

func _kijkt_over_de_rand(n: Node2D, links: bool, wat: String) -> void:
	if not is_instance_valid(_rand):
		_rand = Control.new()
		_rand.clip_contents = true
		_rand.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r._boven.add_child(_rand)
		r._boven.move_child(_rand, 0)                        # achter het kleine bord en het vlak
	_rand.position = Vector2(_tussen().x, 0.0)
	_rand.size = Vector2(_tussen().y - _tussen().x, r.vlak.position.y + 6.0)
	var s: Stipje = koppen[n.wie] if is_instance_valid(koppen.get(n.wie)) else null
	if s == null:
		var plek := _plek(n, links)
		_maat = r.wereld.maat()
		s = Stipje.maak(n.plaat, plek[0])
		s.hupt = false
		s.scale = Vector2.ONE * _maat / PixelVak.PX
		s.set_meta("ogen", -(n.OGEN.get(n.soort, Vector2(12.0, -16.0)) as Vector2).y)
		s.position = Vector2(float(plek[1]) - _rand.position.x, 0.0)
		s.position.y = _onder(s)
		_rand.add_child(s)
		koppen[n.wie] = s
	_stop(s)
	var t := s.create_tween()
	s.set_meta("t", t)
	call("_" + wat, s, t)
	t.tween_property(s, "position:y", _onder(s), 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(s.queue_free)

func _stop(s: Stipje) -> void: if s.has_meta("t") and is_instance_valid(s.get_meta("t")): (s.get_meta("t") as Tween).kill()

## Zo hoog staat hij als zijn ogen `boven` kunstpixels boven de rand uitkomen, en als er niets meer van hem te zien is.
func _hoog(s: Stipje, boven: float) -> float:
	if not is_instance_valid(r.vlak): return _rand.size.y + 60.0
	var ogen: float = s.get_meta("ogen")
	return r.vlak.position.y + (ogen - minf(boven, ogen - 2.0 - maxf(0.0, BOVEN + WIP - boven) * 0.6)) * _maat
func _onder(s: Stipje) -> float: return _hoog(s, -KOP)

## Hij kijkt op: wat komt daar?
func _op(s: Stipje, t: Tween) -> void:
	s.houding = "kijk"
	t.tween_property(s, "position:y", _hoog(s, BOVEN), 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(1.2)

## Boem! Hij schrikt, duikt weg, en kijkt dan voorzichtig nog eens. O, het is maar een letter.
func _schrik(s: Stipje, t: Tween) -> void:
	s.houding = "schrik"
	t.tween_property(s, "position:y", _hoog(s, BOVEN + WIP), 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_interval(0.35)
	t.tween_property(s, "position:y", _onder(s), 0.14)
	t.tween_interval(0.45)
	t.tween_callback(func() -> void: s.houding = "kijk")
	t.tween_property(s, "position:y", _hoog(s, 3.0), 0.3)
	t.tween_interval(0.45)
	t.tween_callback(func() -> void: s.houding = "blij")
	t.tween_property(s, "position:y", _hoog(s, BOVEN), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(0.7)

## Hij staat erop! Drie sprongetjes.
func _juich(s: Stipje, t: Tween) -> void:
	s.houding = "juich"
	t.tween_property(s, "position:y", _hoog(s, BOVEN), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for i in 3:
		t.tween_property(s, "position:y", _hoog(s, BOVEN + WIP), 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.tween_property(s, "position:y", _hoog(s, BOVEN), 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_interval(0.5)

# ------------------------------------------------------------------ hij landt hard

## Het kleine bord schommelt aan zijn touwen, en de plek schudt even mee.
func _schommel() -> void:
	r.wereld.beef(NAAR, 0.3)
	var t := r.bord.create_tween()
	for q: Array in [[0.05, 0.07], [-0.04, 0.12], [0.025, 0.12], [-0.012, 0.1], [0.0, 0.08]]: t.tween_property(r.bord, "rotation", q[0], q[1]).set_trans(Tween.TRANS_SINE)
