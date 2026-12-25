# SPDX-License-Identifier: GPL-3.0-or-later
extends Tuinproef
## Vegen op een beslagen raam (ui/damp.gd, en r.veeg in kern/regie/tuinwerk.gd): het spoor van de letter blijft open, en de rest beslaat weer.

const HOE := {"beeld": "ruit/theeblad", "zinnen": ["begin_groene_pijl"], "romp": ["een_theeblad"], "af": ["stip_stip_twee_glazen"]}

func test_van_een_wit_raam_tot_een_letter_met_ogen() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640)]:
		var r := await _tuin(maat, 6)
		Staat.gegevens["thuis"] = ["baa", "alif", "noen", "raa"]
		gelijk(await _kind(r, r.veeg.bind("taa", HOE)), true, "klaar")
		gelijk(_gezegd, ["begin_groene_pijl", "een_theeblad", "stip_stip_twee_glazen"], "en dat is alles wat Stip zegt")
		var v := r.vlak as Damp
		waar(v != null and is_instance_valid(r.figuur) and r.figuur.letter == "taa", "hij staat er met ogen, en het raam is nog open")
		waar(Rect2(Vector2.ZERO, v.size).encloses(Rect2(r.figuur.position + r.figuur.ruimte().position, r.figuur.ruimte().size)), "helemaal voor het raam")
		gelijk(v._glazen.map(func(g: Array) -> bool: return g[2]), [true, true], "met twee glazen thee")
		waar(v._glazen[0][0].x > v._glazen[1][0].x and v._glazen[0][0].distance_to(v._glazen[1][0]) > 40.0, "naast elkaar: %s" % [v._glazen])
		gelijk(Staat.gegevens["geschreven"]["taa"]["gleuf"], 1, "het telt als een letter in de gleuf")
		await _kind(r, r.nazeggen.bind("taa"))
		await r.ruit_poot()
		gelijk(v._glazen.map(func(g: Array) -> bool: return g[2]), [true, false], "de poot pakte er een weg")
		waar(v._glazen[0][1] > 1.1, "en schoof het andere naar voren")
		await r.thuis("taa")
		await beelden(2)
		gelijk([r.vlak, is_instance_valid(v), "taa" in Staat.gegevens["thuis"], r.les()], [null, false, true, false], "thuis: het raam is dicht, en er is een speldje bij")
		await _weg()

func test_gaat_de_letter_weg_dan_gaat_het_raam_dicht() -> void:
	var r := await _tuin()
	await _kind(r, r.veeg.bind("taa", HOE))
	r.weg_met_figuur()
	await beelden(3)
	gelijk([r.vlak, r.les()], [null, false], "het raam is ook weg")
	await _weg()

## Het kind veegt alles schoon, kriskras, en nergens van de pijl af. Dan ziet het nog geen letter, en niemand zegt er iets van. Daarna kan het gewoon.
func test_alles_schoonvegen_is_nog_geen_letter() -> void:
	var r := await _tuin()
	var keer := [0]
	var af: Variant = await _kind(r, r.veeg.bind("taa", HOE), func(_r: Regie, v: TekenVlak) -> bool:
		if not _mag(v): return true
		if keer[0] >= 14:
			if v._romp: return false
			_verder(v)
			return true
		keer[0] += 1
		var y: float = v.size.y * keer[0] / 15.0
		_pen_neer(v, Vector2(20.0, y))
		for i in 20: _pen_naar(v, Vector2(20.0 + i * 16.0, y + (6.0 if i % 2 == 0 else -6.0)))
		_pen_op(v)
		if keer[0] == 14: gelijk([v._romp, v._lichtjes.size(), v._keer], [false, 0, 1], "er staat nog geen letter, en het telt niet als een poging")
		return true)
	gelijk(af, true, "en daarna komt hij gewoon")
	waar(_gezegd.all(func(z: String) -> bool: return z in ["begin_groene_pijl", "een_theeblad", "stip_stip_twee_glazen"]), "er komt niemand iets van zeggen: %s" % [_gezegd])
	await _weg()

