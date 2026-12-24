# SPDX-License-Identifier: GPL-3.0-or-later
extends Toneelproef
## Een stuk dat begint met een tik op een zeilbootje (`bootje:alif`): dat bootje staat onder `knoppen`, zoals alles waar het verhaal op wacht, en een vinger erop is genoeg.

func test_een_bootje_om_op_te_tikken() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(540, 720)]:
		var r := await _toneel(maat)
		r.plekken = {"kade": func() -> void: pass}
		for l: String in ["alif", "noen"]: r.zet_bootje(l, "kussens", ["alif", "noen"].find(l), false)
		gelijk(r.vlakken(), {}, "er wacht nog niets op een bootje")
		var op := [""]
		var stuk := func() -> void: await r.taken([r.taak("boot", "kade", "bootje:alif", func() -> void: op[0] = r.wachten._op)])
		stuk.call()
		await beelden(3)
		gelijk([r.stand()["wacht"], r.vlakken().keys()], [{"soort": "tik", "wat": "bootje:alif"}, ["bootje:alif"]], "het verhaal wacht op Alif, en niet op Noen")
		var v: Rect2 = r.vlakken()["bootje:alif"]
		waar(Hoofd.nu.stand()["knoppen"].has("bootje:alif"), "de proefspeler ziet het")
		waar(v.size.x >= 48.0 and v.size.y >= 48.0 and Rect2(0, 0, maat.x, r.paneel.position.y).encloses(v), "groot genoeg voor een vinger, en in beeld: %s" % v)
		waar(v.has_point(r.wereld.op_scherm(r.bootjes[0].zeil())), "en het ligt om zijn zeil heen")
		r.wereld.tik(r.wereld.op_scherm(r.bootjes[1].zeil()))
		await beelden(3)
		gelijk(op[0], "", "een tik op Noen telt niet")
		r.wereld.tik(v.get_center())
		await beelden(3)
		gelijk([op[0], r.vlakken()], ["alif", {}], "een tik op Alif wel")
		await _weg()
