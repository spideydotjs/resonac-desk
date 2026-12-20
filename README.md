<div align="center">

<img src="screenshots/home.png" alt="Resonac Home view with featured vinyl card, smart recommendations, and Now playing panel" width="100%">

<br>

<img src="assets/resona.svg" alt="Resonac logo" width="84">

# Resonac

**Your music. Nothing in between.**

Free, open-source Material 3 desktop music player built with C++20 and Qt 6 Quick — with smart DHH & Hip-Hop discovery, synced lyrics, a transparent liquid-glass mini player, and support for YouTube Music, local files, Navidrome, Jellyfin, and Cider.

[![Release](https://img.shields.io/github/v/release/spideydotjs/resonac-desk?include_prereleases&style=flat-square&color=a6e3a1)](https://github.com/spideydotjs/resonac-desk/releases)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square)](LICENSE)
![Platform: Linux](https://img.shields.io/badge/platform-Linux_(Wayland)-informational?style=flat-square)
![Qt 6](https://img.shields.io/badge/Qt-6.8%2B-41CD52?style=flat-square)
[![Sponsor](https://img.shields.io/badge/Sponsor-spideydotjs-ea4aaa?style=flat-square&logo=githubsponsors&logoColor=white)](https://github.com/sponsors/spideydotjs)

[Website](https://resonacmusic.tech) · [Releases](https://github.com/spideydotjs/resonac-desk/releases) · [Terminal Edition (CLI)](https://github.com/spideydotjs/resonacmusic) · [Screenshots](#screenshots) · [Install](#install) · [Features](#features) · [Development](#development)

</div>

---

## Screenshots

<table>
  <tr>
    <td align="center" width="50%">
      <img src="screenshots/lyrics.png" alt="Immersive split player with synced lyrics" width="100%"><br>
      <sub><b>Immersive Synced Lyrics</b></sub>
    </td>
    <td align="center" width="50%">
      <img src="screenshots/home-dynamic-accent.png" alt="Home view with dynamic artwork-derived blue accent" width="100%"><br>
      <sub><b>Dynamic Artwork Accents</b></sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="screenshots/search.png" alt="Search view with live track results" width="100%"><br>
      <sub><b>Search &amp; Playing Indicator</b></sub>
    </td>
    <td align="center" width="50%">
      <img src="screenshots/library.png" alt="Library view with liked songs, playlists, and server tabs" width="100%"><br>
      <sub><b>Library &amp; Music Server</b></sub>
    </td>
  </tr>
</table>

---

## Why Resonac?

- **Free & open source** — no subscription walls, no ads, no telemetry.
- **Native & lightweight** — C++20 + Qt 6 Quick rendering with Material 3 Expressive motion and bounded artwork caches.
- **Built for your taste** — pick your **languages and genres** on setup (including **DHH / Desi Hip Hop**, **Hip Hop**, Hindi, Punjabi, Urdu, English, and more) so Home recommends *your* music instead of random charts.
- **Liquid-glass mini player** — frameless transparent mini player with a custom specular Fresnel glass shader, hover glint, compact seek preview, and synced lyric line.

---

## Features

### Discovery & Library
- **Smart Home feed**: generates deduplicated shelves from your selected **genres**, **languages**, likes, and listening history — including dedicated **Desi Hip Hop**, **Hindi/Punjabi/Urdu Rap**, **Hip Hop Essentials**, and **More like {Artist}** rows.
- **4-step onboarding**: pick your theme, **languages & genres**, optional local music folder, and starting page in seconds. Every step can be skipped.
- **YouTube Music (no account required)**: search songs, albums, artists, and playlists without an embedded browser or ads. Choose Standard (~130 kbps Opus) or Data Saver (~67 kbps Opus).
- **Local files & folders**: import FLAC, MP3, and other supported audio recursively, watch folders automatically, group by folder/album/artist, and mix local and streaming tracks in one playlist.
- **Navidrome / Subsonic & Jellyfin**: browse, search, stream original or transcoded audio, edit permitted playlists, sync favorites/history, and view server lyrics.
- **Apple Music via Cider**: connect to [Cider](https://cider.sh) (`http://localhost:10767`) to browse your Apple Music library and play with Resonac's queue, lyrics, history, and animated covers.
- **Offline replay cache**: keep played songs on disk up to a configurable limit (up to 16 GB) for instant, zero-network replays.
- **Playlists & tools**: likes, listening history, smart mixes, rule-based smart playlists, M3U import/export, custom cropped covers, multi-select, drag reordering, and Undo.

### Visuals & Experience
- **Liquid-glass Mini Player (`Ctrl+M`)**: transparent frameless window with a dedicated `mini_glass.frag` Fresnel rim shader, hover-tracking caustic glint, high-contrast metadata over translucent wallpapers, and a compact timestamp seek preview (software renderer falls back cleanly).
- **Material 3 Expressive UI**: spring-physics motion, dynamic artwork-derived accents (4.5:1 contrast enforced in light & dark modes), ambient blurred cover backdrops, optional Noctalia palette support, and density overrides per view.
- **Synced lyrics & Poster mode**: real-time synced lyrics, intro/gap countdowns, search & jump-to-line playback, timing offset controls, LRC import, and optional poster-style animated lines.
- **Immersive player (`F11`)**: switch between Artwork, Lyrics, Split, Sing Along, and a 72-bar **Visualizer** ringed around morphing Material shapes. Optional **Up next covers** carousel.
- **Animated artwork**: supports local GIF/WebP/MP4/WebM sidecars and optional online Apple Music / MusicBrainz cover lookup.

### Playback & Desktop Integration
- **Gapless playback & crossfade** (up to 12s), **volume normalization** (ReplayGain/R128 + measured loudness), per-track volume trim, playback speed, sleep timer (with fade-out & end-of-queue), and long-recording resume.
- **Queue editing**: drag sideways to remove, drag vertically to reorder, source headings (manual / collection / autoplay), finish-time estimate, and Undo.
- **Full keyboard & assistive support**: every control takes visible focus; **MPRIS2** media keys, optional desktop notifications, and audio output picker included.

---

## Install

### Download a Release (Linux x86_64)

Grab the latest archive from **[GitHub Releases](https://github.com/spideydotjs/resonac-desk/releases)**:

```bash
tar -xzf resonac-linux-x86_64.tar.gz
./resonac/bin/resona
```

> **Windows & macOS:** Release workflow jobs are wired up in [`.github/workflows/release.yml`](.github/workflows/release.yml) and currently non-blocking while Linux-only integrations (`Qt6::DBus`/MPRIS, POSIX `unistd.h`, `parec` audio tap) are being ported.

### CachyOS / Arch Linux (build & install)

Install build and runtime dependencies:

```bash
sudo pacman -S --needed git base-devel cmake ninja python nodejs ffmpeg \
  qt6-base qt6-declarative qt6-multimedia qt6-svg qt6-shadertools \
  qt6-wayland qt6-imageformats
```

Clone and install per-user to `~/.local` (do **not** run with `sudo`):

```bash
git clone https://github.com/spideydotjs/resonac-desk.git
cd resonac-desk
./scripts/install.sh
```

Launch **Resonac** from your app menu, or run:

```bash
~/.local/bin/resona
```

### Other Linux Distributions

Install development packages for **Qt 6.8+** (`Core`, `Gui`, `Quick`, `Qml`, `QuickControls2`, `Multimedia`, `Network`, `DBus`, `Svg`, `ShaderTools`, `Wayland`), a C++20 compiler, CMake 3.24+, Ninja, Python 3 with `venv`/`pip`, Node.js 20+, and FFmpeg (plus WebP Qt image format plugins), then run `./scripts/install.sh`.

### Hyprland Mini Player Rule (optional)

Wayland doesn't allow apps to self-pin windows. On Hyprland, float and pin the mini player with:

```ini
windowrulev2 = float, title:^(Resonac · Mini player)$
windowrulev2 = pin, title:^(Resonac · Mini player)$
```

---

## Keyboard Shortcuts

| Shortcut | Action |
| --- | --- |
| `Space` | Play / pause |
| `Ctrl+F` | Focus search |
| `Ctrl+Shift+P` | Quick actions palette |
| `Ctrl+M` | Toggle liquid-glass mini player |
| `F11` | Toggle immersive player |
| `Ctrl+L` | Toggle queue panel |
| `Ctrl+J` | Reveal playing track in queue |
| `Ctrl+Y` | Toggle lyrics panel |
| `Ctrl+Up` / `Ctrl+Down` | Adjust volume |
| `M` | Mute / unmute |
| `0` – `9` | Jump to that tenth of the track |
| `Shift` + drag / arrows | Fine seek (100 ms steps) |
| `Ctrl+A` | Select songs in focused list |
| `?` / `F1` | Shortcut reference |
| `Escape` | Close current view or clear selection |

---

## Music Servers & Cider

- **Subsonic / Navidrome & Jellyfin**: open **Settings → Connections → Music server**, enter your server root URL (without `/rest` or `/web`), username, and password. Credentials can be saved via `secret-tool` (`libsecret`). Tested against Navidrome 0.63.2 and Jellyfin 10.11 / 12.0.
- **Apple Music via Cider**: in Cider enable **Settings → Connectivity → Manage External Application Access**, create a token, then connect inside Resonac using `http://localhost:10767`.

---

## Privacy & Troubleshooting

- **Local-first data**: Resonac has no analytics or telemetry. Likes, playlists, taste preferences, and history stay on your device (XDG paths respected). YouTube browsing is anonymous and does not sync with Google accounts.
- **Existing profile compatibility**: internal storage keys and Python helper runtime paths retain `resona` so existing libraries and settings continue working without migration.
- **If YouTube playback breaks** after an upstream change, update the resolver:
  ```bash
  ~/.local/lib/resona/runtime/bin/python -m pip install --upgrade 'yt-dlp[default]' ytmusicapi
  ```
- **Uninstall**: `./scripts/uninstall.sh` (keeps your library and settings).

---

## Development

```bash
./scripts/setup.sh
./scripts/build.sh
./scripts/run.sh
```

Run tests and verification:

```bash
./scripts/test.sh
./scripts/verify.sh --offline
```

---

<div align="center">

Prefer staying in the terminal? Check out **[Resonac CLI (`resonacmusic`)](https://github.com/spideydotjs/resonacmusic)**.

Website: **[resonacmusic.tech](https://resonacmusic.tech)** · Created by **[@spideydotjs](https://github.com/spideydotjs)** · **[Sponsor Resonac](https://github.com/sponsors/spideydotjs)**

</div>
