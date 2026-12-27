# Groeten, uitroepen en namen

Om te laten **horen**, niet om te lezen: de meeste zijn te lang of hebben letters die nog niet aan de beurt zijn. "Zeg" komt uit `arabisch.py`; "in het echt" is hoe mensen het op straat zeggen. Bij "bron" staat W voor en.wiktionary.org (de bladzijde van dat woord), O voor omniglot.com (lijstjes met zinnen per streek), P voor een taalgidsje van die streek. E is eigen kennis, zonder bron.

**Nog doen:** laat iemand uit Marokko, iemand uit Syrie en iemand uit Irak deze lijst hardop voorlezen en zeggen wat raar klinkt. Dat is hier niet gebeurd.

## In het spel

Wat de dieren in het Arabisch zeggen (`docs/VERHAAL.md` en `docs/VERHAAL-2.md` tot en met `docs/VERHAAL-7.md`). Het kind hoort het, en hoeft het niet te lezen. **`spel.py` leest deze tabel** en maakt er `groeten` van in `spel/kern/woorden.json`; het stopt als er een klinkerteken mist, of als "zeg" niet is wat `arabisch.py` ervan maakt. Elk dier zegt ze met een stem die op zijn eigen stem lijkt, uit de computer (`spel/stem/ar/HERKOMST.md`), en in de ballon staat hoe je het zegt. Staat er "in verhaal 5", "in verhaal 6" of "in verhaal 7" bij, dan zegt nog niemand het: die verhalen worden nu gebouwd.

