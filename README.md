# Maharaj: Absurd Bureaucracy

![Banner](docs/images/banner.png)

A **true 3D comedy management game** built directly from the joke logic in the recording: a delusional Maharaj rules a new country of 200 citizens, writes a constitution where whatever the king likes becomes law, taxes people at 90%, buys a highway just to collect tolls, hires tax collectors, bans stand-up comedians and defends the realm with a bhabhi and a "never pick up a flying arrow" rule.

Made in **Godot 4.6** with **Blender 5.3** low-poly models.

![3D gameplay](docs/images/gameplay-kingdom.png)

## Play

- **CrazyGames:** https://developer.crazygames.com/games/c86b9245-2359-4a55-8d84-520446a25a65 (Game ID **188739**, submitted 28 Nov 2026, awaiting review)
- **Browser hosted build:** https://sakibpedia.github.io/maharaj-absurd-bureaucracy/
- **Windows:** download `MaharajAbsurdBureaucracy.exe` from the [Releases page](https://github.com/Sakibpedia/maharaj-absurd-bureaucracy/releases) and double-click.
- **Browser file:** download `web-build.zip`, extract, and serve `index.html` with any static web server (WebGL/WebAssembly required).

## The 15 decrees

1. Name the new country
2. Count 200 citizens
3. Split by religion
4. Ban stand-up comedians
5. Write the constitution
6. 90% tax
7. Buy the highway
8. Hire tax collectors
9. Tax the husbands
10. Stop inflation
11. Bhabhi as commander
12. Flying arrow rule
13. Fish-eye archery
14. Enemy king
15. Final audit

## Controls

`WASD` walk · `Q` rotate camera · `E` interact / advance objective · `R` retry · `N` next decree · `M` menu

## Project layout

```
blender/make_models.py      Blender script that generates every GLB model
assets/models/*.glb         11 low-poly 3D models (king, citizens, palace, houses…)
scripts/autoload/Game.gd    Decrees, wallet, popularity, save
scripts/world/Kingdom3D.gd  3D world, Blender models, movement, objectives
scripts/ui/*                 Menu and court HUD
tools/test/                  City and 15-decree headless suites
tools/make_visuals.py        README banner generator
```

## Build and test

```powershell
blender --background --python blender/make_models.py
godot --headless --path . --import
godot --headless --path . res://tools/test/CityTest3D.tscn
powershell tools/test/run_all.ps1 -Godot "G:\Softwares\Godot_v4.6-stable_win64.exe\Godot_v4.6-stable_win64_console.exe"
godot --headless --path . --export-release "Windows Desktop"
godot --headless --path . --export-release "Web"
```

## Verification

- `[CITY3D] PASS` — 29 interactables, 3D models load, player and camera present
- `[DECREE] ALL 15 DECREES PASS` — every decree completed through real interaction hooks
- Windows EXE and Web HTML exported successfully
- Real 3D gameplay screenshots captured

### Android build

A signed APK is attached to the release: `MaharajAbsurdBureaucracy_signed.apk` (signature v2/v3 verified).

The machine's Godot Android validator rejects direct export (`Cannot export project with preset "Android" due to configuration errors`) even for an empty project. The APK was therefore assembled using the same fallback pipeline as the earlier IGI builds:

```powershell
godot --headless --path . --export-pack "Windows Desktop" build/game.pck
python tools/assemble_apk.py
powershell tools/sign_apk.ps1
```

`assemble_apk.py` places the PCK into the official Godot 4.6 `android_release.apk` template; `sign_apk.ps1` zip-aligns and signs it with JDK 17 and Android build-tools. A standard Android export preset is also included for correctly configured machines.

## Credits

**Made by S M Nazmuz Sakib.** No open-source license is granted for the original work.
