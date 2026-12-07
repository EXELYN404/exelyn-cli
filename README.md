```
░█▀▀░█░█░█▀▀░█░░░█░█░█▀█░░░█▀█░█▀▀░█▀▀░█▀█░▀█▀
░█▀▀░▄▀▄░█▀▀░█░░░░█░░█░█░░░█▀█░█░█░█▀▀░█░█░░█░
░▀▀▀░▀░▀░▀▀▀░▀▀▀░░▀░░▀░▀░░░▀░▀░▀▀▀░▀▀▀░▀░▀░░▀░
```

# EXELYN CLI

**A native Android/Termux build of the opencode AI coding agent — repackaged, rebranded, and maintained by [EXELYN 404](https://github.com/EXELYN404).**

Version **3.0.0** · Android 9+ (API 28) · aarch64 · MIT

[![License: MIT](https://img.shields.io/badge/license-MIT-2ea44f.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-Termux%20%C2%B7%20Android%209%2B-3fb950.svg)](https://termux.dev)
[![Release](https://img.shields.io/badge/release-3.0.0-1f6feb.svg)](../../releases)
[![Engine](https://img.shields.io/badge/engine-opencode%202.x%20%2F%201.19.x-8957e5.svg)](https://opencode.ai)

---

## What is EXELYN CLI?

EXELYN CLI is a **Termux distribution** of the open-source [opencode](https://opencode.ai) coding agent. It ships **native bionic (Android) binaries** with zero glibc dependencies, a full terminal UI, and a package layout that lets the current engine generation and the legacy one coexist on the same device.

This is a **packaging and distribution project**, not a fork of the agent's model logic. The engine itself stays upstream-compatible, so every provider, model, plugin, and configuration key that works with opencode works here too.

- **Native bionic runtime** — no glibc, no proot, no Linux container.
- **Full TUI** — the real terminal interface, rendered through a bionic `libopentui.so`.
- **Two generations side by side** — v2 mainline and v1 maintenance packages can be installed together.
- **Offline-friendly packaging** — all runtime libraries are bundled; nothing is fetched at first launch.
- **Same model catalog as upstream** — including the rotating free models on OpenCode Zen.

---

![EXELYN CLI v2 TUI on Termux](assets/screenshots/exelyn-agent-v2-tui.webp)

*The wordmark in current builds reads **EXELYN CLI**; this screenshot predates the wordmark change.*

> The **EXELYN CLI** wordmark is compiled into the v2 source build (`make family-v2-native` / `family-v2-compressed`). The legacy v1 and glibc-wrapper lines are revived from upstream binaries, so they keep the upstream splash.

Print the banner in your terminal:

```bash
bash scripts/exelyn-banner.sh
```

---

## Exelyn-0.7B (on-device model)

The v2 mainline packages include **Exelyn-0.7B**, a lightweight local model built by **EXELYN 404** from the Qwen3-0.6B-Instruct base and distributed as a **Q4_K_M GGUF** (~397 MB). It runs inside Termux through `llama-server`; no browser, no second app, no cloud request.

- **Always listed in v2** — the system config at `/etc/opencode/opencode.json` registers provider `exelyn-local` and model `exelyn-0.7b`, so `/models` shows **Exelyn-0.7B** even before the server starts.
- **On-demand start** — the first request to Exelyn-0.7B starts `llama-server` and waits for `/health`. The plugin stops it when `exelyn` exits, releasing its RAM.
- **First-run download** — when Exelyn-0.7B is the configured default, `exelyn` downloads the GGUF with a visible progress bar before opening the TUI. The download is resumable.
- **2 GB profile** — `--ctx-size 2048`, `--threads 4`, `--n-predict 512`, `--jinja` for tool calls, and **mlock off** so Android can reclaim pages instead of pinning ~400 MB.

Manual control:

```bash
exelyn-local install   # install llama-cpp/curl + download the GGUF
exelyn-local start     # start llama-server on 127.0.0.1:18080
exelyn-local status    # model path, endpoint, server state
exelyn-local stop      # release the model from RAM
```

Useful environment variables: `EXELYN_LOCAL_AUTOSTART=0|1|auto`, `EXELYN_MODEL_URL`, `EXELYN_MODEL_BYTES`, `EXELYN_MODEL_SHA256`, `EXELYN_LOCAL_CTX`, `EXELYN_LOCAL_THREADS`, `EXELYN_LOCAL_PORT`. Set `EXELYN_MODEL_BYTES=0` and `EXELYN_MODEL_SHA256=` when pointing `EXELYN_MODEL_URL` at a different build.

> v1 (`exelyn1*`) and the standalone rollback package do not ship the model or its config. When a v2 package is installed alongside, `exelyn1` reuses the same `exelyn-local` manager and system config.

> The official `Qwen/Qwen3-0.6B-GGUF` repository publishes Q8_0 only. The default Q4_K_M download therefore uses the `unsloth/Qwen3-0.6B-GGUF` mirror; override it with `EXELYN_MODEL_URL` if you host the file elsewhere.

---

## Package families

| Package | Generation | Runtime | Size | TUI | Notes |
|---|---|---|---|---|---|
| `exelyn` | v2 | Native bionic | ~66 MB | Full | Mainline, recommended |
| `exelyn-wrapper` | v2 | Bun-Termux loader | ~50 MB | Full | v2 wrapper appendix |
| `exelyn1` | v1 | Native bionic | ~40 MB | Full | v1 mainline |
| `exelyn1-wrapper` | v1 | glibc runtime payload | ~40 MB | Full | v1 wrapper appendix |
| `exelyn1-compressed` | v1 | Native bionic (UPX) | ~56 MB | Full | UPX-packed `.pkg.tar.gz` |

Within one generation, install **exactly one** of native / wrapper / compressed. v1 (`exelyn1*`) and v2 (`exelyn*`) may coexist.

> **Naming note.** The installed commands are **`exelyn`** (v2) and **`exelyn1`** (v1). The historical `opencode` / `opencode1` names are kept as compatibility symlinks so existing scripts keep working. Engine-owned identifiers — config roots, `OPENCODE_*` variables, model IDs and upstream URLs — intentionally keep their upstream names.

---

## Requirements

- Android 9.0+ (API 28)
- [Termux](https://termux.dev) from F-Droid or GitHub releases (not the Play Store build)
- aarch64 device
- ~200 MB for the CLI plus ~400 MB for the Exelyn-0.7B GGUF
- ~2 GB RAM recommended for the local model profile
- `bash`, `coreutils` (already present in Termux); `llama-cpp` and `curl` are installed automatically on first model use

---

## Installation

### From GitHub Releases (recommended)

```bash
# pick the newest batch
gh release list -R EXELYN404/exelyn-cli -L 3

# download the aarch64 deb and install it
gh release download <TAG> -R EXELYN404/exelyn-cli \
  -p 'exelyn_*_aarch64.deb'
dpkg -i exelyn_*_aarch64.deb
```

### Package index

When the EXELYN package index is published at `https://exelyn404.github.io/repo/install.sh`, the one-line installer is:

```bash
curl -fsSL https://exelyn404.github.io/repo/install.sh | sh -s -- --install exelyn
```

### pacman (optional)

```bash
pacman -U exelyn-<ver>-<rel>-aarch64.pkg.tar.xz
```

### Verify

```bash
exelyn --version
```

---

## First run

```bash
exelyn
```

The TUI opens with the model picker. To use **OpenCode Zen** models — including the free tier — connect your account once:

```bash
exelyn auth login
```

Then choose a model in `/models`. Free models are marked **Free** in the list (for example Big Pickle, LongCat, MiMo, Nemotron and other rotating entries). Availability and daily limits are controlled by the upstream Zen service, not by this project.

### Bring your own key

EXELYN CLI supports every provider opencode supports. Configure one in `~/.config/opencode/opencode.json`:

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "provider": {
    "openrouter": {
      "options": { "apiKey": "{env:OPENROUTER_API_KEY}" }
    }
  },
  "model": "openrouter/anthropic/claude-sonnet-4"
}
```

or export the key and let opencode discover it:

```bash
export OPENROUTER_API_KEY="sk-or-..."
```

---

## Usage

```bash
exelyn                    # interactive TUI
exelyn run "explain this repo"   # one-shot prompt
exelyn serve              # headless server
exelyn auth list          # show configured providers
exelyn --help
```

Useful Termux tip: the soft keyboard cannot send `shift+tab`, so remap the agent cycle key in `~/.config/opencode/cli.json`:

```jsonc
{
  "$schema": "https://opencode.ai/v2/cli.json",
  "keybinds": { "agent.cycle": "tab" }
}
```

---

## Upgrading

```bash
# deb / apt
pkg upgrade exelyn

# pacman
pacman -Syu exelyn
```

Upgrades replace only the engine package. User configuration in `~/.config/opencode/` and sessions in `~/.local/share/opencode/` are preserved.

---

## Build from source

The build pipeline runs **on Termux** (or a Termux-compatible bionic toolchain) and needs `make`, `python3`, `clang`, and optionally `upx`.

```bash
# v2 native bionic binary
make build-native VER=2.0.0

# UPX-compressed variant
make build-native-upx VER=2.0.0

# deb package
make deb-native VER=2.0.0

# pacman package
make pacman-native VER=2.0.0
```

Full maintainer reference: [`docs/build/make-maintainer.md`](docs/build/make-maintainer.md).

---

## Project layout

```
.
├── Makefile              # build orchestration
├── scripts/              # build, packaging and launcher scripts
├── patches/              # Android/Termux patches for the upstream engine
├── packing/              # deb / pacman metadata
├── tools/                # transplant, UPX, PTY and helper tooling
├── tests/                # bats unit tests and smoke checks
├── docs/                 # install, build, packaging and reference docs
└── assets/               # screenshots and artwork
```

---

## Documentation

| Topic | Document |
|---|---|
| Install both generations | [`docs/install/dual-track-install.md`](docs/install/dual-track-install.md) |
| Migrate v1 → v2 | [`docs/install/migration-v1-to-v2.md`](docs/install/migration-v1-to-v2.md) |
| Package families | [`docs/packaging/package-families.md`](docs/packaging/package-families.md) |
| Build reference | [`docs/build/make-maintainer.md`](docs/build/make-maintainer.md) |
| Runtime transplant | [`docs/build/transplant.md`](docs/build/transplant.md) |
| Release runbook | [`docs/runbooks/release-runbook.md`](docs/runbooks/release-runbook.md) |
| Docs index | [`docs/README.md`](docs/README.md) |

---

## Upstream compatibility

EXELYN CLI deliberately keeps the following **upstream identifiers** unchanged, because the engine depends on them:

| Identifier | Why it stays |
|---|---|
| `exelyn` / `exelyn1` command and package names | User-facing brand; the old names remain as compatibility symlinks |
| `OPENCODE_*` environment variables | Read directly by the engine |
| `~/.config/opencode`, `~/.local/share/opencode`, `~/.cache/opencode` | Engine-controlled state roots |
| `opencode/<model>` model IDs and `OpenCode Zen` | Provider routing on the upstream gateway |
| `opencode.ai` schema/config URLs | Configuration schema resolution |
| `github.com/anomalyco/opencode` | Upstream source used by the build pipeline |

Everything the project itself owns — repository name, documentation, release titles, package descriptions, maintainer metadata and artwork — is branded **EXELYN CLI** by **EXELYN 404**.

---

## Versioning

- **Distribution version:** `3.0.0` (this repository).
- **Engine versions packaged:** v2 `2.0.x – 2.1.x`, v1 `1.18.x – 1.19.x`.
- Release batches use rolling tags (`PushYYMMDD`) and ship SHA-256 manifests.

---

## License & credits

This distribution is released under the **MIT License** — see [`LICENSE`](LICENSE).

It packages [opencode](https://github.com/anomalyco/opencode), an MIT-licensed open-source project by Anomaly and its contributors. All upstream copyright notices and license terms continue to apply. EXELYN CLI adds only the Android/Termux build, packaging and distribution layer.

**Maintainer:** EXELYN 404 · <exelyn404@users.noreply.github.com>
