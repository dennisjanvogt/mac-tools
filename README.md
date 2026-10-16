# mac-tools

A collection of small CLI tools I use on macOS — short shell/Python scripts that wrap common workflows: Bluetooth, audio, Wi-Fi, displays, DNS, YouTube downloads, notes, speech-to-text, system info, scene presets, academic papers, image generation, local LLM chat, plus CLI shells **and full SwiftUI source** for a personal Mac app suite (`dash`, `kanban`, `tafel`, `zeit`, `canwa`, `literatur`, `termine`).

> The scripts print German UI text (Hilfe, Statusmeldungen). Commands and flags are English. If you don't read German you'll still figure it out from the help screens.

## Install

```bash
git clone https://github.com/dennisjanvogt/mac-tools.git
cd mac-tools
./install.sh
```

`install.sh` symlinks:
- every script in `bin/` into `~/.local/bin/` (make sure that directory is on your `PATH`)
- every SwiftUI app source folder in `src/` into `~/.local/src/` (only relevant for the ConsultingOS apps — the `<tool> build` commands `swiftc` from there)

To uninstall: `./install.sh --uninstall`.

## Tools

Run `<tool> help` (or `--help`) on any of these for the full command list.

### System & terminal
| Tool | What it does |
| --- | --- |
| `cs` | Overview of everything on this Mac: own apps (installed / running), web apps and projects (port, running), own CLI tools by topic, and system tools. `cs apps\|web\|cli\|sys`, `cs -a`, `cs <search>`. |
| `pc` | One-screen system dashboard: hostname, OS, CPU, RAM, network, disk, battery, top processes, Ollama models, Docker containers. |

### Secrets / API keys
| Tool | What it does |
| --- | --- |
| `apikey` | Central API-key vault in the macOS Keychain, built for terminal use **and for coding agents** (Claude Code, Codex, opencode). `add`/`set`/`rm`/`rename`/`edit`, `list` (never shows secrets), `get`, `run --only a,b -- <cmd>` (inject exactly the keys a command needs as env vars; file-type keys become a path to a 600 temp file), `env --out .env` (write/merge a project .env with mode 600), `scan` (find keys scattered in `.zshrc`, `~/.config`, project `.env` files and import them), `export`/`import` (AES-256 encrypted backup for the second Mac, imports are validated strictly), `check` (validate keys against the provider API without showing them), `credits` (remaining balance: OpenRouter/DeepSeek/ElevenLabs via API, billing links for the rest), `providers` (env-var name + console URL for 40+ services), `agent-setup` (writes an instruction block into `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`, `~/.config/opencode/AGENTS.md` plus a Claude skill), `doctor`, `selftest` (73 checks in a throwaway keychain). Secrets are never accepted as CLI arguments; metadata lives in `~/.config/apikey/index.json`. Python 3.9+, stdlib only. |

### Smart home / hardware
| Tool | Requires | What it does |
| --- | --- | --- |
| `bt` | `blueutil` | Bluetooth: list/connect/disconnect/switch devices, on/off/toggle, status. |
| `audio` | `switchaudio-osx` | Audio routing: switch input/output, list devices, set volume, mute. |
| `wifi` | — | Wi-Fi: status, list, connect, disconnect, on/off, password of current network, internal+external IP, speedtest. |
| `screen` | `brightness` (optional) | Display: dark/light mode, mirror, brightness, resolution, lock. |
| `elgato` | — | Elgato Key Light (mDNS auto-discovery): on/off, brightness, color temperature, favorites, fades. |
| `micgain` | `swiftc`, `ffmpeg` | Mic preamp gain via CoreAudio (`micgain 72.5`), default input (`default`), noise measurement (`measure`: RMS, hum, hiss, LUFS). Built for the Elgato XLR Dock / Shure SM7B. |
| `scene` | — | Cross-tool presets — chain `screen`, `elgato`, `bt`, `audio` etc. into named scenes (`movie`, `work`, `sleep`, …). Stored in `~/.config/scenes/`. |

### Network
| Tool | What it does |
| --- | --- |
| `dns` | DNS toolkit: lookup (A/AAAA/MX/NS/TXT), resolve, flush cache, current server, switch provider (Cloudflare / Google / Quad9 / DHCP), speed test. |

### Media & downloads
| Tool | Requires | What it does |
| --- | --- | --- |
| `dl` | `yt-dlp`, `ffmpeg` | Download presets: video, audio (mp3), best-quality, with subtitles, thumbnail-only, list formats. Files go to `~/Downloads`. |
| `dictate` | `whisper-cpp` | Push-to-talk speech-to-text. Records, transcribes via local Whisper, copies result to clipboard. |
| `whisper` | `whisper-cpp` | Plain whisper.cpp wrapper for any audio file. Models stored in `~/.whisper/`. |

