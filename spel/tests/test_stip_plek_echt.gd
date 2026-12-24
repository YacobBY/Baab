# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Stip op de plek, in echte tijd: ze gaat staan waar het verhaal haar neerzet, ze kijkt met het konijn naar het kind zonder haar staart over hem heen te hangen, en het licht van de
## avond valt op haar even zacht als op de anderen.

func _op_de_kade() -> Regie:
	await _begin({"kent_stip": true})
	var r := await RoepPlek.begin(h, false)
	_vaart(4.0)
	await _s(1.0)
	return r

## Tikt het kind op de vloer, dan loopt het konijn daarheen, en Stip komt vanzelf achter hem aan. Stuurt het verhaal haar net dan ergens heen, dan gaat ze daarheen, en ze blijft er.
func test_het_verhaal_gaat_voor() -> void:
	var r := await _op_de_kade()
	_vaart(1.0)
	var w: Scherm = r.wereld
	var m: Node2D = w.dier("maatje")
	var l: Node2D = w.dier("speler")
	var hier := Platen.van_plek(w.plek, Vector2(96, 262))
	for stuurt: bool in [false, true]:
		var eerst: Vector2 = m.voxel
		w._tik_grond(Vector2(214, 330) if not stuurt else Vector2(170, 330))
		await _wacht(func() -> bool: return l.loopt(), "het konijn loopt")
		if stuurt: w.loop("maatje", hier)
		await _wacht(func() -> bool: return not l.loopt() and not m.loopt(), "ze staan stil")
		await _s(1.0)
		if stuurt: waar(m.voxel.distance_to(hier) < 0.5, "ze staat waar het verhaal haar wil: %s, en niet op %s" % [hier, m.voxel])
		else: waar(m.voxel.distance_to(eerst) > 3.0, "anders komt ze vanzelf achter hem aan")
	await _eind()

## Kijken ze naar het kind, dan kijken ze naar elkaar toe: wie links staat naar rechts, en andersom. Zo hangt haar staart aan de buitenkant.
func test_samen_naar_het_kind() -> void:
	var r := await _op_de_kade()
	var w: Scherm = r.wereld
	var m: Node2D = w.dier("maatje")
	var l: Node2D = w.dier("speler")
	for q: Array in [[100, 160, 3, 0], [160, 100, 0, 3]]:
		l.zet_neer(Platen.van_plek(w.plek, Vector2(q[1], 280)))
		m.zet_neer(Platen.van_plek(w.plek, Vector2(q[0], 284)))
		r.kijk_naar_ons()
		gelijk([l.kijkt, m.kijkt], [q[2], q[3]], "het konijn op %d, en Stip op %d" % [q[1], q[0]])
		await _s(0.2)
		waar(m.stip() != Vector2.INF and (m.stip().x < m.voet().x) == (m.voet().x < l.voet().x), "haar staart hangt aan de buitenkant: %s, zij op %s en hij op %s" % [m.stip(), m.voet(), l.voet()])
	await _eind()

## Keek het konijn de andere kant op omdat zij voor zijn ogen zat, en gaat hij lopen, dan loopt hij gewoon met zijn neus vooruit.
func test_het_konijn_loopt_vooruit() -> void:
	var r := await _op_de_kade()
	_vaart(1.0)
	var l: Node2D = r.wereld.dier("speler")
	l.om = true
	r.wereld.loop("speler", "poort")
	await _wacht(func() -> bool: return l.loopt(), "hij loopt")
	await _beeld()
	await _beeld()
	gelijk([l.loopt(), l.om], [true, false], "hij loopt, en niet in spiegelbeeld")
	await _eind()

## Wordt het avond, of weer dag, dan gaat dat bij haar net zo zacht als bij het konijn.
func test_het_wordt_avond() -> void:
	var r := await _op_de_kade()
	var w: Scherm = r.wereld
	_vaart(1.0)
	var sterk := func(id: String) -> float:
		var m: ShaderMaterial = w.dier(id).lijf().material
		return float(m.get_shader_parameter("sterk")) if m != null else 0.0
	for licht: String in ["avond", "dag"]:
		w.zet_tijd({"licht": licht}, "zacht")
		var tussen := 0
		var verschil := 0.0
		var begon := tijd
		while tijd - begon < 3.0:
			await _beeld()
			var q: float = sterk.call("maatje")
			tussen += int(q > 0.05 and q < 0.95)
			verschil = maxf(verschil, absf(q - sterk.call("speler")))
		waar(verschil < 0.01, "naar de %s: bij Stip en bij het konijn is het steeds even donker (%.2f verschil)" % [licht, verschil])
		waar(tussen > 5, "naar de %s: het gaat zacht (%d beelden ertussen)" % [licht, tussen])
		gelijk(sterk.call("maatje"), 1.0 if licht == "avond" else 0.0, "en dan is het " + licht)
	await _eind()
