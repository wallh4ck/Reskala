<div align="center">
  <img src=".github/assets/reskala-header.svg" alt="Reskala — Recipe Scaling for Chefs &amp; Baristas" width="100%" />

  <p>
    <strong>Your recipe cards. Any batch size. Now in the browser.</strong><br />
    <sub>A local-first PWA with recipe scaling, preparation steps and offline access.</sub>
  </p>

  <a href="#obt-status"><img src="https://img.shields.io/badge/RELEASE-OBT-0d1117?style=for-the-badge&labelColor=161b22&color=0a2540" alt="Open Beta Testing" /></a>
  <img src="https://img.shields.io/badge/PLATFORM-WEB%20%2B%20PWA-0d1117?style=for-the-badge&labelColor=161b22&color=0a2540" alt="Web and PWA" />
  <img src="https://img.shields.io/badge/SCHEMA-V2-0d1117?style=for-the-badge&labelColor=161b22&color=0a2540" alt="Schema v2" />

  <br /><br />

  <a href="#features"><strong>Features</strong></a>
  &nbsp;·&nbsp;
  <a href="#getting-started"><strong>Getting started</strong></a>
  &nbsp;·&nbsp;
  <a href="#shared-recipe-database"><strong>Database</strong></a>
  &nbsp;·&nbsp;
  <a href="#json-schema-v2"><strong>JSON schema</strong></a>
  &nbsp;·&nbsp;
  <a href="https://github.com/wallh4ck/Reskala/issues"><strong>Issues</strong></a>
</div>

<br />

## OBT status

**Reskala Web is currently in OBT — Open Beta Testing.** This is an early public testing version: **bugs, rough edges and breaking changes may be present**. Keep a JSON backup before importing data or replacing the shared recipe database.

## Meet Reskala Web

**Reskala Web** is a lightweight, dependency-free PWA for chefs and baristas. Browse recipe cards by category, search by name or ingredient, scale gram-based prep recipes from either side and keep a local copy for offline work.

The interface follows the native iOS app: warm cream, white cards, mint category badges and terracotta controls. Recipe and backup data use **schema v2**, shared with the iOS version.

