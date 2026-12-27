# SPDX-License-Identifier: GPL-3.0-or-later
class_name LichtjeLos
extends ZeeSpel
## Een lichtje dat los zit op een bord, en eraf mag (docs/VERHAAL-6.md, "Zo is een letter zonder lichtje af"; de honingpot van hoofdstukje 1). Het kind pakt het op en laat het los.
##   var goed := await r.lichtje_los("nahl", 1, {"boven": "nachl", "buik": "djiem", "zinnen": ["dat_lichtje_zit_los"], "weg": func(p): ..., "zeg": func(keer): ...}) -> bool
## `woord` = wat er staat zonder dat lichtje, `i` = welke letter. `hoe`:
##   boven     het woord dat er staat als het lichtje weer boven de letter ligt (zo begint het)
##   buik      wie het is met het lichtje in zijn buik: die komt alleen kijken, en het lichtje hupt terug
##   zinnen    wat Stip zegt terwijl het kind het al mag pakken
##   weg       func(p): het lichtje ligt nu ernaast, bij dit punt van het scherm (Zayn vangt het). Mag wachten
##   zeg       func(keer): het lag weer erboven, en het bord las dat woord al voor; daarna zit het weer los
##   helpt     wie er na twee keer naast het bord komt staan (anders de letter zelf)
##   blaas     func(p): na lang niets doen waait het vanzelf weg (Zayn blaast ertegen)
## Geeft true als het lichtje weg is: dan hangt het bord er groot, klaar voor r.lees(). false = gestopt. Naast de letter loslaten kan overal: het hoeft nergens te landen.

const WACHT_S := 12.0                  ## s niets: dan doet het lichtje het voor, en de tweede keer gaat het vanzelf
const TIK_S := 6.0                     ## en een kind dat er alleen op tikt hoeft minder lang te wachten: elke tik telt voor zoveel
const PAK := 48.0                      ## eenheden: zo dichtbij pakt een vinger het

var los: Loslaag

func speel(woord: String, i: int, hoe := {}) -> bool:
	if r.gestopt: return false
	var w := Woorden.woord(woord)
	var boven := str(hoe.get("boven", ""))
	var keer := 0
	while not r.gestopt:
		r.sluit_vlak()
		if r.bord == null or not is_instance_valid(r.bord) or not r.bord.woord in [woord, boven]:
			r.toon_bord(boven, _allemaal("goud", w))
			await r.pauze(0.6)
			if r.gestopt or r.bord == null: return false
		else: _zet_bord(Woorden.woord(boven), Schrift.woord(boven), _allemaal("goud", w))
		var plek: Vector2 = r.bord.lichtje_plek(i)[0]
		_zet_bord(w, Schrift.woord(woord), _allemaal("goud", w))
		var waar := await _kiest(w, i, plek, keer, hoe)
		if r.gestopt or waar == "" or not is_instance_valid(r.bord): return false
		if waar == "weg": break
		keer += 1
		Staat.tel("andere_puntje")
		_zet_bord(Woorden.woord(boven), Schrift.woord(boven), _allemaal("goud", w))
		await r.zeg_woord()
		if r.gestopt: return false
		if keer == 2: r.bordwerk().komt_kijken(str(hoe.get("helpt", w["letters"][i]["wie"])))
		if hoe.has("zeg"): await hoe["zeg"].call(keer)
	r.bordwerk().niemand_kijkt()
	return not r.gestopt

## "weg", "boven", of "" = gestopt. In zijn buik telt niet: dan komt er iemand kijken, en mag het nog eens.
func _kiest(w: Dictionary, i: int, plek: Vector2, keer: int, hoe: Dictionary) -> String:
	los = Loslaag.new()
	los.plek = plek
	los.vak = r.bord.vak(i)
	los.bord = r.bord.get_global_rect()
	_zet_groot(los)
	los.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.hoor("lichtje_op")
	r._zet_wacht("tik", "lichtje")
	if keer == 0: r.zeg(hoe.get("zinnen", []))
	var hier := los
	var niets := [0.0, 0]
	var hints: Array = hoe.get("hints", []) if keer == 0 else []      # bij het wijzen zegt Stip ook waar het kind kan kijken
	var uit := ""
	while uit == "":
		await r.tot(func() -> bool:
			if not is_instance_valid(hier) or not is_instance_valid(r.bord): return true
			r._stil = 0.0
			niets[0] = 0.0 if hier.sleept or _praat() else niets[0] + (minf(r.get_process_delta_time(), 0.5) if not Hoofd.rust else 1.0)
			return hier.viel != "" or niets[0] + hier.getikt * TIK_S > WACHT_S)
		if r.gestopt or not is_instance_valid(hier) or not is_instance_valid(r.bord): break
		if hier.viel == "":                                  # het kind doet niets: het lichtje wijst waar het heen kan, en gaat de tweede keer vanzelf
			niets[0] = 0.0
			hier.getikt = 0
			niets[1] += 1
			if niets[1] <= maxi(1, hints.size()):
				hier.wijs()
				if niets[1] <= hints.size(): r.zeg_nu([hints[niets[1] - 1]])
				continue
			if hoe.has("blaas"): await hoe["blaas"].call(hier.licht.plek())
			if r.gestopt or not is_instance_valid(hier): break
			hier.waait_weg()
		if hier.viel == "buik":
			hier.viel = ""
			Geluid.speel("zwiep", -6.0)
			hier.terug()
			if hoe.has("buik"):
				Staat.tel("andere_later")
				await r.zeg_nu([])
				await r.klank("naam_" + str(hoe["buik"]))
				var hoi := "hoi_%s_kijken" % hoe["buik"]
				if not r.gestopt and not Zinnen.van(hoi).is_empty(): await r.zeg([hoi])
			continue
		uit = hier.viel
	if not r.gestopt: r._zet_wacht("")
	if is_instance_valid(hier):
		var p := hier.licht.plek()
		hier.klaar()
		if r.groot == hier: r.groot = null
		if uit == "weg" and not r.gestopt:
			r.hoor("glinster", -6.0)
			if hoe.has("weg"): await hoe["weg"].call(p)
	return uit if not r.gestopt else ""

