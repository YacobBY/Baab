# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
## Voor de bakker: kloppen de punten in bakker.json met het beeld, telt een tik op precies dat wat Stip noemt, is het overal helemaal in beeld, past Chaa over de slapende bakker, wordt het echt van nacht dag, en doet bakker.gd wat het zegt?
const DINGEN := ["toren", "zwerm", "schoorsteen", "rook", "binnenplank", "bolletje", "luik", "deur", "haak", "haakbord", "warmte", "toonbank", "streep", "likstreep", "meelzak", "bakkerbord", "zwartbrood", "brood", "toonbankbrood", "mand"]
const BEELDJES := ["luik#kier", "luik#klop0", "luik#klop1", "luik#half", "luik#open", "streep", "streep#zwak", "deur#dicht", "deur#kraak0", "deur#kraak1", "deur#kier", "deur#open", "warmte#0", "warmte#3", "haak", "haakbord", "haakbord#licht", "bakkerbord", "bakkerbord#licht",
	"rook#zwart0", "rook#zwart5", "rook#wit0", "rook#wit5", "rook#vlinder0", "rook#vlinder5", "rook#wvlinder0", "rook#wvlinder5", "binnenplank#zwart", "binnenplank#goud", "bolletje", "bolletje#rol1", "bolletje#rol3", "bolletje#plat", "bolletje#op_haar_kop",
	"zwartbrood#heel", "zwartbrood#hap", "zwartbrood#vinger", "likstreep", "brood#kaal0", "brood#kaal1", "brood#vlag0", "brood#vlag1", "brood#hap", "toonbankbrood", "mand", "meelzak", "meelzak#pof1", "meelzak#pof2", "toren#schildpad", "toren#duikt"]
const STRAKS := ["bolletje", "haakbord", "warmte", "likstreep", "bakkerbord", "zwartbrood", "brood", "toonbankbrood", "mand"]      ## die zijn er pas als het verhaal ze neerzet
const VOORAAN := ["speler", "maatje", "deur", "stip_luik", "stip_haak", "stip_meelzak", "stip_brood"]
const BORDEN := {"bakker": ["bakkerbord", ["bakkerbord", "bakkerbord#licht"], ["hibr", "choebz"]], "haak": ["haakbord", ["haakbord", "haakbord#licht"], ["choebz"]], "vlaggetje": ["brood", ["brood#vlag0", "brood#vlag1", "brood#hap"], ["chajr", "choebz"]]}
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]
## "Waar Stip op wijst" in VERHAAL-5.md, en wat ze verder noemt: de platen die daarbij horen, en welke tik telt. Het luik en de toonbank horen bij elkaar.
const WIJST := {
	"het luik": [[["luik", "luik#kier"], ["toonbank", "toonbank"], ["streep", "streep"]], ["ding:luik", "ding:toonbank", "ding:streep"]],
	"het bord": [[["bakkerbord", "bakkerbord"]], ["ding:bakkerbord"]],
	"het bord als het licht geeft": [[["bakkerbord", "bakkerbord#licht"]], ["ding:bakkerbord", "ding:toonbank", "ding:luik"]],      # een tik op de gloed ernaast mag voor de toonbank zijn
	"het zwarte brood": [[["zwartbrood", "zwartbrood#vinger"]], ["ding:zwartbrood"]],
	"het brood": [[["brood", "brood#kaal0"]], ["ding:brood"]],
	"het vlaggetje": [[["brood", "brood#vlag0"]], ["ding:brood"]],
	"de haak": [[["haak", "haak"]], ["ding:haak"]],
	"de deur": [[["deur", "deur#dicht"]], ["ding:deur", "uitgang:bakkerij"]],
	"de zak meel": [[["meelzak", "meelzak"]], ["ding:meelzak"]],
	"de mand": [[["mand", "mand"]], ["ding:mand"]],
}
const EVEN := ["bakkerbord", "zwartbrood", "brood", "mand"]      ## na zijn beurt weer weg
const MAG_OVER := [["ding:luik", "ding:toonbank"], ["ding:luik", "ding:meelzak"], ["ding:brood", "ding:luik"], ["ding:bakkerbord", "ding:luik"], ["ding:luik", "ding:zwartbrood"], ["ding:bakkerbord", "ding:toonbank"], ["ding:brood", "ding:toonbank"], ["ding:meelzak", "ding:toonbank"], ["ding:toonbank", "ding:zwartbrood"], ["ding:mand", "ding:toonbank"], ["ding:mand", "ding:streep"]]

