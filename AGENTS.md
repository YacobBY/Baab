# Werken aan Baab

**Er wordt nog niets gebouwd.** De eigenaar geeft zelf het startsignaal, in de thread waarin het gebeurt. Heeft hij dat in jouw thread nog niet duidelijk gedaan, wacht dan. (Haal deze alinea weg zodra het begonnen is.)

## Lees, in deze volgorde
1. `OVERDRACHT.md` (staat niet in git): waar je begint, wat er klaarligt, en hoe de eigenaar graag werkt.
2. `docs/VERHAAL.md`: het eerste verhaal, helemaal uitgeschreven. Begin hier als je wilt weten hoe het spel voelt.
3. `docs/ONTWERP.md`: wat een kind leert, en alle regels. `docs/SEIZOEN.md`: waar het heen gaat.
4. `docs/TECHNIEK.md`: wat er al uitgeprobeerd en gemeten is. `docs/LENEN.md`: wat je uit Leesspel meeneemt en wat niet.

Spreken twee documenten elkaar tegen, dan gaat het verhaal voor waar het om zinnen en volgorde gaat, en het ontwerp voor waar het om regels gaat. Maak ze daarna weer gelijk.

## Wat vaststaat
- Voor kinderen in groep 3 (6 en 7 jaar) in Nederland die nog geen Arabische letter kennen. Een kind speelt alleen en kan geen uitleg lezen: die wordt gezegd of getoond.
- Letters eerst: herkennen, zeggen en schrijven. Daarna korte woorden. Schrijven met je vinger is het hart van het spel.
- Onder het Arabisch staat in Latijnse letters hoe je het zegt.
- Verder komen gaat door te schrijven en hardop te lezen. **Nooit door het goede antwoord aan te tikken.** Tikken is voor rondlopen, pakken en hulp.
- Tik je op een woord, dan lichten eerst de letters een voor een op en hoor je hun naam. Dan de stukjes, dan het hele woord.
- Nooit straffen, nooit een kruis, nooit zeggen of tonen dat iets fout was. Geen klok, levens of punten. Vergevend, en nooit vastzitten.
- Mist er iets in een verhaal, dan is het in dat verhaal te vinden. Een hint zegt waar, of bij wie. Niet wat.
- Staande telefoon en tablet eerst. Rustige beelden: hoogstens twee dieren naast jou en Stip, slank en niet te groot. Geen varkens.
- Werkt zonder internet, zonder account, en geen opname van een kind verlaat het toestel.
- Warm en van nu, voor elk kind dat Arabisch wil leren. Geen clichés, geen heilige teksten in een spelletje, letters liggen niet op de grond om op te trappen, en niets heet toveren of een spreuk.

## Arabisch
- Fouten hier leert een kind verkeerd aan. Elk leeswoord staat in `gereedschap/woorden/woorden.tsv`, een naam in `namen.tsv`, een groet in `GROETEN.md`. Staat het er niet, zoek het dan eerst op en zet het erbij, met bron.
- Elk leeswoord heeft alle klinkertekens, en alleen letters en tekens die al aan de beurt zijn geweest. `volgorde.py` weet welke letters; welke tekens al geweest zijn moet er nog bij.
- De Latijnse regel komt altijd uit `arabisch.py`, nooit uit het hoofd.
- Kiest een kind zelf de puntjes, dan mag elke uitkomst gezien worden: `puntjes.py --gevaar` en `--uit`. `grof.txt` en `WEGGELATEN.md` zijn er voor de toets en komen nooit in het spel zelf.
- Online, of naar kinderen buiten de eigen kring van de eigenaar, gaat er niets voor iemand die van huis uit Arabisch spreekt de letters, de woorden en de stemmen heeft nagelopen.

## Veilig
- Geen namen van mensen, mailadressen, paden of machinenamen in code, teksten of verzoeken naar buiten.
- Opnames van kinderen komen nooit in git en gaan nergens heen.
- Er wordt niets openbaar gezet voor de eigenaar daar ja op zei.
