# SPDX-License-Identifier: GPL-3.0-or-later
class_name Straal
extends RefCounted
## De straal van de fontein, die met een vinger meebuigt (docs/VERHAAL-6.md, hoofdstukje 5, stap 2).
##   r.zet_straal()                    in de functie van de plek, als de fontein het doet: hij spuit, en het kind mag hem buigen zo vaak en zo lang als het wil
##   r.zet_straal({"bij": func(p)})    p = waar het water nu neerkomt (kunstpixels), terwijl het kind stuurt: iemand wordt nat, er komt een poot uit een raam
##   await r.straal({"zinnen": []}) -> bool      in het verhaal: hij schiet omhoog, en het verhaal wacht tot het kind er even mee speelde. Doet het niets, dan gaat het na vier tellen verder
##   r.straal_weg()
## <plek>.json zegt het onder "straal": {"van": [x, y] = de mond van de pijp, "hoog": rijen, "bak": [x, y, half breed] = waar het water neerkomt}

const VANZELF_S := 4.0
const UIT_S := 1.6                     ## s: zo lang na het loslaten gaat het verhaal verder

var r: Regie
var beeld: StraalBeeld
var greep: Greep
var _stuurde := false
var _los_s := 0.0

func _init(regie: Regie) -> void:
	r = regie
	r.tree_exiting.connect(weg)

func hangt() -> bool: return is_instance_valid(r) and is_instance_valid(beeld) and beeld.is_inside_tree() and not beeld.is_queued_for_deletion() and r.op_plek() and r.wereld.is_ancestor_of(beeld)

func leeft() -> bool: return hangt() and beeld.stuurt()

func zet(hoe := {}) -> void:
	if not r.op_plek() or not r.kade.has("straal"): return
	weg()
	beeld = StraalBeeld.van(r.kade["straal"])
	beeld.z_index = int(r.kade["straal"].get("laag", r.wereld.laag(beeld.voet + Vector2(0, 8.0)) + 1))
	r.wereld.toneel().add_child(beeld)
	beeld.tree_exiting.connect(_stil.bind(beeld.get_instance_id()))      # loopt het kind naar een andere plek, dan gaat het beeld met de plek mee weg, en ruist er daar niets
	if hoe.has("bij"): beeld.valt.connect(func(p: Vector2) -> void: if r.op_plek(): hoe["bij"].call(p))
	Geluid.lus("straal", -6.0)
	greep = Greep.new()
	greep.s = self
	r._boven.add_child(greep)
	r._boven.move_child(greep, 0)
	greep.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _stil(van: int) -> void: if not is_instance_valid(beeld) or beeld.get_instance_id() == van: Geluid.lus("")

func weg() -> void:
	if is_instance_valid(beeld): Geluid.lus("")
	for n: Variant in [beeld, greep]: if is_instance_valid(n): n.queue_free()
	beeld = null
	greep = null

func speel(hoe := {}) -> bool:
	if r.gestopt: return false
	zet(hoe)
	if not hangt(): return true
	_stuurde = false
	_los_s = 0.0
	r.hoor("fontein_spuit")
	await r.pauze(0.7)
	if r.gestopt or not hangt(): return false
	r._zet_wacht("tik", "straal")
	r.zeg(hoe.get("zinnen", []))
	var niets := [0.0]
	await r.tot(func() -> bool:
		if not hangt(): return true
		r._stil = 0.0
		var dt := minf(r.get_process_delta_time(), 0.5)
		if beeld.stuurt():
			_stuurde = true
			_los_s = 0.0
		else: _los_s += dt
		if not _stuurde and r._spreekt == "": niets[0] += dt
		return _stuurde and _los_s > UIT_S or niets[0] > VANZELF_S or Hoofd.rust)
	if r.gestopt: return false
	r._zet_wacht("")
	return true

func vlakken() -> Dictionary:
	if not hangt() or not greep.aan(): return {}
	var v := beeld.vlak()
	return {"ding:straal": Rect2(r.wereld.op_scherm(v.position), v.size * r.wereld.maat())}

## Ligt onzichtbaar over de straal heen; de rest van de plek blijft gewoon te tikken. Vasthouden begint op de straal, en dan mag de vinger overal heen.
class Greep extends Control:
	var s: Straal
	var _vinger := -1
	func _init() -> void: mouse_filter = Control.MOUSE_FILTER_STOP
	func aan() -> bool: return s.hangt() and not s.r.les() and not s.r._wacht["soort"] in ["roep", "zelf", "schrijf"] and Hoofd.nu.blad() == null
	func _has_point(p: Vector2) -> bool: return _vinger >= 0 or aan() and s.beeld.vlak().has_point(s.r.wereld.van_scherm(p))
	func _gui_input(e: InputEvent) -> void:
		if e.device == InputEvent.DEVICE_ID_EMULATION: return
		if e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			accept_event()
			var nr: int = e.index if e is InputEventScreenTouch else 0
			if e.pressed and _vinger < 0 and aan():
				_vinger = nr
				Geluid.speel("water_tik", -6.0)
				s.r.wachten.getikt("tik", "straal")
				s.beeld.stuur(s.r.wereld.van_scherm(e.position))
			elif not e.pressed and nr == _vinger: _los()
		elif _vinger >= 0 and s.hangt() and (e is InputEventScreenDrag and e.index == _vinger or e is InputEventMouseMotion): s.beeld.stuur(s.r.wereld.van_scherm(e.position))
	func _los() -> void:
		_vinger = -1
		if s.hangt(): s.beeld.laat_los()
	func _notification(wat: int) -> void: if wat == NOTIFICATION_APPLICATION_FOCUS_OUT and _vinger >= 0: _los()
	func _process(_dt: float) -> void: if _vinger >= 0 and not aan(): _los()
