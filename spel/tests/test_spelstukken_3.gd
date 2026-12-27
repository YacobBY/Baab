# SPDX-License-Identifier: GPL-3.0-or-later
extends Tuinproef
## De kleine spelstukken die verhaal 3 nodig heeft: een letter die voordoet hoe hij in een woord staat, een bord uit je tas, een ding dat zijn eigen woord zegt, een bord dat niet van voren naar
## achteren af komt, en wat er vast klaargezet wordt.

func _in(nr: int, maat := Vector2i(360, 640)) -> Regie:
	var r := await _tuin(maat, nr)
	Staat.gegevens["thuis"] = Staat.BEGIN[nr]["thuis"].duplicate()
	Staat.gegevens["tas"] = Staat.BEGIN[nr]["tas"].duplicate()
	r.paneel.leg()
	return r

## Kaaf stapt in het woord op de deur: hij past los op het bord, laat zijn krul thuis, en krijgt zijn arm. Dan is zijn plek weer leeg, en schrijft het kind hem op hetzelfde bord.
func test_kaaf_doet_het_voor() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640), Vector2i(390, 844)]:
		var r := await _in(12, maat)
		var af: Variant = await _kind(r, r.stap_in_het_bord.bind("kitaab", 0, {"al": [2, 3], "zinnen": ["kaaf_laat_zijn_krul_thuis"]}))
		gelijk([af, r.bord.woord, r.bord.stand()["standen"]], [true, "kitaab", ["gat", "dof", "goud", "goud"]], "%s: de plek is weer voor het kind" % maat)
		gelijk(_gezegd.count("kaaf_laat_zijn_krul_thuis"), 1, "en Stip zegt het een keer")
		var hangt := r.bord
		waar(await _kind(r, r.schrijf_bord.bind("kitaab", {"wie": ["kind", "kind", "er", "er"], "hulp": ["gleuf", "pijlen"], "streepje": ["hoofd", ""]})), "het kind schrijft hem")
		gelijk([r.bord == hangt, r.bord.stand()["standen"]], [true, ["goud", "goud", "goud", "goud"]], "op hetzelfde bord")
		await _weg()

## Elke streek van een letter doet mee: de krul van Kaaf is er aan het begin, zijn arm aan het eind. Een letter met een streek blijft zoals hij was.
func test_elke_streek_stapt_mee() -> void:
	var r := await _in(12)
	r.toon_bord("kitaab", [])
	var n := TuinInstap.Instap.new()
	n.zet(r.bord, Woorden.woord("kitaab"), 0)
	r.bord.add_child(n)
	n.toon(0)
	gelijk(n._strepen(0).size(), 2, "los: de kar en zijn krul")
	var hout := Rect2(Vector2.ZERO, r.bord.size / PixelVak.PX).grow(-Bord.LIJST)
	for s: Array in n._strepen(0): waar(hout.encloses(Schrijver.kader([s[0]])), "los past hij op het bord: %s in %s" % [Schrijver.kader([s[0]]), hout])
	n._l[0]["d"] = 1.0
	gelijk(n._strepen(0).size(), 2, "in het woord: zijn romp en zijn arm")
	waar(n._strepen(0)[1][0][0].y > n._strepen(0)[1][0][-1].y or n._strepen(0)[1][0][0].y < n._strepen(0)[0][0][-1].y, "de arm zit boven zijn romp: %s" % [Schrijver.kader([n._strepen(0)[1][0]])])
	gelijk(n._strepen(1), [], "en de anderen staan gewoon op het bord")
	var jad := TuinInstap.Instap.new()
	r.sluit_bord()
	r.toon_bord("jad", [])
	jad.zet(r.bord, Woorden.woord("jad"))
	jad.toon(0)
	gelijk(jad._strepen(0).size(), 1, "Jaa heeft er maar een")
	jad.free()
	await _weg()

## De viskraam: eerst Kaaf achteraan, en dan pas springt Sien erbij. Andersom staat er even een naar woord in goud.
func test_niet_van_voren_naar_achteren() -> void:
	var r := await _in(14)
	var gezien := {}
	var af: Variant = await _kind(r, r.schrijf_bord.bind("samak", {"wie": ["tas", "er", "kind"], "volgorde": [2, 0], "hulp": "pijlen", "na": func(i: int) -> void: gezien[i] = r.bord.stand()["standen"].duplicate()}),
		func(r_: Regie, _v: TekenVlak) -> bool:
			var s: Array = r_.bord.stand()["standen"]
			waar(not (s[0] == "goud" and s[2] != "goud"), "Sien staat er nooit zonder Kaaf: %s" % [s])
			return false)
	gelijk([af, r.bord.stand()["standen"], gezien.keys()], [true, ["goud", "goud", "goud"], [2, 0]], "eerst Kaaf, dan Sien")
	await _weg()

