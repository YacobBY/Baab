# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Een lichtje dat eraf mag (kern/regie/lichtjelos.gd), en twee klanken na elkaar in de snuit (kern/regie/snuit.gd, "naast"), met een echte vinger.

var r: Regie
var zei := []

func _bij_zee(maat := Vector2i(360, 640)) -> void:
	await _begin({"kent_stip": true, "weet_van_stip": true}, maat)
	r = load("res://kern/regie.gd").new()
	r.nummer = 26
	h.regie = r
	h.add_child(r)
	Staat.begin_van(26)
	Staat.gegevens["thuis"].append("haa_dik")
	await r.begin("zee", {"staplek": "speler"})
	zinnen.clear()
	zei.clear()
	_vaart(5.0)

func _start(f: Callable) -> Array:
	var uit := [null, false]
	var loop := func() -> void:
		uit[0] = await f.call()
		uit[1] = true
	loop.call()
	return uit

func _los() -> LichtjeLos.Loslaag:
	var q: RefCounted = r._zee_("lichtjelos")
	return q.los if is_instance_valid(q.los) and r._wacht["wat"] == "lichtje" else null

func _sleep(naar: Vector2) -> void:
	await _wacht(func() -> bool: return _los() != null and _los().licht.licht.ligt(), "het lichtje zit los")
	var van := _los().licht.plek()
	_vinger(1, van, true)
	for k in 8:
		var e := InputEventScreenDrag.new()
		e.index = 1
		e.position = van.lerp(naar, (k + 1) / 8.0) + Vector2(34.0 * sin((k + 1) / 8.0 * PI), 0)      # niet kaarsrecht
		_vp.push_input(e, true)
		await _s(0.03)
	_vinger(1, naar, false)
	await _s(0.1)

const HOE := {"boven": "nachl", "buik": "djiem"}

## Weer erboven is nachl, in zijn buik komt Djiem kijken, en ernaast is het nahl: waar het kind het ook laat vallen.
func test_boven_in_de_buik_en_weg() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640), Vector2i(390, 844)]:
		await _bij_zee(maat)
		var viel := [Vector2.INF]
		var af := _start(r.lichtje_los.bind("nahl", 1, HOE.merged({"zeg": func(keer: int) -> void: zei.append(keer), "weg": func(p: Vector2) -> void: viel[0] = p})))
		await _wacht(func() -> bool: return _los() != null, "los")
		var v := _los().vak
		waar(Rect2(Vector2.ZERO, h.size).encloses(Rect2(_los().licht.plek() - Vector2(24, 24), Vector2(48, 48))), "het lichtje is in beeld")
		gelijk(r.bord.woord, "nahl", "zonder lichtje staat er al nahl")
		await _sleep(_los().plek + Vector2(4, -6))
		await _wacht(func() -> bool: return zei == [1], "weer erboven: het bord zegt nachl")
		await _sleep(Vector2(v.get_center().x, v.end.y - 4.0))
		await _wacht(func() -> bool: return "naam_djiem" in zinnen, "in zijn buik: Djiem")
		gelijk([af[1], zei], [false, [1]], "die komt alleen kijken")
		await _s(1.0)
		await _sleep(Vector2(30, h.size.y * 0.72) if maat.x == 360 else _los().naast())
		await _wacht(func() -> bool: return af[1], "ernaast: eraf")
		gelijk([af[0], r.bord.woord, viel[0] != Vector2.INF], [true, "nahl", true], "er staat nahl, en Zayn weet waar het viel")
		gelijk(r.bord.stand()["standen"], ["goud", "goud", "goud"], "alles goud, klaar om te lezen")
		await _eind()

