# SPDX-License-Identifier: GPL-3.0-or-later
extends Tuinproef
## Een gat dat de rest meebrengt (r.kies_letter, kern/regie/wijzerwerk.gd): de wijzer in de nacht van verhaal 3. Miem maakt er jamien van, en Sien jasaar.

const HOE := {"ook": {"sien": "jasaar"}, "zinnen": ["kies_een_trap"], "anders": "bord_wacht_op_miem_of_sien"}

func _bij_de_wijzer(maat := Vector2i(360, 640)) -> Regie:
	var r := await _tuin(maat, 15)
	Staat.gegevens["thuis"] = Staat.BEGIN[15]["thuis"].duplicate()
	r.paneel.leg()
	return r

func _schrijft(tekens: Array) -> Callable:
	var nr := [0]
	return func(_r: Regie, v: TekenVlak) -> bool:
		if not _mag(v) or not v._lijnen.is_empty() or Hoofd.nu.regie._spreekt != "" or nr[0] >= tekens.size(): return true
		_streek(v, tekens[nr[0]])
		nr[0] += 1
		return true

func test_twee_kanten_op() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640), Vector2i(390, 844)]:
		for q: Array in [["miem_midden", "miem", "jamien"], ["miem_los", "miem", "jamien"], ["sien_midden", "sien", "jasaar"], ["sien_los", "sien", "jasaar"]]:
			var r := await _bij_de_wijzer(maat)
			var af: Variant = await _kind(r, r.kies_letter.bind("jamien", 1, HOE), _schrijft([q[0]]))
			gelijk([af, r.bord.woord, r.bord.stand()["standen"], r.vlak], [q[1], q[2], ["goud", "goud", "goud", "goud"], null], "%s op %s" % [q[0], maat])
			waar(Staat.gegevens["geschreven"].has(q[1]) and r._deed.has(q[2]), "%s telt, en een stil kind hoeft er straks niets meer voor te schrijven" % q[1])
			waar("kies_een_trap" in _gezegd, "%s" % [_gezegd])
			await _weg()

## Nergens staat er even Jaa met alleen Sien erachter, niet onder de hand en niet op het kleine bord. En voor het kind iets schreef staat er alleen de Jaa.
func test_er_staat_nooit_een_half_woord() -> void:
	for q: String in ["sien_midden", "miem_midden"]:
		var r := await _bij_de_wijzer()
		var gezien := {}
		var kijk := func() -> void:
			for b: Bord in [r.bord, r.vlak.bord if r.vlak != null and is_instance_valid(r.vlak) else null]: if b != null and is_instance_valid(b): gezien[" ".join(b.stand()["standen"])] = true
		var schrijf := _schrijft([q])
		r.get_tree().process_frame.connect(kijk)             # elk beeld: ook als de letter er net staat en het vlak nog open is
		await _kind(r, r.kies_letter.bind("jamien", 1, HOE), func(r_: Regie, v: TekenVlak) -> bool:
			kijk.call()
			return schrijf.call(r_, v))
		r.get_tree().process_frame.disconnect(kijk)
		kijk.call()
		for s: String in gezien:
			var ls := s.split(" ")
			waar(ls[0] == "goud" and (ls[1] == "weg" or not "weg" in ls), "%s: er staat even maar een deel: %s" % [q, s])
			waar(ls[2] != "dof" and ls[3] != "dof", "%s: wat er straks komt slaapt er niet al: %s" % [q, s])
		waar(gezien.has("goud weg weg weg") and gezien.has("goud goud goud goud"), "%s: eerst alleen de Jaa, en dan het hele woord: %s" % [q, gezien.keys()])
		await _weg()

## Elke andere letter komt alleen kijken: er zijn er tien. En dan mag het kind het nog eens proberen.
func test_een_andere_letter_komt_kijken() -> void:
	var r := await _bij_de_wijzer()
	var af: Variant = await _kind(r, r.kies_letter.bind("jamien", 1, HOE), _schrijft(["daal_los", "miem_midden"]))
	gelijk([af, r.bord.woord], ["miem", "jamien"], "daarna gaat het gewoon verder")
	waar("bord_wacht_op_miem_of_sien" in _gezegd, "Stip zegt op wie het bord wacht: %s" % [_gezegd])
	await _weg()

# ------------------------------------------------------------------ een of twee lichtjes

## De dadelkraam (r.kies_puntje met een tandje dat er al staat): een lichtje maakt er Noen van, en dan staat er luipaard. Dat hupt er weer af. Twee lichtjes zijn van Taa: dadels.
func test_een_of_twee_lichtjes() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640)]:
		var r := await _tuin(maat, 13)
		Staat.gegevens["thuis"] = Staat.BEGIN[13]["thuis"].duplicate()
		r.paneel.leg()
		var werd := []
		var zetten := ["noen_begin", "taa_begin"]
		var keer: Variant = await _kind(r, r.kies_puntje.bind("tamr", 0, {"tandje": true, "kaal": [1], "anders": {"noen": "namir"}, "zinnen": ["een_of_twee_lichtjes"],
				"zeg": func(wie: String, nr: int) -> void: werd.append([wie, nr, r.bord.woord])}), func(_r: Regie, v: TekenVlak) -> bool:
			if _mag(v) and v._lichtjes.size() == 1 and zetten.size() == 1: v._stil = TekenVlak.TWEEDE_NA + 0.1      # er komt geen tweede: zo lang wacht het vlak daarop
			if not _mag(v) or not v._lichtjes.is_empty() or Hoofd.nu.regie._spreekt != "" or zetten.is_empty(): return true
			var t: String = zetten.pop_front()
			for p in Schrijver.puntjes(t): _tikje(v, v._op_vlak() * p)
			return true)
		gelijk([keer, werd], [1, [["noen", 1, "namir"]]], "%s: een lichtje, en er staat luipaard" % maat)
		gelijk([r.bord.woord, r.bord.stand()["standen"], r.vlak], ["tamr", ["goud", "goud", "goud"], null], "%s: en met twee staan er dadels, met het rondje op Miem" % maat)
		await _weg()
