# Builds the Laundry Day 1986 icon and puts an app shortcut on the Desktop.
# Re-run any time (e.g. after moving this folder).
Add-Type -AssemblyName System.Drawing
$dir = Split-Path -Parent $MyInvocation.MyCommand.Path

function New-IconBitmap([int]$S) {
  $bmp = New-Object System.Drawing.Bitmap $S, $S
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'
  $g.Clear([System.Drawing.Color]::Transparent)
  $k = $S / 256.0
  # rounded dark tile
  $r = 52 * $k; $path = New-Object System.Drawing.Drawing2D.GraphicsPath
  $path.AddArc(0, 0, $r, $r, 180, 90); $path.AddArc($S - $r - 1, 0, $r, $r, 270, 90)
  $path.AddArc($S - $r - 1, $S - $r - 1, $r, $r, 0, 90); $path.AddArc(0, $S - $r - 1, $r, $r, 90, 90); $path.CloseFigure()
  $bg = New-Object System.Drawing.Drawing2D.LinearGradientBrush ([System.Drawing.PointF]::new(0,0)), ([System.Drawing.PointF]::new(0,$S)), ([System.Drawing.Color]::FromArgb(255,42,13,74)), ([System.Drawing.Color]::FromArgb(255,18,6,38))
  $g.FillPath($bg, $path); $g.SetClip($path)
  # synthwave sun with stripes
  $cx = 128*$k; $cy = 150*$k; $sr = 82*$k
  $sun = New-Object System.Drawing.Drawing2D.LinearGradientBrush ([System.Drawing.PointF]::new(0,$cy-$sr)), ([System.Drawing.PointF]::new(0,$cy+2)), ([System.Drawing.Color]::FromArgb(255,255,232,90)), ([System.Drawing.Color]::FromArgb(255,255,63,126))
  $g.FillPie($sun, [float]($cx-$sr), [float]($cy-$sr), [float](2*$sr), [float](2*$sr), 180, 180)
  $stripe = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255,42,13,74))
  for ($i=0; $i -lt 5; $i++) { $y = $cy - 52*$k + $i*12*$k; $g.FillRectangle($stripe, [float]0, [float]$y, [float]$S, [float]((2+$i*1.3)*$k)) }
  # neon grid floor
  $floor = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255,18,6,38))
  $g.FillRectangle($floor, [float]0, [float]$cy, [float]$S, [float]($S-$cy))
  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(255,255,63,207)), ([float][Math]::Max(1,2.5*$k))
  for ($i=0; $i -lt 6; $i++) { $y = $cy + [Math]::Pow($i/5.0,2)*($S-$cy); $g.DrawLine($pen, [float]0, [float]$y, [float]$S, [float]$y) }
  for ($i=-5; $i -le 5; $i++) { $g.DrawLine($pen, [float]($cx+$i*14*$k), [float]$cy, [float]($cx+$i*70*$k), [float]$S) }
  # "86"
  if ($S -ge 32) {
    $font = New-Object System.Drawing.Font 'Impact', ([float](64*$k)), ([System.Drawing.FontStyle]::Italic), ([System.Drawing.GraphicsUnit]::Pixel)
    $sf = New-Object System.Drawing.StringFormat; $sf.Alignment = 'Center'
    $g.DrawString('86', $font, (New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(200,0,0,0))), [float]($cx+3*$k), [float](14*$k), $sf)
    $g.DrawString('86', $font, (New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255,122,240,255))), [float]$cx, [float](11*$k), $sf)
  }
  $g.Dispose(); return $bmp
}

# PNG for the page + multi-size ICO (PNG-compressed entries)
$sizes = 256, 64, 48, 32, 16
$pngs = foreach ($s in $sizes) { $b = New-IconBitmap $s; $ms = New-Object IO.MemoryStream; $b.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png); if ($s -eq 256) { $b.Save((Join-Path $dir 'icon.png'), [System.Drawing.Imaging.ImageFormat]::Png) }; $b.Dispose(); ,$ms.ToArray() }
$ico = New-Object IO.MemoryStream; $w = New-Object IO.BinaryWriter $ico
$w.Write([UInt16]0); $w.Write([UInt16]1); $w.Write([UInt16]$sizes.Count)
$offset = 6 + 16 * $sizes.Count
for ($i=0; $i -lt $sizes.Count; $i++) { $s = $sizes[$i]; $d = if ($s -ge 256) {0} else {$s}
  $w.Write([byte]$d); $w.Write([byte]$d); $w.Write([byte]0); $w.Write([byte]0); $w.Write([UInt16]1); $w.Write([UInt16]32)
  $w.Write([UInt32]$pngs[$i].Length); $w.Write([UInt32]$offset); $offset += $pngs[$i].Length }
foreach ($p in $pngs) { $w.Write($p) }
[IO.File]::WriteAllBytes((Join-Path $dir 'icon.ico'), $ico.ToArray())

# Browser to host the app window (Edge, else Chrome)
$browser = @("${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe", "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe", "$env:ProgramFiles\Google\Chrome\Application\chrome.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $browser) { throw 'Need Microsoft Edge or Google Chrome installed.' }
$url = ([Uri](Join-Path $dir 'index.html')).AbsoluteUri

$desktop = [Environment]::GetFolderPath('Desktop')
$sh = New-Object -ComObject WScript.Shell
$lnk = $sh.CreateShortcut((Join-Path $desktop 'Laundry Day 1986.lnk'))
$lnk.TargetPath = $browser
$lnk.Arguments = "--app=`"$url`" --start-maximized"
$lnk.WorkingDirectory = $dir
$lnk.IconLocation = (Join-Path $dir 'icon.ico') + ',0'
$lnk.Description = 'Laundry Day 1986 - a bedroom, one afternoon in 1986'
$lnk.Save()
"Shortcut created on $desktop"
