# Beeld maken

Al het beeld van het spel is pixelwerk dat uit code komt. `bak.sh` tekent het, met Godot en zonder scherm, en zet het in `spel/`. `keur.sh` doet dat ook, kijkt het na, en maakt een vel om te
bekijken. Nodig: Godot 4.7.2 en Node. Het gereedschap komt uit Leesspel; hier staat alleen wat Baab ervan gebruikt.

## Wat er is, en waar het vandaan komt

| in `spel/` | wat | maken, vanuit `gereedschap/kunst` |
|---|---|---|
| `plekken/kade/` | de kade, overdag en 's nachts | `./keur.sh kade`; de bron is `gereedschap/kunst/plekken/kade/` |
| `plekken/dak/` | het dak van Baba, laat in de middag en 's nachts | `./keur.sh dak`; de bron is `gereedschap/kunst/plekken/dak/` |
| `plekken/tuinhuis/` | het tuinhuis op de heuvel, overdag en 's nachts | `./keur.sh tuinhuis`; de bron is `gereedschap/kunst/plekken/tuinhuis/`. `klimop.gd` tekent een dikke laag blad over elke vorm (`_laag`) |
| `plekken/plein/` | het plein, in de ochtend | `./keur.sh plein`; de bron is `gereedschap/kunst/plekken/plein/` |
| `plekken/tuin/` | de moerbeituin van verhaal 2, overdag | `./keur.sh tuin`; de bron is `gereedschap/kunst/plekken/tuin/`, en waar alles staat is `maten.gd` |
| `plekken/leeszaal/` | de leeszaal van verhaal 3, met de lampen aan; donker en middag legt het spel eroverheen | `./keur.sh leeszaal`; de bron is `gereedschap/kunst/plekken/leeszaal/`, en waar alles staat is `maten.gd`. De boekensteun volgt de streek van Laam (`kast.gd`) |
| `plekken/werkplaats/` | de werkplaats van Baba | `./keur.sh werkplaats`; de bron is `gereedschap/kunst/plekken/werkplaats/`. `vel.gd` in die map is een doek om dingen recht van voren te tekenen |
| `plekken/heuvel/` | de heuvel van verhaal 2, in de ochtend: de tuinmuur, de kas en de tak | `./keur.sh heuvel`; de bron is `gereedschap/kunst/plekken/heuvel/`. De worm in de bes volgt de streek van Waaw uit `spel/kern/letters.json` (`tak.gd`) |
| `plekken/grotetrap/` | de grote trap van verhaal 3, in de ochtend en 's nachts: de boekdeur, twee trappen met een lantaarn per tree, de wijzer en de kar | `./keur.sh grotetrap`; de bron is `gereedschap/kunst/plekken/grotetrap/`, en waar alles staat is `maten.gd`. `trappen.gd` rekent uit welke tree je op elk beeldpunt ziet, `vel.gd` is een doek in pixels van de plek |
| `plekken/markt/` | de markt van verhaal 3, midden op de dag, dicht en open | `./keur.sh markt`; de bron is `gereedschap/kunst/plekken/markt/`, en waar alles staat is `maten.gd`. De steelpan en Moenier de muis (`muis.gd`, ook in de leeszaal en de werkplaats) volgen de streken van Sien en Miem uit `spel/kern/letters.json` (`letters.gd`) |
| `plekken/strandpoort/` | de strandpoort van verhaal 4, op een hete ochtend, dicht en open | `./keur.sh strandpoort`; de bron is `gereedschap/kunst/plekken/strandpoort/`, en waar alles staat is `maten.gd`. De pan is die van de markt, wat kleiner (`pan.gd`), en de druppels hangen waar `letters.json` de lichtjes van Sjien heeft |
| `plekken/steiger/` | de steiger van verhaal 6 (27 en 28): de boot op haar blok en in het water, de paal, het tafeltje, de mand, en de grote kist | `./keur.sh steiger`; de bron is `gereedschap/kunst/plekken/steiger/`, en waar alles staat is `maten.gd`. De boot is die van `plekken/zee/boot.gd`, Moenier die van de markt |
| `plekken/strand/` | het strand van verhaal 4, laat in de middag | `./keur.sh strand`; de bron is `gereedschap/kunst/plekken/strand/`, en waar alles staat is `maten.gd`. De zoom om de ingang van de hut volgt de streek van Haa uit `letters.json` (`hut.gd`): verandert die, bak dan opnieuw en kijk `hut.vak` in `strand.json` na |
| `plekken/bakkerij/` | de bakkerij van verhaal 5, binnen, aan het eind van de middag | `./keur.sh bakkerij`; de bron is `gereedschap/kunst/plekken/bakkerij/`, en waar alles staat is `maten.gd`. Wat de kade in de nacht van verhaal 5 erbij krijgt staat in `plekken/kade/nacht5.gd` en `stadgoud.gd`, en komt in `dingen5` |
| `plekken/zee/` | de zee van verhaal 6, overdag en 's nachts, met de boot, de rots en de toren van dichtbij | `./keur.sh zee`; de bron is `gereedschap/kunst/plekken/zee/`, en waar alles ligt is `maten.gd`. `boot.gd` tekent de boot ook voor de steiger. Links en rechts past de zee aan zichzelf (`achter.gd`) |
| `plekken/rots/` | de rots onder de toren van verhaal 7, in de mist, en in een heldere nacht | `./keur.sh rots`; de bron is `gereedschap/kunst/plekken/rots/`, en waar alles staat is `maten.gd`. De stenen, de boot en de nachtlucht komen uit `plekken/zee/`; de lege mand is die van `kern/dieren/wachter@mand.gd`: verandert die, bak dan opnieuw |
| `plekken/lamp/` | de lamp boven in de toren van verhaal 7, met de hele stad en de zee eromheen: `avond.png` is het donker, `achter.png` hetzelfde in het licht van de lamp, en het spel laat daar een baan van zien | `./keur.sh lamp` (geen uitgang en vier grapjes: dat hoort zo); de bron is `gereedschap/kunst/plekken/lamp/`, en waar alles staat is `maten.gd`. De huizen zijn die van het dak (`stad.gd`) |
| `plekken/zeepoort/` | de zeepoort van verhaal 6, op een koude ochtend, dicht en open | `./keur.sh zeepoort`; de bron is `gereedschap/kunst/plekken/zeepoort/`, en waar alles staat is `maten.gd`. De koperen haak volgt de streek van de diepe Haa uit `letters.json` (`poort.gd`): verandert die, bak dan opnieuw. Wat het plein in de avond van verhaal 6 erbij krijgt staat in `plekken/plein/avond6.gd` (en `avond.png`), en de kade in de nacht in `plekken/kade/nacht6.gd` |
| `plekken/winkeltje/` | het winkeltje van verhaal 4, overdag in de schaduw van een doek | `./keur.sh winkeltje`; de bron is `gereedschap/kunst/plekken/winkeltje/`, en waar alles staat is `maten.gd`. De goot in de knikkerbaan is de streek van Raa uit `letters.json`, en het gaatje het lichtje van Zaaj (`baan.gd`) |
| `plekken/brug/` | de brug van verhaal 5, vroeg in de ochtend, omhoog en omlaag, en de bel van dichtbij | `./keur.sh brug`; de bron is `gereedschap/kunst/plekken/brug/`, en waar alles staat is `maten.gd`. De bel van dichtbij (`groot.gd`) volgt de streek van Djiem uit `letters.json` |
| `plekken/berg/` | de top van de berg van verhaal 5, met de stad van boven | `./keur.sh berg`; de bron is `gereedschap/kunst/plekken/berg/`, en waar alles staat is `maten.gd`. De huizen zijn die van het dak (`stad.gd`), en de bel is die van `plekken/brug/groot.gd`, wat kleiner |
| `plekken/beerhut/` | het hutje van de beer van verhaal 4, van binnen: schemerig, met strepen zon door de kieren | `./keur.sh beerhut`; de bron is `gereedschap/kunst/plekken/beerhut/`, en waar alles staat is `maten.gd`. Het bakje ijs volgt de streek van Thaa uit `letters.json` (`spul.gd`) |
| `plekken/bakker/` | voor de bakker van verhaal 5, bij dag; de nacht en de ochtend tekent het spel eroverheen (`spel/plekken/bakker/dageraad.gd`) | `./keur.sh bakker`; de bron is `gereedschap/kunst/plekken/bakker/`, en waar alles staat is `maten.gd`. De slapende bakker (`bakker@slaap`) staat op `SLAAPT`, en het bolletje deeg valt op `KOP`: verandert Chaa in `letters.json`, kijk die twee dan na |
| `plekken/trapgat/` `plekken/lampdeur/` | de toren van binnen (verhaal 7): het trapgat voor twee verdiepingen, en de laatste trap met de deur van de lamp | `./keur.sh trapgat`, `./keur.sh lampdeur`; de bronnen zijn `plekken/trapgat/` en `plekken/lampdeur/`, en waar alles staat is `maten.gd`. De muur, de vloer en de borden van allebei tekent `trapgat/toren.gd`. Sabir en de trommel komen uit `spel/beeld/dieren/`: verandert daar iets, bak dan allebei opnieuw |
| `beeld/licht22.*` `beeld/licht24.*` | de plaatjes van licht van hoofdstukje 32 (een regenwolk, een kat) en 34 (een kwast met een streep, een pijl omhoog, een gouden puntje) | `./bak.sh licht22`, `./bak.sh licht24` |
| `beeld/titel.*` | het beginscherm: de deur dicht, op een kier en open, en de raampjes | `./bak.sh titel` (`beeld1/voordeur.gd` en `raampje.gd`) |
| `beeld/kijkje.*` | het plein zoals je het door de poort ziet: een foto van het echte plein, in het spel zelf gemaakt, met de muur erboven | `./bak.sh kijkje` (na elke verandering aan `plekken/plein/` of aan Nabil) |
| `beeld/licht.*` | de plaatjes van licht: een deur, een slagtand, een vlam, en de gezichten van Rana en Baba (naar hun portret: verandert dat, teken het dan hier ook) | `./bak.sh licht` |
| `beeld/licht2.*` | de plaatjes van licht van verhaal 2: moerbeien, drie meisjes, planten, een huis, een hand, Noera, Yara, post en een lantaarn (Noera en Yara naar hun portret) | `./bak.sh licht2` (`onderdelen/licht2.gd`; het tekenen zelf doet `licht.gd`) |
| `beeld/licht3.*` | de plaatjes van licht bij de grote trap: een boek, de pijl van de wijzer naar elke kant, twee pijlen, en een bed | `./bak.sh licht3` (`onderdelen/licht3.gd`) |
| `beeld/licht5.*` | de plaatjes van licht van de markt: een zon, een luipaard, een tak dadels en drie vissen | `./bak.sh licht5` (`onderdelen/licht5.gd`) |
| `beeld/licht6.*` | de plaatjes van licht van de strandpoort: een glas thee, en een heel grote zon | `./bak.sh licht6` (`onderdelen/licht6.gd`) |
| `beeld/licht9.*`, `beeld/bootjes9.*` | de plaatjes van licht van het strand en de nacht erna (kleren, een hand, hij, zij, een kater, golfjes), en de bootjes met een parasol en een wasmand | `./bak.sh licht9`, `./bak.sh bootjes9` |
| `beeld/licht25.*` `beeld/bootjes25.*` | van licht een maan boven de haven en een hand op de grond; en de laatste vier bootjes in de nacht, met slingers, een trommel, lampionnen en oma | `./bak.sh licht25`, `./bak.sh bootjes25` |
| `beeld/licht17.*` | de plaatjes van licht van de zee: een wolk, een schaap, een meeuw in de lucht en een nest | `./bak.sh licht17` |
| `beeld/licht16.*` | de plaatjes van licht van hoofdstukje 27 en 28: een slurf die buigt, een ooievaar, een bootje, een hart, een hond, een rol touw, een open kist, een oog, twee poten, een sleutel en een walvis | `./bak.sh licht16` (`onderdelen/licht16.gd`) |
| `beeld/dieren/baba@zwem.*` `baba@nat.*` `baba@kussens.*` `rana@zwem.*` | Baba in zijn zwembroek, droog en nat, Baba met twee kussens, en Rana in haar badpak met een duikbril (verhaal 4) | `./bak.sh dier baba@zwem` |
| `beeld/licht14.*` | de plaatjes van licht van de bakkerij (een mond die zijn lippen aflikt, een doos met een pijltje, een olifant, een gans met een muts) en van de kade in de nacht van verhaal 5 (een kopje, een vuurtoren, een pakje) | `./bak.sh licht14` (`onderdelen/licht14.gd`) |
| `beeld/licht15.*` `beeld/licht19.*` `beeld/spul15.*` | de plaatjes van licht van de zeepoort (een grote golf, een palmboom, een bij) en van de nacht van verhaal 6 (een druppel, een bootje aan de kade, een open deur met een poot die zwaait); en de honingpot in de tas | `./bak.sh licht15`, `./bak.sh licht19`, `./bak.sh spul15` |
| `beeld/licht21.*` | de plaatjes van licht van hoofdstukje 31: een toren met zijn lamp aan, en een zon achter een parasol | `./bak.sh licht21` (`onderdelen/licht21.gd`) |
| `beeld/spul19.*` | het briefje uit de toren na de nacht van verhaal 6: ook de laatste letter, het vogeltje, is wakker; groot en in de tas | `./bak.sh spul19` |
| `beeld/licht8.*` | de plaatjes van licht van het winkeltje: een berg bolletjes, een groot ijsje, een beer, wat er in de vijf potten zit, en een kraampje | `./bak.sh licht8` (`onderdelen/licht8.gd`) |
| `beeld/licht11.*` | de plaatjes van licht bij de brug en op de berg: een brug, een berg en een bel | `./bak.sh licht11` (`onderdelen/licht11.gd`) |
| `beeld/spul10.*` | Stips snuit voor Chaa (haar mond een stukje open, golfjes achter in haar keel) | `./bak.sh spul10` (`onderdelen/spul10.gd`; het gezicht komt uit `spul7.gd`) |
| `beeld/spul11.*` | Stips snuit voor Djiem (ronde lippen), en de broodmand in de tas | `./bak.sh spul11` (`onderdelen/spul11.gd`; het gezicht komt uit `spul7.gd`) |
| `beeld/licht10.*` | de plaatjes van licht van voor de bakker (verhaal 5): een potje inkt, een rond brood en een lachend gezicht | `./bak.sh licht10` (`onderdelen/licht10.gd`) |
| `beeld/licht7.*` `beeld/spul7.*` | van het hutje van de beer: van licht een uil, een bol knoflook en een kussen met een maantje; en Stips snuit heel groot, zoals ze Thaa voordoet, en het lege ijsbakje in de tas | `./bak.sh licht7`, `./bak.sh spul7` |
| `beeld/dieren/nabil@parasol.*` | Nabil met de parasol van Baba op zijn pet (verhaal 4) | `./bak.sh dier nabil@parasol` |
| `beeld/bootjes.*` | de zeilbootjes met hun lading, een voor de nacht, en een kleine voor in de verte | `./bak.sh bootjes` |
| `beeld/bootjes2.*` | dezelfde bootjes met wat er in verhaal 2 aan dek ligt: de zusjes van Rana, hun koffer en hun bankje | `./bak.sh bootjes2`; het erft van `onderdelen/bootjes.gd` |
| `beeld/spul.*` | de tas en wat erin zit, het briefje van dichtbij, het theeblad, de knopjes, en het plaatje bij de vraag om de microfoon | `./bak.sh spul` (`beeld1/spullen.gd`, `dakspul.gd` en `samen.gd`) |
| `beeld/spul2.*` | wat er bij verhaal 2 in de tas zit, wat er achter het natte raam van de kas staat, een bes, druppels, en het kleintje van Waaw | `./bak.sh spul2` (`beeld1/tuinspul.gd`; daarin staat ook het karretje van de toeter, voor de heuvel en het tuinhuis) |
| `beeld/licht4.*`, `beeld/spul4.*` | de plaatjes van licht van de leeszaal (een leeuw die nee schudt, een maan, een kaartje, het Arabische vraagteken ...), en wat er in de tas komt: het deksel en het bord van de leeuw | `./bak.sh licht4`, `./bak.sh spul4` |
| `web/icoon-*.png`, `web/wacht.png` | het icoon, en de deur die op de pagina staat terwijl het spel laadt | `beeld1/web.sh` |
| `web/wachtletters.js` | de letters en lichtjes van het spelletje op het wachtvel, met waar elk lichtje hoort; getekend door `kern/schrift.gd` van het spel zelf | `beeld1/wachtletters.sh` |
| `beeld/dieren/baba.*` `rana.*` `nabil.*` `nabil@kaal.*`, en dezelfde namen in `beeld/portretten/` | Baba, Rana, en Nabil met en zonder pet | `./keur.sh dier baba` (`kern/dieren/baba.gd` en `baba_portret.gd`, enzovoort) |
| `beeld/figuren.*` | losse platen van die drie: Nabils hoofd boven een rand, zijn slurf eroverheen, Baba in zijn raam, Rana's oren en staart ... | `./bak.sh figuren` |
| `beeld/dieren/noera.*` `yara.*` `tuinman.*`, en dezelfde namen in `beeld/portretten/` | voor verhaal 2: de zusjes van Rana, en de tuinman | `./keur.sh dier noera` |
| `beeld/dieren/tuinman@thee.*` `tuinman@gieter.*` `rana@handdoeken.*` `nabil@bankje.*` `nabil@pakje.*` `baba@verf.*` `baba2.*` | iemand met iets in zijn armen, en wat Baba in verhaal 2 nog meer kan | `./bak.sh dier nabil@bankje` (een portret hebben ze niet: het is dezelfde figuur) |
| `beeld/dieren/leeuw.*` `leeuw@deur.*` `leeuw@ogen.*`, en `leeuw.*` en `leeuw@ogen.*` in `beeld/portretten/` | voor verhaal 3: de leeuw achter zijn balie, in de deur, en alleen zijn ogen | `BAK_TIJD=900 ./bak.sh dier leeuw` (vijf minuten: hij is groot, en kan veel). Vlug naar een houding kijken: `./keur.sh dier leeuw sst` |
| `beeld/dieren/haan.*` `rana@vol.*` `rana@zak.*` `nabil@kist.*` `nabil@kaartje.*`, en `haan.*` `rana@vol.*` `nabil@kaartje.*` in `beeld/portretten/` | voor verhaal 3: de haan, Rana tussen de dadels en met de zak in haar armen, en Nabil met zijn kist en met een kaartje op zijn pet | `./keur.sh dier haan` (een tot twee minuten) |
| `beeld/figuren5.*` | losse platen van de haan: in acht standen op de wijzer, en alleen zijn kop om de deur | `./bak.sh figuren5` |
| `beeld/dieren/bakker*` `goudsmid*`, `nabil@broodkist` `nabil@zwart` `nabil@lantaarn` `rana@broodmand` `rana@hoopje` `rana@roetsj` `baba@kopjes` `stip@meel` `konijn@spons`, en `bakker` `bakker@vlag` `goudsmid` `goudsmid@zand` in `beeld/portretten/` | voor verhaal 5. Wat van opzij een letter is (`bakker@slaap` is Chaa, `nabil@broodkist` is Faa) erft van `kern/dieren/_letterdier.gd` en staat in de maat van `letters.json`: verandert die streek, kijk het dan na | `./bak.sh dier bakker` (tien tellen) |
| `beeld/figuren11.*` | het kleine leven van verhaal 5: de krab met zijn halve bordje, een vis die blijft hangen, de meeuw met haar kop in een broodje, de poot van de schildpad, en de gouden bal van Dana | `./bak.sh figuren11` |
| `beeld/dieren/ooievaar*` `walvis` `hondje`, `konijn@zwemvest` `stip@zwemvest` `baba@haak` `baba@fontein` `baba@druipt` `baba@rand` `rana@zeil` `rana@mast` `nabil6` `nabil@lijst`, en `ooievaar` `ooievaar@kriebel` in `beeld/portretten/` | voor verhaal 6. `ooievaar@lus` en `walvis` zijn van opzij een letter (`_letterdier.gd`); de walvis snijdt zichzelf af bij de waterlijn | `BAK_TIJD=300 ./bak.sh dier ooievaar` (een halve minuut) |
| `beeld/figuren18.*` `beeld/spul18.*` | de walvis en Qamar van ver; en het plaatje van de keel: Stips snuit van opzij, met wat haar tong en haar keel bij zes klanken doen | `./bak.sh figuren18`, `./bak.sh spul18` |
| `beeld/dieren/wachter*` `slak` `trommel` `zafir` `oma` `baba@dicht` `baba@zwemvest` `baba@wachter` `baba@dun` `baba@bol` `baba@trommel` `baba@leuning` `baba@deur` `nabil@touw` `hondje@touw` `stip@bordje` `stip@snoep` `stip@leuning` `konijn@leuning` `leeuw@raam`, en `wachter` `wachter@bril` `stip@bordje` `stip@snoep` in `beeld/portretten/` | voor verhaal 7. `slak` en `trommel` zijn een letter (`_letterdier.gd`): verandert de streek van Saad of de dikke Taa, kijk ze dan na. Verander je `stip.gd`, bak dan ook `stip@bordje`, `stip@snoep` en `stip@leuning` | `BAK_TIJD=300 ./bak.sh dier wachter` (een halve minuut) |
| `beeld/figuren20.*` `beeld/spul20.*` | de schaduwdans (`kern/dieren/_schaduw.gd`: uit de dieren zelf gerekend), Zafirs reuzenschaduw, oma en de wachter van ver, het zomerraam; en de twee snuiten voor dun en dik | `./bak.sh figuren20` (twintig tellen, op zes kernen), `./bak.sh spul20` |
| `beeld/figuren2.*` | losse platen voor verhaal 2: koppen in het bloembed en in een raam, Yasmin de eend van dichtbij, de tuinman in zijn kruiwagen ... | `./bak.sh figuren2` |
| `beeld/dieren/olifant.*` | de olifant van Leesspel, waar Nabil op voortbouwt | `./bak.sh dier olifant` |
| `beeld/dieren/stip.*`, `beeld/portretten/stip.*` | Stip, de springmuis, met een gouden stip aan haar staart | `./keur.sh dier stip` (`kern/dieren/stip.gd` en `stip_portret.gd`) |
| `beeld/dieren/konijn.*` | jij | komt uit Leesspel: zie "Een van de zes in het spel" |
| `beeld/gemeen.*` | sterretjes, blaadjes, druppels, en de schaduw onder iets dat ligt | komt uit Leesspel. Opnieuw bakken lukt hier niet: `onderdelen/gemeen.gd` wil de map `kleren/`, en die is daar gebleven |

