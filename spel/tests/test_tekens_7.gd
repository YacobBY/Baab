# SPDX-License-Identifier: GPL-3.0-or-later
extends Toneelproef
## De letters van verhaal 7 in het tekenvlak: in elke hulp geschreven, de dikke Taa die op zijn stok wacht, Saad die blijft staan tot zijn lichtje er is, en het lichtje dat er niet hoort en weer opzweeft.
## Het oordeel zelf staat in test_schrijver_7.gd, en de borden in test_tekens_7_bord.gd.

const NIEUW := ["saad_los", "saad_begin", "taa_dik_los", "taa_dik_midden", "taa_dik_eind", "dhaa_dik_los", "dhaa_dik_midden", "daad_los", "daad_begin", "jaa_kaal_eind", "jaa_kaal_los"]
const KENT := ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien", "sjien", "thaa", "zaaj", "haa", "chaa", "djiem", "dhaal", "faa", "haa_dik", "qaaf", "ajn", "ghajn"]

func _vlak(erbij: Array = ["saad", "taa_dik", "dhaa_dik", "daad"], maat := Vector2(344, 352)) -> TekenVlak:
	var v := TekenVlak.new()
	v.size = maat
	v.kent = PackedStringArray(KENT + erbij)
	_vp.add_child(v)
	return v
func _na(v: TekenVlak, s: float) -> void: for i in int(s * 20.0): v._process(0.05)
func _haal(v: TekenVlak, l: PackedVector2Array) -> void:
	_pen_neer(v, l[0])
	for p in l: _pen_naar(v, p)
	_pen_op(v)
func _tik(v: TekenVlak, p: Vector2) -> void:
	_pen_neer(v, p)
	_pen_op(v)
func _streek(v: TekenVlak, nr: int) -> PackedVector2Array: return v._op_vlak() * Schrijver.romp(v.teken)[nr]
func _hoort(v: TekenVlak) -> Array:
	var zei := []
	v.nog.connect(func(wat: String, n: int) -> void: zei.append("nog %s %d" % [wat, n]))
	v.romp_af.connect(func() -> void: zei.append("stok?" if v.zonder_stok() else "romp"))
	v.andere.connect(func(soort: String, wie: String) -> void: zei.append(soort + " " + wie))
	v.klaar.connect(func(u: Dictionary) -> void: zei.append("klaar %s %s" % [u["letter"], u["keer"]]))
	return zei

func test_elke_nieuwe_letter_in_het_vlak() -> void:
	await hoofd()
	for t: String in NIEUW: for hulp: String in ["gleuf", "pijlen", "hoofd"]:
		var v := _vlak()
		v.vraag(Schrijver.letter(t), Schrijver.vorm(t), hulp)
		waar(Rect2(Vector2.ZERO, v.size).encloses(v._kader().grow(v._dik)), t + " past in het vlak")
		waar(v._punt.size() <= 256, "%s: %d punten, en de gleuf kan er 256 aan" % [t, v._punt.size()])
		var zei := _hoort(v)
		for nr in Schrijver.romp(t).size():
			_haal(v, _streek(v, nr))
			_na(v, 0.3)
		_na(v, 0.6)
		for g in v._gaten.duplicate(): _tik(v, g)
		_na(v, 4.0)
		gelijk(zei.back() if not zei.is_empty() else "", "klaar %s 1" % Schrijver.letter(t), "%s, %s: %s" % [t, hulp, zei])
		v.free()
	ruim_op()

# ------------------------------------------------------------------ de stok

## Staat de trommel er, dan vraagt het vlak naar de stok, en wacht het zo lang als het duurt. In de gleuf ligt de stok er al; met de pijlen of uit het hoofd gloeit hij.
func test_het_vlak_wacht_op_de_stok() -> void:
	await hoofd()
	for t: String in ["taa_dik_los", "taa_dik_midden", "taa_dik_eind", "dhaa_dik_los"]: for hulp: String in ["gleuf", "pijlen", "hoofd"]:
		var v := _vlak()
		v.vraag(Schrijver.letter(t), Schrijver.vorm(t), hulp)
		var zei := _hoort(v)
		_haal(v, _streek(v, 0))
		_na(v, 30.0)
		gelijk([zei, v.zonder_stok(), v.romp_staat()], [["stok?"], true, true], "%s, %s: hij wacht" % [t, hulp])
		if hulp != "gleuf": waar(v._mist.size() == 1 and Schrijver.kader(v._mist).get_center().distance_to(Schrijver.kader([_streek(v, 1)]).get_center()) < 12.0, "%s, %s: de stok gloeit" % [t, hulp])
		_haal(v, _streek(v, 1))
		_na(v, 1.2)
		waar(not v.zonder_stok(), t + ": de stok staat er")
		for g in v._gaten.duplicate(): _tik(v, g)
		_na(v, 4.0)
		gelijk(zei, (["stok?", "romp"] if t.begins_with("dhaa") else ["stok?"]) + ["klaar %s 1" % Schrijver.letter(t)], "%s, %s" % [t, hulp])
		v.free()
	ruim_op()

