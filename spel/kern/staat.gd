# SPDX-License-Identifier: GPL-3.0-or-later
extends Node
## Wat het spel onthoudt, in user://baab.json. Alles blijft op dit toestel.
## Spelen er meer kinderen op een toestel, dan heeft elk zijn eigen profiel met een eigen bestand: profiel 1 in baab.json, zoals altijd, en profiel 2 tot en met 6 in baab-2.json tot en met baab-6.json.
##   Staat.spelers()   Staat.wissel(2)   Staat.speler_erbij()   Staat.speler_weg(2)        wie er spelen, een ander kind is aan de beurt, een kind erbij, en een kind eraf (profiel 1 blijft altijd)
##   Staat.naam_van(2)   Staat.dier_van(2)   Staat.noem(2, "Sara", "leeuw")                 hoe een profiel heet en welk dier erbij hoort. Alleen om het te herkennen: het spel doet er niets mee
##   Staat.als_bestand()   Staat.uit_bestand(tekst)         het spel van dit kind als tekst voor een bestand, en terug: {} als het geen spel van Baab is
##   Staat.pak("pet")   Staat.heeft("pet")                  de tas
##   Staat.schreef("baa", "gleuf")   Staat.trede("baa")     hoe goed het kind een letter of teken kent: 0 nieuw, 1 met pijlen geschreven, 2 uit het hoofd
##   Staat.thuis("baa")   Staat.is_thuis("baa")             letters die thuis zijn: een speldje op de tas
##   Staat.stel_in("ondertitel", "regel")                   instellingen, voor "Voor grote mensen"
##   Staat.tel("roep_meteen")                               tellen voor de maker, alleen op dit toestel
##   Staat.begin_van(3)                                     hoofdstukje 3 van voren af aan: de letters thuis en de tas zoals ze daar beginnen
##   Staat.leg_vast({...})   Staat.kies(3)                  waar het kind is midden in een hoofdstukje (kern/regie/reis.gd), en dat weer tevoorschijn halen
##   Staat.tekens()   Staat.verhaal(7)                      welke klinkertekens het kind nu kent: ["streepje", "krul"]; en in welk verhaal een hoofdstukje zit: 2
##   Staat.jij()   Staat.kies_jij("anti")                  zegt het spel anta of anti tegen dit kind? Dat koos het zelf (kern/regie/jij.gd), of een ouder. Alleen het woord wordt onthouden
##   Staat.las_woord("baab")   Staat.woorden()              elk woord dat het kind ooit las, in de volgorde waarin het dat deed: de bladzijden van het grote boek
##   Staat.hand_gegeven(3)   Staat.geef_hand(3)             gaven de letters elkaar in dit hoofdstukje al een hand (kern/regie/handen.gd)
signal veranderd()
signal instelling_veranderd(naam: String, waarde: Variant)

const BESTAND := "user://baab.json"           ## van speler 1. Dit is het bestand van altijd: een spel van voor er meer spelers konden zijn is vanzelf speler 1
const SPELERS := "spelers.json"               ## naast baab.json: wie er nu speelt, en hoe de profielen heten: {"nu": 2, "wie": {"2": {"naam": "Sara", "dier": "leeuw"}}}. Is er een profiel zonder naam en dier, dan is dit bestand er niet
const MEESTE := 6                             ## zoveel profielen op een toestel
const DIEREN: Array[String] = ["kat", "olifant", "leeuw", "haan", "beer", "wasbeer", "gans", "schildpad"]      ## de dieren waaruit een profiel kiest (ui/spelerplaatje.gd tekent ze)
const NAAM_LANG := 14                         ## zoveel tekens heeft een naam hoogstens
const SOORT := "baab-spel"                    ## dit staat in een bestand dat een groot mens bewaarde
const TE_GROOT := 4000000                     ## een bestand met meer tekens dan dit is geen spel van Baab
const VERSIE := 1
const LEEG := {"versie": VERSIE, "hoofdstuk": 1, "klaar": [], "tas": [], "thuis": [], "geschreven": {}, "gelezen": {}, "woorden": [], "instellingen": {}, "geteld": {}, "vlaggen": {}, "gebleven": {}, "bewaard": {}, "jij": "", "laatst": 0}

