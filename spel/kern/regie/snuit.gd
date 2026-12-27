# SPDX-License-Identifier: GPL-3.0-or-later
class_name Snuit
extends Control
## Stips snuit groot in beeld, om voor te doen hoe je een klank maakt (docs/VERHAAL-4.md, "Zo gaat Thaa"). In verhaal 5 en 6 komt hij terug met een andere mond.
##   await r.snuit("th", {"tong": ["steek_je_tong_uit"], "blaast": ["en_nu_blazen"], "klank": "klank_thaa"})
##                       hij komt, wacht even op een tik (na vier tellen gaat het vanzelf), Stip doet het voor en zegt het erbij, en dan klinkt de klank
##   r.snuit_weg()
##   r.snuit("keel_haa_dik", {..., "klank": "klank_haa_dik", "naast": "keel_haa"})      (verhaal 6) ernaast hangt een kaartje met de letter die er zo op lijkt. Een tik daarop, en ze doet die
##                       voor, met "klank_haa"; op het kaartje staat dan de andere. Zo hoort en ziet het kind ze na elkaar, zo vaak als het wil
##       "wacht": 0.6                    zo lang wacht hij op die eerste tik (staat er al een snuit, dan hoeft het kind niet nog eens te wachten)
##   "meteen": true      hij wacht eerst niet op een tik: wat Stip net zei ging hier al over
##   await r.groot.heen_en_weer()      (verhaal 6) het kaartje wipt, en het kind tikt heen en weer tussen de twee klanken, zo vaak als het wil. Tikt het niet, dan doet ze ze een keer om en om voor.
##                       Drie tellen niets, en het verhaal gaat verder, met de letter waar het om gaat weer in beeld
## Zolang hij er staat doet ze het bij elke tik nog eens, met de klank. `wat` = hoe de beelden heten in beeld/spul: snuit/th_rust, snuit/th_0 (haar mond staat goed), en snuit/th_1 en th_2 om de
## beurt (er waait lucht langs).

const TIK_NA := 4.0                    ## s: zo lang wacht hij op een tik
const WAAIT_S := 0.13                  ## s per beeld van de lucht
const BLAAST_S := 1.3                  ## s: zo lang blaast ze
const VERDER_S := 3.0                  ## s: tikt het kind zo lang niet meer, dan gaat het verhaal verder
const WENK_S := 1.4                    ## s: zo vaak wipt het kaartje zolang er nog niet op getikt is

var r: Regie
var wat := "th"
var _klank := ""
var _naast := ""                       ## het andere plaatje, waar het kind ook op mag tikken
var _beeld := "rust"
var _blaast := false
var _bezig := true                     ## ze doet het net voor: een tik telt dan niet
var _tikte := false
var gedaan := 0                        ## zo vaak deed ze het al voor
var _ruilde := false                   ## het kind tikte op het kaartje
var _stil := 0.0
var _wip := 0.0
var _t := 0.0

static func toon(regie: Regie, wat_: String, hoe := {}) -> void:
	if not regie.op_plek(): return
	regie.snuit_weg()
	var s := Snuit.new()
	s.r = regie
	s.wat = wat_
	s._klank = str(hoe.get("klank", ""))
	s._naast = str(hoe.get("naast", ""))
	regie.groot = s
	regie._boven.add_child(s)
	s._leg()
	regie.wereld.resized.connect(s._leg)
	regie._kom_op(s)
	await s._stelt_zich_voor(hoe)

func _stelt_zich_voor(hoe: Dictionary) -> void:
	var hij := [self]
	if not hoe.get("meteen", false):
		r._zet_wacht("tik", "snuit")
		await r.tot(func() -> bool: return not is_instance_valid(hij[0]) or hij[0]._tikte, float(hoe.get("wacht", TIK_NA)))
		if r.gestopt: return
		r._zet_wacht("")
	if not is_instance_valid(hij[0]): return
	_zet("0")
	await r.zeg(hoe.get("tong", []))
	if r.gestopt or not is_instance_valid(hij[0]): return
	_blaast = true
	await r.zeg(hoe.get("blaast", []))
	if r.gestopt or not is_instance_valid(hij[0]): return
	await doe()

## Nog eens: tong op zijn plek, en blazen, met de klank.
func doe() -> void:
	var hij := [self]
	_bezig = true
	_blaast = false
	_zet("0")
	await r.pauze(0.35)
	if r.gestopt or not is_instance_valid(hij[0]): return
	_blaast = true
	if _klank != "": await r.klank(_klank)
	await r.pauze(BLAAST_S if _klank == "" else 0.3)
	if r.gestopt or not is_instance_valid(hij[0]): return
	_blaast = false
	_zet("0")
	await r.pauze(0.4)
	if not is_instance_valid(hij[0]): return
	_zet("rust")
	_bezig = false
	gedaan += 1

