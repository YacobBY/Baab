# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Het beeld van verhaal 2 dat boven een bord zweeft, in de tas zit en over het beeld heen komt: `licht2`, `spul2` en `bootjes2` (kern/platen.gd vindt ze zelf). Of je in een oogopslag
## ziet wat het is moet een mens zeggen; hier: is alles er, is het groot genoeg, lijkt niets op zijn buurman, en klopt het met de letters?

const LICHT := ["moerbeien", "meisjes", "planten", "huis", "hand", "noera", "yara", "post", "lantaarn"]
const LICHT_1 := ["deur", "slagtand", "vlam", "rana", "baba"]
const TAS := ["koffer", "pakje", "briefje_waaw"]
const TAS_1 := ["pet", "verf", "thee", "bananen", "kwast", "ketel", "ketel_vol", "lucifers", "briefje"]
const RUIT := ["ruit/theeblad", "ruit/glas", "ruit/poot", "ruit/kas"]

func _plaat(atlas: String, naam: String) -> Image:
	var q := Platen.plaat(atlas, naam)
	return q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))

## Hoeveel twee plaatjes verschillen: het deel van de punten waar de kleur echt anders is, of waar maar een van de twee iets heeft.
func _anders(a: Image, b: Image) -> float:
	var n := 0
	for y in a.get_height(): for x in a.get_width():
		var p := a.get_pixel(x, y)
		var q := b.get_pixel(x, y)
		if absf(p.a - q.a) > 0.5 or p.a > 0.5 and absf(p.r - q.r) + absf(p.g - q.g) + absf(p.b - q.b) > 0.3: n += 1
	return float(n) / (a.get_width() * a.get_height())

func test_elke_naam_is_er() -> void:
	for n: String in LICHT:
		waar(Platen.heeft("licht", n), "licht: " + n)
		gelijk(Platen.plaat("licht", n).maat(), Vector2(90, 90), n)
	for n: String in TAS: gelijk(Platen.plaat("spul", "tas/" + n).maat(), Vector2(28, 28), n)
	for n: String in RUIT + ["bes", "briefje_waaw", "kleintje#0", "kleintje#1", "kleintje#krul0", "kleintje#krul1", "druppel#0", "druppel#1"]: waar(Platen.heeft("spul", n), n)
	for l: String in ["zusjes", "koffer", "bankje"]: for k in 4: gelijk(Platen.plaat("bootjes", "boot/%s#%d" % [l, k]).maat(), Platen.plaat("bootjes", "boot/leeg#%d" % k).maat(), "bootje " + l)

func test_het_oude_vel_gaat_voor() -> void:
	gelijk(Platen._vel("licht", "deur"), "res://beeld/licht", "wat er al was komt uit het gewone vel")
	gelijk(Platen._vel("licht", "moerbeien"), "res://beeld/licht2", "wat nieuw is uit het tweede")
	gelijk(Platen._vel("spul", "bestaat_niet"), "res://beeld/spul", "en wat er niet is ook uit het gewone: daar staat dan de waarschuwing bij")
	waar(not Platen.heeft("spul", "bestaat_niet"), "wat er niet is is er niet")

## Een houding die er later bij kwam staat in een tweede vel van dat dier: de plek vraagt er gewoon om.
func test_een_tweede_vel_van_een_dier() -> void:
	Platen._atlassen["res://beeld/dieren/baba2"] = {"baba/proefhouding/0": Platen._atlas("res://beeld/dieren/baba")["baba/rust/0"]}
	gelijk(Platen._vel("dieren", "baba/proefhouding/0"), "res://beeld/dieren/baba2", "die houding")
	gelijk(Platen._vel("dieren", "baba/rust/0"), "res://beeld/dieren/baba", "en al het andere zoals het was")
	waar(Platen.dier("baba", "proefhouding", 0) != null, "de plek krijgt hem")
	Platen.vergeet_dieren(["baba"])
	waar(Platen._atlassen.has("res://beeld/dieren/baba2"), "blijft het dier, dan blijft zijn tweede vel ook")
	Platen.vergeet_dieren()
	waar(not Platen._atlassen.has("res://beeld/dieren/baba2"), "en anders niet")

## Elk woord dat een kind leest heeft een plaatje, en dat is anders dan alle andere: ook dan de vijf van verhaal 1.
func test_plaatjes_van_licht() -> void:
	var woorden: Dictionary = Woorden.bron()["woorden"]
	for id: String in woorden: if woorden[id].has("plaatje"): waar(Platen.heeft("licht", woorden[id]["plaatje"]) or load("res://tests/nep/komt_nog.gd").mag_missen(woorden[id]["plaatje"]), "het plaatje bij " + id)
	var alle := LICHT + LICHT_1
	var beelden_ := {}
	for n: String in alle: beelden_[n] = _plaat("licht", n)
	for n: String in LICHT:
		var licht := 0
		for y in 90: for x in 90: if beelden_[n].get_pixel(x, y).a > 0.9: licht += 1
		waar(licht > 900 and licht < 3600, "%s: niet te mager en niet te vol: %d punten" % [n, licht])
	for a: String in alle: for b: String in alle: if a < b: waar(_anders(beelden_[a], beelden_[b]) > (0.07 if a in ["noera", "rana", "yara"] and b in ["noera", "rana", "yara"] else 0.15), "%s en %s zijn te onderscheiden (%.2f)" % [a, b, _anders(beelden_[a], beelden_[b])])