- **Twee keer bakken geeft precies dezelfde bestanden.** Zegt git daarna dat er iets veranderd is dat jij niet veranderde, zoek dan eerst uit waarom.
- **Nog een vel** is een bestand `onderdelen/<naam>.gd` met `static func bak(uit: String)`; `./bak.sh <naam>` zet wat het in `uit` schrijft in `spel/beeld/`. `Teken.atlas` en `Teken.bewaar` maken het
  vel, en het spel haalt er iets uit met `Platen.plaat("<naam>", "<plaat>")` (`spel/kern/platen.gd`). Schrijf in geen enkel script naar `res://`: dan storen processen elkaar.
- **Een vel heeft hoogstens 256 kleuren.** Komen er meer, dan voegt `Teken.bewaar` kleuren samen, en dan verschuift ook wat er al stond. `BAK_PRAAT=1 ./bak.sh <naam>` zegt hoeveel het er zijn.
  De bootjes hebben er 241; de nacht is daarom afgerond op weinig tinten (`_nachtkleur`).
- **Een tweede vel.** Wat bij verhaal 2 hoort heeft een eigen vel, met een 2 erachter: `licht2 spul2 bootjes2 figuren2`. Het eerste vel zit in het eerste bezoek en blijft klein, en er verschuift geen
  kleur in. Wie iets vraagt merkt er niets van: `Platen.plaat("licht", "huis")` kijkt vanzelf ook in `licht2`. Zo kan een dier ook een tweede vel hebben (`dieren/baba2`). En een oude plek waar in verhaal 3 iets bij kwam: zet in `bouw()` in `later` hoe die platen beginnen, dan bakt `bak.sh` ze in `dingen3.png`, en blijft het vel van eerder op de byte gelijk (werkplaats, dak). Voor verhaal 4 net zo met `later4` en `dingen4.png`. Geeft zo'n plaat zelf licht (een raam, een lamp), zet hem dan ook in `zelf_nacht`, met zijn voetpunt: dan komt er een `<naam>@avond` bij, en houdt hij in de nacht strakke randen.
