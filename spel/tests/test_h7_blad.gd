# SPDX-License-Identifier: GPL-3.0-or-later
extends H7proef
## Het gele blad op de neus van Stip, en de bessen: kleine dingen die je echt moet kunnen zien. En wie iets gevraagd wordt kijkt naar je toe, en staat niet met zijn rug naar wie het vraagt.

const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(768, 1024)]

func _blad() -> Sprite2D:
	for n: Node in h.regie.wereld.toneel().get_children(): if n is Sprite2D and "op" in n and n.has_method("beeld") and not n.is_queued_for_deletion(): return n
	return null

## Het blad ligt op haar neus tot het kind haar aantikt. Van dichtbij, en niemand staat ervoor. Dan niest ze, en het ligt op de hoed van de tuinman; schrijft het kind, dan is het weg.
func test_het_blad_op_haar_neus() -> void:
	for maat in MATEN:
		_met_microfoon("goed")
		var r := await _na("schud", maat)
		if await _wacht(func() -> bool: return r._wacht == {"soort": "tik", "wat": "dier:maatje"} and _alles_staat_stil(), "%s: het kriebelt" % maat) and await _uitgepraat():
			await _s(0.4)
			var b := _blad()
			if b == null: fout("%s: er is geen blad" % maat)
			else:
				var stip: Node2D = r.wereld.dier("maatje")
				var vak := Rect2(b.position - b.texture.get_size() * 0.5, b.texture.get_size())
				waar(b.visible and stip.gezicht().grow(4.0).has_point(vak.get_center()), "%s: het ligt op haar neus: %s in %s" % [maat, vak, stip.gezicht()])
				waar(_hier(vak).size.x > 0.09 * h.size.x, "%s: en het is groot genoeg om te zien: %.0f van %.0f breed" % [maat, _hier(vak).size.x, h.size.x])
				waar(_beeld_vrij().encloses(_hier(vak)), "%s: in beeld" % maat)
				for d: Node2D in r.wereld.dieren().values(): if d != stip: waar(d.z_index < b.z_index or not d.vlak().grow(-6.0).intersects(vak), "%s: %s staat er niet voor" % [maat, d.wie])
				zinnen.clear()
				_tik_op("dier:maatje")
				await _wacht(func() -> bool: return r._spreekt == "en_deze_boom", "%s: hatsjie" % maat)
				gelijk(b.op.wie, "tuinman", "%s: nu ligt het op zijn hoed" % maat)
				await _wacht(func() -> bool: return r._spreekt == "tuinman_geen_naam_geen_water" and _alles_staat_stil(), "%s: de tuinman praat" % maat)
				waar(stip.voxel.distance_to(r.wereld.staplek("stip_moerbeiboom")) < 1.0, "%s: Stip bleef staan waar ze stond, naast hem en niet voor zijn gezicht: %s" % [maat, stip.voxel])
				waar(b.visible and b.position.y < r.wereld.dier("tuinman").position.y - 35.0, "%s: bovenop" % maat)
				await _tot("boom", "schrijf")
				gelijk(_blad(), null, "%s: en dan is het weg" % maat)
		await _eind()

func _beeld_vrij() -> Rect2: return Rect2(0, 0, h.regie.wereld.size.x, h.regie.paneel.position.y)

## Tikt het kind eerst op iets anders, dan loopt zijn eigen dier erheen, en Stip blijft staan: anders is ze met blad en al het beeld uit.
func test_stip_blijft_staan() -> void:
	var r := await _na("blad", Vector2i(768, 1024))
	if await _wacht(func() -> bool: return r._wacht == {"soort": "tik", "wat": "dier:maatje"}, "het kriebelt") and await _uitgepraat():
		var stip: Node2D = r.wereld.dier("maatje")
		for wat: String in ["dier:tuinman", "moerbeiboom", "klimop"]:
			if r._stap != "kriebel": break
			_tik_op(wat)
			await _s(1.2)
			waar(stip.voxel.distance_to(r.wereld.staplek("stip_moerbeiboom")) < 1.0 and _beeld_vrij().grow(4.0).has_point(_hier(Rect2(_blad().position, Vector2.ONE)).position), "na een tik op %s: Stip staat er nog, met haar blad" % wat)
	await _eind()

## Een tik op haar ballon is ook een tik op Stip.
func test_een_tik_op_haar_ballon() -> void:
	var r := await _na("blad")
	if await _wacht(func() -> bool: return r._wacht == {"soort": "tik", "wat": "dier:maatje"}, "het kriebelt") and await _uitgepraat():
		waar(_blad() != null and _blad().op.wie == "maatje", "wie terugkomt ziet het blad ook")
		await _s(0.3)
		zinnen.clear()
		var begon := tijd
		_tik_midden(r.paneel._ballon)
		await _wacht(func() -> bool: return "en_deze_boom" in zinnen, "hatsjie")
		waar(tijd - begon < 3.5, "na %.1f tellen" % (tijd - begon))
		await _s(1.0)
		waar(r.wereld.dier("maatje").voxel.distance_to(r.wereld.staplek("stip_moerbeiboom")) < 1.0, "en Stip liep niet weg, voor het gezicht van de tuinman langs: %s" % r.wereld.dier("maatje").voxel)
	await _eind()

## De bessen: iedereen met zijn bek open staat met zijn gezicht naar je toe, en vraagt Yara iets aan de tuinman, dan kijkt hij naar haar.
func test_wie_hapt_kijkt_naar_je_toe() -> void:
	_met_microfoon("goed")
	var r := await _na("boom")
	await _tikt("moerbeiboom")
	var van_voren := func(wie: Array) -> Array: return wie.filter(func(id: String) -> bool: return not r.wereld.dier(id).kant() in [0, 3])
	if await _wacht(func() -> bool: return r.wereld.dier("noera").houding == "gaapt", "bek open"): gelijk(van_voren.call(["speler", "maatje", "noera", "yara", "tuinman"]), [], "niemand hapt met zijn rug naar je toe")
	if await _wacht(func() -> bool: return r._spreekt == "noera_tong_is_paars", "een paarse tong"): gelijk(van_voren.call(["noera", "yara"]), [], "Noera laat hem zien")
	if await _wacht(func() -> bool: return r._spreekt == "yara_hoe_heet_jij_tuinman", "hoe heet jij?"):
		var t: Node2D = r.wereld.dier("tuinman")
		waar(t.kant() == 0 and t.voet().x < r.wereld.dier("yara").voet().x, "hij kijkt naar Yara: kant %d" % t.kant())
	await _eind()

## Valt er een druppel uit de gieter, dan duiken de drie koppen weg: ze weten wat er komt. Daarna komen ze weer boven.
func test_de_zusjes_duiken_weg() -> void:
	var r := await _na("ruilen")
	var koppen := func() -> Array:
		var uit := []
		for g: Node in r.wereld.toneel().get_children(): if g is Kijkgat: for s: Node in g.get_children(): uit.append(s.position.y - s.get_meta("kijkgat").y)
		return uit
	if await _wacht(func() -> bool: return r._wacht == {"soort": "tik", "wat": "dier:tuinman"} and r._spreekt == "", "het verhaal wacht op de tuinman"):
		gelijk(koppen.call(), [0.0, 0.0, 0.0], "drie koppen")
		await _wacht(func() -> bool: return koppen.call().size() == 3 and koppen.call().all(func(y: float) -> bool: return y > 6.0), "ze duiken alle drie weg")
		await _wacht(func() -> bool: return koppen.call().size() == 3 and koppen.call().all(func(y: float) -> bool: return y == 0.0), "en komen weer boven")
	await _eind()
