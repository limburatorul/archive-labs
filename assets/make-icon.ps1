# Draws the Archive Labs icon at every size (no scaling blur) and writes archivelabs.ico + a 512 px preview.
# Copied from Event Labs' make-icon.ps1: same tile, glow and ICO writer; only the mark and its colours differ.
# House style (Backup Labs, File Labs): near-black rounded tile, thin neon line art in a gradient, soft glow.
# Archive Labs' mark: a box with a zip down its lid, things packed away. Mint-to-cyan, the family's cool green.
param([string]$Out = "$PSScriptRoot\archivelabs.ico", [string]$Preview = "$PSScriptRoot\archivelabs-512.png")
Add-Type -AssemblyName System.Drawing
$ErrorActionPreference = 'Stop'

function RoundedRect([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = $r * 2
    $p.AddArc($x, $y, $d, $d, 180, 90); $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90); $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $p.CloseFigure(); $p
}

# The neon stroke runs mint at the top to cyan at the bottom, like the family's gradients.
function StrokeBrush([float]$top, [float]$bottom) {
    New-Object System.Drawing.Drawing2D.LinearGradientBrush (New-Object System.Drawing.PointF 0, $top), (New-Object System.Drawing.PointF 0, $bottom), ([System.Drawing.Color]::FromArgb(255, 0x7C, 0xFF, 0xC4)), ([System.Drawing.Color]::FromArgb(255, 0x1F, 0xA8, 0xFF))
}

# Gear outline: $teeth rounded teeth between $r1 (root) and $r2 (tip).
function GearPath([float]$cx, [float]$cy, [float]$r1, [float]$r2, [int]$teeth) {
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $step = 360.0 / $teeth
    $half = $step * 0.5
    $tooth = $half * 0.52      # angular half-width of a tooth tip
    $pts = New-Object System.Collections.Generic.List[System.Drawing.PointF]
    for ($i = 0; $i -lt $teeth; $i++) {
        $a = $i * $step
        foreach ($pair in @(@(($a - $half + $tooth * 0.5), $r1), @(($a - $tooth), $r2), @(($a + $tooth), $r2), @(($a + $half - $tooth * 0.5), $r1))) {
            $rad = $pair[0] * [Math]::PI / 180
            $pts.Add((New-Object System.Drawing.PointF ([float]($cx + [Math]::Sin($rad) * $pair[1])), ([float]($cy - [Math]::Cos($rad) * $pair[1]))))
        }
    }
    $p.AddClosedCurve($pts.ToArray(), 0.12)   # a little tension rounds the corners like the family's line art
    $p
}

# Soft halo: the mark shrunk to a few pixels and blown back up, layered — a cheap Gaussian.
function Glow($mark, [int]$s, [System.Drawing.Graphics]$g) {
    foreach ($pass in @(@(14, 105), @(7, 75), @(4, 48))) {
        $small = [int][Math]::Max(2, $s / $pass[0])
        $down = New-Object System.Drawing.Bitmap $small, $small, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $dg = [System.Drawing.Graphics]::FromImage($down)
        $dg.InterpolationMode = 'HighQualityBilinear'; $dg.PixelOffsetMode = 'HighQuality'
        $dg.DrawImage($mark, 0, 0, $small, $small)
        $dg.Dispose()
        $attr = New-Object System.Drawing.Imaging.ImageAttributes
        $cm = New-Object System.Drawing.Imaging.ColorMatrix
        $cm.Matrix33 = [float]($pass[1] / 255.0)
        $attr.SetColorMatrix($cm)
        $g.InterpolationMode = 'HighQualityBilinear'
        $g.DrawImage($down, (New-Object System.Drawing.Rectangle 0, 0, $s, $s), 0, 0, $small, $small, 'Pixel', $attr)
        $down.Dispose()
    }
}