## "Schrijft eerst de stok, en dan de trommel: dat is ook goed." Ook in de gleuf, en ook met een poos ertussen.
func test_eerst_de_stok() -> void:
	await hoofd()
	for t: String in ["taa_dik_los", "taa_dik_midden", "taa_dik_eind", "dhaa_dik_los"]: for hulp: String in ["gleuf", "pijlen", "hoofd"]: for rust: float in [0.3, 6.0]:
		var v := _vlak()
		v.vraag(Schrijver.letter(t), Schrijver.vorm(t), hulp)
		var zei := _hoort(v)
		_haal(v, _streek(v, 1))
		if hulp == "gleuf": gelijk([v._open(1).x, v._raak.slice(0, v._streek.find(1)).has(1)], [-1, false], t + ": de stok is vol, en de trommel nog leeg")
		_na(v, rust)
		_haal(v, _streek(v, 0))
		_na(v, 1.2)
		for g in v._gaten.duplicate(): _tik(v, g)
		_na(v, 4.0)
		gelijk(zei.back() if not zei.is_empty() else "", "klaar %s 1" % Schrijver.letter(t), "%s, %s, na %.1f: %s" % [t, hulp, rust, zei])
		v.free()
	var v := _vlak()                                          # halverwege de stok los: dan is de rest van de stok aan de beurt, en daarna de trommel
	v.vraag("taa_dik", "los", "gleuf")
	var zei := _hoort(v)
	var stok := _streek(v, 1)
	_haal(v, stok.slice(0, stok.size() / 2))
	_haal(v, stok.slice(stok.size() / 2 - 1))
	gelijk(v._open(1).x, -1, "in twee keer vol")
	_haal(v, _streek(v, 0))
	_na(v, 3.0)
	gelijk(zei, ["klaar taa_dik 1"], "en dan de trommel")
	v.free()
	ruim_op()

## Schreef het kind de trommel boven in het vlak, dan past er geen hele stok meer op. Er gloeit dan een korte, en die is ook goed.
func test_een_trommel_bovenin() -> void:
	await hoofd()
	var v := _vlak()
	v.vraag("taa_dik", "los", "hoofd")
	var zei := _hoort(v)
	var hoog := Transform2D(0.0, Vector2(0, 60.0 - Schrijver.kader([_streek(v, 0)]).position.y))
	_haal(v, hoog * _streek(v, 0))
	_na(v, 6.0)
	waar(v._mist.size() == 1 and Rect2(Vector2.ZERO, v.size).encloses(Schrijver.kader(v._mist)), "de stok die gloeit past in het vlak")
	_haal(v, v._mist[0])
	_na(v, 4.0)
	gelijk(zei, ["stok?", "klaar taa_dik 1"], "een korte stok is een stok")
	v.free()
	ruim_op()

# ------------------------------------------------------------------ een oude letter wordt een nieuwe

func test_saad_blijft_staan_tot_zijn_lichtje_er_is() -> void:
	await hoofd()
	for q: Array in [["daad", "saad", ["los", "begin"]], ["dhaa_dik", "taa_dik", ["los", "midden"]]]: for hulp: String in ["gleuf", "pijlen", "hoofd"]: for vorm: String in q[2]:
		var v := _vlak()
		v.vraag(q[0], vorm, hulp)
		var zei := _hoort(v)
		for nr in Schrijver.romp(v.teken).size(): _haal(v, _streek(v, nr))
		_na(v, 30.0)
		gelijk([zei, v._romp], [(["stok?"] if hulp == "gleuf" and q[0] == "dhaa_dik" else []) + ["romp", "nog %s 1" % q[1]], true], "%s, %s: hij blijft staan" % [v.teken, hulp])
		_tik(v, v._gaten[0])
		_na(v, 3.0)
		gelijk(zei.back(), "klaar %s 1" % q[0], "%s, %s" % [q[0], hulp])
		v.free()
	gelijk([Schrijver.wat_nog("saad", 1), Schrijver.wat_nog("taa_dik", 1)], [["hoi_saad_nog_een_lichtje"], ["hoi_taa_dik_nog_een_lichtje"]], "wat Stip dan zegt")
	ruim_op()

