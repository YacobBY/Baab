# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://tests/dierproef.gd"
## De walvis (verhaal 6; gereedschap/kunst/kern/dieren/walvis.gd, _walvis_ver.gd en onderdelen/figuren18.gd): is hij Ajn en met zijn druppel Ghajn, past hij in beeld, en zit er onder de waterlijn niets?
const ALLES := ["rust", "kop", "knipper", "knipoog", "kijk", "blijA", "blijB", "wijd", "dicht", "bultA", "bultB", "bult_knipper", "letter", "letter_druppel", "gorgelA", "gorgelB", "spuitA", "spuitB", "druppelA", "druppelB", "druppel_knipper", "drup", "touw", "touw_knipper", "trektA", "trektB"]
const VER := ["walvis/ver#0", "walvis/ver#1", "walvis/ver#2", "walvis/ver#3", "walvis/ver_blij#0", "walvis/ver_duik#0", "walvis/ver_duik#1", "walvis/ver_duik#2", "walvis/staart#0", "walvis/staart#1", "walvis/staart#2", "walvis/staart#3"]

static func _wit(k: Color) -> bool: return k.v > 0.95 and k.s < 0.05
static func _touw(k: Color) -> bool: return k.h > 0.08 and k.h < 0.14 and k.s > 0.3

func _letter(naam: String) -> Rect2:
	var l: Array = _lees("dieren/walvis")[1]["rollen"]["walvis"][naam]
	return Rect2(l[0], l[1], l[2], l[3])

func test_elke_houding() -> void: _houdingen("walvis", ALLES, [0, 3])

## Zijn oog met de plooi is het kleine boogje, zijn mond het grote.
func test_ajn_past_over_hem_heen() -> void:
	for h: String in ["rust", "kijk", "knipoog", "letter", "druppelA", "touw"]: gelijk(_letter_past("ajn", _letter("letter"), "dieren/walvis", "walvis/%s/0" % h).size(), 0, "Ajn heeft geen lichtje")

func test_ghajn_met_de_druppel() -> void:
	for h: String in ["druppelA", "druppelB", "letter_druppel"]:
		var punten := _letter_past("ghajn", _letter("letter_ghajn"), "dieren/walvis", "walvis/%s/0" % h)
		gelijk(punten.size(), 1, "een lichtje")
		var img := _plaat("walvis", h)
		waar(img.get_pixelv(punten[0] - _vak("walvis", h).position).a > 0.9, h + ": daar hangt de druppel")
		waar(_vak("walvis", "drup").has_point(punten[0]), "de losse druppel hangt op dezelfde plek")
	waar(not _vak("walvis", "rust").has_point(_letter_past("ghajn", _letter("letter_ghajn"), "dieren/walvis", "walvis/druppelA/0")[0]), "zonder druppel is het daar leeg")

## Ligt de letter met ogen op hem, dan heeft hij er zelf geen: anders kijken er drie.
func test_zonder_oog() -> void:
	var oog := func(h: String) -> int:
		var o := Vector2i(-2, -70) - _vak("walvis", h).position
		return _tel(_plaat("walvis", h).get_region(Rect2i(o - Vector2i(7, 7), Vector2i(14, 14))), _wit)
	waar(oog.call("rust") > 20, "gewoon kijkt hij: %d" % oog.call("rust"))
	for h: String in ["letter", "letter_druppel"]: gelijk(oog.call(h), 0, h + " heeft geen oog")

func test_boven_water() -> void:
	for h: String in ALLES:
		if h == "drup": continue
		waar(_vak("walvis", h).end.y <= 4, "%s: onder de waterlijn zie je hem niet: %d" % [h, _vak("walvis", h).end.y])
	for n: String in VER: waar(_rechthoek("figuren18", n).end.y <= 4 and _rechthoek("figuren18", n).size.x > 0, n)

## Naast de boot is er plaats voor een bult van 62 hoog; zijn hele kop mag hoger, en je ziet er altijd maar een stuk van.
func test_hij_past() -> void:
	for h: String in ["dicht", "bultA", "bultB"]: waar(_vak("walvis", h).position.y >= -62 and _vak("walvis", h).size.x <= 130, "%s: %s" % [h, _vak("walvis", h)])
	waar(_vak("walvis", "rust").position.y >= -90, "zijn kop: %s" % _vak("walvis", "rust"))
	waar(_vak("walvis", "bultA").position.y > _vak("walvis", "rust").position.y + 25, "eerst alleen de bult, dan zijn kop")
	for n: String in VER: waar(_rechthoek("figuren18", n).size.x <= 74, "van ver is hij klein: %s %s" % [n, _rechthoek("figuren18", n)])

func test_het_touw() -> void:
	for h: String in ["touw", "trektA", "trektB"]:
		var a := Platen.anker("dieren", "walvis/" + h, "touw", 0)
		waar(a != Vector2.INF, h + ": het spel weet waar het touw naar de boot gaat")
		var o := Vector2i(a) - _vak("walvis", h).position
		waar(_tel(_plaat("walvis", h).get_region(Rect2i(o - Vector2i(4, 4), Vector2i(8, 8))), _touw) >= 8, "%s: daar zit het touw (%s)" % [h, a])
	waar(_tel(_plaat("walvis", "rust"), _touw) < 5, "zonder touw heeft hij er geen")

func test_van_ver() -> void:
	for n: String in ["ooievaar/ver#0", "ooievaar/ver#1", "ooievaar/ver_nest#0", "ooievaar/ver_nest#klep", "ooievaar/ver_nest#leeg"]: waar(_rechthoek("figuren18", n).size.x in range(8, 20), n)
	for i in 3: waar(_beeld("figuren18", "walvis/ver#%d" % i).get_data() != _beeld("figuren18", "walvis/ver#%d" % (i + 1)).get_data(), "hij zwemt: %d" % i)
	waar(_rechthoek("figuren18", "walvis/staart#2").position.y < _rechthoek("figuren18", "walvis/staart#0").position.y - 20, "zijn staart komt hoog uit het water")
	waar(Platen.heeft("figuren", "walvis/ver#0"), "je vraagt ze gewoon bij `figuren`")

func test_in_de_wereld() -> void:
	var h := await hoofd()
	var w: Scherm = await h.ga("wereld", {"plek": "kade"}.merged(Reis.SPELERS))
	var n: Node2D = w.zet_dier({"id": "walvis", "plaat": "walvis", "staplek": "midden"})
	waar(not n.mag_wippen(), "hij wipt niet op: dan keek je onder hem door")
	waar(n.vlak().encloses(n.gezicht()), "het spel weet waar zijn oog is")
	for k in 4:
		n.kijkt = k
		gelijk(n.kant(), 0, "hij draait niet om: dan stond Ajn in spiegelbeeld")
	n.houding = "bult"
	waar(n.beeld() in ["bultA", "bultB"], "hij dobbert: " + n.beeld())
	ruim_op()
