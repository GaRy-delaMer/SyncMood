Add-Type -AssemblyName System.Drawing

# BUILD Images

$Base  = $PSScriptRoot
$OutDir = Join-Path $Base "assets"

if (-not (Test-Path $OutDir)) { New-Item -ItemType Directory -Path $OutDir -Force | Out-Null }

function New-RoundedRectPath([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = $r * 2
    $path.AddArc($x, $y, $d, $d, 180, 90)
    $path.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $path.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
    $path.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $path.CloseFigure()
    return $path
}

function Draw-InstallImage {
    param(
        [string]$OutputPath,
        [string]$Mode
    )

    $W = 800; $H = 480
    $bmp = New-Object System.Drawing.Bitmap($W, $H)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit

    $bgTop    = [System.Drawing.Color]::FromArgb(255, 7, 15, 28)
    $bgBottom = [System.Drawing.Color]::FromArgb(255, 14, 28, 50)
    $cardFill = [System.Drawing.Color]::FromArgb(190, 18, 33, 56)
    $cardEdge = [System.Drawing.Color]::FromArgb(110, 120, 165, 215)
    $msgFill  = [System.Drawing.Color]::FromArgb(220, 10, 20, 36)
    $white    = [System.Drawing.Color]::FromArgb(255, 245, 248, 255)
    $muted    = [System.Drawing.Color]::FromArgb(255, 175, 192, 215)
    $fordBlue = [System.Drawing.Color]::FromArgb(255, 46, 155, 255)

    if ($Mode -eq "completed") {
        $accent    = [System.Drawing.Color]::FromArgb(255, 46, 204, 113)
        $badgeBg   = [System.Drawing.Color]::FromArgb(70, 46, 204, 113)
        $statusTxt = "INSTALLATION COMPLETED"
        $boxTitle  = "SyncMood Suite is ready!"
        $boxBody   = "After reboot, open Settings -> Custom Settings -> SyncMood to customize your clocks, videos, photos and icons."
    } elseif ($Mode -eq "uninstalled") {
        $accent    = [System.Drawing.Color]::FromArgb(255, 243, 156, 18)
        $badgeBg   = [System.Drawing.Color]::FromArgb(70, 243, 156, 18)
        $statusTxt = "MOD UNINSTALLED"
        $boxTitle  = "SyncMood mod removed cleanly"
        $boxBody   = "Original SYNC 3 files have been restored safely. Shared core and personal media remain intact if another SyncMood mod is active."
    } else {
        $accent    = [System.Drawing.Color]::FromArgb(255, 231, 76, 60)
        $badgeBg   = [System.Drawing.Color]::FromArgb(70, 231, 76, 60)
        $statusTxt = "INSTALLATION ABORTED"
        $boxTitle  = "Operation was stopped safely"
        $boxBody   = "Check patch.log and verify that all required mod files are present on your USB drive, then try again."
    }
    $footerTxt = "Remove the USB drive to reboot SYNC 3"

    $bgRect  = New-Object System.Drawing.Rectangle(0, 0, $W, $H)
    $bgBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush($bgRect, $bgTop, $bgBottom, [float]135)
    $g.FillRectangle($bgBrush, $bgRect)
    $bgBrush.Dispose()

    $accentBrush = New-Object System.Drawing.SolidBrush($accent)
    $g.FillRectangle($accentBrush, 0, 0, $W, 5)

    $fTitle  = New-Object System.Drawing.Font("Segoe UI", 22, [System.Drawing.FontStyle]::Bold)
    $fBadge  = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold)
    $fCardT  = New-Object System.Drawing.Font("Segoe UI", 13, [System.Drawing.FontStyle]::Bold)
    $fCardS  = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Regular)
    $fBoxT   = New-Object System.Drawing.Font("Segoe UI", 17, [System.Drawing.FontStyle]::Bold)
    $fBoxB   = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Regular)
    $fFooter = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Bold)

    $bWhite = New-Object System.Drawing.SolidBrush($white)
    $bMuted = New-Object System.Drawing.SolidBrush($muted)
    $bBlue  = New-Object System.Drawing.SolidBrush($fordBlue)
    $bCard  = New-Object System.Drawing.SolidBrush($cardFill)
    $pEdge  = New-Object System.Drawing.Pen($cardEdge, 1.4)
    $pWhite = New-Object System.Drawing.Pen($white, 2.2)
    $pBlue  = New-Object System.Drawing.Pen($fordBlue, 2.2)
    $pAcc   = New-Object System.Drawing.Pen($accent, 2.6)

    $g.DrawString("SYNCMOOD", $fTitle, $bWhite, 40, 22)
    $g.DrawString("SUITE", $fTitle, $bBlue, 222, 22)

    # Badge statut
    $pillPath = New-RoundedRectPath 470 23 290 38 19
    $bPill = New-Object System.Drawing.SolidBrush($badgeBg)
    $pPill = New-Object System.Drawing.Pen($accent, 1.6)
    $g.FillPath($bPill, $pillPath)
    $g.DrawPath($pPill, $pillPath)
    $bPill.Dispose(); $pPill.Dispose(); $pillPath.Dispose()

    if ($Mode -eq "completed") {
        $g.DrawLine($pAcc, 492, 42, 498, 48)
        $g.DrawLine($pAcc, 498, 48, 509, 35)
    } elseif ($Mode -eq "uninstalled") {
        $g.DrawEllipse($pAcc, 490, 32, 20, 20)
        $g.DrawLine($pAcc, 495, 42, 505, 42)
    } else {
        $g.DrawLine($pAcc, 493, 35, 507, 49)
        $g.DrawLine($pAcc, 507, 35, 493, 49)
    }
    $g.DrawString($statusTxt, $fBadge, $bWhite, 520, 32)

    $pDiv = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(70, 255, 255, 255), 1)
    $g.DrawLine($pDiv, 40, 76, 760, 76)
    $pDiv.Dispose()

    $sfCenter = New-Object System.Drawing.StringFormat
    $sfCenter.Alignment = [System.Drawing.StringAlignment]::Center

    # 3 cartes des mods
    $xs = @(40, 288, 536)
    for ($i = 0; $i -lt 3; $i++) {
        $cp = New-RoundedRectPath $xs[$i] 100 224 138 14
        $g.FillPath($bCard, $cp)
        $g.DrawPath($pEdge, $cp)
        $cp.Dispose()
    }

    # Carte 1 : SyncMood Home
    $ix = 152; $iy = 136
    $tp = New-RoundedRectPath ($ix - 30) ($iy - 20) 60 40 6
    $g.DrawPath($pWhite, $tp); $tp.Dispose()
    $g.DrawLine($pWhite, $ix, ($iy - 20), $ix, ($iy + 20))
    $g.DrawLine($pBlue, $ix, $iy, ($ix + 30), $iy)
    $g.DrawEllipse($pBlue, ($ix - 23), ($iy - 9), 16, 16)
    $g.DrawString("SyncMood Home", $fCardT, $bWhite, [System.Drawing.RectangleF]::new(40, 178, 224, 26), $sfCenter)
    $g.DrawString("Clocks & Photo Gallery", $fCardS, $bMuted, [System.Drawing.RectangleF]::new(40, 204, 224, 20), $sfCenter)

    # Carte 2 : SyncMood CalmScreen
    $ix = 400; $iy = 136
    $vp = New-RoundedRectPath ($ix - 30) ($iy - 20) 60 40 6
    $g.DrawPath($pWhite, $vp); $vp.Dispose()
    $tri = @(
        [System.Drawing.Point]::new(($ix - 6), ($iy - 10)),
        [System.Drawing.Point]::new(($ix - 6), ($iy + 10)),
        [System.Drawing.Point]::new(($ix + 11), $iy)
    )
    $g.FillPolygon($bBlue, $tri)
    $g.DrawString("SyncMood CalmScreen", $fCardT, $bWhite, [System.Drawing.RectangleF]::new(288, 178, 224, 26), $sfCenter)
    $g.DrawString("Videos & Moving Clock", $fCardS, $bMuted, [System.Drawing.RectangleF]::new(288, 204, 224, 20), $sfCenter)

    # Carte 3 : SyncChron
    $ix = 648; $iy = 136
    $g.DrawEllipse($pWhite, ($ix - 22), ($iy - 22), 44, 44)
    $g.DrawLine($pBlue, $ix, $iy, $ix, ($iy - 13))
    $g.DrawLine($pWhite, $ix, $iy, ($ix + 11), ($iy + 5))
    $g.FillEllipse($bBlue, ($ix - 3), ($iy - 3), 6, 6)
    $g.DrawString("SyncChron", $fCardT, $bWhite, [System.Drawing.RectangleF]::new(536, 178, 224, 26), $sfCenter)
    $g.DrawString("Packs, Icons & Languages", $fCardS, $bMuted, [System.Drawing.RectangleF]::new(536, 204, 224, 20), $sfCenter)

    # Encadre de resume final
    $msgPath = New-RoundedRectPath 40 264 720 144 14
    $bMsg = New-Object System.Drawing.SolidBrush($msgFill)
    $pMsg = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(160, $accent.R, $accent.G, $accent.B), 1.8)
    $g.FillPath($bMsg, $msgPath)
    $g.DrawPath($pMsg, $msgPath)
    $bMsg.Dispose(); $pMsg.Dispose(); $msgPath.Dispose()

    $g.DrawString($boxTitle, $fBoxT, $accentBrush, [System.Drawing.RectangleF]::new(70, 290, 660, 36), $sfCenter)
    $g.DrawString($boxBody,  $fBoxB, $bMuted,      [System.Drawing.RectangleF]::new(76, 336, 648, 56), $sfCenter)

    $g.DrawString($footerTxt, $fFooter, $bWhite, [System.Drawing.RectangleF]::new(40, 428, 720, 28), $sfCenter)

    $bmp.Save($OutputPath, [System.Drawing.Imaging.ImageFormat]::Png)

    $sfCenter.Dispose()
    $fTitle.Dispose(); $fBadge.Dispose(); $fCardT.Dispose(); $fCardS.Dispose(); $fBoxT.Dispose(); $fBoxB.Dispose(); $fFooter.Dispose()
    $bWhite.Dispose(); $bMuted.Dispose(); $bBlue.Dispose(); $bCard.Dispose(); $accentBrush.Dispose()
    $pEdge.Dispose(); $pWhite.Dispose(); $pBlue.Dispose(); $pAcc.Dispose()
    $g.Dispose(); $bmp.Dispose()

    Write-Host "Image creee : $OutputPath" -ForegroundColor Green
}

Draw-InstallImage -OutputPath (Join-Path $OutDir "installation_completed.png")   -Mode "completed"
Draw-InstallImage -OutputPath (Join-Path $OutDir "installation_aborted.png")     -Mode "aborted"
Draw-InstallImage -OutputPath (Join-Path $OutDir "installation_uninstalled.png") -Mode "uninstalled"