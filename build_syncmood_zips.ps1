$ErrorActionPreference = "Stop"

# BUILD Mods - SyncMood Suite (via mod.json)

$Base       = $PSScriptRoot
$ConfigPath = Join-Path $Base "mod.json"
$Stage      = Join-Path $Base "staging"
$OutDir     = Join-Path $Base "dist"
$Utf8NoBom  = New-Object System.Text.UTF8Encoding($false)

if (-not (Test-Path $ConfigPath)) { throw "Fichier mod.json introuvable : $ConfigPath" }
$Cfg = Get-Content -Path $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json

$Ver      = $Cfg.version
$IconBase = if ([string]::IsNullOrWhiteSpace($Cfg.iconBaseName)) { "syncmood_icon" } else { $Cfg.iconBaseName }

$HomeCfg = $Cfg.mods.home
$CalmCfg = $Cfg.mods.calmScreen
$ChrCfg  = $Cfg.mods.syncChron

$HomeZip = $HomeCfg.zipName.Replace("{version}", $Ver)
$CalmZip = $CalmCfg.zipName.Replace("{version}", $Ver)
$ChrZip  = $ChrCfg.zipName.Replace("{version}", $Ver)

function Copy-AsUnixText($Source, $Dest, [hashtable]$Replacements = $null) {
    if (-not (Test-Path $Source)) { throw "Fichier manquant : $Source" }
    $dir = Split-Path $Dest -Parent
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    $content = [System.IO.File]::ReadAllText($Source, [System.Text.Encoding]::UTF8)
    $content = $content -replace "`r`n", "`n" -replace "`r", "`n"
    if ($Replacements) {
        foreach ($pattern in $Replacements.Keys) {
            $content = [regex]::Replace($content, $pattern, $Replacements[$pattern], [System.Text.RegularExpressions.RegexOptions]::Multiline)
        }
    }
    if ($Source.EndsWith(".patch") -and -not $content.EndsWith("`n")) {
        $content += "`n"
    }
    [System.IO.File]::WriteAllText($Dest, $content, $Utf8NoBom)
}

function Write-UnixText($Dest, $Text) {
    $dir = Split-Path $Dest -Parent
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    $content = $Text -replace "`r`n", "`n" -replace "`r", "`n"
    [System.IO.File]::WriteAllText($Dest, $content, $Utf8NoBom)
}

function Copy-OptionalFile($Candidates, $Dest, [switch]$AsText) {
    foreach ($c in $Candidates) {
        if (Test-Path $c) {
            if ($AsText) { Copy-AsUnixText $c $Dest }
            else {
                $dir = Split-Path $Dest -Parent
                if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
                Copy-Item $c $Dest -Force
            }
            return
        }
    }
    Write-Warning "Fichier optionnel non trouve : $($Candidates[0])"
}

function Copy-DocsAndImages($ModRoot, $SyncMyModDir, [switch]$IncludeSettingsIcons) {
    New-Item -ItemType File -Path "$ModRoot\DONTINDX.MSA" -Force | Out-Null
    foreach ($rm in @("README.md", "README_FR.md", "README_DE.md")) {
        Copy-OptionalFile @("$Base\docs\$rm", "$Base\$rm") "$ModRoot\$rm" -AsText
        Copy-OptionalFile @("$Base\docs\$rm", "$Base\$rm") "$SyncMyModDir\files\docs\$rm" -AsText
    }
    foreach ($img in @("installation_completed.png", "installation_aborted.png", "installation_uninstalled.png")) {
        Copy-OptionalFile @("$Base\assets\$img", "$Base\$img") "$SyncMyModDir\$img"
    }
    if ($IncludeSettingsIcons) {
        foreach ($ic in @("${IconBase}.png", "${IconBase}_day.png")) {
            Copy-OptionalFile @("$Base\assets\$ic") "$SyncMyModDir\files\icons\$ic"
        }
    }
}

# Regénère automatiquement les images d'installation et icônes avant packaging
foreach ($imgScript in @("build_images.ps1", "make_install_images.ps1")) {
    $p = Join-Path $Base $imgScript
    if (Test-Path $p) {
        Write-Host "Generation des images ($imgScript, v$Ver)..." -ForegroundColor Cyan
        & $p
        break
    }
}
foreach ($icScript in @("build_icons.ps1", "make_icons.ps1")) {
    $p = Join-Path $Base $icScript
    if (Test-Path $p) {
        Write-Host "Generation des icones ($icScript)..." -ForegroundColor Cyan
        & $p
        break
    }
}

