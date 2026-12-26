# SPDX-License-Identifier: GPL-3.0-or-later
class_name TuinInstap
extends TuinBasis
## Letters staan eerst los, en stappen dan in het woord. Een spelstuk van verhaal 2: zie tuin_basis.gd.

## De letters staan eerst los op het bord, zoals het kind ze leerde. Dan stappen ze een voor een in het woord: hun vorm verandert, en hun lichtjes blijven. `hoe`:
##   wie      per letter: "tas" = hij springt van de tas, "er" = hij staat er al
##   zinnen   een rij bij elke letter die instapt
##   hand     0: deze letter staat er dan nog los naast de volgende, en het kind laat ze elkaar een hand geven (kern/regie/handen.gd). Dan pas komen de klinkertekens
## Daarna staat het bord klaar voor r.lees(). false = gestopt.
func stap_in_het_woord(woord: String, hoe := {}) -> bool:
	if r.gestopt: return false
	var w := Woorden.woord(woord)
	var n: int = w["letters"].size()
	var wie: Array = hoe.get("wie", [])
	r.sluit_bord()
	var stap := Instap.new()
	r.toon_bord(woord, _allemaal("weg", w), func() -> Array:      # bij elke losse letter komt Stip even staan
		if hoe.has("hand"): r.bord.open_gat(int(hoe["hand"]), true)
		stap.zet(r.bord, w)
		r.bord.add_child(stap)
		return range(n).map(func(i: int) -> float: return stap.plek(i).x))
	r.bordwerk()._woord = w
	r.bord._pijl.position.x = -400.0                          # de losse letters nemen het hele bord: de pijl komt terug als ze erin staan
	for i in n: if i >= wie.size() or wie[i] != "tas": stap.toon(i)
	await r.pauze(0.5)
	for i in n:
		if r.gestopt or not is_instance_valid(stap): return false
		if i >= wie.size() or wie[i] != "tas": continue
		var l := str(w["letters"][i]["wie"])
		var tas := r.paneel.vakje("speld/" + l)
		if tas != null and not Hoofd.rust:
			r.paneel.hup("speld/" + l)
			await _vlieg_plaat(l + "_los", 60.0, tas.get_global_rect().get_center(), stap.plek(i))
		if r.gestopt or not is_instance_valid(stap): return false
		stap.toon(i)
		r.hoor("letter_" + l)
		await r.pauze(0.4)
	await r.pauze(0.5)
	for i in n:
		if r.gestopt or not is_instance_valid(stap): return false
		if is_instance_valid(r.stip): r.stip.hup_naar(r._op_de_plank(stap.plek(i).x))
		r.hoor("zwiep", -4.0)
		stap.ga(i)
		await r.zeg(hoe["zinnen"][i] if i < hoe.get("zinnen", []).size() else [])
		var hij := [stap]
		await r.tot(func() -> bool: return not is_instance_valid(hij[0]) or hij[0].is_er(i), 4.0)
		r.hoor("klik", -4.0)
	if r.gestopt or not is_instance_valid(stap) or r.bord == null: return false
	r.bord._leg()
	for i in n: r.bord.zet_letter(i, "kaal" if Schrift.klinker(w, i) != "" else "goud", true)
	stap.queue_free()
	if hoe.has("hand"):
		r.bord.toon_hokjes = false
		await r.geeft_hand(int(hoe["hand"]))
		if r.gestopt or r.bord == null or not is_instance_valid(r.bord): return false
	r.bord.toon_hokjes = true
	for i in n: if Schrift.klinker(w, i) != "": r.bord.zet_letter(i, "goud")
	r.hoor("tik")
	await r.pauze(0.7)
	return not r.gestopt

