Add-Type -AssemblyName System.Drawing

# BUILD Icones

$Base  = $PSScriptRoot
$AssetsDir = Join-Path $Base "assets"
$OutDir = Join-Path $Base "Mod3\SyncMood\icons"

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

function New-Canvas() {
    $bmp = New-Object System.Drawing.Bitmap(64, 64, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.Clear([System.Drawing.Color]::Transparent)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    return @($bmp, $g)
}

# 1. btn_map.png
$bmp, $g = New-Canvas
$mapPath = New-RoundedRectPath 8 16 48 40 8
$g.FillPath((New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 46, 204, 113))), $mapPath)
$g.DrawLine((New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 52, 152, 219), 6)), 10, 48, 54, 24)
$g.DrawPath((New-Object System.Drawing.Pen([System.Drawing.Color]::White, 2.5)), $mapPath)
$pinTri = @(
    [System.Drawing.PointF]::new(22, 22),
    [System.Drawing.PointF]::new(42, 22),
    [System.Drawing.PointF]::new(32, 43)
)
$pinBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 255, 71, 87))
$g.FillPolygon($pinBrush, $pinTri)
$g.FillEllipse($pinBrush, 20, 6, 24, 24)
$g.DrawEllipse((New-Object System.Drawing.Pen([System.Drawing.Color]::White, 2)), 20, 6, 24, 24)
$g.FillEllipse((New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)), 27, 13, 10, 10)
$bmp.Save((Join-Path $OutDir "btn_map.png"), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()

# 2. btn_digital.png
$bmp, $g = New-Canvas
$digPath = New-RoundedRectPath 4 12 56 40 9
$g.FillPath((New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 14, 34, 62))), $digPath)
$g.DrawPath((New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 46, 155, 255), 3)), $digPath)
$fDig = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Bold)
$sfDig = New-Object System.Drawing.StringFormat
$sfDig.Alignment = [System.Drawing.StringAlignment]::Center
$sfDig.LineAlignment = [System.Drawing.StringAlignment]::Center
$g.DrawString("12:00", $fDig, (New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)), [System.Drawing.RectangleF]::new(4, 12, 56, 40), $sfDig)
$sfDig.Dispose()
$fDig.Dispose()
$bmp.Save((Join-Path $OutDir "btn_digital.png"), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()

# 3. btn_analog.png
$bmp, $g = New-Canvas
$g.FillEllipse((New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 15, 36, 62))), 6, 6, 52, 52)
$g.DrawEllipse((New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 210, 222, 238), 3.2)), 6, 6, 52, 52)
$pTick = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 46, 155, 255), 2.5)
$g.DrawLine($pTick, 32, 10, 32, 15)
$g.DrawLine($pTick, 32, 49, 32, 54)
$g.DrawLine($pTick, 10, 32, 15, 32)
$g.DrawLine($pTick, 49, 32, 54, 32)
$pHand = New-Object System.Drawing.Pen([System.Drawing.Color]::White, 3.5)
$pHand.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
$pHand.EndCap   = [System.Drawing.Drawing2D.LineCap]::Round
$g.DrawLine($pHand, 32, 32, 21, 23)
$g.DrawLine($pHand, 32, 32, 44, 19)
$pSec = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 255, 59, 48), 2)
$g.DrawLine($pSec, 32, 38, 32, 13)
$g.FillEllipse((New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 255, 59, 48))), 28, 28, 8, 8)
$bmp.Save((Join-Path $OutDir "btn_analog.png"), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()

# 4. btn_photo.png
$bmp, $g = New-Canvas
$phPath = New-RoundedRectPath 6 11 52 42 8
$g.FillPath((New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 28, 92, 148))), $phPath)
$g.FillEllipse((New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 255, 214, 10))), 14, 17, 11, 11)
$m1 = @([System.Drawing.Point]::new(8, 51), [System.Drawing.Point]::new(24, 29), [System.Drawing.Point]::new(40, 51))
$m2 = @([System.Drawing.Point]::new(24, 51), [System.Drawing.Point]::new(42, 24), [System.Drawing.Point]::new(56, 51))
$g.FillPolygon((New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 46, 204, 113))), $m1)
$g.FillPolygon((New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 22, 160, 133))), $m2)
$g.DrawPath((New-Object System.Drawing.Pen([System.Drawing.Color]::White, 2.8)), $phPath)
$bmp.Save((Join-Path $OutDir "btn_photo.png"), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()

Write-Host "4 icones creees dans : $OutDir" -ForegroundColor Green

# 5. syncmood_icon.png (Nuit) & syncmood_icon_day.png (Jour) dans assets\
if (-not (Test-Path $AssetsDir)) { New-Item -ItemType Directory -Path $AssetsDir -Force | Out-Null }

function Draw-SyncMoodSettingsIcon([string]$OutPath, [System.Drawing.Color]$StrokeColor) {
    $bmp = New-Object System.Drawing.Bitmap(84, 84, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.Clear([System.Drawing.Color]::Transparent)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias

    $pen = New-Object System.Drawing.Pen($StrokeColor, 3.2)
    $pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $pen.EndCap   = [System.Drawing.Drawing2D.LineCap]::Round
    $brush = New-Object System.Drawing.SolidBrush($StrokeColor)

    # Cercle principal (horloge)
    $g.DrawEllipse($pen, 12, 12, 54, 54)

    # 4 petits index cardinaux
    $g.DrawLine($pen, 39, 17, 39, 22)
    $g.DrawLine($pen, 17, 39, 22, 39)
    $g.DrawLine($pen, 56, 39, 61, 39)
    $g.DrawLine($pen, 39, 56, 39, 61)

    # Aiguilles minimalistes (10h10)
    $g.DrawLine($pen, 39, 39, 28, 30)
    $g.DrawLine($pen, 39, 39, 51, 27)
    $g.FillEllipse($brush, 36, 36, 6, 6)

    # Petit badge Play (video / CalmScreen) en bas a droite
    $clearBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Transparent)
    $g.CompositingMode = [System.Drawing.Drawing2D.CompositingMode]::SourceCopy
    $g.FillEllipse($clearBrush, 49, 49, 26, 26)
    $g.CompositingMode = [System.Drawing.Drawing2D.CompositingMode]::SourceOver

    $g.DrawEllipse($pen, 51, 51, 22, 22)
    $tri = @(
        [System.Drawing.PointF]::new(59, 57),
        [System.Drawing.PointF]::new(59, 67),
        [System.Drawing.PointF]::new(68, 62)
    )
    $g.FillPolygon($brush, $tri)

    $bmp.Save($OutPath, [System.Drawing.Imaging.ImageFormat]::Png)
    $clearBrush.Dispose(); $brush.Dispose(); $pen.Dispose()
    $g.Dispose(); $bmp.Dispose()
}

Draw-SyncMoodSettingsIcon (Join-Path $AssetsDir "syncmood_icon.png")     ([System.Drawing.Color]::White)
Draw-SyncMoodSettingsIcon (Join-Path $AssetsDir "syncmood_icon_day.png") ([System.Drawing.Color]::FromArgb(255, 43, 62, 80))
Write-Host "Icones Custom Settings creees dans : $AssetsDir" -ForegroundColor Green