## Wat er aan het begin van elk hoofdstukje al is (docs/VERHAAL.md; 6 tot en met 10 zijn hoofdstukje 1 tot en met 5 van docs/VERHAAL-2.md, en 11 tot en met 15 die van
## docs/VERHAAL-3.md). `over` = wat er nog in de tas mag
## zitten van eerder: de pet als het kind hem vond, bananen die niemand opat. `tekens` = de klinkertekens die het kind dan al kent. `leeg` = wat het hier opnieuw maakt.
const ALLE_LETTERS: Array[String] = ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien", "sjien", "thaa", "zaaj", "haa", "chaa", "djiem", "dhaal", "faa", "haa_dik", "qaaf", "ajn", "ghajn", "saad", "taa_dik", "dhaa_dik", "daad"]
const BEGIN := {
	1: {"thuis": [], "tas": [], "over": [], "tekens": []},
	2: {"thuis": ["baa", "alif"], "tas": ["verf", "thee"], "over": ["pet"], "tekens": []},
	3: {"thuis": ["baa", "alif", "noen"], "tas": ["thee", "kwast"], "over": ["bananen"], "tekens": []},
	4: {"thuis": ["baa", "alif", "noen", "raa"], "tas": ["kwast"], "over": ["bananen"], "tekens": ["streepje"]},
	5: {"thuis": ["baa", "alif", "noen", "raa"], "tas": ["kwast"], "over": ["bananen"], "tekens": ["streepje"]},
	6: {"thuis": ["baa", "alif", "noen", "raa"], "tas": ["kwast", "briefje"], "over": [], "tekens": ["streepje"]},
	7: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw"], "tas": ["kwast", "briefje", "koffer"], "over": [], "tekens": ["streepje", "krul"], "leeg": ["planten"]},
	8: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw"], "tas": ["kwast", "briefje", "koffer"], "over": [], "tekens": ["streepje", "krul"]},
	9: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw", "daal"], "tas": ["kwast", "briefje"], "over": [], "tekens": ["streepje", "krul"]},
	10: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa"], "tas": ["kwast", "briefje"], "over": [], "tekens": ["streepje", "krul", "istreepje"]},
	11: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa"], "tas": ["kwast", "briefje"], "over": [], "tekens": ["streepje", "krul", "istreepje"]},
	12: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf"], "tas": ["boekje", "kwast", "briefje"], "over": [], "tekens": ["streepje", "krul", "istreepje"]},
	13: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam"], "tas": ["boekje", "kwast", "briefje", "deksel"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje"]},
	14: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien"], "tas": ["boekje", "kwast", "briefje"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje"]},
	15: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien"], "tas": ["boekje", "kwast", "briefje", "leeuwenbord"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje"]},
	16: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien"], "tas": ["boekje", "kwast", "briefje"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje"]},
	17: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien", "sjien"], "tas": ["boekje", "kwast", "briefje"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje"]},
	18: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien", "sjien", "thaa"], "tas": ["boekje", "kwast", "briefje", "ijsbakje"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje"]},
	19: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien", "sjien", "thaa", "zaaj"], "tas": ["boekje", "kwast", "briefje"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel"]},
	20: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien", "sjien", "thaa", "zaaj", "haa"], "tas": ["boekje", "kwast", "briefje"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel"]},
	21: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien", "sjien", "thaa", "zaaj", "haa"], "tas": ["boekje", "kwast", "briefje"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel"]},
	22: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien", "sjien", "thaa", "zaaj", "haa", "chaa"], "tas": ["boekje", "kwast", "briefje", "broodmand"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel"]},
	23: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien", "sjien", "thaa", "zaaj", "haa", "chaa", "djiem"], "tas": ["boekje", "kwast", "briefje"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel"]},
	24: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien", "sjien", "thaa", "zaaj", "haa", "chaa", "djiem", "dhaal"], "tas": ["boekje", "kwast", "briefje", "goudverf"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel"]},
	25: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien", "sjien", "thaa", "zaaj", "haa", "chaa", "djiem", "dhaal", "faa"], "tas": ["boekje", "kwast", "briefje", "goudverf"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta"]},
	26: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien", "sjien", "thaa", "zaaj", "haa", "chaa", "djiem", "dhaal", "faa"], "tas": ["boekje", "kwast", "briefje"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta"]},
	27: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien", "sjien", "thaa", "zaaj", "haa", "chaa", "djiem", "dhaal", "faa", "haa_dik"], "tas": ["boekje", "kwast", "briefje", "honingpot"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta"]},
	28: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien", "sjien", "thaa", "zaaj", "haa", "chaa", "djiem", "dhaal", "faa", "haa_dik", "qaaf"], "tas": ["boekje", "kwast", "briefje"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes"]},
	29: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien", "sjien", "thaa", "zaaj", "haa", "chaa", "djiem", "dhaal", "faa", "haa_dik", "qaaf", "ajn"], "tas": ["boekje", "kwast", "briefje"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes"]},
	30: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien", "sjien", "thaa", "zaaj", "haa", "chaa", "djiem", "dhaal", "faa", "haa_dik", "qaaf", "ajn", "ghajn"], "tas": ["boekje", "kwast", "briefje"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza"]},
	31: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien", "sjien", "thaa", "zaaj", "haa", "chaa", "djiem", "dhaal", "faa", "haa_dik", "qaaf", "ajn", "ghajn"], "tas": ["boekje", "kwast", "briefje"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza"]},
	32: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien", "sjien", "thaa", "zaaj", "haa", "chaa", "djiem", "dhaal", "faa", "haa_dik", "qaaf", "ajn", "ghajn", "saad"], "tas": ["boekje", "kwast", "briefje", "lampje"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza"]},
	33: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien", "sjien", "thaa", "zaaj", "haa", "chaa", "djiem", "dhaal", "faa", "haa_dik", "qaaf", "ajn", "ghajn", "saad", "taa_dik"], "tas": ["boekje", "kwast", "briefje", "lampje"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza"]},
	34: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien", "sjien", "thaa", "zaaj", "haa", "chaa", "djiem", "dhaal", "faa", "haa_dik", "qaaf", "ajn", "ghajn", "saad", "taa_dik", "dhaa_dik"], "tas": ["boekje", "kwast", "briefje", "lampje"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal"]},
	35: {"thuis": ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien", "sjien", "thaa", "zaaj", "haa", "chaa", "djiem", "dhaal", "faa", "haa_dik", "qaaf", "ajn", "ghajn", "saad", "taa_dik", "dhaa_dik", "daad"], "tas": ["boekje", "kwast", "briefje", "lampje"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal"]},
	# De tweede deur (docs/REEKS.md): wie daar begint kent alle letters en alle tekens van Baab, ook als hij Baab niet uitspeelde.
	36: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal"]},
	37: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	38: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	39: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	40: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	# Hoofdstukje 41 tot en met 50 (verhaal 9 en 10) zijn er nog niet; 51 tot en met 55 is verhaal 11, achter de derde deur
	41: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	42: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	43: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	44: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	45: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	46: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	47: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	48: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	49: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	50: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	51: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	52: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	53: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	54: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	55: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	# Hoofdstukje 56 tot en met 65 (verhaal 12 en 13) zijn er nog niet; 66 tot en met 70 is verhaal 14, achter de vierde deur
	56: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	57: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	58: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	59: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	60: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	61: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	62: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	63: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	64: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	65: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	66: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	67: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	68: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	69: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	70: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	# Hoofdstukje 71 tot en met 80 (verhaal 15 en 16) zijn er nog niet; 81 tot en met 85 is verhaal 17, achter de vijfde deur
	71: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	72: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	73: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	74: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	75: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	76: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	77: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	78: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	79: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	80: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	81: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	82: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	83: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	84: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	85: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	# Hoofdstukje 86 tot en met 95 (verhaal 18 en 19) zijn er nog niet; 96 tot en met 100 is verhaal 20, achter de zesde deur
	86: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	87: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	88: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	89: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	90: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	91: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	92: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	93: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	94: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	95: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	96: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	97: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	98: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	99: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
	100: {"thuis": ALLE_LETTERS, "tas": ["boekje", "kwast"], "over": [], "tekens": ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]},
}
## Welk woord het kind in welk hoofdstukje voor het eerst zelf leest (`r.lees`), in die volgorde. Zo staat ook in het grote boek wat het las toen het spel nog geen woorden onthield.
const LEEST := {1: ["baab"], 3: ["naar"], 4: ["ranaa", "baabaa"], 5: ["naab"],
	6: ["toet"], 7: ["banaat", "nabaat"], 8: ["daar", "noeraa"], 9: ["jad", "jaaraa", "baried", "wajaaraa"], 10: ["noer"],
	11: ["kitaab"], 12: ["laa", "lajl"], 13: ["jawm", "tamr", "samak"], 14: ["ism", "man", "diek", "man_anta", "nabiel", "anaa_arnab", "asad"], 15: ["jamien", "arnab"],
	16: ["sjaaj", "sjams"], 17: ["boem", "thoem", "nawm"], 18: ["kathier", "kabier", "doebb", "mawz"], 19: ["thiejaab", "anaa_hoenaa", "man_hoewa", "hoewa", "hieja", "hoewa_hirr"], 20: ["doekkaan", "hoenaa"],
	21: ["choebz", "chajr"], 22: ["djisr", "djabal", "djaras"], 23: ["dhahaba", "dhahab", "haadhaa_dhahab", "maadhaa"], 24: ["fie", "fiel", "chajra"], 25: ["manaara", "hadieja"],
	26: ["bahr", "nachl", "nahl", "nahnoe_hoenaa"], 27: ["sjoekran", "laqlaq", "qaarib", "qalb"], 28: ["habl", "fataha", "ajn_oog", "ma_a"], 29: ["ghajm", "ghanam", "samaa", "oessj"], 30: ["maa_hamza", "djaa_a", "marhaban"],
	31: ["boerdj", "sajf"], 32: ["matar", "qitt"], 33: ["naddhaara", "alaa", "halwaa"], 34: ["chatt", "ilaa", "noeqta"], 35: ["daw", "toesbihoena", "alaa_chajr"],
	36: ["baaboen", "kitaaboen", "bajtoen"], 37: ["al_baaboe", "al_kitaaboe", "al_bajtoe", "qamaroen", "al_qamaroe"], 38: ["sjamsoen", "asj_sjamsoe", "an_noeroe", "al_lajloe"],
	39: ["haadhaa_baaboen", "haadhaa_kitaaboen", "wal_qamaroe", "asj_sjamsoe_wal_qamaroe", "jawmoen", "al_jawmoe"], 40: ["al_baaboe_kabieroen", "al_baaboe_saghieroen", "al_bajtoe_kabieroen"],
	51: ["ajna_ranaa", "fie_l_bajti", "fie_s_soendoeqi"], 52: ["alaa_s_sarieri", "tahta_s_sarieri"], 53: ["chalfa_l_baabi", "amaama_l_baabi"], 54: ["hoenaaka", "alaa_l_bajti", "fawqa_l_bajti"], 55: ["chalfa_l_baabi"],
	66: ["fataha", "fataha_l_baaba"], 67: ["fataha_s_soendoeqa", "fatahat"], 68: ["dachala", "dachala_l_bajta", "charadjat"], 69: ["achadha_l_choebza", "akalat"], 70: ["man_fataha", "charadja", "fatahat"],
	81: ["kataba", "kaatib"], 82: ["maktoeb"], 83: ["maktab"], 84: ["la_iba", "laa_ib", "mal_ab"], 85: ["maftoeh"],
	96: ["man_fataha_l_baab"], 97: ["dachalat_ranaa_l_bajt", "thoemma_charadjat"], 98: ["dachala_nabiel", "thoemma_charadj"], 99: ["achadha_baabaa_s_samak", "thoemma_akala_s_samak"], 100: ["fataha_baabaa_l_baab"]}
