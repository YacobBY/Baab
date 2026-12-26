# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De leeuw in de boekdeur (plekken/grotetrap/leeuwkomt.gd): twee ogen achter het luikje die ergens naar kijken, knikken en weer weggaan, en dan in de open deur heel laag, hoger en
## hoger, tot er een leeuw staat. In de rust-stand, en een keer in echte tijd.
const Leeuwkomt := preload("res://plekken/grotetrap/leeuwkomt.gd")

var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/grotetrap/grotetrap.json"))

func _regie() -> Regie:
	var h := await hoofd()
	Staat.begin_van(10)
	var r := Regie.new()
	h.regie = r
	h.add_child(r)
	r.nummer = 10
	await r.begin("grotetrap", {"staplek": "speler"}, func() -> void: pass)
	return r

func _eind(r: Regie) -> void:
	r.stop()
	ruim_op()

func test_achter_het_luikje() -> void:
	var r := await _regie()
	r.zet("baba", "grotetrap/baba")
	await Leeuwkomt.kijkt(r, "baba")
	var d: Node2D = r.wereld.dier("leeuw")
	gelijk([d.plaat, d.houding, d.kant()], ["leeuw@ogen", "kijk", 0], "hij kijkt naar Baba, die rechts staat")
	waar(d.voet().distance_to(Vector2(j["luikje"]["midden"][0], j["luikje"]["midden"][1])) <= 1.0, "zijn ogen zitten midden in het luikje: %s" % d.voet())
	gelijk(r.praten.begin("leeuw", "leeuw_zo_stil"), "leeuw@ogen", "naast de ballon staat het luikje")
	r.praten.mond(true)
	gelijk(d.houding, "kijk_praat", "zijn oogleden gaan mee als hij praat")
	r.praten.mond(false)
	await Leeuwkomt.kijkt(r, "speler")
	gelijk([r.wereld.dier("leeuw") == d, d.houding], [true, "laag"], "dan zakken ze tot bij jou")
	await Leeuwkomt.knikt(r)
	gelijk(d.offset_lucht, Vector2.ZERO, "en staan na een knik weer waar ze stonden")
	await Leeuwkomt.dicht(r)
	gelijk(r.wereld.dier("leeuw"), null, "het luikje kan dicht")
	_eind(r)

func test_in_de_open_deur() -> void:
	var r := await _regie()
	await Leeuwkomt.ogen(r)
	var laag: float = r.wereld.dier("leeuw").voet().y
	waar(absf(laag - float(j["deur"]["ogen"][0][1])) <= 2.0, "heel laag gaan ze open: %s" % laag)
	await Leeuwkomt.leeuw(r)
	var d: Node2D = r.wereld.dier("leeuw")
	gelijk([d.plaat, d.houding, d.modulate.a], ["leeuw@deur", "", 1.0], "er staat een leeuw in de deur")
	waar(d.voet().distance_to(Vector2(j["deur"]["leeuw"][0], j["deur"]["leeuw"][1])) <= 2.0, "op de drempel: %s" % d.voet())
	gelijk(r.praten.begin("leeuw", "leeuw_kom_maar_binnen"), "leeuw", "en nu weet je wie er praat")
	r.houding("leeuw", "sst")
	r.praten.mond(true)
	gelijk(d.houding, "sst_praat", "sst, met zijn poot voor zijn lippen")
	r.praten.mond(false)
	gelijk(r.reis.dieren["leeuw"]["plaat"], "leeuw@deur", "komt het kind terug, dan staat hij er nog")
	_eind(r)

## In echte tijd: zijn ogen gaan alleen omhoog, en blijven op hun plaats als de leeuw eromheen komt. Daarna ligt er niets meer achter hem.
func test_in_echte_tijd() -> void:
	var r := await _regie()
	Hoofd.rust = false
	Engine.time_scale = 6.0
	r.zet("leeuw", "grotetrap/ogen_laag", {"plaat": "leeuw@ogen"})
	var hoogte := []
	var licht := []
	var waar_ogen := [Vector2.INF]
	var kijk := func() -> void:
		var d: Node2D = r.wereld.dier("leeuw")
		if d == null: return
		if d.plaat == "leeuw@ogen":
			hoogte.append(d.voet().y)
			waar_ogen[0] = d.voet()
		else: licht.append(d.modulate.a)
	boom().process_frame.connect(kijk)
	await Leeuwkomt.leeuw(r)
	boom().process_frame.disconnect(kijk)
	Engine.time_scale = 1.0
	Hoofd.rust = true
	waar(hoogte.size() > 4 and range(1, hoogte.size()).all(func(i: int) -> bool: return hoogte[i] <= hoogte[i - 1]), "ze gaan alleen maar omhoog: %s" % [hoogte])
	gelijk(waar_ogen[0], r.wereld.dier("leeuw").voet() + Platen.anker("dieren", "leeuw@deur/donker", "ogen", 0), "tot op het beeldpunt waar de leeuw zijn ogen heeft")
	waar(licht.size() > 1 and licht[0] < 0.3 and licht[-1] > 0.9, "en hij komt langzaam uit het donker: %s" % [licht])
	gelijk(r.wereld.toneel().get_children().filter(func(n: Node) -> bool: return n is Kijkgat.Stuk and not n.is_queued_for_deletion()).size(), 0, "zijn omtrek is weer weg")
	_eind(r)

## Gaat het kind weg terwijl hij omhoogkomt, dan houdt het gewoon op.
func test_midden_erin_weg() -> void:
	var r := await _regie()
	Hoofd.rust = false
	r.zet("leeuw", "grotetrap/ogen_laag", {"plaat": "leeuw@ogen"})
	var klaar := [false]
	var loop := func() -> void:
		await Leeuwkomt.leeuw(r)
		klaar[0] = true
	loop.call()
	await beelden(3)
	r.stop()
	await beelden(4)
	Hoofd.rust = true
	waar(klaar[0], "het blijft niet hangen")
	ruim_op()
