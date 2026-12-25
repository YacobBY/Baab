# Nagekeken op 23 december 2026

## Hoe
- Eerst alle 349 woorden blind: betekenis en klinkertekens uit eigen kennis (`blind.tsv`), pas daarna naast de lijst gelegd.
- Alle 349 naast een tweede, losse bron: het woordenboek van Buckwalter (pakket pyaramorph 0.2). 337 staan er met dezelfde klinkers in. De andere 12: بُنِّيّ بَنَات بِطِّيخ ثُلُث ذَقَن صَبَّار ضِفْدَع ظُفْر عُنُق غَدًا قُبَّعَة مَامَا. Een deel mist daar, een deel staat er met een andere toegestane klinker (بَطِّيخ, ثُلْث, ذَقْن, ضَفْدَع, عُنْق) of is alleen anders ingedeeld (غَدًا). Wiktionary geeft ze zoals in de lijst.
- 40 bronbladzijden vers opgehaald en bekeken: 40 van 40 goed, en gelijk aan wat bewaard was. Alle 349 adressen wijzen naar het goede woord.
- Alle 22 puntjesgroepjes getekend zonder klinkertekens en op het oog vergeleken: overal dezelfde romp.

Klinkertekens of betekenissen die echt fout waren: geen.

## Veranderd in de woorden (via `kandidaten.tsv`)
| woord | was | is | waarom |
|---|---|---|---|
| كَعْك | koek | eruit | ondertitel ka'k leest als kak |
| نَاي | rietfluit | eruit | ondertitel naaj klinkt als naai |
| سَمَكَة, نَحْلَة | - | erbij: vis, bij | zo staan ze in kinderboeken bij een plaatje van een |
| خِيَار | komkommer | komkommers | verzamelwoord |
| لَيْمُون | citroen | citroenen | verzamelwoord |
| بِطِّيخ | watermeloen | watermeloenen | verzamelwoord |
| يَقْطِين | pompoen | pompoenen | soortnaam, zoals de andere vruchten |
| نَبْت | plantje, gewas | jonge plantjes, gewas | geen woord voor een plantje; dat is نَبْتَة |
| حِذَاء | schoen | schoen, schoenen | wordt ook voor het paar gebruikt |
| وَاحِد | een | een (1) | het getal, niet het lidwoord |
| غِطَاء, وَرَق | dek; blaadjes | deken; bladeren | duidelijker Nederlands |

Opmerking erbij (dubbele betekenis, streektaal, of een ander enkelvoud): حُوت لَيْمُون بِطِّيخ عَجَلَة جَوْز كَفّ شَوْكَة جُبْن ذَقَن مَا حُرُوف نَبْت نَسْر حَرَس خَيْل يَمَام حَمَل ثَلْج صَدَف بُرْج.

## Fouten in de scripts, hersteld
`arabisch.py`
1. وَلِلْبَيْت, وَبِالْبَيْت (twee stukjes voor het lidwoord): geen streepje, en onterecht "klinkerteken mist".
2. الَّذِي, الَّتِي: ondertitel "lladhie", nu "alladhie"; onterecht "mist".
3. لِلَّيْل: "lillajl", nu "lil-lajl".
4. الْآن: "al-'aan", nu "al-aan", net als al-asad.
5. عَلَىٰ met klein alifje: "'alaaa", nu "'alaa".
6. وَاسْم, فَاسْتَمَعَ: "waasm", "faastama'a", nu "wasm", "fastama'a". بِاسْم en الِاسْم: onterecht "mist", en الِاسْم werd "lism", nu "al-ism".
7. Een leesteken aan het woord (الْبَيْت؟) maakte het lidwoord stuk.
8. Lam-alif als een los teken (uit een pdf) werd niet als twee letters gezien.
9. أِ aan het begin (hoort إِ te zijn) werd niet gemeld.

`volgorde.py`
10. Letters aan elkaar ("اب در"): "اب" werd zonder melding geslikt en telde nergens mee. Spaties hoeven nu niet meer.
11. `--begin` met أ liep vast; met vijf letters schoven de stappen op. Nu een duidelijke melding.

`puntjes.py`
12. "zelfde klinkers: ja" bij ذَهَب / ذَهَبَ, عَسَل / غَسَلَ, تَحْتَ / يَخْت, أَيْنَ / عَيْن: nu "op de laatste na".

`maak.py`
13. De keuring op nare Nederlandse woorden sloeg ka'k over door het streepje erin. Die telt nu niet mee, en naaj staat in de lijst.

Elf tests erbij in `arabisch_proef.py`: 32 van 32 goed.

## Blijft twijfel
- Geen moedertaalspreker heeft gekeken. Vooral grof of dubbelzinnig in Algerije, Irak en de Golf is niet bewezen schoon.
- نَمِر en نَسْر: het woordenboek zegt luipaard en gier, kinderboeken vaak tijger en arend.
- حُوت is in Marokko en Libie gewoon vis; لَيْمُون in Marokko en Libanon ook sinaasappels.
- Veel verzamelwoorden: bij een plaatje van een appel verwacht een kind تُفَّاحَة en niet تُفَّاح. Teken er steeds meer.
- حُرُوف krijgt als ondertitel hoeroef; een grote broer leest daar iets in.
- مِائَة (honderd, oude spelling) meldt `mist` nog als fout; schrijf مِئَة.
- قُوَّة wordt qoewa met een w, zoals hadieja met een j. Dat is een keuze.

## Later erbij: 55 woorden (23 december 2026)
Opgezocht op Wiktionary en naast Buckwalter gelegd, op dezelfde manier als de eerste 349. Niet blind nagekeken, dus `blind.tsv` gaat alleen over de eerste lijst.
- 54 van de 55 staan met dezelfde klinkers bij Buckwalter. Alleen ضَحِك (gelach) staat daar als ضَحْك; allebei is goed.
- بَطَاطَا: Buckwalter zegt alleen "zoete aardappel", Wiktionary ook gewone aardappel. Zo wordt het in Marokko en Syrie gezegd.
- فِلْفِل: het voorstel was فُلْفُل. Dat wordt veel gezegd, maar beide woordenboeken geven فِلْفِل als gewone vorm.
- بِطْرِيق: het voorstel was بَطْرِيق; het woordenboek heeft een i vooraan.
- `grof.txt` kreeg er drie bij die met deze woorden kunnen ontstaan: كسك, شر, جبار.

## Later erbij: tien kleine woorden (25 december 2026)
وَ, اِسْم, أَوْ, خَيْر, مَاذَا, جَاءَ, إِلَى, نَاس, أَنْتُمْ en أَنْتِ. Opgezocht op Wiktionary en naast Buckwalter gelegd, zoals de vorige keer: alle tien staan in allebei met dezelfde klinkers en dezelfde betekenis. Niet blind nagekeken.
- خَيْر heeft precies de romp van خُبْز (brood), حِبْر (inkt) en خَبَر (nieuws): vier woorden uit de bank op een romp, en van de 30 uitkomsten staat er geen in `grof.txt`.
- أَنْتُمْ is voor drie of meer met een jongen of een man erbij, of als je het niet weet. Voor alleen meisjes is het أَنْتُنَّ, voor twee أَنْتُمَا.
- اِسْم begint met een Alif zonder vogeltje: na een ander woord valt zijn i weg. Los klinkt hij gewoon.
- De groeten die erbij kwamen staan in `GROETEN.md`, met hun bron.