## Het deksel hupt uit de tas en is een bord; daarna zit het er weer in. Zit het er niet in, dan komt het bord toch.
func test_een_bord_uit_de_tas() -> void:
	var r := await _in(13)
	waar("deksel" in Staat.tas, "het deksel zit in de tas")
	gelijk(await _kind(r, r.bord_uit_de_tas.bind("deksel", "laa")), true, "eruit")
	gelijk([r.bord.woord, r.bord.stand()["standen"]], ["laa", ["goud", "goud"]], "en het is te lezen")
	waar(await _kind(r, r.lees.bind("laa", false)) != "", "gelezen")
	await _kind(r, r.bord_in_de_tas)
	gelijk([r.bord, "deksel" in Staat.tas], [null, true], "en weer erin")
	Staat.gegevens["tas"].erase("deksel")
	r.paneel.leg()
	gelijk([await _kind(r, r.bord_uit_de_tas.bind("deksel", "laa")), r.bord.woord], [true, "laa"], "wie het niet heeft leest het ook")
	await _weg()

## De trommel zegt nee, zo vaak als het kind wil. Er komt geen bord bij.
func test_een_ding_zegt_zijn_eigen_woord() -> void:
	var r := await _in(13)
	r.grapjes["bloembed"] = r.ding_zegt.bind("bloembed", "laa")
	for keer in 3:
		r.wereld.getikt.emit("bloembed")
		await _tot(func() -> bool: return r._spreekt == "" and not r._uit_de_tas()._zegt, "uitgesproken")
		gelijk([_gezegd.count("woord_laa") > 0 or r._uit_de_tas()._zegt == false, r.bord], [true, null], "tik %d" % keer)
	waar(not r._zei_bij.has("bloembed"), "en het mag meteen weer")
	await _weg()

## De laatste bladzijde van het grote boek: het woord van het briefje. Alleen de middelste letter is wakker, en van de andere twee kent het kind de naam nog niet.
func test_het_woord_van_het_briefje() -> void:
	var r := await _in(14)
	gelijk(await _kind(r, r.boek_open.bind("daw", {"standen": ["dof", "goud", "dof"]})), true, "de bladzijde ligt open")
	gelijk([r.bord.woord, r.bord.stand()["standen"], Woorden.woord("daw")["letters"][1]["wie"]], ["daw", ["dof", "goud", "dof"], "waaw"], "Waaw is wakker")
	gelijk([r.bord._w["leesbaar"], r.bord._w["hokjes"]], [false, []], "en er hangt nog geen hokje onder: lezen doet het kind dit woord pas in verhaal 7")
	r.boek_weg()
	await _weg()

func test_klaarzetten_met_een_rondje() -> void:
	var bij := Control.new()
	bij.size = Vector2(360, 640)
	boom().root.add_child(bij)
	for wat: String in ["toeter:laam:rondje", "toeter:laam:streepje", "toeter:alif:vogeltje", "kitaab", "kwast:arnab"]:
		var stukken := Bordwerk.vooruit([wat])
		waar(not stukken.is_empty(), wat)
		for s: Callable in stukken: s.call(bij)
	bij.queue_free()

