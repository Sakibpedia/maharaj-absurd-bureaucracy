"""Fallback APK builder: Godot 4.6 release template + game PCK.

Used because the machine's Godot Android validator rejects the toolchain even
for an empty project. The result is zip-aligned and signed by sign_apk.ps1.
"""
import os, zipfile

ROOT = os.path.join(os.path.dirname(__file__), "..")
TPL = r"C:\Users\sakib\AppData\Roaming\Godot\export_templates\4.6.stable\android_release.apk"
PCK = os.path.join(ROOT, "build", "game.pck")
OUT = os.path.join(ROOT, "build", "MaharajAbsurdBureaucracy_unsigned.apk")

if os.path.exists(OUT):
    os.remove(OUT)
with zipfile.ZipFile(TPL, "r") as zin, zipfile.ZipFile(OUT, "w", zipfile.ZIP_DEFLATED) as zout:
    for item in zin.infolist():
        if item.filename.startswith("META-INF/") and item.filename.endswith((".RSA", ".SF", ".MF")):
            continue
        zout.writestr(item, zin.read(item.filename))
    zout.write(PCK, "assets/main.pck")
print("assembled", OUT, os.path.getsize(OUT), "bytes")