## Om de beurt de ene klank en de andere: het kind tikt op het kaartje, of op haar snuit.
func heen_en_weer() -> void:
	if _naast == "" or not is_inside_tree(): return
	var eerst := wat
	var hij := [self]
	_ruilde = false
	_stil = 0.0
	var tel := [0.0]
	var genoeg := func(s: float) -> bool:
		if not is_instance_valid(hij[0]): return true
		var d := minf(r.get_process_delta_time(), 0.1)
		tel[0] += d
		if not hij[0]._ruilde and not hij[0]._bezig and tel[0] > WENK_S:
			tel[0] = 0.0
			hij[0]._wip = 0.4
			r.hoor("klik", -10.0)
		return hij[0]._stil > s
	await r.tot(genoeg.bind(VERDER_S))
	if r.gestopt or not is_instance_valid(hij[0]): return
	if not _ruilde:                                          # het kind keek alleen: dan horen ze toch een keer vlak na elkaar
		ruil()
		await doe()
	elif wat == eerst: return
	if r.gestopt or not is_instance_valid(hij[0]): return
	if wat != eerst:
		ruil()
		await doe()

func ga_weg() -> void:
	if r.groot == self: r.groot = null
	if Hoofd.rust or not is_inside_tree(): return queue_free()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.0, 0.18)
	t.tween_callback(queue_free)

func _leg() -> void:
	if not r.op_plek(): return
	var v: Rect2 = r._vak_vlak()
	position = v.position.round()
	size = v.size.round()
	queue_redraw()

func _zet(beeld: String) -> void:
	_beeld = beeld
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION or not (e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT) or not e.pressed: return
	accept_event()
	if not _tikte: Geluid.speel("tik", -6.0)
	_tikte = true
	if _bezig: return
	if _naast != "" and kaartje().grow(6.0).has_point(e.position):
		_ruilde = true
		ruil()
	doe()

func bezig() -> bool: return _bezig

## De letter op het kaartje en die van haar snuit ruilen van plaats. Daarna doe(): dan doet ze de andere voor.
func ruil() -> void:
	var was := wat
	wat = _naast
	_naast = was
	_klank = "klank_" + wat.trim_prefix("keel_")
	Geluid.speel("blad", -6.0)
	queue_redraw()

## Het kaartje met de andere letter hangt in de hoek.
func kaartje() -> Rect2: return Rect2(size.x - 74.0, 8.0, 66.0, 66.0)

func _process(delta: float) -> void:
	_t += delta
	_stil = 0.0 if _bezig else _stil + minf(delta, 0.1)
	if _wip > 0.0:
		_wip = maxf(0.0, _wip - delta)
		queue_redraw()
	if _blaast and not Hoofd.rust: _zet(str(1 + int(_t / WAAIT_S) % 2))

func _draw() -> void:
	PixelVak.maak(Color("fdf6e6"), Stijl.RAND)._draw(get_canvas_item(), Rect2(Vector2.ZERO, size))
	var naam := "snuit/%s_%s" % [wat, _beeld]
	if not Platen.heeft("spul", naam): return
	var tex: Texture2D = Platen.plaat("spul", naam).tex
	var keer := maxf(1.0, floorf(minf((size.x - 10.0) / tex.get_width(), (size.y - 10.0) / tex.get_height()) / PixelVak.PX)) * PixelVak.PX
	var b := Rect2(((size - tex.get_size() * keer) * 0.5 / PixelVak.PX).round() * PixelVak.PX, tex.get_size() * keer)
	draw_texture_rect(tex, b, false)
	if _naast == "" or gedaan == 0: return                   # pas als ze het een keer voordeed
	var hier := Rect2(kaartje().position - Vector2(0.0, roundf(6.0 * absf(sin(_wip / 0.4 * PI)))), kaartje().size)
	PixelVak.maak(Bord.HOUT["vlak"], Bord.HOUT["om"])._draw(get_canvas_item(), hier)
	var letter := TekenVlak.plaat(_naast.trim_prefix("keel_") + "_los", 34.0)
	draw_texture_rect(letter, Rect2((hier.get_center() - letter.get_size() * PixelVak.PX * 0.5).round(), letter.get_size() * PixelVak.PX), false)
