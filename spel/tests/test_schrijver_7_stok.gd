# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De stok van de dikke Taa en van Zaa (docs/VERHAAL-7.md): hij is een tweede streek, en geen lichtje. Mist hij, dan is dat het enige dat mist. En is iets een heel andere letter?

const VORMEN := ["los", "begin", "midden", "eind"]

## Zoveel van de `keer` handen kregen dit oordeel.
func _telt(t: String, lijnen: Array, keer: int, wat: Callable) -> int:
	var n := 0
	for i in keer: n += int(wat.call(Schrijver.oordeel(t, KinderHand.new(i * 7 + 3).hand(lijnen, Schrijver.puntjes(t)))))
	return n

## Een trommel zonder stok: dan gloeit de stok, boven op de trommel, en Stip vraagt ernaar. Ook als het lichtje van Zaa er al op ligt.
func test_een_trommel_zonder_stok() -> void:
	for l: String in ["taa_dik_", "dhaa_dik_"]: for vorm: String in VORMEN:
		var r := Schrijver.romp(l + vorm)
		var n := _telt(l + vorm, [r[0]], 25, func(u: Dictionary) -> bool: return u["soort"] == "stuk" and u.get("krul", false))
		waar(n >= 23, "%s%s: %d van 25" % [l, vorm, n])
		var u := Schrijver.oordeel(l + vorm, [r[0]])
		waar(u["mist"].size() == 1 and u["mist"][0][0].distance_to(r[1][0]) < 12.0 and u["mist"][0][-1].distance_to(r[1][-1]) < 12.0, l + vorm + ": precies daar hoort hij")
	gelijk([Schrijver.vraag_om_lichtjes("taa_dik_los", true), Schrijver.vraag_om_lichtjes("dhaa_dik_los", true), Schrijver.vraag_om_lichtjes("dhaa_dik_los")], [["en_zijn_stok"], ["en_zijn_stok"], ["en_zijn_lichtje"]], "wat Stip vraagt")

## Alleen een stok lijkt op Alif. Is de dikke Taa gevraagd, dan gloeit de trommel. Mag Alif ook, dan is het Alif.
func test_een_stok_zonder_trommel() -> void:
	for vorm: String in VORMEN:
		var r := Schrijver.romp("taa_dik_" + vorm)
		var n := _telt("taa_dik_" + vorm, [r[1]], 25, func(u: Dictionary) -> bool: return u["soort"] == "stuk")
		waar(n >= 19, "%s: %d van 25" % [vorm, n])
		var u := Schrijver.oordeel("taa_dik_" + vorm, [r[1]])
		waar(u["mist"].size() == 1 and u["mist"][0][0].distance_to(r[0][0]) < 15.0 and not u.has("krul"), vorm + ": daar hoort de trommel")
	gelijk(Schrijver.oordeel("taa_dik_los", Schrijver.romp("alif_los"), Transform2D(), ["alif_los"])["teken"], "alif_los", "Alif mag ook")

## Eerst de stok en dan de trommel, een stok die er net boven zweeft, een korte, en een die door de trommel heen gaat: het mag allemaal. Zijn stok telt nooit als lichtje.
func test_de_stok_mag_op_veel_manieren() -> void:
	for l: String in ["taa_dik_", "dhaa_dik_"]: for vorm: String in VORMEN:
		var r := Schrijver.romp(l + vorm)
		var door := PackedVector2Array([r[1][0] + Vector2(0, -6), r[1][-1] + Vector2(3, 26)])
		for q: Array in [["eerst de stok", [r[1], r[0]]], ["er net boven", [r[0], Transform2D(0.0, Vector2(0, -14)) * r[1]]], ["een korte", [r[0], Schrijver.verdeel(r[1], 40).slice(16)]], ["erdoorheen", [r[0], Schrijver.verdeel(door, 30)]]]:
			var n := _telt(l + vorm, q[1], 15, func(u: Dictionary) -> bool: return u["soort"] == "goed")
			waar(n >= 12, "%s%s, %s: %d van 15" % [l, vorm, q[0], n])

## Een heel andere letter, in dezelfde vorm: hoogstens een op de honderd.
func test_een_heel_andere_letter() -> void:
	var fout_ := ""
	var van := 0
	var alle: Array = Schrijver.tekens().filter(func(t: String) -> bool: return Schrijver.vorm(t) in VORMEN)
	for t: String in alle: for b: String in alle:
		var n := int(Schrijver.letter(t) in ["saad", "taa_dik", "dhaa_dik", "daad", "jaa_kaal"]) + int(Schrijver.letter(b) in ["saad", "taa_dik", "jaa_kaal"])
		if n == 0 or Schrijver.letter(t) == Schrijver.letter(b) or Schrijver.familie(t) == Schrijver.familie(b) or Schrijver.vorm(t) != Schrijver.vorm(b): continue
		for i in 2:
			van += 1
			if Schrijver.oordeel(t, KinderHand.new(i * 13 + 7).teken(b))["soort"] == "goed": fout_ += " %s als %s" % [b, t]
	print("      een heel andere letter: %d van %d goedgekeurd:%s" % [fout_.count(" als "), van, fout_])
	waar(fout_.count(" als ") * 100 <= van, "hoogstens een op de honderd: %d van %d:%s" % [fout_.count(" als "), van, fout_])
	for t: String in ["saad_los", "saad_begin", "taa_dik_los", "taa_dik_eind", "daad_los", "jaa_kaal_eind"]: for i in 20: waar(Schrijver.oordeel(t, KinderHand.new(i).krabbel())["soort"] != "goed", "gekrabbel is geen " + t)
