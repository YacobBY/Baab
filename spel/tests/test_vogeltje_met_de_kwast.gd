# SPDX-License-Identifier: GPL-3.0-or-later
extends Tuinproef
## Met de kwast blijft staan wat het kind schreef: ook als het het vogeltje in losse stukken neerzet, eerst het haakje en dan het streepje. Anders staat er Alif met alleen een streepje.
## Het a-streepje boven het vogeltje springt vanzelf mee, zoals op elk ander bord: zonder staat er op je eigen bord een Alif die geen "a" zegt.

func _trek(v: TekenVlak, l: Array) -> void:
	var zet := v._op_vlak()
	v._neer(zet * l[0], 0)
	for i in l.size() - 1: for d in 8: v._sleep(zet * (l[i] as Vector2).lerp(l[i + 1], (d + 1) / 8.0))
	v._op()

func test_haakje_en_streepje_los() -> void:
	const HAAK := [Vector2(37, -191), Vector2(26, -204), Vector2(7, -184), Vector2(24, -172), Vector2(41, -180)]
	const STREEP := [Vector2(13, -164), Vector2(-14, -145)]
	var stukjes := range(HAAK.size() - 1).map(func(i: int) -> Array: return [HAAK[i], HAAK[i + 1]])
	for q: Array in [["haakje en streepje", [HAAK, STREEP], 2], ["het haakje in vier haaltjes", stukjes + [STREEP], 5], ["met een tikje ernaast", stukjes + [STREEP, [Vector2(38, -150), Vector2(39, -150)]], 5]]:
		var h := await hoofd()
		var r: Regie = load("res://kern/regie.gd").new()
		h.regie = r
		h.add_child(r)
		r.nummer = 15
		Staat.begin_van(15)
		await r.begin("werkplaats", {"staplek": "bed"})
		r.schrijf_bord("arnab", {"kwast": "blauw", "eigen": "deur", "hulp": "hoofd", "streepje": "hoofd"})
		var af := false
		for i in 900:
			await beelden()
			var v := r.vlak
			if v == null or not is_instance_valid(v) or v._fase != "schrijft" or v._pen or not v._lijnen.is_empty(): continue
			if v._i > 0:
				af = true
				break
			if v.teken == "vogeltje_boven": for l: Array in q[1]: _trek(v, l)
			else: _trek(v, Array(Schrijver.romp(v.teken)[0]))
		waar(af, "%s: het vogeltje is goed" % q[0])
		var staat: Array = r.vlak.bord.schrift().tekens[0]
		gelijk(staat.size(), q[2] + 1, "%s: het haakje en het streepje staan er allebei, en het a-streepje sprong erbij" % q[0])
		var vogel := Schrijver.kader(staat.slice(1))
		waar(vogel.size.y > 30.0, "%s: en samen zijn ze zo hoog als een vogeltje: %s" % [q[0], vogel.size])
		var streep := Schrijver.kader([staat[0]])
		waar(streep.end.y < vogel.position.y + 4.0 and streep.end.y > vogel.position.y - 20.0, "%s: het a-streepje staat er net boven: %s op %s" % [q[0], streep, vogel])
		h.stop_verhaal()
		await beelden(3)
		ruim_op()
