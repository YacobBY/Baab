# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## De letters die in hoofdstukje 24 tevoorschijn komen staan op elk scherm helemaal in beeld als het kind ze mag roepen: Faa bij de slurf, en Taa op de tafel. En de slapende Taa is nog een letter: je ziet het gat in zijn rondje.

const BAKKER := {"plek": "bakkerij", "staplek": "bakker"}
const TOT := ["begin", "dhaal", "lekker", "strooien", "fff", "kist", "pet"]

func _staat_erin(wie: String, maat: Vector2i) -> void:
	var r: Regie = h.regie
	if not is_instance_valid(r.figuur) or r.figuur.letter != wie: return fout("%s: %s is er niet" % [maat, wie])
	for i in 200: if not _beeld_ligt_stil(r.wereld): await _beeld()
	var q: Rect2 = r.figuur.ruimte()
	var hier := Rect2(r.wereld.op_scherm(r.figuur.position + q.position * r.figuur.scale), Vector2.ZERO).expand(r.wereld.op_scherm(r.figuur.position + q.end * r.figuur.scale))
	waar(Rect2(0, 0, r.wereld.size.x, r.paneel.position.y).grow(1.0).encloses(hier), "%s: %s staat helemaal in beeld: %s boven %s" % [maat, wie, hier, r.paneel.position.y])

func test_faa_en_taa() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]:
		_met_microfoon("goed")
		await _in(24, {"af": TOT, "plek": "bakkerij", "dicht": {"bakker": []}, "beelden": {"bakkerij/kist": ["kist#open", false], "bakkerij/pet": ["pet", true]}, "dieren": {"bakker": BAKKER, "nabil": {"plek": "bakkerij", "staplek": "nabil_kist", "plaat": "nabil@broodkist"}}}, maat)
		if await _tot("slurf", "roep"): await _staat_erin("faa", maat)
		await _eind()
		_met_microfoon("goed")
		await _in(24, {"af": TOT + ["slurf", "faa", "bord", "fie", "fiel"], "plek": "bakkerij", "dicht": {"bakker": []}, "thuis": Staat.BEGIN[25]["thuis"], "beelden": {"bakkerij/kist": ["kist#toe", false]}, "dieren": {"bakker": BAKKER, "nabil": {"plek": "bakkerij", "staplek": "nabil", "plaat": "nabil"}}}, maat)
		if await _tot("moe", "roep"): await _staat_erin("taa", maat)
		await _eind()
