# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Zegt het spel *anta* of *anti* tegen dit kind? (docs/VERHAAL-3.md, "Zo zegt iedereen jij".) Dat zegt het kind zelf, met het laatste streepje van het bord van de leeuw: boven Taa voor een
## jongen, eronder voor een meisje. Allebei is goed. Hoort bij de regie; een hoofdstukje gebruikt `r`:
##   r.jij("man_anta", "man_anti")                       het eerste tegen een jongen, en als niemand het weet; het tweede tegen een meisje. Zonder iets erin: "anta" of "anti"
##   await r.groet("leeuw", r.jij("man_anta", "man_anti"))
##   await r.vraag_jij()                                 hoofdstukje 14, stap 5: het streepje doet het voor, de leeuw vraagt het, en het kind schrijft. Geeft "anta" of "anti"; "" = gestopt.
##                                                       Koos het al eens, dan vraagt niemand iets: het streepje hupt zelf naar zijn plek
##   await r.jij_hupt("anta", "leeuw_is_een_hij")        het streepje op het grote bord hupt daarheen. Staat het er al, dan gebeurt er niets, en blijft die zin ook weg
##   r.grapjes["baliebord"] = r.jij_bord.bind("baliebord")      het bord in de plek: een tik, en het leest zichzelf voor. Nog een tik, en het kind mag het streepje opnieuw zetten
## Er wordt niets van geteld en niets van gezegd: ook niet als het kind niets koos (dan is het *anta*).

const BORD := {"anta": "man_anta", "anti": "man_anti"}
const WERD := {"streepje": "anta", "istreepje": "anti"}      ## het klinkerteken dat het kind schreef -> wat er dan staat
const GEZICHT := {"anta": "nabil", "anti": "rana"}           ## wie het kind al kent, met hun eigen portret: een jongen boven, een meisje onder. Geen plaatjes die "jongen" en "meisje" betekenen
const TAA := 4                         ## de laatste letter van het hele bord ...
const TAA_LOS := 2                     ## ... en van alleen het tweede woord, dat onder de hand ligt
const HULP_S := 10.0                   ## s stil: Stip zegt nog een keer hoe het gaat ...
const GENOEG_S := 10.0                 ## ... en nog eens zo lang, dan hoeft het niet meer
const TERUG_S := 7.0                   ## s stil bij nog eens zetten: dan hupt het terug

var r: Regie
var _stil := 0.0                       ## s: zo lang doet het kind al niets met het streepje
var _leest_voor := true                ## bij het bord in de plek: eerst leest het voor, dan mag het streepje eraf

func _init(regie: Regie) -> void: r = regie

func vraag() -> String:
	if r.gestopt: return ""
	await _hangt_er()
	if r.gestopt: return ""
	if str(Staat.gegevens["jij"]) != "": await hupt(Staat.jij())
	else:
		var koos := await _zet_het(true, HULP_S, func() -> bool: return true)
		if r.gestopt: return ""
		Staat.kies_jij(koos if koos != "" else "anta")
		await _staat_er(Staat.jij(), koos != "")
	if r.gestopt: return ""
	klein_bord()
	await _zegt_het()
	return Staat.jij() if not r.gestopt else ""

## Het bord van de leeuw komt groot naar je toe, als het er nog niet hangt.
func _hangt_er() -> void:
	if r.bord != null and is_instance_valid(r.bord) and r.bord.woord in BORD.values(): return
	r.sluit_bord()
	r.toon_bord(BORD["anta"], _goud())
	await r.pauze(0.3)

static func _goud(laatste := "goud") -> Array: return ["goud", "goud", "goud", "goud", laatste]

## Het streepje hupt boven of onder Taa, op het grote bord. `zin` = wat Stip erbij zegt, alleen als er iets hupt.
func hupt(naar: String, zin := "") -> void:
	if r.gestopt or r.bord == null or not is_instance_valid(r.bord) or r.bord.woord == BORD[naar]: return
	if zin != "": await r.zeg(zin)
	await _springt(naar)

func _springt(naar: String) -> void:
	if r.gestopt or not is_instance_valid(r.bord): return
	_leg_neer(naar, "kaal")
	r.hoor("zwiep", -6.0)
	await r.pauze(0.2)
	if r.gestopt or not is_instance_valid(r.bord): return
	r.bord.zet_letter(TAA, "goud")
	r.hoor("tik")
	await r.pauze(Bord.STREEP + 0.1)

## Op het grote bord staat nu dit woord, met de hokjes onder het tweede. `laatste` = hoe Taa erbij staat: "kaal" is zonder zijn streepje.
func _leg_neer(naar: String, laatste: String) -> void:
	r.bord.zet_los(Woorden.woord(BORD[naar]), Schrift.woord(BORD[naar]), _goud(laatste))
	r._zet_hokjes(BORD[naar])
	r.bord.zet_welk(1)

