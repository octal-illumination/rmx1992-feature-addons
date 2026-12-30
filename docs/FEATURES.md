# rmx1992-feature-addons — feature matrix

> **Note:** All documentation and code in this project are purely AI-generated.

| Feature | Status | Config flag | Upstream pin | Why |
|---|---|---|---|---|
| RealmeParts | Enabled (default) | `ENABLE_REALMEPARTS=1` | `HyperTeam/android_packages_apps_RealmeParts` `lineage-21` `778a96b1b286aecffe1e077d6b5214823e95f8a3` | Upstream sync from HyperTeam lineage-21 + X2 features; replaces in-tree device/X2/RealmeParts at apply time; modern Gradle/unit tests. |
| GameSpace | Enabled (default) | `ENABLE_GAMESPACE=1` | `Evolution-X/packages_apps_GameSpace` `cnb` `50da9aef2fb407ce855a8fb54b90836e7bb2bd74` | Chosen over proprietary RMX1992 ColorOS Game Space: open-source (Apache-2.0), actively maintained for Android 17, Soong-native, builds on stock LOS 24 after removing two crDroid-only static libs. |
| crDroid Settings / custom tiles | Planned (off) | `ENABLE_CRDROID_SETTINGS=0` | `crdroidandroid/android_packages_apps_crDroidSettings` `17.0` | Needs selective port of crDroid framework/Settings hooks; catalog explored (QuickSettings, StatusBar, LockScreen, Notifications, Buttons, Navigation, NetworkTraffic, DynamicBar, EdgeLight, NavbarStyles, AODSchedule, Doze, SmartPixels). |
| Evolver | Planned (off) | `ENABLE_EVOLVER=0` | `Evolution-X/packages_apps_Evolver` `cnb` | Depends on Evolution-X framework patches; not standalone. |
| Island / Shelter | Not included | — | `oasisfeng/island` / `PeterCxy/Shelter` | Ordinary installable apps; user decision: ignore in ROM, install later when needed. |
| Cloned Apps / Multiuser | Not here | device overlay | AOSP built-in (`config_cloned_apps_page_enabled`, `config_multiuserMaximumUsers`, `config_enableMultiUserUI`) | Already in LOS 24/AOSP — just enabled via `device/realme/X2` overlay. |
