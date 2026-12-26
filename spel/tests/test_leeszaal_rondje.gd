# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
## Het rondje door de leeszaal (nep/leeszaalrondje.gd) van begin tot eind in het echte spel, met een kind dat tikt en schrijft: loopt er niets vast, en staat alles er daarna zoals het hoort?

func test_rondje() -> void:
	var h := await hoofd()
	var r := Regie.new()
	h.regie = r
	h.add_child(r)
	r.nummer = 12
	Staat.begin_van(12)
	var stuk: RefCounted = load("res://tests/nep/leeszaalrondje.gd").new()
	var klaar := [false]
	(func() -> void:
		await stuk.speel(r)
		klaar[0] = true).call()
	var stil := 0
	var vorig := ""
	while not klaar[0] and stil < 1200:
		await beelden()
		var s := r.stand()
		if s["stap"] != vorig:
			vorig = s["stap"]
			stil = 0
		stil += 1
		match s["wacht"]["soort"]:
			"tik": r.wereld.getikt.emit(s["wacht"]["wat"])
			"schrijf": if r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
	waar(klaar[0], "het rondje is uit, en blijft niet hangen bij %s (%s)" % [vorig, r.stand()["wacht"]])
	for t: String in ["boek", "laars", "toeter", "trommel", "nacht", "dag", "nabil", "klein", "ladder"]: waar(r.is_af(t), t + " is af")
	var staat := func(id: String) -> String: return r.wereld.ding(id)["naam"]
	gelijk([staat.call("boek"), staat.call("gordijn"), staat.call("nachtbord"), staat.call("deur"), staat.call("boeken")], ["boek#leeg", "gordijn#open", "nachtbord#dag", "deur#open", "boeken#om"], "zo staat het erbij")
	gelijk(Zaallicht.zet(r.wereld, "middag").stand, "middag", "het is middag")
	waar(r.wereld.dier("nabil") == null and r.wereld.dier("rana") == null, "Nabil en Rana zijn weer weg")
	gelijk(r.wereld.dier("leeuw").houding, "schrijft", "de leeuw schrijft")
	ruim_op()