## Een kind dat niet loslaat, en onderweg ook de rest van het raam schoonveegt. Met licht is dat kliederen, op een raam hoort het erbij.
func test_in_een_veeg_de_hele_ruit() -> void:
	var r := await _tuin()
	var af: Variant = await _kind(r, r.veeg.bind("taa", HOE), func(_r: Regie, v: TekenVlak) -> bool:
		if not _mag(v): return true
		if v._romp or v._keer > 1:
			gelijk([v._romp, v._keer], [true, 1], "het spoor is open, in een keer")
			return false
		_pen_neer(v, v._punt[0])
		for i in v._punt.size():
			_pen_naar(v, v._punt[i])
			if i % 6 == 3: for y: float in [v.size.y - 12.0, v._punt[i].y]: _pen_naar(v, Vector2(v._punt[i].x, y))
		_pen_op(v)
		return true)
	gelijk(af, true, "en de letter komt")
	await _weg()

## Een tikje, een rondje, een groot rondje eromheen, of een veeg over allebei: elk kind doet het anders.
func test_elk_rondje_telt() -> void:
	var doe := {
		"een tikje": func(v: TekenVlak, g: Vector2) -> void: _tikje(v, g + Vector2(9, -7)),
		"een rondje": func(v: TekenVlak, g: Vector2) -> void: _rondje(v, g, 14.0),
		"een groot rondje": func(v: TekenVlak, g: Vector2) -> void: _rondje(v, g, 27.0),
		"een veeg over allebei": func(v: TekenVlak, _g: Vector2) -> void:
			_pen_neer(v, v._gaten[0] + Vector2(30, 0))
			for i in 12: _pen_naar(v, (v._gaten[0] + Vector2(30, 0)).lerp(v._gaten[1] - Vector2(30, 0), i / 11.0))
			_pen_op(v),
		"een rondje om allebei": func(v: TekenVlak, _g: Vector2) -> void:
			var m := (v._gaten[0] + v._gaten[1]) * 0.5
			var ruim := Vector2(v._gaten[0].distance_to(m) + v._dik * 2.0, v._dik * 2.0)
			_pen_neer(v, m + Vector2(ruim.x, 0))
			for i in 41: _pen_naar(v, m + Vector2.from_angle(i / 40.0 * TAU) * ruim)
			_pen_op(v)}
	for wat: String in doe:
		var r := await _tuin()
		var halen := [0]
		await _kind(r, r.veeg.bind("taa", HOE), func(_r: Regie, v: TekenVlak) -> bool:
			if not v._romp: return false
			if not _mag(v) or v._lichtjes.size() >= 2: return true
			halen[0] += 1
			doe[wat].call(v, v._gaten[v._lichtjes.size()])
			return halen[0] < 5)
		gelijk(halen[0], 1 if wat.ends_with("allebei") else 2, wat)
		await _weg()

func _rondje(v: TekenVlak, m: Vector2, straal: float) -> void:
	_pen_neer(v, m + Vector2(straal, 0))
	for i in 25: _pen_naar(v, m + Vector2.from_angle(i / 24.0 * TAU) * straal)
	_pen_op(v)

## Staat het spoor er, dan mag het kind ook ergens anders vegen: daar komt geen lichtje, en ook niemand zoeken.
func test_ergens_anders_vegen_roept_geen_lichtje() -> void:
	var r := await _tuin()
	var keer := [0]
	await _kind(r, r.veeg.bind("taa", HOE), func(_r: Regie, v: TekenVlak) -> bool:
		if not v._romp or keer[0] >= 4: return false
		if not _mag(v): return true
		keer[0] += 1
		_rondje(v, Vector2(v.size.x * [0.2, 0.5, 0.8, 0.5][keer[0] - 1], v.size.y * [0.9, 0.92, 0.88, 0.08][keer[0] - 1]), 12.0)
		gelijk(v._lichtjes.size(), 0, "geen lichtje bij veeg %d" % keer[0])
		return true)
	waar(not "lichtje_zoekt" in _gezegd, "en Stip zegt niets: %s" % [_gezegd])
	await _weg()

