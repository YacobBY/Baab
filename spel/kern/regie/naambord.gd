# SPDX-License-Identifier: GPL-3.0-or-later
class_name Naambord
extends RefCounted
## De naam van een dier dat een letter is (docs/ONTWERP.md, "Drie dieren die een letter zijn"). De regie roept het aan:
##   r.naamdier("tuinhuis/dana", "daanaa", "dana_naam")     een tik op dat ding: Stip zegt zijn naam. Nog een tik binnen acht tellen: het bordje. Zet dit waar je ook r.grapjes zet
##   await r.naambordje("daanaa", "tuinhuis/dana")          het bordje zelf: naast het ding, het leest zichzelf voor (letters, stukjes, woord), en na vijf tellen is het weg
## Het hangt er alleen als het kind alle letters van de naam kent, en alleen als het verhaal op het kind wacht. Gaat dat verder, dan is het bordje meteen weg.

const TWEEDE_S := 8.0
const BLIJFT_S := 5.0
const LOS := 10.0                      ## eenheden tussen het dier en het bordje

var r: Regie
var bordje: Naambordje                 ## dat nu hangt
var _dieren := {}                      ## "tuinhuis/dana" -> [woord, zin]
var _tikte := {}                       ## en wanneer het kind er het laatst op tikte (s)

func _init(regie: Regie) -> void: r = regie

func dier(ding: String, woord: String, zin: String) -> void: _dieren[ding] = [woord, zin]

static func kent(woord: String) -> bool:
	var w := Woorden.woord(woord)
	return not w.is_empty() and w["letters"].all(func(l: Dictionary) -> bool: return Staat.is_thuis(str(l["wie"])))

## Een tik op een ding. true = dat was zo'n dier, en het is afgehandeld.
func getikt(id: String) -> bool:
	var ding := r.reis.plek + "/" + id
	if not _dieren.has(ding): return false
	return tik_op(ding)

## Hetzelfde voor wie los op de plek staat (Qamar, verhaal 6): r.naambord.dier("steiger/ooievaar", "qamar", ""), en dan bij een tik r.naambord.tik_op("steiger/ooievaar"). Zonder zin doet het
## hoofdstukje zelf iets bij de eerste tik. true = nu komt het bordje.
func tik_op(ding: String) -> bool:
	var nu := Time.get_ticks_msec() / 1000.0
	var weer := nu - float(_tikte.get(ding, -INF)) < TWEEDE_S
	if r.les() or r._wacht["soort"] in ["roep", "zelf", "schrijf"] or hangt(): return true
	if weer and kent(_dieren[ding][0]) and r.wachten.wacht_nu:
		_tikte.erase(ding)
		toon(_dieren[ding][0], ding)
		return true
	_tikte[ding] = nu
	if _dieren[ding][1] != "": r.tussendoor([_dieren[ding][1]])
	return _dieren[ding][1] != ""

func hangt() -> bool: return bordje != null and is_instance_valid(bordje) and not bordje.is_queued_for_deletion()

func toon(woord: String, ding: String) -> void:
	if not r.op_plek() or hangt() or r.les() or not kent(woord) or not _staat_er(ding): return
	await r.tot(func() -> bool: return r._spreekt == "" and not r._bord_praat, 6.0)      # zijn naam klinkt nog: eerst uitpraten
	if not _mag(r.wereld) or hangt() or r.les() or not _staat_er(ding): return
	var w := r.wereld
	var b := Naambordje.new()
	bordje = b
	b.tikbaar = false                                        # een tik erop is een tik ernaast: het kind hoeft hier niets
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.ondertitel = str(Staat.instelling("ondertitel", "hokjes"))
	r._boven.add_child(b)
	b.size = Naambordje.voor(Woorden.woord(woord), w.veilig().size.x - 16.0)
	b.zet(woord, Woorden.woord(woord)["letters"].map(func(_l: Dictionary) -> String: return "goud"))
	b.position = _plaats(w, ding, b.size)
	b.praat.connect(func(ja: bool) -> void:
		r._bord_praat = ja
		if ja: Oor.stop())
	b.zegt.connect(func(latijn: String) -> void:
		if latijn == "": return
		r.praten.kop_van_stip()
		r.paneel.zeg_klank(latijn))
	r._kom_op(b)
	var klaar := [false]
	var lees := func() -> void:
		await r.pauze(0.4)
		if is_instance_valid(b): await b.lees_voor(["namen", "stukjes", "woord"])
		await r.pauze(BLIJFT_S)
		klaar[0] = true
	lees.call()
	while not klaar[0] and is_instance_valid(b) and _mag(w):
		r._stil = 0.0                                        # het kind luistert: het verhaal gaat er niet vanzelf doorheen
		b.position = _plaats(w, ding, b.size)                # draait het kind zijn toestel, of schuift het beeld, dan blijft het bij het dier
		await r.get_tree().process_frame
	_weg(b)
	if not r.gestopt: r._stil = 0.0                          # het kind luisterde: Stip hoeft niet meteen te helpen

func _mag(w: Variant) -> bool: return not r.gestopt and is_instance_valid(w) and w == r.wereld and r.wachten.wacht_nu and r.wachten._raak == null and r.wachten._door == ""

func _staat_er(ding: String) -> bool:
	if r.wereld.dier(ding.get_slice("/", 1)) != null: return ding.get_slice("/", 0) == r.reis.plek
	var d: Dictionary = r.wereld.ding(ding)
	return ding.get_slice("/", 0) == r.reis.plek and not d.is_empty() and not d.get("weg", false)

func _weg(b: Variant) -> void:
	if not is_instance_valid(b): return
	b.stop_voorlezen()
	r._bord_praat = false
	if b == bordje: bordje = null
	if Hoofd.rust:
		b.queue_free()
		return
	var t: Tween = b.create_tween()
	t.tween_property(b, "modulate:a", 0.0, 0.2)
	t.tween_callback(b.queue_free)

## Boven het dier, of eronder, of ernaast: waar het hem het minst bedekt. En altijd helemaal tussen de bovenrand en de balk.
func _plaats(w: Scherm, ding: String, maat: Vector2) -> Vector2:
	var dier_: Node2D = w.dier(ding.get_slice("/", 1))
	var d: Rect2 = w.ding_vlak(ding.get_slice("/", 1)) if dier_ == null else Rect2(w.op_scherm(dier_.vlak().position), dier_.vlak().size * w.maat())
	var v: Rect2 = w.veilig()
	var vak := Rect2(v.position + Vector2(8, 8), Vector2(v.size.x - 16.0, r.paneel.position.y - v.position.y - 16.0) - maat)
	var c := d.get_center() - maat * 0.5
	var best := Vector2.INF
	var erop := INF
	for p: Vector2 in [Vector2(c.x, d.position.y - maat.y - LOS), Vector2(c.x, d.end.y + LOS), Vector2(d.position.x - maat.x - LOS, c.y), Vector2(d.end.x + LOS, c.y)]:
		var hier := p.clamp(vak.position, vak.position + vak.size.max(Vector2.ZERO)).round()
		var raakt := Rect2(hier, maat).intersection(d).get_area()
		if raakt < erop - 1.0:
			erop = raakt
			best = hier
	return best