func vlakken() -> Dictionary: return {"ding:lichtje": Rect2(los.licht.plek() - Vector2(24, 24), Vector2(48, 48)), "lichtje:naar": Rect2(los.naast() - Vector2(24, 24), Vector2(48, 48))} if is_instance_valid(los) and not los.is_queued_for_deletion() and r._wacht["wat"] == "lichtje" else {}

## Het losse lichtje, en een vinger die het pakt. Ligt over alles heen.
class Loslaag extends Control:
	var plek := Vector2.ZERO                   ## hier hoort het als het boven de letter ligt
	var vak := Rect2()                         ## de letter zelf, op het scherm
	var bord := Rect2()
	var licht := TekenLicht.Zwever.new()
	var vast := false
	var sleept := false
	var getikt := 0
	var viel := ""                             ## "weg", "boven" of "buik"
	var _nr := -1
	var _van := Vector2.ZERO
	var _ver := 0.0                            ## zover kwam de vinger van zijn begin

	func _init() -> void: mouse_filter = Control.MOUSE_FILTER_STOP
	func _ready() -> void:
		add_child(licht)
		licht.kom(plek, plek + Vector2(0, -8), 0.4)
	func naast() -> Vector2: return Vector2(clampf(vak.get_center().x, 60.0, size.x - 60.0), minf(bord.end.y + 46.0, size.y - 60.0))
	func terug() -> void: licht.kom(licht.plek(), plek + Vector2(0, -8), 0.45)
	## Het wipt een eindje opzij, en komt weer terug: hier mag het heen.
	func wijs() -> void:
		if Hoofd.rust: return terug()
		Geluid.speel("lichtje_op", -6.0)
		licht.kom(licht.plek(), naast().lerp(plek, 0.35), 0.7)
		get_tree().create_timer(1.3).timeout.connect(func() -> void: if not vast and viel == "": terug())
	func waait_weg() -> void:
		licht.kom(licht.plek(), naast(), 0.9)
		if Hoofd.rust: licht.licht.position = naast()
		viel = "weg"
	func ga_weg() -> void: klaar()
	func klaar() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		if Hoofd.rust: return queue_free()
		licht.ga_weg()
		get_tree().create_timer(1.8).timeout.connect(queue_free)

	## Boven de letter (waar zijn lichtje hoort), in zijn buik, of ergens anders: dan is het eraf.
	func waar(p: Vector2) -> String:
		if absf(p.x - vak.get_center().x) > vak.size.x * 0.5 + 10.0: return "weg"
		if p.y < vak.get_center().y - vak.size.y * 0.05 and p.y > plek.y - 34.0: return "boven"
		return "buik" if p.y >= vak.get_center().y - vak.size.y * 0.05 and p.y < vak.end.y + 14.0 else "weg"

	func _gui_input(e: InputEvent) -> void:
		if e.device == InputEvent.DEVICE_ID_EMULATION: return
		if e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			accept_event()
			var nr: int = e.index if e is InputEventScreenTouch else 0
			if e.pressed and not vast and viel == "" and e.position.distance_to(licht.plek()) < PAK:
				_nr = nr
				vast = true
				_van = e.position
				_ver = 0.0
				Geluid.speel("plop", -8.0)
				licht.licht.pak(e.position)
			elif not e.pressed and vast and nr == _nr:
				vast = false
				sleept = false
				if _ver < 16.0:                  # een tik is nog geen keus: het danst even
					getikt += 1
					return wijs()                # en het laat zien dat het eraf kan: «Pak het maar!» zei Stip, en dan is een tik wat een kind doet
				viel = waar(e.position)
				licht.licht._vast = false
		elif vast and (e is InputEventScreenDrag and e.index == _nr or e is InputEventMouseMotion):
			_ver = maxf(_ver, e.position.distance_to(_van))
			sleept = _ver >= 16.0
			licht.licht.pak(e.position)