## Het toestel draait middenin: wat open was blijft open, en het gaat gewoon verder. En nog eens, als er al een glas staat.
func test_draaien() -> void:
	var r := await _tuin()
	var stand := {"stap": 0, "licht": 0}
	var af: Variant = await _kind(r, r.veeg.bind("taa", HOE), func(_r: Regie, v: TekenVlak) -> bool:
		if not _mag(v): return true
		match int(stand["stap"]):
			0:
				_pen_neer(v, v._punt[0])
				for i in 50: _pen_naar(v, v._punt[i])
				_pen_op(v)
				stand["licht"] = v._raak.count(1)
				_vp.size = Vector2i(600, 900)
			1:
				gelijk([v._raak.count(1), v.size.x > 345.0], [stand["licht"], true], "het licht van de letter bleef, op een breder raam")
				waar(stand["licht"] > 40, "er was al een stuk open: %d" % stand["licht"])
			2:
				if not v._romp:
					_verder(v)
					return true
				_rondje(v, v._gaten[0], 12.0)
				_vp.size = Vector2i(360, 640)
			_:
				if v._lichtjes.size() < 2: _rondje(v, v._gaten[v._lichtjes.size()], 12.0)
				return true
		stand["stap"] += 1
		return true)
	gelijk([af, stand["stap"]], [true, 3], "en hij komt af")
	var v := r.vlak as Damp
	for i in 2: waar(absf(v._glazen[i][0].x) < 80.0 and v._glazen[i][2], "elk glas staat in het raam: %s" % [v._glazen])
	await _weg()

func test_stoppen_middenin() -> void:
	var r := await _tuin()
	var uit := _start(r.veeg.bind("taa", HOE))
	await _tot(func() -> bool: return _mag(r.vlak), "het raam")
	_pen_neer(r.vlak, r.vlak._punt[0])
	Hoofd.nu.stop_verhaal()
	await beelden(5)
	gelijk(uit, [false, true], "hij weet dat het niet af is")
	ruim_op()

# ------------------------------------------------------------------ vrij

func test_zomaar_op_het_raam_tekenen() -> void:
	var r := await _tuin()
	var uit := _start(r.veeg_vrij)
	await beelden(2)
	var v := r.vlak as Damp
	waar(v != null and v.vrij and not uit[1], "het raam is open")
	for k in 3:
		_pen_neer(v, Vector2(60 + k * 60, 60))
		for i in 20: _pen_naar(v, Vector2(60 + k * 60 + i * 4, 60 + i * 9))
		_pen_op(v)
	await beelden(5)
	waar(r.vlak == v and not uit[1], "tekenen mag zo vaak als het kind wil")
	v.get_node("toeter_klaar").pressed.emit()
	await beelden(3)
	gelijk([uit[1], r.vlak, r._wacht["soort"]], [true, null, ""], "een tik op het vinkje, en het is klaar")
	uit = _start(r.veeg_vrij)
	await beelden(2)
	waar(r.vlak is Damp and not uit[1], "en het mag nog eens")
	r.vlak._stil = 9.0
	r.tuinwerk("vegen")._niets_s = TuinBasis.UITGESPEELD_S - 0.01
	await _tot(func() -> bool: return r.vlak == null, "doet het kind niets, dan gaat het raam vanzelf dicht", 40)
	await _weg()

## Het verhaal wacht op een tik, en het kind speelt met het raam. Tikt het op wat het verhaal wil, dan gaat dat voor, en is het raam meteen dicht.
func test_het_verhaal_gaat_voor() -> void:
	var r := await _tuin()
	r.grapjes["klimop"] = r.veeg_vrij
	var uit := _start(r.tik.bind("regenton", ["hint_regenton"]))
	await beelden(2)
	r.wereld.getikt.emit("klimop")
	await beelden(3)
	waar(r.vlak is Damp and not uit[1], "het kind speelt, en het verhaal wacht")
	gelijk(r.stand()["wacht"], {"soort": "tik", "wat": "regenton"}, "op hetzelfde")
	r.wereld.getikt.emit("regenton")
	await beelden(4)
	gelijk([uit[0], r.vlak], ["regenton", null], "het verhaal gaat verder, en het raam is dicht")
	await _weg()

