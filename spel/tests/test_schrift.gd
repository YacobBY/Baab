# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De woorden, hoe ze getekend worden, het bord en de letters met ogen.

const MATEN := [Vector2(336, 200), Vector2(336, 230), Vector2(344, 220), Vector2(432, 250), Vector2(500, 280)]
var _b: Bord
var _zei: Array[String] = []           ## wat het bord liet horen
var _seinen: Array[String] = []

func _bord(woord: String, standen: Array, maat := Vector2(336, 216)) -> void:
	_b = Bord.new()
	boom().root.add_child(_b)
	_b.position = Vector2(12, 40)
	_b.size = maat
	_b.zet(woord, standen)
	_zei.clear()
	_seinen.clear()
	_luister_mee()
	_b.praat.connect(func(ja: bool) -> void: _seinen.append("praat" if ja else "stil"))
	_b.getikt.connect(func(soort: String, nr: int) -> void: _seinen.append("%s %d" % [soort, nr]))
	_b.zegt.connect(func(t: String) -> void: _seinen.append("'%s'" % t))

func _luister_mee() -> void:
	var was := ""
	while is_instance_valid(_b):
		if _b._klinkt not in ["", was]: _zei.append(_b._klinkt)
		was = _b._klinkt
		await beelden()

func _bord_weg() -> void:
	_b.free()
	Engine.time_scale = 1.0
	Hoofd.rust = false

## Een tik op dit bord, `p` in eenheden vanaf de hoek van het bord.
func _tik(p: Vector2, los := true) -> void:
	for neer: bool in [true, false] if los else [true]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = neer
		e.position = p
		_b._gui_input(e)

func _tot_stil() -> void:
	await beelden(2)
	while _b.stand()["praat"]: await beelden()

# ------------------------------------------------------------------ schrift

func test_elke_letter_heeft_zijn_romp_en_zijn_lichtjes() -> void:
	for id: String in Woorden.bron()["woorden"]:
		var w := Woorden.woord(id)
		var s := Schrift.woord(id)
		for i: int in w["letters"].size():
			var l: Dictionary = w["letters"][i]
			var wat := "%s, letter %d (%s)" % [id, i, l["wie"]]
			waar(not s.letters[i]["romp"].is_empty(), wat + " heeft een romp")
			if i > 0 and is_same(s.letters[i], s.letters[i - 1]): continue      # de Alif van لا: samen een teken
			var streepjes := str(w["teken"]).substr(int(l["van"]), int(l["tot"]) - int(l["van"]) + 1).length() - 1 - int("ـ" in str(w["teken"]).substr(int(l["van"]), int(l["tot"]) - int(l["van"]) + 1))
			var vogel := int(str(w["teken"])[int(l["van"])] in "أإ")      # het vogeltje op Alif (of eronder) hoort in de tekst bij de letter, en is hier een teken apart
			waar(s.letters[i]["tekens"].size() <= streepjes + vogel and (streepjes == 0 or not s.letters[i]["tekens"].is_empty()), wat + ": zijn klinkertekens")
			var letter := Woorden.letter(l["wie"])
			if letter.is_empty(): continue
			gelijk(s.letters[i]["lichtjes"].size(), int(letter["puntjes"]), wat + ": hoeveel lichtjes")
			for p: Vector2 in s.letters[i]["lichtjes"]: waar((p.y < -0.15) == (letter["waar"] == "boven"), wat + ": lichtje " + letter["waar"])

func test_van_rechts_naar_links_en_hand_in_hand() -> void:
	for id: String in Woorden.bron()["woorden"]:
		var ls: Array = Woorden.woord(id)["letters"]
		var s := Schrift.woord(id)
		for i in range(1, ls.size()):
			if is_same(s.letters[i], s.letters[i - 1]): continue
			var kier := 99
			for a in s.strepen(i - 1, 60): for b in s.strepen(i, 60): if a.position.y == b.position.y: kier = mini(kier, a.position.x - b.end.x)
			waar(s.vlak(i).get_center().x < s.vlak(i - 1).get_center().x, "%s: letter %d staat links van zijn buur" % [id, i])
			var vast: bool = ls[i - 1]["vorm"] in ["begin", "midden"] or ls[i - 1]["vorm"] == "knuffel" and ls[i - 1]["wie"] == "laam"      # de Alif van لا geeft wie na hem komt geen hand: laa'ib
			gelijk(kier <= 0, vast, "%s: letter %d houdt zijn buur vast (kier %d)" % [id, i, kier])

