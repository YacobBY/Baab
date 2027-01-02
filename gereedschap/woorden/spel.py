#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Maakt spel/kern/woorden.json: de letters, de borden en de groeten van het spel (het formaat staat in docs/BOUW.md).
  spel.py            -> schrijft het bestand, en zegt welke opnames de borden en de dieren kunnen vragen
Een letter of een bord erbij: in de tabel hieronder, nooit in het json-bestand. Een groet erbij: in GROETEN.md, bij "In het spel", met bron. Het stopt als een woord niet in
woorden.tsv of namen.tsv staat, als het kind er een letter of een klinkerteken in tegenkomt dat nog niet aan de beurt was, of als er een klinkerteken mist."""
import json, re, sys, unicodedata
from itertools import product
from pathlib import Path
from puntjes import grof
from arabisch import A, AN, DIK, DOLK, I, IN, NAAM, SJ, SPELLING, SU, TEKENS, U, UN, ZON, _lidwoord, hokjes, lamalif, latijn, letters, mist, ontleed, vormen
import vormen as vormenbank
HIER = Path(__file__).resolve().parent
UIT = HIER / "../../spel/kern/woorden.json"

# ============ DE TABEL: wat komt waar ============
# Verhaal.hoofdstukje, nieuwe letters, nieuwe klinkertekens, borden die het kind hier voor het eerst leest, en borden die dof blijven (dan alleen om letters op te wekken).
# Een klinkerteken heet zoals het klinkt: a i oe (kort), aa ie "lange oe" (met Alif, Jaa of Waaw erachter), stil (rondje), dubbel, an (de twee an-streepjes), "klein alifje" (boven Haa in هٰذَا).
# De opgerolde Taa (ة) staat bij de letters: hij heeft een romp en een naam (naam_marboeta), maar geen klank en geen eigen hokje. Het vogeltje alleen (ء) ook, en dat is net andersom:
# een klank (het hikje, klank_hamza) en een eigen hokje, maar geen naam. En Jaa zonder lichtjes (ى, jaa_kaal): hij heet Jaa, en zegt aa. إ is Alif met het vogeltje eronder: ook gewoon Alif.
TABEL = [
    ("1.1", "ب ا", ["aa"], "بَاب", "مَنَارَة"),                                                                  # de poort; het stadsbord
    ("1.2", "ن", [], "نَاب", "مَاء خُبْز نَافِذَة"),                                                                # de deur van Baba; de fontein, de bakker, het raam
    ("1.3", "ر", [], "نَار", "كِتَاب بَحْر قَارِب فِنْجَان مِصْبَاح سَرِير نَهْر دُكَّان"),                              # het fornuis; de wand
    ("1.4", "", ["a"], "رَنَا بَابَا", ""),                                                                      # de hut; het roepbord
    ("2.1", "ت و", ["oe", "lange oe"], "تُوت", ""),                                                             # de tuindeur, en in 2.2 de moerbeiboom
    ("2.2", "", [], "بَنَات نَبَات", ""),                                                                        # het bloembed
    ("2.3", "د", [], "دَار نُورَا", ""),                                                                         # het tuinhuis, het bordje van Noera
    ("2.4", "ي", ["i", "ie"], "يَد يَارَا بَرِيد وَيَارَا", ""),                                                   # de wegwijzer, het bordje van Yara, de brievenbus, het kaartje aan het pakje (en Yara)
    ("2.5", "", [], "نُور", ""),                                                                                # de lantaarn
    ("3.1", "ك", [], "كِتَاب", ""),                                                                              # de boekdeur, en het etiket van het grote boek; stond in 1.3 dof op de wand
    ("3.2", "ل", ["stil"], "لَا لَيْل", ""),                                                                     # de koektrommel, het gordijn
    ("3.3", "م س", [], "يَوْم نَمِر تَمْر سَمَك مَا", ""),                                                        # de haan, de dadelkraam, de viskraam, de dichte mand
    ("3.4", "أ", [], "اِسْم مَنْ أَنْتَ أَنْتِ أَنْتُمْ أَنَا أَرْنَب دِيك نَبِيل أَسَد", "ضَوْء"),                     # het grote boek, het bord van de leeuw, jouw bord; en het woord van het briefje, waar alleen Waaw wakker is
    ("3.5", "", [], "يَمِين يَسَار أَوْ سَرِير", ""),                                                             # de wijzer, het ronde bordje, de wand van Baba
    ("4.1", "ش", [], "شَاي شَمْس", ""),                                                                          # de theepot, de strandpoort
    ("4.2", "ث", [], "بُوم ثُوم نَوْم", ""),                                                                      # het bed van de beer (en يَوْم, uit 3.3)
    ("4.3", "ز", ["dubbel"], "كَثِير كَبِير دُبّ مَوْز لَوْز كَرَز زَيْتُون سُكَّر دُكَّان", ""),                    # de ijskar, de kruk, het kaartje, de potten, het bord boven het winkeltje (dof in 1.3)
    ("4.4", "ه", [], "ثِيَاب هُنَا هُوَ هِيَ هِرّ", ""),                                                           # de waslijn, de hut en je eigen bord in 4.5, de hokjes
    ("4.5", "", [], "نَهْر", ""),                                                                                # de wand van Baba; stond in 1.3 dof
    ("5.1", "خ", [], "خُبْز خَيْر", "حِبْر"),                                                                      # het bord van de bakker, en wat er eerst stond; het vlaggetje in het brood
    ("5.2", "ج", [], "جِسْر جَبَل جَرَس", ""),                                                                     # de brug, het hoopje dat een berg wil zijn, de bel
    ("5.3", "ذ", ["klein alifje"], "ذَهَبَ ذَهَب هٰذَا مَاذَا", ""),                                                 # de goudsmid, voor en na het vegen; de kaartjes; de twee halve bordjes
    ("5.4", "ف ة", [], "لَذِيذ فِي فِيل خَيْرَة", ""),                                                              # boven het raam van de bakkerij, de broodkist, het vlaggetje met de naam van de bakker
    ("5.5", "", [], "مَنَارَة فِنْجَان هَدِيَّة", ""),                                                              # het grote bord van de stad (dof sinds 1.1), het blad van Baba (stond in 1.3 dof op de wand), het pakje
    ("6.1", "ح", [], "بَحْر نَخْل نَحْل نَحْنُ", ""),                                                             # de zeepoort (stond in 1.3 dof op de wand), de honingpot, het zeil
    ("6.2", "ق", ["an"], "شُكْرًا لَقْلَق قَارِب قَلْب كَلْب", ""),                                                 # het kaartje aan de pot, de hoge paal, de boot (dof in 1.3), de mand
    ("6.3", "ع", [], "حَبْل فَتَحَ عَيْن مَعَ مِفْتَاح حُوت", ""),                                                   # de kist (en جَبَل, uit 5.2), het kaartje van Nabil, het oog, het touw; bij een tik de sleutel en de walvis
    ("6.4", "غ ء", [], "غَيْم غَنَم سَمَاء عُشّ", "بُرْج"),                                                          # de paal op de rots, de vlag, het nest; de deur van de toren
    ("6.5", "", [], "مَاء جَاءَ مَرْحَبًا", ""),                                                                  # de fontein (dof in 1.2), de lijst van Nabil, je eigen bord
    ("7.1", "ص", [], "بُرْج صَيْف", ""),                                                                          # de torendeur (stond in 6.4 dof), de kamer van de zomer
    ("7.2", "ط", [], "مَطَر قِطّ طَبْل", ""),                                                                      # het raam, het luikje; bij een tik de trommel
    ("7.3", "ظ ى", [], "نَظَّارَة عَلَى حَلْوَى ظِلّ", ""),                                                          # de brillendoos, de plank, de snoepdoos; bij een tik het rolgordijn
    ("7.4", "ض إ", [], "خَطّ إِلَى نُقْطَة", ""),                                                                   # de gele streep, de pijl, het bordje van Stip
    ("7.5", "", [], "ضَوْء ضَيْف أَرْض تُصْبِحُونَ مِصْبَاح", ""),                                                    # de deur van de lamp (dof sinds 3.4), de zomerkamer, de onderste tree, het eerste plankje; bij een tik de wand van Baba (dof sinds 1.3)
    # De tweede deur (docs/REEKS.md): verhaal 8 tot en met 10. Een woord met iets ervoor of erachter komt uit vormen.tsv
    ("8.1", "", ["oen"], "بَابٌ كِتَابٌ بَيْتٌ", ""),                                                              # de kisten op de kade: een deur, een boek, een huis
    ("8.2", "", [], "اَلْبَابُ اَلْكِتَابُ اَلْبَيْتُ قَمَرٌ اَلْقَمَرُ", ""),                                            # de deur van Baba, het grote boek, het huis; een maan, en de maan
    ("8.3", "", [], "شَمْسٌ اَلشَّمْسُ نُورٌ اَلنُّورُ لَيْلٌ اَللَّيْلُ", ""),                                          # de zonletters: de Laam smelt
    ("8.4", "", [], "وَالْقَمَرُ يَوْمٌ اَلْيَوْمُ", ""),                                                            # en de maan; een dag, en vandaag
    # De derde deur: verhaal 11. Kleine woorden, en wat erachter staat krijgt een i
    ("11.1", "", [], "أَيْنَ الْبَيْتِ الصُّنْدُوقِ", ""),                                                          # waar is Rana? In het huis, in de kist
    ("11.2", "", [], "تَحْتَ السَّرِيرِ", ""),                                                                    # op het bed, onder het bed
    ("11.3", "", [], "خَلْفَ أَمَامَ الْبَابِ", ""),                                                               # achter de deur, voor de deur
    ("11.4", "", [], "فَوْقَ هُنَاكَ", ""),
    ("14.1", "", [], "فَتَحَ الْبَابَ", ""),                                                                       # hij deed open; de deur, met een a aan het eind
    ("14.2", "", [], "فَتَحَتْ الصُّنْدُوقَ", ""),                                                                  # zij deed open; de kist
    ("14.3", "", [], "دَخَلَ دَخَلَتْ خَرَجَ خَرَجَتْ الْبَيْتَ", ""),                                                # naar binnen en naar buiten
    ("14.4", "", [], "أَخَذَ أَخَذَتْ أَكَلَ أَكَلَتْ الْخُبْزَ", ""),                                                # pakken en eten
    ("20.1", "", [], "", ""),                                                                                     # de eerste zin van drie woorden: wie deed de deur open?
    ("20.2", "", [], "ثُمَّ", ""),                                                                                 # en toen
    ("20.3", "", [], "نَبِيلٌ", ""),                                                                               # een naam midden in een zin heeft zijn uitgang; aan het eind stop je zonder
    ("20.4", "", [], "السَّمَكَ", ""),                                                                              # de vis, met een a: aan het eind van een zin stop je zonder (s-samak)
    ("20.5", "", [], "", ""),
    ("17.1", "", [], "كَتَبَ كَاتِب", ""),                                                                         # de familie van schrijven: hij schreef, wie schrijft
    ("17.2", "", [], "مَكْتُوب", ""),                                                                              # wat geschreven is
    ("17.3", "", [], "مَكْتَب", ""),                                                                               # waar je schrijft
    ("17.4", "", [], "لَعِبَ لَاعِب مَلْعَب", ""),                                                                   # de familie van spelen
    ("17.5", "", [], "مَفْتُوح دَاخِل مَدْخَل خَارِج مَخْرَج سَكَنَ سَاكِن مَسْكَن مَطْبُوخ مَطْبَخ صَنَعَ صَانِع مَصْنُوع مَصْنَع رَسَمَ مَرْسُوم مَرْسَم عَلِمَ عَالِم مَعْلُوم", ""),      # open; en de families van de spelletjes                                                                       # boven het huis; daar
    ("8.5", "", [], "كَبِيرٌ صَغِيرٌ اَلنَّارُ اَلدَّارُ اَلسَّمَاءُ اَلنَّجْمُ اَلطَّرِيقُ اَلرَّجُلُ اَلْمَاءُ اَلْجَبَلُ اَلْبَحْرُ اَلْقَلْبُ اَلْوَلَدُ", ""),                                                                       # groot en klein: de eerste zin
]
# Twee woorden op een bord: waar het kind het voor het eerst leest, wat er staat (elk woord ervan staat ook los in de tabel), wat dat is, en het plaatje van licht erboven.
SAMEN = [
    ("3.4", "مَنْ أَنْتَ", "wie ben jij?", "vraagteken"),                                                         # het bord van de leeuw
    ("3.4", "مَنْ أَنْتِ", "wie ben jij? (tegen een meisje)", "vraagteken"),                                       # hetzelfde bord, als het kind het laatste streepje onder zet
    ("3.4", "مَنْ أَنْتُمْ", "wie zijn jullie?", "dieren"),                                                        # en met Miem erachter
    ("3.4", "أَنَا أَرْنَب", "ik ben een konijn", "konijn"),                                                      # jouw bord
    ("4.4", "أَنَا هُنَا", "ik ben hier", "rana"),                                                                # de hut van handdoeken
    ("4.4", "مَنْ هُوَ", "wie is het?", "vraagteken"),                                                            # boven de hokjes
    ("4.4", "هُوَ هِرّ", "hij is een kater", "kater"),                                                            # en op de achterkant van datzelfde bord
    ("5.3", "هٰذَا ذَهَب", "dit is goud", "goudenbal"),                                                                # het kaartje, als het woord van de winkel erachter springt
    ("6.1", "نَحْنُ هُنَا", "wij zijn hier", "dieren"),                                                           # het zeil
    ("7.5", "عَلَى خَيْر", "welterusten: het eind ervan", "havenmaan"),                                          # de twee onderste plankjes boven de haven
    ("8.4", "هٰذَا بَابٌ", "dit is een deur", "deur"),
    ("8.4", "هٰذَا كِتَابٌ", "dit is een boek", "boek"),
    ("8.4", "اَلشَّمْسُ وَالْقَمَرُ", "de zon en de maan", "zonmaan"),
    ("8.5", "اَلْبَابُ كَبِيرٌ", "de deur is groot", "deur"),
    ("8.5", "اَلْبَابُ صَغِيرٌ", "de deur is klein", "deur"),
    ("8.5", "اَلْبَيْتُ كَبِيرٌ", "het huis is groot", "huis"),
    ("8.5", "اَلْبَيْتُ صَغِيرٌ", "het huis is klein", "huis"),
    ("8.5", "اَلْكِتَابُ كَبِيرٌ", "het boek is groot", "boek"),
    ("8.5", "اَلْكِتَابُ صَغِيرٌ", "het boek is klein", "boek"),
    ("11.1", "أَيْنَ رَنَا", "waar is Rana?", "vraagteken"),
    ("14.4", "فَتَحَ الْبَابَ", "hij deed de deur open", ""),
    ("14.4", "فَتَحَ الصُّنْدُوقَ", "hij deed de kist open", ""),
    ("14.4", "دَخَلَ الْبَيْتَ", "hij ging het huis in", ""),
    ("14.4", "أَخَذَ الْخُبْزَ", "hij pakte het brood", ""),
    ("14.4", "أَكَلَ الْخُبْزَ", "hij at het brood", ""),
    ("14.4", "مَنْ فَتَحَ", "wie deed er open?", "vraagteken"),
    ("20.1", "مَنْ فَتَحَ الْبَابَ؟", "wie deed de deur open?", ""),
    ("20.2", "دَخَلَتْ رَنَا الْبَيْتَ.", "Rana ging het huis in.", ""),
    ("20.2", "ثُمَّ خَرَجَتْ.", "En toen ging ze naar buiten.", ""),
    ("20.3", "دَخَلَ نَبِيلٌ.", "Nabil ging naar binnen.", ""),
    ("20.3", "ثُمَّ خَرَجَ.", "En toen ging hij naar buiten.", ""),
    ("20.4", "أَخَذَ بَابَا السَّمَكَ.", "Baba pakte de vis.", ""),
    ("20.4", "ثُمَّ أَكَلَ السَّمَكَ.", "En toen at hij de vis.", ""),
    ("20.5", "فَتَحَ بَابَا الْبَابَ.", "Baba deed de deur open.", ""),
    ("20.5", "فَتَحَتْ رَنَا الْبَابَ.", "Rana deed de deur open.", ""),
    ("20.5", "دَخَلَ بَابَا الْبَيْتَ.", "Baba ging het huis in.", ""),
    ("20.5", "أَخَذَتْ رَنَا السَّمَكَ.", "Rana pakte de vis.", ""),
    ("20.5", "أَكَلَ بَابَا السَّمَكَ.", "Baba at de vis.", ""),
    ("20.5", "أَكَلَتْ رَنَا السَّمَكَ.", "Rana at de vis.", ""),
    ("20.5", "خَرَجَ نَبِيلٌ.", "Nabil ging naar buiten.", ""),
    ("11.4", "فِي الْبَيْتِ", "in het huis", ""),
    ("11.4", "عَلَى الْبَيْتِ", "op het huis", ""),
    ("11.4", "خَلْفَ الْبَيْتِ", "achter het huis", ""),
    ("11.4", "أَمَامَ الْبَيْتِ", "voor het huis", ""),
    ("11.4", "فَوْقَ الْبَيْتِ", "boven het huis", ""),
    ("11.4", "فِي الصُّنْدُوقِ", "in de kist", ""),
    ("11.4", "عَلَى الصُّنْدُوقِ", "op de kist", ""),
    ("11.4", "خَلْفَ الصُّنْدُوقِ", "achter de kist", ""),
    ("11.4", "أَمَامَ الصُّنْدُوقِ", "voor de kist", ""),
    ("11.4", "عَلَى السَّرِيرِ", "op het bed", ""),
    ("11.4", "تَحْتَ السَّرِيرِ", "onder het bed", ""),
    ("11.4", "خَلْفَ السَّرِيرِ", "achter het bed", ""),
    ("11.4", "أَمَامَ السَّرِيرِ", "voor het bed", ""),
    ("11.4", "خَلْفَ الْبَابِ", "achter de deur", ""),
    ("11.4", "أَمَامَ الْبَابِ", "voor de deur", ""),
]
# De naam van een dier dat een letter is, op een bordje van licht naast dat dier (r.naambordje): vanaf welk hoofdstukje, en hoe hij heet. Het verhaal wacht er nooit op.
NAMEN = [
    ("2.3", "دَانَا"),                                        # Dana, de dolfijn van Daal
    ("3.3", "مُنِير"),                                        # Moenier, de muis van Miem
    ("3.5", "يَاسَمِين"),                                      # Yasmin, de eend van Jaa: pas als Sien en Miem er zijn
    ("4.3", "زَيْن"),                                         # Zayn, de bij van Zaaj
    ("6.2", "قَمَر"),                                         # Qamar, de ooievaar van Qaaf. In de woordenbank staat hij ook, als maan: hier gaat de naam voor
    ("7.1", "صَابِر"),                                        # Sabir, de slak van Saad
    ("7.3", "ظَافِر"),                                        # Zafir, de hommel van Zaa
]
LATER = ""                                                  # letters die nu alleen even om de hoek kijken. In verhaal 5 was dat Qaaf (de slurf van Faa met twee lichtjes); die is er sinds 6.2
# Een bord dat het kind niet zelf leest (er zit een letter van later in), maar dat zichzelf een keer voorleest, alleen het hele woord: de opname woord_hibr, en het plaatje van licht erboven
ZEGT_ZELF = {"حِبْر": "inktpot"}
# Een leeswoord dat los geen woord is, maar een stuk van een groet: het staat niet in de woordenbank. De groet waar het uit komt staat in GROETEN.md, met bron, en wat het betekent hier
UIT_EEN_GROET = {"تُصْبِحُونَ": ("تُصْبِحُونَ عَلَى خَيْر", "welterusten: het begin ervan")}
# het plaatje van licht (beeld/licht en licht2) bij een woord, als dat anders heet dan wat het betekent
PLAATJE = {"نَار": "vlam", "رَنَا": "rana", "بَابَا": "baba", "تُوت": "moerbeien", "نُورَا": "noera", "يَارَا": "yara", "وَيَارَا": "yara", "نُور": "lantaarn",
           "لَيْل": "maan", "يَوْم": "zon", "نَمِر": "luipaard", "مَا": "vraagteken", "اِسْم": "kaartje", "مَنْ": "vraagteken", "أَنْتَ": "vraagteken", "أَنْتِ": "vraagteken", "أَنْتُمْ": "dieren", "أَنَا": "konijn",
           "أَرْنَب": "konijn", "نَبِيل": "nabil", "يَمِين": "pijl_jamien", "يَسَار": "pijl_jasaar", "أَوْ": "pijlen",
           "شَمْس": "grotezon", "بُوم": "uil", "نَوْم": "kussen", "كَثِير": "bolletjes", "كَبِير": "grootijs", "دُكَّان": "kraampje", "هُنَا": "hand", "هِرّ": "kater", "نَهْر": "golfje",
           "خُبْز": "rondbrood", "خَيْر": "lachgezicht", "ذَهَبَ": "voetstappen", "ذَهَب": "goudenbal", "هٰذَا": "", "مَاذَا": "vraaguitroep", "لَذِيذ": "mond", "فِي": "doosin", "خَيْرَة": "gansmuts", "هَدِيَّة": "pakje",
           "بَحْر": "golf", "نَخْل": "palmboom", "نَحْل": "bij", "نَحْنُ": "dieren", "شُكْرًا": "buiging", "قَارِب": "bootje", "حَبْل": "touwrol", "فَتَحَ": "kistopen", "مَعَ": "potenvast", "غَيْم": "wolk", "غَنَم": "schaap",
           "سَمَاء": "meeuwlucht", "مَاء": "druppel", "جَاءَ": "bootjekade", "مَرْحَبًا": "opendeur", "قَمَر": "maan", "ثُمَّ": "", "نَبِيلٌ": "nabil", "كَتَبَ": "inktpot", "كَاتِب": "leeuw", "مَكْتُوب": "post", "مَكْتَب": "", "لَعِبَ": "", "لَاعِب": "rana", "مَلْعَب": "", "مَفْتُوح": "opendeur", "دَخَلَ": "", "دَخَلَتْ": "", "خَرَجَ": "", "خَرَجَتْ": "", "أَخَذَ": "", "أَخَذَتْ": "", "أَكَلَ": "", "أَكَلَتْ": "", "فَتَحَتْ": "",
           "بُرْج": "toren", "صَيْف": "zomerzon", "مَطَر": "regenwolk", "قِطّ": "kat", "نَظَّارَة": "bril", "عَلَى": "opdeplank", "حَلْوَى": "snoepje", "خَطّ": "lijn", "إِلَى": "pijlomhoog", "نُقْطَة": "goudenpuntje", "أَرْض": "handgrond",
           "طَبْل": "", "ظِلّ": "", "ضَيْف": "", "مِصْبَاح": "", "ضَوْء": "", "تُصْبِحُونَ": ""}      # "" = daar komt niets boven: het ding staat er zelf, of het bord zelf gaat schijnen
# =================================================

ID = {"مَاء": "maa_hamza", "عَيْن": "ajn_oog"}                # een woord heet zoals je het zegt, zonder haakjes: ma'a is ma_a. Dan zouden مَا en مَاء allebei maa heten, en zou het oog net zo heten als de letter Ajn
SLAAPT = "ة"                                                # de opgerolde Taa zegt niets: wie op hem tikt hoort zijn naam. In het hokje staat hij bij de letter voor hem
HIKJE = "ء"                                                 # het vogeltje alleen: het heeft een klank, en geen naam. In zijn hokje staat een dun haakje
VOGEL = "أ"                                                 # Alif met het vogeltje. Op een bord is dat gewoon Alif, en is het vogeltje (met zijn streepje erop) wat het kind erbij schrijft
VOGEL_ONDER = "إ"                                           # en met het vogeltje onder zich, omdat hij i zegt. Het kind leest hem alleen; op de toeter staat hij al sinds verhaal 3
KAAL = "ى"                                                  # Jaa zonder lichtjes: heet Jaa, staat altijd achteraan, en zegt aa, net als Alif
ANDERS = {HIKJE: "hamza", SLAAPT: "marboeta", VOGEL: "alif_vogel", VOGEL_ONDER: "alif_vogel_onder", KAAL: "jaa_kaal"}      # geen van de 28, wel op een bord
PUNTJES = {c: (n, waar) for waar, n, cs in (("onder", 1, "بج"), ("onder", 2, "ي"), ("boven", 1, "نخذزضظغف"), ("boven", 2, "تقة"), ("boven", 3, "ثش")) for c in cs}
HEET = {A: "a", I: "i", U: "oe", AN: "an", IN: "in", UN: "oen", SU: "stil", SJ: "dubbel", DOLK: "klein alifje"}
LANG = {"a": "aa", "i": "ie", "oe": "lange oe"}
HEEFT_NAAM = {SLAAPT: "taa marboeta", VOGEL: NAAM["ا"], VOGEL_ONDER: NAAM["ا"], KAAL: NAAM["ي"], HIKJE: "'"}     # zo heet een teken dat geen van de 28 is
KLINKER = {A: "streepje", U: "krul", I: "istreepje", SU: "rondje", DOLK: "alifje", AN: "anstreepjes", UN: "oenkrullen", IN: "instreepjes"}      # zo heten de tekens die het kind schrijft (docs/BOUW.md); en het vogeltje, van VOGEL, en het dubbel-teken (SJ)
MAAKT_LANG = {"ا": ("klank_alif", "aa"), "ى": ("klank_alif", "aa"), "ي": ("stuk_ie", "ie"), "و": ("stuk_oeoe", "oe")}      # wat hij dan zelf zegt: de opname, en hoe je het leest

def wie(c):
    """de naam van een letter in het spel: baa. Van twee letters die in het Nederlands (bijna) hetzelfde heten krijgt de dikke er _dik achter: haa (ه) en haa_dik (ح). Saad, daad en ajn
    heten al anders dan alle andere. Zo heten ook hun opname (spel/stem/ar/naam_<naam>.ogg) en hun kaartje voor het oor (oor/kaartjes.json)"""
    return ANDERS.get(c) or NAAM[c].replace("*", "" if c in "صضع" else "_dik")
def _lang(d, i):
    """maakt deze letter alleen de klank van zijn buurman lang?"""
    return i > 0 and d[i][0] in "اوىي" and not d[i][1] and bool(d[i-1][1] & {A, I, U})
def tekens(w):
    """welke klinkertekens het kind in dit woord tegenkomt, met de namen van de tabel"""
    d = ontleed(w); uit = set()
    for i, (_, t) in enumerate(d):
        for x in t: uit.add(LANG.get(HEET[x], HEET[x]) if i + 1 < len(d) and _lang(d, i + 1) else HEET[x])
    return uit
def _stil(d, i):
    """de Alif achter twee an-streepjes: die hoort erbij, en zegt niets (sjoekran, marhaban). Wie op hem tikt hoort zijn naam"""
    return i > 0 and d[i][0] in "اى" and not d[i][1] and AN in d[i-1][1]
ACHTER = {"ع": "_ajn", HIKJE: "_hamza"}                      # voor Ajn en voor het hikje staat in een hokje allebei een haakje. In de naam van een opname kan dat niet: stuk_a_ajn, stuk_a_hamza
def klank(c, t, tekst, lang_oe=False):
    """de opname van een letter met zijn tekens: klank_baa (alleen b) of stuk_baa (baa). Een lange oe lees je als een korte (toe), maar het is een andere opname: stuk_toeoe.
    Een dikke letter schrijf je in het hokje hetzelfde als zijn dunne broer, maar het is ook een andere klank: stuk_sa (س) en stuk_sa_dik (ص). Ajn en het hikje: zie ACHTER"""
    return f"stuk_{tekst.strip(chr(39))}{'oe' * lang_oe}{ACHTER.get(c, '_dik' * (c in DIK))}" if t - {SU} else f"klank_{wie(c)}"
def _kort(d, i, n):
    """zegt deze letter een korte i, ook al staat er ie onder het bord? Dat is zo als Jaa erna zijn eigen klank houdt: thie-jaab, hie-ja. In kathier maakt Jaa hem echt lang, en dan hoort hij
    bij hetzelfde hokje (n). Het zijn dus twee opnames: stuk_thi en stuk_thie"""
    return d[i][1] - {SJ} == {I} and i + 1 < len(d) and d[i+1][0] == "ي" and i + 1 not in n
def _teken(c, t):
    """welk teken het kind bij deze letter schrijft. Staat er een dubbel-teken, dan springt het streepje, de krul of het i-streepje mee: dat heet dan `erbij`"""
    k = next((KLINKER[x] for x in KLINKER if x in t), "")
    return {"klinker": "vogeltje"} if c == VOGEL else {"klinker": "dubbel"} | ({"erbij": k} if k else {}) if SJ in t else {"klinker": k}
def bord(w, nl, leesbaar, na=False):
    """alles wat het spel van een woord moet weten. na: het staat in een zin achter een klinker (fie l-bajti): dan is de Alif van het lidwoord stil"""
    w = unicodedata.normalize("NFC", w); d = ontleed(w); vs = vormen(w); la = lamalif(w); groep = []
    for c in w:
        if c in TEKENS: groep[-1] += c
        else: groep.append(c)
    groep = [g + "ـ" * (v in ("begin", "midden") and i not in la) for i, (g, (_, v)) in enumerate(zip(groep, vs))]      # de لا blijft een teken
    ls = []; lid = _lidwoord(d) if leesbaar else None; hk = hokjes(w, na) if leesbaar else []
    smelt = lid is not None and lid[0] != lid[1] and SU not in d[lid[1]][1] and d[lid[1] + 1][0] in ZON and SJ in d[lid[1] + 1][1]      # het lidwoord voor een zonletter: je ziet de Laam, je hoort hem niet
    for i, (g, (c, v)) in enumerate(zip(groep, vs)):
        van = sum(map(len, groep[:i])); ls.append({"wie": "alif" if c in (VOGEL, VOGEL_ONDER) else wie(c), "vorm": v, "van": van, "tot": van + len(g) - 1})
        if leesbaar:                                         # wat hij hier zelf zegt, met zijn teken: de opname, en hoe je het leest. En welk teken het kind erbij schrijft
            lees = "'" * (c == HIKJE) + latijn(g)
            if lid and i == lid[0] and (i > 0 or na) and lid[0] != lid[1]: zegt, lees = "naam_alif", ""        # وَالْقَمَرُ, فِي الْبَيْتِ: na een letter of een klinker ervoor is de Alif van het lidwoord stil
            elif lid and i == lid[0] == 0 and not d[i][1] and lid[0] != lid[1]: zegt, lees = "stuk_a", "a"            # الْبَيْتِ los gezegd: dan klinkt hij, ook zonder streepje
            elif smelt and i == lid[1]: zegt, lees = "naam_laam", ""
            elif smelt and i == lid[1] + 1: lees = next(t for t, n, _ in hk if n[0] == i); zegt = klank(c, d[i][1] - {SJ}, lees)      # de helft van zijn dubbele klank staat al in het hokje van de Laam
            else: zegt, lees = MAAKT_LANG[c] if _lang(d, i) else (f"naam_{wie(c)}", "") if c == SLAAPT or _stil(d, i) else (klank(c, d[i][1], lees), lees)
            ls[-1] |= {"zegt": zegt, "tekst": lees} | _teken(c, d[i][1])
    return ({"id": id_van_woord(w)} if id_van_woord(w) != latijn(w) else {}) | {"ar": w, "teken": "".join(groep), "latijn": latijn(w), "nl": nl, "leesbaar": leesbaar, "letters": ls,
            "hokjes": [{"tekst": t, "letters": n, "klank": f"klank_{wie(d[lid[1] + 1][0])}" if smelt and lid[1] in n[:2] and n[0] in lid else "klank_laam" if lid and n[0] == lid[0] != lid[1] and len(n) > 1 and n[1] == lid[1] else "stuk_a" if lid and n == [lid[0]] and lid[0] == 0 != lid[1] and not d[0][1] and t == "a" else klank(*d[n[0]], t.rstrip("-")[:-1] if _kort(d, n[0], n) else t.rstrip("-"), any(d[i][0] == "و" and _lang(d, i) for i in n)), "dik": dik} for t, n, dik in hk] if leesbaar else []} | ({"plaatje": q} if (q := _plaatje(w, nl) if leesbaar else ZEGT_ZELF.get(w)) else {}) | ({"grond": id_van_woord(VORM[w][0]), "regel": VORM[w][1]} if w in VORM else {})
VORM = {v: (g, r) for v, g, r, _ in vormenbank.lees()}         # een woord met iets ervoor of erachter -> (grondwoord, regel); zie vormen.py
def licht():
    """de plaatjes van licht die er zijn (spel/beeld/licht*.json)"""
    global _LICHT
    if _LICHT is None: _LICHT = {n for f in (HIER.parents[1] / "spel" / "beeld").glob("licht*.json") for n in json.loads(f.read_text()).get("platen", json.loads(f.read_text()))}
    return _LICHT
_LICHT = None
def _plaatje(w, nl):
    """het plaatje van licht bij dit woord; een vorm (بَابٌ, اَلْبَابُ) heeft dat van zijn grondwoord, en het spel maakt er zelf "zomaar een" of "die ene" van"""
    if w in PLAATJE or w not in VORM: return PLAATJE.get(w, nl)
    g = VORM[w][0]; return PLAATJE.get(g, bank().get(g, ""))
EINDE = ".؟"                                                # staat dit achter een bord met meer woorden, dan is het een zin (de zesde deur): aan het eind stop je
def zonder_einde(w): return unicodedata.normalize("NFC", w).rstrip(EINDE).strip()
def _stop(x):
    """zo zeg je een woord aan het eind van een zin: zonder zijn laatste korte klinker of zijn uitgang. Geschreven staat die er wel"""
    x = unicodedata.normalize("NFC", x)
    while x and x[-1] in (A, I, U, UN, IN): x = x[:-1]
    return x
def gezegd(w):
    """de zin zoals je hem zegt: met een punt of een vraagteken erachter stopt het laatste woord zonder uitgang"""
    w = unicodedata.normalize("NFC", w); delen = zonder_einde(w).split()
    return " ".join(delen[:-1] + [_stop(delen[-1])]) if w[-1] in EINDE else " ".join(delen)
def naast(w, nl, plaatje):
    """twee of drie woorden op een bord: alles achter elkaar, met een spatie ertussen. `woorden` zegt welke letters en welke hokjes van welk woord zijn.
    Een zin (met . of ؟ erachter): het laatste woord staat er met zijn uitgang, maar je zegt hem niet. Zijn hokjes en wat zijn letters zeggen zijn die van het woord zonder"""
    stop = unicodedata.normalize("NFC", w)[-1] in EINDE; zeg = gezegd(w); w = zonder_einde(w)
    uit = {"id": id_van(latijn(zeg)), "ar": w, "teken": "", "latijn": latijn(zeg), "nl": nl, "leesbaar": True, "letters": [], "hokjes": [], "plaatje": plaatje, "woorden": []} | ({"stop": True} if stop else {})
    delen = w.split(); klinkt = lambda x: bool(ontleed(x)[-1][1] & {A, I, U}) or _lang(ontleed(x), len(ontleed(x)) - 1)      # eindigt het woord ervoor op een klinker?
    borden = [bord(x, "", True, k > 0 and klinkt(delen[k - 1])) for k, x in enumerate(delen)]
    if stop:
        kaal = bord(_stop(delen[-1]), "", True, len(delen) > 1 and klinkt(delen[-2]))
        if len(kaal["letters"]) != len(borden[-1]["letters"]): raise ValueError(f"{w}: het laatste woord heeft zonder uitgang een ander aantal letters")
        borden[-1] = borden[-1] | {"letters": [l | {"zegt": s["zegt"], "tekst": s["tekst"]} for l, s in zip(borden[-1]["letters"], kaal["letters"])], "hokjes": kaal["hokjes"]}
    for x in borden:
        n, t, h = len(uit["letters"]), len(uit["teken"]) + bool(uit["teken"]), len(uit["hokjes"])
        uit["teken"] += " " * bool(uit["teken"]) + x["teken"]; uit["letters"] += [l | {"van": l["van"] + t, "tot": l["tot"] + t} for l in x["letters"]]
        uit["hokjes"] += [k | {"letters": [i + n for i in k["letters"]]} for k in x["hokjes"]]
        uit["woorden"].append({"woord": x.get("id", x["latijn"]), "letters": [i + n for i in range(len(x["letters"]))], "hokjes": [i + h for i in range(len(x["hokjes"]))]})
    return uit
def bank():
    """woord -> wat het betekent; een naam betekent zichzelf"""
    lees = lambda f: [r.split("\t") for r in (HIER / f).read_text().splitlines()[1:] if r.strip()]
    return {unicodedata.normalize("NFC", r[0]): r[n] for f, n in (("woorden.tsv", 4), ("namen.tsv", 2)) for r in lees(f)} | {v: nl for v, _, _, nl in vormenbank.lees()} | {unicodedata.normalize("NFC", w): nl for w, (groet, nl) in UIT_EEN_GROET.items() if w in groet.split() and groet in (HIER / "GROETEN.md").read_text()}
EN = "و" + A                                                # en: die schrijf je altijd vast aan het woord erna, dus zo staat hij ook op een bord
def betekent(w, b):
    """wat er op dit bord staat, in het Nederlands; None = het staat niet in de bank. وَيَارَا is "en Yara": daarvoor moeten وَ en يَارَا er allebei in staan"""
    return b.get(w) or (f"{b[EN]} {b[w[2:]]}" if w.startswith(EN) and EN in b and w[2:] in b else None)
def groeten(tekst=None):
    """wat de dieren in het Arabisch zeggen, uit de tabel "In het spel" van GROETEN.md: (id -> {ar, latijn, nl}, wat er niet klopt). Het kind leest ze niet: elke letter mag"""
    tekst = tekst or (HIER / "GROETEN.md").read_text().split("## In het spel")[1].split("\n## ")[0]; uit = {}; fout = []
    for r in [[c.strip() for c in r.strip("| ").split(" | ")] for r in tekst.splitlines() if r.startswith("| ")][1:]:
        w, zeg, nl, _, bron = (r + [""] * 5)[:5]; w = unicodedata.normalize("NFC", w); l = latijn(w)
        fout += [f"groet {w} ({l}): letter {n} ({c}): {x}" for n, c, x in mist(w)] + [f"groet {w}: zo zeg je hem niet: {zeg}, maar {l}"] * (zeg != l) + [f"groet {w} ({l}): hier staat geen bron bij"] * (not bron)
        uit[id_van(l)] = {"ar": w, "latijn": l, "nl": nl}
    return uit, fout
def _nr(waar): return tuple(map(int, waar.split(".")))          # "10.2" komt na "8.5"
def id_van(l): return re.sub("[^a-z]+", "_", l).strip("_")      # "man hoewa?" heet man_hoewa
def id_van_woord(w):
    """hoe een woord in het spel heet, en zijn opname (woord_<id>): zoals je het zegt, en waar een haakje staat een streepje of niets (ma_a, ajn, samaa)"""
    w = unicodedata.normalize("NFC", w); return ID_NFC.get(w) or id_van(latijn(w))
ID_NFC = {unicodedata.normalize("NFC", w): i for w, i in ID.items()}
def maak(tabel=TABEL, later=LATER, namen=NAMEN):
    """(wat er in het json-bestand komt, wat er niet klopt)"""
    b = bank(); ken = set(); kent = set(); fout = []; opname = {}; uit = {"letters": {}, "woorden": {}, "groeten": {}}; uit["groeten"], mis = groeten(); fout += mis
    for waar, nieuw, teken, lees, dof in tabel:
        ken |= set(nieuw.split()); kent |= set(teken)
        naam = [w for v, w in namen if v == waar]
        for w, leesbaar in [(x, True) for x in lees.split() + naam] + [(x, False) for x in dof.split()]:
            w = unicodedata.normalize("NFC", w); mis = [f"letter {n} ({c}): {r}" for n, c, r in mist(w)]
            if not betekent(w, b): mis.append("staat niet in woorden.tsv of namen.tsv; zoek het eerst op en zet het erbij, met bron")
            mis += [f"{c} heeft nog geen naam; zet hem in ANDERS" for c in letters(w) if c not in NAAM and c not in ANDERS]
            if leesbaar:
                mis += [f"de letter {wie(c)} ({c}) is dan nog niet aan de beurt geweest" for c in dict.fromkeys(letters(w)) if c not in ken and (c in NAAM or c in ANDERS)]
                mis += [f"het klinkerteken '{t}' is dan nog niet aan de beurt geweest" for t in sorted(tekens(w) - kent)]
            if mis: fout += [f"{waar} {w} ({latijn(w)}): {m}" for m in mis]; continue
            nieuw_hier = id_van_woord(w) not in uit["woorden"]
            uit["woorden"][id_van_woord(w)] = x = bord(w, betekent(w, b), leesbaar)
            if nieuw_hier and _nr(waar)[0] >= 8:
                x["verhaal"] = _nr(waar)[0]      # een woord van een latere deur (docs/REEKS.md): dat hangt nergens in de stad, en mag op een bord kleiner staan
                if x.get("plaatje") and x["plaatje"] not in licht(): del x["plaatje"]      # daar heeft niet elk woord een plaatje van licht: dan hangt er geen
            if w in naam: del x["plaatje"]; x["naam"] = True      # het dier staat er zelf naast
            for h in x["hokjes"]:                            # haa met een ه en haa met een ح zijn twee opnames
                van = x["letters"][h["letters"][0]]["wie"]
                if x["letters"][h["letters"][0]]["zegt"] == "naam_laam" and h["klank"].startswith("klank_"): continue      # de Laam van het lidwoord doet de zonletter na: die opname is van die letter
                if opname.setdefault(h["klank"], van) != van: fout.append(f"{waar} {w} ({latijn(w)}): de opname {h['klank']} is al van {opname[h['klank']]}, en dit is {van}")
    for waar, w, nl, plaatje in [s for s in SAMEN if s[0] in {r[0] for r in tabel}]:      # elk van de twee moet dan zelf al gelezen kunnen worden: dat rekende de tabel na
        al = {unicodedata.normalize("NFC", x) for r in tabel if _nr(r[0]) <= _nr(waar) for x in r[3].split()}; los = [x for x in zonder_einde(w).split() if x not in al]
        if los: fout += [f"{waar} {w} ({latijn(w)}): {x} staat dan nog niet zelf in de tabel" for x in los]
        else:
            x = uit["woorden"][id_van(latijn(gezegd(w)))] = naast(w, nl, plaatje) | ({"verhaal": _nr(waar)[0]} if _nr(waar)[0] >= 8 else {})
            if "verhaal" in x and x["plaatje"] not in licht(): del x["plaatje"]      # achter een latere deur hangt er niet boven elk bord een plaatje
    for c in [c for r in tabel for c in r[1].split()] + later.split():
        n, waar = PUNTJES.get(c, (0, "")); uit["letters"][wie(c)] = {"ar": c, "naam": (NAAM | HEEFT_NAAM).get(c, wie(c)).strip("*"), "hokje": SPELLING["hamza"] if c == HIKJE else "aa" if c == KAAL else "" if c in ANDERS else SPELLING.get(c, "aa"), "puntjes": n, "waar": waar}
    uit["paren"] = paren(tabel); uit["deeg"] = deeg()
    return uit, fout
OUD = {"ش": "س", "ث": "ت", "ز": "ر", "ذ": "د", "خ": "ح", "ج": "ح", "غ": "ع", "ض": "ص", "ظ": "ط"}      # een letter die zonder zijn lichtjes een andere is (verhaal 4 tot en met 7): tot die er staan ligt daar die andere
def paren(tabel=TABEL):
    """welke letter er naast welke mag komen als het kind er zelf twee kiest, op de knikkerbaan: letter -> wie er dan achter mag. Wat er niet bij staat wordt samen iets uit grof.txt, of is dat onderweg,
    voor de lichtjes er staan. In het spel komt alleen wat wel mag"""
    ken = [c for r in tabel for c in r[1].split() if c not in ANDERS]; naar = grof()
    return {wie(a): [wie(b) for b in ken if a + b not in naar and a + OUD.get(b, b) not in naar] for a in ken}
# De letters van deeg op de bakplaat (strooien, verhaal 5): zonder lichtjes, en het kind strooit ze erop. Per vorm alle letters die er met een aantal lichtjes van komen, ook die van later
DEEG = {"kop": "حخج", "sprong": "دذ", "glijbaan": "رز", "boot": "بتث", "hobbels": "سش", "rondje": "هة", "slurf": "فق"}
DEEG_LATER = "ح"                                            # die kent het kind in verhaal 5 nog niet: daar slaapt de kop zonder lichtje gewoon nog
def deeg():
    """per vorm van deeg: wie er met welke lichtjes van komt (0, boven1, onder1, boven2, boven3; staat het er niet, dan slaapt hij nog of wordt het een grappig broodje), en welke vorm er
    links naast mag liggen. Drie op een rij, met welke lichtjes ook, zijn dan nooit iets uit grof.txt"""
    naar = grof(); kan = lambda *q: any("".join(x) in naar for x in product(*(DEEG[d] for d in q)))
    mag = {a: [b for b in DEEG if not kan(a, b)] for a in DEEG}
    drie = {(a, b) for a in DEEG for b in mag[a] for c in mag[b] if kan(a, b, c)}
    plek = lambda c: "0" if c not in PUNTJES else PUNTJES[c][1] + str(PUNTJES[c][0])
    return {d: {"letters": {plek(c): wie(c) for c in cs if c not in DEEG_LATER}, "naast": [b for b in mag[d] if (d, b) not in drie]} for d, cs in DEEG.items()}
def opnames(uit):
    """alles wat een bord of een dier aan Geluid.stem vraagt, zonder ar/ ervoor"""
    ws = [(k, w) for k, w in uit["woorden"].items() if w["leesbaar"]]
    return sorted({"groet_" + k for k in uit["groeten"]} | {"naam_" + k for k in uit["letters"] if k not in ANDERS.values()} | {l["zegt"] for _, w in ws for l in w["letters"]} | {h["klank"] for _, w in ws for h in w["hokjes"]} | {"woord_" + k for k, _ in ws} | {"woord_" + id_van_woord(w) for w in ZEGT_ZELF})
def tekst(uit):
    """een regel per letter, per woord en per groet: zo zie je in git wat er veranderde"""
    return "{\n" + ",\n".join(f' "{k}": {{\n' + ",\n".join(f"  {json.dumps(n)}: {json.dumps(x, ensure_ascii=False)}" for n, x in v.items()) + "\n }" for k, v in uit.items()) + "\n}\n"

if __name__ == "__main__":
    uit, fout = maak()
    if fout: sys.exit("\n".join(fout))
    UIT.write_text(tekst(uit)); o = opnames(uit)
    print(f"{len(uit['letters'])} letters, {len(uit['woorden'])} borden ({sum(w['leesbaar'] for w in uit['woorden'].values())} om te lezen), {len(uit['groeten'])} groeten; {len(o)} opnames:", *o)