## De deuren (docs/REEKS.md): elk een eigen spel, met het eerste en het laatste hoofdstukje. De eerste is Baab zelf.
const DEUREN := [[1, 35], [36, 50], [51, 65], [66, 80], [81, 95], [96, 110]]
const PER_VERHAAL := 5            ## zoveel hoofdstukjes heeft een verhaal
const TEKENS: Array[String] = ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "marboeta", "anstreepjes", "hamza", "jaa_kaal", "oenkrullen"]      ## a, oe, i; een letter die alleen zichzelf zegt; wat er op Alif zit als hij vooraan staat; een letter die je twee keer zegt; en de opgerolde Taa: die schrijf je als een letter, maar hij zegt niets en is geen van de 28, dus hij staat niet bij `thuis`. Sinds verhaal 6 ook de twee an-streepjes, en het vogeltje alleen: een vorm op de regel, die hikt en geen naam heeft. En sinds verhaal 7 Jaa zonder lichtjes (jaa_kaal): die schrijf je als een letter, hij zegt aa, en hij is geen van de 28

var plek := ""                    ## waar je nu bent (de wereld zet dit)
var nu := 0                       ## het hoofdstukje dat nu speelt, of het laatst speelde
var speler := 1                   ## wie er nu speelt: 1 tot en met MEESTE
var deur := 1                     ## achter welke deur het kind nu speelt: 1 tot en met DEUREN.size(). Staat per profiel bij de instellingen ("deur")
var _wie := {}                    ## per profiel wat iemand invulde: {"2": {"naam": "Sara", "dier": "leeuw"}}
var map := "user://"              ## waar de bestanden staan. Een proef zet hier een eigen map neer
var gegevens := LEEG.duplicate(true)
var bewaart := true               ## een proef zet dit uit
var tas: Array:
	get: return gegevens["tas"]
