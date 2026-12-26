# SPDX-License-Identifier: GPL-3.0-or-later
extends H8proef
## Wat er in hoofdstukje 8 te zien moet zijn is ook te zien, op elk scherm: de punt en de letter Daal, wie er in het deurtje vastzit, de koffer, en Yara in haar raam. Er staat niemand voor,
## en niemand staat met zijn gezicht achter een ander.

const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(360, 780), Vector2i(480, 640), Vector2i(540, 720)]
const GEZICHT := {"speler": [0.38, 0.72], "tuinman": [0.3, 0.62]}      ## van zijn plaat, van boven af: zonder oren of hoed

static func _onder(a: Rect2, b: Rect2) -> float: return a.intersection(b).get_area() / a.get_area()

## Alles hieronder in kunstpixels van de plek.
func _gezicht(r: Regie, wie: String) -> Rect2:
	var v: Rect2 = r.wereld.dier(wie).vlak()
	var q: Array = GEZICHT.get(wie, [0.25, 0.7])
	return Rect2(v.position + v.size * Vector2(0.2, q[0]), v.size * Vector2(0.6, q[1] - q[0]))

func _stuk(r: Regie, naam: String) -> Kijkgat.Stuk:
	for n: Node in r.wereld.toneel().get_children(): if n is Kijkgat.Stuk and n.naam.begins_with(naam) and not n.is_queued_for_deletion(): return n
	return null

static func _plaat_van(s: Kijkgat.Stuk) -> Rect2: return Rect2(s.position + s.offset, s.texture.get_size())

func _niemand_voor(r: Regie, vak: Rect2, laag: int, wat: String, mag := 0.12, behalve := "") -> void:
	for wie: String in r.wereld.dieren(): if wie != behalve:
		var n: Node2D = r.wereld.dier(wie)
		if n.z_index > laag: waar(_onder(vak, n.vlak().grow(-4.0)) <= mag, "%s: %s staat er voor (%.2f): %s en %s" % [wat, wie, _onder(vak, n.vlak().grow(-4.0)), vak, n.vlak()])

func _in_beeld(r: Regie, vak: Rect2, wat: String, mag := 0.95) -> void:
	var hier := Rect2(r.wereld.op_scherm(vak.position), vak.size * r.wereld.maat())
	waar(_onder(hier, Rect2(0, 0, r.wereld.size.x, r.paneel.position.y)) >= mag, "%s is in beeld: %s, en de balk begint bij %.0f" % [wat, hier, r.paneel.position.y])

## Iedereen die in beeld is laat zijn gezicht zien. Van dichtbij valt er wel eens iemand buiten beeld: dan helemaal. `erbij`: die staan er in elk geval op.
func _gezichten(r: Regie, waar_: String, erbij: Array) -> void:
	var beeld := Rect2(0, 0, r.wereld.size.x, r.paneel.position.y)
	for wie: String in r.wereld.dieren():
		var n: Node2D = r.wereld.dier(wie)
		var g := Rect2(r.wereld.op_scherm(_gezicht(r, wie).position), _gezicht(r, wie).size * r.wereld.maat())
		if not n.visible or not wie in erbij and r.wereld._zoom.z > 1.0 and not beeld.grow(-4.0).intersects(g): continue
		_in_beeld(r, _gezicht(r, wie), "%s: %s" % [waar_, wie])
		_niemand_voor(r, _gezicht(r, wie), n.z_index, "%s: het gezicht van %s" % [waar_, wie], 0.2)

func _rustig(r: Regie) -> bool: return r._spreekt == "" and _staat_stil(r) and absf(r.wereld._zoom.x - r.wereld._zoom.z) < 0.01