func test_baa_en_noen_zijn_vooraan_dezelfde_romp() -> void:
	gelijk(Schrift.woord("baab").strepen(0, 80), Schrift.woord("naab").strepen(0, 80), "het tandje")
	waar(Schrift.letter("baa").strepen(0, 80) != Schrift.letter("noen").strepen(0, 80), "los zijn ze anders")

func test_lam_alif() -> void:
	var s := Schrift.new("سَـلَام", [{"van": 0, "tot": 2}, {"van": 3, "tot": 4}, {"van": 5, "tot": 5}, {"van": 6, "tot": 6}])
	gelijk(s.vlak(1), s.vlak(2), "twee letters, een teken")

# ------------------------------------------------------------------ het bord

## Achter een latere deur (docs/REEKS.md) staan er langere woorden en hele zinnen op een bord, en het kind leest dan al kleiner: een woord minstens 62, twee woorden 36, een zin
## van drie woorden 30. Dat is op het smalste bord (een telefoon van 360 breed); op een gewone telefoon is het een tiende meer. docs/KEUZES.md, "De zes deuren".
func _minst(id: String) -> float:
	var w: Dictionary = Woorden.woord(id)
	if w.has("verhaal"): return 62.0 if not w.has("woorden") else 36.0 if w["woorden"].size() == 2 else 30.0
	return 72.0 if not w.has("woorden") and id != "toesbihoena" else 58.0 if id == "alaa_chajr" else 60.0

## Een zin van drie woorden staat op twee regels als de letters dan groter kunnen (Schrift.grootst), en krijgt op een gewone telefoon een hoger bord (Regie.ZIN_HOGER): dan zijn de
## letters bijna zo groot als in Baab. De tweede regel staat onder de eerste, en niet erdoorheen.
func test_een_zin_op_twee_regels() -> void:
	var zinnen: Array = Woorden.bron()["woorden"].keys().filter(func(id: String) -> bool: return Woorden.woord(id).get("woorden", []).size() >= 3)
	waar(zinnen.size() >= 8, "er zijn zinnen van drie woorden (%d)" % zinnen.size())
	for id: String in zinnen:
		var w := Woorden.woord(id)
		var twee := Schrift.van_twee_regels(w)
		gelijk([twee.regels, Schrift.van(w).regels, twee.letters.size()], [2, 1, w["letters"].size()], id + ": twee regels, met dezelfde letters")
		var hoog := Vector2(202, 154)                          # zoveel kunstpixels is er op een telefoon van 390 breed, op het hogere bord
		waar(Schrift.grootst(w, hoog).regels == 2 and Schrift.grootst(w, hoog).past(hoog) * Bord.PX >= 60.0, "%s: op het hogere bord letters van %d" % [id, Schrift.grootst(w, hoog).past(hoog) * Bord.PX])
		waar(Schrift.grootst(w, Vector2(200, 60)).regels == 1, id + ": op een laag bord blijft het een regel")
		var eerste: Array = range(w["letters"].size()).filter(func(i: int) -> bool: return twee.vlak(i).get_center().y < twee.kader().get_center().y)
		var tweede: Array = range(w["letters"].size()).filter(func(i: int) -> bool: return not i in eerste)
		waar(not eerste.is_empty() and not tweede.is_empty() and eerste.max() < tweede.min(), id + ": eerst de ene regel, dan de andere")
		var onder := -INF
		for i: int in eerste: onder = maxf(onder, twee.vlak(i).merge(twee.vlak_streepje(i)).end.y if twee.nul_streepje(i) != Vector2.INF else twee.vlak(i).end.y)
		for i: int in tweede: waar((twee.vlak(i).merge(twee.vlak_streepje(i)) if twee.nul_streepje(i) != Vector2.INF else twee.vlak(i)).position.y >= onder, "%s: letter %d staat onder de eerste regel" % [id, i])
		waar(tweede.all(func(i: int) -> bool: return twee.vlak(i).end.x <= 0.05) and eerste.any(func(i: int) -> bool: return twee.vlak(i).end.x > -0.6), id + ": allebei de regels beginnen rechts")
	gelijk(Schrift.van_twee_regels(Woorden.woord("fataha_l_baaba")), null, "twee woorden blijven op een regel")