## Doet het kind niets, dan wijst het lichtje eerst waar het heen kan, en daarna gaat het vanzelf. Een tik is geen keus.
func test_niets_doen() -> void:
	await _bij_zee()
	var blies := [false]
	var af := _start(r.lichtje_los.bind("nahl", 1, HOE.merged({"blaas": func(_p: Vector2) -> void: blies[0] = true})))
	await _wacht(func() -> bool: return _los() != null and _los().licht.licht.ligt(), "los")
	_tik(_los().licht.plek())
	await _s(1.0)
	gelijk([af[1], _los().viel], [false, ""], "een tik: hij danst")
	await _wacht(func() -> bool: return af[1], "vanzelf")
	gelijk([af[0], blies[0], r.bord.woord], [true, true, "nahl"], "Zayn blies hem weg")
	await _eind()

## De lichte en de diepe Haa: op het kaartje staat de andere, en een tik erop laat die horen en zien. Zo vaak als het kind wil.
func test_twee_klanken_na_elkaar() -> void:
	await _bij_zee()
	var af := _start(r.snuit.bind("keel_haa_dik", {"klank": "klank_haa_dik", "naast": "keel_haa"}))
	await _wacht(func() -> bool: return af[1], "ze doet de diepe voor")
	var s := r.groot as Snuit
	waar(Rect2(Vector2.ZERO, s.size).encloses(s.kaartje()) and s.kaartje().size.x >= 48.0, "het kaartje past")
	for q: Array in [["keel_haa", "klank_haa"], ["keel_haa_dik", "klank_haa_dik"]]:
		zinnen.clear()
		await _wacht(func() -> bool: return not s._bezig, "klaar")
		_tik(s.global_position + s.kaartje().get_center())
		await _wacht(func() -> bool: return q[1] in zinnen, "en nu %s" % q[1])
		gelijk(s.wat, q[0], "met het goede plaatje")
	zinnen.clear()
	await _wacht(func() -> bool: return not s._bezig, "klaar")
	_tik(s.global_position + s.size * 0.5)
	await _wacht(func() -> bool: return "klank_haa_dik" in zinnen, "een tik op haar snuit: dezelfde nog eens")
	r.snuit_weg()
	await _eind()

## «Pak het maar!» zegt Stip, en dan tikt een kind. Het lichtje wipt van de letter af en komt terug: zo ziet het dat het eraf kan. (Een speler tikte er precies op, en er gebeurde niets.)
func test_een_tik_laat_zien_dat_het_eraf_kan() -> void:
	await _bij_zee()
	var af := _start(r.lichtje_los.bind("nahl", 1, HOE))
	await _wacht(func() -> bool: return _los() != null and _los().licht.licht.ligt(), "los")
	var plek := _los().licht.plek()
	_tik(plek)
	var ver := [0.0]
	for i in 25:                                             # meteen, en niet pas als het lichtje na twaalf tellen vanzelf wijst
		await _s(0.05)
		ver[0] = maxf(ver[0], _los().licht.plek().distance_to(plek))
	waar(ver[0] > 40.0, "het wipt eraf: %.0f" % ver[0])
	await _wacht(func() -> bool: return _los().licht.plek().distance_to(plek) < 12.0, "en komt terug")
	gelijk([af[1], _los().viel], [false, ""], "een tik is nog geen keus")
	await _sleep(Vector2(180, 420))
	await _wacht(func() -> bool: return af[1], "verder")
	await _eind()

## Een kind dat er alleen op tikt, zo vaak als het wil, zit ook niet vast.
func test_alleen_maar_tikken() -> void:
	await _bij_zee()
	var af := _start(r.lichtje_los.bind("nahl", 1, HOE))
	await _wacht(func() -> bool: return _los() != null, "los")
	var keer := [0]
	await _wacht(func() -> bool:
		if not af[1] and _los() != null and _los().viel == "" and _los().licht.licht.ligt():
			keer[0] += 1
			_tik(_los().licht.plek())
		return af[1], "verder")
	waar(keer[0] < 12, "na %d tikken" % keer[0])
	await _eind()

func test_weglopen() -> void:
	await _bij_zee()
	var af := _start(r.lichtje_los.bind("nahl", 1, HOE))
	await _wacht(func() -> bool: return _los() != null, "los")
	Hoofd.nu.stop_verhaal()
	await _wacht(func() -> bool: return af[1], "klaar")
	await _eind()
