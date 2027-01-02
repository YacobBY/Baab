# SPDX-License-Identifier: GPL-3.0-or-later
class_name Tekenkomst
extends RefCounted
## Zo komt een klinkerteken bij zijn letter, elke keer hetzelfde (docs/ONTWERP.md, hoofdstuk 5): een ding tegelijk, en wat klinkt licht op. De letter: "b". Zijn teken zakt rustig van boven op
## zijn plek, en zegt wat het is: "a". En dan samen: "ba!" De regie roept het aan:
##   await r.teken_stelt_zich_voor(0)  de allereerste keer, op het bord van de poort: langzaam, en Stip zegt het rechtstreeks. Het kind mag het nazeggen
##   await r.alif_maakt_lang(1)        en als Alif er dan naast staat: "Alif maakt van ba: baa!"
##   await r.teken_landt(0)            daarna steeds zo, zonder uitleg: op het bord dat er groot hangt
##   await r.teken_landt(0, r.vlak)    op dat bord, en op dat onder de hand van het kind
##   await r.toeter_doet_voor()        op het leitje: "r", "a", "ra!", en pfff, het waait er weer af. Nu is het kind
##   await r.toeter_doet_voor(true)    daarna waait het er niet af, maar zakt het naar onder de letter: daar hoort het i-streepje
##   await r.zeg_met_licht("r_en_a_ra", r.toeter_in_beeld().vlak.bord, 0)      Stip zegt een zin, en elke keer dat de Arabische stem erin klinkt licht op wat dat is
## Een lichtje is rond en geel, komt van de toren en vliegt recht op zijn plek af, met sterren. Een klinkerteken zakt, zonder sterren, en gloeit blauw als de hokjes.

const ZAKT_S := 0.9                    ## s: zo rustig komt het naar beneden ...
const EERST_S := 1.4                   ## ... en de allereerste keer nog rustiger
const VAN_BOVEN := 62.0                ## eenheden
const ERONDER_S := 0.7                 ## s: van boven de letter naar eronder
const ADEM_S := 0.45                   ## s rust tussen twee stappen: eerst dit, dan pas dat
const RUSTIG_S := 0.35                  ## s: en zoveel na elke klank midden in een zin, de eerste keer
const MAG_S := 3.0                     ## s: zo lang luistert het oor of het kind het nazegt. Het hoeft niet
## Wat een klinkerteken in zijn eentje zegt.
const KLINKT := {"streepje": "stuk_a", "krul": "stuk_oe", "istreepje": "stuk_i", "anstreepjes": "stuk_an", "oenkrullen": "stuk_oen"}

var r: Regie

func _init(regie: Regie) -> void: r = regie

# ------------------------------------------------------------------ de eerste keer

## Er staat een letter op het bord van de poort, nog kaal. De rest van het bord gaat naar de achtergrond, een tik erop doet zolang niets, en er komt steeds maar een ding bij.
func teken_stelt_zich_voor(i: int) -> void:
	if _weg(null): return
	var b := r.bord
	r.adem_in_de_zin = RUSTIG_S
	b.toon_hokjes = false
	b.tikbaar = false
	b.alleen([i])
	await r.pauze(ADEM_S)
	await _hoor([b], i, "romp")                              # "b."
	await r.pauze(ADEM_S)
	await _zakt_erop([b], i, EERST_S)
	await r.pauze(ADEM_S)
	if _weg(null): return
	b.licht_deel(i, "teken")
	await zeg_met_licht("dit_streepje_is_de_a", b, i, "teken")
	await r.pauze(ADEM_S)
	await zeg_met_licht("b_en_a_samen_ba", b, i)             # bij "ba" komt ook zijn hokje
	await r.pauze(ADEM_S)
	await zeg_met_licht("zeg_het_maar_ba", b, i)
	await _mag_het_zeggen(i)
	_weer_gewoon(b)

## Het kind zegt het na, of niet: elke stem is goed, en stil blijven ook. Daarna zegt de letter het zelf nog eens. Het oor heeft geen kaartje voor "ba"; de naam van Baa ligt er het dichtst bij.
func _mag_het_zeggen(i: int) -> void:
	if _weg(null): return
	var wie := str(r.bord._w["letters"][i]["wie"])
	if Oor.kan():
		var u := await r._luister(["naam_" + wie], MAG_S, wie)
		if r.gestopt: return
		if u["soort"] in ["goed", "stem"]: await r._blij()
	else: await r._zelf(wie)
	if not _weg(null): await _hoor([r.bord], i, "alles")