## Dana springt uit zee, ook op een tablet: daar moet het kind op tikken. En de letter die van haar rug komt is helemaal te zien.
func test_dana_en_daal() -> void:
	for maat in MATEN:
		var r := await _na("ding", maat)
		if await _wacht_op("dana") and await _wacht(_rustig.bind(r), "iedereen staat stil"):
			_in_beeld(r, Rect2(92, 134, 38, 32), "%s: de zee waar ze springt" % maat)
			await _wacht(func() -> bool: return r.wereld._zoom.x == 1.0, "en het beeld is weer gewoon")
			_gezichten(r, "%s, voor het ding" % maat, r.wereld.dieren().keys())
			await _tikt("dana")
			await _wacht(func() -> bool: return r._spreekt == "hij_heet_daal", "hij heet Daal")
			await _s(0.6)
			var f := r.figuur
			var hier := Rect2(r.wereld.op_scherm(f.position) + f.ruimte().position, f.ruimte().size)
			waar(Rect2(0, 0, r.wereld.size.x, r.paneel.position.y).encloses(hier.grow(-3.0)), "%s: Daal is helemaal in beeld: %s" % [maat, hier])
			waar(hier.position.y > 34.0, "%s: en er is plaats boven zijn ogen, voor als hij springt: %.0f" % [maat, hier.position.y])
		await _eind()

## Je ziet wie er vastzit: er staat niemand voor het deurtje, ook niet als het kind hem lostrekt.
func test_wie_er_in_het_deurtje_vastzit() -> void:
	for maat in MATEN:
		var r := await _na("daar", maat)
		if await _wacht_op("deurtje") and await _wacht(_rustig.bind(r), "iedereen staat stil"):
			var s := _stuk(r, "tuinman/billen")
			waar(s != null and r.wereld.dier("tuinman") == null, "%s: alleen zijn billen zijn er nog" % maat)
			_niemand_voor(r, _plaat_van(s), s.z_index, "%s: zijn billen" % maat)
			_in_beeld(r, _plaat_van(s), "%s: zijn billen" % maat)
			_gezichten(r, "%s, bij het deurtje" % maat, ["speler", "maatje"])
			_tik_op("deurtje")
			await _wacht(func() -> bool: return r.is_af("plop") or r.wereld.dier("speler").houding == "wijs", "je hebt hem beet")
			if is_instance_valid(s): _niemand_voor(r, _plaat_van(s), s.z_index, "%s: zijn billen, terwijl je trekt" % maat, 0.3)
			await _wacht(func() -> bool: return r._spreekt == "tuinman_te_klein", "los")
			waar(r.wereld.dier("tuinman") != null and _stuk(r, "tuinman/billen") == null, "%s: en daar staat hij weer" % maat)
		await _eind()

## Yara past precies in het deurtje, en dan zie je de open koffer: daar staat niemand voor. Straks zit ze in haar raam, en ook daar staat niemand voor.
func test_de_koffer_en_yara_in_haar_raam() -> void:
	for maat in MATEN:
		var r := await _na("plop", maat)
		if await _wacht_op("dier:noera") and await _wacht(_rustig.bind(r), "iedereen staat stil"):
			waar(absf(r.wereld.dier("yara").voet().x - 64.0) < 6.0, "%s: Yara staat in het deurtje: %s" % [maat, r.wereld.dier("yara").voet()])
			await _tikt("dier:noera")
			await _wacht(func() -> bool: return r._spreekt == "noera_geen_handdoek" and _staat_stil(r), "de koffer is open")
			var k: Sprite2D = r.wereld.ding("koffer")["s"]
			_niemand_voor(r, Rect2(k.position + k.offset, k.texture.get_size()), k.z_index, "%s: de koffer" % maat, 0.15)
		if await _wacht(func() -> bool: return r._wacht == {"soort": "tik", "wat": "dier:noera"} and r.is_af("ramen") and _rustig(r), "mag mijn naam erboven?"):
			var y := _stuk(r, "yara/raam")
			waar(y != null and r.wereld.dier("yara") == null, "%s: Yara is binnen" % maat)
			_niemand_voor(r, _plaat_van(y).grow(-3.0), y.z_index, "%s: Yara in haar raam" % maat, 0.1)
			_in_beeld(r, _plaat_van(y), "%s: Yara in haar raam" % maat)
			_gezichten(r, "%s, onder de ramen" % maat, ["noera", "maatje"])
		await _eind()

