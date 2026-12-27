# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Een echte tik op de dichte poort, overal waar een kind haar raakt: ze rammelt, er valt een straal zon op je neus, en Stip zegt waarom ze dicht is. En op haar bord slapen de letters nog.

const STAAT := {"af": ["begin"], "plek": "strandpoort", "dicht": {"strand": []}, "dieren": {"baba": {"plek": "strandpoort", "staplek": "baba", "houding": "zit"}, "nabil": {"plek": "strandpoort", "staplek": "nabil"}}}

func test_de_poort_rammelt() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640)]:
		_met_microfoon("goed")
		await _in(16, STAAT, maat)
		var r: Regie = h.regie
		if await _wacht(func() -> bool: return r.wachten.wacht_nu, "het verhaal wacht op de pan"):
			for px: Vector2 in [Vector2(119, 200), Vector2(100, 175), Vector2(119, 118)]:
				zinnen.clear()
				r._zei_bij.clear()
				_tik(r.wereld.get_global_transform() * r.wereld.op_scherm(px))
				var straal := [false]
				await _wacht(func() -> bool:
					straal[0] = straal[0] or px.y < 140.0 or r.wereld.toneel().get_children().any(func(n: Node) -> bool: return n is ColorRect)
					return straal[0] and ("die_slapen_nog" if px.y < 140.0 else "dicht_eerst_het_bord") in zinnen, "%s: een tik op %s" % [maat, px])
				await _wacht(func() -> bool: return r._spreekt == "", "Stip is uitgepraat")
		await _eind()
