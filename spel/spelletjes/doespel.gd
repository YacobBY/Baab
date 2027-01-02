# SPDX-License-Identifier: GPL-3.0-or-later
class_name DoeSpel
extends Kiesspel
## De basis van de spelletjes van de vierde deur (docs/REEKS.md): een doe-woord zegt wat iemand deed, en zijn staart zegt wie. Hij is Nabil, zij is Rana (ui/doebeeld.gd).
## Hier staat welke doe-woorden er zijn, welke het kind al las, en hoe zo'n plaatje op een kaart komt.

## In dit hoofdstukje leest het kind het doe-woord voor het eerst; de vorm met de Taa erachter komt in hoofdstukje 67.
const LEEST_IN := {"fataha": 66, "dachala": 68, "charadja": 68, "achadha": 69, "akala": 69}
const ZIJ_IN := 67
const DINGEN := {"opent": ["deur", "kist"], "in": ["huis"], "uit": ["huis"], "pakt": ["brood"], "eet": ["brood"]}

## De doe-woorden die er zijn, met hun opname: [{"woord": "fatahat", "wie": "zij", "doet": "opent", "zegt": "ar/woord_fatahat"}]. Alleen wat het kind al las; zijn dat er te weinig, dan allemaal.
static func woorden() -> Array:
	var uit: Array = []
	var alle: Dictionary = Woorden.bron()["woorden"]
	var tot := 999 if alles_open() else ver()
	for id: String in alle:
		var w: Dictionary = alle[id]
		if w.has("woorden") or not ResourceLoader.exists("res://stem/ar/woord_%s.ogg" % id): continue
		var zij := str(w.get("regel", "")) == "zij_deed"
		var grond := str(w.get("grond", "")) if zij else id
		if not Doe.DOET.has(grond): continue
		uit.append({"woord": id, "wie": "zij" if zij else "hij", "doet": Doe.DOET[grond], "zegt": "ar/woord_" + id, "ver": maxi(int(LEEST_IN[grond]), ZIJ_IN if zij else 0)})
	var kan := uit.filter(func(b: Dictionary) -> bool: return b["ver"] <= tot)
	return kan if kan.size() >= 4 else uit

## `n` andere doe-woorden naast `b`: eerst hetzelfde met de andere staart, dan een ander doe-woord met dezelfde staart. Wie alleen naar het begin of alleen naar het eind kijkt weet het dan nog niet.
static func anders(er: Array, b: Dictionary, n: int) -> Array:
	var staart := er.filter(func(x: Dictionary) -> bool: return x["doet"] == b["doet"] and x["wie"] != b["wie"])
	var stam := er.filter(func(x: Dictionary) -> bool: return x["wie"] == b["wie"] and x["doet"] != b["doet"])
	var rest := er.filter(func(x: Dictionary) -> bool: return x["woord"] != b["woord"])
	for r: Array in [stam, rest]: r.shuffle()
	var uit: Array = []
	var al: Array = [b["woord"]]
	for x: Dictionary in staart + stam.slice(0, 2) + rest:
		if uit.size() < n and not x["woord"] in al:
			uit.append(x)
			al.append(x["woord"])
	return uit

## Het plaatje bij een doe-woord: het speelt zich steeds opnieuw af.
static func beeld_van(wie_: String, doet_: String, ding_ := "") -> DoeBeeld:
	var b := DoeBeeld.new()
	b.lus = true
	b.pijl = true
	b.zet(wie_, ding_ if ding_ != "" else str(DINGEN[doet_].pick_random()), doet_)
	if doet_ == "uit": b.binnen = true
	return b

## Een donker bordje met het plaatje erop.
func teken_doe(v: Rect2, b: DoeBeeld) -> void:
	draw_rect(v.grow(3), WaarSpel.LEI_RAND)
	draw_rect(v, WaarSpel.LEI)
	var k := WaarSpel.keer(v)
	draw_set_transform(WaarSpel.voet(v), 0.0, Vector2(k, k))
	b.teken(self, 84.0, _t)
	draw_set_transform(Vector2.ZERO)
