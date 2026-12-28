# Hapslokodil (werktitel)

Een 3D low-poly dobbel- en geheugenspel voor Android. Een kleuter van 4 en een ouder spelen samen, om de beurt, op één toestel. Wie de langste krokodil voert, wint.

Het spel heeft een eigen naam, eigen figuren en eigen vormgeving. Gebruik nergens namen, tekeningen of logo's van bestaande spellen.

## Techniek

- Godot, nieuwste stabiele 4.x, met GDScript (getypeerd).
- Renderer: Compatibility. Doel: 60 fps op een Pixel 8.
- Liggend scherm, volledig offline. Geen accounts, advertenties, aankopen, tracking of internetrechten.
- Leg de gebruikte Godot-versie vast in `README.md` en wijzig die niet zonder overleg.

## Spelregels

**Klaarzetten**
- 2 spelers, elk met een eigen kleur krokodil: kop en staart, nog zonder tussenstukken.
- 12 tegels, dicht, in een raster van 4 x 3, elke keer willekeurig geschud.
- 6 diersoorten, elk 2 keer: 2 landdieren, 2 waterdieren en 2 luchtdieren.

**Een beurt:** tik op de dobbelsteen. Die heeft zes vlakken:

| Vlak | Wat gebeurt er |
|---|---|
| Land | Draai 1 tegel om. Landdier? Dan groeit je krokodil 1 stuk. |
| Water | Hetzelfde, met een waterdier. |
| Lucht | Hetzelfde, met een luchtdier. |
| Regenboog | Draai 1 tegel om. Elk dier is goed. |
| Lachende krokodil | Pak 1 stuk van de andere krokodil. |
| Kiespijn | Sla deze beurt over. |

Daarna is altijd de ander aan de beurt.

**Uitzonderingen**
- Verkeerd dier: de tegel blijft ongeveer 2 seconden zichtbaar en draait dan terug op dezelfde plek.
- De dobbelsteen kan geen land, water of lucht gooien als daar geen dieren meer van liggen.
- Heeft de ander geen stukken, dan werkt de lachende krokodil als regenboog.
- Het spel eindigt zodra de laatste tegel is gepakt.
- Bij gelijke lengte winnen beide spelers.

**Instelling voor de ouder:** stukken pakken aan of uit. Uit betekent dat de lachende krokodil als regenboog werkt.

## Ontwerpregels voor een kleuter

- Geen tekst nodig om te spelen: gebruik beeld, beweging en geluid.
- Knoppen en tegels minstens 15 mm groot, met ruimte ertussen.
- Eén duidelijke actie tegelijk. Wat aangetikt kan worden, beweegt zachtjes.
- Laat altijd zien wie er aan de beurt is, met de kleur en de krokodil van die speler.
- Geen tijdsdruk. Extra tikken of tikken op de verkeerde plek doen niets kapots.
- Fouten zijn grappig, nooit bestraffend. Geen harde of enge geluiden.
- Aan het eind juichen beide krokodillen. De stukken worden een voor een geteld.
- De ouderinstellingen openen pas na 3 seconden ingedrukt houden.

## Opzet van de code

- `scripts/rules/`: spelregels, zonder afhankelijkheid van scènes of beeld. De willekeur krijgt een seed mee, zodat elk spel na te spelen is.
- `scripts/view/`: animatie, camera, geluid en invoer. Het beeld volgt de spelregels en beslist nooit zelf.
- `data/animals/`: een resource per dier met id, categorie, model en geluid. Een dier toevoegen mag geen codewijziging vragen.
- `scenes/`, `assets/`, `tests/`: scènes, modellen en geluid, en tests.
- De krokodil bestaat uit losse delen: kop, tussenstuk en staart. Elk aantal stukken van 0 tot en met 12 moet in beeld passen.
- Sla instellingen op met een versienummer.

## Beeld en geluid

- Low poly, effen kleuren, ronde vriendelijke vormen, zacht daglicht, een klein eiland in zee.
- Begin met simpele vormen en gekleurde blokken. Vervang die pas als ik zeg dat het spel leuk speelt.
- Gebruik alleen assets met een CC0-licentie of eigen werk. Noteer bron en licentie in `assets/CREDITS.md`.
- Afbeeldingen van GPT Image zijn alleen voor 2D: icoon, titelscherm en knoppen. Niet voor 3D-modellen.

## Testen

Draai na elke wijziging:

1. De tests van de spelregels, inclusief alle uitzonderingen hierboven.
2. Een simulatie van 1000 willekeurige spellen. Elk spel moet eindigen en het totaal aantal stukken en tegels moet altijd 12 zijn.
3. Bij beeldwijzigingen: start het spel, maak screenshots en bekijk ze echt. Godot rendert niets in headless-modus, dus gebruik hiervoor een virtueel scherm.

Zeg nooit dat iets werkt als je het niet hebt uitgevoerd. Meld wat je niet kon testen.

