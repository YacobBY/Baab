# SPDX-License-Identifier: GPL-3.0-or-later
extends Bergproef
## De lamp boven in de toren: kloppen de punten in lamp.json met het beeld, telt een tik op precies dat wat Stip noemt, staat het overal helemaal in beeld, en ligt de tekening in het licht precies op die in
## het donker? Wat er gebeurt staat in test_lamp_verhaal.gd. Wat hij met test_berg.gd deelt staat in bergproef.gd.
const DINGEN := ["nest", "glas", "lamp", "wiel", "kan", "leuning"]
const BEELDJES := ["nest#0", "nest#knipper", "glas", "glas#aan", "lamp#uit", "lamp#glim", "lamp#vlam", "lamp#aan0", "lamp#aan1", "wiel", "kan", "kan#druppel", "leuning", "leuning#0", "leuning#7"]
const VOORAAN := ["speler", "maatje", "baba", "baba_naast", "wachter", "wachter_wiel", "wachter_olie", "baba_trap", "glas_speler", "glas_maatje", "glas_baba", "glas_wachter"]
## "Waar Stip op wijst" in VERHAAL-7.md, hoofdstukje 5.
const WIJST := {
	"de lamp, uit": [[["lamp", "lamp#uit"], ["wiel", "wiel"], ["kan", "kan"]], ["ding:lamp", "ding:wiel", "ding:kan"]],
	"de lamp, aan": [[["lamp", "lamp#aan1"], ["wiel", "wiel"]], ["ding:lamp", "ding:wiel", "ding:kan"]],      # Stip noemt ze samen
	"de leuning": [[["leuning", "leuning"]], ["ding:leuning"]],
}
const VIER := ["saad", "taa_dik", "dhaa_dik", "daad"]

func _init() -> void: lees("lamp")

