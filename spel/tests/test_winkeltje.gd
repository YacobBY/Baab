# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
## Het winkeltje: kloppen de punten in winkeltje.json met het beeld, telt een tik op precies dat wat Stip noemt, is het overal helemaal in beeld, is de goot echt Raa (en met zijn gaatje Zaaj), en doet winkeltje.gd wat het zegt?
const POTTEN := ["kersen", "olijven", "suiker", "banaan", "amandel"]
const DINGEN := ["winkelbord", "pot_kersen", "pot_olijven", "pot_suiker", "pot_banaan", "pot_amandel", "toonbank", "blink", "emmer", "ijskar", "ijskarbord", "toetervoet", "toeter", "knikkerbaan", "knikker", "knikkerpan", "zaynbord", "voor_banaan", "voor_amandel", "rolt", "zeepbel", "leitje", "krukken", "kruk", "kruk2", "grootijs", "jouwijs"]
const BEELDJES := ["winkelbord", "winkelbord#licht", "pot_kersen", "pot_kersen#op", "pot_suiker#op", "pot_banaan", "emmer", "emmer#golf", "ijskar#dicht", "ijskar#kier0", "ijskar#kier1", "ijskar#open0", "ijskar#open1", "ijskarbord", "ijskarbord#licht", "toeter#0", "toeter#stoot0", "toeter#stoot1",
	"knikkerbaan", "knikkerbaan#gat", "knikkerbaan#glad", "knikker", "knikker#rolt0", "knikker#rolt3", "knikker#erin", "knikkerpan", "knikkerpan#in", "voor_banaan", "voor_amandel", "rolt#kers0", "rolt#kers3", "rolt#kers_schoon", "rolt#olijf0", "rolt#olijf_schoon", "zeepbel#0", "zeepbel#plop",
	"leitje", "leitje#nat", "krukken#twee", "krukken#een", "kruk", "kruk2", "grootijs#komt0", "grootijs#komt2", "grootijs#staat", "grootijs#gelikt", "grootijs#gelikt2", "grootijs#leeg", "jouwijs#banaan", "jouwijs#amandel", "jouwijs#leeg", "ijsje#0", "ijsje#3", "ijsje#0_dubbel", "ijsje#3_dubbel"]
const STRAKS := ["voor_banaan", "voor_amandel", "rolt", "zeepbel", "leitje", "zaynbord", "kruk2", "grootijs", "jouwijs", "ijsje_0", "ijsje_19"]      ## die zijn er pas als het verhaal ze neerzet
const VOORAAN := ["speler", "maatje", "stip_ijskar", "stip_knikkerbaan", "stip_toeter", "stip_beer", "stip_voor_banaan"]
const BORDEN := {"winkel": ["winkelbord", "winkelbord", "doekkaan"], "ijskar": ["ijskarbord", "ijskarbord", "kathier"], "kruk": ["kruk", "kruk", "doebb"], "kersen": ["pot_kersen", "pot_kersen", "karaz"], "olijven": ["pot_olijven", "pot_olijven", "zajtoen"], "suiker": ["pot_suiker", "pot_suiker", "soekkar"], "zayn": ["zaynbord", "zaynbord", "zajn"], "leitje": ["leitje", "leitje#nat", ""]}
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]
## "Waar Stip op wijst" in VERHAAL-4.md, en wat ze verder noemt: de platen die daarbij horen, en welke tik telt.
const WIJST := {
	"de knikkerbaan": [[["knikkerbaan", "knikkerbaan"], ["knikker", "knikker"]], ["ding:knikkerbaan"]],
	"de baan met een knikker in het gaatje": [[["knikkerbaan", "knikkerbaan#gat"], ["knikker", "knikker#erin"]], ["ding:knikkerbaan"]],
	"de ijskar": [[["ijskar", "ijskar#dicht"], ["ijskarbord", "ijskarbord#licht"]], ["ding:ijskar"]],
	"de kruk": [[["kruk", "kruk"]], ["ding:kruk"]],
	"de toeter": [[["toeter", "toeter#0"], ["toetervoet", "toetervoet"]], ["ding:toeter"]],
	"de emmer": [[["emmer", "emmer"]], ["ding:emmer"]],
	"de pot met kersen": [[["pot_kersen", "pot_kersen"]], ["ding:pot_kersen"]],
	"de pot met olijven": [[["pot_olijven", "pot_olijven"]], ["ding:pot_olijven"]],
	"de suikerpot": [[["pot_suiker", "pot_suiker"]], ["ding:pot_suiker"]],
	"het bord van het winkeltje": [[["winkelbord", "winkelbord"]], ["ding:winkelbord"]],
	"het grote ijs": [[["grootijs", "grootijs#staat"]], ["ding:grootijs"]],
	"de banaan": [[["voor_banaan", "voor_banaan"]], ["ding:voor_banaan"]],
	"de amandel": [[["voor_amandel", "voor_amandel"]], ["ding:voor_amandel"]],
}
const EVEN := ["grootijs", "voor_banaan", "voor_amandel"]      ## na zijn beurt weer weg