- **Op twee plekken hetzelfde ding** is een functie die allebei de plekken aanroepen: de toeter en het leitje in `plekken/dak/spullen.gd`, het karretje en het kleintje in `beeld1/tuinspul.gd`, Yasmin en haar plas in `beeld1/eend.gd`.
- **Dana, de dolfijn,** tekent `beeld1/dolfijn.gd`, op elke plek met zee: groot langs de streek van Daal, en klein in een sprong, in elke maat. `@avond` achter de naam van een beeldje van een plek (`dana#2@avond`) is hoe het er
  in de nacht uitziet: dat neemt het spel vanzelf als het donker is.
- **`tas/penseel.gd`** is het penseel voor alles wat plat is: wat er in de tas zit, knopjes, bootjes, een pet. Uit `tas/knoppen.gd` komen een paar knopjes. De rest van `tas/`
  hoort bij `gemeen` en bij de voorwerpen van Leesspel (`voorwerpen/vondst.gd`).
- **Draai hier geen `bak.sh alles`:** dat zet ook alle dieren van Leesspel in het spel. De jaargetijden (`jaar`) in `bak.sh` en `keur.sh` zijn ook van Leesspel; Baab gebruikt ze niet.

## Een plek maken

Jouw plek is een map: `plekken/<id>/`. Raak alleen die map aan. `kern/`, `texturen/` en `voorwerpen/` zijn van iedereen: alleen
lezen. Mis je iets, maak het in je eigen `modellen.gd` of `texturen.gd`.