## Alif (letter i) kwam er net naast staan. Eerst is het nog "ba", met zijn korte hokje. Dan geeft de letter ervoor hem een hand (dat doet het kind), en wordt het "baa!": het hokje rekt uit. En nog eens, vlak na elkaar.
func alif_maakt_lang(i: int) -> void:
	if _weg(null) or i < 1: return
	var b := r.bord
	var k := _welk_hokje(b._w, i)
	r.adem_in_de_zin = RUSTIG_S
	b.houd_kort(k)
	b.tikbaar = false
	b.alleen(b._w["hokjes"][k]["letters"])
	await r.pauze(ADEM_S)
	await _hoor([b], i - 1, "alles")                         # nog is het "ba"
	await r.pauze(ADEM_S)
	if _weg(null): return
	await r.geeft_hand(i - 1)
	if _weg(null): return
	await zeg_met_licht("alif_maakt_van_ba", b, i - 1)
	await r.pauze(ADEM_S)
	await _kort_en_lang(b, k)
	await r.pauze(ADEM_S)
	_weer_gewoon(b)

func _weer_gewoon(b: Variant) -> void:
	r.adem_in_de_zin = 0.0
	if not is_instance_valid(b): return
	b.wijs_niets()
	b.alleen([])
	b.toon_hokjes = true
	b.tikbaar = true

# ------------------------------------------------------------------ daarna steeds zo

## Letter i staat er al, nog kaal. Kende het kind dit teken al voor dit hoofdstukje, dan valt het er gewoon op, en klinkt alleen wat er nu staat.
func landt(i: int, v: TekenVlak = null) -> void:
	if _weg(v): return
	var borden: Array = [r.bord] if v == null else [r.bord, v.bord]
	if not leert_nog(Schrift.klinker(r.bord._w, i)):
		r.bord.zet_letter(i, "goud")
		if v != null: await v.streepje_erbij(i)
		else:
			r.hoor("tik")
			await r.pauze(Bord.STREEP + 0.1)
		if not _weg(v): await zegt_nu(i)
		return
	r.bord.toon_hokjes = false
	if v != null: v.bord.kijk_naar(i, true, false, false)
	await _hoor(borden, i, "romp")
	if v != null:
		var hier := [v]
		await r.tot(func() -> bool: return _weg(hier[0]) or not hier[0].bord.schuift, 1.5)
	if _weg(v): return _hokjes_weer()
	await _zakt_erop(borden, i, ZAKT_S)
	if _weg(v): return _hokjes_weer()
	await _hoor(borden, i, "teken")
	if _weg(v): return _hokjes_weer()
	var k := _welk_hokje(r.bord._w, i)
	var lang := _is_lang(k)                                  # stond Alif er al, dan eerst "ba", en dan pas "baa"
	if lang: r.bord.houd_kort(k)
	await r.pauze(0.15)
	if _weg(v): return _hokjes_weer()
	if lang: await _kort_en_lang(r.bord, k)
	else: await _hoor(borden, i, "alles")
	_hokjes_weer()

func _hokjes_weer() -> void: if r.bord != null and is_instance_valid(r.bord): r.bord.toon_hokjes = true

## Leerde het kind dit teken nog niet zelf schrijven? Dan is het een kijkje waard. Speelt het een hoofdstukje nog eens, dan ook: misschien is het nu een ander kind.
static func leert_nog(klinker: String) -> bool: return not klinker in Staat.BEGIN[clampi(Staat.nu, 1, Staat.BEGIN.size())]["tekens"]

## Het bord zegt wat er nu staat: het hele stukje als dat af is ("baa"), en anders wat letter i daar nu zegt ("ba", of "b" als er geen teken bij hoort). Het licht op zolang het klinkt.
## Leert het kind zijn teken nog, dan klinkt voor een lang stukje eerst het korte: "na ... naa!"
func zegt_nu(i: int) -> void:
	if r.gestopt or r.bord == null or not is_instance_valid(r.bord): return
	var b := r.bord
	var k := _welk_hokje(b._w, i)
	if k >= 0 and _is_lang(k):
		if leert_nog(Schrift.klinker(b._w, b._w["hokjes"][k]["letters"][0])):
			b.houd_kort(k)
			await _kort_en_lang(b, k)
		else: await _hoor_lang(b, k)
	else: await _hoor([b], i, "alles")

# ------------------------------------------------------------------ wat klinkt licht op

## Letter i zegt iets, en alleen wat er klinkt licht op: "romp" = zijn klank, "teken" = zijn klinkerteken, "alles" = samen.
func _hoor(borden: Array, i: int, deel: String) -> void:
	await r.tot(func() -> bool: return r._spreekt == "" and not r._bord_praat)
	if r.gestopt or not is_instance_valid(borden[0]): return
	var w: Dictionary = borden[0]._w
	var l: Dictionary = w["letters"][i]
	for b: Variant in borden: if is_instance_valid(b): _licht_op(b, i, deel)
	match deel:
		"romp": await r.klank("klank_" + str(l["wie"]))
		"teken": if KLINKT.has(Schrift.klinker(w, i)): await r.klank(KLINKT[Schrift.klinker(w, i)])      # een rondje, een vogeltje en een dubbel-teken zeggen zelf niets
		_: await r.bordwerk()._klinkt(str(l["zegt"]), Schrift.zegt_hier(w, i))
	for b: Variant in borden: if is_instance_valid(b): b.wijs_niets()

