<div align="center">
  <img src="https://capsule-render.vercel.app/api?type=soft&color=0:F5F1EA,100:C9DCCB&height=230&section=header&text=Reskala&fontSize=86&fontColor=2B2622&animation=fadeIn&fontAlignY=40&desc=RECIPE%20SCALING%20FOR%20CHEFS%20%26%20BARISTAS&descSize=19&descAlignY=63&descColor=C4693B" alt="Reskala — Recipe Scaling for Chefs & Baristas" width="100%" />

  <p>
    <strong>Your recipe cards. Any batch size. One clean workspace.</strong><br />
    <sub>Native recipe scaling, preparation steps and local backups for iPhone.</sub>
  </p>

  <a href="#-obt-status"><img src="https://img.shields.io/badge/STATUS-OBT-C4693B?style=for-the-badge&logo=testcafe&logoColor=white" alt="Status — OBT" /></a>
  <a href="#-obt-status"><img src="https://img.shields.io/badge/VERSION-0.1.1%2B2.debug-F5F1EA?style=for-the-badge&logo=apple&logoColor=2B2622" alt="Version 0.1.1+2.debug" /></a>
  <img src="https://img.shields.io/badge/PLATFORM-iOS%2016%2B-3E5C4B?style=for-the-badge&logo=apple&logoColor=white" alt="iOS 16+" />
  <img src="https://img.shields.io/badge/SWIFT-SwiftUI%20%2B%20CoreData-C4693B?style=for-the-badge&logo=swift&logoColor=white" alt="SwiftUI + CoreData" />

  <br /><br />

  <a href="#-features"><strong>Features</strong></a>
  &nbsp;·&nbsp;
  <a href="#-getting-started"><strong>Getting started</strong></a>
  &nbsp;·&nbsp;
  <a href="#-trollstore-build"><strong>TrollStore build</strong></a>
  &nbsp;·&nbsp;
  <a href="#-project-structure"><strong>Project structure</strong></a>
</div>

<br />

## ⚠️ OBT status

**Reskala is currently in OBT — Open Beta Testing.** This is an early public testing version: **bugs, rough edges and breaking changes may be present**. Keep a JSON backup before installing a new build or importing data.

## Meet Reskala

**Reskala** is a lightweight iOS app for chefs and baristas who need recipe cards without the overhead of a restaurant management system. Store ingredients, scale prep recipes from any side and keep the entire workflow on your device.

<table>
  <tr>
    <td width="33%">
      <h3>Flexible scaling</h3>
      <p>Gram-based output, synchronized slider and keyboard input, plus reverse scaling from any available ingredient.</p>
    </td>
    <td width="33%">
      <h3>Real recipe cards</h3>
      <p>Separate finished-product weight, measurement units and ordered preparation steps — all editable on device.</p>
    </td>
    <td width="33%">
      <h3>Local by design</h3>
      <p>CoreData storage and JSON backups through iOS File Sharing. No accounts, cloud services or tracking.</p>
    </td>
  </tr>
</table>

## ✨ Features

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

## 🎨 Design

| Token | Value |
| :--- | :--- |
| Background | Warm cream `#F5F1EA` |
| Cards | White, 16 pt radius, soft shadow |
| Accent | Terracotta `#C4693B` |
| Category badges | Mint `#C9DCCB` |
| Primary text | `#2B2622` |
| Secondary text | `#8A8378` |

## 🚀 Getting started

### Requirements

- iPhone running **iOS 16 or later**.
- Xcode 14.3+ for a regular signed build.
- No third-party runtime dependencies.

Open `Reskala.xcodeproj`, select your signing team, choose your iPhone and press **Run**.

```sh
git clone https://github.com/wallh4ck/Reskala.git
cd Reskala
open Reskala.xcodeproj
```

## 📦 TrollStore build

The included local pipeline compiles an arm64 executable, applies an ad-hoc signature with `ldid` and packages an IPA without an Apple ID:

```sh
./Scripts/build-trollstore-ipa.sh
```

Output:

```text
build/Reskala-TrollStore.ipa
```

The script expects the local Swift 5.8.1 toolchain and iPhoneOS 16.5 SDK under `~/Projects/Tooling`. See [`TROLLSTORE.md`](TROLLSTORE.md) for details.

For a standard development-signed IPA, use:

```sh
./Scripts/build-ipa.sh YOUR_TEAM_ID
```

## 💾 File Sharing & JSON

1. Install the app and open **Files → On My iPhone → Reskala**.
2. Place a schema v2 JSON backup in that folder.
3. Open **Data** in Reskala and tap **Import** next to the file.
4. After success, the file moves to `Imported/`.

Import is a **full replacement**, not a merge. Invalid JSON leaves both the database and source file untouched. A ready-to-use fixture is included as [`test-import.json`](test-import.json).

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

## 🔒 Scope

No accounts. No cloud synchronization. No pricing or food-cost calculations. No analytics. No third-party libraries. Just recipe cards and local data.

<br />

<div align="center">
  <p>
    <strong>RESKALA · OBT</strong><br />
    <sub>Built for working kitchens, coffee bars and practical prep.</sub>
  </p>
</div>

<img src="https://capsule-render.vercel.app/api?type=soft&color=0:C9DCCB,100:F5F1EA&height=80&section=footer" alt="" width="100%" />