```bash
cd gereedschap/kunst
./bak.sh lijst                   # een keer: de plaatjes bij LIJST.md, in lijst/ (niet in git); twintig tellen
cp -r sjabloon plekken/<id>      # een kale kamer die al goedgekeurd wordt; voor buiten: kijk in plekken/kade/
./keur.sh <id>                   # bakt, keurt, en maakt tmp/keur/<id>.png en <id>-telefoon.png; een paar tellen
```

**Bekijk beide plaatjes echt**, verbeter, en herhaal tot `keur.sh` GOED zegt en je er zelf in zou willen rondlopen. Op het vel staan een vos, nog een dier en Stip, in plaats van wie er straks
loopt. Alles mag tegelijk met anderen draaien; `./keur.sh alles` doet alle plekken. Wat gedeeld is staat in **`LIJST.md`**: kijk daar eerst, met `texturen.png`, `voorwerpen-erf.png`,
`voorwerpen-hout.png`, `voorwerpen-bomen.png` en `voorwerpen-natuur.png` ernaast.

**Dezelfde plek, twee keer te zien.** Wat je door de poort ziet is een foto van het plein zelf (`onderdelen/kijkje.gd`). Eerst was het een eigen tekening, en dan was de ladder even later ineens een bankje.
`huisje` komt nog uit die eerste tekening (`beeld1/modellen.gd`); de stenen van de muur en de pannen komen uit `plekken/kade/modellen.gd`. In een plek is een bord leeg hout, want het spel tekent er de letters op. Zorg dat er niemand voor staat, ook niet met zijn oren.

**Een ding dat een letter is** (de sloep, de paal, het nest) teken je langs de lijn die het kind schrijft: neem de punten uit `spel/kern/letters.json`. Kijk hoe `plekken/plein/nest.gd` dat doet, of `plekken/heuvel/tak.gd`: de worm is net zo rond
gemaakt als de letter in het spel. De kar bij de grote trap is Kaaf: zijn rug en zijn vloer zijn de ene streek, het staartje van Rana de andere (`plekken/grotetrap/kar.gd`). Het theeblad achter het raam van de kas is Taa (`ruit_theeblad` in `beeld1/tuinspul.gd`), en Yasmin, de eend, is van dichtbij Jaa: ze is gemaakt van dezelfde ronde vormen als een dier, veel groter (`kern/dieren/_yasmin.gd`). Het
`vak` in `<plek>.json` meet je met de letter zoals hij in het spel verschijnt (`LetterFiguur`), en de proef `test_vorm_van_de_letter` zegt of hij past.

## Maten

- Het beeld is 270 x 360 kunstpixels (breder mag: 405 of 540, dan schuift het beeld mee). Op een telefoon is een kunstpixel 4/3 eenheid: ongeveer 4 x 4 echte pixels.
- Voxel (x, y, z): x gaat naar rechtsonder, z naar linksonder, y omhoog. Pixel = `o + ((x - z) * 2, x + z - 2y)`.
- Terug: voor een pixel (px, py) op de grond is `s = py - o.y`, `d = (px - o.x) / 2`, en dan `x = (s + d) / 2`, `z = (s - d) / 2`. In `plek.gd` doen `pixel()` en `voxel()` dat voor je.
- Het konijn is in rust 49 x 58 kunstpixels, Stip 45 x 41 met haar staart (in een sprong 57 breed), Baba 46 x 64, Rana 42 x 43, en Nabil 74 x 61: die is de helft breder dan jij, en met zijn slurf vooruit nog wat meer. Een deur is 14 tot 20 voxels breed en ongeveer 28 hoog, een boom 45 tot 60 hoog.
- **Waar je op tikt is minstens 36 x 36 kunstpixels** (48 x 48 eenheden). Is het ding kleiner, geef het grapje dan een eigen `vlak`. `keur.sh` is daar minder streng in; een proef meet het (`spel/tests/test_kade.gd`).
- **Laat vier pixels tussen twee tikvlakken:** het spel maakt elk vlak rondom twee pixels ruimer.
- **Op een staande tablet** ligt de balk met Stip en de tas over ruim een kwart van de plek, onderaan. Zet dus niemand lager dan rij 262.
- **Vanaf verhaal 2 heeft de tas twee rijen,** en ziet een tablet van 480 x 640 nog maar 232 rijen van de plek (een telefoon van 360 x 640 rij 0 tot en met 324). Het spel schuift op tot wie het laagst staat er net op past, en tot
  tien rijen boven het midden van het hoogste tikvlak: ligt dat midden te laag, dan schuift er meer weg dan nodig is. Laat het vlak van iets hoogs (een toren) dus boven in de lucht beginnen. Op de heuvel staat iedereen boven rij 320, en
  is rij 92 de bovenste die iedereen ziet; `test_heuvel.gd` meet het na.
- Hoogten van de grond zijn in pixels (2 px = 1 voxel). **De loopvloer blijft op hoogte 0.**

## plek.gd

`gegevens()` geeft wat in `plek.json` komt. Kijk in het sjabloon en in de kade hoe het eruitziet:

| sleutel | wat |
|---|---|
| `naam`, `gebied`, `binnen` | hoe de plek heet, een woord voor de buurt (het spel doet er nog niets mee), en of er een dak op zit |
| `geluid` | wat er doorklinkt. Er is nu alleen `zee`; iets anders (ook de `binnen` van het sjabloon) maak je eerst, in `gereedschap/geluid/sfeer.py` |
| `vloer` | de veelhoek waar je kunt lopen |
| `staan` | staplekken `[x, z, kijkt]`, met kijkt 0 rechtsonder, 1 rechtsboven, 2 linksboven, 3 linksonder. `speler`, `maatje` en minstens nog een. `stip_<ding>` is waar Stip gaat staan om dat ding aan te wijzen |
| `eigen_zit` | staplekken die dicht bij een andere mogen liggen, omdat daar nooit twee dieren tegelijk staan, of omdat alleen Stip er komt |
| `bij` | waar jij staat als je praat met wie op een staplek staat: `{"baba_deur": [31, 45]}`. Zonder dit kiest het spel zelf een plek. Sta je te dicht bij elkaar, dan schuift iedereen daarna nog op: `test_praten` in `test_plein.gd` meet dat |
| `uitgangen` | minstens een: `vlak` waar je op tikt, `loop` waar je heen loopt, `richting` (links rechts achter voor deur), `naar` = de andere plek. Met `binnen` ([x, z]) loopt wie daar binnenkomt door tot dat punt; anders een eindje in de richting van `speler`. Met `buiten` ([x, z]) verdwijnt wie daar weggaat naar dat punt; anders 48 pixels verder, in de `richting` |
| `grapjes` | 5 tot 10; wat alleen `{"schud": 1}` doet telt niet mee (een bord of een stokje waar het verhaal naar luistert). `ding`, `vlak`, `geluid`, en in `doet` de stappen: `beeld` (met `ms`), `hop`, `schud`, `schuif`, `deeltjes` (ster blad druppel stof hart noot kruimel sneeuw), `geluid`, `wacht`, `weg`, `terug` |
| `verstop` | minstens vier plekjes waar het spel iets kan neerleggen. Hoofdstukje 1 gebruikt ze niet, `keur.sh` wil ze wel |