if (Test-Path $Stage) { Remove-Item $Stage -Recurse -Force }
if (-not (Test-Path $OutDir)) { New-Item -ItemType Directory -Path $OutDir -Force | Out-Null }

$CoreQml1A = @("SyncMoodConfig.qml","DateWindow.qml","ModeIcon.qml")
$CoreQml1B = @("SyncMoodI18n.qml","DigitalClock.qml","AnalogQmlClock.qml","AnalogPngClock.qml","ClockView.qml")

# -------- Mod 1 : SyncMood_Home_v{version}.zip --------
$M1Root = Join-Path $Stage "Mod1_Home"
$M1 = Join-Path $M1Root "SyncMyMod"
Copy-AsUnixText "$Base\installers\home\autoinstall.sh" "$M1\autoinstall.sh" @{
    '^MODNAME="[^"]*"'   = "MODNAME=""$($HomeCfg.modName)"""
    '^OTHER_MOD="[^"]*"' = "OTHER_MOD=""$($HomeCfg.otherMod)"""
    '^FANCYNAME="[^"]*"' = "FANCYNAME=""$($HomeCfg.fancyName)"""
    '^VERSION="[^"]*"'   = "VERSION=""$Ver"""
}
Copy-AsUnixText "$Base\Mod1\files\patch\master.patch" "$M1\files\patch\master.patch"
Copy-AsUnixText "$Base\Mod1\files\qml\HomeClockOverlay.qml" "$M1\files\qml\HomeClockOverlay.qml"
Copy-AsUnixText "$Base\Mod2\files\scripts\syncmood_importer.sh" "$M1\files\scripts\syncmood_importer.sh"
Copy-AsUnixText "$Base\Mod3\files\qml\SyncMoodSettings.qml" "$M1\files\qml\SyncMoodSettings.qml"
foreach ($f in $CoreQml1A) { Copy-AsUnixText "$Base\1A\files\qml\$f" "$M1\files\qml\$f" }
foreach ($f in $CoreQml1B) { Copy-AsUnixText "$Base\1B\files\qml\$f" "$M1\files\qml\$f" }
foreach ($j in Get-ChildItem "$Base\Mod3\files\langs\*.json") { Copy-AsUnixText $j.FullName "$M1\files\lang\$($j.Name)" }
Copy-DocsAndImages $M1Root $M1 -IncludeSettingsIcons
Compress-Archive -Path "$M1Root\*" -DestinationPath (Join-Path $OutDir $HomeZip) -Force

# -------- Mod 2 : SyncMood_CalmScreen_v{version}.zip --------
$M2Root = Join-Path $Stage "Mod2_CalmScreen"
$M2 = Join-Path $M2Root "SyncMyMod"
Copy-AsUnixText "$Base\installers\calmScreen\autoinstall.sh" "$M2\autoinstall.sh" @{
    '^MODNAME="[^"]*"'   = "MODNAME=""$($CalmCfg.modName)"""
    '^OTHER_MOD="[^"]*"' = "OTHER_MOD=""$($CalmCfg.otherMod)"""
    '^FANCYNAME="[^"]*"' = "FANCYNAME=""$($CalmCfg.fancyName)"""
    '^VERSION="[^"]*"'   = "VERSION=""$Ver"""
}
Copy-AsUnixText "$Base\Mod2\files\qml\CalmScreen-mode.qml" "$M2\files\qml\CalmScreen-mode.qml"
Copy-AsUnixText "$Base\Mod2\files\qml\CalmClockOverlay.qml" "$M2\files\qml\CalmClockOverlay.qml"
Copy-AsUnixText "$Base\Mod2\files\scripts\syncmood_importer.sh" "$M2\files\scripts\syncmood_importer.sh"
Copy-AsUnixText "$Base\Mod3\files\qml\SyncMoodSettings.qml" "$M2\files\qml\SyncMoodSettings.qml"
foreach ($f in $CoreQml1A) { Copy-AsUnixText "$Base\1A\files\qml\$f" "$M2\files\qml\$f" }
foreach ($f in $CoreQml1B) { Copy-AsUnixText "$Base\1B\files\qml\$f" "$M2\files\qml\$f" }
foreach ($j in Get-ChildItem "$Base\Mod3\files\langs\*.json") { Copy-AsUnixText $j.FullName "$M2\files\lang\$($j.Name)" }
Copy-DocsAndImages $M2Root $M2 -IncludeSettingsIcons
Compress-Archive -Path "$M2Root\*" -DestinationPath (Join-Path $OutDir $CalmZip) -Force

