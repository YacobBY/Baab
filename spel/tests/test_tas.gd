# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## De tas onderin: hoeveel er ook in zit, alles past en elk speldje is groot genoeg. En iets vliegt erin, of eruit.

const LETTERS: Array[String] = ["baa", "alif", "noen", "raa"]
const SPULLEN: Array[String] = ["thee", "kwast", "ketel_vol", "lucifers", "bananen", "pet"]

func _vol(letters: int, spullen: int) -> void:
	Staat.gegevens["thuis"] = LETTERS.slice(0, letters)
	Staat.gegevens["tas"] = SPULLEN.slice(0, spullen)
	Staat.veranderd.emit()

func test_alles_past() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(360, 779), Vector2i(480, 640), Vector2i(540, 720)]:
		await _begin({"kent_stip": true}, maat)
		await h.ga("wereld", {"plek": "kade", "speler": "konijn", "maatje": Stipje.PLAAT})
		var p := Paneel.new()
		h.scherm.hang_op(p)
		var leg := func() -> void:
			var hoog := maxf(p.nodig(h.size.x), h.size.y - 360.0 * h.size.x / 270.0)
			p.position = Vector2(0.0, h.size.y - hoog)
			p.size = Vector2(h.size.x, hoog)
		p.andere_hoogte.connect(leg)
		leg.call()
		for q: Array in [[0, 0], [2, 3], [3, 2], [3, 3], [2, 4], [3, 4], [4, 1], [4, 2], [4, 4], [4, 5], [4, 6]]:
			_vol(q[0], q[1])
			await beelden(2)
			var wat := "%s, %d letters en %d spullen" % [maat, q[0], q[1]]
			var balk := p.get_global_rect()
			var vakken := {}
			for k: Control in p._rij.get_children(): vakken[str(k.get_meta("wat"))] = k.get_global_rect()
			gelijk(vakken.size(), q[0] + q[1], wat + ": alles is er")
			for naam: String in vakken:
				waar(balk.encloses(vakken[naam]), "%s: %s valt buiten de balk: %s in %s" % [wat, naam, vakken[naam], balk])
				for knop: Control in [p._deur, p._oor, p.hoofd, p._ballon]: waar(not vakken[naam].intersects(knop.get_global_rect().grow(-1.0)), "%s: %s ligt over %s" % [wat, naam, knop.name])
				for ander: String in vakken: if ander > naam:
					var over: Rect2 = vakken[naam].intersection(vakken[ander])
					waar(not over.has_area() or not naam.begins_with("speld/") and not ander.begins_with("speld/") and over.size.x <= 16.5, "%s: %s en %s liggen te veel over elkaar: %s" % [wat, naam, ander, over])
			waar(p._ballon.size.y >= 90.0 and p._ballon.position.y >= 2.0, wat + ": de ballon houdt zijn plaats")
			waar(q[0] + q[1] > 5 or not p._twee, wat + ": tot en met vijf is een rij genoeg")
		await _eind()

## Een vinger op een speldje, ook als de spullen op een rij erboven liggen of over elkaar.
func test_een_vinger_op_elk_ding() -> void:
	await _vanaf("baa")
	if await _tot("paal", "tik") and await _wacht(func() -> bool: return not h.regie.bezig(), "Stip is uitgesproken"):
		var p: Paneel = h.regie.paneel
		_vol(4, 5)
		await beelden(3)
		waar(p._twee, "de spullen hebben een eigen rij")
		var raak: Array[String] = []
		p.getikt.connect(func(wat: String) -> void: raak.append(wat))
		for l: String in LETTERS: _tik_midden(p.vakje("speld/" + l))
		gelijk(raak, LETTERS.map(func(l: String) -> String: return "speldje:" + l), "elk speldje")
		_vaart(1.0)
		await _beeld()
		_tik_midden(p.vakje("tas/ketel_vol"))
		await _s(0.1)
		waar(p.vakje("tas/ketel_vol").groei != 1.0 and p.vakje("tas/kwast").groei == 1.0, "iets uit de tas geeft een hupje, en alleen dat")
	await _eind()

## Het zesde ding maakt een rij erbij: de balk groeit, de plek schuift mee, en het vliegt naar waar het blijft liggen. Gaat het eruit, dan wordt alles weer als eerst.
func test_erin_en_eruit() -> void:
	await _vanaf("baa")
	if await _tot("paal", "tik") and await _wacht(func() -> bool: return not h.regie.bezig(), "Stip is uitgesproken"):
		var r: Regie = h.regie
		var p := r.paneel
		_vol(3, 2)
		await beelden(3)
		var was := p.size.y
		Platen._atlas("res://beeld/spul")["tas/proef"] = Platen.plaat("spul", "tas/verf")
		_vaart(1.0)
		r.krijg("proef", "paal")
		await _beeld()
		var vliegt := func() -> Array: return p.get_children().filter(func(n: Node) -> bool: return n is Sprite2D and not n.is_queued_for_deletion())
		waar(vliegt.call()[0].global_position.distance_to(r.wereld.ding_vlak("paal").get_center()) < 40.0, "het begint bij de paal")
		var laatst := [Vector2.ZERO]
		await _wacht(func() -> bool:
			if not vliegt.call().is_empty(): laatst[0] = vliegt.call()[0].global_position
			return "proef" in Staat.tas, "het zit erin")
		waar(laatst[0].distance_to(p.vakje("tas/proef").get_global_rect().get_center()) < 12.0, "en landt waar het blijft liggen: %s, %s" % [laatst[0], p.vakje("tas/proef").get_global_rect()])
		_vol(4, 2)
		await beelden(3)
		waar(p._twee and p.size.y > was + 40.0, "een rij erbij")
		gelijk(r.wereld._vrij_tot, p.position.y, "de plek schuift mee")
		Staat.tas.append("proef")
		p.leg()
		r.geef("proef", "maatje")
		await _wacht(func() -> bool: return not "proef" in Staat.tas, "het is eruit")
		gelijk(Staat.tas, ["thee", "kwast"], "en de rest is er nog")
		r.geef("proef", "maatje")
		gelijk(Staat.tas, ["thee", "kwast"], "wat er niet in zit kun je niet geven")
		Platen._atlas("res://beeld/spul").erase("tas/proef")
	await _eind()
