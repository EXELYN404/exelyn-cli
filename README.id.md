```
░█▀▀░█░█░█▀▀░█░░░█░█░█▀█░░░█▀█░█▀▀░█▀▀░█▀█░▀█▀
░█▀▀░▄▀▄░█▀▀░█░░░░█░░█░█░░░█▀█░█░█░█▀▀░█░█░░█░
░▀▀▀░▀░▀░▀▀▀░▀▀▀░░▀░░▀░▀░░░▀░▀░▀▀▀░▀▀▀░▀░▀░░▀░
```

# EXELYN CLI

**Build native Android/Termux untuk agen coding opencode — dikemas ulang, di-rebrand, dan dipelihara oleh [EXELYN 404](https://github.com/EXELYN404).**

Versi **3.0.0** · Android 9+ (API 28) · aarch64 · MIT

[![Lisensi: MIT](https://img.shields.io/badge/lisensi-MIT-2ea44f.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-Termux%20%C2%B7%20Android%209%2B-3fb950.svg)](https://termux.dev)
[![Rilis](https://img.shields.io/badge/rilis-3.0.0-1f6feb.svg)](../../releases)
[![Mesin](https://img.shields.io/badge/mesin-opencode%202.x%20%2F%201.19.x-8957e5.svg)](https://opencode.ai)

---

## Apa itu EXELYN CLI?

EXELYN CLI adalah **distribusi Termux** dari agen coding open-source [opencode](https://opencode.ai). Proyek ini menyediakan **binary native bionic (Android)** tanpa ketergantungan glibc, TUI terminal penuh, dan tata letak paket yang memungkinkan generasi mesin terbaru dan generasi lama hidup berdampingan di perangkat yang sama.

Ini adalah **proyek packaging dan distribusi**, bukan fork dari logika model agen. Mesinnya tetap kompatibel dengan upstream, jadi semua provider, model, plugin, dan kunci konfigurasi yang berjalan di opencode juga berjalan di sini.

- **Runtime native bionic** — tanpa glibc, tanpa proot, tanpa container Linux.
- **TUI penuh** — antarmuka terminal asli, dirender lewat `libopentui.so` bionic.
- **Dua generasi berdampingan** — paket v2 mainline dan v1 maintenance bisa dipasang bersamaan.
- **Packaging ramah offline** — seluruh library runtime dibundel; tidak ada unduhan saat pertama dijalankan.
- **Katalog model sama dengan upstream** — termasuk model gratis bergilir di OpenCode Zen.

---

![TUI EXELYN CLI v2 di Termux](assets/screenshots/exelyn-agent-v2-tui.webp)

*Wordmark di build terbaru bertuliskan **EXELYN CLI**; tangkapan layar ini dibuat sebelum perubahan wordmark.*

> Wordmark **EXELYN CLI** dikompilasi ke build sumber v2 (`make family-v2-native` / `family-v2-compressed`). Jalur v1 dan glibc-wrapper dihidupkan kembali dari binary upstream, jadi splash-nya masih bawaan upstream.

Tampilkan banner di terminal:

```bash
bash scripts/exelyn-banner.sh
```

---

## Exelyn-0.7B (model on-device)

Paket utama v2 menyertakan **Exelyn-0.7B**, model lokal ringan buatan **EXELYN 404** dari basis Qwen3-0.6B-Instruct dalam format **GGUF Q4_K_M** (~397 MB). Model berjalan di dalam Termux melalui `llama-server`; tanpa browser, aplikasi kedua, atau permintaan ke cloud.

- **Selalu terdaftar di v2** — konfigurasi sistem di `/etc/opencode/opencode.json` mendaftarkan provider `exelyn-local` dan model `exelyn-0.7b`, jadi `/models` menampilkan **Exelyn-0.7B** bahkan sebelum server hidup.
- **Mulai sesuai permintaan** — permintaan pertama ke Exelyn-0.7B menjalankan `llama-server` dan menunggu `/health`. Plugin mematikannya saat `exelyn` keluar agar RAM kembali.
- **Unduh saat pertama dipakai** — bila Exelyn-0.7B adalah model default, `exelyn` mengunduh GGUF dengan progress bar sebelum TUI terbuka. Unduhan bisa dilanjutkan.
- **Profil 2 GB** — `--ctx-size 2048`, `--threads 4`, `--n-predict 512`, `--jinja` untuk tool call, dan **mlock mati** agar Android bisa mengambil kembali halaman memori.

Kontrol manual:

```bash
exelyn-local install   # pasang llama-cpp/curl + unduh GGUF
exelyn-local start     # jalankan llama-server di 127.0.0.1:18080
exelyn-local status    # path model, endpoint, status server
exelyn-local stop      # lepaskan model dari RAM
```

Variabel lingkungan: `EXELYN_LOCAL_AUTOSTART=0|1|auto`, `EXELYN_MODEL_URL`, `EXELYN_MODEL_BYTES`, `EXELYN_MODEL_SHA256`, `EXELYN_LOCAL_CTX`, `EXELYN_LOCAL_THREADS`, `EXELYN_LOCAL_PORT`.

> Paket v1 (`exelyn1*`) dan paket rollback standalone tidak menyertakan model atau konfigurasinya. Bila paket v2 terpasang berdampingan, `exelyn1` memakai manajer `exelyn-local` dan konfigurasi sistem yang sama.

> Repositori resmi `Qwen/Qwen3-0.6B-GGUF` hanya menyediakan Q8_0. Unduhan Q4_K_M default memakai mirror `unsloth/Qwen3-0.6B-GGUF`; ganti dengan `EXELYN_MODEL_URL` bila file di-host sendiri.

---

## Keluarga paket

| Paket | Generasi | Runtime | Ukuran | TUI | Catatan |
|---|---|---|---|---|---|
| `exelyn` | v2 | Native bionic | ~66 MB | Penuh | Mainline, direkomendasikan |
| `exelyn-wrapper` | v2 | Loader Bun-Termux | ~50 MB | Penuh | Lampiran wrapper v2 |
| `exelyn1` | v1 | Native bionic | ~40 MB | Penuh | Mainline v1 |
| `exelyn1-wrapper` | v1 | Payload runtime glibc | ~40 MB | Penuh | Lampiran wrapper v1 |
| `exelyn1-compressed` | v1 | Native bionic (UPX) | ~56 MB | Penuh | Paket `.pkg.tar.gz` UPX |

Dalam satu generasi, pasang **tepat satu** dari native / wrapper / compressed. v1 (`exelyn1*`) dan v2 (`exelyn*`) boleh berdampingan.

> **Catatan penamaan.** Perintah yang terpasang adalah **`exelyn`** (v2) dan **`exelyn1`** (v1). Nama lama `opencode` / `opencode1` dipertahankan sebagai symlink kompatibilitas agar skrip lama tetap berjalan. Identifier milik mesin — root konfigurasi, variabel `OPENCODE_*`, model ID, dan URL upstream — sengaja tetap memakai nama upstream.

---

## Kebutuhan

- Android 9.0+ (API 28)
- [Termux](https://termux.dev) dari F-Droid atau GitHub releases (bukan versi Play Store)
- Perangkat aarch64
- Ruang kosong ~200 MB
- `bash`, `coreutils` (sudah tersedia di Termux)

---

## Instalasi

### Dari GitHub Releases (disarankan)

```bash
# lihat batch terbaru
gh release list -R EXELYN404/exelyn-cli -L 3

# unduh deb aarch64 lalu pasang
gh release download <TAG> -R EXELYN404/exelyn-cli \
  -p 'exelyn_*_aarch64.deb'
dpkg -i exelyn_*_aarch64.deb
```

### Indeks paket

Jika indeks paket EXELYN sudah dipublikasikan di `https://exelyn404.github.io/repo/install.sh`, installer satu barisnya:

```bash
curl -fsSL https://exelyn404.github.io/repo/install.sh | sh -s -- --install exelyn
```

### pacman (opsional)

```bash
pacman -U exelyn-<ver>-<rel>-aarch64.pkg.tar.xz
```

### Verifikasi

```bash
exelyn --version
```

---

## Pertama kali dijalankan

```bash
exelyn
```

TUI akan terbuka dengan pemilih model. Untuk memakai model **OpenCode Zen** — termasuk tier gratis — hubungkan akun sekali:

```bash
exelyn auth login
```

Lalu pilih model di `/models`. Model gratis ditandai **Free** di daftar (misalnya Big Pickle, LongCat, MiMo, Nemotron, dan entri bergilir lainnya). Ketersediaan serta batas harian diatur oleh layanan Zen upstream, bukan oleh proyek ini.

### Pakai API key sendiri

EXELYN CLI mendukung semua provider yang didukung opencode. Konfigurasikan di `~/.config/opencode/opencode.json`:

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

atau ekspor key dan biarkan opencode mendeteksinya:

```bash
export OPENROUTER_API_KEY="sk-or-..."
```

---

## Penggunaan

```bash
exelyn                          # TUI interaktif
exelyn run "jelaskan repo ini"  # prompt sekali jalan
exelyn serve                    # server headless
exelyn auth list                # lihat provider terkonfigurasi
exelyn --help
```

Tips Termux: keyboard soft tidak bisa mengirim `shift+tab`, jadi remap tombol siklus agen di `~/.config/opencode/cli.json`:

```jsonc
{
  "$schema": "https://opencode.ai/v2/cli.json",
  "keybinds": { "agent.cycle": "tab" }
}
```

---

## Upgrade

```bash
# deb / apt
pkg upgrade exelyn

# pacman
pacman -Syu exelyn
```

Upgrade hanya mengganti paket mesin. Konfigurasi pengguna di `~/.config/opencode/` dan sesi di `~/.local/share/opencode/` tetap dipertahankan.

---

## Build dari source

Pipeline build dijalankan **di Termux** (atau toolchain bionic yang kompatibel) dan membutuhkan `make`, `python3`, `clang`, serta opsional `upx`.

```bash
# binary native bionic v2
make build-native VER=2.0.0

# varian terkompresi UPX
make build-native-upx VER=2.0.0

# paket deb
make deb-native VER=2.0.0

# paket pacman
make pacman-native VER=2.0.0
```

Referensi maintainer lengkap: [`docs/build/make-maintainer.md`](docs/build/make-maintainer.md).

---

## Struktur proyek

```
.
├── Makefile              # orkestrasi build
├── scripts/              # skrip build, packaging, dan launcher
├── patches/              # patch Android/Termux untuk mesin upstream
├── packing/              # metadata deb / pacman
├── tools/                # transplant, UPX, PTY, dan tooling bantu
├── tests/                # unit test bats dan smoke check
├── docs/                 # dokumen instalasi, build, packaging, referensi
└── assets/               # screenshot dan artwork
```

---

## Dokumentasi

| Topik | Dokumen |
|---|---|
| Instalasi dua generasi | [`docs/install/dual-track-install.md`](docs/install/dual-track-install.md) |
| Migrasi v1 → v2 | [`docs/install/migration-v1-to-v2.md`](docs/install/migration-v1-to-v2.md) |
| Keluarga paket | [`docs/packaging/package-families.md`](docs/packaging/package-families.md) |
| Referensi build | [`docs/build/make-maintainer.md`](docs/build/make-maintainer.md) |
| Transplant runtime | [`docs/build/transplant.md`](docs/build/transplant.md) |
| Runbook rilis | [`docs/runbooks/release-runbook.md`](docs/runbooks/release-runbook.md) |
| Indeks dokumen | [`docs/README.md`](docs/README.md) |

---

## Kompatibilitas upstream

EXELYN CLI sengaja mempertahankan **identifier upstream** berikut karena mesin bergantung padanya:

| Identifier | Alasan dipertahankan |
|---|---|
| Nama perintah dan paket `exelyn` / `exelyn1` | Brand yang dilihat pengguna; nama lama tetap ada sebagai symlink kompatibilitas |
| Variabel environment `OPENCODE_*` | Dibaca langsung oleh mesin |
| `~/.config/opencode`, `~/.local/share/opencode`, `~/.cache/opencode` | Root state yang dikendalikan mesin |
| Model ID `opencode/<model>` dan `OpenCode Zen` | Routing provider di gateway upstream |
| URL schema/config `opencode.ai` | Resolusi schema konfigurasi |
| `github.com/anomalyco/opencode` | Source upstream yang dipakai pipeline build |

Semua yang dimiliki proyek ini — nama repositori, dokumentasi, judul rilis, deskripsi paket, metadata maintainer, dan artwork — di-branding **EXELYN CLI** oleh **EXELYN 404**.

---

## Versioning

- **Versi distribusi:** `3.0.0` (repositori ini).
- **Versi mesin yang dikemas:** v2 `2.0.x – 2.1.x`, v1 `1.18.x – 1.19.x`.
- Batch rilis memakai tag bergilir (`PushYYMMDD`) dan menyertakan manifest SHA-256.

---

## Lisensi & kredit

Distribusi ini dirilis di bawah **MIT License** — lihat [`LICENSE`](LICENSE).

Proyek ini mengemas [opencode](https://github.com/anomalyco/opencode), proyek open-source berlisensi MIT oleh Anomaly dan kontributornya. Semua notice copyright dan ketentuan lisensi upstream tetap berlaku. EXELYN CLI hanya menambahkan lapisan build, packaging, dan distribusi Android/Termux.

**Maintainer:** EXELYN 404 · <exelyn404@users.noreply.github.com>
