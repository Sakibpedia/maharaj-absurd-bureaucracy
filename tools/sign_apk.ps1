$ErrorActionPreference = 'Stop'
$base='C:\Users\sakib\AppData\Local\Temp\opencode\android2'
$jdk=Join-Path $base 'jdk17'
$sdk='C:\Users\sakib\AppData\Local\Android\Sdk'
$env:JAVA_HOME=$jdk
$env:PATH="$jdk\bin;$sdk\build-tools\34.0.0;$env:PATH"
$dir='G:\GTA\Downloads\IGI 3 - S M Nazmuz Sakib\Absurd_Bureaucracy_3D\build'
$unsigned=Join-Path $dir 'MaharajAbsurdBureaucracy_unsigned.apk'
$aligned=Join-Path $dir 'MaharajAbsurdBureaucracy_aligned.apk'
$signed=Join-Path $dir 'MaharajAbsurdBureaucracy_signed.apk'
$ks=Join-Path $dir 'maharaj_release.keystore'
if(-not (Test-Path $ks)){
  & "$jdk\bin\keytool.exe" -genkeypair -v -keystore $ks -alias maharaj -keyalg RSA -keysize 2048 -validity 10000 -storepass maharaj2026 -keypass maharaj2026 -dname "CN=S M Nazmuz Sakib, OU=Games, O=S M Nazmuz Sakib, L=Dhaka, C=BD" | Out-Null
}
& "$sdk\build-tools\34.0.0\zipalign.exe" -f -p 4 $unsigned $aligned
& "$sdk\build-tools\34.0.0\apksigner.bat" sign --ks $ks --ks-key-alias maharaj --ks-pass pass:maharaj2026 --key-pass pass:maharaj2026 --out $signed $aligned
Get-Item $signed | Select-Object FullName,Length,LastWriteTime | Format-List
