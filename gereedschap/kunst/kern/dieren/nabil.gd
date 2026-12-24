# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/olifant.gd"
## Nabil, de havenmeester: een grote, beleefde olifant met een blauwe pet. Zijn slurf en de meeste houdingen erft hij van de olifant van Leesspel; hij is slanker,
## staat hoger op zijn poten, en draagt een pet in plaats van een hoge hoed en een strik. Zonder pet: nabil@kaal.gd.
##   achter_om        met zijn rug naar ons en zijn hoofd om (richting 1 en 2). Praat hij terwijl hij zo staat, dan ook met zijn hoofd om
##   leest            met zijn slurf omhoog, bijna tegen het bord boven een deur: zo staat hij er ook als je hem door de poort ziet
##   verlegen         (A en B) sorry: hij verstopt zich achter zijn oren, en gluurt eromheen
##   pakt             hij pakt iets aan met zijn slurf: teken het bij `anker` "bek", dat is het puntje
##   hap              een hap, en kauwen met bolle wangen
##   sjokA en sjokB   zo loopt hij als hij sip is
##   kruk             hij zit op de kruk: zijn voetpunt is dat van de kruk, en de zitting ligt 23 kunstpixels daarboven. Met knipper, kijk, praten, zwaaien en
##                    pakken erbij heet dat nabil@kruk
const Zet := preload("res://kern/dieren/_zet.gd")
const Palet := preload("res://kern/palet.gd")

const PET := [Color("#6FA3DC"), Color("#4E6FA8"), Color("#36486F")]        ## de bol, de rand en de klep: dezelfde pet als op de kruk
const GOUDDRAAD := Color("#FFD768")
const ZITTING := 15.9              ## hoogte van de kruk, in maten van het raster
const OM := ["achter_om", "praatA", "praatB"]                              ## hierbij kijkt hij om als hij met zijn rug naar ons staat

const SLURF_ERBIJ := {
	"wijs": [[28.5, 20, 7.5], [33, 16.5, 7.0], [38, 17, 6.5], [43, 20.6, 5.5], [47, 25, 4.5]],
	"pakt": [[28.5, 20, 7.5], [33, 15.5, 7.2], [37.5, 12.5, 6.8], [42.5, 12.0, 6.4], [46.5, 14.0, 6.0], [47.5, 17.0, 5.8]],
	"hap1": [[28.5, 20, 7.5], [33.5, 16.5, 7.5], [36.4, 12.5, 7.5], [35.4, 9.6, 7.5], [32.6, 9.8, 7.5], [31.2, 11.6, 7.5]],
	"hap2": [[28.5, 20, 7.5], [32.5, 15.5, 8.0], [34, 11, 9.0], [34.6, 7.6, 10.4], [36.6, 6.2, 12.0], [38.6, 7.8, 13.0]],
	"kruk": [[28.5, 20, 7.5], [32.2, 15.5, 8.2], [33.2, 11, 9.6], [33.6, 7.0, 11.4], [35.4, 5.4, 13.6], [37.0, 7.2, 15.0]],
	"hijs": [[28.5, 20, 7.5], [32.5, 15.5, 7.2], [36.0, 17.5, 7.1], [37.0, 23, 7.1], [36.6, 30, 7.6], [36.2, 37, 7.7], [36.2, 44, 6.7], [37.0, 50, 5.4]],
	# over een rand, vanaf dat punt; zie _alleen_slurf()
	"rand": [[-0.2, -14, 0.2], [-0.8, 2, 0.8], [0.4, 12.0, -0.4], [4.6, 16.5, -4.6], [8.8, 13.6, -8.8], [9.2, 8.6, -9.2], [7.0, 6.0, -7.0]],
	"rand_vol": [[-0.2, -14, 0.2], [-0.8, 6, 0.8], [0.4, 18.6, -0.4], [4.8, 23.6, -4.8], [8.4, 21.4, -8.4], [9.4, 17.4, -9.4], [8.2, 14.6, -8.2]],
}

func _init() -> void:
	groot = 0.94
	bouw = {"lang": 10.4, "hoog": 8.0, "breed": 7.8, "y": 17.4, "been": 0.84, "wijd": 3.9, "tand": 1.25}

