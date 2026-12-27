# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier.gd"
## Zayn de bij (verhaal 4): klein, rond en vriendelijk. Hij zegt alleen "zzz", en prikt nooit: hij heeft geen angel. Hij hangt boven de goot van Zaaj, waar het lichtje komt, en is net zo groot.
## Getekend in losse beeldpunten, want op deze maat is elk punt er een. Het spel laat hem hangen, zitten en vliegen met spel/ui/zayn.gd.
##   hangtA hangtB   zijn vleugels gaan op en neer;   blijA blijB  zo ook, met lachende ogen           (0, 0) = het midden van zijn lijf
##   zit  zit_blij  zit_dicht   zijn vleugels liggen op zijn rug                                        (0, 0) = waar hij op zit, midden onder zijn buik
## kijkt 0 = naar rechts, 3 = naar links.
const OP := ["...bbb.bbb....", "..bwwwbwwwb...", "..bwwWbwwWb...", "...bwwwwwb...."]
const NEER := ["..............", ".bbbb..bbbb...", "bwwwWbbwwwWb..", ".bbwwwwwwbb..."]
const DICHT := ["..............", "..............", ".bbbbbb.......", "bwwWwwwbb....."]
const LIJF := ["...kkkkkkkk.k.", "..kykkyyYYYk..", ".kyykkyyYYYYk.", ".kyykkyyYXXYk.", ".kyykkyyYXoYk.", ".kyykkyyYYYpk.", "..kykkyyYmmk..", "...kkkkkkkk..."]
const OOG := {"open": ["XX", "Xo"], "blij": ["XX", "YY"], "dicht": ["YY", "XX"]}      ## die twee beeldpunten breed op rij 3 en 4
const KL := {"b": Color("#7FA9C4"), "w": Color("#D9EEF7"), "W": Color("#FFFFFF"), "k": Color("#5A3E2E"), "y": Color("#F2B63A"), "Y": Color("#FFD35A"), "X": Color("#3A2A2A"), "o": Color("#FFFFFF"), "p": Color("#F29A7C"), "m": Color("#A5662E")}
const HOUDT := {      ## [vleugels, ogen, zit hij]
	"rust": [OP, "open", false], "hangtA": [OP, "open", false], "hangtB": [NEER, "open", false], "blijA": [OP, "blij", false], "blijB": [NEER, "blij", false], "knipper": [OP, "dicht", false],
	"zit": [DICHT, "open", true], "zit_blij": [DICHT, "blij", true], "zit_dicht": [DICHT, "dicht", true], "slaaptA": [DICHT, "dicht", true], "slaaptB": [DICHT, "dicht", true],
}

func gegevens() -> Dictionary: return {"kleuren": {"b": KL["y"], "d": KL["k"], "e": KL["p"], "l": KL["Y"]}, "loop": [1.0, 0.4, 1.0], "alleen_voor": HOUDT.keys(), "ook": {"hangt": "hangtA"}}
func houdingen() -> Array: return HOUDT.keys()
func ankerpunten(_naam: String) -> Dictionary: return {}

func plaat(naam: String, rot: int) -> Art.Plaat:
	_kas = [naam, {"ogen": [Vector3.ZERO, Vector3.ZERO]}]
	var h: Array = HOUDT[naam]
	var lijf := LIJF.duplicate()
	for i in 2: lijf[3 + i] = (lijf[3 + i] as String).left(9) + OOG[h[1]][i] + (lijf[3 + i] as String).substr(11)
	var rijen: Array = h[0] + lijf
	var img := Image.create_empty(14, rijen.size(), false, Image.FORMAT_RGBA8)
	for y in rijen.size(): for x in 14:
		var c: String = rijen[y][x]
		if c != ".": img.set_pixel(x if rot in [0, 1] else 13 - x, y, KL[c])
	var vak := img.get_used_rect()
	return Art.Plaat.new(img.get_region(vak), vak.position.x - 7, vak.position.y - (12 if h[2] else 8))