## Het hokje komt er pas bij als je hoort wat erin staat.
func _licht_op(b: Bord, i: int, deel: String) -> void:
	if deel == "alles": b.toon_hokjes = true
	b.licht_deel(i, deel)

func _hoor_lang(b: Variant, k: int) -> void:
	await r.tot(func() -> bool: return r._spreekt == "" and not r._bord_praat)
	if r.gestopt or not is_instance_valid(b): return
	b.toon_hokjes = true
	b.houd_kort(k, false)
	b.wijs_stuk(k)
	await r.bordwerk().zeg_stuk(b._w["hokjes"][k])
	if is_instance_valid(b): b.wijs_niets()

## "ba ... baa!" vlak na elkaar: eerst een kort hokje, en dan rekt het uit.
func _kort_en_lang(b: Variant, k: int) -> void:
	if r.gestopt or not is_instance_valid(b): return
	b.houd_kort(k)
	await _hoor([b], b._w["hokjes"][k]["letters"][0], "alles")
	if not is_instance_valid(b): return
	await r.pauze(0.15)
	await _hoor_lang(b, k)

func _is_lang(k: int) -> bool:
	var ls: Array = r.bord._w["hokjes"][k]["letters"]
	if str(r.bord._w["hokjes"][k]["klank"]) == str(r.bord._w["letters"][ls[0]]["zegt"]): return false      # "ran": de Alif achter de an-streepjes hoort erbij, maar maakt niets lang (en de opgerolde Taa ook niet)
	return ls.size() > 1 and ls.all(func(n: int) -> bool: return r.bord.letter_stand(n) == "goud")

static func _welk_hokje(w: Dictionary, i: int) -> int:
	for k: int in w["hokjes"].size(): if i in w["hokjes"][k]["letters"]: return k
	return -1

## Stip zegt een zin. Klinkt de Arabische stem erin, dan licht op bord `b` op wat dat is: "b" = letter i zonder zijn teken, "a" = alleen dat teken, "ba" = samen, "baa" = met de letter erachter,
## en noemt ze een letter, dan die. `eerst` = wat er oplicht zolang Stip praat.
func zeg_met_licht(zin: String, b: Variant, i: int, eerst := "") -> void:      # zonder type: gaat het kind net weg, dan is het bord er niet meer
	if r.gestopt or not is_instance_valid(b): return
	var hier := [b]
	var klinkt := func(naam: String, _db: float) -> void:
		if not is_instance_valid(hier[0]) or not naam.begins_with("stem/"): return
		var bord: Bord = hier[0]
		var w: Dictionary = bord._w
		var l: Dictionary = w["letters"][i]
		var op := naam.trim_prefix("stem/").trim_prefix("ar/")
		var k := _welk_hokje(w, i)
		if op == "klank_" + str(l["wie"]): _licht_op(bord, i, "romp")
		elif op == KLINKT.get(Schrift.klinker(w, i), ""): _licht_op(bord, i, "teken")
		elif op == str(l["zegt"]): _licht_op(bord, i, "alles")
		elif op == str(w["hokjes"][k]["klank"]):
			bord.houd_kort(k, false)
			bord.wijs_stuk(k)
		elif op.begins_with("nl/"):
			if eerst == "": bord.wijs_niets()                # nu praat Stip
		else: for n: int in w["hokjes"][k]["letters"]: if op in ["naam_" + str(w["letters"][n]["wie"]), str(w["letters"][n]["zegt"])]: bord.wijs_letter(n, false)
	Geluid.begint.connect(klinkt)
	await r.zeg(zin)
	Geluid.begint.disconnect(klinkt)
	if is_instance_valid(hier[0]): hier[0].wijs_niets()

# ------------------------------------------------------------------ de toeter