var plek: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/bakker/bakker.json"))

static func _v(p: Array) -> Vector2: return Vector2(p[0], p[1])
static func _om(q: Dictionary) -> Rect2: return Rect2(_v(q["midden"]) - Vector2(q["breed"], q["hoog"]) / 2.0, Vector2(q["breed"], q["hoog"]))
static func _vier(p: Array) -> Rect2: return Rect2(p[0], p[1], p[2], p[3])

func _beeld(q: Platen.Plaat) -> Image: return q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))
func _ding(id: String) -> Dictionary: return Platen.plek("bakker")["dingen"].filter(func(d: Dictionary) -> bool: return d["id"] == id)[0]

func _hoek(id: String, naam: String) -> Vector2:
	var d := _ding(id)
	return Platen.op_plek(Platen.plek("bakker"), d["x"], d["z"], d["y"]) + Platen.ding("bakker", naam).schuif

## Alles wat er van dit beeldje te zien is, als punten op de plek. De streep licht is halfdoorzichtig, en telt ook.
func _punten(id: String, naam: String, stap := 1) -> Array[Vector2]:
	var img := _beeld(Platen.ding("bakker", naam))
	var hoek := _hoek(id, naam)
	var uit: Array[Vector2] = []
	for y in range(0, img.get_height(), stap): for x in range(0, img.get_width(), stap): if img.get_pixel(x, y).a > (0.2 if id == "streep" else 0.5): uit.append(hoek + Vector2(x + 0.5, y + 0.5))
	return uit

func _kleur(id: String, naam: String, p: Vector2) -> Color:
	var img := _beeld(Platen.ding("bakker", naam))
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

static func _er_is(plaat: String) -> bool: return Platen.heeft("dieren", plaat + "/rust/0")

## De plek zoals het verhaal hem heeft: jij en Stip vooraan, Nabil als eerste in de rij; en de bakker achter haar toonbank als `gans` waar is, en ze al getekend is.
func _wereld(maat := MATEN[0], leeg := false, gans := false) -> Scherm:
	var h := await hoofd(maat)
	var w := await h.ga("wereld", {"plek": "bakker", "speler": "" if leeg else "konijn", "maatje": "" if leeg else Reis.SPELERS["maatje"]})
	w.zet_vrij(maat.y - maxf(maat.y - 324.0 * maat.x / 270.0, 228.0 * maat.x / 480.0 if maat.x < 600 else 260.0))
	if not leeg: w.zet_dier({"id": "nabil", "plaat": "nabil", "staplek": "nabil"})
	if gans: w.zet_dier({"id": "bakker", "plaat": "bakker" if _er_is("bakker") else "wasbeer", "staplek": "bakker"})
	await beelden(3)
	return w

