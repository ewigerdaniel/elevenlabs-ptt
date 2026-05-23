# elevenlabs-ptt

> Push-to-Talk-Diktat für Linux X11, mit ElevenLabs Scribe als Backend.

*[English version: README.md](README.md)*

Taste halten, sprechen, loslassen — der transkribierte Text wird direkt ins gerade aktive Fenster getippt.

## Warum es das gibt

Es existieren gute Speech-to-Text-Tools für Linux (OpenWhispr, Voxtype, Handy, Vocalinux), aber sie nutzen alle **lokale Whisper-Modelle**. Die zwei Tools, die die ElevenLabs-Scribe-API ansprechen, sind plattformgebunden:

- [`elevenscribe`](https://github.com/leopiney/elevenscribe) — nur macOS.
- [`hyprwhspr`](https://github.com/goodroot/hyprwhspr) — nur Wayland.

Wer auf **Linux Mint, Ubuntu, Debian, Fedora oder einer beliebigen Distro mit X11-Session** unterwegs ist und ElevenLabs-Scribe-Qualität haben will (für Deutsch und viele andere Nicht-Englisch-Sprachen oft spürbar besser als lokales Whisper), hatte bisher keine fertige Lösung. Diese hier füllt die Lücke.

## Status

Getestet auf **Linux Mint 21.3 Cinnamon (X11)**. Sollte auf jedem X11-Desktop mit PipeWire oder PulseAudio laufen. **Wayland wird nicht unterstützt** — `xdotool` kann keinen Text in Wayland-Fenster schicken.

## Schnellstart

```bash
git clone https://github.com/REPO_PLACEHOLDER/elevenlabs-ptt
cd elevenlabs-ptt
./install.sh
$EDITOR ~/.config/elevenlabs-stt/config.ini   # API-Key eintragen
systemctl --user enable --now elevenlabs-ptt.service
```

Dann den Hotkey (Default: **rechte Strg**) halten, sprechen, loslassen. Der Text erscheint in dem Fenster, das gerade Fokus hat.

API-Key gibt's unter <https://elevenlabs.io/app/settings/api-keys>.

## Konfiguration

`~/.config/elevenlabs-stt/config.ini`:

| Feld | Default | Beschreibung |
|---|---|---|
| `api_key` | — | Dein ElevenLabs-API-Key (Pflicht) |
| `hotkey` | `right_ctrl` | Taste, die gehalten wird (siehe unten) |
| `model_id` | `scribe_v2` | `scribe_v2` (beste, Jan 2026) oder `scribe_v1` |
| `language_code` | *(leer)* | ISO-639-1-Code erzwingen (z.B. `de`, `en`). Leer = Auto-Erkennung |
| `sample_rate` | `16000` | Sample-Rate der Aufnahme in Hz |
| `min_recording_seconds` | `0.3` | Aufnahmen kürzer als das werden verworfen |
| `max_recording_seconds` | `120` | Harte Obergrenze der Aufnahmedauer |
| `type_delay_ms` | `8` | xdotool-Verzögerung pro Zeichen; erhöhen, wenn Zeichen verschluckt werden |

### Hotkey-Optionen

Alles aus [pynputs `Key`-Enum](https://pynput.readthedocs.io/en/latest/keyboard.html#pynput.keyboard.Key). Häufige Wahl:

- `pause` — selten, kollidiert fast nie
- `scroll_lock` — dito
- `right_ctrl` / `right_alt` / `right_shift` — bequem, kann aber Shortcuts auslösen
- `f9`, `f10`, … — F-Tasten (manche Apps belegen sie)
- `menu`, `insert`
- Einzelne Zeichen: `a`, `b`, … (nicht empfohlen — kollidiert mit normalem Tippen)

## CLI

```bash
elevenlabs-ptt --version
elevenlabs-ptt --list-devices     # verfügbare Mikrofone anzeigen
elevenlabs-ptt --config /pfad/zur/anderen.ini
```

`ELEVENLABS_PTT_LOG=DEBUG` für ausführliche Logs.

## Fehlerbehebung

**Der Service läuft, aber beim Tastendruck passiert nichts.**
Möglicherweise hat der systemd-User-Service keinen Zugriff auf `$DISPLAY`. Erst mal im Vordergrund testen:

```bash
~/.local/bin/elevenlabs-ptt
```

Wenn das funktioniert, der Service aber nicht: in `~/.config/systemd/user/elevenlabs-ptt.service` die `DISPLAY=` / `XAUTHORITY=` Zeilen anpassen.

**Beim Transkribieren kommt eine `xdotool-Fehler`-Meldung.**
Du bist vermutlich in einer Wayland-Session. Mit `echo $XDG_SESSION_TYPE` prüfen. Am Login-Bildschirm eine X11-Session wählen ("Cinnamon (Software Rendering)" oder ähnlich — dein DM bietet eine an).

**Kein Mikrofon gefunden / `Mikro-Fehler`.**
`elevenlabs-ptt --list-devices` prüfen. Wenn dein Mikro nicht das Default-Gerät ist, in den Sound-Einstellungen als Default setzen oder ein Issue aufmachen (ein `input_device`-Config-Feld ist machbar).

**ElevenLabs antwortet mit HTTP 401.**
API-Key in `~/.config/elevenlabs-stt/config.ini` prüfen. Service nach Config-Änderung neu starten: `systemctl --user restart elevenlabs-ptt.service`.

## Einschränkungen

- **Nur X11.** Wayland bräuchte `ydotool` (uinput per root) oder portal-basiert; aktuell nicht implementiert.
- **Nur online.** Jede Transkription ist ein Roundtrip zu ElevenLabs. Kein Netz = kein Diktat.
- **API-Kosten.** ElevenLabs rechnet pro Audiominute ab. Verbrauch im Blick: <https://elevenlabs.io/app/usage>.
- **Kein Streaming.** Jede Aufnahme wird beim Loslassen als ein Batch geschickt (gut für kurzes Diktieren, nicht für Live-Untertitel).

## Mitmachen

Pull Requests willkommen. Stil: `ruff check .` muss durchgehen.

Sinnvolle Issues:
- Läuft es auf einer Nicht-Mint-Distro? Bestätigung oder Bug melden.
- Wayland-Workaround.
- Toggle-Modus (einmal drücken = Start, nochmal = Stop).
- Konfigurierbares Eingabegerät.

## Lizenz

MIT — siehe [LICENSE](LICENSE).
