# SPDX-License-Identifier: GPL-3.0-or-later
class_name H32Echt
extends Echtproef
## Een kind dat hoofdstukje 32 in echte tijd speelt, en ook met de spelletjes kan omgaan: het tikt op een snuit, en rijdt bij de druppels met zijn vinger de plank heen en weer.

var _snuiten := {}
func _tik_op(wat: String) -> void:
	var g: Variant = h.regie.groot
	if not is_instance_valid(g) or not g is DruppelVang and not g is TweeSnuit and not g is GatVlak: return super(wat)
	if g is TweeSnuit and _snuiten.get(g.get_instance_id(), 0) < 3:      # drie keer, en dan vindt dit kind het genoeg
		_snuiten[g.get_instance_id()] = int(_snuiten.get(g.get_instance_id(), 0)) + 1
		_tik(g.get_global_rect().get_center() + Vector2(g.size.x * 0.25, 0.0))

## Zoals altijd, met de druppels ertussen: daar tikt een kind veel vaker dan acht keer.
func _tot(tot: String, soort := "", elke := Callable()) -> bool:
	var stukken := H32Stand.RIJ + ["klaar"]
	if tot in stukken and stukken.find(tot) > stukken.find("druppels") and not h.regie.is_af("druppels"):
		if not await super("druppels", "", elke): return false
		if not await _vangt(elke): return false
	return await super(tot, soort, elke)

func _vangt(elke := Callable()) -> bool:
	var r: Regie = h.regie
	var laatst := Time.get_ticks_msec() + GENOEG
	var nr := -1
	while Time.get_ticks_msec() < laatst:
		if r._stap != "druppels" or r.is_af("druppels"): return true
		if elke.is_valid(): elke.call(r)
		if r._wacht["wat"] == "plank" and r.wachten.wacht_nu and r.groot == null and r.wachten._raak == null: _tik_op("plank")
		if r.groot is DruppelVang and r.groot.hangt() and r.groot.nr != nr and r.groot._druppel["t"] > 0.8:
			nr = r.groot.nr
			await _rijd(r.groot, nr % 3 == 1)
		await _beeld()
	_komt_niet("de druppels")
	return false

## De vinger pakt de plank, rijdt het glas of de trommel onder de druppel, en laat los.
func _rijd(v: DruppelVang, dik: bool) -> void:
	var van := v.vlak_plank().get_center()
	var dx: float = (v._druppel["x"] - (DruppelVang.TROMMEL if dik else DruppelVang.GLAS) - v._plank) * PixelVak.PX
	if absf(dx) < 12.0: return _tik((v.vlak_trommel() if dik else v.vlak_glas()).get_center())
	if _duim != Vector2.INF:                                 # met een duim op het glas zou die de plank vasthouden
		_vinger(0, _duim, false)
		_duim = Vector2.INF
	_vinger(1, van, true)
	for k in 6:
		var e := InputEventScreenDrag.new()
		e.index = 1
		e.position = van + Vector2(dx * (k + 1) / 6.0, 0.0)
		_vp.push_input(e, true)
		await _s(0.05)
		if not is_instance_valid(v): return
	_vinger(1, van + Vector2(dx, 0.0), false)