## De toeter doet voor wat een streepje doet, met het a-streepje dat het kind al zag landen. `zakt`: het kind gaat straks het i-streepje schrijven.
func toeter_doet_voor(zakt := false) -> void:
	var t: Toeter = r.toeter_in_beeld()
	if r.gestopt or t == null: return
	var b := t.vlak.bord
	var wie := str(b.letter(0)["wie"])
	var straks := b.klinker(0)
	if zakt:
		t.zet(wie, false, ["kaal"], "streepje", ["streepje", straks])      # er is plaats voor allebei, net als in r.toeter(...): dan blijft de letter staan waar hij staat
		b = t.vlak.bord
	await _hoor([b], 0, "romp")
	if _toeter_weg(t): return
	await _zakt_erop([b], 0, ZAKT_S)
	if _toeter_weg(t): return
	await _hoor([b], 0, "teken")
	if _toeter_weg(t): return
	b.wijs_letter(0)
	await r.bordwerk()._stoot()
	if _toeter_weg(t): return
	b.wijs_niets()
	if zakt:
		var hij := Vlucht.new(b, 0) if not Hoofd.rust else null
		var van := b.plek_van_teken(0)
		t.zet(wie, false, ["kaal"], straks, ["streepje", straks])
		if hij != null:
			r._boven.add_child(hij)
			r.hoor("zwiep", -8.0)
			await _wacht_op(hij.eronder(van, t.vlak.bord.plek_van_teken(0)))
			if is_instance_valid(hij): hij.queue_free()
	else:
		b.zet_letter(0, "kaal", true)
		r.bordwerk()._teken_springt_eraf(t.vlak, "streepje")
		await r.toeter_pfff()

func _toeter_weg(t: Variant) -> bool: return r.gestopt or not is_instance_valid(t) or r.toeter_in_beeld() != t or t.vlak.bord == null
func _weg(v: Variant) -> bool: return r.gestopt or not r.op_plek() or r.bord == null or not is_instance_valid(r.bord) or v != null and (not is_instance_valid(v) or v.bord == null)

## Het teken van letter i zakt rustig op zijn plek, op het laatste van deze borden (dat onder de hand, als dat er is), en ligt dan op allemaal.
func _zakt_erop(borden: Array, i: int, s: float) -> void:
	if r.gestopt or not is_instance_valid(borden[-1]): return
	if not Hoofd.rust:
		var f := Vlucht.new(borden[-1], i)
		r._boven.add_child(f)
		await _wacht_op(f.zakt(borden[-1], i, s))
		if is_instance_valid(f): f.queue_free()
	if r.gestopt: return
	for b: Variant in borden: if is_instance_valid(b): b.zet_teken(i)
	r.hoor("tik")
	await r.pauze(0.3)

## Gaat het kind intussen weg, dan houdt dit ook op.
func _wacht_op(t: Tween) -> void: await r.tot(func() -> bool: return not t.is_running(), 2.5)

## Een klinkerteken onderweg. Het zijn de plaatjes waarmee het bord het straks ook tekent: je ziet niet waar het een in het ander overgaat. (0, 0) is zijn midden.
class Vlucht extends Node2D:
	var _p: Dictionary
	var _m := Vector2.ZERO
	var _groot := PixelVak.PX
	var _breed := 0.0

	func _init(b: Bord, i: int) -> void:
		var s := b.schrift()
		_p = s.plaat(i, b._maat, "streepje")
		_m = (s.vlak_streepje(i).get_center() * b._maat).round()
		_breed = s.vlak_streepje(i).size.x * b._maat
		_groot = PixelVak.PX * (b._dicht_doel.z if b is TekenBord else 1.0)
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	## Recht naar beneden, steeds langzamer: alsof iemand het voorzichtig neerlegt.
	func zakt(b: Bord, i: int, s: float) -> Tween:
		var op_het_bord := b.get_global_transform().affine_inverse() * b.plek_van_teken(i)
		var bord := [b]
		var naar := [b.plek_van_teken(i)]
		return _reis(s, func(d: float) -> void:
			if is_instance_valid(bord[0]): naar[0] = bord[0].get_global_transform() * op_het_bord      # draait het kind zijn toestel, dan hangt het bord ineens ergens anders
			global_position = naar[0] - Vector2(0.0, VAN_BOVEN * (1.0 - d))
			modulate.a = smoothstep(0.0, 0.35, d)
			scale = Vector2.ONE * _groot)

	## Van boven de letter langs zijn kop naar beneden.
	func eronder(van: Vector2, naar: Vector2) -> Tween:
		return _reis(ERONDER_S, func(d: float) -> void:
			global_position = van.lerp(naar, d) + Vector2(38.0 * sin(d * PI), 0.0)
			scale = Vector2.ONE * _groot
			modulate.a = 1.0 - smoothstep(0.85, 1.0, d))

	func _reis(s: float, stap: Callable) -> Tween:
		stap.call(0.0)
		var t := create_tween()
		t.tween_method(stap, 0.0, 1.0, s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		return t

	func _draw() -> void:
		var om := _breed * 0.95
		draw_texture_rect(TekenLicht.gloed(), Rect2(-om, -om, om * 2.0, om * 2.0), false, Color(Bord.BLAUW, 0.8))
		for deel: String in ["rand", "vul"]: draw_texture(_p[deel], _p["plek"] - _m)
