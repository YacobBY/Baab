# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoe de dingen op de plekken van verhaal 2 heten. De hoofdstukjes rekenen op deze namen; hoe iets eruitziet en waar het staat zegt de plek zelf.
##   Tuinplekken.mist("tuin")      wat er op die plek niet is, of anders heet. [] = alles is er
## Een ding staat er met zijn beelden: "tuindeur": "dicht rammel kier open" is tuindeur#dicht, tuindeur#rammel ... Een - ervoor: het is er pas als het verhaal het neerzet.

const PLEKKEN := {
	"kade": {
		"uitgangen": ["plein", "heuvel"],
		"dingen": {"-bankje": "", "-schildpad_lager": "0 duikt"},
		"staan": "noera_kade yara_kade stip_heuvel",
		"punten": []},
	"heuvel": {
		"uitgangen": ["kade", "tuin"],
		"dingen": {"kasraam": "wit schaduw0 schaduw1", "tuindeur": "dicht rammel kier open", "tuindeurbord": "licht", "tak": "0 wiebel0 wiebel1 zonder", "-bes": "", "karretje": "",
			"toeter": "0 stoot0 stoot1", "leitje": "", "toren": "schildpad duikt 0", "zwerm": "", "-kleintje": "0 krul0 krul1"},
		"staan": "speler maatje kade tuin kasraam tak tuindeur toeter noera_muur yara_muur rana_muur rana_karretje rana_deur tuinman stip_kasraam stip_tak stip_tuindeur stip_toeter stip_kade",
		"punten": ["toren.top", "borden.tuindeur", "borden.leitje", "tak.vak", "tak.letter", "tak.hoog", "tak.muur", "zoom.kasraam", "zoom.tak", "zoom.toeter", "zoom.tuindeur", "zwaai"]},
	"tuin": {
		"uitgangen": ["heuvel", "tuinhuis"],
		"dingen": {"kruiwagen": "vol leeg", "hekje": "", "stok_1": "", "stok_2": "", "stok_3": "", "stok_4": "", "stok_los": "", "glas": "vol leeg", "bloembed": "slap fris", "bloembedbord": "licht",
			"strik_rood": "0 duikt0 duikt1", "strik_geel": "0 duikt0 duikt1", "strik_blauw": "0 duikt0 duikt1", "-bedspul": "kussen deken thee", "moerbeiboom": "dorst 1 2 3 vol", "boombord": "licht",
			"regenton": "0 kikker0 kikker1 kikker2", "klimop": "dicht ritselt tilt paadje", "toren": "", "zwerm": "", "-kleintje": "0 krul0 krul1"},
		"staan": "speler maatje heuvel tuinhuis strook bed boom regenton tuinman_strook tuinman_bed tuinman_ton tuinman_boom tuinman_klimop tuinman_kruiwagen noera_bed yara_bed rana_bed noera_boom yara_boom stip_strook stip_bloembed stip_moerbeiboom stip_regenton stip_klimop stip_tuinhuis",
		"punten": ["toren.top", "borden.bloembed", "borden.boom", "planten.1.voet", "planten.2.voet", "planten.3.voet", "planten.4.voet", "planten.los.voet", "planten.1.bordje", "planten.los.bordje", "bed.rana",
			"bed.noera", "bed.yara", "kruiwagen.wie", "zoom.strook", "zoom.bed", "zoom.boom", "zoom.klimop", "zwaai"]},
	"tuinhuis": {
		"uitgangen": ["tuin"],
		"dingen": {"klimop": "dicht ritselt valt0 valt1 valt2", "punt": "0", "-dana": "0 1 2 3 4 5 weg kop half hangt plons", "huis": "0 nat", "-rook": "", "deurtje": "dicht open", "luiken": "dicht open", "huisbord": "licht", "noerabord": "licht",
			"yarabord": "licht", "-bankje": "", "-bankjebord": "licht", "-lantaarn": "uit aan", "-lantaarnbord": "licht", "muurtje": "", "-kleintje": "0 krul0 krul1", "wegwijzer": "0 wiebel0 wiebel1",
			"wegwijzerbord": "licht", "brievenbus": "dicht klap open", "brievenbusbord": "licht", "-karretje": "", "-toeter": "", "-leitje": "", "-koffer": "", "-cadeau": "pakje open", "-kring": "leeg vuur as",
			"-verfpot_1": "", "-verfpot_2": "", "-verfpot_3": "", "toren": "schildpad duikt 0 luikje", "zwerm": "", "-trapdeur": ""},
		"staan": "speler maatje tuin noera_huis yara_huis noera_bankje yara_bankje rana_bankje noera_deur yara_deur rana_deur rana_tuin tuinman_huis tuinman_deur nabil nabil_huis baba baba_bankje speler_bankje maatje_bankje stip_punt stip_dana stip_huis stip_paal stip_lantaarn stip_bankje stip_verfpotten stip_tuin",
		"punten": ["toren.top", "toren.raam", "borden.huis", "borden.noera", "borden.yara", "borden.bankje", "borden.lantaarn", "borden.wegwijzer", "borden.brievenbus", "borden.leitje", "dana.vak", "dana.letter", "dana.hoog", "dana.nok",
			"eend.wie", "eend.vak", "eend.letter", "eend.hoog", "ramen.noera", "ramen.yara", "ramen.zusjes", "deurtje.wie", "muurtje.pet", "lucht", "lucht_lijn", "boot.maat", "boot.wacht", "boot.vaart", "boot.lig",
			"stad.baa", "stad.alif", "stad.noen", "stad.raa", "stad.taa", "stad.waaw", "stad.daal", "stad.jaa", "zon", "zoom.huis", "zoom.deurtje", "zoom.ramen", "zoom.paal", "zoom.lantaarn", "zoom.bankje", "zoom.zee", "zwaai"]},
}