func test_alles_is_er() -> void:
	var p := Platen.plek("bakker")
	for id: String in DINGEN: waar(p["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == id), "ding " + id)
	for n: String in BEELDJES: waar(Platen.heeft_ding("bakker", n), "beeldje " + n)
	for s: String in VOORAAN + ["bakker", "bakker_slaapt", "nabil", "nabil_brood", "stip_bakkerbord", "stip_toonbank", "stip_deur", "stip_mand"]: waar(p["staan"].has(s), "staplek " + s)
	for id: String in STRAKS: waar(_beeld(Platen.ding("bakker", _ding(id)["beeld"][0])).get_used_rect().size == Vector2i.ZERO, id + " is er nog niet")
	for k: String in ["luik", "bakkerbord", "brood", "gans", "haak", "deur"]: waar(plek["zoom"].has(k), "zoom op " + k)
	for id: String in ["hibr", "choebz", "chajr"]: waar(Platen.heeft("licht10", str(Woorden.woord(id).get("plaatje", ""))), "%s heeft zijn plaatje: %s" % [id, Woorden.woord(id).get("plaatje", "")])
	for g: String in ["korst_kraakt", "korst_open", "hap_korst", "rook_plof", "meel_pof", "bord_hangt", "snurk_ch"]: waar(Geluid.bestaat(g), "geluid " + g)
	waar(ResourceLoader.exists("res://geluid/sfeer/%s.ogg" % p["geluid"]), "en de plek heeft haar eigen stilte")

## Alles waar je op tikt is groot genoeg. Wat op de toonbank staat staat voor het luik: daar zegt het beeld zelf wie je raakt (test_wat_stip_noemt).
func test_tikvlakken() -> void:
	for maat in MATEN:
		var w := await _wereld(maat, true)
		for op: String in ["zwartbrood#heel", "bakkerbord", "brood#vlag0"]:
			w.zet_beeld(op.get_slice("#", 0), op)
			w.zet_beeld("mand", "mand")
			await beelden(2)
			var v: Dictionary = w.vlakken()
			for id: String in [op.get_slice("#", 0), "luik", "toonbank", "streep", "meelzak", "deur", "haak", "mand"]: waar(v.has("ding:" + id), "%s is aan te tikken op %s" % [id, maat])
			for a: String in v:
				if not (a in ["ding:toren", "ding:schoorsteen", "ding:haak"] and maat.x > 390): waar(v[a].size.x >= 48.0 and v[a].size.y >= 48.0, "%s is groot genoeg op %s: %s" % [a, maat, v[a].size])      # op een tablet valt daar de bovenkant van uit beeld
				for b: String in v: if a < b and not a.begins_with("uitgang:") and not b.begins_with("uitgang:") and not [a, b] in MAG_OVER: waar(not v[a].intersects(v[b]), "%s en %s liggen niet over elkaar op %s" % [a, b, maat])
			w.zet_beeld(op.get_slice("#", 0), "niets")
		ruim_op()

## Elk stukje van wat Stip noemt telt: de rand van het bord, het stokje van de vlag, de damp, de poten van de toonbank, de streep licht. En het staat helemaal in beeld, ook op een telefoon van 360 breed.
func test_wat_stip_noemt() -> void:
	for maat in MATEN:
		var w := await _wereld(maat)
		w.plek = w.plek.merged({"uitgangen": []}, true)      # zoals in hoofdstukje 21: dat kent de brug en de bakkerij nog niet
		w._zoom.x = 1.0
		for wat: String in WIJST:
			if wat != "het luik" and w.dier("bakker") == null: w.zet_dier({"id": "bakker", "plaat": "bakker" if _er_is("bakker") else "wasbeer", "staplek": "bakker"})      # ze is er pas als het luik open is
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
					if w.dieren().values().any(func(d: Node2D) -> bool: return d.z_index > z and _dekt(d, p)): continue      # daar staat iemand voor
					if w.dingen().values().any(func(d: Dictionary) -> bool: return d["s"].z_index > z and w._raakt_plaat(d["s"], p)): continue      # of er staat iets voor
					telt += 1
					var raak: String = w._wat(op)
					if not raak in WIJST[wat][1]:
						mis += 1
						eerste = "%s bij %s" % [raak, p]
			waar(buiten == 0 or w.ruim() and wat == "de haak", "%s staat helemaal in beeld op %s: %d punten niet" % [wat, maat, buiten])
			waar(telt > 20 and mis == 0, "%s: elke tik telt op %s: %d van de %d mis, %s" % [wat, maat, mis, telt, eerste])
			for q: Array in platen: if q[0] in EVEN: w.zet_beeld(q[0], "niets")
		ruim_op()

## De slapende bakker is de vierde die Stip noemt: de hele gans, haar muts, en het bolletje op haar kop. Bij de rand van een dier wint het ding erachter (_geraakt in wereld.gd): een hoofdstukje wacht hier dus op
## haar, het luik en de toonbank samen (SLAAPT).
const SLAAPT := ["dier:bakker", "ding:luik", "ding:toonbank"]
func test_een_tik_op_de_slapende_bakker() -> void:
	if not _er_is("bakker@slaap"): return
	for maat in MATEN:
		var w := await _wereld(maat)
		w.zet_beeld("luik", "luik#open")
		w.zet_beeld("bakkerbord", "bakkerbord")
		w.zet_dier({"id": "bakker", "plaat": "bakker@slaap", "staplek": "bakker_slaapt"})
		w.dier("bakker").houding = "bol"
		await beelden(2)
		w._zoom.x = 1.0
		var d: Node2D = w.dier("bakker")
		var vak: Rect2 = d.vlak()
		var mis := 0
		var telt := 0
		var buiten := 0
		var eerste := ""
		for y in range(int(vak.position.y), int(vak.end.y), 2): for x in range(int(vak.position.x), int(vak.end.x), 2):
			var p := Vector2(x + 0.5, y + 0.5)
			if not _dekt(d, p): continue
			telt += 1
			if not Rect2(0, 0, maat.x, w._vrij_tot).has_point(w.op_scherm(p)): buiten += 1
			if w.dingen().values().any(func(q: Dictionary) -> bool: return q["s"].z_index > d.z_index and w._raakt_plaat(q["s"], p)): continue
			if not w._wat(w.op_scherm(p)) in SLAAPT:
				mis += 1
				eerste = "%s bij %s" % [w._wat(w.op_scherm(p)), p]
		waar(telt > 200 and mis == 0 and buiten == 0, "de slapende bakker op %s: %d van de %d mis (%s), %d buiten beeld" % [maat, mis, telt, eerste, buiten])
		ruim_op()

## Op elke staplek vooraan past iemand, en hij is goed te zien. Er staat nooit iemand voor een bord of voor wat er op de toonbank staat.
func test_staplekken() -> void:
	var w := await _wereld()
	var bezet: Array = plek["borden"].values().map(func(q: Dictionary) -> Rect2: return _om(q)) + [Rect2(82, 126, 150, 92), _vier(plek["gans"]["vak"])]
	for naam: String in VOORAAN:
		var wie := "maatje" if naam == "maatje" or naam.begins_with("stip_") else "speler"
		waar(w.vrij(w.staplek(naam)), naam + " is vrij")
		w.zet_dier({"id": "proef", "plaat": "konijn" if wie == "speler" else Reis.SPELERS["maatje"], "staplek": naam})
		await beelden(1)
		var d: Node2D = w.dier("proef")
		waar(w.bedekt(d.voet()) < 0.15, "%s: achter een ding (%.2f)" % [naam, w.bedekt(d.voet())])
		for vak: Rect2 in bezet: gelijk(_ervoor(d, vak), 0, "%s staat niet voor %s" % [naam, vak])
		w.haal_weg("proef")
	for vak: Rect2 in bezet: gelijk(_ervoor(w.dier("nabil"), vak), 0, "Nabil staat niet voor %s" % vak)
	waar(await w.loop("speler", "deur") and await w.loop("speler", "speler"), "naar de deur en terug is te belopen")
	ruim_op()

## De bakker staat achter haar toonbank, met haar vleugels over het blad, en onder de plank; wat er op de toonbank staat staat voor haar.
func test_de_bakker_past_in_het_luik() -> void:
	var w := await _wereld(MATEN[0], false, true)
	w.zet_beeld("luik", "luik#open")
	w.zet_beeld("bakkerbord", "bakkerbord")
	await beelden(2)
	var d: Node2D = w.dier("bakker")
	waar(d.z_index > w.ding("toonbank")["s"].z_index and d.z_index > w.ding("luik")["s"].z_index, "haar vleugels liggen over het blad, en ze staat voor het luik")
	for id: String in ["meelzak", "bakkerbord", "brood", "toonbankbrood"]: waar(w.ding(id)["s"].z_index > d.z_index, id + " staat voor haar")
	waar(absf(d.voet().y - 206.0) <= 0.5, "ze komt precies op de achterrand van het blad uit: %s" % d.voet())
	if _er_is("bakker"):
		var opening := _vier([82, 134, 120, 86])
		waar(opening.encloses(d.vlak()), "en ze past in de opening, onder de plank: %s" % d.vlak())
		waar(d.vlak().position.x >= _om(plek["borden"]["vlaggetje"]).end.x and d.vlak().position.x >= _om(plek["borden"]["bakker"]).end.x, "het bord en het vlaggetje blijven vrij: %s" % d.vlak())
	ruim_op()

## Chaa ligt precies over de slapende bakker: haar snavel en haar kop zijn de streep, haar borst en haar buik de bocht, en het bolletje deeg valt waar zijn lichtje komt.
func test_de_slapende_bakker_is_chaa() -> void:
	var g: Dictionary = plek["gans"]
	var vak := _vier(g["vak"])
	var f := LetterFiguur.maak("chaa", float(g["hoog"]))
	waar(absf(f.vlak().size.x / LetterFiguur.PX - vak.size.x) < 5.0 and absf(f.vlak().size.y / LetterFiguur.PX - vak.size.y) < 5.0, "het vak heeft de maat van de letter: %s en %s" % [f.vlak().size / LetterFiguur.PX, vak.size])
	var licht: Vector2 = vak.get_center() + f.lichtje_plek(0) / LetterFiguur.PX
	waar(licht.distance_to(_v(g["lichtje"])) < 3.5, "zijn lichtje komt waar het bolletje ligt: %s" % licht)
	f.free()
	var land := _punten("bolletje", "bolletje#op_haar_kop")
	var midden: Vector2 = land.reduce(func(a: Vector2, b: Vector2) -> Vector2: return a + b, Vector2.ZERO) / land.size()
	waar(midden.distance_to(_v(g["lichtje"])) < 2.5, "en daar valt het: %s" % midden)
	var som := Vector2.ZERO
	for q: Dictionary in plek["valt"]["bolletje"]: if q.has("schuif"): som += _v(q["schuif"])
	gelijk(som, Vector2.ZERO, "daarna staat het ding weer op zijn plaats")
	waar(Rect2(82, 134, 120, 80).encloses(vak), "de hele letter is te zien, in de opening: %s" % vak)
	if not _er_is("bakker@slaap"): return
	var w := await _wereld()
	w.zet_dier({"id": "bakker", "plaat": "bakker@slaap", "staplek": "bakker_slaapt"})
	w.dier("bakker").houding = "bol"
	await beelden(2)
	var d: Node2D = w.dier("bakker")
	var lijn: PackedVector2Array = Schrijver.romp("chaa_los")[0]
	var punt := Schrijver.puntjes("chaa_los")[0]
	var doos := Schrijver.kader([lijn]).grow(LetterFiguur.DIK).merge(Rect2(punt, Vector2.ZERO).grow(LetterFiguur.DIK))
	var raak := 0
	for u in lijn: if _dekt(d, vak.position + (u - doos.position) / doos.size * vak.size): raak += 1
	waar(float(raak) / lijn.size() > 0.95, "de bakker heeft de vorm van Chaa (%d van %d punten)" % [raak, lijn.size()])
	waar(w.ding("bolletje")["s"].z_index > d.z_index, "het bolletje rolt voor haar langs")
	ruim_op()

## Het hout is leeg, donker en een kleur, precies waar bakker.json zegt dat de letters komen; en het woord past erop.
func test_borden() -> void:
	for b: String in BORDEN:
		for naam: String in BORDEN[b][1]:
			var vak := _om(plek["borden"][b]).grow(-0.5)
			var kleuren := {}
			for y in range(ceili(vak.position.y), floori(vak.end.y)): for x in range(ceili(vak.position.x), floori(vak.end.x)): kleuren[_kleur(BORDEN[b][0], naam, Vector2(x, y))] = true
			gelijk(kleuren.size(), 1, "kleuren op het lege " + naam)
			waar(kleuren.keys()[0].get_luminance() < 0.4 and kleuren.keys()[0].a == 1.0, naam + " is donker")
		for woord: String in BORDEN[b][2]:
			var o := Opschrift.maak(woord, plek["borden"][b])
			var stand: Array = o.letters.map(func(_l: String) -> String: return "goud")
			var hier := Opschrift._beeld(woord, int(plek["borden"][b]["breed"]), int(plek["borden"][b]["hoog"]), 0.0, stand, false, true).get_image()
			var vol: Array = [0, hier.get_height() - 1].map(func(y: int) -> int: return range(hier.get_width()).filter(func(x: int) -> bool: return hier.get_pixel(x, y).a > 0.5 and hier.get_pixel(x, y).get_luminance() > 0.45).size())
			waar(plek["borden"][b].get("heel", false) and vol == [0, 0], "van %s is boven en onder niets afgesneden: %s" % [woord, vol])
			waar(hier.get_height() <= int(plek["borden"][b]["hoog"]) + 9, "en het past op het hout: %d op %d" % [hier.get_height(), plek["borden"][b]["hoog"]])
			for p in o.lichtjes(): waar(_om(plek["borden"][b]).grow(1.0).has_point(p), "het lichtje van %s ligt op het bord: %s" % [woord, p])
			o.free()
	# het lichtje van Zaaj blijft boven de laatste letter hangen, naast het hout
	var z := _v(plek["zweeft"])
	var o := Opschrift.maak("choebz", plek["borden"]["bakker"])
	waar(absf(z.x - o.midden(2).x) < 8.0 and z.y < _om(plek["borden"]["bakker"]).position.y - 4.0, "het zweeft boven Zaaj: %s, en die staat op %s" % [z, o.midden(2)])
	o.free()

## Op elke maat staat iedereen boven de balk, zie je elk bord helemaal, en is van dichtbij het hele ding in beeld.
func test_in_beeld() -> void:
	for maat in MATEN:
		var w := await _wereld(maat)
		var onder: float = w._vrij_tot
		var raam := Rect2(0, 0, maat.x, onder).grow(1.0)
		for s: String in VOORAAN + ["nabil"]:
			var p: Vector2 = w.staplek(s)
			waar(w.op_scherm(Platen.op_plek(w.plek, p.x, p.y)).y + 5.0 * maat.x / 270.0 < onder, "%s staat boven de balk op %s" % [s, maat])
		for b: String in plek["borden"]: for hoek: Vector2 in [_om(plek["borden"][b]).position, _om(plek["borden"][b]).end]: waar(raam.has_point(w.op_scherm(hoek)), "het bord %s is te zien op %s" % [b, maat])
		for q: Array in [["luik", Rect2(77, 120, 130, 100)], ["bakkerbord", _om(plek["borden"]["bakker"]).grow(4.0)], ["bakkerbord", Rect2(_v(plek["zweeft"]), Vector2.ZERO).grow(6.0)], ["brood", Rect2(84, 152, 58, 64)], ["gans", _vier(plek["gans"]["vak"]).grow(4.0)], ["haak", _om(plek["borden"]["haak"]).grow(4.0)],
			["deur", Rect2(11, 156, 56, 102)]]:
			var z: Array = plek["zoom"][q[0]]
			w.van_dichtbij(float(z[1]), float(z[0]), float(z[2 if w.ruim() else 3]))
			w._zoom.x = w._zoom.z
			w._zet_camera()
			for hoek: Vector2 in [q[1].position, q[1].end]: waar(raam.has_point(w.op_scherm(hoek)), "%s van dichtbij op %s: %s in %d" % [q[0], maat, w.op_scherm(hoek), onder])
			w.van_dichtbij(1.0)
			w._zoom.x = 1.0
		ruim_op()

# ------------------------------------------------------------------ van nacht tot dag

## De daklijn in bakker.json is die van het beeld: erboven is het lucht, en eronder het huis of de zee. En de laatste lucht van dageraad.gd is die van de plek zelf: gaat de laag weg, dan verspringt er niets.
func test_de_daklijn_en_de_lucht() -> void:
	var img: Image = Platen.beeld("bakker").get_image()
	var dag: Array = Dageraad.LUCHT[-1]
	var kolom := 0
	for q: Array in plek["daklijn"]:
		gelijk(int(q[0]), kolom, "de daklijn heeft geen gaten")
		kolom = int(q[1])
		for x: int in [int(q[0]) + 3, int((q[0] + q[1]) / 2), int(q[1]) - 4]:
			if q[2] == 51: continue                           # de schoorsteen is een los ding
			waar(dag.any(func(k: Color) -> bool: return absf(k.r - img.get_pixel(x, int(q[2]) - 4).r) + absf(k.b - img.get_pixel(x, int(q[2]) - 4).b) < 0.02), "boven de daklijn is het lucht, bij %d" % x)
			waar(not dag.any(func(k: Color) -> bool: return absf(k.r - img.get_pixel(x, int(q[2]) + 4).r) + absf(k.b - img.get_pixel(x, int(q[2]) + 4).b) < 0.02), "en eronder niet, bij %d" % x)
	gelijk(kolom, 270, "en hij loopt over de hele breedte")
	waar(absf(_hoek("schoorsteen", "schoorsteen").y - 51.0) <= 1.0 and _hoek("schoorsteen", "schoorsteen").x >= 146.0, "de schoorsteen past in zijn stukje daklijn: %s" % _hoek("schoorsteen", "schoorsteen"))

func test_van_nacht_tot_dag() -> void:
	var w := await _wereld()
	gelijk(Dageraad.nu(w), 1.0, "zonder dageraad is het dag")
	var z := Dageraad.zet(w, 0.0)
	await beelden(2)
	var m := z._laag.material as ShaderMaterial
	var vorig := -1.0
	for t: float in [0.0, 0.2, 0.35, 0.5, 0.7, 0.9, 1.0]:
		waar(Dageraad.zet(w, t) == z, "er komt er nooit een bij")
		await beelden(1)
		var k: Vector3 = m.get_shader_parameter("kleur")
		waar(k.x + k.y + k.z > vorig, "op %.2f is het lichter dan ervoor: %s" % [t, k])
		vorig = k.x + k.y + k.z
	waar(not z.visible and vorig == 3.0, "en als het dag is, is de laag weg")
	gelijk([(w.ding("toren")["s"] as CanvasItem).modulate, (w.get("_voor") as CanvasItem).modulate], [Color.WHITE, Color.WHITE], "en de toren en de bloempot hebben hun eigen kleur terug")
	# het licht: eerst alleen de streep onder het luik, en als het open is de hele opening
	Dageraad.zet(w, 0.0)
	await beelden(1)
	waar((m.get_shader_parameter("streep") as Vector4).z > 40.0, "onder het dichte luik valt een streep licht")
	w.zet_beeld("luik", "luik#open")
	await beelden(2)
	var vakken: PackedVector4Array = m.get_shader_parameter("vakken")
	waar((m.get_shader_parameter("streep") as Vector4).z == 0.0 and vakken[0].y == 126.0 and vakken[1] == Vector4.ZERO, "open: dan is de hele opening licht, en is de streep weg")
	w.zet_beeld("deur", "deur#open")
	await beelden(2)
	waar((m.get_shader_parameter("vakken") as PackedVector4Array)[1].w == 258.0, "en door de open deur zie je de gang")
	waar(z._laag.z_index > w.dier("speler").z_index and z._laag.z_index < 3000, "het donker ligt over iedereen heen, en onder de letters op de borden")
	await Dageraad.naar(w, 0.6, 2.0)
	gelijk(Dageraad.nu(w), 0.6, "zonder bewegen is het er meteen")
	ruim_op()

# ------------------------------------------------------------------ wat er beweegt

func _regie() -> Regie:
	var h := await hoofd()
	var r := Regie.new()
	h.regie = r
	h.add_child(r)
	r.nummer = 21
	await r.begin("bakker", {"staplek": "speler"})
	return r

## Elke stap laat staan wat hij neerzet, ook als het kind terugkomt; en elke stap maakt het een beetje lichter.
func test_bakkersluik() -> void:
	var r := await _regie()
	var staat := func(id: String) -> String: return str(r.wereld.ding(id)["naam"])
	Bakkersluik.licht(r)
	var licht: Array[float] = [Bakkersluik.uur(r)]
	var hoger := func(wat: String) -> void:
		licht.append(Bakkersluik.uur(r))
		waar(licht[-1] > licht[-2] and Dageraad.nu(r.wereld) == licht[-1], "%s: het wordt lichter, %s" % [wat, licht])
	gelijk(licht[0], 0.0, "het begint in de nacht")
	await Bakkersluik.open(r)
	gelijk([staat.call("luik"), staat.call("streep"), staat.call("bolletje")], ["luik#open", "niets", "bolletje"], "het luik is open, en op de plank ligt een bolletje deeg")
	hoger.call("het luik")
	await Bakkersluik.hap(r)
	gelijk([staat.call("zwartbrood"), staat.call("likstreep")], ["zwartbrood#hap", "likstreep"], "Nabil nam een hap van het zwarte brood")
	Bakkersluik.vinger(r)
	await Bakkersluik.zet_bord(r)
	gelijk([staat.call("zwartbrood"), staat.call("bakkerbord")], ["niets", "bakkerbord"], "het bord komt waar het brood lag")
	hoger.call("het bord")
	r.opschrift("bakker", "choebz", [1])
	await Bakkersluik.lichtje_zweeft(r)
	waar(Zweeflicht.hier(r.wereld.toneel()).punt() == _v(plek["zweeft"]), "het lichtje hangt boven het bord")
	Bakkersluik.lichtje_weg(r)
	await beelden(2)
	waar(Zweeflicht.hier(r.wereld.toneel()) == null, "en is weer weg")
	var plop := [false]
	await Bakkersluik.plop(r, func() -> void: plop[0] = true)
	waar(plop[0] and staat.call("bolletje") == "niets", "plop: nu zit het op haar kop")
	await Bakkersluik.plop(r)
	gelijk(staat.call("bolletje"), "bolletje#op_haar_kop", "en zonder wie het overneemt blijft het daar liggen")
	Bakkersluik.bolletje_weg(r)
	await Bakkersluik.hang_op(r)
	await beelden(2)
	gelijk([staat.call("bakkerbord"), staat.call("haakbord"), is_instance_valid(r._opschriften.get("bakker")), is_instance_valid(r._opschriften.get("haak"))], ["niets", "haakbord#licht", false, true], "het bord hangt aan de haak, met zijn letters")
	hoger.call("de haak")
	await Bakkersluik.deur_open(r)
	gelijk([staat.call("deur"), staat.call("binnenplank"), staat.call("warmte"), staat.call("likstreep"), staat.call("rook").begins_with("rook#wit")], ["deur#open", "binnenplank#goud", "niets", "niets", true], "de deur is open, het zwarte brood is weg, en de rook is wit")
	hoger.call("de deur")
	await Bakkersluik.nieuw_brood(r)
	waar(staat.call("brood").begins_with("brood#kaal"), "een nieuw brood")
	hoger.call("het brood")
	Bakkersluik.prik(r)
	waar(staat.call("brood").begins_with("brood#vlag"), "met een vlaggetje")
	Bakkersluik.hap_goed(r)
	gelijk(staat.call("brood"), "brood#hap", "en een hap eruit")
	hoger.call("de hap")
	await Bakkersluik.dag(r)
	gelijk([staat.call("toonbankbrood"), staat.call("mand"), Bakkersluik.uur(r), Dageraad.nu(r.wereld)], ["toonbankbrood", "mand", 1.0, 1.0], "het is dag, en de toonbank ligt vol")
	await Bakkersluik.ring(r)
	waar(staat.call("rook").begins_with("rook#wit"), "na de vlinder komt er weer witte rook")
	ruim_op()

func test_grapjes() -> void:
	var w := await _wereld()
	for q: String in ["bakkerbord", "brood#vlag0", "zwartbrood#heel", "mand"]: w.zet_beeld(q.get_slice("#", 0), q)
	for g: Dictionary in Platen.plek("bakker")["grapjes"]:
		if g["ding"] in ["toren", "rook"]: continue            # die bewegen ook uit zichzelf
		var was: String = w.ding(g["ding"])["naam"]
		await w.speel_grapje(g["id"])
		gelijk([w.ding(g["ding"])["bezig"], w.ding(g["ding"])["naam"]], [false, was], g["id"] + " is klaar, en staat er weer zoals het stond")
	ruim_op()
