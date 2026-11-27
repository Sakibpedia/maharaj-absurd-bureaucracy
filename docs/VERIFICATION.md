# Verification — Maharaj: Absurd Bureaucracy

Godot 4.6 stable, Windows.

| Suite | Result |
|---|---|
| `CityTest3D.tscn` | `[CITY3D] PASS` — 29 interactables, Blender GLBs, player + camera |
| `run_all.ps1` | `[DECREE] ALL 15 DECREES PASS` — all decrees completed via real `force_action` interaction hook |
| Windows export | `MaharajAbsurdBureaucracy.exe` created (105 MB) |
| Web export | `build/web/index.html` + wasm + pck created |
| Android APK | Assembled from Godot 4.6 template + PCK, zip-aligned and signed; `apksigner verify` passes v2/v3 |
| Screenshots | Menu, 3D kingdom and summary rendered from the running game |

Made by S M Nazmuz Sakib.