## Het hele tweede woord ligt onder de hand, zonder het laatste streepje. Boven en onder Taa gloeit een plekje, allebei even hard, met Nabil en Rana ernaast. Geeft wat het kind zette; "" = het
## kind deed niets, of `mag` hield het op. `vraagt`: het streepje doet het eerst voor, de leeuw vraagt het, en blijft het kind stil, dan zegt Stip nog een keer hoe het gaat. `na` = zoveel
## tellen stil, en dan is het genoeg.
func _zet_het(vraagt: bool, na: float, mag: Callable) -> String:
	_leg_neer(str(BORD.find_key(r.bord.woord)), "kaal")
	r.hoor("zwiep", -6.0)
	await r.bord_klein(true)
	if r.gestopt: return ""
	r.sluit_vlak()
	var v := Streepvlak.new()
	v.stijl = "hout"
	v.eigen_hulp = true
	v.rustig = true
	r.vlak = v
	r._boven.add_child(v)
	r._leg_vlak()
	v.leg_bord("anta", ["goud", "goud", "kaal"], {"schrijft": [TAA_LOS], "heel": true, "ook_woorden": WERD.values()})
	v.zet_gezichten(GEZICHT.values())
	r._kom_op(v)
	if vraagt:
		await r.pauze(0.3)
		for q: Array in [["anta", "anta_aan_een_jongen"], ["anti", "anti_aan_een_meisje"]]:
			if r.gestopt or not is_instance_valid(v): return ""
			v.toon(q[0])
			await r.zeg(q[1])
		if r.gestopt or not is_instance_valid(v): return ""
		r.hoor("zwiep", -6.0)
	v.vraag_streepje(TAA_LOS, "hoofd")                           # wat er net stond gaat eraf
	v.bord.zet_letter(TAA_LOS, "kaal", true)
	v.tekens = WERD.keys()
	if vraagt: r.zeg(["leeuw_jongen_of_meisje", "zet_het_streepje_zelf"])
	var wacht_er_iets: bool = r._wacht["soort"] != ""            # bij een tik op het bord wacht het verhaal al, en dat blijft zo
	if not wacht_er_iets: r._zet_wacht("schrijf", "taa")
	var klaar := [{}]
	v.klaar.connect(func(u: Dictionary) -> void: klaar[0] = u)
	var hulp := [vraagt]
	v.vraagt.connect(func() -> void: if hulp[0]: r.zeg_nu("boven_jongen_onder_meisje"))
	var hier := [v]                                              # in een rij: haalt iemand anders het vlak weg, dan houdt het wachten op
	_stil = 0.0
	await r.tot(func() -> bool:
		if not is_instance_valid(hier[0]) or hier[0].is_queued_for_deletion() or not klaar[0].is_empty() or not mag.call(): return true
		var bezig: bool = hier[0]._pen or not hier[0]._lijnen.is_empty() or hier[0]._fase != "schrijft" or r._spreekt != "" or Hoofd.nu.blad() != null
		_stil = 0.0 if bezig else _stil + minf(r.get_process_delta_time(), 0.1)
		if _stil < na: return false
		if not hulp[0]: return true
		hulp[0] = false
		_stil = na - GENOEG_S
		r.zeg_nu("boven_jongen_onder_meisje")
		return false)
	if not wacht_er_iets: r._zet_wacht("")
	return str(WERD.get(klaar[0].get("letter", ""), "")) if not r.gestopt else ""

## Het staat er, onder de hand en op het bord: `zelf` = het kind schreef het. Anders hupt het er vanzelf op, en dat is net zo goed.
func _staat_er(naar: String, zelf: bool) -> void:
	var v: Variant = r.vlak
	if is_instance_valid(v):
		if not zelf:
			v.toon(naar)
			await r.pauze(Bord.STREEP + 0.3)
		elif not Hoofd.rust:
			v.stuur_sterren(r.bord.vak(TAA).get_center(), Bordwerk.LANDT_S)
			await r.pauze(Bordwerk.LANDT_S)
	if r.gestopt or not is_instance_valid(r.bord): return
	_leg_neer(naar, "goud")
	r.hoor("plop", -6.0)
	await r.pauze(0.3)
	r.sluit_vlak()
	await r.bord_klein(false)

## Het bord zegt alleen het woord waar het om ging.
func _zegt_het() -> void:
	await r.tot(r._vrij)
	if r.gestopt or not is_instance_valid(r.bord): return
	await r.bord.lees_voor(["woord"], 1)
	await r.pauze(0.3)

## De borden in de plek waar het op staat zeggen het nu ook zo.
func klein_bord() -> void:
	if not r.op_plek(): return
	for waar: String in r._opschriften.keys():
		var o: Variant = r._opschriften[waar]
		if is_instance_valid(o) and o.woord in BORD.values() and o.woord != BORD[Staat.jij()]: r.opschrift(waar, BORD[Staat.jij()], "alles")