## Als het kind de naam van Noera leest hangt de plank van Stip voor niemands gezicht, zij zelf ook niet, en zie je op het bordje van Yara dezelfde twee letters.
func test_als_het_kind_noeraa_leest() -> void:
	for maat in MATEN:
		_met_microfoon("goed")
		var r := await _na("naam", maat)
		var gezien := [0]
		await _tot("yara", "", func(_r: Regie) -> void:
			if gezien[0] > 0 or r._wacht != {"soort": "roep", "wat": "noeraa"} or not _staat_stil(r): return
			gezien[0] += 1
			var hout := Rect2(r.plank.position - Vector2(r.plank.breed * 0.5, 0.0), Vector2(r.plank.breed, 7.0 * PixelVak.PX))
			var zij := Rect2(r.stip.position - Vector2(24.0, 58.0), Vector2(48.0, 58.0))
			for wie: String in ["noera", "speler"]:
				var ogen: Rect2 = r.wereld.dier(wie).gezicht()      # hetzelfde als waar de regie op let: zo hangt het niet af van hoe hij net staat te wiebelen
				var g := Rect2(r.wereld.op_scherm(ogen.position), ogen.size * r.wereld.maat())
				waar(ogen.has_area() and not g.intersects(hout) and not g.intersects(zij), "%s: de ogen van %s zijn te zien, %s, naast Stip %s en de plank %s" % [maat, wie, g, zij, hout])
			gelijk(r._opschriften["yara"].standen, ["dof", "dof", "goud", "goud"], "%s: dat hebben we allebei" % maat))
		gelijk(gezien[0], 1, "%s: er werd gelezen terwijl iedereen stilstond" % maat)
		await _eind()

## Na het lezen praat er een ander: dan staat Stip op haar plank voor niemands ogen, ook niet op een kleine tablet.
func test_na_het_lezen_staat_stip_opzij() -> void:
	for q: Array in [["punt", "tuinman_daar_waar_dan"], ["ramen", "groet:noera:anaa_noeraa"]]:
		for maat in MATEN:
			_met_microfoon("goed")
			var r := await _na(q[0], maat)
			var praat := [0.0]
			await _tot("billen" if q[0] == "punt" else "yara", "", func(_r: Regie) -> void:
				if r._spreekt != q[1] or praat[0] < 0.0: return
				if praat[0] == 0.0: praat[0] = tijd
				if tijd < praat[0] + 0.7: return
				praat[0] = -1.0
				var zij := Rect2(r.stip.position - Vector2(24.0, 58.0), Vector2(48.0, 58.0))
				for g: Rect2 in r._ogen_op_het_scherm(): waar(not zij.intersects(g), "%s, bij %s: ze staat voor niemands ogen: %s en %s" % [maat, q[1], zij, g]))
			gelijk(praat[0], -1.0, "%s: %s was te horen" % [maat, q[1]])
			await _eind()

## Als de tuinman giet staat er niemand tussen hem en het bord van het huis, en daarna is het huis nat.
func test_het_natte_huis() -> void:
	for maat in MATEN:
		var r := await _na("yara", maat)
		if await _wacht(func() -> bool: return r._spreekt == "nee_niet_het_huis", "nee! niet het huis!"):
			gelijk([r.wereld.dier("tuinman").plaat, r.wereld.dier("tuinman").houding], ["tuinman@gieter", "giet"], "%s: hij giet" % maat)
			_niemand_voor(r, Rect2(50, 214, 28, 72), 0, "%s: de straal" % maat, 0.1, "tuinman")
			_gezichten(r, "%s, bij het natte huis" % maat, ["speler", "noera"])
			await _wacht(func() -> bool: return _beeld_van(r, "huis") == "huis#nat", "splasj")
		await _eind()