## Zet het kind een lichtje op Saad, dan is dat Daad: die kijkt om de hoek, het lichtje zweeft weer op, en Saad blijft staan. Bij de dikke Taa net zo, met Zaa.
func test_een_lichtje_dat_er_niet_hoort_zweeft_weer_op() -> void:
	await hoofd()
	for q: Array in [["saad", "begin", "daad"], ["saad", "los", "daad"], ["taa_dik", "los", "dhaa_dik"]]: for hulp: String in ["pijlen", "hoofd"]: for kent: bool in [false, true]:
		var v := _vlak([q[0]] + ([q[2]] if kent else []))
		v.vraag(q[0], q[1], hulp)
		var zei := _hoort(v)
		for nr in Schrijver.romp(v.teken).size(): _haal(v, _streek(v, nr))
		_na(v, 0.8)
		var waar_ := v._op_vlak() * Schrijver.puntjes("%s_%s" % [q[2], q[1]])
		_tik(v, waar_[0])
		_na(v, 1.6)
		gelijk([zei, v._romp, v._lichtjes.size()], [[("bekend " if kent else "later ") + q[2]], true, 0], "%s, %s: hij blijft staan, en het lichtje is weg" % [v.teken, hulp])
		_na(v, TekenVlak.BLIJFT_S + 1.0)
		gelijk(zei.back(), "klaar %s 1" % q[0], "%s, %s: en dan is hij af" % [q[0], hulp])
		v.free()
	var v := _vlak(["saad"])                                  # blijft het kind lichtjes zetten, dan is hij na drie keer gewoon af
	v.vraag("saad", "los", "hoofd")
	var zei := _hoort(v)
	_haal(v, _streek(v, 0))
	for i in 3:
		_na(v, 0.8)
		_tik(v, (v._op_vlak() * Schrijver.puntjes("daad_los"))[0])
		_na(v, 1.6)
	_na(v, 1.0)
	gelijk(zei, ["later daad", "later daad", "later daad", "klaar saad 1"], "nooit vastzitten")
	v.free()
	ruim_op()

## Jaa zonder lichtjes: zet het kind ze eronder, dan slapen ze, en huppen ze er weer af. Niemand komt kijken.
func test_zijn_lichtjes_slapen() -> void:
	await hoofd()
	for hulp: String in ["pijlen", "hoofd"]: for vorm: String in ["eind", "los"]: for hoeveel in [1, 2]:
		var v := _vlak()
		v.vraag("jaa_kaal", vorm, hulp)
		var zei := _hoort(v)
		_haal(v, _streek(v, 0))
		_na(v, 0.8)
		for p in (v._op_vlak() * Schrijver.puntjes("jaa_" + vorm)).slice(0, hoeveel): _tik(v, p)
		_na(v, 1.6)
		gelijk([zei, v._romp, v._lichtjes.size()], [["nog slapen %d" % hoeveel], true, 0], "%s, %s: ze huppen er weer af" % [vorm, hulp])
		_na(v, TekenVlak.BLIJFT_S + 1.0)
		gelijk(zei.back(), "klaar jaa_kaal 1", "%s, %s" % [vorm, hulp])
		v.free()
	gelijk(Schrijver.wat_nog("slapen", 2), ["die_slapen_laat_ze_maar"], "wat Stip dan zegt")
	var v := _vlak()                                          # en Jaa zelf wacht gewoon op zijn lichtjes, ook als het kind de andere al kent
	Staat.gegevens["tekens"] = ["jaa_kaal"]
	v.vraag("jaa", "eind", "hoofd")
	var zei := _hoort(v)
	_haal(v, _streek(v, 0))
	_na(v, 20.0)
	gelijk(zei, ["romp"], "Jaa wacht")
	for g in v._gaten.duplicate(): _tik(v, g)
	_na(v, 3.0)
	gelijk(zei.back(), "klaar jaa 1", "met zijn lichtjes is het Jaa")
	v.free()
	ruim_op()

## In de lucht mogen ze alle vier (hoofdstukje 35): wie het kind schrijft, die is het. Alleen wie bij Zaa of Daad het lichtje vergeet krijgt niet meteen de oude: dan blijft die staan, en wacht het
## vlak op het lichtje ("zo wordt een oude letter een nieuwe").
func test_in_de_lucht() -> void:
	await hoofd()
	for gevraagd: String in ["saad", "taa_dik", "dhaa_dik", "daad"]: for b: String in ["saad", "taa_dik", "dhaa_dik", "daad"]:
		var v := _vlak()
		v.vraag(gevraagd, "los", "hoofd")
		v.ook = ["saad_los", "taa_dik_los", "dhaa_dik_los", "daad_los"].filter(func(t: String) -> bool: return t != gevraagd + "_los")
		var zei := _hoort(v)
		var k := Schrijver.kader(Schrijver.romp(b + "_los") + [Schrijver.puntjes(b + "_los")])
		var keer := minf(v._schaal, minf(314.0 / k.size.x, 322.0 / k.size.y))
		var zet := Transform2D(0.0, Vector2.ONE * keer, 0.0, v.size * 0.5 - k.get_center() * keer)
		for l in Schrijver.romp(b + "_los"):
			_haal(v, zet * l)
			_na(v, 0.4)
		for p in Schrijver.puntjes(b + "_los"): _tik(v, zet * p)
		_na(v, 9.0)
		if [gevraagd, b] in [["dhaa_dik", "taa_dik"], ["daad", "saad"]]:
			gelijk([zei, v._romp], [["romp"], true], "gevraagd %s, geschreven %s: hij blijft staan" % [gevraagd, b])
			_tik(v, zet * Schrijver.puntjes(gevraagd + "_los")[0])
			_na(v, 3.0)
			gelijk(zei.back(), "klaar %s 1" % gevraagd, "en met zijn lichtje is het " + gevraagd)
		else: gelijk(zei.back() if not zei.is_empty() else "", "klaar %s 1" % b, "gevraagd %s, geschreven %s: %s" % [gevraagd, b, zei])
		v.free()
	ruim_op()