## Per hoofdstukje staat er welke scripts het nodig heeft. Wat een script bij naam noemt staat ervoor in de rij: anders komt dat in een klap mee, en staat een trage telefoon dan stil.
func test_welke_scripts_er_klaarstaan() -> void:
	var alles: Dictionary = Hoofd.VERHAAL_2.merged(Hoofd.VERHAAL_3)
	var klassen := {}
	for pad: String in alles:
		if not ResourceLoader.exists(pad):
			fout("dit script is er niet: " + pad)
			continue
		var naam := (load(pad) as GDScript).get_global_name()
		if naam != &"": klassen[str(naam)] = pad
	for nr in range(11, 16):
		var rij: Array = Hoofd.VERHAAL_2.keys().filter(func(p: String) -> bool: return nr in Hoofd.VERHAAL_2[p]) + Hoofd.VERHAAL_3.keys().filter(func(p: String) -> bool: return nr in Hoofd.VERHAAL_3[p])
		waar(rij.size() > 3, "%d heeft er een paar nodig" % nr)
		for i in rij.size():
			var kaal := RegEx.create_from_string("#.*").sub(FileAccess.get_file_as_string(rij[i]), "", true)
			for k: String in klassen: if klassen[k] != rij[i] and RegEx.create_from_string("\\b%s\\b" % k).search(kaal) != null:
				waar(rij.find(klassen[k]) >= 0 and rij.find(klassen[k]) < i, "%d: %s noemt %s, en die staat er niet voor" % [nr, rij[i].get_file(), k])
			var basis: Script = (load(rij[i]) as GDScript).get_base_script()
			if basis != null and alles.has(basis.resource_path): waar(rij.find(basis.resource_path) >= 0 and rij.find(basis.resource_path) < i, "%d: %s bouwt op %s" % [nr, rij[i].get_file(), basis.resource_path.get_file()])

## Aan het eind wappert je boekje mee met de letters die zwaaien, en daarna ligt het weer dicht.
func test_het_boekje_wappert() -> void:
	var r := await _in(13)
	Hoofd.rust = false
	r.paneel.wapper(1)
	var k: Control = r.paneel.vakje("tas/boekje")
	var verst := 0.0
	var t := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t < 900:
		await beelden()
		verst = maxf(verst, k.klap)
	Hoofd.rust = true
	waar(verst > 0.6, "het gaat open: %s" % verst)
	gelijk(k.klap, 0.0, "en weer dicht")
	await _weg()

## Zegt de leeuw sst, dan is zijn mond klein en rond op zijn portret. Hoe de zin klinkt blijft daarnaast gewoon zoals hij was.
func test_het_gezicht_bij_sst() -> void:
	var r := await _in(12)
	for id: String in ["leeuw_sst", "leeuw_sst_rondje", "leeuw_kom_maar_binnen"]:
		await _kind(r, r.zeg.bind(id))
		gelijk([r.paneel.hoofd.wie.get_slice("@", 0), r.paneel.hoofd.gevoel], ["leeuw", "sst"], id)
	await _weg()

## Waar het licht in de gleuf ook gebleven is: de haal die vlakken() aan de proefspeler geeft doet altijd iets. Boven op een tandje was hij soms net te kort om als schrijven te tellen, en dan
## bleef een proefspeler daar voorgoed hangen (Taa op de boekdeur, na twee keer iets anders).
func test_elke_haal_doet_iets() -> void:
	var keer := 0
	for maat: Vector2 in [Vector2(344, 352), Vector2(374, 352), Vector2(464, 330)]:
		for q: Array in [["kitaab", 1], ["jamien", 1], ["jasaar", 1], ["samak", 1], ["banaat", 0], ["noer", 0], ["samak", 0], ["man_antoem", 4], ["nabiel", 1]]:
			var v := TekenVlak.new()
			boom().root.add_child(v)
			v.size = maat
			v.leg_bord(q[0], Woorden.woord(q[0])["letters"].map(func(_l: Dictionary) -> String: return "dof"), {"schrijft": [q[1]]})
			for tot in range(2, 60, 2):
				v.vraag_letter(q[1], "gleuf")
				v.bord.lig_stil()
				v._ligt_goed()
				if tot >= v._punt.size(): break
				for i in tot: v._raak[i] = 1
				v._lijnen.append(PackedVector2Array([v._punt[0], v._punt[tot - 1]]))
				for haal in 40:
					var k := v.vlakken()
					if k.is_empty() or v._romp: break
					var voor: int = v._raak.count(1)
					var namen: Array = k.keys().filter(func(n: String) -> bool: return n != "pen_van" and n != "pen_naar")
					v._neer(k["pen_van"].get_center().round(), 0)
					for n: String in namen: v._sleep(k[n].get_center().round())
					v._sleep(k["pen_naar"].get_center().round())
					v._op()
					keer += 1
					if v._raak.count(1) == voor and not v._romp:
						fout("deze haal doet niets: %s %s letter %d tot %d: van %s naar %s, beurt %s" % [maat, q[0], q[1], tot, k["pen_van"].get_center(), k["pen_naar"].get_center(), v.beurt()])
						break
			v.free()
	waar(keer > 1500, "en dat zijn er genoeg: %d" % keer)
