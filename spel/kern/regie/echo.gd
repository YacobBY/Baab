# SPDX-License-Identifier: GPL-3.0-or-later
class_name Echo
extends RefCounted
## De berg praat terug (docs/VERHAAL-5.md, hoofdstukje 2): wat het spel net in het Arabisch zei komt nog twee keer, steeds later en zachter, met kringen in de lucht.
##   await r.echo("woord_manaara")                     bij "luiden"."berg" in <plek>.json, of {"bij": "toren"}: bij dat ding
##   r.grapjes["berg"] = r.berg_zegt_na                een tik op de berg: het laatste Arabisch dat het spel zei
## Alleen wat het spel zelf zei. De stem van het kind wordt nergens bewaard, en klinkt hier dus nooit.

const DB := [-8.0, -15.0]
const NA := [0.35, 0.55]               ## s stil ervoor

static func zeg(r: Regie, id: String, hoe := {}) -> void:
	if r.gestopt or id == "": return
	await r.tot(func() -> bool: return r._vrij())
	for i in 2:
		await r.pauze(NA[i])
		if r.gestopt: return
		_kring(r, str(hoe.get("bij", "")), i)
		if not await r.klank(id, true, DB[i]): return

static func _kring(r: Regie, bij: String, i: int) -> void:
	if not r.op_plek() or Hoofd.rust: return
	var p := Vector2(135, 60)
	if bij != "" and not r.wereld.ding(bij).is_empty(): p = r.wereld.van_scherm(r.wereld.ding_vlak(bij).get_center())
	elif r.kade.get("luiden", {}).has("berg"): p = Vector2(r.kade["luiden"]["berg"][0], r.kade["luiden"]["berg"][1])
	var k := Kring.new()
	k.position = p
	k.sterk = 1.0 - i * 0.4
	k.z_index = 3000
	r.wereld.toneel().add_child(k)

class Kring extends Node2D:
	var sterk := 1.0
	var _t := 0.0
	func _process(dt: float) -> void:
		_t += dt
		if _t > 1.5: queue_free()
		queue_redraw()
	func _draw() -> void: for i in 3:
		var t := _t - i * 0.2
		if t > 0.0 and t < 1.0: draw_arc(Vector2.ZERO, 6.0 + t * 30.0, 0.0, TAU, 32, Color(1.0, 0.97, 0.84, (1.0 - t) * 0.8 * sterk), 2.0)