| woord | zeg | betekenis | wie zegt het | bron |
|---|---|---|---|---|
| مَرْحَبًا | marhaban | hallo | Nabil, Baba, de zusjes; de wasbeer, in verhaal 4; de bakker, in verhaal 5; de lampwachter, in verhaal 7. In verhaal 6 leest en schrijft het kind het zelf | W, O, P (zie hieronder) |
| آسِف | aasif | sorry | Nabil | W: "sorry", ook zo in Egypte, Syrie, Libanon en het westen van Saoedi-Arabie. Zo zegt een man of een jongen het; een vrouw zegt آسِفَة (aasifa) |
| شُكْرًا | sjoekran | dank je | Nabil, de zusjes; de beer, in verhaal 4; de goudsmid, in verhaal 5; de ooievaar, in verhaal 6; de lampwachter, in verhaal 7 | W, O, P (zie hieronder) |
| يَا سَلَام | jaa salaam | tjonge! | Baba | arabic.desert-sky.net (lijstje met Egyptisch): "Wow!", een uitroep van verbazing, letterlijk "o vrede". Op Wiktionary staat hij niet. **Laat dit nakijken:** as-Salaam (de vrede) is ook een van de namen van God, en een site over geloof zegt dat de uitroep daarvandaan komt. Klinkt hij voor sommige mensen als bidden, neem dan een andere |
| أَنَا هُنَا | anaa hoenaa | ik ben hier! | Rana | W, de twee woorden (`woorden.tsv`) |
| يَا بَابَا | jaa baabaa | papa! | Rana, de zusjes | W, de twee woorden: يَا om iemand te roepen (`woorden.tsv`) |
| هَيَّا | hajjaa | kom op! | Rana, de zusjes; de ooievaar, in verhaal 6 | W (zie hieronder) |
| لَا | laa | nee | Rana, de zusjes | W (`woorden.tsv`) |
| أَنَا رَنَا | anaa ranaa | ik ben Rana | Rana | W, het eerste woord (`woorden.tsv`), en haar naam (`namen.tsv`) |
| أَهْلًا وَسَهْلًا | ahlan wasahlan | welkom | de tuinman, als hij een naam gehoord heeft | W, O, P (zie hieronder, bij أَهْلًا) |
| أَنَا نُورَا | anaa noeraa | ik ben Noera | Noera | W, het eerste woord (`woorden.tsv`), en haar naam (`namen.tsv`) |
| أَنَا يَارَا | anaa jaaraa | ik ben Yara | Yara | W, het eerste woord (`woorden.tsv`), en haar naam (`namen.tsv`) |
| مَنْ هُوَ؟ | man hoewa? | wie is het? | Baba, de zusjes; Rana, in verhaal 4 | W, de twee woorden (`woorden.tsv`), letterlijk "wie is hij?". Zo vraag je het bij een raadsel, en zo heet in het Arabisch ook het spel *Wie is het?* (gwho.net, kuwait777.com). In Irak en de Golf is er het gewone woord voor *wie?* uit gegroeid (W, bij منو). Je ziet hier alleen een pet, en je mag raden. Laat het dus als een raadsel klinken: iemand die schrikt, of iets hoort en niemand ziet, zegt eerder مَنْ هُنَاكَ؟ (man hoenaaka?, wie is daar?), en bij iemand die voor je neus staat is مَنْ هٰذَا؟ (man haadhaa?) gewoner. **Laat dit nakijken** |
| هُوَ نَبِيل | hoewa nabiel | het is Nabil! | de zusjes | W, het eerste woord (`woorden.tsv`), en zijn naam (`namen.tsv`), letterlijk "hij is Nabil": het antwoord op مَنْ هُوَ؟ |
| مَنْ أَنْتُمْ؟ | man antoem? | wie zijn jullie? | de tuinman | W, de twee woorden (`woorden.tsv`). أَنْتُمْ zeg je tegen drie of meer, als er een jongen of een man bij is, of als je dat niet weet: hier staan de drie zusjes, Stip en jij. Tegen alleen meisjes is het أَنْتُنَّ (antoenna). In oude verhalen vraagt men het een groep precies zo, en het antwoord begint met نَحْنُ (ar.wikipedia.org). Alleen is het kortaf: laat er bij bezoek dus een groet op volgen (أَهْلًا وَسَهْلًا). Goed om te weten: geblaft is het een beroemde zin uit een toespraak van de leider van Libie in 2011, waar nog steeds grappen over zijn. Dus nieuwsgierig en vriendelijk, nooit boos |
| نَحْنُ هُنَا | nahnoe hoenaa | wij zijn hier! | de zusjes | W, de twee woorden (`woorden.tsv`); het is أَنَا هُنَا van Rana, maar nu met zijn allen |
| صَبَاحُ الْخَيْر | sabaahoe l-chajr | goedemorgen | Nabil; Baba, in verhaal 4; de bakker, in verhaal 5 | W: "good morning"; op de bladzijde van خَيْر staat hij met deze klinkers. De ح mag ook een a krijgen (صَبَاحَ الْخَيْر); de taalrubriek van Al Jazeera (learning.aljazeera.net, "vraag het de leraar") noemt de oe beter als je het zelf zegt. In het echt laten de meesten die klinker weg: sabaah el-cheer |
| تُصْبِحُونَ عَلَى خَيْر | toesbihoena 'alaa chajr | welterusten, goedenacht | Baba | W: "good night", letterlijk "word wakker in het goede". Dit is de vorm voor een groep met een jongen of een man erbij, of als je dat niet weet: Baba zegt het tegen iedereen. Tegen een jongen تُصْبِحُ, tegen een meisje تُصْبِحِينَ, tegen alleen meisjes تُصْبِحْنَ, tegen twee تُصْبِحَانِ |
| وَأَنْتُمْ بِخَيْر | wa'antoem bichajr | jullie ook | de zusjes | letterlijk "en jullie in het goede": een antwoord op تُصْبِحُونَ عَلَى خَيْر. Een lijstje met zinnen (almthali.com, 36991) geeft het precies zo, voor een groep; andere geven وَأَنْتَ بِخَيْر, voor een. Het gewoonste antwoord is وَأَنْتُمْ مِنْ أَهْلِهِ (wa'antoem min ahlihi; tahniia.com), met أَهْلِ الْخَيْر voluit: dat is lang, en het kind hoort er het woord niet zo goed in terug |
| يَا نَاس | jaa naas | hee, mensen! | de haan, in verhaal 3 | W, de twee woorden (`woorden.tsv`): يَا om te roepen, نَاس mensen. In het echt roept men het ook als je iets niet kunt geloven (E) |
| مَنْ أَنْتَ؟ | man anta? | wie ben jij? | de leeuw, in verhaal 3; de beer, in verhaal 4 | W, de twee woorden (`woorden.tsv`). Zo vraag je het aan een jongen of een man, of als je niet weet wie er staat; tegen een meisje is het مَنْ أَنْتِ؟ (man anti?). Zacht en nieuwsgierig |
| مَنْ أَنْتِ؟ | man anti? | wie ben jij? | de leeuw, in verhaal 3; de beer, in verhaal 4; de lampwachter, tegen Stip, in verhaal 7 | W, de twee woorden (`woorden.tsv`). Hij zegt het tegen een kind dat in hoofdstukje 14 het laatste streepje onder zette. Zo vraag je het aan een meisje of een vrouw: alleen het laatste streepje is anders. Net zo zacht en nieuwsgierig als مَنْ أَنْتَ؟ |
| سَلَام | salaam | hallo, en ook: dag | de leeuw, in verhaal 3 | W (`woorden.tsv`); in Marokko gewoon "hoi" (P, zie hieronder bij السَّلَامُ عَلَيْكُمْ). Dat hij het ook zegt als je weggaat is E. **Laat dit nakijken** |
| أَنَا أَسَد | anaa asad | ik ben een leeuw | de leeuw, in verhaal 3 | W, de twee woorden (`woorden.tsv`) |
| أَنَا دِيك | anaa diek | ik ben een haan | de haan, in verhaal 3 | W, de twee woorden (`woorden.tsv`) |
| أَنَا نَبِيل | anaa nabiel | ik ben Nabil | Nabil, in verhaal 3 | W, het eerste woord (`woorden.tsv`), en zijn naam (`namen.tsv`) |
| تَمْر | tamr | dadels! | de haan, in verhaal 3 | W (`woorden.tsv`) |
| وَسَمَك | wasamak | en vis! | de haan, in verhaal 3 | W, de twee woorden (`woorden.tsv`): وَ schrijf je vast aan het woord erna. Na تَمْر hoort er een adem tussen: aan elkaar zou het tamr*oen* wasamak zijn |
| صَبَاحُ النُّور | sabaahoe n-noer | goedemorgen (als antwoord) | Nabil, in verhaal 4 | W: "the answer" bij صَبَاح الْخَيْر. Letterlijk "morgen van licht": نُور leest het kind sinds verhaal 2 zelf |
| وَأَنْتَ؟ | wa'anta? | en jij? | de wasbeer, in verhaal 4 | W, de twee woorden (`woorden.tsv`): وَ schrijf je vast aan het woord erna. Dat je het zo los als vraag zegt is E. **Laat dit nakijken** |
| وَأَنْتِ؟ | wa'anti? | en jij? | de wasbeer, in verhaal 4 | W, de twee woorden (`woorden.tsv`): hetzelfde, tegen een meisje of een vrouw |
| لَذِيذ | ladhiedh | lekker! | Nabil, in verhaal 5 | W (`woorden.tsv`). Dat je het zo los roept is E |
| أَيْنَ أَنَا؟ | ajna anaa? | waar ben ik? | de goudsmid, in verhaal 5 | W, de twee woorden (`woorden.tsv`). Staat zo, met klinkertekens, in de tekst van een kinderboek over een verdwaald kuiken (أين بيتي؟, thereaderchild.com) |
| مَاذَا؟ | maadhaa? | wat?! | de goudsmid, in verhaal 5 | W (`woorden.tsv`), als vraag. Dat je het roept als je iets niet kunt geloven is E. **Laat dit nakijken** |
| مَنَارَة | manaara | vuurtoren: de naam van de stad | Baba, in verhaal 5; de berg, heel ver weg, in verhaal 6 | W (`woorden.tsv`) |
| أَنَا حَارِس | anaa haaris | ik ben de wachter | de lampwachter, in verhaal 7 | W, de twee woorden: أَنَا (`woorden.tsv`), en حَارِس (wie ergens op past; ook een keeper). Zonder lidwoord, zoals أَنَا دِيك. **Laat dit nakijken** |
| ضَوْء | daw' | licht | de lampwachter, als de lamp aangaat, in verhaal 7 | W (`woorden.tsv`) |
| تُصْبِحُونَ | toesbihoena | het begin van welterusten | Baba, half in slaap, in verhaal 7 | zie تُصْبِحُونَ عَلَى خَيْر hierboven. Los betekent het niets af: letterlijk "jullie worden wakker". Het staat ook op het eerste van de drie plankjes boven de haven, en dat leest het kind: daarom kent `spel.py` het als leeswoord (`UIT_EEN_GROET`). عَلَى خَيْر op de andere twee zijn twee gewone woorden uit `woorden.tsv` |
| وَأَنْتَ بِخَيْر | wa'anta bichajr | jij ook | Baba, terug tegen het kind, in verhaal 7 | lijstjes met antwoorden op تُصْبِحُ عَلَى خَيْر (mosoah.com, fekera.com), en een antwoord op hinative.com (22058654). Gewoner tegen wie je na staat is وَأَنْتَ مِنْ أَهْلِهِ. **Laat dit nakijken** |
| وَأَنْتِ بِخَيْر | wa'anti bichajr | jij ook | Baba, als het kind *anti* koos, in verhaal 7 | hetzelfde tegen een meisje; met klinkers is deze vorm nergens gevonden, hij volgt uit أَنْتِ |