func test_in_de_tas() -> void:
	var beelden_ := {}
	for d: String in TAS + TAS_1: beelden_[d] = _plaat("spul", "tas/" + d)
	for d: String in TAS:
		var vlak: Rect2i = beelden_[d].get_used_rect()
		waar(vlak.size.x >= 22 and vlak.size.y >= 19 and maxi(vlak.size.x, vlak.size.y) >= 24, "%s vult zijn vakje: %s" % [d, vlak.size])
		for e: String in TAS + TAS_1: if d != e and [d, e] != ["briefje_waaw", "briefje"]: waar(_anders(beelden_[d], beelden_[e]) > 0.4, "%s en %s zijn te onderscheiden (%.2f)" % [d, e, _anders(beelden_[d], beelden_[e])])

func _is_goud(k: Color) -> bool: return k.a > 0.9 and k.r > k.b + 0.3 and k.s > 0.45
func _is_dof(k: Color) -> bool: return k.a > 0.9 and k.b > k.r + 0.05 and k.b > k.g + 0.05

## Op het briefje is alleen de middelste letter wakker; de twee ernaast slapen nog, precies waar ze waren.
func test_een_letter_op_het_briefje_is_wakker() -> void:
	for q: Array in [["briefje", "briefje_waaw", 90], ["tas/briefje", "tas/briefje_waaw", 12]]:
		var oud := _plaat("spul", q[0])
		var nieuw := _plaat("spul", q[1])
		gelijk(nieuw.get_size(), oud.get_size(), q[1])
		var goud: Array[Vector2i] = []
		var dof := Rect2i()
		for y in nieuw.get_height(): for x in nieuw.get_width():
			if _is_goud(nieuw.get_pixel(x, y)): goud.append(Vector2i(x, y))
			if _is_dof(nieuw.get_pixel(x, y)):
				dof = Rect2i(x, y, 1, 1) if not dof.has_area() else dof.merge(Rect2i(x, y, 1, 1))
				waar(_is_dof(oud.get_pixel(x, y)), "%s: een slapende letter staat waar hij stond: %d, %d" % [q[1], x, y])
		waar(goud.size() >= int(q[2]), "%s: er is goud te zien: %d punten" % [q[1], goud.size()])
		for p in goud: if p.x <= dof.position.x + 2 or p.x >= dof.end.x - 3: fout("%s: het goud blijft in het midden: %s in %s" % [q[1], p, dof])
		waar(dof.size.x > nieuw.get_width() * 0.6, "%s: links en rechts slaapt er nog een: %s" % [q[1], dof])

## Wie de letter Taa op het raam veegt, veegt het theeblad tevoorschijn: overal langs zijn lijn ligt koper. En waar zijn twee lichtjes horen passen twee glazen, met hun voeten op het blad.
func test_het_theeblad_is_de_letter() -> void:
	var blad := _plaat("spul", "ruit/theeblad")
	var streken := Schrijver.lees(JSON.parse_string(FileAccess.get_file_as_string("res://kern/letters.json"))["letters"]["taa_los"])
	var lijn: PackedVector2Array = streken[0]
	var s := 188.0 / (lijn[0].x - lijn[-1].x)                # van zijn begin tot zijn eind is het op het raam 188 breed (ui/damp.gd)
	var om := func(p: Vector2) -> Vector2: return Vector2(135.0 + 94.0, 135.0 - 48.0) + (p - lijn[0]) * s
	var koper := 0
	var punten := Schrijver.verdeel(lijn, 120)
	for p: Vector2 in punten:
		var k := blad.get_pixelv(Vector2i(om.call(p)))
		if k.r > 0.6 and k.g < k.r * 0.79 and k.b < k.r * 0.6 or k.r > 0.98 and k.b > 0.6: koper += 1      # koper, of de glans erop; het hout van de tafel is geler
	waar(koper > 114, "%d van de 120 punten op de lijn van Taa zijn koper" % koper)
	var glas := Platen.plaat("spul", "ruit/glas")
	for l: PackedVector2Array in streken.slice(1):
		var m: Vector2 = om.call(l[0])
		waar(Rect2(20, 20, 230, 230).encloses(Rect2(m + glas.schuif, glas.maat())), "het glas past in beeld: %s" % m)
		var k := blad.get_pixelv(Vector2i(m + Vector2(0.0, 40.0)))
		waar(k.r > k.b + 0.2, "en staat op het blad: %s" % k)

## Het wormpje: opgekruld heeft het zijn kop rechtsboven en zijn staart linksonder, zoals de krul die het kind gaat schrijven.
func test_het_kleintje() -> void:
	var b := {}
	for n: String in ["0", "1", "krul0", "krul1"]: b[n] = _plaat("spul", "kleintje#" + n)
	for n: String in b: for m: String in b: if n < m: waar(_anders(b[n], b[m]) > 0.12, "%s en %s zijn anders" % [n, m])
	var som := [Vector2.ZERO, 0, Vector2.ZERO, 0]
	for y in b["krul1"].get_height(): for x in b["krul1"].get_width():
		if b["krul1"].get_pixel(x, y).a < 0.5: continue
		var i := 0 if y < 9 else 2
		som[i] += Vector2(x, y)
		som[i + 1] += 1
	waar(som[1] > 40 and som[3] > 25 and som[0].x / som[1] > som[2].x / som[3] + 1.5, "zijn kop staat rechts boven zijn staart: %s" % [som])