# -------- Mod 3 : SyncChron_Resources_v{version}.zip --------
$M3Root = Join-Path $Stage "Mod3_SyncChron"
$M3 = Join-Path $M3Root "SyncMyMod"
Copy-AsUnixText "$Base\installers\syncChron\autoinstall.sh" "$M3\autoinstall.sh" @{
    '^FANCYNAME="[^"]*"' = "FANCYNAME=""$($ChrCfg.fancyName)"""
    '^VERSION="[^"]*"'   = "VERSION=""$Ver"""
}

$UserSyncMood = "$Base\Mod3\SyncMood"
$M3SyncMood   = "$M3Root\SyncMood"
New-Item -ItemType Directory -Path $M3SyncMood -Force | Out-Null
if (Test-Path $UserSyncMood) {
    Copy-Item -Path "$UserSyncMood\*" -Destination $M3SyncMood -Recurse -Force
}

$FolderInfos = @{
    "clockPacks" = "Drop subfolders (dial.png, hour.png, minute.png, second.png opt., dot.png opt.), multi-dial subfolders with clockCalmNN.png, OR flat clockCalmNN.png files here.`n"
    "photos"     = "Drop Home Screen gallery images here (*.png, *.jpg, *.jpeg).`n"
    "videos"     = "Drop Calm Screen looping videos here (*.mp4) + optional matching thumbnail (*.png, same name).`n"
    "icons"      = "Drop custom button icons here (transparent PNG, 48x48 or 64x64): btn_map.png, btn_digital.png, btn_analog.png, btn_photo.png.`n"
    "lang"       = "Drop community translation JSON files (e.g. es.json) and optional README_ES.md here.`n"
    "docs"       = "Drop translated README_*.md files here (optional; fallback is README.md).`n"
}
foreach ($sub in $FolderInfos.Keys) {
    $subPath = Join-Path $M3SyncMood $sub
    if (-not (Test-Path $subPath)) { New-Item -ItemType Directory -Path $subPath -Force | Out-Null }
    $infoFile = Join-Path $subPath "INFO.txt"
    if (-not (Test-Path $infoFile)) { Write-UnixText $infoFile $FolderInfos[$sub] }
}

foreach ($j in Get-ChildItem "$Base\Mod3\files\langs\*.json") { Copy-AsUnixText $j.FullName "$M3SyncMood\lang\$($j.Name)" }
foreach ($rm in @("README.md", "README_FR.md", "README_DE.md")) { Copy-OptionalFile @("$Base\docs\$rm", "$Base\$rm") "$M3SyncMood\docs\$rm" -AsText }
Copy-DocsAndImages $M3Root $M3
Compress-Archive -Path "$M3Root\*" -DestinationPath (Join-Path $OutDir $ChrZip) -Force

# -------- Mod 4 : SyncMood_Cleanup_v{version}.zip --------
$CleanZip = "SyncMood_Cleanup_v$Ver.zip"
$M4Root = Join-Path $Stage "Mod4_Cleanup"
$M4 = Join-Path $M4Root "SyncMyMod"
Copy-AsUnixText "$Base\installers\cleanup\autoinstall.sh" "$M4\autoinstall.sh" @{
    '^VERSION="[^"]*"' = "VERSION=""$Ver"""
}
New-Item -ItemType File -Path "$M4Root\DONTINDX.MSA" -Force | Out-Null
Copy-OptionalFile @("$Base\docs\README.md", "$Base\README.md") "$M4Root\README.md" -AsText
Compress-Archive -Path "$M4Root\*" -DestinationPath (Join-Path $OutDir $CleanZip) -Force

# Nettoyage automatique
if (Test-Path $Stage) { Remove-Item $Stage -Recurse -Force }

Write-Host "Termine ! 4 archives pretes dans : $OutDir" -ForegroundColor Green
Write-Host " - $HomeZip" -ForegroundColor Green
Write-Host " - $CalmZip" -ForegroundColor Green
Write-Host " - $ChrZip" -ForegroundColor Green
Write-Host " - $CleanZip" -ForegroundColor Green