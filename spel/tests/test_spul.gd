# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Wat er in de tas zit, de gezichten van licht, het briefje, en de bootjes voor de nacht en in de verte (gereedschap/kunst/onderdelen/spul.gd, licht.gd en bootjes.gd). Of je in
## een oogopslag ziet wat het is moet een mens zeggen; hier: is alles er, is het groot genoeg, en lijkt niets op zijn buurman?
const TAS := ["pet", "verf", "thee", "bananen", "kwast", "ketel", "ketel_vol", "lucifers", "briefje"]
const WOORD := "ضَوْء"                    ## van het briefje: woorden.tsv, daw', licht. Zonder lichtje en zonder tekens, dus drie doffe vormen

func _plaat(atlas: String, naam: String) -> Image:
	if not Platen.heeft(atlas, naam):
		fout("%s: geen plaat '%s'" % [atlas, naam])
		return Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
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

func test_in_de_tas() -> void:
	var beelden := {}
	for d: String in TAS:
		var img := _plaat("spul", "tas/" + d)
		beelden[d] = img
		gelijk(img.get_size(), Vector2i(28, 28), d + ": de maat van een vakje")
		var vlak := img.get_used_rect()
		waar(maxi(vlak.size.x, vlak.size.y) >= 24 and vlak.size.x >= 22 and vlak.size.y >= 19, "%s vult zijn vakje: %s" % [d, vlak.size])
		var rand := 0                                        # wat aan de lucht grenst is donkerder dan het papier van de tas, anders valt het weg
		var licht := 0
		for y in 28: for x in 28:
			if img.get_pixel(x, y).a < 0.5: continue
			if [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN].any(func(s: Vector2i) -> bool: return not Rect2i(0, 0, 28, 28).has_point(Vector2i(x, y) + s) or img.get_pixelv(Vector2i(x, y) + s).a < 0.5):
				rand += 1
				if img.get_pixel(x, y).get_luminance() > 0.75: licht += 1
		waar(licht < rand * 0.12, "%s heeft een rand (%d van %d te licht)" % [d, licht, rand])
	for a: String in TAS: for b: String in TAS: if a < b:
		var v := _anders(beelden[a], beelden[b])
		waar(v > (0.06 if a == "ketel" and b == "ketel_vol" else 0.4), "%s en %s zijn te onderscheiden (%.2f)" % [a, b, v])
	var blauw := 0                                           # in de volle ketel zie je water
	for y in 28: for x in 28:
		var k: Color = beelden["ketel_vol"].get_pixel(x, y)
		if k.a > 0.5 and k.b > k.r + 0.1: blauw += 1
	waar(blauw > 45, "water in de volle ketel: %d punten" % blauw)

## Leg het woord uit het lettertype van de borden over het briefje: de lijnen lopen er overal binnen, en geen letter blijft leeg.
func test_het_briefje_is_echt_dat_woord() -> void:
	var img := _plaat("spul", "briefje")
	var inkt := {}
	for y in img.get_height(): for x in img.get_width():
		var k := img.get_pixel(x, y)
		if k.a > 0.5 and k.b > k.r + 0.05 and k.b > k.g + 0.05: inkt[Vector2i(x, y)] = true
	var om := Rect2i(inkt.keys()[0], Vector2i.ONE)
	for p: Vector2i in inkt: om = om.merge(Rect2i(p, Vector2i.ONE))
	var s := Schrift.new(WOORD, [{"van": 0, "tot": 1}, {"van": 2, "tot": 3}, {"van": 4, "tot": 4}])
	const MAAT := 200
	var kader := Schrift._om(s.letters[0]["romp"]).merge(Schrift._om(s.letters[1]["romp"])).merge(Schrift._om(s.letters[2]["romp"]))
	var raak := 0
	for i in 3: waar(not s.letters[i]["romp"].is_empty(), "vorm %d" % i)
	var per := [0, 0, 0]
	for p: Vector2i in inkt:
		var u := (kader.position + (Vector2(p - om.position) + Vector2(0.5, 0.5)) / Vector2(om.size) * kader.size) * MAAT
		for i in 3:
			if s.strepen(i, MAAT).any(func(r: Rect2i) -> bool: return Rect2(r).grow(5.0).has_point(u)):
				raak += 1
				per[i] += 1
				break
	waar(raak > inkt.size() * 0.9, "%d van de %d punten inkt liggen op het woord" % [raak, inkt.size()])
	for i in 3: waar(per[i] > 25, "vorm %d staat er (%d punten)" % [i, per[i]])
	for n in 4: waar(Platen.heeft("spul", "papiertje#%d" % n), "zo dwarrelt het: %d" % n)
	waar(Platen.heeft("spul", "theeblad"), "het theeblad")