## Letters van 72, en 60 bij twee woorden. *Toesbihoena* is met zes letters het langste van het hele spel, en krijgt er ook 60: het bord doet het voor. En *'alaa chajr* 58: daar hangt het in de haven ook op twee plankjes (docs/VERHAAL-7.md, "Hoe groot").
func test_alles_past() -> void:
	for id: String in Woorden.bron()["woorden"]: for maat: Vector2 in MATEN: for hoe: String in ["hokjes", "regel", "geen"]:
		if Woorden.woord(id).has("naam"): continue              # die hangt nooit op een houten bord, alleen op zijn eigen bordje: test_naambordje.gd
		_bord(id, [], maat)
		_b.ondertitel = hoe
		var wat := "%s op %s, %s" % [id, maat, hoe]
		var ls: Array = range(Woorden.woord(id)["letters"].size())
		waar(_b._maat * Bord.PX >= _minst(id), "%s: letters van %d" % [wat, _b._maat * Bord.PX])
		for i: int in ls: waar(_b.get_global_rect().grow(-8.0).encloses(_b.vak(i)), wat + ": letter %d op het bord" % i)
		for i: int in ls: for p in _b.lichtje_plek(i): waar(_b.vak(i).has_point(p), wat + ": lichtje bij zijn letter")
		var hok := Woorden.woord(id)["hokjes"].size() as int
		gelijk(_b._vakken.size(), 0 if hoe == "geen" or hok == 0 else 1 if hoe == "regel" else hok, wat + ": hokjes")
		for k in _b._vakken.size():
			waar(Rect2(Vector2.ZERO, maat / Bord.PX).grow(-Bord.LIJST).encloses(_b._vakken[k]), wat + ": hokje %d op het bord" % k)
			if k > 0 and (hoe != "hokjes" or _b._van_welk(_b._w["hokjes"][k]["letters"][0]) == _b._van_welk(_b._w["hokjes"][k - 1]["letters"][0])): waar(_b._vakken[k].end.x < _b._vakken[k - 1].position.x, wat + ": hokje %d naast het vorige" % k)
		_bord_weg()

func test_een_lange_klank_heeft_een_breed_hokje() -> void:
	for id: String in ["baab", "naar", "ranaa"]:
		_bord(id, [])
		var breed := {}
		for k in _b._vakken.size(): breed[Woorden.woord(id)["hokjes"][k]["letters"].size()] = _b._vakken[k].size.x
		waar(breed[2] > breed[1] * 1.2, "%s: %s" % [id, breed])
		_bord_weg()

func test_een_slapende_letter_heeft_geen_hokje() -> void:
	_bord("baab", ["goud", "dof", "goud"])
	gelijk([_b._hangt(0), _b._hangt(1)], [false, true], "met een slapende Alif")
	_b.zet_letter(1, "goud")
	gelijk([_b._hangt(0), _b.letter_stand(1)], [true, "goud"], "en als hij wakker is")
	_bord_weg()

func test_voorlezen() -> void:
	Engine.time_scale = 12.0
	_bord("baab", ["goud", "goud", "goud"])
	var plek: Array[float] = []
	_b.wijst.connect(func(x: float) -> void: plek.append(x))
	waar(await _b.lees_voor(), "helemaal voorgelezen")
	gelijk(_zei, ["naam_baa", "naam_alif", "naam_baa", "stuk_baa", "klank_baa", "woord_baab"], "eerst de namen, dan de stukjes, dan het woord")
	gelijk(_seinen, ["praat", "'baa'", "''", "'alif'", "''", "'baa'", "''", "'baa'", "''", "'b'", "''", "'baab'", "''", "stil"], "seinen")
	waar(plek[0] > plek[1] and plek[1] > plek[2] and plek[2] > plek[3], "Stip begint bij de pijl en hupt mee: %s" % [plek])
	_bord_weg()

