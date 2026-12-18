@echo off
setlocal EnableExtensions EnableDelayedExpansion
chcp 65001 >nul
title ViceDealerships v1.0 - Installer (VODKA + VISE)

echo ============================================================================
echo   ViceDealerships v1.0 - GTA VI PC Mod Installer (VODKA + VISE)
echo ============================================================================
echo.

set "SRC_DIR=%~dp0"
if not exist "%SRC_DIR%files\plugins\ViceDealerships.asi" (
    echo [FEHLER] files\plugins\ViceDealerships.asi wurde nicht gefunden!
    echo Bitte entpacke das komplette Release-Archiv, bevor du INSTALL.bat startest.
    pause
    exit /b 1
)

echo [*] Suche automatisch nach deiner VODKA-Installation (vodka.exe)...
set "VODKA_DIR="
for /f "usebackq delims=" %%P in (`powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$found = New-Object System.Collections.Generic.List[string];" ^
  "$cfg = Join-Path $env:APPDATA 'app.skuza.vodka\launcher-config.json';" ^
  "if (Test-Path $cfg) {" ^
  "  try {" ^
  "    $txt = Get-Content $cfg -Raw;" ^
  "    [regex]::Matches($txt, '[A-Za-z]:\\\\[^\""\r\n]+') | ForEach-Object {" ^
  "      $p = $_.Value -replace '\\\\','\';" ^
  "      if (Test-Path (Join-Path $p 'vodka.exe')) { if (-not $found.Contains($p)) { $found.Add($p) } }" ^
  "      $par = Split-Path $p -Parent;" ^
  "      if ($par -and (Test-Path (Join-Path $par 'vodka.exe'))) { if (-not $found.Contains($par)) { $found.Add($par) } }" ^
  "    }" ^
  "  } catch {}" ^
  "}" ^
  "$subPaths = @('vodka-win64','D-LOADs\vodka-win64','Downloads\vodka-win64','Games\vodka-win64','GTA6\vodka-win64','VODKA\vodka-win64','VODKA');" ^
  "$drives = Get-PSDrive -PSProvider FileSystem | Select-Object -ExpandProperty Root;" ^
  "foreach ($d in $drives) {" ^
  "  foreach ($sp in $subPaths) {" ^
  "    $cand = Join-Path $d $sp;" ^
  "    if (Test-Path (Join-Path $cand 'vodka.exe')) { if (-not $found.Contains($cand)) { $found.Add($cand) } }" ^
  "  }" ^
  "}" ^
  "foreach ($u in @($env:USERPROFILE, (Join-Path $env:USERPROFILE 'Downloads'), (Join-Path $env:USERPROFILE 'Desktop'))) {" ^
  "  foreach ($n in @('vodka-win64','VODKA')) {" ^
  "    $cand = Join-Path $u $n;" ^
  "    if (Test-Path (Join-Path $cand 'vodka.exe')) { if (-not $found.Contains($cand)) { $found.Add($cand) } }" ^
  "  }" ^
  "}" ^
  "if ($found.Count -gt 0) { $found[0] }"`) do (
    set "VODKA_DIR=%%P"
)

if defined VODKA_DIR (
    echo [OK] VODKA-Ordner gefunden: "%VODKA_DIR%"
    echo.
    set /p "USE_FOUND=Diesen Ordner verwenden? [J/n] (oder eigenen Pfad eingeben): "
    if /i "!USE_FOUND!"=="n" set "VODKA_DIR="
    if /i "!USE_FOUND!"=="nein" set "VODKA_DIR="
    if not "!USE_FOUND!"=="" if /i not "!USE_FOUND!"=="j" if /i not "!USE_FOUND!"=="ja" if /i not "!USE_FOUND!"=="y" if /i not "!USE_FOUND!"=="n" if /i not "!USE_FOUND!"=="nein" (
        set "VODKA_DIR=!USE_FOUND:"=!"
    )
)

if not defined VODKA_DIR (
    echo [!] VODKA-Ordner nicht automatisch bestaetigt. Oeffne Ordner-Auswahl...
    for /f "usebackq delims=" %%B in (`powershell -NoProfile -ExecutionPolicy Bypass -Command ^
      "Add-Type -AssemblyName System.Windows.Forms;" ^
      "$dlg = New-Object System.Windows.Forms.FolderBrowserDialog;" ^
      "$dlg.Description = 'Bitte waehle deinen VODKA-Ordner (enthaelt vodka.exe)';" ^
      "if ($dlg.ShowDialog() -eq 'OK') { $dlg.SelectedPath }"`) do (
        set "VODKA_DIR=%%B"
    )
)

if not defined VODKA_DIR (
    echo [ABBRUCH] Kein Ordner gewaehlt.
    pause
    exit /b 1
)