static func is_er(plek: String) -> bool: return FileAccess.file_exists("res://plekken/%s/plek.json" % plek)

## Een beeld, of een rij die met `lus` rondloopt: kring#vuur0, kring#vuur1 ...
static func _heeft(plek: String, beeld: String) -> bool: return ["", "0", "#0"].any(func(q: String) -> bool: return Platen.heeft_ding(plek, beeld + q))

static func mist(plek: String, hoort: Dictionary = PLEKKEN.get(plek, {})) -> Array:
	var uit: Array = []
	var p := Platen.plek(plek)
	var dingen := {}
	for d: Dictionary in p.get("dingen", []): dingen[d["id"]] = d
	for u: String in hoort["uitgangen"]:                     # "trap_links:dak" heet anders dan waar hij heen gaat
		if not p.get("uitgangen", []).any(func(q: Dictionary) -> bool: return q["id"] == u.get_slice(":", 0) and q["naar"] == u.get_slice(":", int(":" in u))): uit.append("uitgang " + u)
	for naam: String in hoort["dingen"]:
		var id := naam.trim_prefix("-")
		if not dingen.has(id):
			uit.append("ding " + id)
			continue
		if naam.begins_with("-") != (dingen[id]["plaat"] in ["niets", id + "#weg"]): uit.append("%s %s aan het begin" % [id, "staat er al" if naam.begins_with("-") else "is er niet"])
		for b: String in hoort["dingen"][naam].split(" ", false): if not _heeft(plek, "%s#%s" % [id, b]) and not (b == "0" and _heeft(plek, id)): uit.append("%s#%s" % [id, b])
		if naam.begins_with("-") and hoort["dingen"][naam] in ["", "licht"] and not _heeft(plek, id): uit.append("het beeld " + id)
	for s: String in hoort["staan"].split(" "): if not p.get("staan", {}).has(s): uit.append("staplek " + s)
	for q: String in hoort["punten"]:
		var hier: Variant = Platen.punten(plek)
		for stuk in q.split("."): hier = hier.get(stuk) if hier is Dictionary else null
		if hier == null: uit.append("%s.json: %s" % [plek, q])
	return uit
