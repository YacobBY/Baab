# SPDX-License-Identifier: GPL-3.0-or-later
extends Tuinproef
## Eerst staan de letters los op het bord, dan stappen ze in het woord (r.stap_in_het_woord in kern/regie/tuinwerk.gd).

func test_jad() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640), Vector2i(390, 844)]:
		var r := await _tuin(maat, 10)
		Staat.gegevens["thuis"] = Staat.BEGIN[10]["thuis"].duplicate()
		r.paneel.leg()
		var af: Variant = await _kind(r, r.stap_in_het_woord.bind("jad", {"wie": ["tas", "er"], "zinnen": [["jaa_maakt_zich_smal"], ["jaa_geeft_daal_een_hand"]]}))
		gelijk([af, _gezegd], [true, ["jaa_maakt_zich_smal", "jaa_geeft_daal_een_hand"]], "bij elke stap een zin")
		gelijk([r.bord.woord, r.bord.stand()["standen"], r.vlak], ["jad", ["goud", "goud"], null], "het bord is af")
		gelijk(r.bord.get_children().filter(func(n: Node) -> bool: return n is TuinInstap.Instap and not n.is_queued_for_deletion()).size(), 0, "en er hangt niets meer overheen")
		waar(r.bord._pijl.position.x > 0.0, "de groene pijl is er weer")
		waar(await _kind(r, r.lees.bind("jad", false)) != "", "en het is te lezen")
		await _weg()

## Elke letter blijft op het bord, los en in het woord, op elke maat; hun lichtjes gaan mee, en ze komen precies uit waar het bord ze straks tekent.
func test_waar_ze_staan() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(768, 1024)]:
		var r := await _tuin(maat, 10)
		for woord: String in ["jad", "noer", "daar"]:
			r.sluit_bord()
			r.toon_bord(woord, [])
			var w := Woorden.woord(woord)
			var n := TuinInstap.Instap.new()
			n.zet(r.bord, w)
			var binnen := Rect2(Vector2.ZERO, r.bord.size / PixelVak.PX).grow(-Bord.LIJST)
			var ls: Array = w["letters"]
			for i in ls.size():
				var hier := Schrijver.kader([n._l[i]["van"]] + ([n._l[i]["lvan"]] if not n._l[i]["lvan"].is_empty() else [])).grow(n._l[i]["r0"])
				waar(binnen.encloses(hier), "%s %d: los op het bord: %s in %s" % [woord, i, hier, binnen])
				var daar := Schrijver.kader([n._l[i]["naar"]]).get_center() * PixelVak.PX
				waar(r.bord._vlak(i).grow(12.0).has_point(daar), "%s %d: in het woord: %s in %s" % [woord, i, daar, r.bord._vlak(i)])
				gelijk(n._l[i]["lvan"].size(), n._l[i]["lnaar"].size(), "%s %d: zoveel lichtjes" % [woord, i])
			for i in ls.size() - 1: waar(n._l[i]["van"][32].x > n._l[i + 1]["van"][32].x, "%s: van rechts naar links" % woord)
			n.free()
		await _weg()

func test_stoppen_middenin() -> void:
	var r := await _tuin()
	var uit := _start(r.stap_in_het_woord.bind("jad", {"wie": ["tas", "er"], "zinnen": [["jaa_maakt_zich_smal"]]}))
	await beelden(3)
	Hoofd.nu.stop_verhaal()
	await beelden(6)
	gelijk(uit, [false, true], "gestopt")
	ruim_op()