## Twaalf om te gebruiken

| woord | zeg | in het echt | betekenis | waar gewoon | bron |
|---|---|---|---|---|---|
| مَرْحَبًا | marhaban | marhaba | hallo | Syrie en Irak: hallo. Marokko: vooral "welkom". Overal begrepen. Met de n is het deftig. | W, O, P |
| أَهْلًا (وَسَهْلًا) | ahlan (wasahlan) | ahla (oe sahla) | hoi; met het tweede stuk: welkom | Syrie en Irak heel gewoon. Marokko begrijpt het, maar zegt zelf eerder marhba. | W, O, P |
| شُكْرًا | sjoekran | sjoekran | dank je | overal, ook in het echt met de n | W, O, P |
| عَفْوًا | 'afwan | 'afwan | graag gedaan; ook: pardon | Syrie en Irak gewoon; in Marokko wat deftig | W (Standaard en Levant); Irak en Marokko E |
| تَعَالَ | ta'aala | ta'aal | kom! (tegen een jongen) | Syrie en Irak gewoon, in Syrie vaak kort: ta'a. Marokko zegt adjie, maar begrijpt ta'aal. Tegen een meisje ta'aali, tegen meer kinderen ta'aaloe. | W; Marokko P; Irak E |
| شُوف | sjoef | sjoef | kijk! | spreektaal, in alle drie de landen; niet in boeken. Tegen een meisje sjoefi. In Egypte zegt men boss. | W (het werkwoord, ook Marokkaans en Iraaks), P |
| هَيَّا | hajjaa | hajja | kom op, we gaan! | deftig: uit boeken en tekenfilms. Overal begrepen, bijna niemand zegt het thuis. | W; "tekenfilms" E |
| بْرَافُو | braafoe | bravo | goed zo! | leenwoord, overal bekend en begrepen | W; Marokko P; Irak E |
| مُمْتَاز | moemtaaz | moemtaaz | uitstekend! | schoolwoord, dat zegt de juf; overal begrepen | W; "juf" E |
| صَبَاحُ الْخَيْر | sabaahoe l-chajr | sabaah el-cheer; Marokko sbah el-chier | goedemorgen | overal | W, O (zie "In het spel") |
| مَعَ السَّلَامَة | ma'a as-salaama | ma'assalaame | dag! (tegen wie weggaat) | Syrie en Irak gewoon; in Marokko besslaama. Overal begrepen. Letterlijk "met veiligheid". | W, O, P |
| بِالْهَنَاءِ وَالشِّفَاء | bil-hanaa'i wasj-sjifaa' | bil-hana wisj-sjifa | eet smakelijk | in deze vorm deftig, in Egypte en Libanon ook thuis. Overal te begrijpen, maar in Marokko, Syrie en Irak zegt men zelf iets anders (zie hieronder). | W, O |

