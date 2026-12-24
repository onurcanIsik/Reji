<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/logo/horizontal_on_dark.png">
  <img src="assets/logo/horizontal_on_light.png" alt="Reji" width="240">
</picture>

**Promo videos and store screenshots for your Flutter app. Pick the folder and let your own Claude Code do the rest.**

[![CI](https://github.com/onurcanIsik/Reji/actions/workflows/ci.yml/badge.svg)](https://github.com/onurcanIsik/Reji/actions/workflows/ci.yml)
[![License: MIT + Commons Clause](https://img.shields.io/badge/license-MIT%20%2B%20Commons%20Clause-2EC4B6.svg)](LICENSE)
![macOS 12+](https://img.shields.io/badge/macOS-12%2B-10202B.svg)
![Flutter 3.47+](https://img.shields.io/badge/Flutter-3.47%2B-10202B.svg)

[Türkçe](README.md) · **English**

[Setup](#setup) · [Usage](#usage) · [Troubleshooting](#troubleshooting) · [Contributing](#contributing)

</div>

![The Reji video editor](docs/images/editor.en.png)

Reji is a free, source-available macOS app. Claude studies your project, writes the script, opens your app in the simulator to record the scenes, then adds the voiceover and edits the video. You watch it happen live and change anything you like, by hand or by writing to Claude.

<table>
<tr>
<td width="280"><img src="docs/images/ornek-video.gif" alt="A 13-second sample video made with Reji" width="260"></td>
<td>

**Claude edited this video inside Reji.**

From scenes that were already recorded, a single message produced the texts, phone movements, transitions, voiceover and music. The GIF is silent, the exported video is not.

The same message also produced the store screenshots below.

</td>
</tr>
</table>

![Four store screenshots made with Reji](docs/images/magaza-gorselleri.png)

> [!NOTE]
> Reji is in development. There is no download yet, so you need to build it from source. It works only with Flutter projects that support iOS. The interface and the videos can be in English or Turkish.

## Features

**Video**
- Scenes are recorded in the iOS simulator from a copy of your app.
- The whole phone stays visible, even with text next to it.
- Five movements for the phone and four for texts. Any word can be written in the highlight colour.
- Six transitions (fade, slide, push, zoom through, flip, circle) with sounds.
- 720p, 1080p or 4K at 30 or 60 fps, with a separate video for each language.

**Voiceover and music**
- Four lifelike voices that run on your Mac: Defne, Mert, Derya and Kaan. They speak Turkish and English.
- Reji generates the music: calm, warm or upbeat.
- You can also add your own recordings and music.

**Store screenshot editor**
- Text, phone and image layers that you can drag, resize and rotate.
- Seven fonts, plus your own.
- Ready-made layouts, colour palettes, frame colours and a 3D phone.
- PNG export for the App Store (1290 × 2796) and Google Play (1080 × 1920), one at a time or all together.

**Editing by hand**
- Drag, trim, split and reorder clips, and close gaps.
- Add texts, transitions and voiceover, or change a line and have it spoken again.
- Follow Claude's cursor on the timeline and undo any step you don't like.

## Setup

### Requirements

| Tool | Notes |
| --- | --- |
| macOS 12 or later | Apple Silicon for the lifelike voices |
| [Flutter](https://docs.flutter.dev/get-started/install/macos) 3.47 or later | Dart 3.13.7+ |
| Xcode and CocoaPods | Including the iOS simulator |
| FFmpeg | `brew install ffmpeg` |
| [Claude Code](https://claude.com/claude-code) | After installing it, run `claude` once in a terminal and sign in |
| uv (optional) | For the lifelike voices: `brew install uv` |

### Run

```sh
git clone https://github.com/onurcanIsik/Reji.git
cd Reji
flutter pub get
flutter run -d macos
```

When everything is ready, the bottom left corner says **Claude Code is ready**.

### Install the lifelike voices

Download the voice model in **Settings → Voiceover**. It takes about 3.2 GB and is downloaded once. The first voiceover takes a little longer because the Python packages it needs are downloaded too. After that it takes a few seconds.

## Usage

1. Click **New video** and choose your app's folder. You can ask for store screenshots along with the video. For screenshots only, start from **Store screenshots → New screenshots**.
2. Click **Start**. Claude studies the project and writes the script. Unless you let it skip this step in the settings, it asks for your approval before recording.
3. Watch the scenes on the phone in the middle as they are recorded. The first build can take a few minutes.
4. The editor opens by itself when editing starts. Change things by hand or write to Claude: "turn the music down", "shorten the first text".
5. Edit the screenshots under **Store screenshots** in the sidebar.
6. Click **Export**. Files are saved in `~/Movies/Reji` by default.

Reji follows the language of your Mac: Turkish on a Turkish Mac, English on any other. You can change it in **Settings → General**. Claude answers in the language you write in.

Usage counts towards the limits of your own Claude account.

![The store screenshot editor](docs/images/magaza-editoru.en.png)

### Before you publish

- **The lifelike voices** can be used in published videos. The model (VoxCPM2) is licensed under Apache 2.0.
- **The Mac voices are for drafts only.** Apple's licence allows them for personal, non-commercial use. Don't use them in a video you share.
- Claude cannot hear the result. Listen to the pronunciation once before you share the video.
- Make sure you have the rights to any music and images you add.

### Using it from a terminal

While Reji is open, you can also manage your projects from your own Claude Code session. Copy the command in **Settings → Claude connection** and run it once in a terminal.

## Privacy and permissions

- Your projects, videos and settings stay on your Mac. Reji has no server and no accounts.
- The code Claude reads and the frames it checks go to Anthropic through Claude Code.
- Claude works in a copy of your app. It never touches the original project and cannot run terminal commands. Reji builds and records when Claude asks for it.
- The code built from the copy includes Claude's changes, and it runs on your Mac in the simulator.
- You can turn off reading code and recording in the settings.
- Voiceover is made on your Mac. It needs the internet only to download the model and its packages.
- Reji runs without the macOS sandbox so that it can start Claude Code.

To report a vulnerability, use [private reporting](https://github.com/onurcanIsik/Reji/security/advisories/new) instead of a public issue.

## Troubleshooting

| What you see | What to do |
| --- | --- |
| "Claude Code is not installed" | Install Claude Code, sign in once and reopen Reji. |
| "reji-mcp was not found" | Run `flutter clean` and build again. `reji-mcp` is built together with the app. |
| "The connection port is in use" | Another copy of Reji may be open. Close it. |
| "Claude could not connect to Reji" | Reopen Reji and send your message again. |
| Recording does not start | Check that your project runs in the simulator with `flutter run`. |
| The voice model does not install | Run `brew install uv` and check your free disk space. |

Still stuck? [Open an issue](https://github.com/onurcanIsik/Reji/issues/new/choose). The forms are in Turkish, but you can write in English.

## Contributing

Bug reports, ideas and pull requests are welcome, in English or Turkish. For a large change, please open an issue first so we can agree on the approach.

| Folder | Contents |
| --- | --- |
| `lib/` | The macOS app |
| `lib/core/scene/` | The drawing engine shared by the preview and the export |
| `packages/reji_core` | Code shared by the app and the MCP server |
| `packages/reji_mcp` | The MCP server that connects Claude to Reji |

Run these before you send a pull request:

```sh
dart format lib test packages
flutter analyze
flutter test
(cd packages/reji_mcp && dart test)
```

Code comments are short and in English. Texts in the interface live in `lib/l10n/`. To add a language, copy `app_en.arb` to `app_<code>.arb`, translate it, run `flutter gen-l10n` and add the code to `CFBundleLocalizations` in `macos/Runner/Info.plist`. By opening a pull request you provide your contribution under the MIT license; it is published in Reji under MIT + Commons Clause. The [architecture notes](docs/mimari.md) and the full [contributing guide](CONTRIBUTING.md) are in Turkish.

## License

Reji is licensed under [MIT + Commons Clause](LICENSE).

- **Allowed:** using, changing and sharing Reji for free. The videos and images you make are yours: sell them, promote your paid app with them, or charge others for making them.
- **Not allowed:** selling Reji, a modified or renamed version of it, or access to it.

The text in [LICENSE](LICENSE) is what counts. The licences of the bundled fonts and the downloadable voice model are listed in [THIRD_PARTY.md](THIRD_PARTY.md).

Reji is an independent project and is not affiliated with Anthropic. Claude is a trademark of Anthropic.