function Draw([int]$s) {
    $bmp = New-Object System.Drawing.Bitmap $s, $s, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'; $g.PixelOffsetMode = 'HighQuality'; $g.CompositingQuality = 'HighQuality'
    $tiny = $false             # every size gets the same mark (the tray used to show a bare clock at 16-24 px)
    $m = [float]($s * 0.045)
    $w = $s - 2 * $m
    $c = [float]($s / 2)

    # --- tile: near-black, a touch lighter at the top like the siblings
    $tile = RoundedRect $m $m $w $w ([float]($w * 0.225))
    $bg = New-Object System.Drawing.Drawing2D.LinearGradientBrush (New-Object System.Drawing.PointF 0, ($m - 1)), (New-Object System.Drawing.PointF 0, ($m + $w + 1)), ([System.Drawing.Color]::FromArgb(255, 0x1D, 0x1D, 0x2A)), ([System.Drawing.Color]::FromArgb(255, 0x0B, 0x0B, 0x13))
    $g.FillPath($bg, $tile)

    # --- the mark, drawn on its own layer so it can be blurred into a halo first
    $R = [float]($w * $(if ($tiny) { 0.34 } else { 0.263 }))   # the siblings leave this much air around the mark
    $stroke = [float][Math]::Max(1.6, $w * $(if ($tiny) { 0.1 } else { 0.062 }))
    $brush = StrokeBrush ($c - $R * 1.75) ($c + $R * 1.75)   # past the outermost pixels: GDI+ tiles a gradient beyond its ends
    $pen = New-Object System.Drawing.Pen $brush, $stroke
    $pen.LineJoin = 'Round'; $pen.StartCap = 'Round'; $pen.EndCap = 'Round'

    $mark = New-Object System.Drawing.Bitmap $s, $s, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $mg = [System.Drawing.Graphics]::FromImage($mark)
    $mg.SmoothingMode = 'AntiAlias'; $mg.PixelOffsetMode = 'HighQuality'

    # the box: a body, a lid across its top, and a zip running down the middle with its pull
    $bw = [float]($R * 1.9); $bh = [float]($R * 1.55)
    $bx = [float]($c - $bw / 2); $by = [float]($c - $bh / 2 + $R * 0.08)
    $mg.DrawPath($pen, (RoundedRect $bx $by $bw $bh ([float]($R * 0.18))))
    $lid = [float]($by + $bh * 0.3)
    $mg.DrawLine($pen, $bx, $lid, [float]($bx + $bw), $lid)
    # teeth in a thinner line, alternating sides like a real zip
    $thin = New-Object System.Drawing.Pen $brush, ([float][Math]::Max(1.2, $stroke * 0.5))
    $thin.StartCap = 'Round'; $thin.EndCap = 'Round'
    $zw = [float]($R * 0.14); $i = 0
    for ($y = [float]($lid + $stroke * 1.3); $y -lt $by + $bh - $stroke * 1.3; $y += [float]($stroke * 0.95)) {
        $side = if ($i++ % 2) { 1 } else { -1 }
        $mg.DrawLine($thin, $c, $y, [float]($c + $side * $zw), $y)
    }
    $pull = [float]($R * 0.2)
    $mg.DrawPath($pen, (RoundedRect ([float]($c - $pull)) ([float]($by - $R * 0.02)) ([float]($pull * 2)) ([float]($R * 0.42)) ([float]($pull * 0.6))))
    $mg.Dispose()

    if (-not $tiny) { Glow $mark $s $g }
    $g.InterpolationMode = 'HighQualityBicubic'
    $g.DrawImage($mark, 0, 0, $s, $s)
    $mark.Dispose()

    $g.Dispose()
    $bmp
}

# ICO: 256 px as PNG, smaller sizes as classic 32-bit DIBs, because System.Drawing.Icon (the tray) can't read PNG frames.
function Dib($bmp) {
    $s = $bmp.Width; $ms = New-Object System.IO.MemoryStream; $w = New-Object System.IO.BinaryWriter $ms
    $w.Write([UInt32]40); $w.Write([Int32]$s); $w.Write([Int32]($s * 2)); $w.Write([UInt16]1); $w.Write([UInt16]32)
    $w.Write([UInt32]0); $w.Write([UInt32]0); $w.Write([Int32]0); $w.Write([Int32]0); $w.Write([UInt32]0); $w.Write([UInt32]0)
    for ($y = $s - 1; $y -ge 0; $y--) { for ($x = 0; $x -lt $s; $x++) { $c = $bmp.GetPixel($x, $y); $w.Write([byte]$c.B); $w.Write([byte]$c.G); $w.Write([byte]$c.R); $w.Write([byte]$c.A) } }
    $maskRow = [int]([Math]::Ceiling($s / 32.0) * 4)
    $w.Write((New-Object byte[] ($maskRow * $s)))  # AND mask unused with 32-bit alpha
    $w.Flush(); , $ms.ToArray()
}
$sizes = 16, 20, 24, 32, 40, 48, 64, 128, 256
$images = foreach ($s in $sizes) {
    $b = Draw $s
    if ($s -ge 256) { $ms = New-Object System.IO.MemoryStream; $b.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png); $bytes = $ms.ToArray() } else { $bytes = [byte[]](Dib $b) }
    $b.Dispose(); , $bytes
}
$fs = [System.IO.File]::Create($Out); $bw = New-Object System.IO.BinaryWriter $fs
$bw.Write([UInt16]0); $bw.Write([UInt16]1); $bw.Write([UInt16]$sizes.Count)
$offset = 6 + 16 * $sizes.Count
for ($i = 0; $i -lt $sizes.Count; $i++) {
    $d = if ($sizes[$i] -ge 256) { 0 } else { $sizes[$i] }
    $bw.Write([byte]$d); $bw.Write([byte]$d); $bw.Write([byte]0); $bw.Write([byte]0)
    $bw.Write([UInt16]1); $bw.Write([UInt16]32); $bw.Write([UInt32]$images[$i].Length); $bw.Write([UInt32]$offset)
    $offset += $images[$i].Length
}
foreach ($p in $images) { $bw.Write($p) }
$bw.Dispose()
$big = Draw 512; $big.Save($Preview, [System.Drawing.Imaging.ImageFormat]::Png); $big.Dispose()
"wrote $Out ($((Get-Item $Out).Length) bytes) and $Preview"