### Notes & papers
| Tool | What it does |
| --- | --- |
| `note` | Quick markdown notes: add, edit, list, search, show, delete. Stored in `~/Documents/Notizen/`. |
| `paper` | Academic paper helper: search Semantic Scholar, fetch arXiv PDFs + auto-generated BibTeX, look up by DOI, list/open local papers. Files go to `~/Documents/Paper/`. |

### AI / ML (need Python + GPU/MPS)
| Tool | Requires | What it does |
| --- | --- | --- |
| `translate` | `transformers`, `sentencepiece`, `torch` | Many-to-many translation via mBART-50. |
| `generate-image` | `diffusers`, `torch` | Stable Diffusion 3 Medium image generation. |
| `llama` | `transformers`, `torch` | Local Llama 3.2-3B chat. |

## Agents and `apikey`

```bash
apikey add openrouter          # once: paste the key (hidden input, or "z" = clipboard)
apikey scan --import           # or: sweep .zshrc / ~/.config / project .env files and import what you find
apikey agent-setup             # tell Claude Code, Codex and opencode where the keys live
```

From then on agents run `apikey list` to see what exists and `apikey run --only openrouter -- python3 main.py`
(or `apikey env --only openrouter --out .env`) to use a key without the secret ever appearing in the transcript.
Note for `run`: `$VAR` must be expanded inside the started command (`sh -c '… $OPENROUTER_API_KEY …'`), not by the
calling shell. Claude Code's sandbox can reach the Keychain; Codex's sandbox cannot, so Codex has to run `apikey`
with elevated permissions. Moving to another Mac: `apikey export` → copy the `.enc` file → `apikey import`.

### ConsultingOS apps

CLI wrappers + full SwiftUI source for a personal Mac app suite that talks to my private API at `1o618.com`. The Swift sources live in `src/<name>/main.swift`; `install.sh` symlinks each `src/<name>/` into `~/.local/src/<name>/` so the build commands work.

```bash
kanban build       # swiftc src/kanban/main.swift  ->  ~/Applications/Kanban.app
kanban open        # auto-builds if missing
```

**The apps will still not be useful to anyone but me** — every authenticated request goes to `https://1o618.com`, which is private. They're published as a reference for: keychain-shared auth across multiple Mac apps (`com.dennis.consultingos` — logging out of any one logs out of all), single-file SwiftUI apps compiled with plain `swiftc` (no Xcode project), and bash REST clients reading the same auth token.

| Tool | What it does |
| --- | --- |
| `dash` | Dashboard cards (weather, stocks, crypto, wiki, news, image search, YouTube tiles, Kanban sync, system stats). Reads `SERPER_API_KEY` from `~/.config/keys/search.env` for search-related cards. |
| `kanban` | Kanban board: list cards, todo/in-progress filter, add, move, done, archive, rm. |
| `tafel` | Whiteboard (Excalidraw via WKWebView): list/new/rm diagrams, list projects. |
| `zeit` | Time tracking: start/stop timer, log, projects, clients, add manual entry, weekly/monthly summary. |
| `canwa` | Image editor — SwiftUI shell hosting a Vite/React bundle (`src/canwa-web/`). Run `cd src/canwa-web && npm install && npx vite build` once before `canwa build`. |
| `literatur` | Literature/PDF reader (PDFKit). |
| `termine` | Calendar/appointments: list (today/week/month), next, add, rm. |

Each Swift file is a single-file SwiftUI app (30k–278k lines of source) — no Xcode project, no SPM manifest. Build with `swiftc -parse-as-library -O -framework SwiftUI <main.swift>`; the CLI does that for you.

## Dependencies in one shot

```bash
# Smart home / media
brew install blueutil switchaudio-osx brightness yt-dlp ffmpeg whisper-cpp

# AI tools (in a venv ideally)
pip install transformers sentencepiece torch diffusers
```

For `dictate` and `whisper`, drop ggml models into `~/.whisper/` (e.g. `ggml-base.bin`, `ggml-large-v3.bin`). See [whisper.cpp models](https://github.com/ggerganov/whisper.cpp/tree/master/models).

## Notes on `cs`

`cs` only displays tools that are actually on `$PATH` (`cs -a` also lists the missing ones, greyed out). Apps are checked by bundle path, web apps by project folder and listening port. The catalog inside `bin/cs` is opinionated — edit the `app` / `web` / `tool` / `sys` rows to match what you actually use. The layout adapts to the terminal width.

## Notes on `scene`

On first run `scene` writes three example presets to `~/.config/scenes/` (`movie.sh`, `work.sh`, `sleep.sh`). Edit them, or `scene add <name>` to make new ones. Each preset is a plain shell script, so any CLI on your `PATH` works.

## License

MIT — see [LICENSE](LICENSE).
