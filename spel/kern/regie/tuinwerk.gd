# SPDX-License-Identifier: GPL-3.0-or-later
class_name Tuinwerk
extends RefCounted
## De spelstukken van verhaal 2 (docs/VERHAAL-2.md): vegen op een beslagen ruit, letters die groeien, lichtjes ruilen, een gat waar twee letters passen, en letters die in een woord
## stappen. De regie geeft het door; hoe je het aanroept staat in docs/BOUW.md. Het schrijven zelf doet het tekenvlak (ui/tekenvlak.gd), zoals bij bordwerk.gd.
##   await r.veeg("taa", {"beeld": "ruit/theeblad", "zinnen": ["begin_groene_pijl"], "romp": ["een_theeblad"], "af": ["stip_stip_twee_glazen"]})
##   var wie := await r.groei("1", "noen", "hoofd", {"giet": "tuinman"})
## Elke functie houdt meteen op als het verhaal gestopt is. Elk spelstuk staat in een eigen bestand (tuin_basis.gd zegt waarom):
##   vegen     r.veeg r.ruit_poot r.veeg_vrij      groeien   r.groei r.groei_vrij r.zet_planten, en water: r.nat_scherm r.druipt      ruilen   r.ruil_lichtjes
##   gat       r.vul_het_gat r.wissel_letter (en tuin_rand.gd)      instap   r.stap_in_het_woord      basis   wat ze samen gebruiken

const DEEL := {"veeg": "vegen", "planten": "groeien", "ruil": "ruilen", "gat": "gat", "stap": "instap"}

static func stuk(deel: String) -> GDScript: return load("res://kern/regie/tuin_%s.gd" % deel)

## Voor `vooruit()` van een hoofdstukje (docs/BOUW.md): wat er anders pas uitgerekend wordt als het kind eraan begint. Een rij met "veeg:taa", "planten:noen,baa,taa,waaw",
## "ruil:nabaat:banaat", "gat:noer:naar" en "stap:jad"; alleen wat er in dat hoofdstukje zit. Een heel bord en de toeter staan in Bordwerk.vooruit().
static func vooruit(wat: Array) -> Array[Callable]:
	var uit: Array[Callable] = []
	for q: String in wat: uit.append_array(stuk(DEEL[q.get_slice(":", 0)]).klaar(Array(q.split(":")).slice(1)))
	return uit
