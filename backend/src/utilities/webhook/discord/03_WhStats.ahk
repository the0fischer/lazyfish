; Level + money from a screen grab, via the Windows built-in OCR (no dependencies).
; The OCR reads the italic money font's digits fine but not its separators, so we read digits only and re-add the commas.
WhStatsPs() {
	static ps := ""
	if (ps != "")
		return ps
	ps =
	( LTrim % `
		Add-Type -AssemblyName System.Runtime.WindowsRuntime
		Add-Type -AssemblyName System.Drawing
		[void][Windows.Media.Ocr.OcrEngine,Windows.Foundation,ContentType=WindowsRuntime]
		[void][Windows.Graphics.Imaging.BitmapDecoder,Windows.Foundation,ContentType=WindowsRuntime]
		[void][Windows.Storage.StorageFile,Windows.Foundation,ContentType=WindowsRuntime]
		$script:AT = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
		function Await($op, $type) { $t = $script:AT.MakeGenericMethod($type).Invoke($null, @($op)); [void]$t.Wait(-1); $t.Result }
		function Grab([int]$w, [int]$h) {
		  $b = New-Object System.Drawing.Bitmap $w, $h
		  $g = [System.Drawing.Graphics]::FromImage($b)
		  $g.CopyFromScreen(0, 0, 0, 0, $b.Size)
		  $g.Dispose()
		  $b
		}
		function Read-Ocr([string]$p) {
		  $p = [IO.Path]::GetFullPath($p)
		  $f = Await ([Windows.Storage.StorageFile]::GetFileFromPathAsync($p)) ([Windows.Storage.StorageFile])
		  $s = Await ($f.OpenAsync([Windows.Storage.FileAccessMode]::Read)) ([Windows.Storage.Streams.IRandomAccessStream])
		  $d = Await ([Windows.Graphics.Imaging.BitmapDecoder]::CreateAsync($s)) ([Windows.Graphics.Imaging.BitmapDecoder])
		  $b = Await ($d.GetSoftwareBitmapAsync()) ([Windows.Graphics.Imaging.SoftwareBitmap])
		  $s.Dispose()
		  $e = [Windows.Media.Ocr.OcrEngine]::TryCreateFromUserProfileLanguages()
		  Await ($e.RecognizeAsync($b)) ([Windows.Media.Ocr.OcrResult])
		}
		function Find-Money([string]$png, $ws) {
		  $x0 = ($ws | ForEach-Object { $_.BoundingRect.X } | Measure-Object -Minimum).Minimum
		  $x1 = ($ws | ForEach-Object { $_.BoundingRect.X + $_.BoundingRect.Width } | Measure-Object -Maximum).Maximum
		  $y0 = ($ws | ForEach-Object { $_.BoundingRect.Y } | Measure-Object -Minimum).Minimum
		  $y1 = ($ws | ForEach-Object { $_.BoundingRect.Y + $_.BoundingRect.Height } | Measure-Object -Maximum).Maximum
		  $H = [Math]::Max(8, $y1 - $y0); $W = $x1 - $x0
		  $img = [System.Drawing.Image]::FromFile($png)
		  try {
		    $cx = [Math]::Max(0, [int]($x0 - $W)); $cr = [Math]::Min($img.Width, [int]($x1 + $W * 0.3))
		    $cy = [Math]::Max(0, [int]($y1 - $H * 0.1)); $cb = [Math]::Min($img.Height, [int]($y1 + $H * 2.3))
		    $cw = $cr - $cx; $ch = $cb - $cy
		    if ($cw -le 10 -or $ch -le 10) { return $null }
		    foreach ($k in 1, 1.35, 0.75, 1.8) {
		      $sc = [Math]::Min(8, 100 / $H * $k)
		      $w2 = [int]($cw * $sc); $h2 = [int]($ch * $sc)
		      $bmp = New-Object System.Drawing.Bitmap ($w2 + 40), ($h2 + 40)
		      $g = [System.Drawing.Graphics]::FromImage($bmp)
		      $g.Clear([System.Drawing.Color]::Black)
		      $g.InterpolationMode = 'HighQualityBicubic'
		      $g.DrawImage($img, (New-Object System.Drawing.Rectangle 20, 20, $w2, $h2), (New-Object System.Drawing.Rectangle $cx, $cy, $cw, $ch), 'Pixel')
		      $tmp = "$png.m.png"
		      $bmp.Save($tmp, [System.Drawing.Imaging.ImageFormat]::Png); $g.Dispose(); $bmp.Dispose()
		      $t = (Read-Ocr $tmp).Text
		      Remove-Item $tmp -Force
		      if ($t -match '(\d(?:[\d,.\s]*\d)?)\s*[cC]') {
		        $d = $Matches[1] -replace '\D', ''
		        if ($d.Length -ge 1 -and $d.Length -le 18) { return ([int64]$d).ToString('N0', [Globalization.CultureInfo]::InvariantCulture) + ' C$' }
		      }
		    }
		    return $null
		  } finally { $img.Dispose() }
		}
		function Get-LfStats([string]$png) {
		  $lvl = '?'; $money = '?'
		  try {
		    $o = Read-Ocr $png
		    $cands = @()
		    foreach ($ln in $o.Lines) {
		      $w = @($ln.Words)
		      for ($i = 0; $i -lt $w.Count - 1; $i++) {
		        if ($w[$i].Text -eq 'Max' -and $w[$i + 1].Text -eq 'Level') { $cands += [pscustomobject]@{ V = 'Max'; Ws = @($w[$i], $w[$i + 1]) } }
		        elseif ($w[$i].Text -eq 'Level' -and $w[$i + 1].Text -match '^\d+$') { $cands += [pscustomobject]@{ V = $w[$i + 1].Text; Ws = @($w[$i], $w[$i + 1]) } }
		      }
		    }
		    if ($cands.Count -gt 0) { $lvl = $cands[0].V }
		    elseif ($o.Text -match 'Max\s*Level') { $lvl = 'Max' }
		    foreach ($c in $cands) {
		      $m = Find-Money $png $c.Ws
		      if ($m) { $lvl = $c.V; $money = $m; break }
		    }
		  } catch { }
		  @{ Level = $lvl; Money = $money }
		}
	)
	return ps
}
