# SPDX-License-Identifier: GPL-3.0-or-later
extends Toneelproef
## In de lucht schrijven bij het tuinhuis: op een tablet kijkt het beeld vanzelf omhoog, zodat de lijn waar de letters op staan boven de haven loopt. Pas als de taak uit is zie je weer wie er staat, en tussen twee
## letters gaat het beeld niet op en neer. Op een telefoon, en op het dak (hoofdstukje 4 en 5), verandert er niets.

const TABLETS := [Vector2i(480, 640), Vector2i(540, 720), Vector2i(768, 1024)]
const HAVEN := 150.0                   ## kunstpixels: hier beginnen de zeilen van de bootjes bij het tuinhuis

func _bij(plek: String, maat: Vector2i) -> Regie:
	var r := await _toneel(maat)
	r.avond = true
	await r.reis.ga(plek)
	await beelden(4)
	return r

## Het kind schrijft deze letter; `kijk` krijgt het tekenvlak zolang hij er nog niet staat.
func _schrijft(r: Regie, l: String, kijk: Callable) -> void:
	await _kind(r, r.schrijf_een_van.bind([l], "hoofd", "lucht"), func(_r: Regie, v: TekenVlak) -> bool:
		if v._lijnen.is_empty(): kijk.call(v)
		return false)

func test_bij_het_tuinhuis_kijkt_een_tablet_omhoog() -> void:
	for maat: Vector2i in TABLETS:
		var r := await _bij("tuinhuis", maat)
		var stond: float = r.wereld.omhoog()
		waar(stond > 10.0, "op %s staat het toneel eerst omhoog geschoven, om iedereen te laten zien: %s" % [maat, stond])
		for l: String in ["taa", "jaa"]:
			var gezien := []
			await _schrijft(r, l, func(v: TekenVlak) -> void: gezien.append([r.wereld.omhoog(), v.binnen.position.y + v.binnen.size.y * v.regel, r.wereld.op_scherm(Vector2(0, HAVEN)).y]))
			waar(not gezien.is_empty(), "%s op %s" % [l, maat])
			waar(gezien.all(func(q: Array) -> bool: return q[0] < 2.0), "%s op %s: het beeld kijkt omhoog" % [l, maat])
			waar(gezien.all(func(q: Array) -> bool: return q[1] <= q[2]), "%s op %s: de lijn waar hij op staat loopt boven de haven: %s" % [l, maat, gezien])
			r.sluit_vlak()
			await beelden(6)
			waar(r.wereld.omhoog() < 2.0, "na %s blijft het zo: er komt er misschien nog een" % l)
		r.wereld.kijk_omhoog(false)
		await beelden(6)
		waar(absf(r.wereld.omhoog() - stond) < 1.0, "en dan zie je weer iedereen op %s" % maat)
		await _weg()

## Met taken gaat dat ook vanzelf: is de lucht af, dan ziet het kind weer wie er staat.
func test_na_de_taak_weer_gewoon() -> void:
	var r := await _bij("tuinhuis", Vector2i(480, 640))
	var stond: float = r.wereld.omhoog()
	r.plekken = {"tuinhuis": func() -> void: pass}
	var daarna := []
	await _kind(r, r.taken.bind([
		r.taak("lucht", "tuinhuis", "vanzelf", func() -> void:
			await r.schrijf_een_van(["taa"], "hoofd", "lucht")
			r.sluit_vlak()
			daarna.append(r.wereld.omhoog())),
		r.taak("dan", "tuinhuis", "vanzelf", func() -> void:
			await beelden(6)
			daarna.append(r.wereld.omhoog())).na("lucht")]))
	gelijk(daarna.map(func(h: float) -> bool: return h < 2.0), [true, false], "in de taak omhoog, en in de volgende niet meer: %s, en eerst %s" % [daarna, stond])
	waar(absf(daarna[-1] - stond) < 1.0, "het staat weer zoals eerst")
	await _weg()

## Op een telefoon past alles: daar schuift er niets.
func test_een_telefoon_verandert_niet() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844)]:
		var r := await _bij("tuinhuis", maat)
		var was: Vector2 = r.wereld.op_scherm(Vector2(100, 300))
		await _schrijft(r, "taa", func(_v: TekenVlak) -> void: if r.wereld.op_scherm(Vector2(100, 300)) != was: fout("op %s verschuift het beeld" % maat))
		await _weg()

## Het dak heeft geen lijn in de lucht: hoofdstukje 4 en 5 blijven zoals ze waren. En schoof het kind het toneel zelf, dan blijft dat zo.
func test_op_het_dak_blijft_het_zoals_het_was() -> void:
	for maat: Vector2i in TABLETS:
		var r := await _bij("dak", maat)
		var stond: float = r.wereld.omhoog()
		await _schrijft(r, "baa", func(_v: TekenVlak) -> void: if absf(r.wereld.omhoog() - stond) > 0.5 or r.wereld._zak_hand >= 0.0: fout("op het dak schuift het beeld op %s" % maat))
		r.wereld._zak_hand = 7.0
		r.wereld.kijk_omhoog(false)
		gelijk(r.wereld._zak_hand, 7.0, "wat het kind zelf verschoof blijft")
		await _weg()
