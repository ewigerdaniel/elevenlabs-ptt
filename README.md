# elevenlabs-ptt

> Push-to-talk dictation for Linux X11, powered by ElevenLabs Scribe.

*[Deutsche Version: README.de.md](README.de.md)*

Hold a hotkey, speak, release — the transcribed text is typed straight into the currently focused window.

## Why this exists

There are several good speech-to-text tools for Linux (OpenWhispr, Voxtype, Handy, Vocalinux), but they all use **local Whisper-style models**. The two existing tools that *do* call the ElevenLabs Scribe API are platform-locked:

- [`elevenscribe`](https://github.com/leopiney/elevenscribe) — macOS only.
- [`hyprwhspr`](https://github.com/goodroot/hyprwhspr) — Wayland only.

If you are on **Linux Mint, Ubuntu, Debian, Fedora, or anything else still running an X11 session** and want ElevenLabs Scribe quality (often noticeably better than local Whisper for German and other non-English languages), there was no off-the-shelf option. This is that option.

## Status

Tested on **Linux Mint 21.3 Cinnamon (X11)**. Should work on any X11 desktop with PipeWire or PulseAudio. **Wayland is not supported** — `xdotool` cannot inject text into Wayland windows.

## Quickstart

```bash
git clone https://github.com/REPO_PLACEHOLDER/elevenlabs-ptt
cd elevenlabs-ptt
./install.sh
$EDITOR ~/.config/elevenlabs-stt/config.ini   # paste your API key
systemctl --user enable --now elevenlabs-ptt.service
```

Then hold your hotkey (default: **right Ctrl**), speak, release. The transcript is typed into whatever window has focus.

Get an ElevenLabs API key at <https://elevenlabs.io/app/settings/api-keys>.

## Configuration

`~/.config/elevenlabs-stt/config.ini`:

| Field | Default | Description |
|---|---|---|
| `api_key` | — | Your ElevenLabs API key (required) |
| `hotkey` | `right_ctrl` | Key to hold for push-to-talk (see below) |
| `model_id` | `scribe_v2` | `scribe_v2` (best, Jan 2026) or `scribe_v1` |
| `language_code` | *(empty)* | Force ISO 639-1 code (e.g. `de`, `en`). Empty = auto-detect |
| `sample_rate` | `16000` | Recording sample rate in Hz |
| `min_recording_seconds` | `0.3` | Discard recordings shorter than this |
| `max_recording_seconds` | `120` | Hard cap on recording length |
| `type_delay_ms` | `8` | xdotool per-character delay; raise if characters get dropped |

### Hotkey options

Anything in [pynput's `Key` enum](https://pynput.readthedocs.io/en/latest/keyboard.html#pynput.keyboard.Key) works. Common picks:

- `pause` — rare, almost never conflicts
- `scroll_lock` — same
- `right_ctrl` / `right_alt` / `right_shift` — convenient but may trigger app shortcuts while held
- `f9`, `f10`, … — F-keys (apps may also bind these)
- `menu`, `insert`
- Single character: `a`, `b`, … (not recommended — collides with typing)

## CLI

```bash
elevenlabs-ptt --version
elevenlabs-ptt --list-devices     # show available microphones
elevenlabs-ptt --config /path/to/other.ini
```

Set `ELEVENLABS_PTT_LOG=DEBUG` for verbose logging.

## Troubleshooting

**The service starts but nothing happens when I press the key.**
The systemd user service might not have access to `$DISPLAY`. Try running it in the foreground first:

```bash
~/.local/bin/elevenlabs-ptt
```

If that works but the service doesn't, edit `~/.config/systemd/user/elevenlabs-ptt.service` and adjust the `DISPLAY=` / `XAUTHORITY=` lines for your setup.

**`xdotool-Fehler` notification on transcription.**
You are probably in a Wayland session. Confirm with `echo $XDG_SESSION_TYPE`. Log out and pick an X11 session at the login screen ("Cinnamon (Software Rendering)" or similar — your DM should offer one).

**No microphone found / `Mikro-Fehler`.**
Check `elevenlabs-ptt --list-devices`. If your input device is not the default, either set it as the default in your sound settings, or open an issue (a `input_device` config field is feasible).

**ElevenLabs returns HTTP 401.**
Check your API key in `~/.config/elevenlabs-stt/config.ini`. Service must be restarted after editing the config: `systemctl --user restart elevenlabs-ptt.service`.

## Limitations

- **X11 only.** Wayland support would need `ydotool` (root-level uinput) or a portal-based approach; not currently implemented.
- **Online only.** Every transcription is a round-trip to ElevenLabs. Network outage = no dictation.
- **API costs.** ElevenLabs charges per minute of audio. Watch your usage at <https://elevenlabs.io/app/usage>.
- **No streaming.** Each release ends a recording and sends it as one batch (fine for short dictation, not for live captioning).

## Contributing

PRs welcome. Style: `ruff check .` should pass.

Useful issues to open:
- Working on a non-Mint distro? Confirm or report.
- Wayland workarounds.
- Toggle mode (press once to start, again to stop).
- Configurable input device.

## License

MIT — see [LICENSE](LICENSE).
