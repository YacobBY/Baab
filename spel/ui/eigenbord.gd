# SPDX-License-Identifier: GPL-3.0-or-later
class_name EigenBord
extends Node2D
## Het bord dat het kind zelf schilderde: zijn eigen streken, precies zoals het ze zette, in de kleur die het koos. Het staat in Staat, en wordt overal opnieuw getekend: groot op
## een gewoon bord (ui/bord.gd), en klein op leeg hout in een plek.
##   EigenBord.bewaar("nabil", streken, "blauw")            streken = de Streken waar het kind op schilderde
##   EigenBord.is_er("nabil")
##   b.zet_los(Woorden.woord("naab"), EigenBord.letters("nabil"), ["goud", "goud", "goud"])      groot, om te lezen
##   toneel.add_child(EigenBord.maak("nabil", kade["borden"]["kruk"]))                           klein; dezelfde gegevens als een Opschrift
## Wat er bewaard wordt is klein (een kilobyte of twee) en blijft op dit toestel.

## De drie potten, in de volgorde van verfpot_1, verfpot_2 en verfpot_3 op het dak: dezelfde kleuren als de verf in de tas.
const KLEUR := {
	"rood": {"rand": Color("571b20"), "licht": Color("ffb8a0"), "vol": Color("ec6a52"), "diep": Color("bd4239")},
	"geel": {"rand": Color("6e3f12"), "licht": Color("ffeda0"), "vol": Color("f7c443"), "diep": Color("d8932a")},
	"blauw": {"rand": Color("1d2b57"), "licht": Color("a9d3f7"), "vol": Color("4f93dc"), "diep": Color("2f66ad")},
}
const FIJN := 0.7                      ## zoveel letterhonderdsten mag een bewaarde streek van de echte afwijken: dat zie je niet

static func pot(nr: int) -> String: return KLEUR.keys()[clampi(nr - 1, 0, KLEUR.size() - 1)]

# ------------------------------------------------------------------ bewaren

static func _alle() -> Dictionary: return Staat.gegevens.get_or_add("eigen_borden", {})
static func is_er(naam: String) -> bool: return _alle().has(naam)

static func bewaar(naam: String, s: Streken, kleur: String) -> void:
	var w := {"woord": s.woord_, "kleur": kleur, "letters": []}
	for i in s.lijnen.size(): w["letters"].append({"romp": s.lijnen[i].map(_schrijf), "streepje": s.tekens[i].map(_schrijf), "puntjes": _schrijf(Transform2D(0.0, Vector2.ONE * Schrift.HONDERD, 0.0, Vector2.ZERO) * s.letters[i]["lichtjes"], false)})
	_alle()[naam] = w
	Staat.bewaar()

static var _kas := {}
## Zijn letters, om mee te tekenen; null = dat bord is er nog niet.
static func letters(naam: String) -> Streken:
	if not is_er(naam): return null
	var w: Dictionary = _alle()[naam]
	var sleutel := hash(w)
	if not _kas.has(sleutel):
		var s := Streken.leeg(Woorden.woord(w["woord"]), KLEUR[w["kleur"]])
		for i in w["letters"].size():
			var l: Dictionary = w["letters"][i]
			s.zet(i, l["romp"].map(_lees), _lees(l["puntjes"]))
			s.zet_streepje(i, l["streepje"].map(_lees))
		_kas = {sleutel: s}                                  # alleen het laatste: een kind dat nog eens schildert laat het vorige los
	return _kas[sleutel]

static func woord(naam: String) -> String: return str(_alle()[naam]["woord"]) if is_er(naam) else ""

## "x,y x,y ...", in tienden van een letterhonderdste. Punten waar de streek gewoon rechtdoor gaat blijven weg.
static func _schrijf(l: PackedVector2Array, dun := true) -> String:
	return " ".join(Array(_dun(l) if dun else l).map(func(p: Vector2) -> String: return "%d,%d" % [roundi(p.x * 10.0), roundi(p.y * 10.0)]))

static func _lees(t: String) -> PackedVector2Array:
	var uit := PackedVector2Array()
	for xy in t.split(" ", false): uit.append(Vector2(xy.get_slice(",", 0).to_int(), xy.get_slice(",", 1).to_int()) / 10.0)
	return uit