func test_voorlezen_stoppen() -> void:
	Engine.time_scale = 12.0
	_bord("baab", ["goud", "goud", "goud"])
	boom().create_timer(1.0).timeout.connect(_b.stop_voorlezen)
	waar(not await _b.lees_voor(), "afgebroken")
	gelijk([_seinen[0], _seinen[-1], _seinen.count("stil")], ["praat", "stil", 1], "en stil")
	_bord_weg()

func test_in_de_rust_is_het_meteen_klaar() -> void:
	Hoofd.rust = true
	_bord("baab", ["goud", "goud", "goud"])
	var nu := Engine.get_process_frames()
	waar(await _b.lees_voor(), "voorgelezen")
	gelijk(Engine.get_process_frames(), nu, "zonder te wachten")
	gelijk(_seinen, ["praat", "'baa'", "''", "'alif'", "''", "'baa'", "''", "'baa'", "''", "'b'", "''", "'baab'", "''", "stil"], "wel met alle seinen")
	_bord_weg()

func test_een_dof_bord_leest_niet() -> void:
	_bord("naafidha", [])
	waar(not await _b.lees_voor(), "er is nog niets te lezen")
	_tik(Vector2(4, 4))
	_tik(_b.vak(0).get_center() - _b.position)
	gelijk(_seinen, ["woord -1", "letter 0"], "het bromt alleen")
	waar(_b._letters[0].brom > 0.0, "de letter bromt")
	_bord_weg()

func test_een_wakkere_letter_op_een_dof_bord_zegt_alleen_zijn_naam() -> void:
	Engine.time_scale = 12.0
	_bord("naafidha", ["goud", "dof", "dof", "dof", "dof"])
	_tik(_b.vak(0).get_center() - _b.position)
	await _tot_stil()
	gelijk(_zei, ["naam_noen"], "Noen is al wakker")
	_bord_weg()

func test_een_plaatje_van_het_hele_woord() -> void:
	var s := Schrift.woord("baab")
	for maat: int in [14, 24, 60]:
		var t := s.beeld(maat, "dof")
		waar((t.get_size() - s.kader().size * maat).length() < 8.0, "op maat %d: %s" % [maat, t.get_size()])
		waar(t == s.beeld(maat, ["dof", "dof", "dof"]) and t != s.beeld(maat, ["goud", "dof", "weg"]), "onthouden per stand")

func test_tikken() -> void:
	Engine.time_scale = 12.0
	_bord("baab", ["goud", "goud", "goud"])
	var gevallen := [
		[_b._pijl.get_center() * Bord.PX, "pijl -1", ["naam_baa", "naam_alif", "naam_baa", "stuk_baa", "klank_baa", "woord_baab"]],
		[_b._pijl.get_center() * Bord.PX, "pijl -1", ["woord_baab"]],
		[_b.vak(0).get_center() - _b.position, "letter 0", ["naam_baa", "stuk_ba"]],
		[_b.vak(1).get_center() - _b.position, "letter 1", ["naam_alif", "klank_alif"]],
		[_b.vak(1).get_center() - _b.position, "letter 1", ["naam_alif"]],          # nog eens: hij stapt uit het woord
		[_b._vakken[0].get_center() * Bord.PX, "hokje 0", ["naam_baa", "naam_alif", "stuk_baa"]],
		[_b._vakken[1].get_center() * Bord.PX, "hokje 1", ["naam_baa", "klank_baa"]],
		[Vector2(4, 4), "woord -1", ["naam_baa", "naam_alif", "naam_baa", "stuk_baa", "klank_baa", "woord_baab"]],
	]
	for g: Array in gevallen:
		_zei.clear()
		_seinen.clear()
		_tik(g[0])
		await _tot_stil()
		gelijk(_seinen[0], g[1], "waar de vinger neerkomt")
		gelijk(_zei, g[2], "een tik op " + g[1])
	_b.tikbaar = false
	_seinen.clear()
	_tik(_b.vak(0).get_center() - _b.position)
	gelijk(_seinen, [], "niet tikbaar")
	_bord_weg()