var _vuil := false

func _ready() -> void:
	_lees_speler()
	laad()
	Brug.bericht.connect(func(soort: String, _g: Dictionary) -> void: if soort == "bewaar": bewaar())      # de opslag van de browser viel weg, en is er weer (web/opslag.js)
	get_tree().auto_accept_quit = true

func laad() -> void:
	_hoe_lang_weg(0)                                         # is er geen bestand, dan was niemand weg
	var b := bestand_van(speler)
	if not FileAccess.file_exists(b): return
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(b)) != OK or not json.data is Dictionary:
		push_warning("Staat: %s is onleesbaar; het spel begint opnieuw" % b)
		return
	neem(json.data)

# ------------------------------------------------------------------ meer spelers op een toestel

## Het bestand van een speler. Dat van speler 1 heet zoals het altijd heette.
func bestand_van(nr: int) -> String: return map + (BESTAND.get_file() if nr <= 1 else "baab-%d.json" % nr)

## Wie er op dit toestel spelen, op volgorde. Speler 1 is er altijd, ook als er nog niets bewaard is.
func spelers() -> Array:
	var wie := [1]
	for nr in range(2, MEESTE + 1): if FileAccess.file_exists(bestand_van(nr)): wie.append(nr)
	return wie

func _lees_speler() -> void:
	speler = 1
	_wie = {}
	if not FileAccess.file_exists(map + SPELERS): return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(map + SPELERS))
	if not d is Dictionary: return
	var nr := int(d.get("nu", 1)) if (d.get("nu", 1) is float or d.get("nu", 1) is int) else 1
	if nr > 1 and nr <= MEESTE and FileAccess.file_exists(bestand_van(nr)): speler = nr
	if d.get("wie") is Dictionary: for k: Variant in d["wie"]:
		var w: Variant = d["wie"][k]
		if str(k).is_valid_int() and w is Dictionary: _wie[str(int(str(k)))] = {"naam": _nette_naam(str(w.get("naam", ""))), "dier": str(w.get("dier", "")) if str(w.get("dier", "")) in DIEREN else ""}

func _schrijf_speler() -> void:
	if not bewaart: return
	for k: String in _wie.keys(): if not int(k) in spelers() or (_wie[k]["naam"] == "" and _wie[k]["dier"] == ""): _wie.erase(k)
	if speler == 1 and spelers().size() == 1 and _wie.is_empty():      # een profiel, en niemand vulde iets in: dan is dit bestand er niet, net als vroeger
		if FileAccess.file_exists(map + SPELERS): DirAccess.remove_absolute(ProjectSettings.globalize_path(map + SPELERS))
		return
	var f := FileAccess.open(map + SPELERS, FileAccess.WRITE)
	if f == null: return
	f.store_string(JSON.stringify({"nu": speler, "wie": _wie}))
	f.close()

## Hoe een profiel heet. Vulde niemand iets in, dan "Profiel 1": zo heet ook het spel dat er al was voor er profielen waren.
func eigen_naam_van(nr: int) -> String: return str(_wie.get(str(nr), {}).get("naam", ""))      # "" = niemand vulde iets in
func naam_van(nr: int) -> String:
	var n := eigen_naam_van(nr)
	return n if n != "" else "Profiel %d" % nr