var plek: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/winkeltje/winkeltje.json"))

static func _v(p: Array) -> Vector2: return Vector2(p[0], p[1])
static func _om(q: Dictionary) -> Rect2: return Rect2(_v(q["midden"]) - Vector2(q["breed"], q["hoog"]) / 2.0, Vector2(q["breed"], q["hoog"]))
static func _vier(p: Array) -> Rect2: return Rect2(p[0], p[1], p[2], p[3])

func _beeld(q: Platen.Plaat) -> Image: return q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))
func _ding(id: String) -> Dictionary: return Platen.plek("winkeltje")["dingen"].filter(func(d: Dictionary) -> bool: return d["id"] == id)[0]

func _hoek(id: String, naam: String) -> Vector2:
	var d := _ding(id)
	return Platen.op_plek(Platen.plek("winkeltje"), d["x"], d["z"], d["y"]) + Platen.ding("winkeltje", naam).schuif

## Alles wat er van dit beeldje te zien is, als punten op de plek.
func _punten(id: String, naam: String, stap := 1) -> Array[Vector2]:
	var img := _beeld(Platen.ding("winkeltje", naam))
	var hoek := _hoek(id, naam)
	var uit: Array[Vector2] = []
	for y in range(0, img.get_height(), stap): for x in range(0, img.get_width(), stap): if img.get_pixel(x, y).a > 0.5: uit.append(hoek + Vector2(x + 0.5, y + 0.5))
	return uit

func _kleur(id: String, naam: String, p: Vector2) -> Color:
	var img := _beeld(Platen.ding("winkeltje", naam))
	var q := Vector2i((p - _hoek(id, naam)).floor())
	return img.get_pixelv(q) if Rect2i(Vector2i.ZERO, img.get_size()).has_point(q) else Color(0, 0, 0, 0)

func _dekt(d: Node2D, p: Vector2) -> bool:
	var tex := d.lijf().texture as AtlasTexture
	var q := Vector2i((p - (d.vlak() as Rect2).position).floor())
	return Rect2i(Vector2i.ZERO, Vector2i(tex.region.size)).has_point(q) and tex.atlas.get_image().get_pixelv(Vector2i(tex.region.position) + q).a > 0.5

func _ervoor(d: Node2D, vak: Rect2) -> int:
	var n := 0
	for y in range(int(vak.position.y), int(vak.end.y), 2): for x in range(int(vak.position.x), int(vak.end.x), 2): if _dekt(d, Vector2(x + 0.5, y + 0.5)): n += 4
	return n

## De plek zoals het verhaal hem heeft: jij en Stip vooraan, en de wasbeer achter haar toonbank als ze al getekend is.
func _wereld(maat := MATEN[0], leeg := false) -> Scherm:
	var h := await hoofd(maat)
	var w := await h.ga("wereld", {"plek": "winkeltje", "speler": "" if leeg else "konijn", "maatje": "" if leeg else Reis.SPELERS["maatje"]})
	w.zet_vrij(maat.y - maxf(maat.y - 324.0 * maat.x / 270.0, 228.0 * maat.x / 480.0 if maat.x < 600 else 260.0))
	if not leeg and Platen.heeft("dieren", "wasbeer/rust/0"): w.zet_dier({"id": "wasbeer", "plaat": "wasbeer", "staplek": "wasbeer"})
	await beelden(3)
	return w

