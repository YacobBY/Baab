# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier.gd"
## Alleen de ogen van de leeuw: goud, in het donker. Achter het luikje, en later heel laag in de open deur. (0, 0) = midden tussen zijn ogen.
## Ze zijn net zo groot als in zijn gezicht (leeuw.gd) en staan net zo ver uit elkaar: gaan ze omhoog tot aan `ogen` van leeuw@deur/donker, dan passen ze precies.
##   rust  knipper  kijk (opzij: 0 = naar rechts, 3 = naar links)  laag (naar beneden, naar jou)  hoog (naar boven)  praatA praatB  blij  groot (hij schrikt)  smal (hij heeft slaap)  dicht
## Wat hij zegt zie je aan zijn oogleden: laag_praat, kijk_praat. Samen zijn ze 27 breed en 8 hoog, en er zit niets omheen: teken zelf het donker erachter.
## Als los stukje (Kijkgat.los(r.wereld, "leeuw@ogen/recht#0", punt, "dieren")) heten ze recht, opzij en omlaag: elk #0 en #knipper, en _praat om en om.
const GOUD := Color("#FFC94A")
const GOUD_L := Color("#FFE38F")
const GOUD_D := Color("#C98A2C")
const PUPIL := Color("#2A1E2E")
const AF := 9                              ## zover zit het midden van een oog van (0, 0)

const VORM := {
	"rust": ["..ddddd..", ".dggggGd.", "dggPPPGGd", "dgPPPwwgd", "dgPPPwwgd", "dgPPPPPgd", ".dgPPPgd.", "..ddddd.."],
	"kijk": ["..ddddd..", ".dgggGGd.", "dggggPPPd", "dgggPPwwd", "dgggPPwwd", "dgggPPPPd", ".dgggPPd.", "..ddddd.."],
	"laag": ["..ddddd..", ".dggggGd.", "dggggggGd", "dggPPPggd", "dgPPPwwgd", "dgPPPwwgd", ".dPPPPPd.", "..ddddd.."],
	"hoog": ["..ddddd..", ".dPPPPPd.", "dgPPPwwgd", "dgPPPwwgd", "dggPPPggd", "dggggggGd", ".dggggGd.", "..ddddd.."],
	"half": [".........", "..ddddd..", ".ddddddd.", "dgPPPwwgd", "dgPPPwwgd", "dgPPPPPgd", ".dgPPPgd.", "..ddddd.."],
	"half_kijk": [".........", "..ddddd..", ".ddddddd.", "dgggPPwwd", "dgggPPwwd", "dgggPPPPd", ".dgggPPd.", "..ddddd.."],
	"half_laag": [".........", "..ddddd..", ".ddddddd.", "ddgPPPgdd", "dgPPPwwgd", "dgPPPwwgd", ".dPPPPPd.", "..ddddd.."],
	"smal": [".........", ".........", "..ddddd..", ".ddddddd.", "dgPPPwwgd", "dgPPPPPgd", ".ddddddd.", "........."],
	"dicht": [".........", ".........", ".........", ".........", "d.......d", "dd.....dd", ".ddddddd.", "........."],
	"blij": [".........", ".........", "..ggggg..", ".gg...gg.", "gg.....gg", "g.......g", ".........", "........."],
	"groot": ["..ddddd..", ".dgggGGd.", "dgggggGGd", "dggPPwggd", "dggPPPggd", "dggPPPggd", "dgggggggd", ".dgggggd.", "..ddddd.."],
}
const HOUDT := {"rust": "rust", "knipper": "dicht", "dicht": "dicht", "kijk": "kijk", "laag": "laag", "hoog": "hoog", "praatA": "half", "praatB": "rust", "kijk_praatA": "half_kijk", "kijk_praatB": "kijk",
	"laag_praatA": "half_laag", "laag_praatB": "laag", "blij": "blij", "blij_praatA": "blij", "blij_praatB": "dicht", "groot": "groot", "smal": "smal", "kijk_knipper": "dicht", "laag_knipper": "dicht"}

func gegevens() -> Dictionary: return {"kleuren": {"b": GOUD, "d": GOUD_D, "e": GOUD, "l": GOUD_L}, "loop": [1.0, 0.4, 1.0], "alleen_voor": HOUDT.keys(), "los_stuk": LOS}

## De namen voor Kijkgat.los (kern/dier_bak.gd zet ze erbij): #0 knippert vanzelf, en _praat wisselt om en om.
const LOS := {"recht#0": "rust/0", "recht#knipper": "knipper/0", "recht_praat#0": "praatA/0", "recht_praat#1": "praatB/0", "opzij#0": "kijk/0", "opzij#knipper": "knipper/0", "opzij_praat#0": "kijk_praatA/0", "opzij_praat#1": "kijk_praatB/0",
	"omlaag#0": "laag/0", "omlaag#knipper": "knipper/0", "omlaag_praat#0": "laag_praatA/0", "omlaag_praat#1": "laag_praatB/0", "dicht#0": "dicht/0", "blij#0": "blij/0"}
func houdingen() -> Array: return HOUDT.keys()

## Tekent een oog op een vel: `links` = dat links op het beeld. In het verste hoekje van elk oog is het goud wat donkerder.
static func zet(img: Image, wat: String, links: bool, midden: Vector2i, kant := 1.0) -> void:
	var rijen: Array = VORM[wat]
	var kl := {"g": GOUD, "G": GOUD_L, "d": GOUD_D, "P": PUPIL, "w": Color.WHITE}
	for j in rijen.size():
		var rij: String = rijen[j]
		if kant < 0.0 and "kijk" in wat: rij = rij.reverse()
		for i in rij.length():
			var q := midden + Vector2i(i - rij.length() / 2, j - rijen.size() / 2)
			if rij[i] != "." and Rect2i(Vector2i.ZERO, img.get_size()).has_point(q): img.set_pixelv(q, kl[rij[i]])

func plaat(naam: String, rot: int) -> Art.Plaat:
	_kas = [naam, {"ogen": [Vector3.ZERO, Vector3.ZERO]}]
	var img := Image.create_empty(41, 15, false, Image.FORMAT_RGBA8)
	for links: bool in [true, false]: zet(img, HOUDT[naam], links, Vector2i(20 + (-AF if links else AF), 7), 1.0 if rot in [0, 1] else -1.0)
	var vak := img.get_used_rect()
	return Art.Plaat.new(img.get_region(vak), vak.position.x - 20, vak.position.y - 7)

func ankerpunten(_naam: String) -> Dictionary: return {}