## Het dier van een profiel: wat iemand koos, en anders het dier dat bij zijn nummer hoort.
func dier_van(nr: int) -> String:
	var d: String = _wie.get(str(nr), {}).get("dier", "")
	return d if d in DIEREN else DIEREN[(maxi(nr, 1) - 1) % DIEREN.size()]

## Een profiel krijgt een naam en een dier. "" = laat zoals het is. Een lege naam (alleen spaties) haalt de naam weg: dan heet het weer "Profiel 2".
func noem(nr: int, naam: Variant = null, dier := "") -> void:
	if not nr in spelers(): return
	var w: Dictionary = _wie.get(str(nr), {"naam": "", "dier": ""})
	if naam != null: w["naam"] = _nette_naam(str(naam))
	if dier in DIEREN: w["dier"] = dier
	_wie[str(nr)] = w
	_schrijf_speler()
	veranderd.emit()

## Een naam zoals iemand hem intikte: zonder rare tekens, niet te lang. De letters waar het spel geen teken voor heeft worden de gewone letter die erop lijkt.
static func _nette_naam(ruw: String) -> String:
	var lijkt := {"ğ": "g", "Ğ": "G", "ş": "s", "Ş": "S", "ı": "i", "İ": "I", "ø": "o", "Ø": "O", "ł": "l", "Ł": "L", "ß": "ss"}
	var uit := ""
	for t: String in ruw.strip_edges():
		if t.unicode_at(0) < 32 or t in "<>{}[]": continue
		uit += str(lijkt.get(t, t))
	return uit.strip_edges().left(NAAM_LANG).strip_edges()

## Een ander kind is aan de beurt. Wat het vorige deed is dan eerst bewaard. Doe dit alleen als er geen verhaal speelt (op het beginscherm, of bij "Voor grote mensen").
func wissel(nr: int) -> bool:
	if nr == speler or not nr in spelers(): return false
	bewaar()
	_word(nr)
	laad()
	_schrijf_speler()
	_vuil = false
	veranderd.emit()
	return true

func _word(nr: int) -> void:
	speler = nr
	gegevens = LEEG.duplicate(true)
	deur = 1
	nu = 0
	plek = ""

## Een kind erbij, dat meteen aan de beurt is: het begint vooraan, met de instellingen van nu. Met `van` (uit `uit_bestand`) begint het waar dat bestand was.
## Geeft zijn nummer, of 0 als er geen plaats meer is. Het spel van de anderen blijft zoals het is.
func speler_erbij(van := {}, naam := "", dier := "") -> int:
	var vrij := range(2, MEESTE + 1).filter(func(n: int) -> bool: return not FileAccess.file_exists(bestand_van(n)))
	if vrij.is_empty() or not bewaart: return 0             # zonder bewaren (een proef) is er geen bestand, en dus geen speler erbij
	bewaar()
	var was: Dictionary = gegevens["instellingen"].duplicate(true)
	_word(int(vrij[0]))
	if van.is_empty(): gegevens["instellingen"] = was
	else: neem(van.duplicate(true))
	bewaar()
	_wie.erase(str(speler))
	if _nette_naam(naam) != "" or dier in DIEREN: _wie[str(speler)] = {"naam": _nette_naam(naam), "dier": dier if dier in DIEREN else ""}
	_schrijf_speler()
	veranderd.emit()
	return speler

## Een kind eraf: zijn bestand is weg. Speler 1 kan niet weg (die begint opnieuw, met `begin_opnieuw`). Was dit kind aan de beurt, dan is speler 1 het nu.
func speler_weg(nr: int) -> bool:
	if nr <= 1 or not nr in spelers(): return false
	if nr == speler:
		_word(1)
		laad()
		_vuil = false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(bestand_van(nr)))
	_wie.erase(str(nr))
	_schrijf_speler()
	veranderd.emit()
	return true

## Het spel van dit kind als tekst, voor een bestand dat een groot mens op het toestel bewaart. Er staat in waar het kind was en wat het zelf schreef; het gaat nergens heen.
func als_bestand() -> String:
	gegevens["laatst"] = int(Time.get_unix_time_from_system())
	var w: Dictionary = _wie.get(str(speler), {})
	return JSON.stringify({"soort": SOORT, "versie": VERSIE, "naam": w.get("naam", ""), "dier": w.get("dier", ""), "spel": gegevens})

## De naam en het dier die in zo'n bestand staan: {"naam": "Sara", "dier": "leeuw"}, of leeg als ze er niet in staan.
func wie_uit_bestand(tekst: String) -> Dictionary:
	if tekst.length() > TE_GROOT: return {"naam": "", "dier": ""}
	var d: Variant = JSON.parse_string(tekst)
	if not d is Dictionary or not d.get("naam", "") is String or not d.get("dier", "") is String: return {"naam": "", "dier": ""}
	return {"naam": _nette_naam(d.get("naam", "")), "dier": d.get("dier", "") if d.get("dier", "") in DIEREN else ""}

## De tekst van zo'n bestand weer als spel: {} als het geen spel van Baab is. Het bestand baab.json zelf, zoals het op een toestel staat, mag ook.
func uit_bestand(tekst: String) -> Dictionary:
	if tekst.length() > TE_GROOT: return {}
	var json := JSON.new()
	if json.parse(tekst) != OK or not json.data is Dictionary: return {}
	var d: Dictionary = json.data
	if d.get("soort", "") is String and d.get("soort", "") == SOORT and d.get("spel") is Dictionary: d = d["spel"]
	if not (d.get("hoofdstuk") is float or d.get("hoofdstuk") is int) or not d.get("klaar") is Array: return {}
	return d

