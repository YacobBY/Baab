# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Losse platen van de haan voor verhaal 3: op de wijzer, en met alleen zijn kop om de deur. spel/beeld/figuren5.png + .json. `bak.sh figuren5`
## Vraag ze gewoon bij `figuren`: Kijkgat.los(r.wereld, "haan/draai#0", punt) kijkt vanzelf ook in dit vel. Wat geen # heeft beweegt vanzelf.
##   haan/draai#0 tot #7               op de wijzer, elke keer een achtste slag verder (van boven gezien met de klok mee): 0 = hij kijkt naar rechts, 2 = recht naar je toe, 4 = naar links,
##                                     6 = van achteren. haan/draai_praat#0 tot #7: hetzelfde, met zijn snavel open, en haan/draai_duizelig#0 tot #7. (0, 0) = waar hij op de pijl staat
##   haan/jamien  haan/jasaar          hij wijst met zijn snavel, naar rechts of naar links (stand 0 en 4). #0 #knipper, _praat#0 en #1. Dan valt hij in slaap: _moe#0, _moe_praat#0 en #1,
##                                     en _slaap#0 en #1
##   haan/deur_rechts  haan/deur_links alleen zijn kop, van achter de rechterkant of de linkerkant van een deuropening. (0, 0) = die rand, op de vloer. #0 #knipper, _praat#0 en #1, _schrik#0.
##                                     Hij komt tevoorschijn in drie stappen: _komt#0, _komt#1, en dan #0
const Art := preload("res://kern/art.gd")
const Atlas := preload("res://kern/gasten_atlas.gd")
const Dier := preload("res://kern/dier.gd")
const Fig := preload("res://onderdelen/figuren.gd")

static func bak(uit: String) -> void:
	var at := Atlas.new()
	var d: Object = Dier.laad("haan")
	for k in 8:
		_op_de_pijl(at, d, "wijzer", k, "draai#%d" % k)
		_op_de_pijl(at, d, "wijzer_praat", k, "draai_praat#%d" % k)
		_op_de_pijl(at, d, "wijzer_duizelig", k, "draai_duizelig#%d" % k)
	for q: Array in [["jamien", 0], ["jasaar", 4]]:
		for h: Array in [["wijst", "#0"], ["wijst_knipper", "#knipper"], ["wijst_praatA", "_praat#0"], ["wijst_praatB", "_praat#1"], ["wijst_moe", "_moe#0"], ["wijst_moe_praatA", "_moe_praat#0"], ["wijst_moe_praatB", "_moe_praat#1"], ["wijst_slaapA", "_slaap#0"], ["wijst_slaapB", "_slaap#1"]]:
			_op_de_pijl(at, d, h[0], q[1], q[0] + h[1])
	for kant: float in [-1.0, 1.0]:
		for h: Array in [["deur", "_komt#0", 0], ["deur", "_komt#1", 8], ["deur", "#0"], ["deur_knipper", "#knipper"], ["deur_praatA", "_praat#0"], ["deur_praatB", "_praat#1"], ["deur_schrik", "_schrik#0"]]:
			_om_de_deur(at, d, h[0], kant, ("deur_rechts" if kant < 0.0 else "deur_links") + h[1], h[2] if h.size() > 2 else KOP_ERUIT)
	at.bewaar(uit, "figuren5", 512)

static func _gedraaid(d: Object, koers: float, zijde := 1.0) -> void:
	d.koers = koers
	d.zijde = zijde
	d._kas = ["", {}]

static func _op_de_pijl(at: Object, d: Object, houding: String, stand: int, naam: String) -> void:
	_gedraaid(d, PI / 4.0 - stand * PI / 4.0, 1.0 if stand < 3 or stand == 7 else -1.0)
	Fig._zet(at, "haan/" + naam, d.plaat(houding, 0), Vector2i.ZERO)

const KOP_ERUIT := 14              ## zover van de rand zit het midden van zijn gezicht
const DIEPER := 3                  ## hij staat net achter de muur
const KOP := ["kop", "kam", "kraag", "snavel", "onder", "keel", "tong", "lel"]

## kant -1: van achter de rechterkant van de opening, hij kijkt naar links.
static func _om_de_deur(at: Object, d: Object, houding: String, kant: float, naam: String, eruit: int) -> void:
	_gedraaid(d, 0.0 if kant > 0.0 else -PI / 2.0, kant)
	d._bouw("deur")
	var gezicht: Vector3 = (d._naar(d._punt["oog"], 0) + d._naar(d._punt["oog_ver"], 0)) * 0.5
	var rand := roundi(gezicht.x - kant * eruit)
	Fig._zet(at, "haan/" + naam, Fig._beeld(d, houding, func(px: Vector2, _q: Vector3, g: String) -> bool: return (px.x - rand) * kant < 0.0 or not g in KOP), Vector2i(rand, DIEPER))