func test_alles_is_er() -> void:
	var p := Platen.plek("lamp")
	for id: String in DINGEN: waar(p["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == id), "ding " + id)
	for n: String in BEELDJES: waar(Platen.heeft_ding("lamp", n), "beeldje " + n)
	for s: String in VOORAAN: waar(p["staan"].has(s), "staplek " + s)
	for id: String in Lampkamer.BINNEN: waar(p["staan"].has("stip_" + id), "stip_" + id)
	for k: String in ["lamp", "wiel", "kan", "leuning", "stad", "boot_saad", "boot_taa_dik", "boot_dhaa_dik", "boot_daad"]: waar(plek["zoom"].has(k), "zoom op " + k)
	for n: String in ["havenmaan", "handgrond"]: waar(Platen.heeft("licht", n), "van licht: " + n)
	for l: String in Lampkamer.LADING.values(): for i in 4: waar(Platen.heeft("bootjes", "boot/%s#%d" % [l, i]), "bootje %s#%d" % [l, i])

func test_tikvlakken() -> void: await _vlakken_goed({}, ["ding:lamp", "ding:wiel", "ding:kan", "ding:leuning", "ding:glas"], ["ding:glas ding:lamp", "ding:glas ding:wiel", "ding:glas ding:leuning", "ding:glas ding:kan", "ding:kan ding:wiel", "ding:lamp ding:wiel", "ding:leuning ding:wiel"])      # het glas is overal erachter: het beeld zegt wie je raakt
func test_wat_stip_noemt() -> void: await _tikt_op_alles(WIJST, ["speler", "maatje"])

## Het glas zelf is leeg, en toch telt een tik erop: links van de lamp, rechts ervan, en als jullie eraan staan overal.
func test_het_glas() -> void:
	for maat in MATEN:
		var w := await _wereld(maat)
		for p: Vector2 in [Vector2(50, 150), Vector2(230, 150), Vector2(50, 200), Vector2(232, 200)]: gelijk(w._wat(w.op_scherm(p)), "ding:glas", "een tik op de ruit bij %s op %s" % [p, maat])
		for d: String in Lampkamer.BINNEN: w.zet_beeld(d, "niets")
		await beelden(2)
		for p: Vector2 in [Vector2(135, 150), Vector2(135, 205), Vector2(100, 180), Vector2(250, 130)]: gelijk(w._wat(w.op_scherm(p)), "ding:glas", "aan het glas: %s op %s" % [p, maat])
		ruim_op()

func test_in_beeld() -> void:
	await _in_beeld(VOORAAN, [["lamp", Rect2(100, 90, 70, 100)], ["wiel", Rect2(68, 180, 134, 48)], ["kan", Rect2(72, 238, 38, 30)], ["leuning", Rect2(196, 230, 72, 70)]] + VIER.map(func(l: String) -> Array:
		var q: Array = plek["boot"]["bij"][Lampkamer.PLAATS[l]]
		return ["boot_" + l, Rect2(q[0] - 24.0 * q[2], q[1] - 64.0 * q[2], 48.0 * q[2], 66.0 * q[2])]))
func test_grapjes() -> void: await _grapjes_goed({})

## De lucht loopt door, en de ribben van de koepel ook: die zijn hier van het glas (een ding), en daarboven van de achtergrond.
func test_de_lucht_erboven() -> void:
	var boven := Platen.beeld("lamp", "boven_avond").get_image()
	var hier := Platen.beeld("lamp", "avond").get_image()
	gelijk(boven.get_size(), Vector2i(270, 120), "120 rijen")
	var ribben := 0
	for x in 270:
		var a := boven.get_pixel(x, 119)
		var b := hier.get_pixel(x, 0)
		if absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) <= 0.12: continue
		ribben += 1
		waar(range(-2, 3).any(func(i: int) -> bool: return _kleur("glas", "glas", Vector2(x + i, 0.5)).a > 0.5), "wat op rij 0 springt is een rib: %d" % x)
	waar(ribben > 0 and ribben <= 12, "vier ribben: %d" % ribben)


## Wie praat staat voor niets wat Stip noemt, en iedereen staat vrij.
func test_staplekken() -> void:
	var w := await _wereld()
	for naam: String in VOORAAN: waar(w.vrij(w.staplek(naam)), naam + " is vrij")
	for d: String in ["speler", "maatje"]:
		gelijk(_ervoor(w.dier(d), Rect2(68, 184, 134, 34)), 0, d + " staat niet voor de ruitjes van het wiel")
		gelijk(_ervoor(w.dier(d), Rect2(200, 230, 70, 70)), 0, d + " staat niet voor de leuning")
	ruim_op()

## Een tekening, twee soorten licht: elke rand ligt op dezelfde plaats, en in het donker is alles veel donkerder.
func test_een_tekening() -> void:
	var licht := Platen.beeld("lamp", "achter").get_image()
	var donker := Platen.beeld("lamp", "avond").get_image()
	gelijk(licht.get_size(), donker.get_size(), "even groot")
	var l := 0.0
	var d := 0.0
	for y in range(130, 360, 3): for x in range(0, 270, 3):
		l += licht.get_pixel(x, y).get_luminance()
		d += donker.get_pixel(x, y).get_luminance()
	waar(d < l * 0.45, "in het donker: %.2f van wat het in het licht is" % (d / l))
	for q: Vector2i in [Vector2i(80, 160), Vector2i(41, 156)]: waar(licht.get_pixelv(q).get_luminance() < 0.4 and donker.get_pixelv(q).get_luminance() < 0.1, "de poort en de hut zijn open: %s" % q)

## De raampjes die aangaan zijn echte raampjes (of een lantaarn langs de trap), geen twee op dezelfde plaats, en in elke straat een paar.
func test_de_straten() -> void:
	var licht := Platen.beeld("lamp", "achter").get_image()
	gelijk(plek["straten"].size(), 7, "zeven straten, net als in het spelletje")
	var gezien := {}
	for s: Array in plek["straten"]:
		waar(s.size() >= 5, "in elke straat branden er een paar: %d" % s.size())
		for q: Array in s:
			waar(not gezien.has(q), "dubbel: %s" % [q])
			gezien[q] = true
			waar(q[1] > 88 and q[1] < 166, "in de stad: %s" % [q])
			if q[0] > 121 and q[0] < 156: continue               # de leeszaal en de lantaarns langs de trap
			waar(licht.get_pixel(int(q[0]) - 1, int(q[1])).get_luminance() < 0.52, "daar is een raam: %s" % [q])

## De bootjes liggen in het water, hun zeil is aan het glas helemaal te zien en niet achter een spijl, ze liggen niet over elkaar, en ze varen nergens over land.
func test_de_bootjes() -> void:
	var b: Dictionary = plek["boot"]
	gelijk([b["wacht"].size(), b["bij"].size(), b["lig"].size(), b["vaart"].size(), b["thuis"].size()], [4, 4, 4, 4, 24], "vier die zoeken, en vierentwintig in de haven")
	var zeil := func(q: Array, m: float) -> Rect2: return Rect2(q[0] + (b["zeil"][0] - b["zeil_breed"] / 2.0) * m, q[1] + (b["zeil"][1] - b["zeil_hoog"] / 2.0) * m, b["zeil_breed"] * m, b["zeil_hoog"] * m)
	for soort: String in ["wacht", "bij", "lig"]: for i in 4:
		var q: Array = b[soort][i]
		var m: float = q[2] if q.size() > 2 else b["maat"]
		waar(q[1] > 168 and q[1] < 230, "%s %d ligt in het water" % [soort, i])
		if i > 0: waar(zeil.call(q, m).end.x < zeil.call(b[soort][i - 1], b[soort][i - 1][2] if q.size() > 2 else b["maat"]).position.x + 0.5, "%s: van rechts naar links, zoals je leest" % soort)
		if soort != "lig": for s: int in [14, 89, 181, 256]: waar(not zeil.call(q, m).intersects(Rect2(s - 2, 0, 4, 360)), "%s %d zit niet achter de spijl van %d: %s" % [soort, i, s, zeil.call(q, m)])
	for v: Array in b["vaart"]: for q: Array in v: waar(q[1] > 170, "varen over water: %s" % [q])
	for i in 4: gelijk(b["vaart"][i][-1], b["lig"][i], "en hij komt aan waar hij ligt")
	var haven := {}
	for q: Array in b["thuis"]:
		haven[q] = true
		waar(q[0] > 38 and q[0] < 128 and q[1] + 11 > 168 and q[1] + 11 < 186, "in de haven: %s" % [q])
	gelijk(haven.size(), 24, "geen twee op dezelfde plaats")
	for l: String in VIER: waar(b["ver"].has(l) and plek["letters"].has(l), "een lantaarn en een plek voor de letter: " + l)

## De leuning in het beeld is de lijn waar ze vanaf glijden.
func test_de_leuning() -> void:
	var koper := _punten("leuning", "leuning")
	for q: Array in plek["roetsj"].slice(0, 4): waar(koper.any(func(p: Vector2) -> bool: return p.distance_to(_v(q)) < 4.5), "daar is de leuning: %s" % [q])
	waar(plek["roetsj"][-1][0] > 280, "en hij loopt het beeld uit")
	for i in plek["roetsj"].size() - 1: waar(plek["roetsj"][i + 1][1] > plek["roetsj"][i][1], "steeds naar beneden")