## Het punt dat het verst van de rechte lijn tussen begin en eind ligt blijft, en zo verder met de twee helften, tot niets meer verder dan FIJN ernaast ligt.
static func _dun(l: PackedVector2Array) -> PackedVector2Array:
	if l.size() < 3: return l
	var houd := {0: true, l.size() - 1: true}
	var rij := [Vector2i(0, l.size() - 1)]
	while not rij.is_empty():
		var q: Vector2i = rij.pop_back()
		var verst := FIJN
		var wie := -1
		for i in range(q.x + 1, q.y):
			var d := l[i].distance_to(Geometry2D.get_closest_point_to_segment(l[i], l[q.x], l[q.y]))
			if d > verst:
				verst = d
				wie = i
		if wie < 0: continue
		houd[wie] = true
		rij.append(Vector2i(q.x, wie))
		rij.append(Vector2i(wie, q.y))
	return PackedVector2Array(range(l.size()).filter(func(i: int) -> bool: return houd.has(i)).map(func(i: int) -> Vector2: return l[i]))

# ------------------------------------------------------------------ klein, in een plek

var _plaat: ImageTexture
var _t := 0.0
var _punten := PackedVector2Array()

## `g` = {midden, breed, hoog, helling}, in kunstpixels: het lege hout waar het op komt (kade.json, "borden").
static func maak(naam: String, g: Dictionary) -> EigenBord:
	var e := EigenBord.new()
	var s := letters(naam)
	e.position = Vector2(g["midden"][0], g["midden"][1]).round()
	e.z_index = 3000
	e.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if s != null: e._teken_klein(s, int(g["breed"]), int(g["hoog"]), float(g.get("helling", 0.0)))
	return e

## Zo groot als past, en kolom voor kolom verschoven zodat het met de muur meeloopt.
func _teken_klein(s: Streken, breed: int, hoog: int, helling: float) -> void:
	var recht := _heel_klein(s, breed, hoog)
	var b := recht.get_width()
	var op := ceili(absf(helling) * b)
	var uit := Image.create_empty(b, recht.get_height() + op, false, Image.FORMAT_RGBA8)
	for x in b: uit.blit_rect(recht, Rect2i(x, 0, 1, recht.get_height()), Vector2i(x, roundi(x * helling) + (op if helling < 0.0 else 0)))
	_plaat = ImageTexture.create_from_image(uit)
	queue_redraw()

## Zo klein valt een streek uit elkaar, of loopt alles in elkaar. Daarom mag het bord hier in de breedte wat rekken, is een streek twee kunstpixels dik, en een lichtje ook.
const REK := 1.9
static func _heel_klein(s: Streken, breed: int, hoog: int) -> Image:
	var k := s.kader()
	k = Rect2(k.position * Schrift.HONDERD, k.size * Schrift.HONDERD).grow(-Streken.DIK)
	var ruim := Vector2(breed - 4, hoog - 4)                    # een streek is twee dik, en eromheen loopt een rand
	var maat := ruim / k.size
	maat = Vector2(minf(maat.x, maat.y * REK), minf(maat.y, maat.x * REK))
	var om := Rect2i(Vector2i.ZERO, Vector2i((k.size * maat).round()) + Vector2i(4, 4))
	var vorm: Array[Rect2i] = []
	for i in s.lijnen.size(): for l: PackedVector2Array in s.lijnen[i] + s.tekens[i]:
		var p := PackedVector2Array(Array(l).map(func(q: Vector2) -> Vector2: return (q - k.position) * maat))
		for q in Schrijver.verdeel(p, maxi(2, ceili(Schrijver.lengte(p) * 2.0))): vorm.append(Rect2i(Vector2i(q.round()) + Vector2i(1, 1), Vector2i(2, 2)))
	var lagen := Schrift.relief(vorm, om, s.verf)
	var uit := lagen[0]
	uit.blit_rect_mask(lagen[1], lagen[1], om, Vector2i.ZERO)
	for l in s.letters: for p: Vector2 in l["lichtjes"]:
		var q := Vector2i(((p * Schrift.HONDERD - k.position) * maat).round()) + Vector2i(1, 1)
		for r: Rect2i in [Rect2i(q.x - 1, q.y, 4, 2), Rect2i(q.x, q.y - 1, 2, 4)]: uit.fill_rect(r, Schrift.STIJL["goud"]["rand"])
		uit.fill_rect(Rect2i(q, Vector2i(2, 2)), Schrift.LICHT)
	return uit

func _draw() -> void:
	if _plaat != null: draw_texture(_plaat, (-_plaat.get_size() * 0.5).round())