## Tik je op een letter in een woord, dan staat er in de ballon steeds wat je hoort: eerst zijn naam, en dan wat hij daar zegt. Er bleef "noen" staan terwijl er "na" klonk.
func test_in_de_ballon_staat_wat_de_letter_zegt() -> void:
	Engine.time_scale = 12.0
	for q: Array in [["naab", 0, ["noen", "na"]], ["naab", 1, ["alif", "aa"]], ["naab", 2, ["baa", "b"]], ["ranaa", 0, ["raa", "ra"]], ["naar", 2, ["raa", "r"]]]:
		_bord(q[0], ["goud", "goud", "goud"])
		_tik(_b.vak(q[1]).get_center() - _b.position)
		await _tot_stil()
		gelijk(_seinen.filter(func(s: String) -> bool: return s.begins_with("'") and s != "''"), q[2].map(func(s: String) -> String: return "'%s'" % s), "%s, letter %d" % [q[0], q[1]])
		_bord_weg()

func test_een_tweede_tik_wacht_niet() -> void:
	Engine.time_scale = 12.0
	_bord("baab", ["goud", "goud", "goud"])
	_tik(Vector2(4, 4))
	await beelden(4)
	_zei.clear()
	_tik(Vector2(4, 4))
	await _tot_stil()
	gelijk(_zei.back(), "woord_baab", "meteen het hele woord")
	waar(_zei.size() <= 2, "zonder de rest: %s" % [_zei])
	gelijk(_seinen.count("praat"), 1, "het oor blijft al die tijd dicht")
	_bord_weg()

func test_een_afgebroken_stem_telt_niet() -> void:
	_bord("baab", ["goud", "goud", "goud"])
	_tik(_b.vak(0).get_center() - _b.position)
	await beelden(2)
	Geluid.stem_klaar.emit("ar/naam_baa")      # de vorige, met dezelfde naam, terwijl de nieuwe al klinkt
	gelijk(_b._klinkt, "naam_baa", "het bord wacht op de nieuwe")
	_bord_weg()

func test_vasthouden_laat_de_letter_uitstappen() -> void:
	Engine.time_scale = 6.0
	_bord("baab", ["goud", "goud", "goud"])
	_tik(_b.vak(2).get_center() - _b.position, false)
	var stapte := false
	await beelden(2)
	while _b.stand()["praat"]:
		await beelden()
		stapte = stapte or _b._stapt
	waar(stapte, "hij stapte uit het woord")
	waar(not _b._stapt, "en stapte terug")
	_bord_weg()

func test_een_hokje_komt_even_terug() -> void:
	Engine.time_scale = 12.0
	_bord("baab", ["goud", "goud", "goud"])
	_b.zet_hokje(1, 0.0)
	await beelden(20)
	waar(_b._hokjes[1].te_zien < 0.1, "een rondje")
	_tik(_b._vakken[1].get_center() * Bord.PX)
	await _tot_stil()
	waar(_b._hokjes[1].te_zien > 0.9, "na een tik is het er weer")
	_bord_weg()

# ------------------------------------------------------------------ letters met ogen

func test_letters_met_ogen() -> void:
	for id: String in Woorden.bron()["letters"]:
		var l := LetterFiguur.maak(id, 60.0)
		boom().root.add_child(l)
		gelijk(l.vlak().get_center(), Vector2.ZERO, id + ": het midden ligt op nul")
		waar(l.vlak().size.x > 12.0 and l.vlak().size.y > 25.0 and l.vlak().size.length() < 220.0, "%s: %s" % [id, l.vlak()])
		gelijk(l._punten.size(), int(Woorden.letter(id)["puntjes"]), id + ": lichtjes")
		waar(l.vlak().grow(4.0).has_point((l._kop - l._midden()) * LetterFiguur.PX), id + ": zijn kop zit op zijn lijf")
		for wat: String in LetterFiguur.DUUR: l.doe(wat)
		l.goud = false
		l.lichtjes = false
		await beelden(2)
		l.free()