## Een letter doet voor hoe hij in dit woord staat: hij springt uit de tas (of uit je boekje) naar zijn plek, los zoals het kind hem leerde, maakt zich klein in het gat, en hupt er weer uit. Daarna
## is het aan het kind: r.schrijf_bord() gaat verder met het bord dat er nu hangt. Zo laat Kaaf zijn krul thuis, en gaat er een arm omhoog (docs/VERHAAL-3.md, hoofdstukje 1).
##   al       de nummers van de letters die er al goud staan      zinnen   wat Stip zegt als hij erin zit
func stap_in_het_bord(woord: String, i: int, hoe := {}) -> bool:
	if r.gestopt: return false
	var w := Woorden.woord(woord)
	var l := str(w["letters"][i]["wie"])
	r.sluit_bord()
	r.toon_bord(woord, range(w["letters"].size()).map(func(k: int) -> String: return "gat" if k == i else "goud" if k in hoe.get("al", []) else "dof"))
	r.bordwerk()._woord = w
	r.bord.licht_vak(i)
	var stap := Instap.new()
	stap.zet(r.bord, w, i)
	r.bord.add_child(stap)
	await r.pauze(0.5)
	if r.gestopt or not is_instance_valid(stap): return false
	var tas := r.paneel.vakje("speld/" + l)
	if tas != null and not Hoofd.rust:
		r.paneel.hup("speld/" + l)
		await _vlieg_plaat(l + "_los", 60.0, tas.get_global_rect().get_center(), stap.plek(i))
	if r.gestopt or not is_instance_valid(stap): return false
	stap.toon(i)
	r.hoor("letter_" + l)
	await r.pauze(0.7)
	if r.gestopt or not is_instance_valid(stap): return false
	r.bord.licht_vak(-1)
	r.bord.zet_letter(i, "weg", true)
	r.hoor("zwiep", -4.0)
	stap.ga(i)
	var hij := [stap]
	await r.tot(func() -> bool: return not is_instance_valid(hij[0]) or hij[0].is_er(i), 4.0)
	r.hoor("klik", -4.0)
	if r.gestopt or not is_instance_valid(stap): return false
	await r.zeg(hoe.get("zinnen", []))
	await r.pauze(0.4)
	if r.gestopt or not is_instance_valid(stap) or r.bord == null: return false
	r.hoor("zwiep")
	stap.queue_free()
	r.bord.zet_letter(i, "gat", true)
	if not Hoofd.rust: _hupt_weg(LetterFiguur.maak(l, 44.0, str(w["letters"][i]["vorm"]) if Schrijver.bron().has("%s_%s" % [l, w["letters"][i]["vorm"]]) else "los"), r.bord.vak(i).get_center())
	await r.pauze(0.6)
	return not r.gestopt and r.bord != null

func _hupt_weg(wie: LetterFiguur, van: Vector2) -> void:
	r._boven.add_child(wie)
	wie.position = van
	var t := wie.create_tween()
	t.tween_method(func(d: float) -> void: wie.position = van + Vector2(110.0 * d, -170.0 * sin(d * PI * 0.62) + 40.0 * d * d), 0.0, 1.0, 0.7)
	t.parallel().tween_property(wie, "modulate:a", 0.0, 0.2).set_delay(0.5)
	t.tween_callback(wie.queue_free)

