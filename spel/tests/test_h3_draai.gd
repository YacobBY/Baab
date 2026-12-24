# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## De tablet draait precies terwijl er in hoofdstukje 3 iets schuift, vliegt of glijdt. Even later ligt alles goed, en het verhaal gaat door.

const RECHTOP := Vector2i(540, 720)
const OP_ZIJN_KANT := Vector2i(480, 640)
const VIER := ["baa", "alif", "noen", "raa"]
const DIEREN := {"baba": {"plek": "werkplaats", "staplek": "baba"}, "rana": {"plek": "werkplaats", "staplek": "rana_trap"}, "nabil": {"plek": "kade", "staplek": "nabil_kruk", "plaat": "nabil@kruk"}}
const HAAL := ["binnen", "wand", "rana", "leuning", "raa", "ding", "fluistert", "fornuis", "lijstje"]

## Draait nu, en kijkt daarna of alles ligt waar de regie het zou leggen.
func _draai(wat: String) -> void:
	var r: Regie = h.regie
	_vaart(0.5)
	_vp.size = OP_ZIJN_KANT if _vp.size == RECHTOP else RECHTOP
	await _s(1.0)
	_vaart(SNEL)
	var ligt := func() -> Array: return ([r.paneel, r.vlak, r.bord, r.stip, r.plank].filter(func(n: Variant) -> bool: return is_instance_valid(n))
		.map(func(n: CanvasItem) -> Array: return [n.get_class(), n.get("position"), n.get("scale")])) + [r.wereld.position]
	var nu: Array = ligt.call()
	r._leg()
	gelijk(nu, ligt.call(), "gedraaid terwijl %s" % wat)
	var beeld := Rect2(Vector2.ZERO, r.wereld.size).grow(1.0)
	waar(beeld.encloses(r.paneel.get_global_rect()), "gedraaid terwijl %s: de balk is in beeld" % wat)
	if r.figuur != null and is_instance_valid(r.figuur): waar(beeld.has_point(r.wereld.op_scherm(r.figuur.position)), "gedraaid terwijl %s: de letter is in beeld" % wat)

func test_draaien_bij_de_letters() -> void:
	await _in(3, {"af": ["binnen"], "plek": "werkplaats", "dieren": {"baba": DIEREN["baba"]}}, RECHTOP)
	var r: Regie = h.regie
	if await _tot("wand", "zelf"): await _draai("de letter van je tas groot in beeld staat")
	if await _tot("wand", "schrijf"): await _draai("het kind in de lucht schrijft")
	if await _tot("rana_kast") and await _wacht(func() -> bool: return r.wereld.dier("rana") != null and r.wereld.dier("rana").houding == "glijdt", "Rana glijdt"): await _draai("Rana glijdt")
	if await _tot("leuning", "zelf"):
		await _draai("Raa zijn naam zegt")
		if await _wacht(func() -> bool: return r.wereld.dier("rana").houding == "glijdt", "ze glijden samen"): await _draai("Raa achter Rana aan glijdt")
	if await _tot("raa_gieten", "schrijf"): await _draai("het kind Raa giet")
	await _tot("fluistert", "tik")
	await _eind()

func test_draaien_bij_het_halen() -> void:
	await _in(3, {"af": HAAL + ["ketel"], "plek": "plein", "tas": ["thee", "kwast", "ketel"], "thuis": VIER, "dieren": DIEREN, "beelden": {"werkplaats/ketel": [""]}}, RECHTOP)
	var r: Regie = h.regie
	if await _tot("water", "tik"):
		_tik_op("fontein")
		if await _wacht(func() -> bool: return not "ketel" in Staat.tas, "de ketel hangt onder de straal"): await _draai("de ketel volloopt")
	if await _tot("lucifers", "zelf"): await _draai("de bootjes van dichtbij te zien zijn")
	if await _tot("lucifers", "schrijf"): await _draai("het kind onder de zeilen schrijft")
	if await _wacht(func() -> bool:
			if r._wacht["soort"] == "schrijf" and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
			return r.wereld.dier("nabil").houding == "pakt", "Nabil tilt de doos"): await _draai("Nabil de doos tilt")
	if await _tot("thee", "tik"): gelijk(Staat.tas, ["thee", "kwast", "ketel_vol", "lucifers"], "er is niets kwijt")
	await _tot("klaar")
	await _eind()
