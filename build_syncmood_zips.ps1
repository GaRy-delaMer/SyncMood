$ErrorActionPreference = "Stop"

# BUILD Mods

$Base  = $PSScriptRoot
$Stage = Join-Path $Base "staging"
$OutDir   = Join-Path $Base "dist"
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Copy-AsUnixText($Source, $Dest) {
    if (-not (Test-Path $Source)) { throw "Fichier manquant : $Source" }
    $dir = Split-Path $Dest -Parent
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    $content = [System.IO.File]::ReadAllText($Source, [System.Text.Encoding]::UTF8)
	$content = $content -replace "`r`n", "`n" -replace "`r", "`n"
	if ($Source.EndsWith(".patch") -and -not $content.EndsWith("`n")) { $content += "`n" }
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

function Copy-DocsAndImages($ModRoot, $SyncMyModDir) {
    New-Item -ItemType File -Path "$ModRoot\DONTINDX.MSA" -Force | Out-Null
    foreach ($rm in @("README.md", "README_FR.md", "README_DE.md")) {
        Copy-OptionalFile @("$Base\$rm", "$Base\docs\$rm") "$ModRoot\$rm" -AsText
    }
    foreach ($img in @("installation_completed.png", "installation_aborted.png", "installation_uninstalled.png")) {
        Copy-OptionalFile @("$Base\assets\$img", "$Base\$img") "$SyncMyModDir\$img"
    }
	foreach ($ic in @("syncmood_icon.png", "syncmood_icon_day.png")) {
		Copy-OptionalFile @("$Base\assets\$ic") "$SyncMyModDir\files\icons\$ic"
	}
    foreach ($rm in @("README.md", "README_FR.md", "README_DE.md")) {
        Copy-OptionalFile @("$Base\$rm", "$Base\docs\$rm") "$ModRoot\$rm" -AsText
        Copy-OptionalFile @("$Base\$rm", "$Base\docs\$rm") "$SyncMyModDir\files\docs\$rm" -AsText
    }
}

if (Test-Path $Stage) { Remove-Item $Stage -Recurse -Force }
if (-not (Test-Path $OutDir)) { New-Item -ItemType Directory -Path $OutDir -Force | Out-Null }

$CoreQml1A = @("SyncMoodConfig.qml","DateWindow.qml","ModeIcon.qml")
$CoreQml1B = @("SyncMoodI18n.qml","DigitalClock.qml","AnalogQmlClock.qml","AnalogPngClock.qml","ClockView.qml")

# -------- Mod 1 : SyncMood_Home.zip --------
$M1Root = Join-Path $Stage "Mod1_Home"
$M1 = Join-Path $M1Root "SyncMyMod"
Copy-AsUnixText "$Base\installers\home\autoinstall.sh" "$M1\autoinstall.sh"
Copy-AsUnixText "$Base\Mod1\files\patch\master.patch" "$M1\files\patch\master.patch"
Copy-AsUnixText "$Base\Mod1\files\qml\HomeClockOverlay.qml" "$M1\files\qml\HomeClockOverlay.qml"
Copy-AsUnixText "$Base\Mod2\files\scripts\syncmood_importer.sh" "$M1\files\scripts\syncmood_importer.sh"
Copy-AsUnixText "$Base\Mod3\files\qml\SyncMoodSettings.qml" "$M1\files\qml\SyncMoodSettings.qml"
foreach ($f in $CoreQml1A) { Copy-AsUnixText "$Base\1A\files\qml\$f" "$M1\files\qml\$f" }
foreach ($f in $CoreQml1B) { Copy-AsUnixText "$Base\1B\files\qml\$f" "$M1\files\qml\$f" }
foreach ($j in Get-ChildItem "$Base\Mod3\files\langs\*.json") { Copy-AsUnixText $j.FullName "$M1\files\lang\$($j.Name)" }
Copy-DocsAndImages $M1Root $M1
Compress-Archive -Path "$M1Root\*" -DestinationPath "$OutDir\SyncMood_Home.zip" -Force

# -------- Mod 2 : SyncMood_CalmScreen.zip --------
$M2Root = Join-Path $Stage "Mod2_CalmScreen"
$M2 = Join-Path $M2Root "SyncMyMod"
Copy-AsUnixText "$Base\installers\calmScreen\autoinstall.sh" "$M2\autoinstall.sh"
Copy-AsUnixText "$Base\Mod2\files\qml\CalmScreen-mode.qml" "$M2\files\qml\CalmScreen-mode.qml"
Copy-AsUnixText "$Base\Mod2\files\scripts\syncmood_importer.sh" "$M2\files\scripts\syncmood_importer.sh"
Copy-AsUnixText "$Base\Mod3\files\qml\SyncMoodSettings.qml" "$M2\files\qml\SyncMoodSettings.qml"
Copy-AsUnixText "$Base\Mod2\files\qml\CalmClockOverlay.qml" "$M2\files\qml\CalmClockOverlay.qml"
foreach ($f in $CoreQml1A) { Copy-AsUnixText "$Base\1A\files\qml\$f" "$M2\files\qml\$f" }
foreach ($f in $CoreQml1B) { Copy-AsUnixText "$Base\1B\files\qml\$f" "$M2\files\qml\$f" }
foreach ($j in Get-ChildItem "$Base\Mod3\files\langs\*.json") { Copy-AsUnixText $j.FullName "$M2\files\lang\$($j.Name)" }
Copy-DocsAndImages $M2Root $M2
Compress-Archive -Path "$M2Root\*" -DestinationPath "$OutDir\SyncMood_CalmScreen.zip" -Force

# -------- Mod 3 : SyncChron_Resources.zip --------
$M3Root = Join-Path $Stage "Mod3_SyncChron"
$M3 = Join-Path $M3Root "SyncMyMod"
Copy-AsUnixText "$Base\installers\syncChron\autoinstall.sh" "$M3\autoinstall.sh"

# Copie binaire integrale de tes ressources persistantes Mod3\SyncMood\
$UserSyncMood = "$Base\Mod3\SyncMood"
$M3SyncMood   = "$M3Root\SyncMood"
New-Item -ItemType Directory -Path $M3SyncMood -Force | Out-Null
foreach ($rm in @("README.md","README_FR.md","README_DE.md")) {
    Copy-OptionalFile @("$Base\$rm","$Base\docs\$rm") "$M3SyncMood\docs\$rm" -AsText 
}

if (Test-Path $UserSyncMood) {
    Copy-Item -Path "$UserSyncMood\*" -Destination $M3SyncMood -Recurse -Force
}

# Garantit la presence des 5 dossiers et de leur INFO.txt
$FolderInfos = @{
    "clockPacks" = "Drop subfolders (dial.png, hour.png, minute.png, second.png opt., dot.png opt.) OR flat clockCalmNN.png / hourCalmNN.png / minuCalmNN.png / secCalmNN.png / dotCalmNN.png files here.`n"
    "photos"     = "Drop Home Screen gallery images here (*.png, *.jpg, *.jpeg).`n"
    "videos"     = "Drop Calm Screen looping videos here (*.mp4) + optional matching thumbnail (*.png, same name).`n"
    "icons"      = "Drop custom button icons here (transparent PNG, 48x48 or 64x64): btn_map.png, btn_digital.png, btn_analog.png, btn_photo.png.`n"
    "lang"       = "Drop community translation JSON files here (e.g. es.json, it.json, pl.json).`n"
}
foreach ($sub in $FolderInfos.Keys) {
    $subPath = Join-Path $M3SyncMood $sub
    if (-not (Test-Path $subPath)) { New-Item -ItemType Directory -Path $subPath -Force | Out-Null }
    $infoFile = Join-Path $subPath "INFO.txt"
    if (-not (Test-Path $infoFile)) { Write-UnixText $infoFile $FolderInfos[$sub] }
}

foreach ($j in Get-ChildItem "$Base\Mod3\files\langs\*.json") { Copy-AsUnixText $j.FullName "$M3SyncMood\lang\$($j.Name)" }
Copy-DocsAndImages $M3Root $M3
Compress-Archive -Path "$M3Root\*" -DestinationPath "$OutDir\SyncChron_Resources.zip" -Force

# Nettoyage automatique du dossier temporaire staging
if (Test-Path $Stage) { Remove-Item $Stage -Recurse -Force }

Write-Host "Termine ! 3 archives pretes dans : $OutDir (staging supprime)" -ForegroundColor Green