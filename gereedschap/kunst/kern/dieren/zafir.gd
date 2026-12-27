# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier.gd"
## Zafir de hommel (verhaal 7), klein leven zonder stem: hij zoemt heel laag, en prikt nooit. Dikker en ronder dan Zayn de bij, met een wit staartje, een bontkraag en een kaneelbruine kop. Hij is het lichtje dat van de trommel de
## dikke Dhaa maakt. Getekend in losse beeldpunten, 17 breed en 15 hoog. Het spel laat hem hangen, zitten en vliegen met spel/ui/zayn.gd: Zayn.maak(r.wereld, punt, INF, "zafir").
##   hangtA hangtB · blijA blijB (0, 0) = het midden van zijn lijf;  zit · zit_blij · zit_dicht  (0, 0) = waar hij op zit;  lichtA lichtB  hij hangt met een lichtje onder zijn buik: zo licht hij bij op de laatste trap
## kijkt 0 = naar rechts, 3 = naar links. Zijn reuzenschaduw staat in beeld/figuren20: schaduw/hommel#0 en #1.
const OP := ["....bbb..bbb.....", "...bwwwbbwwwb....", "...bwwWbbwwWb....", "....bwwwwwwb....."]
const NEER := [".................", ".................", ".bbbb....bbbb....", "bwwwWbbbbwwwWb..."]
const DICHT := [".................", ".................", "..bbbbbbb........", ".bwwWwwwwbb......"]
const LIJF := ["....kkkkkkkk..k..", "..kkykkkyyykkk.k.", ".kwwyykkkyyyrrk..", "kwwwyykkkyyyrrrk.", "kwwwyykkkyyyrXXrk", "kwwwyykkkyyyrXork", ".kwwyykkkyyyrrpk.", ".kkwyykkkyyyrmk..", "..kkkykkkyykkk...", "....kkkkkkkk.....", "......k..k......."]
const OOG := {"open": ["XX", "Xo"], "blij": ["XX", "rr"], "dicht": ["rr", "XX"]}
const KL := {"b": Color("#7FA9C4"), "w": Color("#F1F6F4"), "W": Color("#FFFFFF"), "k": Color("#4A3530"), "y": Color("#F4BE45"), "r": Color("#D98B52"), "X": Color("#33242A"), "o": Color("#FFFFFF"), "p": Color("#F6A98A"), "m": Color("#8F4F34"), "s": Color("#FFD250"), "S": Color("#FFF3BE"), "t": Color("#E0A02C")}
const LICHT := ["..tsst...", ".tsSSst..", ".sSSSSs..", ".tsSSst..", "..tsst..."]
const HOUDT := {      ## [vleugels, ogen, zit hij, lichtje]
	"rust": [OP, "open", false, false], "hangtA": [OP, "open", false, false], "hangtB": [NEER, "open", false, false], "blijA": [OP, "blij", false, false], "blijB": [NEER, "blij", false, false], "knipper": [OP, "dicht", false, false],
	"lichtA": [OP, "open", false, true], "lichtB": [NEER, "open", false, true],
	"zit": [DICHT, "open", true, false], "zit_blij": [DICHT, "blij", true, false], "zit_dicht": [DICHT, "dicht", true, false], "slaaptA": [DICHT, "dicht", true, false], "slaaptB": [DICHT, "dicht", true, false],
}

func gegevens() -> Dictionary: return {"kleuren": {"b": KL["y"], "d": KL["k"], "e": KL["p"], "l": KL["w"]}, "loop": [1.0, 0.4, 1.0], "alleen_voor": HOUDT.keys(), "ook": {"hangt": "hangtA", "licht": "lichtA"}}
func houdingen() -> Array: return HOUDT.keys()
func ankerpunten(_naam: String) -> Dictionary: return {}

func plaat(naam: String, rot: int) -> Art.Plaat:
	_kas = [naam, {"ogen": [Vector3.ZERO, Vector3.ZERO]}]
	var h: Array = HOUDT[naam]
	var lijf := LIJF.duplicate()
	for i in 2: lijf[4 + i] = (lijf[4 + i] as String).left(13) + OOG[h[1]][i] + (lijf[4 + i] as String).substr(15)
	var rijen: Array = h[0] + lijf
	var img := Image.create_empty(17, rijen.size() + 5, false, Image.FORMAT_RGBA8)
	if h[3]: for y in 5: for x in 9:
		var c: String = LICHT[y][x]
		if c != ".": img.set_pixel(4 + x if rot in [0, 1] else 12 - x, y + rijen.size() - 1, KL[c])
	for y in rijen.size(): for x in 17:
		var c: String = rijen[y][x]
		if c != ".": img.set_pixel(x if rot in [0, 1] else 16 - x, y, KL[c])
	var vak := img.get_used_rect()
	return Art.Plaat.new(img.get_region(vak), vak.position.x - 8, vak.position.y - (15 if h[2] else 9))