if not exist "%VODKA_DIR%\vodka.exe" (
    echo [WARNUNG] In "%VODKA_DIR%" wurde keine vodka.exe gefunden!
    set /p "CONT=Trotzdem fortfahren? [j/N]: "
    if /i not "!CONT!"=="j" if /i not "!CONT!"=="ja" exit /b 1
)

echo.
echo Was moechtest du tun?
echo   [1] ViceDealerships installieren / aktualisieren (Standard)
echo   [2] ViceDealerships deinstallieren
echo.
set /p "ACTION=Auswahl [1/2]: "
if "%ACTION%"=="2" goto :UNINSTALL

:INSTALL
echo.
if not exist "%VODKA_DIR%\vise_core.dll" (
    echo [HINWEIS] vise_core.dll wurde nicht gefunden!
    echo Bitte stelle sicher, dass VISE ^(v0.7.1+^) in "%VODKA_DIR%" installiert ist.
    echo Download: https://github.com/letilav0/VISE/releases
    echo.
)

if not exist "%VODKA_DIR%\plugins" mkdir "%VODKA_DIR%\plugins"
if not exist "%VODKA_DIR%\mods" mkdir "%VODKA_DIR%\mods"

echo [*] Installiere Plugin nach "%VODKA_DIR%\plugins\ViceDealerships.asi"...
copy /y "%SRC_DIR%files\plugins\ViceDealerships.asi" "%VODKA_DIR%\plugins\ViceDealerships.asi" >nul
if errorlevel 1 (
    echo [FEHLER] Konnte ViceDealerships.asi nicht kopieren! Laeuft GTA 6 noch?
    pause
    exit /b 1
)

if exist "%VODKA_DIR%\mods\ViceDealerships.asi" (
    del /f /q "%VODKA_DIR%\mods\ViceDealerships.asi" >nul 2>&1
    echo [OK] Alte Version aus mods\ entfernt (laeuft jetzt als VISE-Plugin in plugins\).
)

if exist "%VODKA_DIR%\mods\ViceDealerships_stands.ini" (
    echo.
    set /p "OVERWRITE_INI=Vorhandene ViceDealerships_stands.ini mit Release-Standortliste ueberschreiben? [j/N]: "
    if /i "!OVERWRITE_INI!"=="j" (
        copy /y "%SRC_DIR%files\mods\ViceDealerships_stands.ini" "%VODKA_DIR%\mods\ViceDealerships_stands.ini" >nul
        echo [OK] ViceDealerships_stands.ini aktualisiert.
    ) else (
        echo [OK] Bestehende ViceDealerships_stands.ini beibehalten.
    )
) else (
    copy /y "%SRC_DIR%files\mods\ViceDealerships_stands.ini" "%VODKA_DIR%\mods\ViceDealerships_stands.ini" >nul
    echo [OK] Autohaus-Standorte (ViceDealerships_stands.ini) installiert.
)

if exist "%VODKA_DIR%\vise.ini" (
    powershell -NoProfile -ExecutionPolicy Bypass -Command ^
      "$p = '%VODKA_DIR%\vise.ini';" ^
      "$c = Get-Content $p -Raw;" ^
      "if ($c -match 'enable_overlay\s*=\s*false') {" ^
      "  $c = $c -replace 'enable_overlay\s*=\s*false', 'enable_overlay = true';" ^
      "  Set-Content $p $c -NoNewline;" ^
      "  Write-Output '[OK] vise.ini: enable_overlay = true aktiviert.';" ^
      "}"
)

echo.
echo ============================================================================
echo   INSTALLATION ABGESCHLOSSEN!
echo ============================================================================
echo   Zielordner : %VODKA_DIR%
echo   Plugin     : plugins\ViceDealerships.asi
echo   Standorte  : mods\ViceDealerships_stands.ini
echo.
echo   Wichtig:
echo   1. Im VODKA Launcher unter Mods -^> VISE -^> Plugins pruefen,
echo      dass "ViceDealerships.asi" aktiviert ist.
echo   2. Nach dem Kauf eines Autos im Pay 'n' Spray anmelden,
echo      damit es in der Scooter Bros App erscheint!
echo ============================================================================
pause
exit /b 0

:UNINSTALL
echo.
if exist "%VODKA_DIR%\plugins\ViceDealerships.asi" (
    del /f /q "%VODKA_DIR%\plugins\ViceDealerships.asi"
    echo [OK] plugins\ViceDealerships.asi entfernt.
)
if exist "%VODKA_DIR%\mods\ViceDealerships.asi" (
    del /f /q "%VODKA_DIR%\mods\ViceDealerships.asi"
    echo [OK] mods\ViceDealerships.asi entfernt.
)
echo [OK] Deinstallation abgeschlossen (ViceDealerships_stands.ini wurde beibehalten).
pause
exit /b 0
