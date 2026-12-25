# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Hangt er een bord, dan staat Stip eronder op haar plank. Komt daar iemand met zijn ogen achter terecht, dan hupt ze opzij, ook terwijl het kind leest (kern/regie.gd, _maak_plaats()).

const DAAR := Vector2(135, 290)
var r: Regie

## Een bord op de kade, met Noera ergens waar ze niemand in de weg zit.
func _met_een_bord(maat: Vector2i) -> void:
	await _begin({"kent_stip": true, "weet_van_stip": true}, maat)
	r = await RoepPlek.begin(h, false)
	r.zet("noera", "speler")
	_noera(Vector2(20, 340))
	r.wereld.dier("speler").zet_neer(Platen.van_plek(r.wereld.plek, Vector2(250, 345)))
	_vaart(3.0)
	r.toon_bord("naar", ["goud", "goud", "goud"])
	await _s(1.0)

func _noera(waar_: Vector2) -> void:
	var n: Node2D = r.wereld.dier("noera")
	n.zet_neer(Platen.van_plek(r.wereld.plek, waar_))
	n.draai(0)

## Zit Stip voor de ogen van Noera?
func _ervoor() -> bool:
	var g: Rect2 = r.wereld.dier("noera").gezicht()
	return Rect2(r.wereld.op_scherm(g.position), g.size * r.wereld.maat()).intersects(Rect2(r.stip.position - Vector2(24.0, 58.0), Vector2(48.0, 58.0)))

## Zet Noera met haar ogen precies achter Stip.
func _erachter() -> void:
	var g: Rect2 = r.wereld.dier("noera").gezicht()
	_noera(r.wereld.dier("noera").voet() + r.wereld.van_scherm(r.stip.position - Vector2(0.0, 30.0)) - g.get_center())

func test_ze_gaat_opzij() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640), Vector2i(768, 1024)]:
		await _met_een_bord(maat)
		var hier: float = r.stip.position.x
		await _s(2.0)
		gelijk(r.stip.position.x, hier, "%s: zit er niemand achter, dan blijft ze staan" % maat)
		_erachter()
		waar(_ervoor(), "%s: Noera zit nu achter haar" % maat)
		await _s(1.0)
		waar(not _ervoor(), "%s: ze ging opzij: van %.0f naar %.0f" % [maat, hier, r.stip.position.x])
		var daar: float = r.stip.position.x
		await _s(3.0)
		gelijk(r.stip.position.x, daar, "%s: en ze hupt niet heen en weer" % maat)
		await _eind()

## Wijst het bord een letter aan, dan blijft ze daaronder staan zolang die oplicht.
func test_wijst_het_bord_dan_blijft_ze_erbij() -> void:
	await _met_een_bord(Vector2i(480, 640))
	r.bord.wijs_letter(1)
	await _s(0.6)
	_erachter()
	var hier: float = r.stip.position.x
	await _s(1.0)
	gelijk(r.stip.position.x, hier, "ze wijst nog")
	r.bord.wijs_niets()
	await _s(1.0)
	waar(not _ervoor(), "en dan gaat ze opzij")
	await _eind()
