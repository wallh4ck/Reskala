<div align="center">
  <img src=".github/assets/reskala-header.svg" alt="Reskala — Recipe Scaling for Chefs &amp; Baristas" width="100%" />

  <p>
    <strong>Your recipe cards. Any batch size. One clean workspace.</strong><br />
    <sub>Native recipe scaling, preparation steps and local backups for iPhone.</sub>
  </p>

  <a href="#obt-status"><img src="https://img.shields.io/badge/RELEASE-OBT-0d1117?style=for-the-badge&labelColor=161b22&color=0a2540" alt="Open Beta Testing" /></a>
  <img src="https://img.shields.io/badge/PLATFORM-iOS%2016%2B-0d1117?style=for-the-badge&logo=apple&logoColor=79c0ff&labelColor=161b22" alt="iOS 16+" />
  <img src="https://img.shields.io/badge/ARCH-arm64-0d1117?style=for-the-badge&labelColor=161b22&color=0a2540" alt="arm64" />

  <br /><br />

  <a href="#features"><strong>Features</strong></a>
  &nbsp;·&nbsp;
  <a href="#getting-started"><strong>Getting started</strong></a>
  &nbsp;·&nbsp;
  <a href="#building-from-source"><strong>Build from source</strong></a>
  &nbsp;·&nbsp;
  <a href="https://github.com/wallh4ck/Reskala/issues"><strong>Issues</strong></a>
</div>

<br />

## OBT status

**Reskala 0.1.1+2.debug is currently in OBT — Open Beta Testing.** This is an early public testing version: **bugs, rough edges and breaking changes may be present**. Keep a JSON backup before installing a new build or importing data.

## Meet Reskala

**Reskala** is a lightweight iOS app for chefs and baristas who need recipe cards without the overhead of a restaurant management system. Store ingredients, scale prep recipes from any side and keep the entire workflow on your device.

**Using a browser?** [Open Reskala Web](https://wallh4ck.github.io/Reskala/) — the installable PWA with schema v2 recipe cards, scaling, search and offline access. Its source is on the [`gh-pages` branch](https://github.com/wallh4ck/Reskala/tree/gh-pages).

<div align="center">
  <img src="https://files.catbox.moe/61871n.png" alt="Reskala — recipe library, flexible scaling and preparation steps" width="100%" />
</div>

<br />

<table>
  <tr>
    <td width="33%">
      <h3>Flexible</h3>
      <p>Gram-based output, synchronized slider and keyboard input, plus reverse scaling from any available ingredient.</p>
    </td>
    <td width="33%">
      <h3>Practical</h3>
      <p>Separate finished-product weight, measurement units and ordered preparation steps — all editable on device.</p>
    </td>
    <td width="33%">
      <h3>Local</h3>
      <p>CoreData storage and JSON backups through iOS File Sharing. No accounts, cloud services or tracking.</p>
    </td>
  </tr>
</table>

## Features

- Five category folders: **Coffee, Tea, Kitchen, Bar and Prep**.
- Portion-based cards with base ingredient quantities.
- Gram-based prep cards with a scaling range of **1–100,000 g**.
- Reverse scaling: enter an ingredient amount and recalculate the whole batch.
- Grams, millilitres and pieces, including espresso shot labels.
- Independent finished-product weight — never inferred from ingredient totals.
- Ordered preparation steps with add, remove and reorder controls.
- Atomic JSON import: full decoding and validation before CoreData replacement.
- Successful imports are archived in `Documents/Imported/`.
- JSON export to **Files → On My iPhone → Reskala**.
- A warm neo-craft interface with mint categories and terracotta accents.

## Designed for the working kitchen

| Token | Value |
| :--- | :--- |
| **Background** | Warm cream `#F5F1EA` |
| **Cards** | White, 16 pt radius, soft shadow |
| **Accent** | Terracotta `#C4693B` |
| **Category badges** | Mint `#C9DCCB` |
| **Primary text** | `#2B2622` |
| **Secondary text** | `#8A8378` |

## Getting started

### Requirements

- iPhone running **iOS 16 or later**
- Xcode 14.3+ for a regular signed build
- No third-party runtime dependencies

Open `Reskala.xcodeproj`, select your signing team, choose your iPhone and press **Run**.

```sh
git clone https://github.com/wallh4ck/Reskala.git
cd Reskala
open Reskala.xcodeproj
```

## Building from source

### TrollStore

The included local pipeline compiles an arm64 executable, applies an ad-hoc signature with `ldid` and packages an IPA without an Apple ID:

```sh
./Scripts/build-trollstore-ipa.sh
```

The release package is written to:

```text
build/Reskala-TrollStore.ipa
```

The script expects the local Swift 5.8.1 toolchain and iPhoneOS 16.5 SDK under `~/Projects/Tooling`. See [`TROLLSTORE.md`](TROLLSTORE.md) for details.

### Development-signed IPA

For a standard development-signed IPA, use:

```sh
./Scripts/build-ipa.sh YOUR_TEAM_ID
```

<details>
<summary><strong>Project structure</strong></summary>

<br />

```text
Reskala/
├── Reskala.xcodeproj/                  # Native Xcode project
├── Reskala/
│   ├── Design/                         # Colors, cards and category badges
│   ├── Models/                         # Recipe, ingredient and step models
│   ├── ViewModels/                     # Editing, validation and file transfer
│   ├── Views/                          # Folders, cards, editor and data screens
│   ├── Services/                       # CoreData, seeds and JSON backup
│   └── Resources/                      # App icon and manual Info.plist
├── Scripts/
│   ├── build-trollstore-ipa.sh         # Local ad-hoc IPA pipeline
│   └── build-ipa.sh                    # Signed archive/export pipeline
└── test-import.json                    # Schema v2 import fixture
```

</details>

## Local data. Full control.

1. Install the app and open **Files → On My iPhone → Reskala**.
2. Place a schema v2 JSON backup in that folder.
3. Open **Data** in Reskala and tap **Import** next to the file.
4. After success, the file moves to `Imported/`.

Import is a **full replacement**, not a merge. Invalid JSON leaves both the database and source file untouched. A ready-to-use fixture is included as [`test-import.json`](test-import.json).

No accounts. No cloud synchronization. No pricing or food-cost calculations. No analytics. No third-party libraries. Just recipe cards and local data.

## Built with

<p>
  <img src="https://img.shields.io/badge/Swift-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift" />
  <img src="https://img.shields.io/badge/SwiftUI-2396F3?style=flat-square&logo=apple&logoColor=white" alt="SwiftUI" />
  <img src="https://img.shields.io/badge/CoreData-58a6ff?style=flat-square&logo=apple&logoColor=white" alt="CoreData" />
  <img src="https://img.shields.io/badge/Xcode-147EFB?style=flat-square&logo=xcode&logoColor=white" alt="Xcode" />
  <img src="https://img.shields.io/badge/iOS%2016%2B-0d1117?style=flat-square&logo=apple&logoColor=79c0ff" alt="iOS 16+" />
</p>

Reskala has no third-party runtime dependencies.

<br />

<div align="center">
  <p>
    <strong>ASTRO RnD</strong><br />
    <sub>Designed by <a href="https://github.com/wallh4ck">wallh4ck</a> · Feedback &amp; contact: <a href="https://t.me/aimskype">@aimskype</a></sub>
  </p>
  <a href="#getting-started"><strong>Get started with Reskala</strong></a>
  &nbsp;·&nbsp;
  <a href="https://github.com/wallh4ck/Reskala/issues/new"><strong>Report an issue</strong></a>
</div>

<img src=".github/assets/reskala-footer.svg" alt="" width="100%" />