## Een tik op het bord van de leeuw, als het verhaal op een tik wacht: het leest zichzelf voor. Vroeg de leeuw het al, dan mag bij nog een tik het streepje eraf.
func bord(ding: String) -> void:
	var mag_eraf := str(Staat.gegevens["jij"]) != ""
	if _leest_voor or not mag_eraf: await r.lees_bord(BORD[Staat.jij()])
	else: await _nog_eens()
	_leest_voor = not _leest_voor if mag_eraf else true
	r._zei_bij.erase(ding)                                       # nog een tik mag meteen

## Het streepje mag opnieuw. Doet het kind niets, of gaat het verhaal intussen verder, dan staat er weer wat er stond.
func _nog_eens() -> void:
	var w := r.wachten
	if not r.op_plek() or r.bezig() or not w.wacht_nu or w._los != null: return
	var plek := r.wereld
	var mag := func() -> bool: return is_instance_valid(plek) and plek == r.wereld and w.wacht_nu and w._raak == null and w._door == ""
	r.toon_bord(BORD[Staat.jij()], _goud())
	var hij := r.bord
	await r.pauze(0.4)
	if r.gestopt or r.bord != hij or not is_instance_valid(hij): return
	var koos := await _zet_het(false, TERUG_S, mag)
	if r.gestopt or not is_instance_valid(plek) or plek != r.wereld: return
	if koos != "": Staat.kies_jij(koos)
	klein_bord()
	if mag.call() and is_instance_valid(r.bord):
		await _staat_er(Staat.jij(), koos != "")
		await _zegt_het()
		await r.pauze(0.6)
	r.sluit_vlak()
	if not r.gestopt and is_instance_valid(r.bord): r.sluit_bord()
	r._stil = 0.0

## Een tekenvlak waar niets naar een van de twee plekken wijst: geen pijl, geen schim en geen hulp die alleen het ene voordoet.
class Streepvlak extends TekenVlak:
	signal vraagt()                    ## er is op Stip getikt
	const HOOG := 64.0                 ## zo hoog is een gezicht, in eenheden
	var _gezichten: Array[Sprite2D] = []

	func licht_op() -> void: pass
	func doe_voor() -> void: vraagt.emit()
	func _help() -> void: _mis = 0

	## Het werd het andere: dan staat vanaf nu dat woord onder de hand.
	func _wissel_klinker(klinker: String) -> void:
		_leg_neer(str(WERD[klinker]))
		bord.kijk_naar(_i, true, true)
		teken = Schrijver.KLINKERS[klinker]
		_leg_letter()
		_inkt.teken(_lijnen)
		_inkt.bij()

	func _leg_neer(woord: String) -> void:
		var w := Woorden.woord(woord)
		var s := Streken.van_woord(w)
		bord.zet_los(w, s if s != null else Schrift.van(w), ["goud", "goud", "kaal"])

	## Het streepje springt boven of onder Taa, en wie daarnaast staat wipt op.
	func toon(woord: String) -> void:
		_fase = ""
		_leg_neer(woord)
		bord.zet_letter(TAA_LOS, "goud")
		Geluid.speel("tik")
		if Hoofd.rust: return
		var g := _gezichten[WERD.values().find(woord)]
		var y := g.position.y
		var t := g.create_tween()
		for q: Array in [[-10.0, 0.12], [0.0, 0.14], [-5.0, 0.1], [0.0, 0.12]]: t.tween_property(g, "position:y", y + float(q[0]), q[1]).set_trans(Tween.TRANS_QUAD)

	func zet_gezichten(wie: Array) -> void:
		for naam: String in wie:
			var s := Sprite2D.new()
			s.texture = Platen.plaat("portretten", naam + "/blij/0").tex
			s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			_gezichten.append(s)
			add_child(s)
		_leg_gezichten()
		resized.connect(_leg_gezichten)

	## Links van de twee plekjes: Nabil iets hoger dan het bovenste, en Rana iets lager dan het onderste. Daar raakt het streepje ze niet.
	func _leg_gezichten() -> void:
		if bord == null: return
		var was := [_i, tekens]
		_i = TAA_LOS
		tekens = WERD.keys()
		var plekken := _waar_het_teken_hoort()
		_i = was[0]
		tekens = was[1]
		for n in _gezichten.size():
			var hoog := minf(HOOG, size.x * 0.165)
			_gezichten[n].scale = Vector2.ONE * hoog / _gezichten[n].texture.get_height()
			_gezichten[n].position = Vector2(TekenGrond.DIK * PixelVak.PX + hoog * 0.45 + 2.0, clampf(plekken[n].y + hoog * [-0.35, 0.2][n], hoog * 0.5 + 12.0, size.y - hoog * 0.5 - 12.0)).round()
