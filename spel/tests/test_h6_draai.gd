# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## De tablet draait precies terwijl er in hoofdstukje 6 iets vaart, springt, veegt of kruipt. Even later ligt alles goed, en het verhaal gaat door.

const RECHTOP := Vector2i(540, 720)
const OP_ZIJN_KANT := Vector2i(480, 640)
const VIER := ["baa", "alif", "noen", "raa"]
const DRIE := {"noera": {"plek": "heuvel", "staplek": "noera_muur"}, "yara": {"plek": "heuvel", "staplek": "yara_muur"}, "rana": {"plek": "heuvel", "staplek": "rana_muur"}, "nabil": {"plek": "kade", "staplek": "nabil_kruk", "plaat": "nabil@kruk"}}
const TOT := ["boot_1", "noen", "raa", "koffer", "boot_2", "hut", "rana"]

func _tik_op(wat: String) -> void:
	if not wat.begins_with("bootje:"): return super(wat)
	if h.regie.vlakken().has(wat): _tik(h.regie.wereld.get_global_transform() * h.regie.vlakken()[wat].get_center())

## Draait nu, en kijkt daarna of alles ligt waar de regie het zou leggen.
func _draai(wat: String) -> void:
	var r: Regie = h.regie
	_vaart(0.5)
	_vp.size = OP_ZIJN_KANT if _vp.size == RECHTOP else RECHTOP
	await _s(1.0)
	_vaart(SNEL)
	var ligt := func() -> Array: return ([r.paneel, r.vlak, r.bord, r.stip, r.plank, r.toeter_in_beeld()].filter(func(n: Variant) -> bool: return is_instance_valid(n))
		.map(func(n: CanvasItem) -> Array: return [n.get_class(), n.get("position"), n.get("scale")])) + [r.wereld.position]
	var nu: Array = ligt.call()
	r._leg()
	gelijk(nu, ligt.call(), "gedraaid terwijl %s" % wat)
	var beeld := Rect2(Vector2.ZERO, r.wereld.size).grow(1.0)
	waar(beeld.encloses(r.paneel.get_global_rect()), "gedraaid terwijl %s: de balk is in beeld" % wat)

func test_draaien_op_de_kade() -> void:
	await _in(6, {}, RECHTOP)
	if await _tot("boot_1", "zelf"): await _draai("de bootjes van dichtbij te zien zijn")
	if await _tot("boot_1", "schrijf"): await _draai("het kind onder de zeilen schrijft")
	if await _wacht(func() -> bool:
			var r: Regie = h.regie
			if r._wacht["soort"] == "schrijf" and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
			return r.wereld.dier("yara") != null, "de zusjes springen aan wal"): await _draai("de zusjes in de lucht hangen")
	await _tot("koffer", "tik")
	await _eind()

func test_draaien_op_de_heuvel() -> void:
	await _in(6, {"af": TOT, "plek": "heuvel", "tas": ["kwast", "briefje", "koffer"], "thuis": VIER, "dieren": DRIE, "dicht": {"tuin": ["dicht_eerst_het_bord"]}}, RECHTOP)
	var r: Regie = h.regie
	if await _tot("raam", "schrijf"): await _draai("het kind op het raam veegt")
	if await _tot("raam", "zelf"): await _draai("Taa achter het raam zijn naam zegt")
	if await _tot("tak", "zelf"): await _draai("Waaw naast de bes hangt")
	if await _tot("toeter", "schrijf"): await _draai("het kind de krul op het leitje schrijft")
	if await _tot("bord", "schrijf"): await _draai("het kind in het bord schrijft")
	if await _tot("thee", "tik"):
		await _draai("de tuinman je een glas voorhoudt")
		waar(Rect2(0.0, 0.0, r.wereld.size.x, r.paneel.position.y).has_point(r.wereld.op_scherm(r.wereld.dier("tuinman").vlak().get_center())), "de tuinman is in beeld")
	await _tot("klaar")
	await _eind()