## Zoals het in een bestand stond, of zoals een proefspeler het eerder bewaarde (gereedschap/spel/speel.mjs --vanaf). Wat er vreemd uitziet is er niet.
func neem(al: Dictionary) -> void:
	for k: String in HOORT: if al.has(k) and not _past(al[k], HOORT[k]):
		push_warning("Staat: '%s' in %s ziet er vreemd uit; dat stuk begint opnieuw" % [k, bestand_van(speler)])
		al.erase(k)
	gegevens = LEEG.duplicate(true).merged(al, true)
	_hoe_lang_weg(int(al.get("laatst", 0)))
	gegevens["hoofdstuk"] = int(gegevens["hoofdstuk"])
	var klaar := {}                                      # uit een bestand komt 1 terug als 1.0, en dan is `1 in klaar` niet waar
	for nr: Variant in gegevens["klaar"]: klaar[int(nr)] = true
	gegevens["klaar"] = klaar.keys()
	gegevens["woorden"] = gegevens["woorden"].filter(func(q: Array) -> bool: return q.size() > 1)
	if not gegevens["jij"] in ["", "anta", "anti"]: gegevens["jij"] = ""
	if gegevens.has("handen"): gegevens["handen"] = gegevens["handen"].map(func(nr: Variant) -> int: return int(nr))
	var g: Dictionary = gegevens["gebleven"]             # de eerste uitgaven schreven bij hoofdstukje 1 niet op wat er in de tas zat en wie er thuis was: dat was toen wat er nu staat
	if not g.is_empty(): for soort: String in ["tas", "thuis"]: if not g.has(soort): g[soort] = gegevens[soort].duplicate()
	deur = clampi(int(gegevens["instellingen"].get("deur", 1)), 1, DEUREN.size())

## Zo hoort het bestand eruit te zien, als voorbeeld. Een half bestand, of een van een andere uitgave: wat niet past is er dan niet, en de rest blijft. Anders loopt het spel er
## straks op vast, midden in het verhaal.
const MIDDENIN := {"hoofdstuk": 1.0, "tot": "", "s": 1.0, "af": [""], "plek": "", "tas": [""], "thuis": [""], "dieren": {"": {}}, "beelden": {"": ["", true]}, "dicht": {"": [""]}, "boten": {"": {"nr": 1.0, "lading": ""}}}
const HOORT := {"versie": 1.0, "hoofdstuk": 1.0, "klaar": [1.0], "tas": [""], "thuis": [""], "geschreven": {"": {"": 1.0}}, "gelezen": {"": 1.0}, "woorden": [["", 1.0]], "instellingen": {"ondertitel": "", "achtergrond": true, "deur": 1.0},
	"geteld": {"": 1.0}, "vlaggen": {"": true}, "gebleven": MIDDENIN, "bewaard": {"": MIDDENIN}, "jij": "", "laatst": 1.0, "wakker": {"": {"": 1.0}}, "eigen_borden": {"": {}}, "eigen_naam": {"kleur": "", "lijnen": [""]},
	"planten": {"": {"wie": "", "lijnen": [""]}}, "handschrift": {"": [""]}, "handen": [1.0]}

## Lijkt dit op het voorbeeld? In een rij zegt het laatste hoe de rest eruitziet, en in een doos zonder namen ("") het enige. In een doos met namen moet kloppen wat er is.
static func _past(wat: Variant, voorbeeld: Variant) -> bool:
	if wat is Array and voorbeeld is Array:
		return (wat.size() >= voorbeeld.size() - 1) and range(wat.size()).all(func(i: int) -> bool: return _past(wat[i], voorbeeld[mini(i, voorbeeld.size() - 1)]))
	if wat is Dictionary and voorbeeld is Dictionary:
		if voorbeeld.has(""): return wat.values().all(func(w: Variant) -> bool: return _past(w, voorbeeld[""]))
		return voorbeeld.keys().all(func(k: String) -> bool: return not wat.has(k) or _past(wat[k], voorbeeld[k]))
	return typeof(wat) == typeof(voorbeeld) or wat is int and voorbeeld is float

## Bewaren gaat vanzelf, hoogstens een keer per beeld.
func _merk() -> void:
	_vuil = true
	veranderd.emit()

func _process(_delta: float) -> void:
	if _vuil: bewaar()

func bewaar() -> void:
	_vuil = false
	if not bewaart: return
	gegevens["laatst"] = int(Time.get_unix_time_from_system())
	var f := FileAccess.open(bestand_van(speler), FileAccess.WRITE)
	if f == null:
		push_warning("Staat: bewaren lukt niet (%s)" % error_string(FileAccess.get_open_error()))
		return
	f.store_string(JSON.stringify(gegevens))
	f.close()

## In welke hoofdstukjes het kind de letters al een hand liet geven. Een spel van voor die er waren weet dat niet: dan telt alles wat uit is.
func _handen() -> Array: return gegevens["handen"] if gegevens.has("handen") else gegevens["klaar"].duplicate()
func hand_gegeven(nr: int) -> bool: return nr in _handen()
func geef_hand(nr: int) -> void:
	if gegevens.has("handen") and nr in gegevens["handen"]: return
	var al := _handen()
	if not nr in al: al.append(nr)
	gegevens["handen"] = al
	_merk()