func gegevens() -> Dictionary:
	var g := super()
	var sjok := {"hx": 1, "hy": -2, "oor": "hang", "staart": "laag", "mond": 2, "oog": 2}
	g["loop"] = [0.95, 0.56, 1.5]
	g["plek"] = "kade"
	g["eigen"] = {
		"achter_om": {}, "leest": {"hy": 1}, "pakt": {"oor": "vooruit", "hx": 1}, "verlegenA": g["eigen"]["verlegenA"], "verlegenB": g["eigen"]["verlegenB"], "sjokA": sjok.merged({"stap": 1}), "sjokB": sjok.merged({"stap": 2}),
		"hap1": {"hy": 1, "oor": "perk", "mond": 3}, "hap2": {"mond": 0, "oog": 1, "wang": 1},
		"kruk": {}, "kruk_knipper": {"oog": 3}, "kruk_kijk": {"oor": "perk", "hx": -1, "hy": 1}, "kruk_praatA": {"mond": 3, "oor": "perk", "hy": 1},
		"kruk_wuifA": {"mond": 1, "oor": "perk"}, "kruk_wuifB": {"mond": 1, "oor": "perk"}, "kruk_pakt": {"oor": "vooruit"},
	}
	g["ook"] = {"nabil@kruk/rust": "kruk", "nabil@kruk/praatB": "kruk", "nabil@kruk/praat": "kruk_praatA", "nabil@kruk/wuif": "kruk_wuifA"}
	for h: String in g["eigen"]: if h.begins_with("kruk_"): g["ook"]["nabil@kruk/" + h.trim_prefix("kruk_")] = h
	g["los"] = {"slurfje": {}, "slurfje_mand": {}, "slurfje_kussens": {}, "petje": {}}                   # voor onderdelen/figuren.gd en figuren2.gd
	for h: String in ["gluurt", "gluurt_pakt"]: g["los"].merge({h: {"oor": "perk"}, h + "_knipper": {"oor": "perk", "oog": 3}, h + "_blij": {"oor": "perk", "oog": 1}, h + "_praat": {"oor": "vooruit"}, h + "_blij_praat": {"oor": "vooruit", "oog": 1}})
	g["alleen_voor"] = ["verlegenA", "verlegenB", "kruk_knipper", "kruk_kijk", "kruk_praatA", "kruk_wuifA", "kruk_wuifB", "kruk_pakt"]
	return g

func houding(naam: String) -> Dictionary:
	var kort := naam.trim_suffix("~")
	var q := super(kort)
	var doet := kort.trim_prefix("kruk_")
	q["naam"] = kort
	q["om"] = naam.ends_with("~")
	q["kruk"] = kort.begins_with("kruk")
	q["slurf"] = {"sjokA": "slap", "sjokB": "slap", "achter_om": "links", "leest": "op", "kruk_knipper": "kruk", "kruk_kijk": "links", "kruk_praatA": "praat"}.get(kort, doet if SLURF.has(doet) or SLURF_ERBIJ.has(doet) else q["slurf"])
	if kort.begins_with("gluurt_pakt"): q["slurf"] = "hijs"
	return q

func _slurfstand(naam: String) -> Array: return SLURF_ERBIJ.get(naam, SLURF.get(naam, []))

## Met zijn rug naar ons en zijn hoofd om: dan tekenen we hem alsof we hem van voren zien, met alleen zijn lijf omgedraaid.
func plaat(naam: String, rot: int) -> Art.Plaat:
	if not (rot in [1, 2] and naam in OM): return super(naam, rot)
	var m := _bouw(naam + "~")
	if not m["zicht"].has(0): m["zicht"][0] = _kijk(0)
	return _teken(m["zicht"][0], 0, rot == 2)

func model() -> void:
	if p["naam"] == "petje":                          # alleen zijn pet, van opzij en met de klep naar rechts: zo loopt hij achter een muur langs (onderdelen/figuren2.gd)
		_T = Transform3D(Basis(Vector3(1, 0, -1).normalized(), -0.62) * Basis(Vector3.UP, PI / 4.0 - 0.20), Vector3.ZERO) * Transform3D(Basis.IDENTITY, Vector3(-21.6, -20.0, -7.5))
		_hoed()
		Zet.zonder_kop(self)
	elif str(p["naam"]).begins_with("gluurt"):        # alleen zijn hoofd, recht van voren (onderdelen/figuren.gd)
		_wijs("rug", Vector3.ZERO)
		_kop(Transform3D(Basis.IDENTITY, Vector3(-4.0, 0, -7.5)), 0.0)
		Zet.om(self, Transform3D(Basis(Vector3.UP, 0.34 - PI / 4.0), Vector3.ZERO))
	elif str(p["naam"]).begins_with("slurfje"): _alleen_slurf(str(p["naam"]).trim_prefix("slurfje_"))
	elif p["kruk"]: _op_de_kruk()
	else: super()

