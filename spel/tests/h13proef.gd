# SPDX-License-Identifier: GPL-3.0-or-later
class_name H13proef
extends Echtproef
## Voor de proeven van hoofdstukje 13 in echte tijd: begin na elk stuk dat je wilt, met alles precies zoals het dan bewaard is. En wat er in goud op de borden staat.
##   var r := await _na("dag")            alles tot en met het bord van de haan is af, en de markt is open; "" = vooraan
##   var r := await _na("samak", true)    en dit kind begon bij de vis, en niet bij de dadels
##   await _tikt("pan")                   het verhaal wacht hierop, iedereen is uitgepraat, en het kind tikt erop
##   H13proef.gevaar(r)                   wat er nu in goud staat en niet mag: [] als alles goed is

static var _bewaard := {}              ## "dadels" of "vis" -> stuk -> wat er bewaard was

func _speel_voor(vis: bool) -> void:
	var uit := {}
	var h_ := await hoofd()
	h_.speel(13)
	for i in 6000:
		await beelden()
		var r: Regie = h_.regie
		if r.paneel == null or h_._wisselt: continue
		var stuk := r.gebleven()
		if stuk != "" and not uit.has(stuk): uit[stuk] = Staat.gegevens["gebleven"].duplicate(true)
		if r._stap == "klaar": break
		match str(r._wacht["soort"]):
			"tik": r.wereld.getikt.emit("pan" if vis and r._wacht["wat"] == "doek" and r.is_af("dag") and not r.is_af("samak") else str(r._wacht["wat"]).trim_prefix("dier:").replace("haan", "kratten"))
			"schrijf": if r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
	_bewaard["vis" if vis else "dadels"] = uit
	h_.stop_verhaal()
	await beelden(3)
	ruim_op()

func _na(stuk: String, vis := false, maat := Vector2i(360, 640)) -> Regie:
	var welk := "vis" if vis else "dadels"
	if stuk != "" and not _bewaard.has(welk): await _speel_voor(vis)
	await _begin({"kent_stip": true, "weet_van_stip": true}, maat)
	if stuk != "":
		if not _bewaard[welk].has(stuk): fout("na '%s' is er niets bewaard; wel na %s" % [stuk, _bewaard[welk].keys()])
		else: Staat.gegevens["gebleven"] = _bewaard[welk][stuk].duplicate(true)
	h.speel(13)
	await _wacht(func() -> bool: return h.regie.paneel != null and not h._wisselt, "hoofdstukje 13 na '%s'" % stuk)
	return h.regie

func _uitgepraat() -> bool: return await _wacht(func() -> bool: return h.regie._spreekt == "" and h.regie._tussendoor.is_empty(), "iedereen is uitgepraat")

func _tikt(wat: String) -> void:
	if await _wacht(func() -> bool: return h.regie.wachten.wacht_nu and h.regie._wacht["soort"] == "tik" and wat in h.regie.wachten.mogelijk().map(func(q: String) -> String: return q.trim_prefix("ding:")), "het verhaal wacht op %s" % wat) and await _uitgepraat(): _tik_op(wat)

func _naam(ding: String) -> String: return str(h.regie.wereld.ding(ding)["naam"])

## Het kind schrijft deze letter, uit het hoofd, midden op het vlak.
func _schrijf_zomaar(v: TekenVlak, letter: String) -> void:
	var romp := Schrijver.romp(letter + "_los")
	var schaal := minf(v.size.x, v.size.y) / 230.0
	var zet := Transform2D(0.0, Vector2.ONE * schaal, 0.0, v.size * 0.5 - Schrijver.kader(romp).get_center() * schaal)
	for lijn: PackedVector2Array in romp:
		_pen_neer(v, zet * lijn[0])
		for p in lijn: _pen_naar(v, zet * p)
		_pen_op(v)

