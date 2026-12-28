# Hapslokodil (werktitel)

Een 3D low-poly dobbel- en geheugenspel voor Android, voor een kleuter en een ouder samen.
De spelregels en afspraken staan in [CLAUDE.md](CLAUDE.md).

## Vastgelegde versies

| Onderdeel | Versie |
|---|---|
| Godot | 4.8-stable (standaardversie, zonder .NET) |
| OpenJDK | 21 |
| Android SDK | platform 36, build-tools 36.1.0 |
| App-ID | `nl.tandriessen.hapslokodil` |

Wijzig deze niet zonder overleg.

## Testen

`./test.sh` draait de tests van de spelregels en een simulatie van 1000 willekeurige spellen.

## Modellen, icoon en geluiden maken

De tekeningen van alle modellen staan in `tools/art/art.gd`. Na een wijziging daarin:

```bash
godot --headless --path . --script res://tools/art/bake.gd
xvfb-run -a godot --path . --rendering-driver opengl3 --script res://tools/art/render_icon.gd   # app-icoon
python3 tools/sound/make_sounds.py                                                              # geluiden
```

## Bouwen

`./build.sh` draait eerst de tests, maakt dan een ondertekende APK in `build/` en controleert de handtekening, het app-ID, de versie en dat er geen internetrecht in zit.
De versienaam komt uit de Git-tag, de versiecode is het aantal commits. Niet-gecommitte wijzigingen geven `-dirty` in de naam.

Nodig buiten de repository:

- `~/.local/bin/godot` en de exportsjablonen in `~/.local/share/godot/export_templates/4.8.stable/`
- de Android SDK in `~/Android/Sdk`
- `release.keystore` en `signing.env` in `~/.config/hapslokodil/`. Zonder deze sleutel kan een geïnstalleerde app niet meer worden bijgewerkt.

## Naar de telefoon

Zet op de telefoon Ontwikkelaarsopties > Draadloze foutopsporing aan.

1. Eenmalig koppelen: `./deploy.sh pair IP:POORT CODE`
2. Installeren of bijwerken: `./deploy.sh`. Wordt de telefoon niet gevonden, gebruik dan `./deploy.sh IP:POORT` met het adres op het hoofdscherm van Draadloze foutopsporing.