# ------------------------------------------------------------------ omkijken

const OPZIJ := Vector3(9.0, 6.6, 4.6)                                      ## zijn kop komt om zijn schouder heen naar ons toe: zo zie je allebei zijn ogen
const RUG := Basis(Vector3(0, 0, -1), Vector3.UP, Vector3(1, 0, 0))        ## een kwartslag: zijn neus wijst dan van ons af

func _benen(lijf: Transform3D, til: float) -> void:
	super(lijf, til)
	if p["om"]:
		_draai_om()
		for n: String in _punt.keys(): if n.begins_with("teen"): _punt.erase(n)        # aan de achterkant zie je geen teentjes

## Alles wat er tot nu toe staat (romp, staart en benen) een kwartslag om zijn voetpunt.
func _draai_om() -> void: Zet.om(self, Transform3D(RUG, Vector3.ZERO))

func _kop(lijf: Transform3D, til: float) -> void:
	if p["om"]: lijf = Transform3D(Basis.IDENTITY, RUG * (lijf * NEK) - NEK + OPZIJ)    # zijn nek zit nu verderop, maar zijn gezicht kijkt naar ons
	super(lijf, til)

# ------------------------------------------------------------------ op de kruk

func _op_de_kruk() -> void:
	var y := ZITTING
	_T = Transform3D.IDENTITY
	_bol(Vector3(-1.6, y + 7.4, 0), Vector3(7.6, 8.4, 7.8), C["b"], "lijf")
	_bol(Vector3(-0.6, y + 13.4, 0), Vector3(6.4, 6.4, 6.8), C["b"], "lijf", 4.0)
	_kleur(Vector3(5.4, y + 7.0, 0), Vector3(3.4, 6.4, 4.6), C["b"].lerp(C["l"], 0.6), "lijf")
	_wijs("rug", Vector3(-6.0, y + 13.0, 0))
	_staf(Vector3(-7.6, y + 5.0, 0), Vector3(-10.6, y + 1.0, 1.0), 1.0, 0.8, C["b"], "staart")
	_staf(Vector3(-10.6, y + 1.0, 1.0), Vector3(-11.4, y - 3.6, 1.6), 0.8, 0.7, C["b"], "staart")
	_bol(Vector3(-11.4, y - 4.8, 1.6), Vector3(1.4, 2.0, 1.4), C["d"].darkened(0.28), "kwast")
	for i in 4:
		var kant := -1.0 if i % 2 == 0 else 1.0
		var g := "been%d" % i
		if i < 2:                                 # achterpoten over de rand, met de voeten in de lucht
			_staf(Vector3(2.0, y + 2.8, kant * 4.2), Vector3(7.6, y + 1.8, kant * 5.0), 3.7, 3.4, C["b"], g)
			_staf(Vector3(7.6, y + 1.8, kant * 5.0), Vector3(8.4, y - 5.4, kant * 5.4), 3.3, 3.0, C["b"], g, 0.6)
			_bus(Vector3(8.6, y - 7.4, kant * 5.4), 1.6, 3.3, 3.0, C["b"], g, 1.0)
			_teentjes(Vector3(8.6, y - 8.0, kant * 5.4), 3.3, i)
		else:                                     # voorpoten op zijn knieen
			_staf(Vector3(1.6, y + 13.0, kant * 5.6), Vector3(5.2, y + 8.4, kant * 7.0), 2.9, 2.7, C["b"], g)
			_staf(Vector3(5.2, y + 8.4, kant * 7.0), Vector3(8.4, y + 6.0, kant * 5.0), 2.7, 2.7, C["b"], g, 0.6)
			_teentjes(Vector3(8.6, y + 4.8, kant * 5.0), 2.7, i)
	_kop(Transform3D(Basis.IDENTITY, Vector3(1.6, y + 18.6, 0) - NEK), 0.0)