## Letters die van los naar hun vorm in het woord gaan, op een groot bord: elk punt van de streek schuift naar zijn nieuwe plek. Heeft een letter er nog een streek bij (de krul van Kaaf), dan zakt
## die weg terwijl hij stapt; hoort er in het woord een andere bij (zijn arm), dan groeit die er daarna aan.
class Instap extends Node2D:
	const N := 64                          ## punten per streek
	const STAP_S := 0.9
	var _l: Array = []                     ## per letter: {van, naar (punten), lvan, lnaar (lichtjes), er, d}
	var _bord: Bord
	var _t := 0.0

	## `alleen`: alleen deze letter stapt; hij staat los om zijn eigen plek heen, en de andere staan gewoon op het bord.
	func zet(b: Bord, w: Dictionary, alleen := -1) -> void:
		_bord = b
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var ls: Array = w["letters"]
		var s := b.schrift()
		var los: Array = ls.map(func(l: Dictionary) -> Dictionary: return {"romp": Schrijver.romp(str(l["wie"]) + "_los"), "licht": Schrijver.puntjes(str(l["wie"]) + "_los")})
		var om: Array = los.map(func(q: Dictionary) -> Rect2: return Schrijver.kader(q["romp"] + [q["licht"]] if not q["licht"].is_empty() else q["romp"]).grow(TekenLicht.DIK * 1.3))
		var breed := 26.0 * (ls.size() - 1)
		var hoog := 0.0
		var laag := 0.0
		for q: Rect2 in om:
			breed += q.size.x
			hoog = minf(hoog, q.position.y)
			laag = maxf(laag, q.end.y)
		var binnen := Rect2(Vector2.ZERO, (b.size / PixelVak.PX).floor()).grow(-Bord.LIJST - 8.0)
		var maat := minf(binnen.size.x / breed, binnen.size.y / (laag - hoog))
		var x := binnen.get_center().x + breed * maat * 0.5
		var y := binnen.get_center().y - (hoog + laag) * 0.5 * maat
		for i in ls.size():
			var t := "%s_%s" % [ls[i]["wie"], ls[i]["vorm"]]
			var hier := Transform2D(0.0, Vector2(maat, maat), 0.0, Vector2(x - om[i].end.x * maat, y))
			x -= (om[i].size.x + 26.0) * maat
			if alleen >= 0:                                                    # om zijn eigen plek heen, zo groot als de letters van het bord, en helemaal op het hout
				var k := minf(b._maat / Schrift.HONDERD, minf(binnen.size.x / om[i].size.x, binnen.size.y / om[i].size.y))
				var midden := b._vlak(i).get_center() / PixelVak.PX
				var hoek: Vector2 = (midden - om[i].size * k * 0.5).clamp(binnen.position, binnen.end - om[i].size * k)
				hier = Transform2D(0.0, Vector2(k, k), 0.0, hoek - om[i].position * k)
			var daar := Transform2D(0.0, Vector2.ONE * b._maat / Schrift.HONDERD, 0.0, b._nul + s.nul(i) * b._maat + Vector2(b._schuif(i), 0.0))
			var vorm: Array = Schrijver.romp(t)
			var naar: PackedVector2Array = vorm[0]
			if i + 1 < ls.size() and ls[i]["vorm"] in ["begin", "midden"] and b.open() != i:      # zijn arm reikt tot zijn buur
				var buur: Vector2 = Schrijver.romp("%s_%s" % [ls[i + 1]["wie"], ls[i + 1]["vorm"]])[0][0] + (s.nul(i + 1) - s.nul(i)) * Schrift.HONDERD
				naar.append(buur)
			_l.append({"van": hier * Schrijver.verdeel(los[i]["romp"][0], N), "naar": daar * Schrijver.verdeel(naar, N),
				"van_2": hier * (los[i]["romp"][1] as PackedVector2Array) if los[i]["romp"].size() > 1 else PackedVector2Array(), "naar_2": daar * Schrijver.verdeel(vorm[1], N) if vorm.size() > 1 else PackedVector2Array(), "lvan": hier * (los[i]["licht"] as PackedVector2Array), "lnaar": daar * Schrijver.puntjes(t), "er": false, "gaat": false, "d": 0.0,
				"r0": maxi(3, roundi(TekenLicht.DIK * maat)), "r1": maxi(3, roundi(TekenLicht.DIK * b._maat / Schrift.HONDERD))})

	func toon(i: int) -> void:
		_l[i]["er"] = true
		queue_redraw()

	func ga(i: int) -> void:
		_l[i]["gaat"] = true
		if Hoofd.rust: _l[i]["d"] = 1.0
		queue_redraw()

	func is_er(i: int) -> bool: return _l[i]["d"] >= 1.0
	## Het midden van letter i, op het scherm.
	func plek(i: int) -> Vector2: return get_global_transform() * (Schrijver.kader([_punten(i)]).get_center() * PixelVak.PX)

	func _punten(i: int) -> PackedVector2Array:
		var d := smoothstep(0.0, 1.0, _l[i]["d"])
		if d <= 0.0: return _l[i]["van"]
		var uit := PackedVector2Array()
		for k in N: uit.append((_l[i]["van"][k] as Vector2).lerp(_l[i]["naar"][k], d))
		return uit

	## Wat er van letter i te zien is: [[punten, hoe dekkend], ...]. Eerst zijn romp, dan wat er wegzakt, en dan wat eraan groeit: van zijn rug af omhoog.
	func _strepen(i: int) -> Array:
		if not _l[i]["er"]: return []
		var d: float = _l[i]["d"]
		var uit: Array = [[_punten(i), 1.0]]
		var weg: PackedVector2Array = _l[i]["van_2"]
		if not weg.is_empty() and d < 0.6: uit.append([Transform2D(0.0, Vector2(0.0, 40.0 * d * d)) * weg, 1.0 - d / 0.6])
		var erbij: PackedVector2Array = _l[i]["naar_2"]
		var ver := smoothstep(0.45, 1.0, d)
		if erbij.size() > 1 and ver > 0.02: uit.append([erbij.slice(mini(erbij.size() - 2, floori(erbij.size() * (1.0 - ver)))), 1.0])
		return uit

	func _process(delta: float) -> void:
		_t += delta
		for q: Dictionary in _l: if q["gaat"] and q["d"] < 1.0: q["d"] = minf(1.0, q["d"] + delta / STAP_S)
		queue_redraw()

	func _draw() -> void:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * PixelVak.PX)
		var lijnen := range(_l.size()).map(_strepen)
		for laag in 4: for i in _l.size():
			var q: Dictionary = _l[i]
			if not q["er"]: continue
			var r := roundi(lerpf(q["r0"], q["r1"], q["d"]))
			var zo: Array = [[r, "rand", 0, 0], [r - 1, "diep", 0, 0], [r - 2, "vol", 0, -1], [r / 2 - 1, "licht", -r / 6, -r / 4]][laag]
			var rr := maxi(1, zo[0])
			var t := Schrift.rondje(rr, TekenLicht.GOUD[zo[1]])
			for s: Array in lijnen[i]:
				var fijn := Schrijver.verdeel(s[0], clampi(ceili(Schrijver.lengte(s[0]) / 2.5), 8, 150))
				for p in fijn: draw_texture(t, (p + Vector2(zo[2], zo[3]) - Vector2(rr, rr)).round(), Color(1.0, 1.0, 1.0, s[1]))
		for i in _l.size(): if _l[i]["er"]: for k in _l[i]["lvan"].size():
			var p: Vector2 = (_l[i]["lvan"][k] as Vector2).lerp(_l[i]["lnaar"][mini(k, _l[i]["lnaar"].size() - 1)], smoothstep(0.0, 1.0, _l[i]["d"]))
			Schrift.teken_lichtje(self, p.floor(), roundi(lerpf(_l[i]["r0"], _l[i]["r1"], _l[i]["d"]) * TekenLicht.GAT), _t + k)

# ------------------------------------------------------------------ vast klaarzetten

## "stap:jad"
static func klaar(hoe: Array) -> Array[Callable]:
	var w := Woorden.woord(str(hoe[0]))
	var uit: Array[Callable] = [func(bij: Control) -> void: _zet_vast(bij, w)]
	for l: Dictionary in w["letters"]: uit.append(func(_bij: Control) -> void: TekenVlak.plaat(str(l["wie"]) + "_los", 60.0))
	return uit
