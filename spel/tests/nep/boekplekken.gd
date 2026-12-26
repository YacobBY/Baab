# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoe de dingen op de plekken van verhaal 3 heten, zoals tuinplekken.gd dat voor verhaal 2 doet. De hoofdstukjes rekenen op deze namen; hoe iets eruitziet en waar het staat zegt de
## plek zelf.
##   Boekplekken.mist("markt")      wat er op die plek niet is, of anders heet. [] = alles is er
## Een ding staat er met zijn beelden: "luik": "dicht kier open" is luik#dicht, luik#kier, luik#open. Een - ervoor: het is er pas als het verhaal het neerzet.

const Tuinplekken := preload("res://tests/nep/tuinplekken.gd")

const PLEKKEN := {
	"grotetrap": {
		"uitgangen": ["leeszaal", "markt"],
		"dingen": {"boekdeur": "dicht kier half open", "luikje": "dicht half open", "boekdeurbord": "licht", "leeslint": "trek", "wijzer": "", "pijl": "0 1 2 3 4 5 6 7", "wijzerbord": "licht", "-rondbord": "licht",
			"kar": "doek beweeg0 glijdt0 open leeg", "lantaarn_links_0": "", "lantaarn_links_9": "", "lantaarn_rechts_0": "", "lantaarn_rechts_9": "", "trap_links": "", "trap_rechts": "", "-krab": "", "-meeuw": "", "-veer": "",
			"toren": ""},
		"staan": "speler maatje baba rana rana_kar deur leeuw speler_nacht maatje_nacht trap_links trap_rechts trap_links_1 trap_links_3 trap_rechts_1 trap_rechts_3 speler_halte_links speler_halte_rechts maatje_halte_links maatje_halte_rechts stip_boekdeur stip_kar stip_wijzer stip_leeslint",
		"punten": ["borden.boekdeur", "borden.wijzer", "borden.rond", "kar.vak", "kar.letter", "kar.hoog", "luikje.midden", "deur.gat", "deur.ogen", "deur.leeuw", "wijzer.haan", "leuning.rechts", "leuning.links", "zwaai"]},
	"leeszaal": {
		"uitgangen": ["grotetrap"],
		"dingen": {"raam": "0 lichtje open", "luiken": "dicht half open", "gordijn": "open val0 val1 dicht kier wiebel0", "nachtbord": "nacht draai0 draai1 draai2 dag nachtlicht daglicht", "balie": "", "baliebord": "licht",
			"koektrommel": "0 wipt zonder koekjes om licht rammelt0", "-deksel": "", "-dadelzak": "", "tafel": "", "boek": "dicht los gaat0 gaat1 open goud leeg slaat0 slaat1 slaat2", "laars": "0 schuin om",
			"boeken": "0 val1 val2 val3 om", "laarzen": "0 wip", "lamp_1": "uit aan", "lamp_2": "uit aan", "lamp_3": "uit aan", "lamp_4": "uit aan", "ladder": "", "deur": "open dicht luik klem", "-karretje": "", "-toeter": "",
			"-leitje": "", "-sok": "in ligt vliegt", "-meeuw": "vis zit tikt", "-krab": "zit doet0", "-kikker": "zit doet0"},
		"staan": "speler maatje grotetrap leeuw_balie leeuw_boek rana_kar rana_trommel rana_deur nabil_balie nabil_deur stip_boek stip_balie stip_koektrommel stip_gordijn stip_laars stip_deur stip_raam stip_toeter stip_ladder stip_grotetrap",
		"punten": ["borden.boek", "borden.balie", "borden.trommel", "borden.gordijn", "borden.leitje", "laars.vak", "laars.letter", "laars.hoog", "zoom.boek", "zoom.balie", "zoom.gordijn", "zoom.laars", "zoom.deur", "zwaai"]},
	"markt": {
		"uitgangen": ["grotetrap"],
		"dingen": {"viskraam": "", "viskraambord": "licht", "luik": "dicht kier open", "scherm_vis": "op half uit", "pan": "0 sis0 sis1", "vuurtje": "0", "-viskist": "0", "dadelkraam": "", "dadelkraambord": "zwak0 licht",
			"doek": "ligt beweegt0 glijdt0 glijdt1 glijdt2", "-masker": "0 op0 op1 bek1 bek2 bek3", "-moenier": "0 kauwt0 kauwt1 kijkt", "kraamplankje": "", "dadels": "", "-zakdadels": "", "-pit": "0", "luik_dadel": "dicht kier open", "scherm_dadel": "op half uit",
			"kratten": "", "haanbord": "licht", "-mand": "wiebel0 wiebel1 kier krab krab1", "slingers": "rol waai0 waai3", "-meeuw": "duikt0 vis0", "huisluiken": "dicht een open", "toren": "schildpad duikt 0", "zwerm": ""},
		"staan": "speler maatje grotetrap viskraam dadelkraam kratten mand haan nabil_boot nabil_links nabil_midden nabil_rechts nabil_vis nabil_dadel rana_kraam rana_dadels stip_viskraam stip_pan stip_dadelkraam stip_haanbord stip_mand stip_grotetrap",
		"punten": ["toren.top", "borden.haan", "borden.dadelkraam", "borden.viskraam", "borden.mand", "moenier.vak", "moenier.letter", "moenier.hoog", "pan.vak", "pan.letter", "pan.hoog", "boot.wacht", "boot.lig", "valt.masker_op", "valt.masker_weg", "valt.pit", "valt.meeuw", "zoom.zee",
			"zoom.haan", "zoom.viskraam", "zoom.dadelkraam", "zoom.pan", "zoom.mand", "zwaai"]},
}