# ------------------------------------------------------------------ alleen zijn slurf, over een rand

func _alleen_slurf(met: String) -> void:
	p["slurf"] = "rand" if met == "slurfje" else "rand_vol"
	_slurf(Transform3D.IDENTITY)
	for v: Dictionary in _vorm: v.merge({"g": "slurf", "vloei": 0.0}, true)
	var m: Vector3 = _punt["bek"]
	Zet.zonder_kop(self)
	if met == "mand":
		_T = Transform3D(Basis.IDENTITY, m + Vector3(-0.6, -11.4, 0.6))
		for i in 8:                               # het hengsel: daar hangt het aan
			var a := PI * i / 8.0
			var b := PI * (i + 1) / 8.0
			_staf(Vector3(cos(a) * 3.6, 1.6 + sin(a) * 10.4, -cos(a) * 3.6), Vector3(cos(b) * 3.6, 1.6 + sin(b) * 10.4, -cos(b) * 3.6), 0.6, 0.6, Palet.HOUT[4], "hengsel")
		_bus(Vector3(0, -1.0, 0), 2.7, 4.2, 5.4, Palet.HOUT[1], "mand", 0.6)
		for y: float in [-2.8, -1.0, 0.8]: _kleur(Vector3(0, y, 0), Vector3(9, 0.4, 9), Palet.HOUT[3], "mand")
		for q: Array in [[-3.2, 3.2, 0.0, Palet.ROZE[2]], [-1.6, 1.6, 1.6, Palet.GEEL[2]], [0.0, 0.0, 0.4, Palet.BLAUW[3]], [1.6, -1.6, 1.8, Palet.MINT[2]], [3.2, -3.2, 0.2, Palet.ROOD[2]]]:      # een rij knijpers steekt eruit
			_staf(Vector3(q[0], 1.0, q[1]), Vector3(q[0] * 1.15, 4.6 + q[2], q[1] * 1.15), 0.95, 0.85, q[3], "knijper%d" % int(q[0] * 10))
	elif met == "kussens":
		_T = Transform3D(Basis.IDENTITY, m + Vector3(0, -6.0, 0))
		for q: Array in [[Vector3(-0.4, -3.6, 0.6), Palet.BLAUW[2]], [Vector3(0.6, -0.2, -0.4), Palet.GEEL[1]], [Vector3(-0.2, 3.0, 0.4), Palet.ROZE[1]]]:
			_bol(q[0], Vector3(6.6, 2.2, 6.2), q[1], "kussen%d" % int(q[0].y), 0.0, Vector3(0, 0.3, 0))
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------ de pet, en zijn gezicht

func _hoed() -> void:
	_T = _T * _stelsel(Vector3(21.6, 27.6, 7.5), -0.06, 0.0, -0.05)
	_bol(Vector3(5.2, -0.3, 0), Vector3(3.6, 0.8, 4.6), PET[2], "klep", 0.0, Vector3(0, 0, -0.16))
	_bus(Vector3(0, 0.6, 0), 1.3, 5.7, 5.9, PET[1], "band", 0.5)
	_kleur(Vector3(0, -0.1, 0), Vector3(9, 0.55, 9), GOUDDRAAD, "band")
	_bol(Vector3(-0.3, 3.0, 0), Vector3(7.0, 2.7, 7.3), PET[0], "bol")
	_bol(Vector3(5.9, 1.4, 0), Vector3(0.9, 1.3, 1.3), GOUDDRAAD, "speld")

func _oren() -> void:
	super()
	if int(p["oog"]) == 4: _wijs("oog_ver", Vector3(29.0, 21.8, 7.5 - 3.3)); _punt["oog_ver"] += Vector3.ONE * 1.4            # het grote schrikoog verderop past zo nog helemaal op zijn hoofd
	if p.get("wang", 0): for kant: float in [-1.0, 1.0]: _bol(Vector3(26.0, 16.0, 7.5 + kant * 5.0), Vector3(3.9, 3.7, 3.6), C["b"], "kop", 1.0)      # zijn mond vol: bolle wangen

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	_ogen_erop(img, z, o, spiegel)
	for i in 4:
		for k in 3: if _punt.has("teen%d%d" % [i, k]): _erop(img, z, "teen%d%d" % [i, k], ["ww", "wW"], {"w": C["t"], "W": C["t"].darkened(0.1)}, o, spiegel)