- **`plek.json` is gebakken: verander hem nooit met de hand.** De volgende keer bakken is het weer weg.
- **Wat het verhaal verder nodig heeft schrijf je wel zelf**, in `spel/plekken/<id>/<id>.json`: onder `borden` waar op een leeg bord de letters komen, onder `zoom` waar het beeld op inzoomt, en onder de
  naam van een ding waar zijn letter zweeft. Zonder dat bestand kan een verhaal daar niet beginnen. Doe het als `kade.json`, met een proef als `test_kade.gd`, die elk punt met het beeld vergelijkt.
- **Geen `zin` in een grapje.** Wat Stip bij een tik zegt hoort bij het verhaal (`spel/verhaal/`), want elke zin wordt ingesproken.
- **Bestaat elk geluid?** Dat zeggen `python3 gereedschap/spel/namen.py` en `gereedschap/spel/test.sh geluid`. (De `wind` van het sjabloon is er hier niet.)

`bouw()` tekent, van ver naar dichtbij:

```gdscript
maat(270, 360, Vector2i(135, 96))                       # altijd eerst; het punt is de pixel van voxel (0, 0, 0)

lucht("dag", 112, {"zon": Vector2i(86, 34), "wolken": 3})   # dag ochtend avond nacht mist winter, tot rij 112
verte("bergen", 100, 44, {"nevel": 0.4})                # (textuur, voet op rij 100, 44 hoog); ver weg = meer nevel
verte("bos", 114, 15)

grond("gras", 106, {"golf": 3})                         # vanaf rij 106 tot alle randen; begin hoger dan de voet van de verte
verhoog(ovaal(4, -34, 60, 40), 22, 34)                  # heuvel van 22 px met 34 voxels glooiing
verhoog(vak(90, 0, 140, 40), 30, 0, {"zij": "rots"})    # steile rand: een klif
water(ovaal(34, 55, 40, 40).ruw(4), {"diep": 6})        # soort: "water/zee" "water/beek" ...; oever: "zand", "" = geen
pad([[40, 142], [72, 118], [170, 52]], 13)              # punten en breedte
vlak(vak(90, 100, 130, 140), "aarde/akker", {"rand": "gras/kort", "rafel": 0.3})
strooi(["madelief", "klaproos"], overal(), 30, {"op": ["gras"], "groep": 4})

zet("loofboom", 66, -4, {"p": {"zaad": 3, "maat": 0.9}})    # vast
ding("riet", "riet", 4, 30, 4, {"ms": 260})             # los: 4 beeldjes achter elkaar
ding("kist", "schatkist", 60, 70, 3, {"lus": false})    # los: 3 beeldjes, alleen het eerste staat er; de rest is voor een grapje
ding("bootje", "roeiboot", 40, 58, 1, {"y": -5, "deint": 1})    # los: dobbert
vooraan("gras_voor", -14, 366, {"breed": 24})           # over de dieren heen, in pixels
lichtje(97, 62, 33, 70)                                 # gloed in de avondversie: x, z, y, straal
```

Gebieden: `ovaal(x, z, rx, rz)`, `vak(x0, z0, x1, z1)`, `veelhoek([[x, z], ...])`, `strook(punten, breed)`, `overal()`,
`samen(a, b)`, `zonder(a, b)`; `.ruw(4)` geeft een grillige rand. Elke textuur neemt `{"kleur": Color}` aan.

Binnen:

```gdscript
maat(270, 360, Vector2i(128, 150))                      # het punt is de hoek van de kamer
lucht("dag", 150); verte("heuvels", 150, 40); verte("veld", 200, 50)     # wat je door de gaten ziet
kamer("pleister", "planken", {"kleur": Palet.MINT[1], "lambri": "planken/wit", "plint": Palet.HOUT[3]})
gat("x", 23, 0, 16, 30, {"vorm": "boog"})               # deur links (muur "x" loopt langs z): plek, onderkant, breed, hoog
gat("z", 13, 20, 24, 20, {"ruit": [2, 2]})              # raam rechts; vorm: recht boog rond grillig; achter: Color = dichte nis
```

Aan de muur: `zet("schilderij", 40, 1, {"y": 24, "ver": true})`. Wat aan de muur hoort of ertegen staat kijkt van de rechter achterwand weg; voor de linker muur geef je `"p": {"draai": 1}`.
Een kleed: `zet("kleed", x, z, {"ver": true})`, dan staat alles erop. Op een tafel: `{"y": 12, "d": 20}` (d telt op bij de diepte x + z).

**Beeldjes van een grapje.** Je model krijgt `p["beeld"]` = 0, 1, 2 ...; de platen heten dan `naam#0`, `naam#1` (met `"als"` kies je zelf de naam). `beeldje("luik#1", "luik", {"open": true})`
maakt een los beeldje erbij. Heeft een ding er veel, met eigen namen (`poort#kier`, `meeuw#glijdt`), doe het dan als `_los()` en `_lus()` in `plekken/kade/plek.gd`. Dit is er al met beeldjes:

- twee: `waterpomp staande_klok vogelverschrikker`; drie: `schatkist hekpoort vogelhuisje bijenkast kachel kaars_aan ballon`
- vier: `fontein waslijn vlaggenmast kampvuur wereldbol riet lisdodde wilg`; zes: `molenwiek`
- met `"open": true`, dus voor `beeldje()`: `luik gordijn voordeur brievenbus tent meelzak`