func test_alles_is_er() -> void:
	var p := Platen.plek("winkeltje")
	for id: String in DINGEN + range(20).map(func(i: int) -> String: return "ijsje_%d" % i): waar(p["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == id), "ding " + id)
	for n: String in BEELDJES: waar(Platen.heeft_ding("winkeltje", n), "beeldje " + n)
	for s: String in VOORAAN + ["wasbeer", "beer", "beer_twee", "zayn", "zayn_zit", "stip_kruk", "stip_grootijs", "grootijs", "stip_winkelbord", "stip_pot_suiker", "stip_leitje", "stip_raam"]: waar(p["staan"].has(s), "staplek " + s)
	for id: String in STRAKS: waar(_beeld(Platen.ding("winkeltje", _ding(id)["beeld"][0])).get_used_rect().size == Vector2i.ZERO, id + " is er nog niet")
	for k: String in ["bord", "ijskar", "kruk", "knikkerbaan", "toeter", "potten", "voor", "raam", "leitje", "grootijs"]: waar(plek["zoom"].has(k), "zoom op " + k)
	for k: String in ["bolletjes", "grootijs", "beer", "bananen", "amandelen", "kersen", "olijven", "suiker", "kraampje"]: waar(Platen.heeft("licht8", k), "plaatje van licht " + k)
	for id: String in ["kathier", "kabier", "doebb", "mawz", "lawz", "karaz", "zajtoen", "soekkar", "doekkaan"]: waar(Platen.heeft("licht8", str(Woorden.woord(id).get("plaatje", ""))), "%s heeft zijn plaatje: %s" % [id, Woorden.woord(id).get("plaatje", "")])

## Alles waar je op tikt is groot genoeg, en niets ligt over elkaar. De twee potten vooraan staan voor de ijskar: dat is bij de laatste keuze, en dan zegt het beeld zelf wie je raakt.
func test_tikvlakken() -> void:
	for maat in MATEN:
		var w := await _wereld(maat, true)
		w.zet_beeld("grootijs", "grootijs#staat")
		for vooraan: bool in [false, true]:
			if vooraan: for wat: String in Winkeltje.SMAKEN: w.zet_beeld("voor_" + wat, "voor_" + wat)
			await beelden(2)
			var v: Dictionary = w.vlakken()
			for id: String in ["winkelbord", "emmer", "ijskar", "toeter", "knikkerbaan", "kruk", "grootijs"] + POTTEN.map(func(q: String) -> String: return "pot_" + q) + (["voor_banaan", "voor_amandel"] if vooraan else []): waar(v.has("ding:" + id), "%s is aan te tikken op %s" % [id, maat])
			waar(v.has("uitgang:strand"), "en door het raam ga je naar het strand")
			for a: String in v:
				waar(v[a].size.x >= 48.0 and v[a].size.y >= 48.0, "%s is groot genoeg op %s: %s" % [a, maat, v[a].size])
				for b: String in v: if a < b and not (a == "ding:ijskar" and b.begins_with("ding:voor_") or a == "ding:toeter" and b == "ding:voor_amandel"): waar(not v[a].intersects(v[b]), "%s en %s liggen niet over elkaar op %s" % [a, b, maat])
		ruim_op()

## Elk stukje van wat Stip noemt telt: het deksel, de wielen, de knikker, de poten van de kruk, het schuim. En het staat helemaal in beeld, ook op een telefoon van 360 breed. Op een tablet mag van wat boven hangt
## de rand eraf vallen, want daar kan het kind niet alles tegelijk zien: het hout met de letters blijft er helemaal op (test_in_beeld).
func test_wat_stip_noemt() -> void:
	for maat in MATEN:
		var w := await _wereld(maat)
		w._zoom.x = 1.0
		for wat: String in WIJST:
			var platen: Array = WIJST[wat][0]
			for q: Array in platen: w.zet_beeld(q[0], q[1])
			await beelden(1)
			var mis := 0
			var buiten := 0
			var telt := 0
			var eerste := ""
			for q: Array in platen:
				var z: int = w.ding(q[0])["s"].z_index
				for p: Vector2 in _punten(q[0], q[1], 2):
					var op: Vector2 = w.op_scherm(p)
					if not Rect2(0, 0, maat.x, w._vrij_tot).has_point(op):
						buiten += 1
						continue
					if w.dieren().values().any(func(d: Node2D) -> bool: return d.z_index > z and _dekt(d, p)): continue      # daar zit iemand voor
					if w.dingen().values().any(func(d: Dictionary) -> bool: return d["s"].z_index > z and w._raakt_plaat(d["s"], p)): continue      # of er staat iets voor
					telt += 1
					var raak: String = w._wat(op)
					if not raak in WIJST[wat][1]:
						mis += 1
						eerste = "%s bij %s" % [raak, p]
			waar(buiten == 0 or w.ruim() and wat == "het bord van het winkeltje", "%s staat helemaal in beeld op %s: %d punten niet" % [wat, maat, buiten])
			waar(telt > 20 and mis == 0, "%s: elke tik telt op %s: %d van de %d mis, %s" % [wat, maat, mis, telt, eerste])
			for q: Array in platen: if q[0] in EVEN: w.zet_beeld(q[0], "niets")
		ruim_op()

## Op elke staplek vooraan past iemand, en hij is goed te zien. Er staat nooit iemand voor een bord, de kar of de knikkerbaan.
func test_staplekken() -> void:
	var w := await _wereld()
	var bezet: Array = plek["borden"].values().map(func(q: Dictionary) -> Rect2: return _om(q)) + [Rect2(98, 166, 68, 54), _vier(plek["knikkerbaan"]["plank"])]
	for naam: String in VOORAAN:
		var wie := "maatje" if naam == "maatje" or naam.begins_with("stip_") else "speler"
		waar(w.vrij(w.staplek(naam)), naam + " is vrij")
		w.zet_dier({"id": "proef", "plaat": "konijn" if wie == "speler" else Reis.SPELERS["maatje"], "staplek": naam})
		await beelden(1)
		var d: Node2D = w.dier("proef")
		waar(w.bedekt(d.voet()) < 0.15, "%s: achter een ding (%.2f)" % [naam, w.bedekt(d.voet())])
		for vak: Rect2 in bezet: gelijk(_ervoor(d, vak), 0, "%s staat niet voor %s" % [naam, vak])
		w.haal_weg("proef")
	waar(await w.loop("speler", "grootijs") and await w.loop("speler", "speler"), "naar het grote ijs en terug is te belopen")
	# Stip op de kruk: haar pootjes hangen in de lucht, boven het bordje
	w.zet_dier({"id": "proef", "plaat": Reis.SPELERS["maatje"], "staplek": "stip_kruk"})
	await beelden(1)
	gelijk(_ervoor(w.dier("proef"), _om(plek["borden"]["kruk"])), 0, "Stip zit op de kruk, en niet voor het bordje")
	ruim_op()

## De kruk staat voor de beer: zijn bordje blijft leesbaar. De wasbeer staat achter de toonbank, met haar poten over het blad, en wat erop staat staat voor haar. Vooraan is er plaats voor het grote ijs naast jou.
func test_wie_staat_waar() -> void:
	var w := await _wereld()
	var wie := {"beer": "beer@kruk", "beer_twee": "beer@krukken", "wasbeer": "wasbeer"}
	for s: String in wie: w.zet_dier({"id": s, "plaat": wie[s] if Platen.heeft("dieren", wie[s] + "/rust/0") else "baba", "staplek": s})      # zolang ze nog niet getekend zijn is Baba er even
	w.zet_beeld("kruk2", "kruk2")
	w.zet_beeld("grootijs", "grootijs#staat")
	await beelden(2)
	for s: String in ["beer", "beer_twee"]: for k: String in ["kruk", "kruk2"]: waar(w.ding(k)["s"].z_index > w.dier(s).z_index, "%s staat voor %s" % [k, s])
	waar(w.dier("beer").z_index > w.ding("toonbank")["s"].z_index and w.dier("beer").z_index > w.ding("krukken")["s"].z_index, "de beer zit voor de toonbank, en voor de krukken die daar staan")
	for id: String in ["emmer", "ijskar", "toeter"]: waar(w.ding(id)["s"].z_index > w.dier("wasbeer").z_index, id + " staat voor de wasbeer")
	waar(w.dier("wasbeer").z_index > w.ding("toonbank")["s"].z_index and w.dier("wasbeer").z_index >= w.ding("blink")["s"].z_index, "haar poten en haar doeken liggen over het blad heen")
	waar(absf(w.dier("wasbeer").voet().y - 216.0) <= 0.5, "en ze komt precies op de bovenrand van de toonbank uit: %s" % w.dier("wasbeer").voet())
	waar(w.ding("ijskarbord")["s"].z_index > w.ding("ijskar")["s"].z_index and w.ding("knikker")["s"].z_index > w.ding("knikkerbaan")["s"].z_index and w.ding("knikkerpan")["s"].z_index > w.ding("knikker")["s"].z_index, "het bord op de kar, de knikker op de plank, en het pannetje daar weer voor")
	w.zet_dier({"id": "zayn", "plaat": "zayn" if Platen.heeft("dieren", "zayn/rust/0") else "baba", "staplek": "zayn"})
	await beelden(1)
	waar(w.dier("zayn").voet().distance_to(_v(plek["knikkerbaan"]["lichtje"])) < 1.5 and w.dier("zayn").z_index > w.ding("knikker")["s"].z_index, "Zayn hangt voor de plank, waar het lichtje komt: %s" % w.dier("zayn").voet())
	var ijs := _punten("grootijs", "grootijs#staat", 2)
	waar(not ijs.any(func(p: Vector2) -> bool: return _dekt(w.dier("speler"), p)), "jij staat niet voor het grote ijs")
	ruim_op()

## Het hout is leeg, donker en een kleur, precies waar winkeltje.json zegt dat de letters komen; en het woord past erop.
func test_borden() -> void:
	for b: String in BORDEN:
		for naam: String in [BORDEN[b][1]] + ([BORDEN[b][1] + "#licht"] if b in ["winkel", "ijskar"] else []):
			var vak := _om(plek["borden"][b]).grow(-0.5)
			var kleuren := {}
			for y in range(ceili(vak.position.y), floori(vak.end.y)): for x in range(ceili(vak.position.x), floori(vak.end.x)): kleuren[_kleur(BORDEN[b][0], naam, Vector2(x, y))] = true
			gelijk(kleuren.size(), 1, "kleuren op het lege " + naam)
			waar(kleuren.keys()[0].get_luminance() < 0.4 and kleuren.keys()[0].a == 1.0, naam + " is donker")
		for woord: String in [BORDEN[b][2]] + (["kabier"] if b == "ijskar" else []):
			if woord == "": continue
			var o := Opschrift.maak(woord, plek["borden"][b])
			var stand: Array = o.letters.map(func(_l: String) -> String: return "goud")
			var hier := Opschrift._beeld(woord, int(plek["borden"][b]["breed"]), int(plek["borden"][b]["hoog"]), 0.0, stand, false, true).get_image()
			var vol: Array = [0, hier.get_height() - 1].map(func(y: int) -> int: return range(hier.get_width()).filter(func(x: int) -> bool: return hier.get_pixel(x, y).a > 0.5 and hier.get_pixel(x, y).get_luminance() > 0.45).size())
			waar(plek["borden"][b].get("heel", false) and vol == [0, 0], "van %s is boven en onder niets afgesneden: %s" % [woord, vol])
			waar(hier.get_height() <= int(plek["borden"][b]["hoog"]) + 9, "en het past op het hout: %d op %d" % [hier.get_height(), plek["borden"][b]["hoog"]])
			for p in o.lichtjes(): waar(_om(plek["borden"][b]).grow(1.0).has_point(p), "het lichtje van %s ligt op het bord: %s" % [woord, p])
			o.free()

## Leg de letter over de goot: elk punt midden op zijn lijn ligt in de goot, en zijn lichtje valt in het gaatje. En de knikker loopt over die lijn, van het begin naar het eind.
func test_de_goot_is_raa_en_met_een_gaatje_zaaj() -> void:
	var k: Dictionary = plek["knikkerbaan"]
	var vak := _vier(k["vak"])
	var lijn: PackedVector2Array = Schrijver.romp("raa_los")[0]
	var doos := Schrijver.kader([lijn]).grow(LetterFiguur.DIK)
	var op := func(u: Vector2) -> Vector2: return vak.position + (u - doos.position) / doos.size * vak.size
	var raak := 0
	for u in lijn: if _kleur("knikkerbaan", "knikkerbaan", op.call(u)).get_luminance() < _kleur("knikkerbaan", "knikkerbaan#glad", op.call(u)).get_luminance() - 0.12: raak += 1
	waar(float(raak) / lijn.size() > 0.97, "de goot heeft de vorm van Raa (%d van %d punten)" % [raak, lijn.size()])
	var f := LetterFiguur.maak("raa", float(k["hoog"]))
	waar(absf(f.vlak().size.x / LetterFiguur.PX - vak.size.x) < 5.0 and absf(f.vlak().size.y / LetterFiguur.PX - vak.size.y) < 5.0, "het vak heeft de maat van de letter: %s en %s" % [f.vlak().size / LetterFiguur.PX, vak.size])
	var zweeft := Rect2(_v(k["letter"]) + f.ruimte().position / LetterFiguur.PX, f.ruimte().size / LetterFiguur.PX)
	for b: String in ["ijskar", "winkel", "suiker"]: waar(not zweeft.intersects(_om(plek["borden"][b])), "hij zweeft niet voor het bord %s: %s" % [b, zweeft])
	f.free()
	var licht := _v(k["lichtje"])
	waar((op.call(Schrijver.puntjes("zaaj_los")[0]) as Vector2).distance_to(licht) < 2.0, "het lichtje van Zaaj komt in het gaatje")
	waar(_kleur("knikkerbaan", "knikkerbaan#gat", licht).get_luminance() < _kleur("knikkerbaan", "knikkerbaan", licht).get_luminance() - 0.2, "en daar zit een gat")
	waar(_kleur("knikker", "knikker#erin", licht).a == 1.0 and _kleur("knikker", "knikker", _v(k["begin"])).a == 1.0, "de knikker past erin, en begint bovenaan")
	for naam: String in ["eraf", "erin"]:
		var waar_ := _v(k["begin"]).floor()
		var stappen: Array = plek["valt"][naam]
		var ver := 0.0
		for i in 9:
			waar_ += _v(stappen[i]["schuif"])
			for u in lijn.size(): if u == 0 or (op.call(lijn[u]) as Vector2).distance_to(waar_) < (op.call(lijn[int(ver)]) as Vector2).distance_to(waar_): ver = u
			waar((op.call(lijn[int(ver)]) as Vector2).distance_to(waar_) < 2.0, "%s: stap %d ligt in de goot" % [naam, i])
		gelijk(int(ver), lijn.size() - 1, naam + ": en hij komt aan het eind")
		var som := Vector2.ZERO
		for q: Dictionary in stappen: if q.has("schuif"): som += _v(q["schuif"])
		gelijk(som, Vector2.ZERO, naam + ": daarna staat hij weer klaar")
	for naam: String in ["kers", "olijf", "kruk2", "zeepbel"]:
		var som := Vector2.ZERO
		for q: Dictionary in plek["valt"][naam]: if q.has("schuif"): som += _v(q["schuif"])
		gelijk(som, Vector2.ZERO, naam + " eindigt op zijn plaats")

## Op elke maat staat iedereen boven de balk, zie je elk bord helemaal, en is van dichtbij het hele ding in beeld.
func test_in_beeld() -> void:
	for maat in MATEN:
		var w := await _wereld(maat)
		var onder: float = w._vrij_tot
		var raam := Rect2(0, 0, maat.x, onder).grow(1.0)
		for s: String in VOORAAN:
			var p: Vector2 = w.staplek(s)
			waar(w.op_scherm(Platen.op_plek(w.plek, p.x, p.y)).y + 5.0 * maat.x / 270.0 < onder, "%s staat boven de balk op %s" % [s, maat])
		for b: String in plek["borden"]: for hoek: Vector2 in [_om(plek["borden"][b]).position, _om(plek["borden"][b]).end]: waar(raam.has_point(w.op_scherm(hoek)), "het bord %s is te zien op %s" % [b, maat])
		for q: Array in [["bord", _om(plek["borden"]["winkel"]).grow(6.0)], ["ijskar", Rect2(98, 164, 68, 58)], ["kruk", Rect2(44, 279, 40, 36)], ["knikkerbaan", _vier(plek["knikkerbaan"]["plank"])], ["knikkerbaan", Rect2(190, 150, 1, 1).grow(20.0)], ["toeter", Rect2(169, 172, 38, 48)], ["potten", Rect2(2, 128, 122, 36)],
			["voor", Rect2(92, 150, 82, 74)], ["raam", Rect2(231, 86, 37, 42)], ["leitje", Rect2(178, 226, 40, 30)], ["grootijs", Rect2(201, 239, 68, 78)]]:
			var z: Array = plek["zoom"][q[0]]
			w.van_dichtbij(float(z[1]), float(z[0]), float(z[2 if w.ruim() else 3]))
			w._zoom.x = w._zoom.z
			w._zet_camera()
			for hoek: Vector2 in [q[1].position, q[1].end]: waar(raam.has_point(w.op_scherm(hoek)), "%s van dichtbij op %s: %s in %d" % [q[0], maat, w.op_scherm(hoek), onder])
			w.van_dichtbij(1.0)
			w._zoom.x = 1.0
		ruim_op()

func test_grapjes() -> void:
	var w := await _wereld()
	for q: String in ["grootijs#staat", "voor_banaan", "voor_amandel"]: w.zet_beeld(q.get_slice("#", 0), q)
	for g: Dictionary in Platen.plek("winkeltje")["grapjes"]:
		var was: String = w.ding(g["ding"])["naam"]
		await w.speel_grapje(g["id"])
		gelijk([w.ding(g["ding"])["bezig"], w.ding(g["ding"])["naam"]], [false, was], g["id"] + " is klaar, en staat er weer zoals het stond")
	ruim_op()

## Wat er in hoofdstukje 3 van verhaal 4 gebeurt (plekken/winkeltje/winkeltje.gd), en dat de reis het onthoudt.
func test_wat_er_beweegt() -> void:
	var h := await hoofd()
	var r := Regie.new()
	h.regie = r
	h.add_child(r)
	r.nummer = 3
	await r.begin("winkeltje", {"staplek": "speler"})
	var nu := func(id: String) -> String: return r.wereld.ding(id)["naam"]
	await Winkeltje.rolt_eraf(r)
	gelijk([nu.call("knikker"), nu.call("knikkerpan"), r.wereld.ding("knikker")["schuif"]], ["niets", "knikkerpan#in", Vector2.ZERO], "tok: de knikker ligt in de pan")
	Winkeltje.gaatje(r)
	for keer in 3:
		await Winkeltje.rolt_erin(r)
		gelijk([nu.call("knikkerbaan"), nu.call("knikker"), nu.call("knikkerpan"), r.wereld.ding("knikker")["schuif"]], ["knikkerbaan#gat", "knikker#erin", "knikkerpan", Vector2.ZERO], "ting: hij ligt in het gaatje, ook de %de keer" % (keer + 1))
	for zit: bool in [false, true]:
		var bij := Winkeltje.zayn(r, zit)
		waar(absf(bij.plek().x - float(plek["knikkerbaan"]["lichtje"][0])) < 1.0 and absf(bij.plek().y - float(plek["knikkerbaan"]["lichtje"][1]) + (3.0 if zit else 0.0)) < 1.0, "Zayn is bij het lichtje: %s" % bij.plek())
		for id: String in ["knikkerbaan", "knikker"]: waar(bij.z_index > r.wereld.ding(id)["s"].z_index, "en hij verdwijnt niet achter de plank: " + id)
		waar(Rect2(0, 84, 270, 232).encloses(Rect2(bij.position + bij.offset, bij.texture.get_size())), "en is helemaal in beeld, ook op een tablet")
		bij.free()
	await Winkeltje.twintig(r)
	for i in 20: waar(str(nu.call("ijsje_%d" % i)).begins_with("ijsje#") and not str(nu.call("ijsje_%d" % i)).contains("dubbel"), "ijsje %d staat er" % i)
	await Winkeltje.twintig(r)
	for i in 20: waar(str(nu.call("ijsje_%d" % i)).ends_with("_dubbel"), "en nog een erbovenop: %d" % i)
	Winkeltje.ruim_ijsjes_op(r)
	gelijk([nu.call("ijsje_0"), nu.call("ijsje_19")], ["niets", "niets"], "en weer weg")
	for b: String in ["winkel", "suiker", "ijskar"]: r.opschrift(b, BORDEN[b][2])
	await Winkeltje.groot_ijs(r)
	gelijk([nu.call("grootijs"), nu.call("ijskar")], ["grootijs#staat", "ijskar#dicht"], "het grote ijs staat voor de toonbank, en het deksel is weer dicht")
	waar(r._opschriften["winkel"].visible and r._opschriften["suiker"].visible, "en de letters zijn er weer")
	for naam: String in ["grootijs#gelikt", "grootijs#gelikt2"]:
		Winkeltje.lik(r)
		gelijk(nu.call("grootijs"), naam, "Stip likte eraan")
	await Winkeltje.tweede_kruk(r)
	gelijk([nu.call("kruk2"), nu.call("krukken"), r.wereld.ding("kruk2")["schuif"]], ["kruk2", "krukken#een", Vector2.ZERO], "er staat een tweede kruk naast de eerste")
	await Winkeltje.potten_naar_voren(r)
	for wat: String in ["banaan", "amandel"]: gelijk([nu.call("voor_" + wat), nu.call("pot_" + wat)], ["voor_" + wat, "niets"] if wat in Winkeltje.SMAKEN else ["niets", "pot_" + wat], wat + " staat vooraan")
	waar(not r._opschriften["ijskar"].visible, "en de letters van de ijskar liggen er niet overheen")
	Winkeltje.potten_terug(r)
	gelijk([nu.call("voor_banaan"), nu.call("pot_banaan"), r._opschriften["ijskar"].visible], ["niets", "pot_banaan", true], "en weer terug op de plank")
	for q: String in ["kers", "olijf"]:
		await Winkeltje.vrucht(r, q)
		gelijk([nu.call("rolt"), r.wereld.ding("rolt")["schuif"]], ["niets", Vector2.ZERO], q + " is weer weg")
	await Winkeltje.zeepbel(r)
	gelijk([nu.call("zeepbel"), r.wereld.ding("zeepbel")["schuif"]], ["niets", Vector2.ZERO], "plop")
	r.stop()
	ruim_op()

## Aan het eind van hoofdstukje 18 zwaaien hier de letters van dit verhaal: in beeld, van rechts naar links, en voor niemand. De wasbeer staat achter haar toonbank, en de beer zit op zijn twee krukken.
func test_het_slot() -> void:
	Hoofd.boek = {2: "res://tests/nep/hoofdstuk3.gd"}
	for maat in MATEN:
		var h := await hoofd(maat)
		h.speel(2)
		for i in 400:
			await beelden()
			if h.regie.paneel != null and not h._wisselt and h.regie.wachten.wacht_nu: break
		h.regie.wachten.wacht_nu = false
		var r: Regie = h.regie
		r.nummer = 18
		Staat.begin_van(18)
		Staat.gegevens["thuis"] += ["zaaj"]                    # die is aan het eind ook thuis
		r._stap = ""
		r.reis.dieren.clear()
		for q: Array in [["wasbeer", "wasbeer", "wasbeer"], ["beer", "beer_twee", "beer@krukken"]]: r.zet(q[0], "winkeltje/" + q[1], {"plaat": q[2] if Platen.heeft("dieren", q[2] + "/rust/0") else "baba"})
		await r.reis.ga("winkeltje")
		r.slot()
		for i in 400:
			await beelden()
			if r._boven.get_node_or_null("slot/verder") != null: break
		await beelden(3)
		var slot: Slot = r._boven.get_node("slot")
		var wie: Array = slot.letters.map(func(f: LetterFiguur) -> String: return f.letter)
		gelijk(wie, ["sjien", "thaa", "zaaj"], "de letters van dit verhaal zwaaien, op %s" % maat)
		var vakken: Array = slot.letters.map(func(f: LetterFiguur) -> Rect2: return Rect2(f.position + f.vlak().position, f.vlak().size))
		for i in vakken.size():
			waar(Rect2(0, 0, slot.size.x, r.paneel.position.y).encloses(vakken[i]), "%s is in beeld op %s: %s" % [wie[i], maat, vakken[i]])
			if i > 0: waar(vakken[i].end.x < vakken[i - 1].position.x + 1.0, "%s staat links van %s op %s" % [wie[i], wie[i - 1], maat])
			for id: String in r.wereld.dieren(): if id != "wasbeer" or Platen.heeft("dieren", "wasbeer/rust/0"):
				var d: Rect2 = r.wereld.dier(id).vlak()
				waar(not vakken[i].intersects(Rect2(r.wereld.op_scherm(d.position), d.size * maat.x / 270.0)), "%s zwaait niet voor %s op %s" % [wie[i], id, maat])
		h.stop_verhaal()
		await beelden(2)
		ruim_op()
	Hoofd.boek = {}

## Op een lange telefoon loopt de lucht naar boven door: zonder naad.
func test_de_lucht_erboven() -> void:
	var boven := Platen.beeld("winkeltje", "boven").get_image()
	var hier := Platen.beeld("winkeltje", "achter").get_image()
	gelijk(boven.get_size(), Vector2i(270, 120), "120 rijen")
	var anders := 0
	for x in 270:
		var a := boven.get_pixel(x, 119)
		var b := hier.get_pixel(x, 0)
		if absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) > 0.12: anders += 1
	waar(anders < 6, "rij 0 sluit eraan: %d punten springen" % anders)