func test_gezichten_van_licht() -> void:
	var beelden := {}
	for n: String in ["deur", "slagtand", "vlam", "rana", "baba"]:
		var img := _plaat("licht", n)
		beelden[n] = img
		gelijk(img.get_size(), Vector2i(90, 90), n)
		var fel := 0
		for y in 90: for x in 90: if img.get_pixel(x, y).a == 1.0 and img.get_pixel(x, y).get_luminance() > 0.9: fel += 1
		waar(fel > 300 and fel < 3000, "%s: lijnen van licht, en de rest doorzichtig (%d)" % [n, fel])
	waar(_anders(beelden["rana"], beelden["baba"]) > 0.25, "Rana en Baba zijn te onderscheiden")
	var woorden: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://kern/woorden.json"))["woorden"]
	for id: String in woorden: if woorden[id].has("plaatje"): waar(Platen.heeft("licht", woorden[id]["plaatje"]) or load("res://tests/nep/komt_nog.gd").mag_missen(woorden[id]["plaatje"]), "het plaatje bij " + id)

## In het donker staat het zeil in het licht van de lantaarn: een letter erop is te lezen, ook als hij nog slaapt. De romp is donker, zoals alles in de nacht.
func test_bootjes_in_de_nacht_en_in_de_verte() -> void:
	var kade: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/kade/kade.json"))["boot"]
	var ver: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://beeld/bootjes.json"))["ver"]
	for q: Array in [["nacht", kade], ["ver", ver], ["nacht_ver", ver]]:
		var g: Dictionary = q[1]
		for k in 4:
			var p := Platen.plaat("bootjes", "boot/%s#%d" % [q[0], k])
			var img := _plaat("bootjes", "boot/%s#%d" % [q[0], k])
			var m := Vector2(g["zeil"][0], g["zeil"][1] + g["deint"][k]) - p.schuif
			var half := Vector2(g["zeil_breed"] - 4, g["zeil_hoog"] - 2) * 0.5
			for x in range(ceili(m.x - half.x), floori(m.x + half.x)): for y in range(ceili(m.y - half.y), floori(m.y + half.y)):
				var c := img.get_pixel(x, y)
				if c.a < 1.0 or c.get_luminance() < 0.8: fout("%s#%d: het zeil is op (%d, %d) niet licht en leeg" % [q[0], k, x, y])
			if q[0] != "ver":
				var romp := img.get_pixel(int(-p.schuif.x) - 8, int(-p.schuif.y) - (5 if q[0] == "nacht" else 1))
				waar(romp.a == 1.0 and romp.get_luminance() < 0.35, "%s: de romp is donker (%.2f)" % [q[0], romp.get_luminance()])
			var b := Bootje.maak("noen", g)
			b.lading = q[0]
			b.doek = false
			waar(b.vlak().size == p.maat(), "%s: een gewoon Bootje kan ermee varen" % q[0])
			b.free()
	for k in 4: waar(Platen.heeft("bootjes", "boot/krab#%d" % k), "de krab in de lege kist")

## Elke letter ligt helemaal op het licht van zijn zeil, met zijn lichtje. En Noen is een nest: tussen zijn twee armen zie je het zeil. Hij was eerst zo klein dat zijn kom dichtliep.
func test_de_letters_op_de_zeilen() -> void:
	var g: Dictionary = Platen.punten("kade")["boot"]
	for l: String in ["baa", "alif", "noen", "raa"]: for lading: String in ["leeg", "nacht"]:
		var b := Bootje.maak(l, g)
		var im := Bootje._letter(l, true, b._ruimte()).get_image()
		b.free()
		for k in 4:
			var q := Platen.plaat("bootjes", "boot/%s#%d" % [lading, k])
			var zeil := _plaat("bootjes", "boot/%s#%d" % [lading, k])
			var hoek := (Vector2(g["zeil"][0], g["zeil"][1] + g["deint"][k]) - Vector2(im.get_size()) * 0.5).round() - q.schuif
			var ernaast := 0
			for y in im.get_height(): for x in im.get_width(): if im.get_pixel(x, y).a > 0.0:
				var c := zeil.get_pixelv(Vector2i(hoek) + Vector2i(x, y))
				ernaast += int(c.a < 1.0 or c.get_luminance() < 0.8)
			gelijk(ernaast, 0, "%s op zeil %s#%d" % [l, lading, k])
		if l != "noen": continue
		var open := 0                                        # rijen waar je van de ene arm naar de andere kijkt
		for y in im.get_height():
			var rij := range(im.get_width()).filter(func(x: int) -> bool: return im.get_pixel(x, y).a > 0.0)
			for i in range(1, rij.size()): if rij[i] - rij[i - 1] > 3: open += 1
		waar(open >= 5, "de kom van Noen staat open: %d rijen" % open)
