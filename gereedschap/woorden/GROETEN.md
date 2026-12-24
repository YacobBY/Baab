# Groeten, uitroepen en namen

Om te laten **horen**, niet om te lezen: de meeste zijn te lang of hebben letters die nog niet aan de beurt zijn. "Zeg" komt uit `arabisch.py`; "in het echt" is hoe mensen het op straat zeggen. Bij "bron" staat W voor en.wiktionary.org (de bladzijde van dat woord), O voor omniglot.com (lijstjes met zinnen per streek), P voor een taalgidsje van die streek. E is eigen kennis, zonder bron.

**Nog doen:** laat iemand uit Marokko, iemand uit Syrie en iemand uit Irak deze lijst hardop voorlezen en zeggen wat raar klinkt. Dat is hier niet gebeurd.

## In het spel

Wat de dieren in het Arabisch zeggen (`docs/VERHAAL.md`, en vanaf de tuinman `docs/VERHAAL-2.md`). Het kind hoort het, en hoeft het niet te lezen. **`spel.py` leest deze tabel** en maakt er `groeten` van in `spel/kern/woorden.json`; het stopt als er een klinkerteken mist, of als "zeg" niet is wat `arabisch.py` ervan maakt. Elk dier zegt ze met een stem die op zijn eigen stem lijkt, uit de computer (`spel/stem/ar/HERKOMST.md`), en in de ballon staat hoe je het zegt.

| woord | zeg | betekenis | wie zegt het | bron |
|---|---|---|---|---|
| مَرْحَبًا | marhaban | hallo | Nabil, Baba, de zusjes | W, O, P (zie hieronder) |
| آسِف | aasif | sorry | Nabil | W: "sorry", ook zo in Egypte, Syrie, Libanon en het westen van Saoedi-Arabie. Zo zegt een man of een jongen het; een vrouw zegt آسِفَة (aasifa) |
| شُكْرًا | sjoekran | dank je | Nabil, de zusjes | W, O, P (zie hieronder) |
| يَا سَلَام | jaa salaam | tjonge! | Baba | arabic.desert-sky.net (lijstje met Egyptisch): "Wow!", een uitroep van verbazing, letterlijk "o vrede". Op Wiktionary staat hij niet. **Laat dit nakijken:** as-Salaam (de vrede) is ook een van de namen van God, en een site over geloof zegt dat de uitroep daarvandaan komt. Klinkt hij voor sommige mensen als bidden, neem dan een andere |
| أَنَا هُنَا | anaa hoenaa | ik ben hier! | Rana | W, de twee woorden (`woorden.tsv`) |
| يَا بَابَا | jaa baabaa | papa! | Rana, de zusjes | W, de twee woorden: يَا om iemand te roepen (`woorden.tsv`) |
| هَيَّا | hajjaa | kom op! | Rana, de zusjes | W (zie hieronder) |
| لَا | laa | nee | Rana, de zusjes | W (`woorden.tsv`) |
| أَنَا رَنَا | anaa ranaa | ik ben Rana | Rana | W, het eerste woord (`woorden.tsv`), en haar naam (`namen.tsv`) |
| أَهْلًا وَسَهْلًا | ahlan wasahlan | welkom | de tuinman | W, O, P (zie hieronder, bij أَهْلًا) |
| أَنَا نُورَا | anaa noeraa | ik ben Noera | Noera | W, het eerste woord (`woorden.tsv`), en haar naam (`namen.tsv`) |
| أَنَا يَارَا | anaa jaaraa | ik ben Yara | Yara | W, het eerste woord (`woorden.tsv`), en haar naam (`namen.tsv`) |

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
| صَبَاح الْخَيْر | sabaah al-chajr | sabaah el-cheer; Marokko sbah el-chier | goedemorgen | overal | W, O |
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