**Recht van voren.** Het dak heeft geen voxels: zet dan geen `grond()`, teken de achtergrond zelf met `punt()` (die pixels krijgen 's nachts geen tint: kies hun nachtkleur zelf), en plak de vloer erop met `_plak(img, 0, 0, GROND)`
in een `na_grond`-functie. Alle dingen zijn platte tekeningen, met `tas/penseel.gd`, of met `beeld1/doek.gd` als het licht over de vorm moet lopen: een pixel kiest dan een trap uit een rij van tien kleuren, van zon tot schemer
(`beeld1/rijen.gd`). `plekken/dak/plek.gd` laat zien hoe je plekken op de vloer in pixels opschrijft (`_v`), hoe een ding een lange schaduw op de vloer legt (`_schaduw`), hoe iets er pas later staat (`_straks`), en hoe iets
alleen 's nachts te zien is (`_twinkel`: het gewone eerste beeldje is leeg, en `avond` niet).

De tuin is net zo gemaakt. Kijk daar (`plekken/tuin/plek.gd`) hoe een ding zegt waar jouw dier ervoor gaat staan (`ERBIJ`, wordt `loop`), en hoe iets rondvliegt zonder dat het beeld kost (`_vlinder`: dezelfde
plaat op steeds een andere plaats, met `verschoven()`). Hangt er straks iets groens voor het gras, leg er dan een licht pad achter: groen op groen zie je niet.

**Een model** geeft voxels terug, of een tekening. Bouwstenen voor voxels staan in `kern/vorm.gd` (`bx` blok, `ell` bol, `cil` zuil, `tak` staaf, `loof` bladerbol, `oog` oogje, `verf`). Een klein
plaatje: `Teken.vel([".ww.", "wyyw"])` (letters in `kern/palet.gd`). Iets groots dat je plat van opzij ziet teken je met het penseel: zo zijn de sloep en de paal (`plekken/kade/plat.gd`) en
de toren (`toren.gd` daar) gemaakt. Alle uitleg staat boven de functies in `kern/plekbouw.gd`.

**Kleine bewoners** (kikker, krab, slak, eekhoorn, vlinder ...) staan klaar in `kern/gasten_beestjes.gd`; bovenin staat hoe je er een neerzet. De krab en de meeuw van de kade laten zien hoe
je er een kleiner maakt of zelf een bouwt (`plekken/kade/modellen.gd` en `meeuw.gd`).

**Eigen textuur.** `texturen.gd`: `SOORTEN` en `static func kleur(p, px, zaad, soort) -> Color`; gebruik haar als `"eigen/<soort>"`.
p = de voxel, px = de pixel. Zelfde invoer, zelfde kleur: neem `Ruis.punt`, `Ruis.vlek` of `Ruis.wolk`, nooit `randf()`.

**Wat erboven zit.** Op een lange telefoon is er meer te zien dan de 360 rijen van het beeld: de plek loopt daar naar boven door, tot 120 rijen. Dat tekent `bouw_boven()`, op een eigen doek, en het komt in
`boven.png` (en `boven_avond.png`). Begin met `maat(270, BOVEN)`; de onderste rij ligt tegen rij 0 van het beeld, dus laat kleuren en stenen daar precies doorlopen. Alleen lucht, wand of zolder: er is daar
niets om aan te tikken, en op een korte telefoon en een tablet ziet niemand het. Zonder `bouw_boven()` wordt op die telefoons de balk onderin hoger zodra het kind daar binnenkomt, en dat springt.

**Avond.** Zet `"avond": true` in `gegevens()`. `bouw()` draait dan twee keer; `avond` is de tweede keer waar. De lucht kleurt zelf om. Wat licht geeft maak je met `Palet.LICHT`, `LICHT_D` of
`VUUR` (die blijven helder), plus een `lichtje()`. De kade maakt er met `tint` en een eigen lucht een nacht van.

## Stijl

- **Palet:** alleen kleuren uit `kern/palet.gd`, of een tint ertussen; zachte pasteltinten. Geen zwart, geen felle kleur; donker is een donkerder tint uit dezelfde rij.
- **Licht van rechtsboven**, net als op de dieren: de +x-kant is licht, de +z-kant lila schaduw, slagschaduw valt naar links. Dat gaat vanzelf.
- **Drie dieptes:** ver (licht, nevelig, klein), midden (hier gebeurt het) en vooraan (een tak, hoog gras; alleen langs de rand).
  Buiten altijd lucht en iets in de verte. Laat een pad, een muur of een rij bomen het oog naar achteren leiden.
- **Een blikvanger** (de toren, de poort, de fontein), de rest is kleiner en rustiger. Zet hem uit het midden.
- **Laat ruimte:** midden vooraan een open stuk van ongeveer 40 x 40 voxels, want daar staan jij, Stip en hoogstens twee anderen te praten. Zet kleine spullen aan de randen, niet in het midden.
- **Rond en rommelig is mooier dan recht:** `.ruw()`, verschillende `zaad` en `maat`, spullen in groepjes van drie, half over elkaar.
- **Beweging:** drie tot acht dingen die zachtjes bewegen (water, blad, rook, een vlinder), 200 tot 500 ms per beeldje.
- **Grapjes:** een kleine verrassing met 3 tot 7 beeldjes: iets gaat open, iemand kijkt eruit, iets springt weg. Lief, nooit eng.
- **Een verrassing:** zet in een grapje ook `"derde": [stappen]`. Die spelen bij elke derde tik in plaats van `doet`; na de tweede tik wiebelt het ding vanzelf.
  Het kijkvel toont ze op een eigen rij en `keur.sh` keurt ze net zo streng.
- **Er staat nooit tekst in het beeld.** Een bord is leeg, donker hout in een kleur: het spel tekent er de letters op (`opschrift()` in `spel/kern/regie.gd`).
- **Letters liggen nooit op de grond**, er lopen geen varkens rond, en niets heet toveren (`AGENTS.md`).
- **Oogjes** van een of twee pixels.
- Eigen werk: geen figuren, plekken of grappen uit een bestaand spel, boek of film.

## Veelgemaakte fouten

- **Een kamer op een leeg vlak.** Lucht, grond of muren lopen tot elke rand; `keur.sh` meldt onbeschilderde pixels.
- **Te vol.** Kijk in het vel naar "met dieren": zie je de vloer nog, en valt je oog op de dieren? Maak spullen kleiner of haal ze weg.
- **Drijft, zakt of zweeft.** In water geef je zelf `y` (`diep` 6 is y -3). Op een heuvel gaat het vanzelf, als de grond eerst gemaakt is.
- **Een dier zakt achter de vloer van een brug of steiger.** Geef zo'n ding `"blok": false, "los": false`; de voorste leuning is een
  apart `ding()` met `d`. Loopt de vloer over water, zet dan `"vloer_op_water": true` in `gegevens()`.
- **Verkeerde diepte.** Gesorteerd wordt op x + z van het voetpunt. Bij lange dingen helpt `d`. Spullen waar een dier achterlangs kan
  worden vanzelf ook los meegegeven (`vast_<nr>` in `plek.json`), ook als je `zet()` gebruikt.
- **Staplekken te dicht op elkaar**: minstens 27 voxels (anderhalf dier), en 20 van en naar `maatje`; `keur.sh` keurt het anders af. Reken voor de olifant de helft ruimer.
- **Een dier achter een paal, leuning of boom**: er mag hoogstens 15 % van een dier bedekt zijn op een staplek. `keur.sh` noemt het ding
  dat ervoor staat. Zet de staplek ernaast, of schuif het ding op.
- **Een staplek tegen een voorwerp** (paars op het vel). `"blok": false` maakt iets beloopbaar.
- **`class_name` in een plek**, of een sleutel in `p` die het model niet kent (die wordt stil genegeerd: kijk boven de functie).
- **Bakken geeft FOUT**: de eerste regels van de melding noemen bestand en regel. Er is dan niets overschreven.
- **Kleuren die samenvallen.** Alle losse platen van een plek delen 256 kleuren; heb je er meer, dan worden bijna gelijke tinten een (`BAK_PRAAT=1 ./bak.sh <id>` zegt hoeveel het er zijn). Een geel dat zo precies op een lamp
  gaat lijken brandt dan 's nachts. `_minder_kleuren()` van het dak voegt zelf samen, en blijft bij de lampen vandaan.
- **Een kleur is ineens anders, en jij veranderde iets heel anders.** Een plaat heeft hoogstens 256 kleuren. Zijn het er meer, dan schuiven tinten die op elkaar lijken in elkaar, ook in de lucht en
  de stenen. `BAK_PRAAT=1` voor het bakken zegt hoeveel het er zijn. Neem overal dezelfde paar tinten groen, en reken geen eigen tint per steen uit. `plekken/plein/plek.gd` laat alleen de kleuren opgaan
  die maar een paar pixels hebben; die van de kade houdt vast hoe het vel van hoofdstukje 1 eruitzag.
- **Iets dat er pas later is** (het bord van Nabil op de kade) krijgt als eerste beeldje een plaat van een doorzichtige pixel die `niets` heet; `zet_beeld("<id>", "<id>")` laat het verschijnen. Zijn grapje telt dan niet mee
  voor de tien. Staat het op de grond, dan is die al gebakken: het neemt zijn schaduw zelf mee (`_met_schaduw` in `plekken/kade/modellen.gd`).
- `maat` onder 0,5 of boven 1,3 maakt een model korrelig of traag. Een plek mag samen hoogstens 150 kB zijn.

## Een dier maken

Een nieuw dier is twee bestanden, en verder raak je niets aan: er is geen lijst.

```bash
cd gereedschap/kunst/kern/dieren
cp _sjabloon.gd <id>.gd; cp _sjabloon_portret.gd <id>_portret.gd
../../keur.sh dier <id>        # bakt dier en portret, naar het spel, en maakt tmp/keur/dier-<id>.png: bekijk dat vel echt
```

Dat duurt een tel of tien, en voor een rond dier als de olifant ruim een halve minuut. Bekijk ook `tmp/keur/dier-<id>-3x-<n>.png`: daar staat elke houding op 3x. Ben je aan een houding bezig, dan gaat
`./keur.sh dier <id> zit wuifA` veel sneller: na een tel staan die twee heel groot in `dier-<id>-snel.png`, en het spel blijft zoals het is. `bak.sh dier <id>` en `bak.sh portret <id>` bakken een van de
twee, naar `spel/beeld/dieren/<id>.png + .json` en `spel/beeld/portretten/<id>.png + .json`. Wie er praat staat in `figuren` in `spel/ui/portret.gd`: `"nabil": {"naam": "Nabil", "portret": "<id>",
"plaat": "<id>"}`. Het spel laadt een vel pas als het dier in beeld komt.

**Voortbouwen op een dier dat er al is** scheelt het meeste werk: laat het nieuwe bestand ervan erven, en verander alleen wat anders is. Voorbeelden:
- `rana.gd` is de poes, kleiner gebouwd, met een grotere kop en een strik. Alle houdingen erft ze;
- `nabil.gd` is de olifant met een ander lijf (`bouw`), een pet in plaats van een hoed (`_hoed()`), en een paar eigen houdingen. `nabil@kaal.gd` erft weer van hem en laat de pet weg;
- `baba.gd` heeft de kop, de oren en de staart van de poes, op een eigen lijf dat rechtop staat (`_stand()`, `_lijf()`, `_arm()`, `_been()`);
- `stip.gd` gebruikt van `muis_rond.gd` alleen hoe een kop knikt en waar de ogen, de neus en de mond zitten; al het andere is van haarzelf. Moet een gezicht in elke houding even scherp blijven, kijk dan naar `_kopstand()`: de kop schuift alleen hele beeldpunten op;
- `noera.gd` en `yara.gd` zijn Rana, nog kleiner, met een andere kleur strik (`strik`) en een eigen houding; Yara heeft vlekken in plaats van strepen (`_strepen()`, `_oren()`, `_staartkleur()`);
- `tuinman.gd` heeft de kop van de das, en verder alles zelf: `_stand()` zegt waar alles is, `_vast()` wat hij in zijn poten heeft.;
- `haan.gd` is een vogel die rechtop staat, en helemaal nieuw. Een houding is een regel in `DOE` (alleen wat anders is dan in `STIL`), zoals bij `gast/gans.gd`. `koers` draait het hele dier: zo zijn de acht standen op de wijzer gemaakt (`onderdelen/figuren5.gd`), en `zijde` zegt dan
  welke kant je ziet. Drie dingen die je ook ergens anders nodig hebt: een snavel die groter wordt naarmate hij verder opengaat (anders zie je op telefoonmaat niet dat iemand roept), een kam die een beetje van je weg gedraaid staat (recht van voren is het een streepje), en een oog
  dat je niet tekent als het aan de achterkant van zijn kop zit;
- `leeuw.gd` is een rond dier dat je alleen recht van voren ziet (`RECHT`: een achtste slag naar je toe gedraaid). `plaat()` bouwt hem voor elke kant opnieuw, zodat alleen zijn kop en zijn arm omdraaien en het licht blijft kloppen, en `_snij()` haalt weg wat achter de balie zit. Een lok van zijn manen is een staafje
  met een eigen groep: dan komt er een lijntje tussen. Een kleur door iets heen (het glas van zijn bril) teken je in `_gezicht()` met `lerp` over wat er al staat.

- `beer.gd` en `wasbeer.gd` zijn de beer en de wasbeer van Leesspel (die heten hier nu `brom.gd` en `tinus.gd`), met andere kleren. Bij de beer is een houding twee dingen: waar hij is (`PLEK`) en wat hij doet (`DOE`); `SAMEN` zegt welke er samen zijn, en
  `beer@bed.gd` is dan drie regels. Hangt er iets onder de vloer (een been naast een kruk), bouw hem dan hoger en zet de plaat weer omlaag (`LUCHT`): onder de vloer tekent `dier_rond.gd` niets.

**Iemand met iets in zijn armen** is een bestand `<wie>@<iets>.gd` dat van hem erft, met in `houdingen()` alleen wat hij er zo mee doet. Hij krijgt een eigen vel, en het oude blijft zoals het is. Kijk in `tuinman@thee.gd`, `rana@handdoeken.gd` en
`nabil@bankje.gd`. **Een houding erbij voor iemand uit verhaal 1** komt in een tweede vel: `baba2.gd` bakt `baba/springt` in `dieren/baba2.png`, en het spel kijkt daar vanzelf (`Platen._vel`). Zo blijft het eerste bezoek klein.

- **Het lijf** (`<id>.gd`): `gegevens()` = kleuren, looptempo, ogen, kleding, eigen grapje; `model()` bouwt het lijf op het raster van de hond: x van staart naar
  neus (0 tot 29), y omhoog, z opzij (hart 7,5), voetpunt (13, 0, 7,5). Bouwstenen: `ell` (bol), `bx` (blok), `staaf`, `blad` (oor, vleugel), `hals`, `poten`,
  `verf`. Alles staat uitgelegd boven in `kern/dier.gd`. Tel `hx` en `hy` op bij alles van de kop, dan kijkt, hapt en praat hij vanzelf.
- **Houdingen** (23, plus je grapje): `rust knipper kijk zit slaaptA/B blijA/B sip schrikA/B juichA/B praatA/B wijs wuifA/B loopA/M/B hap1/2`. Wat ze doen staat in
  `p`: `oor staart mond oog stap zweef poot steiger hop zit lig adem` (zie `POSE` in `kern/gasten.gd`). Een viervoeter hoeft alleen naar `oor` en `staart` te kijken; `poten()`,
  zitten, liggen en steigeren gaan vanzelf. Staat hij rechtop, zet dan `"staat": "twee"` en teken `zit`, `lig`, `adem`, `stap`, `zweef`, `poot` en `steiger` zelf:
  kijk hoe `kern/gasten_kangoeroe.gd` dat doet (`bot()` rekent uit waar heup, borst en kop zitten).
- **Rond dier**: wordt je dier in voxels een doos met treden, laat het dan erven van `kern/dier_rond.gd` in plaats van `kern/dier.gd`. Je bouwt het lijf uit gladde
  vormen (`_bol _staf _blad _bus _doos`, kleurvlekken met `_kleur`) die per pixel getekend worden, met hetzelfde licht en dezelfde rand. Draai de kop een beetje naar de kijker
  (`_stelsel(..., draai)` rond 0,35), dan zie je beide ogen. Voorbeelden: `dieren/olifant.gd`, `dieren/brom.gd`, `dieren/tinus.gd`. `groot` zet de maat; ogen blijven even groot,
  dus een klein dier heeft vanzelf grote ogen. Zet `groot` nooit boven 1,08: `_kijk` geeft elke vorm een vast vak op het beeld, en daarbuiten valt er een stuk af. Een reus bouw je met grotere maten (`leeuw.gd`). Andere ogen: `oogkaart`.
- **Een eigen grapje**: twee houdingen `<naam>A` en `<naam>B` in `"eigen"`. Het spel speelt ze met `doe("<naam>")`. Met een `<naam>M` erbij is het eerst A, dan M, en dan blijft het B
  (Baba strijkt een lucifer af).
- **Iets vasthouden of ergens op zitten**, en intussen gewoon lopen, praten en knipperen: teken die houdingen in `"eigen"`, en geef ze in `"ook"` de naam `<id>@<iets>/<houding>`. Zo zijn
  `baba@theepot` en `nabil@kruk` gemaakt: voor het spel is dat een dier als elk ander, en het vel blijft hetzelfde.
- **Een stukje van een dier** (een hoofd boven een muur, een staart uit een mand) is een losse plaat in `onderdelen/figuren.gd` (verhaal 2: `figuren2.gd`). De houding daarvoor zet je in `"los"`: dan komt ze niet in het
  vel van het dier. `_snij()` haalt weg wat achter de rand zit. Waar zo'n plaat in het spel hangt staat in de `.json` van de plek.
- **Alles samen draaien, schuiven of vergroten** (een rond dier): `kern/dieren/_zet.gd`. Baba staat er zo een beetje mee naar je toe, Rana kreeg er haar grote kop van.
- **Kleding**: stukken uit `kern/gasten_kostuum.gd` in `"kleding"` (hoeden, sjaals, brillen, jasjes; komen ook op het portret), geplaatst met `ankers()`. Iets heel
  eigens (een pet, een schort met verf) teken je in `model()` of `erbij()`, en nog eens in het portret.
- **Kleine dingen** (neus, bril, knoop) worden in voxels een vlek. Zet in `model()` een `merk("naam", z, y)` en teken ze in `pixels()`: ze gaan mee met elke
  houding. Ze komen boven op alles, dus kies een plek waar niets voor zit. `merk("bek", ...)` en `merk("rug", ...)` komen als `anker` in de `.json`: daar kan het spel iets in de bek of op de rug tekenen.
- **Portret** (`<id>_portret.gd`): 88 x 97, van voren. `maten()` = waar ogen, mond, hoed en hals zitten, `kop(m)` tekent oren, kop, `_ogen(m)`, snuit, neus,
  `_mond(m)`; `voor(m)` wat over de hoed hangt. De zeven gevoelens, praten en knipperen komen vanzelf; laat de oren meedoen met `oor`. Voor een slurf: kijk
  in `dieren/olifant_portret.gd`; voor een snavel naar `_snavel` en `_vogel` in `kern/portret.gd`. Maak dan zelf `_mond` en `_poot`.
- **Maat**: een dier is ongeveer 50 x 47 px in rust, rechtop hoogstens 70 hoog. Groot of klein maak je door het model groter of kleiner te bouwen, niet met een schaal.
- **Kijk op het vel**: is hij in een oogopslag een ander dier dan zijn buren; zie je de ogen in elke houding; komen de voeten op dezelfde hoogte als die van het konijn;
  is hij van achteren ook herkenbaar, en staat hij ook daar op al zijn voeten, recht boven zijn schaduw (Stip stond er eerst op een been); past het portret bij het lijf? `LET OP` in de uitvoer noemt gelijke beeldjes en voeten naast het voetpunt.
- `"plek"` in `gegevens()` kiest de plek op het vel; bestaat die hier niet, dan wordt het de kade. Namen met een `_` ervoor (het sjabloon) komen niet in het spel maar in `tmp/kunst/beeld/`.

## Een van de zes in het spel (hond, poes, konijn, gans, vos, muis)

Jij bent het konijn, Baba en Rana zijn een poes, en Stip gebruikt de houdingen van de muis voor haar kop. Deze zes zijn ronde dieren (`kern/dier_rond.gd`), elk met een eigen bestand in `kern/gast/`: `konijn_rond.gd`, `muis_rond.gd`,
`poes_rond.gd`, `hond_rond.gd`, `vos_glad.gd` en `gans.gd`. Ze komen uit Leesspel; het konijn in het spel is nog precies dat van daar.

**Zo zet je er een in het spel:** maak er een nieuw dier van, dat van hem erft. Dan geldt alles van hierboven ("Een dier maken"), en hoef je nergens een lijst bij te houden.

```gdscript
# kern/dieren/<id>.gd
extends "res://kern/gast/muis_rond.gd"
func gegevens() -> Dictionary: return super().merged({"loop": [1.5, 0.28, 1.8]}, true)      # wat je hier niet verandert is zoals bij de muis
```

Het portret is net zo'n bestand (`kern/dieren/<id>_portret.gd`): kijk in `rana_portret.gd` hoe die de poes uit `kern/portret.gd` gebruikt (`kind = "poes"`, dan kloppen neus en mond). Dat dit
echt hetzelfde dier geeft is nagekeken op het konijn: 120 platen kwamen er zo tot op het beeldpunt uit zoals ze nu in het spel zitten.

**Verander je het dier zelf** (`poes_rond.gd`), dan verandert het voor iedereen die ervan erft: Baba en Rana. Bak die daarna allebei opnieuw. (`muis_rond.gd` en de mond en de blos van `muis` in `portret.gd`: Stip.) Zo kijk je naar de poes zonder schort of strik:

```bash
cd gereedschap/kunst
./keur.sh dier poes                          # een tel of tien, het spel blijft zoals het is. Bekijk in tmp/keur/:
                                             #   dier-poes.png         alle houdingen op telefoonmaat en op 1x
                                             #   dier-poes-3x-1.png    alle houdingen in vier richtingen op 3x (en -2, -3)
                                             #   dier-poes-rollen.png  twaalf platen van elke rol die Leesspel ervan heeft
./keur.sh dier poes schrikA sip              # alleen deze houdingen
```

- **Het portret is het voorbeeld** (`_konijn()`, `_muis()` en `_poes()` in `kern/portret.gd`): zelfde oren, snuit, tekening en kleuren, en hetzelfde licht.
- **Een houding** is waar heup, kop, armen en voeten zijn. Bij de muis staat dat in `DOE`, bij de poes in `_stand()`, bij het konijn in `skelet()`; de rest komt uit `POSE` in `kern/gasten.gd`. Van achteren draait de kop een beetje van je weg
  (`achter`): zo zie je allebei de oren.
- **Neus, ogen en snorharen** zijn losse pixels over het lijf heen: `_gezicht()`.
- **Stip** (`kern/dieren/stip.gd`) heeft een eigen tabel: `DOET`, met haar heup, armen, achterpoten en staart in elke houding, en wat daar niet staat is als in `RUST`. Lopen is bij haar springen: vier beeldjes, `hupA` tot `hupD`,
  en de stip aan haar staart komt er steeds een beeldje achteraan (`na1` tot `na4` in `STAARTEN`). `spel/kern/hup.gd` zegt wanneer welk beeldje te zien is. Een gevoel erbij op een portret, zoals haar `luistert`: `ERBIJ` in `kern/portret.gd`.
  Hoe ze eruitziet staat in een tabel, `UITERLIJKEN`. Onder een bord hangt haar staart achter haar plank: daarvoor zijn er platen zonder staart (`plank_<houding>`, uit `OP_DE_PLANK`), en de staart apart in vijf standen
  (`plank_staart0` tot `4`). Waar haar stip in elke houding is komt vanzelf als `anker` in `stip.json`: het spel laat hem daar oplichten, en houdt hem van de letters af.
- `PAK` (`kern/gasten_kostuum.gd`) en `ROLLEN` (`kern/gasten_rollen.gd`) zijn de kostuums en de bijfiguren van Leesspel. Baab gebruikt ze niet: wat Baba, Rana en Nabil dragen staat in hun eigen bestand.

## Wat er uit een plek komt (voor wie het spel bouwt)

`spel/plekken/<id>/`: `achter.png`, soms `voor.png` en `avond.png`, `dingen.png` + `.json`, `plek.json`; `spel/plekken/index.json`
somt de plekken op. Laden gaat met `spel/kern/platen.gd`. Naast wat jij in `gegevens()` zette staat er in `plek.json`:

- `blok`: `[x0, z0, x1, z1]` van wat op de loopvloer staat; daar lopen dieren omheen.
- `avond`: `tint` en `lichtjes` `[px, py, straal]`, met een kleur `"#rrggbb"` erachter als het licht niet gewoon geel is. Het spel kleurt alles wat los
  staat met dezelfde som als hier (`spel/schermen/wereld/avond.gdshader` = `_avondkleur` in `kern/plekbouw.gd`; verander ze samen).
- een ding met `avond`: die plaat is al avondkleurig; teken haar 's avonds zonder tint in plaats van `beeld[0]`. Is `avond` gelijk aan `beeld[0]`, dan geeft
  het ding zelf licht en blijven alle beeldjes helder.
- een grapje met `ding` en `vlak`: `vlak` is het tikvlak, `ding` wat er beweegt. `{"terug": true}` zet alles terug na `schuif` of `weg`.

Alle dieren staan op dezelfde maat (`MAAT` in `kern/gasten_maat.gd`: 0,75 van het raster waarop ze getekend zijn), dus een pixel van een dier is even groot als een van het decor.
Voetpunt, `anker` en `loop` in de `.json` van het dier rekenen mee; portretten niet.