## Hangt een letter vlak onder de rand (het slot van hoofdstukje 5), dan stuitert, rekt en zwaait hij zo dat zijn ogen en zijn lichtjes in beeld blijven. Heeft hij de ruimte, dan springt hij hoog.
func test_een_letter_springt_niet_uit_beeld() -> void:
	for id: String in ["baa", "alif", "noen", "raa"]:
		var l := LetterFiguur.maak(id, 54.0)
		boom().root.add_child(l)
		var half := l._om.size.y * 0.5 * LetterFiguur.PX
		var hoogst := {}
		for vrij: float in [6.0, INF]:
			l.vrij_boven = vrij
			for wat: String in ["stuiter", "rek", "zwaai"]:
				l.doe(wat)
				for i in 60:
					l._over = LetterFiguur.DUUR[wat] * (1.0 - i / 60.0)
					var h := l._houding()
					var top: float = half + h[0] * LetterFiguur.PX + (l.ruimte().position.y - half) * h[1].y      # zo tekent hij zich: vanaf zijn voet
					hoogst[vrij] = maxf(hoogst.get(vrij, 0.0), l.ruimte().position.y - top)
		waar(hoogst[6.0] <= 8.0, "%s heeft 6 vrij, en komt %.1f omhoog" % [id, hoogst[6.0]])
		waar(hoogst[INF] > 14.0, "%s springt hoog als het kan: %.1f" % [id, hoogst[INF]])
		l.free()

## Een hokje groeit als het oplicht. Voor elke maat letters die de motor nog niet kent maakt hij een nieuw vel van een paar MB: dat mogen er maar een paar zijn.
func test_een_hokje_dat_oplicht_maakt_geen_nieuwe_vellen() -> void:
	_bord("baab", ["goud", "goud", "goud"], Vector2(321, 203))
	await beelden(2)
	_b.set_process(false)
	for f: FontFile in [Stijl.LEES, Stijl.LEES_VET]: f.clear_size_cache(0)      # wat een andere proef al tekende telt niet
	for vol: float in [1.0, 0.5]: for i in 21:
		for q in _b._hokjes:
			q.te_zien = vol
			q.aan = i / 20.0
		_b._lagen["hokjes"].queue_redraw()
		await beelden()
	var maten: Array = Stijl.LEES.get_size_cache_list(0) + Stijl.LEES_VET.get_size_cache_list(0)
	waar(maten.size() in [1, 2, 3, 4], "hoogstens vier maten: %s" % [maten])
	_bord_weg()

## Uitrekenen kost op een trage telefoon een tiende tel per letter: dat gebeurt een keer, en de volgende krijgt hetzelfde plaatje.
func test_een_letter_wordt_een_keer_uitgerekend() -> void:
	var eerste := LetterFiguur.maak("noen", 47.0)
	var tweede := LetterFiguur.maak("noen", 47.0)
	var groter := LetterFiguur.maak("noen", 94.0)
	for soort: String in ["goud", "bleek", "gloed"]:
		waar(eerste._platen[soort] == tweede._platen[soort], soort + ": hetzelfde plaatje")
		waar(eerste._platen[soort] != groter._platen[soort], soort + ": een andere maat is een ander plaatje")
	for naam: String in ["_om", "_punten", "_kop", "_mond", "_dik"]: gelijk(tweede.get(naam), eerste.get(naam), naam)
	waar(groter.vlak().size.y > eerste.vlak().size.y * 1.7, "en dan is hij ook echt groter")
	eerste.goud = false
	eerste.lichtjes = false
	eerste.doe("wiebel")
	waar(tweede.goud and tweede.lichtjes and tweede._doet == "", "wat de een doet, doet de ander niet")
	for l: LetterFiguur in [eerste, tweede, groter]: l.free()

func test_een_letter_vliegt() -> void:
	Engine.time_scale = 10.0
	var l := LetterFiguur.maak("baa", 40.0)
	boom().root.add_child(l)
	await l.vlieg(Vector2(120, 80), 0.6)
	waar(l.position.distance_to(Vector2(120, 80)) < 0.01, "aangekomen: %s" % l.position)
	Hoofd.rust = true
	await l.vlieg(Vector2.ZERO, 0.6)
	gelijk(l.position, Vector2.ZERO, "in de rust meteen")
	l.free()
	Hoofd.rust = false
	Engine.time_scale = 1.0
