# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Zegt Stip «Stip!», dan staat het lichtje van een letter goed, en dan licht de gouden stip aan haar eigen staart even mee op: in de balk, en ook op de plek als ze daar te zien is. Klein,
## kort, zonder geluid, en niet in de rust-stand (ui/glinster.gd).

var _gezien: Array = []                ## elke glinstering: [bij wie, na hoeveel tellen van de zin]
var _begon := 0.0

func _op_de_kade() -> Regie:
	await _begin({"kent_stip": true})
	var r := await RoepPlek.begin(h)
	boom().node_added.connect(_erbij)
	return r

func _klaar() -> void:
	boom().node_added.disconnect(_erbij)
	await _eind()

func _erbij(n: Node) -> void: if n is Glinster: _gezien.append([n.get_parent(), tijd - _begon])

## Laat haar iets zeggen, en geeft waar en wanneer er iets glinsterde.
func _zegt(r: Regie, zin: String) -> Array:
	_gezien = []
	var klaar := [false]
	var zeg := func() -> void:
		await r.zeg(zin)
		klaar[0] = true
	_begon = tijd
	zeg.call()
	await _wacht(func() -> bool: return klaar[0], zin)
	return _gezien

func test_bij_elke_stip() -> void:
	var r := await _op_de_kade()
	var kop: Node = r.paneel.hoofd
	var lijf: Node = r.wereld.dier("maatje").lijf()
	var klonk: Array[String] = []
	var hoor := func(naam: String, _db: float) -> void: klonk.append(naam)
	_vaart(2.0)
	await _s(1.0)
	Geluid.begint.connect(hoor)
	for q: Array in [["stip", 1], ["stip_stip_stip", 3], ["hij_heet_baa", 0], ["hoi_ik_ben_stip", 0]]:
		klonk.clear()
		var zag := await _zegt(r, q[0])
		for wie: Node in [kop, lijf]: gelijk(zag.filter(func(g: Array) -> bool: return g[0] == wie).size(), q[1], "%s: zo vaak bij %s" % [q[0], "haar kop" if wie == kop else "haar zelf"])
		gelijk(klonk.filter(func(n: String) -> bool: return not n.begins_with("stem/") and not n.begins_with("stap")), [], q[0] + ": zonder geluid")
		var bij: Array = zag.filter(func(g: Array) -> bool: return g[0] == kop).map(func(g: Array) -> float: return g[1])
		for i in range(1, bij.size()): waar(bij[i] - bij[i - 1] > 0.35, "%s: bij elke keer dat ze het zegt, en niet door elkaar: %s" % [q[0], bij])
	Geluid.begint.disconnect(hoor)
	await _klaar()

## Hij zit op haar stip en gaat mee als ze beweegt, en is zo weer weg.
func test_waar_en_hoe_lang() -> void:
	var r := await _op_de_kade()
	_vaart(1.0)
	var m: Node2D = r.wereld.dier("maatje")
	r.toon_bord("baab", ["dof", "dof", "dof"])
	r.stip.position.x = 330.0                                # daar hangt geen ander bord achter
	m.visible = true
	await _s(0.3)
	_begon = tijd
	for n: Variant in [r.paneel.hoofd, m, r.stip]: n.glinster()
	gelijk(_gezien.size(), 3, "in de balk, op de plek, en op haar plank")
	m.doe("juich", 2000)
	r.stip.hup_naar(290.0)
	var ver := 0.0
	var keer := 0
	while tijd - _begon < 0.5:
		await _beeld()
		for g: Array in _gezien:
			if not is_instance_valid(g[0]) or g[0].get_children().filter(func(n: Node) -> bool: return n is Glinster).is_empty(): continue
			var ster: Node2D = g[0].get_children().filter(func(n: Node) -> bool: return n is Glinster)[0]
			var hier: Vector2 = m.get_parent().get_global_transform() * m.stip() if g[0] == m.lijf() else (g[0] as CanvasItem).get_global_transform() * g[0].stip()
			keer += 1
			ver = maxf(ver, ster.global_position.distance_to(hier))
	waar(keer > 10 and ver < 9.0, "ze volgen haar stip (%d keer gekeken, hoogstens %.1f ernaast)" % [keer, ver])
	await _s(0.4)
	gelijk(boom().root.find_children("*", "Node2D", true, false).filter(func(n: Node) -> bool: return n is Glinster).size(), 0, "en dan is het voorbij")
	await _klaar()

func test_niet_in_de_rust_stand() -> void:
	var r := await _op_de_kade()
	Hoofd.rust = true
	gelijk((await _zegt(r, "stip")).size() + (await _zegt(r, "stip_stip_stip")).size(), 0, "er glinstert niets")
	for n: Variant in [r.paneel.hoofd, r.wereld.dier("maatje")]: n.glinster()
	gelijk(_gezien.size(), 0, "ook niet als iemand erom vraagt")
	Hoofd.rust = false
	await _klaar()

## Kapt iemand haar af, dan glinstert wat ze niet meer zegt ook niet.
func test_afgekapt() -> void:
	var r := await _op_de_kade()
	_vaart(1.0)
	_gezien = []
	r.zeg("stip_stip_stip")
	await _wacht(func() -> bool: return not _gezien.is_empty(), "de eerste")
	r.zeg_nu("hij_heet_baa")
	await _s(2.5)
	gelijk(_gezien.filter(func(g: Array) -> bool: return g[0] == r.paneel.hoofd).size(), 1, "alleen de eerste")
	await _klaar()
