# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Is alles er waar verhaal 3 op rekent? Deze proef loopt de lijst achter in docs/VERHAAL-3.md na ("Wat er nodig is om dit verhaal te bouwen"), en legt hem naast wat er echt is. Mist er
## een plaatje, een houding, een geluid of een punt, dan staat hier welk. Wat op een plek staat of hangt zegt nep/boekplekken.gd. Hoort er iets bij: zet het hier erbij, en maak het dan.

const Boekplekken := preload("res://tests/nep/boekplekken.gd")
const LICHT := "boek nee maan zon luipaard dadels vissen kaartje vraagteken dieren konijn pijlen pijl_jamien pijl_jasaar haan nabil leeuw bed lantaarn"
const TAS := "kwast briefje briefje_waaw deksel leeuwenbord"
const LOS := "koekje dadel belletje"                    ## wat over het beeld heen vliegt
const LADING := "viskist mand nacht leeg"
const STREKEN := "kaaf_los kaaf_begin kaaf_eind laam_los laam_begin laam_eind laamalif_los miem_los miem_begin miem_midden miem_eind sien_los sien_begin sien_midden noen_eind taa_eind baa_eind rondje_boven vogeltje_boven"
const HOUDINGEN := {      # wat een dier in dit verhaal kan, per plaat; praten en kijken kan iedereen
	"leeuw": "sstA waaitA waaitB schrijftA schrijftB schrijft_praatA slaaptA slaaptB slaapt_oog gaaptA gooitA duikt wijs kaartje bladertA buigt om reikt_koek geeft hapA in_trommel dadelA blijA tiktA",
	"leeuw@ogen": "rust knipper hoog laag kijk smal dicht", "leeuw@deur": "rust sst sst_praatA wenkA donker",
	"haan": "openA openB kraaitA kraaitB schrikA borstA slaaptA vliegA wijs bord kijk",
	"baba": "dutA dutB dut_praatA dut_oog dut_oog_praatA", "baba@plank": "rust loopA praatA wijs",
	"rana": "springt sjokA sjokB slaaptA slaaptB gaapt koekjesA koekjesB koekjes_praatA kruimels kruimels_praatA", "rana@vol": "rust hapA praatA", "rana@zak": "rust loopA",
	"nabil@kist": "rust sipA sjouwA sjouwB sjokA snuftA snuftB praatA", "nabil@kaartje": "rust praatA loopA blijA", "nabil": "leest",
	"konijn": "slaaptA slaaptB", "stip": "slaaptA slaaptB hupA"}
const STUKJES := "haan/deur_links haan/deur_links_praat haan/draai haan/draai_praat haan/draai_duizelig haan/jamien haan/jamien_praat haan/jamien_slaap haan/jasaar haan/jasaar_praat haan/jasaar_slaap"
const PORTRETTEN := {"leeuw": "neutraal blij sst slaap", "leeuw@ogen": "neutraal", "haan": "neutraal kraait duizelig slaap schrik", "rana@vol": "neutraal blij", "nabil@kaartje": "neutraal blij", "baba": "slaap"}
const GELUID := "letter_kaaf letter_laam letter_miem letter_sien luikje_open luikje_dicht elastiek boeken_vallen boeken_om boek_open boekdeur_open bladzijde pen_krast nies snurk_reus snurk_reus_ver sst boekje_open boekje_dicht toeter_pfff sok_erin sok_eruit trommel_rammel deksel_op deksel_dicht gordijn_dicht gordijn_open bord_draait lamp_aan haan_kraait luiken_open luiken_dicht marktluik_open marktluik_dicht zonnescherm grom pit_rolt pan_sist wijzer_piept wijzer_stil lantaarn_tree lantaarn bootje_vaart bootje_aan bootje_neuriet bootje_sist beddeurtje_open beddeurtje_dicht kwast_streek vleugels meeuw klik kikker snurk krak plof gaap"
const SFEER := "trap leeszaal markt markt_open nacht binnen"


func test_de_plekken() -> void:
	for plek: String in Boekplekken.PLEKKEN: gelijk(Boekplekken.mist(plek), [], "dit mist er op " + plek)

func test_de_laatste_nacht() -> void:
	for plek: String in Boekplekken.NACHT: gelijk(Boekplekken.mist_in_de_nacht(plek), [], "dit mist er in de laatste nacht, op " + plek)

func test_beeld_en_geluid() -> void:
	for n in LICHT.split(" "): waar(Platen.heeft("licht", n), "het plaatje van licht " + n)
	for n in TAS.split(" "): waar(Platen.heeft("spul", "tas/" + n), "%s, voor in de tas" % n)
	for n in LOS.split(" "): waar(Platen.heeft("spul", n), n)
	for n in LADING.split(" "): waar(Platen.heeft("bootjes", "boot/%s#0" % n), "een bootje met lading " + n)
	for n in STREKEN.split(" "): waar(Schrijver.bron().has(n), "de streken van " + n)
	for id: String in HOUDINGEN: for h: String in HOUDINGEN[id].split(" "): for kant: String in ["0", "3"]: waar(Platen.heeft("dieren", "%s/%s/%s" % [id, h, kant]) or Platen.heeft("dieren", "%s/%s/%s" % [id, h.trim_suffix("A"), kant]), "%s: houding %s, kant %s" % [id, h, kant])
	for n in STUKJES.split(" "): waar(Platen.heeft("figuren", n + "#0"), n)
	for id: String in PORTRETTEN: for g: String in PORTRETTEN[id].split(" "): waar(Platen.heeft("portretten", "%s/%s/0" % [id, g]), "%s kijkt %s" % [id, g])
	for n in GELUID.split(" "): waar(["", "_1"].any(func(q: String) -> bool: return FileAccess.file_exists("res://geluid/%s%s.ogg" % [n, q])), "het geluid " + n)
	for n in SFEER.split(" "): waar(FileAccess.file_exists("res://geluid/sfeer/%s.ogg" % n), "de laag " + n)
