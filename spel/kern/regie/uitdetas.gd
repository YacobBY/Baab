# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Twee kleine spelstukken van verhaal 3 (docs/VERHAAL-3.md, "Spelstukken"). Hoort bij de regie; een hoofdstukje gebruikt `r`:
##   await r.bord_uit_de_tas("deksel", "laa")       het deksel (of het bord van de leeuw) hupt uit je tas en wordt een groot bord, klaar om te lezen: r.lees("laa", false)
##   await r.bord_in_de_tas()                       en weer terug. Zonder dit gaat het bord gewoon dicht, met r.sluit_bord()
##   await r.ding_zegt("koektrommel", "laa")        een ding zegt zijn eigen woord: het schudt, het woord klinkt en staat in de ballon. Er komt geen bord bij
##   r.grapjes["koektrommel"] = r.ding_zegt.bind("koektrommel", "laa")      zo vaak als het kind erop tikt

const VLUCHT_S := 0.5
var r: Regie
var _ding := ""                        ## dit ligt nu groot voor het kind
var _zegt := false

func _init(regie: Regie) -> void: r = regie

## false = gestopt. Zit het niet in de tas (wie een hoofdstukje oversloeg), dan komt het bord gewoon.
func eruit(ding: String, woord: String, standen: Array = []) -> bool:
	if r.gestopt: return false
	_ding = ding
	r.sluit_bord()
	await _vlieg(ding, true)
	if r.gestopt: return false
	r.toon_bord(woord, standen if not standen.is_empty() else Woorden.woord(woord)["letters"].map(func(_l: Dictionary) -> String: return "goud"))
	await r.pauze(0.35)
	return not r.gestopt

func erin() -> void:
	if r.gestopt or r.bord == null or not is_instance_valid(r.bord): return
	r.sluit_bord()
	await _vlieg(_ding, false)
	if not r.gestopt and _ding in Staat.tas: r.paneel.hup("tas/" + _ding)
	_ding = ""

func _vlieg(ding: String, eruit_: bool) -> void:
	var vak: Control = r.paneel.vakje("tas/" + ding)
	if vak == null: return
	r.hoor("zwiep")
	if Hoofd.rust: return
	r.paneel.hup("tas/" + ding)
	var p := Platen.plaat("spul", "tas/" + ding)
	var s := Sprite2D.new()
	s.texture = p.tex
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r._boven.add_child(s)
	var hier := vak.get_global_rect().get_center()
	var daar := Vector2(r.wereld.veilig().get_center().x, r.paneel.position.y * 0.42)
	var groot := Regie.maat_bord(r.wereld.veilig(), r.paneel).x / maxf(1.0, s.texture.get_width())
	var t := s.create_tween()
	t.tween_method(func(d: float) -> void:
		s.global_position = hier.lerp(daar, d) - Vector2(0.0, 60.0 * sin(d * PI))
		s.scale = Vector2.ONE * lerpf(PixelVak.PX, groot, d * d)
		s.modulate.a = 1.0 - smoothstep(0.75, 1.0, d) * 0.7, 0.0 if eruit_ else 1.0, 1.0 if eruit_ else 0.0, VLUCHT_S).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	await r.tot(func() -> bool: return not t.is_running(), 1.2)
	if is_instance_valid(s): s.queue_free()

## Een tik terwijl het nog praat telt niet: dan hoor je niet drie keer nee achter elkaar aan komen.
func zegt(ding: String, woord: String) -> void:
	r._zei_bij.erase(ding)
	if not r.op_plek() or _zegt or r.les(): return
	_zegt = true
	r.grapje(ding)
	if await r.bordwerk()._klinkt("woord_" + woord, Bord._met_vraag(Woorden.woord(woord))): r._zei_bij.erase(ding)
	_zegt = false
