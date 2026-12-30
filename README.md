# rmx1992-feature-addons

> **Note:** All documentation and code in this project are purely AI-generated.

Separate, config-gated repository for **optional custom ROM features** sourced from other
LineageOS/AOSP projects. Generic ROM extras live here; device hardware bring-up stays in the device tree.

## Design

- `upstreams.lock` — pinned upstream repo / branch / commit for every tracked feature.
- `config/features.conf` — enable flags (only implemented features are allowed to be 1).
- `features/<id>/` — metadata (`feature.conf`), integration patches, notes.
- `scripts/apply.sh <tree>` — run on the build host after `repo sync`: fetches pinned upstream
  sources into the source tree, applies per-feature patches, and generates
  `vendor/rmx1992/addons/features.mk` (product packages + Soong namespaces).
- `scripts/verify.sh <tree>` — checks enabled-feature state.
- `.github/workflows/validate.yml` — checks patch applicability + script syntax.
- `.github/workflows/sync-upstreams.yml` — weekly upstream drift check, opens an issue on change.

The device tree conditionally inherits `vendor/rmx1992/addons/features.mk` via
`inherit-product-if-exists`.

## Implemented (config-gated)

| Feature | Default | Upstream | Notes |
|---|---|---|---|
| `crdroid-settings` | **enabled (selective)** | `crdroidandroid/android_packages_apps_crDroidSettings` @ `17.0` `539f3950` | QuickSettings category selective port into Settings via `crDroidSettings/src` + `res` and a top-level preference; LOS24 key compatibility; payload in `features/crdroid-settings/`. |
| `realme-parts` | **enabled** | `HyperTeam/android_packages_apps_RealmeParts` @ `lineage-21` `778a96b1` (GPL-3.0) | Upstream-synced RealmeParts with X2 features (refresh 60/90/90-forced, screen-off gestures, AmdSensor) + Soong Android.mk + modern Gradle 7.6.4/AGP 7.4.2 + JUnit tests; applied into `packages/apps/RealmeParts` and replaces the in-tree copy at build time. |
| `gamespace` | **enabled** | `Evolution-X/packages_apps_GameSpace` @ `cnb` `50da9aef` (Apache-2.0) | Open-source GameSpace (crDroid Team); drop-in with a 2-line LOS24 Android.bp patch (removes crDroid-only `com.crdroid.apps.resources` + `commonutils` static libs). |

## Planned candidates (metadata only; disabled)

| Feature | Upstream | Why not wired yet |
|---|---|---|
| `crdroid-settings` (selective QuickSettings port) | `crdroidandroid/android_packages_apps_crDroidSettings` `17.0` `539f3950` | **enabled**: QuickSettings category (QS layout/panel style/shade layout/header image/brightness/volume/ringer/tile shape/icon/animation/footer) integrated as a LOS Settings top-level entry; other categories remain unported |
| `evolver` | `Evolution-X/packages_apps_Evolver` `cnb` | depends on Evolution-X framework patches |

Not in this repo by decision: **Island/Shelter** (ordinary installable apps; install later when wanted),
**cloned apps** and **multiuser** (AOSP features just disabled in LOS 24 — enabled via device overlay).