## Werkwijze

- Praat Nederlands met mij. Code en bestandsnamen in het Engels.
- Eén kleine, geteste stap tegelijk. Stop na elke mijlpaal en wacht op mijn reactie.
- Voeg niets toe waar ik niet om vroeg. Zet ideeën in `IDEAS.md`.
- Maak een Git-commit per werkende stap.
- Lukt iets na 3 pogingen niet, stop dan en leg uit wat je hebt geprobeerd.
- Vraag toestemming voordat je software installeert of iets van internet downloadt.
- Zet sleutels, wachtwoorden en keystores nooit in Git.

## Mijlpalen

1. **Spelregels:** logica en tests, nog zonder beeld.
2. **Speelbaar met blokken:** een volledig spel van begin tot eind.
3. **Op mijn telefoon:** een debug-APK die ik kan installeren.
4. **Bijschaven:** tempo en bediening, na het spelen met mijn zoontje.
5. **Mooi maken:** echte modellen, animaties en geluid.

Pas daarna: meer dieren, meer tegels, een computertegenstander of andere eilanden.

## Stand van zaken (28 december 2026)

Versie `420b6e0` staat op mijn telefoon. Mijlpalen 1 tot en met 3 zijn klaar. Van mijlpaal 5 zijn eigen modellen, animaties en geluid al gemaakt, en de computertegenstander is er op mijn verzoek ook al.

**Nu aan de beurt:** mijlpaal 4. Ik speel met mijn zoontje en geef daarna opmerkingen over begrip, tempo, bediening, stukken afpakken, de computer en de lengte van een spel. Wacht daarop.

### Keuzes die vastliggen

- De zes dieren: leeuw en olifant, haai en octopus, papegaai en vlinder. Geen "vis": dat is een te grote verzamelnaam.
- Het kind (speler 0, oranje) begint. Speler 1 is paars, of de robotkrokodil als je tegen de computer speelt.
- Alle zes vlakken van de dobbelsteen hebben gelijke kans, behalve vlakken die niet meer kunnen. Gepakte tegels laten een gat achter; de rest schuift niet op.
- Voor en na elk spel kies je met twee plaatjes: samen spelen of tegen de computer. Er is geen aparte herhaalknop.
- De computer kent alleen tegels die al open lagen en onthoudt ongeveer een derde (`MEMORY_CHANCE` in `computer_player.gd`).
- Regenboogvlak: de drie icoontjes van land, water en lucht samen. Kiespijnvlak: een krokodil met kiespijn. De dobbelsteen lijkt op een echte en heeft een zachte schaduw die niet over de krokodil valt.
- De krokodil eet de tegel echt op, in drie happen.
- Het tandwiel is klein getekend, maar het aanraakvlak blijft 17 mm.

### Stijl

- Kleiachtige, ronde figuren op een zandeiland. Qua sfeer richting het bordspel dat ik liet zien, maar met een eigen ontwerp: groene staande krokodillen met een sjaal, geen propellerpet en geen gympen.
- Geluid: elk dier heeft een eigen instrument en wijsje in dezelfde sfeer (tuba, trombone, contrabas, marimba, fluit, klokkenspel). Dit en het volume zijn goedgekeurd.
- Geen echte dierenopnames: dan wordt het verschil tussen bijvoorbeeld de leeuw en de vlinder te groot. Nagemaakte stemmen klonken blikkerig. Mogelijk later: onze eigen stemmen, opgenomen met de Recorder-app.

### Handig om te weten

- Beeldbestanden (`.scn`) niet met de hand wijzigen: pas `tools/art/` aan, draai `bake.gd` en daarna `godot --headless --path . --import`. Importeer ook na nieuwe geluiden.
- Screenshots van een heel spel; laat `--computer` weg voor samen spelen:
  `xvfb-run -a -s "-screen 0 1200x540x24" godot --path . --rendering-driver opengl3 --audio-driver Dummy --script res://tests/run_playthrough.gd -- --computer --screenshots=MAP`
- Meldingen over vsync, ALSA en "resources still in use at exit" zijn onschuldig.
- Geluid controleren: start Godot met `--write-movie MAP/s.png --fixed-fps 15` en meet het volume in de wav die erbij komt. Claude kan niet luisteren, dus ik beoordeel de klank.
- `adb` staat in `~/Android/Sdk/platform-tools/`. De poort van draadloze foutopsporing verandert steeds. Vindt `./deploy.sh` de telefoon niet, vraag dan om de poort. Opnieuw koppelen is meestal niet nodig.
- Beeldsnelheid op de telefoon meten: `adb shell dumpsys SurfaceFlinger --latency LAAG`, met de SurfaceView-laag (BLAST) van het spel. Versie `2a2f859` haalde rond 60 fps, met vier late beeldjes in acht metingen (traagste 33 ms, oorzaak onbekend). Versie `420b6e0` is op de telefoon niet gemeten.