## Het verhaal begint opnieuw; de instellingen blijven.
func begin_opnieuw() -> void:
	var was: Dictionary = gegevens["instellingen"]
	gegevens = LEEG.duplicate(true)
	gegevens["instellingen"] = was
	_hoe_lang_weg(0)
	_merk()

# ------------------------------------------------------------------ tas, vlaggen, instellingen

func pak(ding: String) -> void:
	if ding in gegevens["tas"]: return
	gegevens["tas"].append(ding)
	_merk()

## Iets in de tas wordt iets anders, op dezelfde plek: de lege ketel een volle.
func ruil(was: String, wordt: String) -> void:
	var i: int = gegevens["tas"].find(was)
	if i < 0: return pak(wordt)
	if wordt in gegevens["tas"]: gegevens["tas"].remove_at(i)
	else: gegevens["tas"][i] = wordt
	_merk()

func heeft(ding: String) -> bool: return ding in gegevens["tas"] or bool(gegevens["vlaggen"].get(ding, false))

func geef(ding: String) -> void:
	gegevens["tas"].erase(ding)
	_merk()

func vlag(naam: String, ja := true) -> void:
	gegevens["vlaggen"][naam] = ja
	_merk()

func instelling(naam: String, anders: Variant = null) -> Variant: return gegevens["instellingen"].get(naam, anders)

func stel_in(naam: String, waarde: Variant) -> void:
	gegevens["instellingen"][naam] = waarde
	_merk()
	instelling_veranderd.emit(naam, waarde)

## Zo zeg je *jij* tegen dit kind: "anta" tegen een jongen, en ook als niemand het weet; "anti" tegen een meisje. In `gegevens` is het "" zolang het nog niet gevraagd is. Daarna wordt het
## niet nog eens gevraagd, ook niet als het kind niets koos. Begint alles opnieuw, dan speelt er misschien een ander kind, en is het weer "".
func jij() -> String: return "anti" if gegevens["jij"] == "anti" else "anta"

func kies_jij(woord: String) -> void:
	if not woord in ["anta", "anti"]: return
	gegevens["jij"] = woord
	_merk()

func tel(naam: String, erbij := 1.0) -> void:
	gegevens["geteld"][naam] = float(gegevens["geteld"].get(naam, 0.0)) + erbij
	_merk()

# ------------------------------------------------------------------ midden in een hoofdstukje

## Hoofdstukje `nr` begint van voren af aan: ook voor wie het nog eens speelt, of er een oversloeg. Wat het kind kan schrijven blijft onthouden.
func begin_van(nr: int) -> void:
	nu = nr
	var b: Dictionary = BEGIN[clampi(nr, 1, BEGIN.size())]
	var over: Array = gegevens["tas"].filter(func(d: String) -> bool: return d in b["over"])
	gegevens["thuis"] = b["thuis"].duplicate()
	gegevens["tas"] = b["tas"] + over
	for wat: String in b.get("leeg", []): gegevens.erase(wat)
	_al_gelezen(nr)
	if hand_gegeven(nr):                                 # speelt het kind het nog eens, dan mag het de hand weer geven: misschien is het nu een ander kind
		gegevens["handen"] = _handen()
		gegevens["handen"].erase(nr)
	if int(gegevens["gebleven"].get("hoofdstuk", 0)) == nr: gegevens["gebleven"] = {}
	_merk()

## Tot hier is het af: {"hoofdstuk": 3, "tot": "ketel", ...}. Gaat het kind nu weg, dan gaat het hier straks verder.
func leg_vast(waar: Dictionary) -> void:
	kies(int(waar["hoofdstuk"]))
	gegevens["gebleven"] = waar
	bewaar()

## Wat er van hoofdstukje `nr` bewaard is ligt nu in `gebleven`; was het kind ook midden in een ander, dan blijft dat bewaard voor straks.
func kies(nr: int) -> void:
	nu = nr
	var g: Dictionary = gegevens["gebleven"]
	var was := int(g.get("hoofdstuk", 0))
	if was == nr: return
	if was > 0: gegevens["bewaard"][str(was)] = g
	gegevens["gebleven"] = gegevens["bewaard"].get(str(nr), {})
	gegevens["bewaard"].erase(str(nr))

## Naar dit hoofdstukje gaat de deur op het beginscherm: waar het kind het laatst midden in zat, en anders het eerste dat nog niet uit is.
func waar_verder() -> int:
	var g := int(gegevens["gebleven"].get("hoofdstuk", 0))
	return g if g > 0 and in_deur(g) else aan_de_beurt()

## Het eerste hoofdstukje achter deze deur dat nog niet uit is; is alles uit, dan een meer dan het laatste. Achter de eerste deur is dat wat het altijd was.
func aan_de_beurt() -> int:
	if deur <= 1: return int(gegevens["hoofdstuk"])
	var ver: int = DEUREN[deur - 1][0]
	for n: Variant in gegevens["klaar"]: if in_deur(int(n)): ver = maxi(ver, int(n) + 1)
	return ver
func in_deur(nr: int, welke := deur) -> bool: return nr >= int(DEUREN[welke - 1][0]) and nr <= int(DEUREN[welke - 1][1])
func deur_van(nr: int) -> int:
	for d in DEUREN.size(): if in_deur(nr, d + 1): return d + 1
	return 1