**[Open Reskala Web →](https://wallh4ck.github.io/Reskala/)**

<div align="center">
  <img src="docs/screenshot-home.png" alt="Reskala Web — category folders" width="360" />
  <img src="docs/screenshot-recipe.png" alt="Reskala Web — gram-based recipe scaling" width="360" />
</div>

<br />

<table>
  <tr>
    <td width="33%">
      <h3>Flexible</h3>
      <p>Synchronized slider and keyboard input, plus reverse scaling from any available ingredient.</p>
    </td>
    <td width="33%">
      <h3>Practical</h3>
      <p>Five category folders, ingredient search, measurement units and ordered preparation steps.</p>
    </td>
    <td width="33%">
      <h3>Local-first</h3>
      <p>Offline access, timestamped database updates and iOS-compatible JSON backups. No accounts or tracking.</p>
    </td>
  </tr>
</table>

## Features

- Five category folders: **Coffee, Tea, Kitchen, Bar and Prep**.
- Search within a category by recipe name or ingredient.
- Portion-based cards with base ingredient quantities.
- Gram-based prep cards with a scaling range of **1–100,000 g**.
- Reverse scaling: enter an ingredient amount and recalculate the whole batch.
- Grams, millilitres and pieces, including espresso shot labels.
- Independent finished-product weight — never inferred from ingredient totals.
- Ordered preparation steps with clear, kitchen-ready instructions.
- Atomic JSON import with schema, UUID, numeric and duplicate-ID validation.
- JSON export compatible with the native iOS app.
- Installable PWA with offline access and a network-only shared database.
- A warm neo-craft interface with mint categories and terracotta accents.

## Designed for the working kitchen

| Token | Value |
| :--- | :--- |
| **Background** | Warm cream `#F5F1EA` |
| **Cards** | White, 16 px radius, soft shadow |
| **Accent** | Terracotta `#C4693B` |
| **Category badges** | Mint `#C9DCCB` |
| **Primary text** | `#2B2622` |
| **Secondary text** | `#8A8378` |

## Getting started

### Open on a device

Visit **[wallh4ck.github.io/Reskala](https://wallh4ck.github.io/Reskala/)** in a modern browser.

On iPhone, open the page in Safari and choose **Share → Add to Home Screen**. The app launches in standalone mode. Android icons support maskable display as well.

### Run locally

No build step, package manager, framework or runtime dependency is required.

```sh
git clone --branch gh-pages --single-branch https://github.com/wallh4ck/Reskala.git
cd Reskala
python3 -m http.server 8000
```

Open `http://localhost:8000`.

`index.html` can also be opened directly after a local backup has been imported. Browser security normally blocks `fetch()` from `file://`, so use HTTP or GitHub Pages to synchronize the shared database.

### Deploy with GitHub Pages

Enable **Settings → Pages → Deploy from a branch**, select `gh-pages` and `/(root)`. The branch includes `.nojekyll`, the web app manifest, icons and a service worker.

<details>
<summary><strong>Project structure</strong></summary>

<br />

```text
Reskala/
├── index.html                    # App shell
├── css/style.css                 # Neo-craft design system
├── js/app.js                     # Routing, scaling, sync and backups
├── data/techcards.json           # Shared schema v2 recipe database
├── icons/                        # PWA and Apple touch icons
├── docs/                         # Product screenshots
├── manifest.webmanifest          # Installable app metadata
└── sw.js                         # Offline and network strategies
```

</details>

## Shared recipe database

The app automatically downloads [`data/techcards.json`](data/techcards.json) at startup. The checked-in file contains the shared recipe database exported from the iOS app.

To publish an update:

1. Export a schema v2 backup from the iOS app.
2. Replace `data/techcards.json` with that export. No application code changes are needed.
3. Make sure the root `exportedAt` is newer than the previously published value.
4. Commit and push the file to `gh-pages`.

At the next launch, each device compares the file's `exportedAt` with its local copy. A newer file atomically replaces the local database. An older or identical file leaves the device copy untouched.

The service worker deliberately handles `data/techcards.json` as **network-only**, never cache-first. Static assets remain cache-first; `index.html` and navigations are network-first with an offline shell fallback.

## Offline behavior and backups

A successful synchronization is stored under the single localStorage key `reskala.db`. If synchronization fails, the app opens that copy and displays its timestamp. With neither a network response nor a local copy, the app explains that an internet connection and restart are required.

The circular-arrow **Backup** screen provides JSON import and export. Import is a **full replacement**, not a merge. Parsing, schema validation, required fields, UUIDs, numeric constraints and duplicate IDs are checked before localStorage is changed. Export creates `Reskala-backup.json` with an iOS-compatible ISO-8601 timestamp.

## JSON schema v2

```json
{
  "exportedAt": "2026-01-01T00:00:00Z",
  "schemaVersion": 2,
  "techCards": [
    {
      "id": "D6406DB4-36A6-4C97-9481-4CB831E4FC90",
      "name": "Example prep",
      "category": "Заготовки",
      "yieldMode": "grams",
      "baseYield": 500,
      "outputWeight": 500,
      "modifiedAt": "2026-01-01T00:00:00Z",
      "ingredients": [
        {
          "id": "C6E1F08E-19D2-45D6-9D57-E1A01BA0A641",
          "name": "Вода",
          "amount": 300,
          "unit": "milliliters",
          "sortOrder": 0
        }
      ],
      "preparationSteps": [
        {
          "id": "5237828C-9C96-47C3-BEC2-C38DC793F03E",
          "text": "Example step",
          "sortOrder": 0
        }
      ]
    }
  ]
}
```

Categories are `Кофе`, `Чай`, `Кухня`, `Бар` and `Заготовки`. `yieldMode` is `portions` or `grams`; ingredient units are `grams`, `milliliters` or `pieces`. Sliders and reverse scaling apply to gram-based recipes, values are rounded to whole units, and output weight is independent of ingredient totals.

## Native app

The native iOS source and documentation live on the [`main` branch](https://github.com/wallh4ck/Reskala). Both versions share the same schema v2 backup format and neo-craft visual language.

## Built with

<p>
  <img src="https://img.shields.io/badge/HTML5-0d1117?style=flat-square&logo=html5&logoColor=79c0ff" alt="HTML5" />
  <img src="https://img.shields.io/badge/CSS3-0d1117?style=flat-square&logo=css3&logoColor=79c0ff" alt="CSS3" />
  <img src="https://img.shields.io/badge/JavaScript-0d1117?style=flat-square&logo=javascript&logoColor=79c0ff" alt="JavaScript" />
  <img src="https://img.shields.io/badge/PWA-0d1117?style=flat-square&logo=pwa&logoColor=79c0ff" alt="PWA" />
  <img src="https://img.shields.io/badge/GitHub%20Pages-0d1117?style=flat-square&logo=githubpages&logoColor=79c0ff" alt="GitHub Pages" />
</p>

Reskala Web has no third-party runtime dependencies.

<br />

<div align="center">
  <p>
    <strong>ASTRO RnD</strong><br />
    <sub>Designed by <a href="https://github.com/wallh4ck">wallh4ck</a> · Feedback &amp; contact: <a href="https://t.me/aimskype">@aimskype</a></sub>
  </p>
  <a href="https://wallh4ck.github.io/Reskala/"><strong>Open Reskala Web</strong></a>
  &nbsp;·&nbsp;
  <a href="https://github.com/wallh4ck/Reskala/issues/new"><strong>Report an issue</strong></a>
</div>

<img src=".github/assets/reskala-footer.svg" alt="" width="100%" />