## Het kind zet deze lichtjes bij het tandje vooraan: 1 of 2 erboven, of -1 eronder.
func _zet_lichtjes(n: int) -> bool:
	var r: Regie = h.regie
	if not await _wacht(func() -> bool: return r.vlak != null and is_instance_valid(r.vlak) and r.vlak._fase == "schrijft" and r.vlak._romp and r.vlak._lichtjes.is_empty(), "de lichtjes zweven"): return false
	await _s(0.4)
	var v := r.vlak
	for p: Vector2 in Schrijver.puntjes({1: "noen_begin", 2: "taa_begin", -1: "baa_begin"}[n]):
		_pen_neer(v, v.bord.past(0) * p)
		_pen_op(v)
		await _s(0.3)
	return true

## De luiken, het doek, de vis en de mand; wat er in goud op de borden staat (haan, viskraam, dadelkraam); de bootjes aan de kade; en wie er zijn.
func _zie(r: Regie) -> Array:
	var goud := {}
	for q: Array in borden(r): goud[q[0]] = "".join(q[1])
	return [_naam("luik").get_slice("#", 1), _naam("doek").get_slice("#", 1).left(7), _naam("viskist"), _naam("mand").get_slice("#", 0), goud.get("jawm", ""), goud.get("samak", ""), goud.get("tamr", goud.get("namir", "")), goud.get("maa", ""),
		r.bootjes.filter(func(b: Bootje) -> bool: return b.position.y > 150.0).size(), ["haan", "nabil", "rana"].filter(func(id: String) -> bool: return r.wereld.dier(id) != null)]

# ------------------------------------------------------------------ wat er in goud staat

## Zo heten de borden van dit hoofdstukje, helemaal af.
const HEEL: Array[String] = ["يوم", "نمر", "تمر", "لا", "سمك", "ما"]
## En dit mag er in goud staan zolang een bord nog niet af is. Verder niets: een ander stukje heeft nog niemand nagekeken.
const HALF := {
	"jawm": ["ي", "يو"],                   # Jaa, en dan Waaw erachter: geen woord. Miem schrijft het kind
	"namir": ["ن", "ر"],                   # Noen en Raa staan er al, los van elkaar; komt Miem ertussen, dan staat de luipaard er
	"tamr": ["مر"],                        # Miem en Raa, achter het kale tandje waar het kind een lichtje bij kiest (docs/VERHAAL-3.md, stap 5)
	"samak": ["م", "مك"],                  # Miem, en dan Kaaf erachter. Sien komt als laatste: met alleen Miem staat er vergif
	"laa": ["ا"],                          # Laam stapt er even uit, voor een kind dat niets zegt
	"maa": ["م"]}                          # Miem, en meteen daarna Alif

## De letters van dit bord die goud zijn, in stukjes die aan elkaar grenzen, van rechts naar links gelezen.
static func stukjes(letters: Array, standen: Array, niet := -1) -> Array[String]:
	var uit: Array[String] = [""]
	for i in letters.size():
		if standen[i] in ["goud", "kaal"] and i != niet: uit[-1] += str(Woorden.letter(letters[i])["ar"])
		elif uit[-1] != "": uit.append("")
	return uit.filter(func(s: String) -> bool: return s != "")

static func _letters(woord: String) -> Array: return Woorden.woord(woord)["letters"].map(func(l: Dictionary) -> String: return str(l["wie"]))

## Elk bord in beeld: klein in de plek, groot voor het kind, en onder zijn hand. [woord, wat er goud is]
static func borden(r: Regie) -> Array:
	var uit := []
	for o: Opschrift in r.borden(): if o.is_visible_in_tree(): uit.append([o.woord, stukjes(o.letters, o.standen), "in de plek"])
	if r.bord != null and is_instance_valid(r.bord): uit.append([r.bord.woord, stukjes(_letters(r.bord.woord), r.bord.stand()["standen"], r.bord._uit), "groot"])
	if r.vlak != null and is_instance_valid(r.vlak) and r.vlak.bord != null: uit.append([r.vlak.bord.woord, stukjes(_letters(r.vlak.bord.woord), r.vlak.bord.stand()["standen"], r.vlak.bord._uit), "onder de hand"])
	return uit

static func gevaar(r: Regie) -> Array[String]:
	var uit: Array[String] = []
	if not r.op_plek(): return uit
	for q: Array in borden(r): for s: String in q[1]: if not s in HEEL and not s in HALF.get(q[0], []): uit.append("%s (%s, %s) bij %s" % [s, q[0], q[2], r._stap])
	return uit