## Wat er vast klaargezet wordt voor het kind eraan begint: elk stukje kan los, en laat niets achter.
func test_vooruit() -> void:
	var r := await _tuin()
	var bij := Control.new()
	bij.size = Vector2(360, 640)
	r.wereld.add_child(bij)
	var stukken := Tuinwerk.vooruit(["veeg:taa", "planten:noen,baa,taa,waaw", "ruil:nabaat:banaat", "gat:noer:naar", "stap:jad"])
	waar(stukken.size() > 12, "%d stukjes" % stukken.size())
	stukken.append_array(Tuinwerk.vooruit(["gat:noer"]))      # met maar een woord weet het niet waar het gat komt, en dat mag
	for s in stukken:
		s.call(bij)
		await beelden()
	gelijk([r.vlak, r.bord, Staat.gegevens.get("planten", {})], [null, null, {}], "het spel merkt er niets van")
	bij.free()
	await _weg()

## Een letter uitrekenen kost op een trage telefoon een tiende tel: een met ogen, en een op het bord onder de hand. Wat er in een stuk bij komt staat daarom al klaar.
func test_wat_klaarstaat_is_genoeg() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640), Vector2i(390, 844)]:
		LetterFiguur._gemaakt.clear()
		TuinBasis._gemaakt.clear()
		Schrift._bekend.clear()
		var r := await _tuin(maat, 10)
		Staat.gegevens["thuis"] = Staat.BEGIN[10]["thuis"].duplicate()
		r.paneel.leg()
		var bij := Control.new()
		bij.size = Vector2(maat)
		Hoofd.nu.add_child(bij)
		for s in Tuinwerk.vooruit(["veeg:taa", "ruil:nabaat:banaat", "gat:noer:naar"]):
			s.call(bij)
			await beelden()
		bij.free()
		var al := _uitgerekend()
		waar(al.size() > 40, "%d stuks" % al.size())
		for onder: bool in [true, false]:                     # eerst mis, dan goed
			var uit := _start(r.ruil_lichtjes.bind("nabaat", "banaat"))
			await _tot(func() -> bool: return _mag(r.vlak), "de lichtjes")
			_tikje(r.vlak, r.vlak._op_vlak() * (Schrijver.puntjes("baa_begin")[0] if onder else Schrijver.puntjes("noen_begin")[0]))
			if onder: await _tot(func() -> bool: return r.bord != null and r.bord.woord == "banaat" and r.vlak == null, "banaat")
			else: await _tot(func() -> bool: return uit[1], "nabaat")
			r.sluit_vlak()
			r.sluit_bord()
			if onder:
				await _weg()
				r = await _tuin(maat, 10)
				Staat.gegevens["thuis"] = Staat.BEGIN[10]["thuis"].duplicate()
				r.paneel.leg()
		for teken: String in ["alif_eind", "waaw_eind"]:
			var uit := _start(r.vul_het_gat.bind("noer", 1, {"ook": {"alif": "naar"}, "plaatjes": {"waaw": "lantaarn", "alif": "vlam"}}))
			await _tot(func() -> bool: return _mag(r.vlak), "het gat")
			for l: String in ["waaw", "alif"]: r.tuinwerk("gat")._op_de_rand(l)
			_streek(r.vlak, teken)
			await _tot(func() -> bool: return uit[1], teken)
		r.sluit_bord()
		gelijk(_uitgerekend().filter(func(k: String) -> bool: return k not in al), [], "%s: er kwam niets meer bij" % maat)
		await _weg()

func _uitgerekend() -> Array:
	var uit := LetterFiguur._gemaakt.keys()
	for bron: Dictionary in [Schrift._bekend, TuinBasis._gemaakt]: for k: Variant in bron: for q: Variant in bron[k]._platen: uit.append("%s %s %d" % [k, q, bron[k].get_instance_id()])
	return uit