## Wat er in de laatste nacht (hoofdstukje 15) op twee oude plekken bij kwam. Verhaal 1 en 2 merken er niets van: het staat in een eigen vel, dingen3.
const NACHT := {
	"dak": {
		"uitgangen": ["werkplaats"],
		"dingen": {"toren": "licht schim0 schim1 schim2 lager 0", "-stranddeur": "0 5", "-krab": "rust loopA loopB", "-tuindeur": "", "hut": "slaapt0 slaapt1 dicht", "hutbord": "licht", "roepbord": "licht"},
		"staan": "speler maatje baba rana_hut",
		"punten": ["toren.top", "toren.raam", "raampjes", "stad.kaaf", "stad.laam", "stad.miem", "stad.sien", "boot.thuis", "boot.ver.kaaf", "boot.ver.laam", "boot.ver.miem", "boot.ver.sien", "boot.wacht", "boot.lig", "boot.vaart", "zoom.toren", "zoom.zee"],
		"los": "torenraam torenwand torenraam#binnen torenraam#gloed torenraam#schim0 torenraam#schim1 torenraam#schim2 letterlicht/kaaf#0 letterlicht/laam#0 letterlicht/miem#0 letterlicht/sien#0"},
	"werkplaats": {
		"uitgangen": ["plein", "dak"],
		"dingen": {"-bedbord": "licht", "-verfpot_1": "", "-verfpot_2": "", "-verfpot_3": "", "raam": "nacht", "fornuis": "gloeit0 gloeit1", "mand": "0"},
		"staan": "speler maatje dak bed bed_maatje baba_bed rana_mand stip_verfkast",
		"punten": ["borden.bed", "zoom.bed"],
		"los": "bedstee#dicht bedstee#licht bedstee#kier bedstee#open bed bedhout beddek bedlamp bedlamp#1 bedveer"},
}

## Hetzelfde voor de nacht: wat er mist, en wat er per ongeluk in het vel van verhaal 1 staat.
static func mist_in_de_nacht(plek: String) -> Array:
	var uit := Tuinplekken.mist(plek, NACHT[plek])
	for n: String in NACHT[plek]["los"].split(" "):
		if not Platen.heeft_ding(plek, n): uit.append("het beeld " + n)
		elif Platen._atlas("res://plekken/%s/dingen" % plek).has(n): uit.append(n + " staat in het vel van verhaal 1")
	if Platen.beeld(plek, "avond") == null: uit.append("de nacht zelf (avond.png)")
	return uit

static func is_er(plek: String) -> bool: return Tuinplekken.is_er(plek)
static func mist(plek: String) -> Array: return Tuinplekken.mist(plek, PLEKKEN[plek])