**De vijf veiligste** om mee te beginnen: marhaba, sjoekran, sjoef, bravo en ma'assalaame. Je hoort ze echt, en je snapt ze uit wat er gebeurt.

**Kies een manier van praten en blijf erbij.** Iemand die sjoef zegt (spreektaal) zegt ook marhaba, zonder n. Iemand die hajja zegt (boekentaal) zegt marhaban. Door elkaar klinkt gek.

**Hoera:** daar is geen woord voor dat overal gewoon is. Gebruik bravo, of een juichgeluid zonder woord. يَاي (jaaj) is alleen in de Levant (Syrie, Libanon, Jordanie en de Palestijnse gebieden) opgetekend (W).

## Alleen in een streek, of liever niet

| woord | betekenis | waarom niet zomaar |
|---|---|---|
| بِالْعَافِيَة (bil-'aafieja) | eet smakelijk (Irak, Golf) | **niet doen:** عافية is in Marokko het gewone woord voor vuur (W). Daar klinkt het dus vreemd, volgens sommigen zelfs als een verwensing (een weblog; anderen spreken dat tegen). |
| صَحْتَيْن (sahtajn, in het echt sahteen) | eet smakelijk (Syrie, Libanon) | alleen in de Levant (W) |
| بِالصِّحَّة (in het echt bssahha) | eet smakelijk (Marokko) | alleen in Noord-Afrika zo gezegd (O, P). Een figuur die uit Marokko komt kan dit goed zeggen. |
| أَجِي (adjie) | kom! (Marokko) | alleen in Marokko en omgeving (P) |
| هَلَا (hala) | hoi (Irak, Golf) | in Marokko niet gewoon (P; Marokko E) |
| نَحْنُ بَنَات (nahnoe banaat) | wij zijn meisjes | er is niets mis met de zin, maar zo begint een beroemd strijdlied uit de tijd van de profeet (نَحْنُ بَنَاتُ طَارِق), dat vrouwen met zijn allen zongen. Wie erop zoekt vindt bijna alleen dat lied (op de Arabische Wikipedia 9 van de 11 keer). Roepen drie zusjes het in koor, dan denkt een ouder daaraan |
| أُنْظُرْ (oenzoer) | kijk! | alleen boekentaal; niemand roept dit |
| أَحْسَنْتَ (ahsanta) | goed gedaan (tegen een jongen) | schooltaal, wat deftig; tegen een meisje ahsanti |
| يَلَّا (jalla) | kom op! | heel gewoon in alle drie de landen en elk kind kent het, maar het komt van "o God" (E). De meeste mensen horen dat er niet meer in. Wie elk geloof eruit wil houden neemt hajja. |
| مَبْرُوك (mabroek) | gefeliciteerd | overal gewoon, maar het betekent letterlijk "gezegend", en het antwoord noemt God (W, P) |
| السَّلَامُ عَلَيْكُمْ | vrede zij met jullie | de gewoonste groet van allemaal, maar voor veel mensen hoort hij bij de islam. Kort سَلَام (salaam) is lichter en in Marokko gewoon "hoi" (P). |

## Namen: betekenen ze ergens iets vervelends?

Gekeken bij Standaardarabisch, de streektalen, Turks, Tarifit, Tashelhit, Kabylisch en Midden-Atlas-Tamazight op Wiktionary, in de lijsten met grove en scheldende woorden daar, en in een Tamazight-Frans woordenboek (Amaniss, 2014). Voor het Berbers zijn die lijsten heel kort of leeg: niets vinden is daar geen bewijs.

| naam | oordeel | wat er gevonden is |
|---|---|---|
| **Rana** رَنَا | goed | Gewone meisjesnaam; als werkwoord "hij keek lang naar iets" (W). In het Turks ook een meisjesnaam, "mooi". In het Berbers niets gevonden. In het Spaans is het "kikker". |
| **Noera** نُورَا / نُورَة | goed | Gewone meisjesnaam, bij "licht". نُورَة is ook kalkpleister (W). Turks nura: "naar het licht". In het Tarifit is nura een vorm van het werkwoord "schrijven" (W). Let op: zonder klinkertekens is نور (licht) ook نَوَر, een woord voor zigeuners en zwervers (W). Zet dus altijd de tekens erbij. |
| **Yara** يَارَا | goed, met een kanttekening | Gewone meisjesnaam in het Arabisch (W). **In het Turks en Azerbeidzjaans is yara het gewone woord voor "wond"** (W): niet grof, wel sneu voor een Turks kind. Met een k erachter is het een grof Turks woord (W), dus laat er nooit een losse k op volgen. In het Berbers niets naars; "schrijven" is in het Tashelhit ara (W). |
| **Baba** بَابَا | goed | "Papa" in het Arabisch, Turks, Kabylisch en Tarifit (W): bijna elk kind kent het. Ook "paus". In Turkse straattaal ook maffiabaas en piemel (W), maar de gewone betekenis is zo sterk dat niemand daar bij een vader aan denkt (E). Het is wel een aanspreekvorm en geen echte naam. |
| **Nabil** نَبِيل | goed | Gewone jongensnaam, "edel" (W). In Turks en Berbers niets gevonden. |
| **Baab** بَاب | goed | "Deur", ook in de streektalen, zoals het Marokkaans (W); in boeken ook "hoofdstuk". In het Kabylisch en het Marokkaanse Berbers is bab "eigenaar, baas van", soms ook gezegd van God. In het Noord-Koerdisch is bab "vader" (W). "De Bab" is ook de titel van de stichter van een geloof uit Iran in de negentiende eeuw (E): dat kom je tegen als je de naam opzoekt. |
| **Stip** | goed | In geen van deze talen gevonden, ook niet als stib of istib, zoals een Arabischspreker het zou kunnen zeggen (het Arabisch heeft geen p en begint niet graag met twee medeklinkers). Een oud en zeldzaam boekenwoord, اِسْت (ist), betekent achterwerk (W); dat kent bijna niemand en het klinkt anders. |

Vindt iemand Yara toch jammer: Lina, Salma en Dina zijn ook namen die in veel landen gewoon zijn (E, nog niet nagekeken).

## Bronnen
en.wiktionary.org (de bladzijden van de woorden zelf). omniglot.com, bladzijden "hello", "welcome", "thank you", "good morning", "goodbye", "bon appetit", "please". Marokko: en.wikivoyage.org (Moroccan Arabic phrasebook), darija.io, darijamarocain.com, dailydarija.com. Libanon en Syrie: en.wikivoyage.org (Lebanese Arabic phrasebook), openarabic.org, speaksyrian.com. Irak: parallel-arabic.com, qvyshift.com. Berbers: dictionnaire-kabyle.com en A. Amaniss, Dictionnaire Tamazight-Francais (2014). Turks: wat kranten over de naam Rana schrijven, met verwijzing naar het woordenboek van namen van de TDK. De gidsjes zijn van taalsites, geen wetenschap.
