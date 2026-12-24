# SPDX-License-Identifier: GPL-3.0-or-later
extends H5proef
## Stip vraagt om Baa, maar het kind schrijft liever eerst iets anders in de lucht. Dat is ook goed: die letter komt thuis, en daarna vraagt Stip gewoon weer om Baa.

## Zo groot als het in de lucht past.
func _schrijf_zelf(v: TekenVlak, letter: String) -> void:
	var kader := Schrijver.kader(Schrijver.romp(letter + "_los") + [Schrijver.puntjes(letter + "_los")])
	var maat := minf(v.binnen.size.x / kader.size.x, v.binnen.size.y / kader.size.y) * 0.7
	var zet := Transform2D(0.0, Vector2(maat, maat), 0.0, v.binnen.get_center() - kader.get_center() * maat)
	for l: PackedVector2Array in Schrijver.romp(letter + "_los"):
		_pen_neer(v, zet * l[0])
		for p in l: _pen_naar(v, zet * p)
		_pen_op(v)
	for p in Schrijver.puntjes(letter + "_los"):
		_pen_neer(v, zet * p)
		_pen_op(v)

func test_achterstevoren() -> void:
	var r := await _na("")
	for l: String in ["alif", "raa", "noen", "baa"]:
		if not await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf" and is_instance_valid(r.vlak) and r.vlak._fase == "schrijft", "Stip vraagt een letter"): break
		await _uitgepraat()
		gelijk([r._wacht["wat"], zinnen.filter(func(z: String) -> bool: return z in ["eerst_baa", "nu_noen", "nu_raa", "en_alif"])], ["baa", ["eerst_baa"]], "ze vraagt nog steeds om Baa")
		zinnen.clear()
		_schrijf_zelf(r.vlak, l)
		await _wacht(func() -> bool: return r.is_af("lucht_" + l), "%s komt thuis" % l)
	await _wacht(func() -> bool: return "daar_komen_ze" in zinnen, "alle vier de bootjes komen eraan")
	gelijk(r.bootjes.filter(func(b: Bootje) -> bool: return b.wakker).size(), 4, "met hun letter op het zeil")
	await _eind()