## Het kind kiest een andere deur. Waar het achter de oude was blijft bewaard.
func kies_deur(welke: int) -> void:
	deur = clampi(welke, 1, DEUREN.size())
	stel_in("deur", deur)

## Het hoofdstukje is uit: er is niets meer om naar terug te gaan, en het volgende raampje gaat open.
func uit(nr: int) -> void:
	kies(nr)
	gegevens["gebleven"] = {}
	if not nr in gegevens["klaar"]: gegevens["klaar"].append(nr)
	if in_deur(nr, 1): gegevens["hoofdstuk"] = maxi(int(gegevens["hoofdstuk"]), nr + 1)      # dit is de wijzer van de eerste deur; achter de andere telt wat er uit is (aan_de_beurt)
	bewaar()

# ------------------------------------------------------------------ letters

func thuis(letter: String) -> void:
	if letter in gegevens["thuis"]: return
	gegevens["thuis"].append(letter)
	_merk()

func is_thuis(letter: String) -> bool: return letter in gegevens["thuis"]

## Het kind schreef een letter of een teken, met deze hulp: "gleuf", "pijlen" of "hoofd".
func schreef(wat: String, hulp: String) -> void:
	var g: Dictionary = gegevens["geschreven"].get_or_add(wat, {"gleuf": 0, "pijlen": 0, "hoofd": 0})
	g[hulp] = int(g.get(hulp, 0)) + 1
	_al_weer[wat] = true
	_merk()

## Het kind las deze letter hardop in een woord.
func las(letter: String) -> void:
	gegevens["gelezen"][letter] = int(gegevens["gelezen"].get(letter, 0)) + 1
	_merk()

## Het kind las dit woord. De eerste keer komt er een bladzijde bij in het grote boek (kern/regie/boek.gd).
func las_woord(woord: String) -> void:
	for q: Array in gegevens["woorden"]: if q[0] == woord:
		q[1] = int(q[1]) + 1
		return _merk()
	gegevens["woorden"].append([woord, 1])
	_merk()

func woorden() -> Array: return gegevens["woorden"].map(func(q: Array) -> String: return q[0])
func keer_gelezen(woord: String) -> int:
	for q: Array in gegevens["woorden"]: if q[0] == woord: return int(q[1])
	return 0

## Wat het kind voor hoofdstukje `nr` las staat vooraan, ook als het spel dat toen nog niet onthield, of als het er een oversloeg: net als met de letters die dan thuis zijn.
func _al_gelezen(nr: int) -> void:
	var eerder: Array = []
	for n in range(1, nr): eerder.append_array(LEEST.get(n, []))
	gegevens["woorden"] = eerder.map(func(w: String) -> Array: return [w, maxi(1, keer_gelezen(w))]) + gegevens["woorden"].filter(func(q: Array) -> bool: return not q[0] in eerder)

func keer_zonder_gleuf(wat: String) -> int:
	var g: Dictionary = gegevens["geschreven"].get(wat, {})
	return int(g.get("pijlen", 0)) + int(g.get("hoofd", 0))

## 0 = nieuw of alleen overgetrokken, 1 = met alleen de pijlen geschreven, 2 = uit het hoofd.
## Was het kind een dag of langer weg, dan staat de hulp de eerste keer bij elke letter een trede terug, en na een week twee; schreef het hem eenmaal, dan is het weer zoals het was.
func trede(wat: String) -> int:
	var g: Dictionary = gegevens["geschreven"].get(wat, {})
	return maxi(0, (2 if int(g.get("hoofd", 0)) > 0 else 1 if int(g.get("pijlen", 0)) > 0 else 0) - (0 if _al_weer.has(wat) else _terug))

const DAG_S := 72000                   ## s: twintig uur. Wie elke dag op dezelfde tijd speelt was een dag weg, ook als hij eens wat vroeger is
const WEEK_S := 604800
var _terug := 0                        ## zoveel treden, sinds het laatste bezoek ...
var _al_weer := {}                     ## ... behalve bij wat het kind dit bezoek al schreef
func _hoe_lang_weg(laatst: int) -> void:
	var s := int(Time.get_unix_time_from_system()) - laatst
	_terug = 0 if laatst <= 0 else 2 if s > WEEK_S else 1 if s > DAG_S else 0
	_al_weer = {}

## Welke klinkertekens het kind nu kent: die het voor dit hoofdstukje leerde, en die het zelf al schreef. Van een later verhaal tellen ze nog niet mee: wie hoofdstukje 4 nog
## eens speelt vindt daar alleen het streepje van de a.
func tekens() -> Array:
	var hier: Array = BEGIN[clampi(nu, 1, BEGIN.size())]["tekens"]
	var straks: Array = BEGIN[mini(verhaal(maxi(nu, 1)) * PER_VERHAAL, BEGIN.size())]["tekens"]
	return TEKENS.filter(func(t: String) -> bool: return t in hier or t in straks and gegevens["geschreven"].has(t))

## In welk verhaal zit dit hoofdstukje? 1 tot en met 5 in het eerste, 6 tot en met 10 in het tweede, 11 tot en met 15 in het derde, 16 tot en met 20 in het vierde, 21 tot en met 25 in het vijfde, 26 tot en met 30 in het zesde, 31 tot en met 35 in het zevende.
func verhaal(nr: int) -> int: return 1 + (maxi(nr, 1) - 1) / PER_VERHAAL
