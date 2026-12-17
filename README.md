# Reskala Web

A dependency-free PWA for coffee-shop recipe cards. Reskala scales ingredients, supports reverse scaling for gram-based prep recipes, shows ordered preparation steps, and keeps a local copy for offline work.

The interface follows the native iOS app: warm cream background, white cards, mint category badges, and terracotta controls. All recipe and backup data uses **schema v2**, shared with the iOS version.

## Screenshots

<p align="center">
  <img src="docs/screenshot-home.png" alt="Reskala category folders" width="360">
  <img src="docs/screenshot-recipe.png" alt="Gram-based recipe scaling" width="360">
</p>

## Run and deploy

No build step, package manager, framework, or runtime dependency is required.

- **GitHub Pages:** enable **Settings → Pages → Deploy from a branch**, select `gh-pages` and `/(root)`. The public deployment is [wallh4ck.github.io/Reskala](https://wallh4ck.github.io/Reskala/).
- **Local development:** serve this directory over HTTP, for example `python3 -m http.server 8000`, then open `http://localhost:8000`.
- **Direct file mode:** `index.html` can be opened directly after a local backup has been imported. Browser security normally blocks `fetch()` from `file://`, so use HTTP or Pages to synchronize the shared database.

On iPhone, open the Pages URL in Safari and choose **Share → Add to Home Screen**. The manifest uses standalone display; Android icons include maskable purpose.

## Update the shared recipe database

The application automatically downloads [`data/techcards.json`](data/techcards.json) at startup. The checked-in file currently contains **mock data only**: two recipes in each of the five categories.

To publish real recipes:

1. Export a schema v2 backup from the iOS app.
2. Replace `data/techcards.json` with that export. No application code changes are needed.
3. Make sure the root `exportedAt` is newer than the previously published value (the iOS export timestamp does this automatically).
4. Commit and push the file to `gh-pages`.

At the next app launch, each device compares the file's `exportedAt` with its local copy. A newer file atomically replaces the local database. An older or identical file leaves the device copy untouched.

The service worker deliberately handles `data/techcards.json` as **network-only**, never cache-first. Static assets remain cache-first; `index.html` and navigations are network-first with an offline shell fallback.

## Offline behavior and backups

A successful synchronization is stored under the single localStorage key `reskala.db`. If synchronization fails, the app opens that copy and displays its timestamp. With neither a network response nor a local copy, the app explains that an internet connection and restart are required.

The circular-arrow **Backup** screen provides emergency JSON import and export. Import is a **full replacement**, not a merge. Parsing, schema validation, required fields, UUIDs, numeric constraints, and duplicate IDs are checked before localStorage is changed. Export creates `Reskala-backup.json` with an iOS-compatible ISO-8601 timestamp.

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

Categories are `Кофе`, `Чай`, `Кухня`, `Бар`, and `Заготовки`. `yieldMode` is `portions` or `grams`; ingredient units are `grams`, `milliliters`, or `pieces`. As in the iOS app, sliders and reverse scaling apply to gram-based recipes, values are rounded to whole units, and output weight is independent of ingredient totals.

## Native app

iOS source and documentation: [github.com/wallh4ck/Reskala](https://github.com/wallh4ck/Reskala).

---

**ASTRO RnD** · Designed by [wallh4ck](https://github.com/wallh4ck) · No accounts, analytics, or third-party libraries.
