# SPDX-License-Identifier: GPL-3.0-or-later
class_name TweeSnuiten
extends ZeeSpel
## Twee snuiten naast elkaar: dun en dik (docs/VERHAAL-7.md, "Zo gaat een dikke letter", 3).
##   await r.snuiten("saad", {"zinnen": ["een_ei_in_je_mond"]}) -> bool      ze komen in beeld, en doen het een keer na elkaar voor: dun, dik. Daarna tikt het kind, zo vaak als het wil.
##                                     Drie tellen niets, en het verhaal gaat verder. "blijft": true = ze blijven, tot r.snuiten_weg(). false = gestopt
##   r.snuiten("taa_dik", {"doet_voor": false})      zonder voordoen: het verhaal wacht op de eerste tik (en na vier tellen gaat het toch vanzelf)
## Bij Zaa (dhaa_dik) komt het puntje van haar tong ertussen. Hoe het eruitziet staat in ui/tweesnuit.gd.

const NIETS_S := 3.0
const LANGST := 12                     ## zo vaak tikken, en het verhaal gaat ook verder: straks mag het kind in het trapgat zo lang als het wil

var vlak: TweeSnuit
var _duo := []
var _tikte := 0
var _wil := -1

func hangt() -> bool: return is_instance_valid(r) and _is_groot(vlak) and r.op_plek()

func _leg() -> void:
	if not hangt(): return
	var v := r._vak_vlak()
	vlak.position = v.position.round()
	vlak.size = v.size.round()

func weg() -> void:
	if not is_instance_valid(vlak): return
	var v := vlak
	vlak = null
	if not is_instance_valid(r): return v.queue_free()
	if r.op_plek() and r.wereld.resized.is_connected(_leg): r.wereld.resized.disconnect(_leg)
	if r.groot == v: r.groot = null
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dooft(v)

func _doe(nr: int) -> bool:
	if not hangt() or not _zegt("klank_" + _duo[nr]): return false
	Geluid.speel(["snuit_plat", "snuit_hol"][nr], -8.0)
	vlak.doe(nr)
	return true

func speel(letter: String, hoe := {}) -> bool:
	if r.gestopt or not r.op_plek(): return false
	_duo = [DruppelVang.dun(letter), DruppelVang.wordt(letter, true)]
	weg()                                                    # speelde het kind er al mee, dan gaat dat eerst weg: anders ruimt _zet_groot() het nieuwe op
	vlak = TweeSnuit.new()
	vlak.soort = {"dhaal": "_th", "taa": "_tik", "daal": "_tik"}.get(_duo[0], "")
	_zet_groot(vlak)
	vlak.set_meta("weg", weg)
	_leg()
	if not r.wereld.resized.is_connected(_leg): r.wereld.resized.connect(_leg)      # ging het vorige beeld weg zonder weg(), dan luistert het nog
	_tikte = 0
	_wil = -1
	vlak.getikt.connect(func(nr: int) -> void:
		_tikte += 1
		if not _doe(nr): _wil = nr)
	r._kom_op(vlak)
	r._zet_wacht("tik", "snuit_dik")
	await r.zeg(hoe.get("zinnen", []))
	if r.gestopt or not hangt(): return false
	if hoe.get("doet_voor", true) and _tikte == 0:
		for nr in 2:
			await r.pauze(0.3)
			if r.gestopt or not hangt(): return false
			if _tikte == 0 or nr == 1: await _na_elkaar(nr)
			if r.gestopt or not hangt(): return false
	elif _tikte == 0:
		await r.tot(func() -> bool: return _tikte > 0 or not hangt(), 4.0)
		if _tikte == 0 and hangt(): for nr in 2: await _na_elkaar(nr)
	var stil := [0.0, _tikte]
	await r.tot(func() -> bool:
		if not hangt(): return true
		r._stil = 0.0
		if _wil >= 0 and _doe(_wil): _wil = -1
		if _tikte != stil[1] or _praat():
			stil[1] = _tikte
			stil[0] = 0.0
		else: stil[0] += minf(r.get_process_delta_time(), 0.5)
		return stil[0] > NIETS_S or _tikte >= LANGST and not _praat() or Hoofd.rust)
	if r.gestopt or not hangt(): return false
	r._zet_wacht("")
	if not hoe.get("blijft", false): weg()
	return true

func _na_elkaar(nr: int) -> void:
	await r.tot(func() -> bool: return not hangt() or _doe(nr), 3.0)
	await r.tot(func() -> bool: return not hangt() or not _praat(), 2.0)
