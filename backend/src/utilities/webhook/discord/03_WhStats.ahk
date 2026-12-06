; Level + money from a screen grab, via the Windows built-in OCR (no dependencies).
; The OCR reads the italic money font's digits fine but not its separators, so we read digits only and re-add the commas.
; Last good level/money, as written by Use-LfCache (line 1 level, line 2 money).
WhStatsCached() {
	global DataDir
	FileRead, c, *P65001 %DataDir%\stats.cache
	StringSplit, p, c, `n, `r
	return {type: "stats", level: (p1 = "" ? "?" : p1), money: (p2 = "" ? "?" : p2)}
}

; Every minute (macro running or not): read Level/Money from the screen into stats.cache (the Profiles tab shows it).
StatsTick:
StatsFirst:
WhStatsRefresh()
return

WhStatsRefresh() {
	global DataDir
	sf := A_Temp . "\lazyfish_stats_" . A_TickCount . ".ps1"
	ps := WhStatsPs() . "`n$ErrorActionPreference='SilentlyContinue'`n"
	ps .= "$N='" . StrReplace(sf, ".ps1", ".png") . "'; $K='" . DataDir . "\stats.cache'; $L='?'; $M='?'`n"
	; one reader at a time: if the HUD can't be read yet (hidden during the minigame) it keeps looking and takes the value as soon as it shows, for up to 15 minutes
	ps .= "$mx=New-Object Threading.Mutex($false,'LazyFishStatsRead'); if(-not $mx.WaitOne(0)){Remove-Item '" . sf . "' -Force; exit}`n"
	ps .= "$end=(Get-Date).AddMinutes(15)`n"
	ps .= "while((Get-Date) -lt $end){`n"
	ps .= "$b=Grab " . A_ScreenWidth . " " . A_ScreenHeight . "; $b.Save($N,[System.Drawing.Imaging.ImageFormat]::Png); $b.Dispose()`n"
	ps .= "$st=Get-LfStats $N`n"
	ps .= "if($st.Level -ne '?'){$L=$st.Level}; if($st.Money -ne '?'){$M=$st.Money}`n"
	ps .= "if($L -ne '?' -or $M -ne '?'){[void](Use-LfCache $L $M $K)}`n"
	ps .= "if($L -ne '?' -and $M -ne '?'){break}`n"
	ps .= "Start-Sleep 3`n"
	ps .= "}`n"
	ps .= "Remove-Item $N,'" . sf . "' -Force -ErrorAction SilentlyContinue`n"
	ps .= "$mx.ReleaseMutex()`n"
	FileDelete, %sf%
	FileAppend, % ps, %sf%, UTF-8-RAW
	if (FileExist(sf))
		Run, powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%sf%", , Hide
}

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
		  Add-Type -AssemblyName System.Windows.Forms
		  $sb = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $w = $sb.Width; $h = $sb.Height
		  $b = New-Object System.Drawing.Bitmap $w, $h
		  $g = [System.Drawing.Graphics]::FromImage($b)
		  $g.CopyFromScreen(0, 0, 0, 0, $b.Size)
		  $g.Dispose()
		  $b
		}
		# Every installed OCR engine (the user's profile language first, then any other installed language pack); all of them read the HUD.
		$script:Engines = @()
		$pe = [Windows.Media.Ocr.OcrEngine]::TryCreateFromUserProfileLanguages()
		if ($pe) { $script:Engines += $pe }
		foreach ($lg in [Windows.Media.Ocr.OcrEngine]::AvailableRecognizerLanguages) {
		  if ($pe -and $pe.RecognizerLanguage.LanguageTag -eq $lg.LanguageTag) { continue }
		  $ne = [Windows.Media.Ocr.OcrEngine]::TryCreateFromLanguage($lg)
		  if ($ne) { $script:Engines += $ne }
		}
		function Read-Ocr([string]$p, $e = $null) {
		  $p = [IO.Path]::GetFullPath($p)
		  $f = Await ([Windows.Storage.StorageFile]::GetFileFromPathAsync($p)) ([Windows.Storage.StorageFile])
		  $s = Await ($f.OpenAsync([Windows.Storage.FileAccessMode]::Read)) ([Windows.Storage.Streams.IRandomAccessStream])
		  $d = Await ([Windows.Graphics.Imaging.BitmapDecoder]::CreateAsync($s)) ([Windows.Graphics.Imaging.BitmapDecoder])
		  $b = Await ($d.GetSoftwareBitmapAsync()) ([Windows.Graphics.Imaging.SoftwareBitmap])
		  $s.Dispose()
		  if (-not $e) { $e = $script:Engines[0] }
		  Await ($e.RecognizeAsync($b)) ([Windows.Media.Ocr.OcrResult])
		}
		# The German OCR engine returns NOTHING for a line like "1,026,425,588 C$" (it takes the commas for decimal commas). A period is fine,
		# so we cut every text line off below its baseline: that removes the comma tails and turns commas into dots.
		Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @"
		using System; using System.Drawing; using System.Drawing.Imaging;
		public static class LfClean {
		  public static void CutDescenders(Bitmap b) {
		    int w = b.Width, h = b.Height;
		    BitmapData d = b.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb);
		    int st = d.Stride; byte[] px = new byte[st * h];
		    System.Runtime.InteropServices.Marshal.Copy(d.Scan0, px, 0, px.Length);
		    int[] cnt = new int[h];
		    for (int y = 0; y < h; y++) { int c = 0; for (int x = 0; x < w; x++) if (px[y * st + x * 4] < 128) c++; cnt[y] = c; }
		    int min = Math.Max(2, w / 50), y0 = 0;
		    while (y0 < h) {
		      if (cnt[y0] < min) { y0++; continue; }
		      int y1 = y0; while (y1 < h && cnt[y1] >= min) y1++;
		      int mx = 0; for (int y = y0; y < y1; y++) if (cnt[y] > mx) mx = cnt[y];
		      int bl = y1 - 1; while (bl > y0 && cnt[bl] < mx * 0.35) bl--;
		      for (int y = bl + 2; y < y1; y++) for (int x = 0; x < w; x++) { int i = y * st + x * 4; px[i] = 255; px[i + 1] = 255; px[i + 2] = 255; }
		      y0 = y1;
		    }
		    System.Runtime.InteropServices.Marshal.Copy(px, 0, d.Scan0, px.Length);
		    b.UnlockBits(d);
		  }
		}
"@
		# Colour tints over the HUD break OCR, so we also read greyscale-thresholded copies (light text -> black on white). $f = (gain, threshold) or $null for the raw image.
		$script:Flts = @($null, @(-6, 0.55), @(-6, 0.75), @(-6, 0.35))
		function New-Attr($f) {
		  $ia = New-Object System.Drawing.Imaging.ImageAttributes
		  if ($f) {
		    $cm = New-Object System.Drawing.Imaging.ColorMatrix
		    foreach ($j in 0, 1, 2) { $cm[0, $j] = [single]($f[0] * 0.3); $cm[1, $j] = [single]($f[0] * 0.59); $cm[2, $j] = [single]($f[0] * 0.11); $cm[4, $j] = [single](0.5 - $f[0] * $f[1]) }
		    $cm[3, 3] = [single]1; $cm[4, 4] = [single]1
		    $ia.SetColorMatrix($cm)
		  }
		  $ia
		}
		function Save-Filtered([string]$src, [string]$dst, $f) {
		  $img = [System.Drawing.Image]::FromFile($src)
		  try {
		    $bmp = New-Object System.Drawing.Bitmap $img.Width, $img.Height
		    $g = [System.Drawing.Graphics]::FromImage($bmp); $ia = New-Attr $f
		    $g.DrawImage($img, (New-Object System.Drawing.Rectangle 0, 0, $img.Width, $img.Height), 0, 0, $img.Width, $img.Height, [System.Drawing.GraphicsUnit]::Pixel, $ia)
		    $g.Dispose(); $bmp.Save($dst, [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
		  } finally { $img.Dispose() }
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
		    # the italic digits are misread now and then, so every filter/scale votes and the most common reading wins
		    $votes = @{}
		    foreach ($f in $script:Flts) { foreach ($k in 1, 1.35, 0.75, 1.8) {
		      $sc = [Math]::Min(8, 100 / $H * $k)
		      $w2 = [int]($cw * $sc); $h2 = [int]($ch * $sc)
		      $bmp = New-Object System.Drawing.Bitmap ($w2 + 40), ($h2 + 40)
		      $g = [System.Drawing.Graphics]::FromImage($bmp); $ia = New-Attr $f
		      $g.Clear($(if ($f) { [System.Drawing.Color]::White } else { [System.Drawing.Color]::Black }))
		      $g.InterpolationMode = 'HighQualityBicubic'
		      $g.DrawImage($img, (New-Object System.Drawing.Rectangle 20, 20, $w2, $h2), $cx, $cy, $cw, $ch, [System.Drawing.GraphicsUnit]::Pixel, $ia)
		      $tmp = "$png.m.png"
		      $g.Dispose(); if ($f) { [LfClean]::CutDescenders($bmp) }
		      $bmp.Save($tmp, [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
		      foreach ($e in $script:Engines) {
		        $t = (Read-Ocr $tmp $e).Text
		        if ($t -match '(\d(?:[\d,.\s]*\d)?)\s*[cC]') {
		          $d = $Matches[1] -replace '\D', ''
		          if ($d.Length -ge 1 -and $d.Length -le 18) { $votes[$d] = 1 + [int]$votes[$d] }
		        }
		      }
		      Remove-Item $tmp -Force
		    } }
		    if ($votes.Count -gt 0) {
		      # misreads usually add or drop a digit, so the most common digit count is chosen first, then the most common value of that length
		      $lens = @{}
		      foreach ($e in $votes.GetEnumerator()) { $lens[$e.Key.Length] = $e.Value + [int]$lens[$e.Key.Length] }
		      $bl = ($lens.GetEnumerator() | Sort-Object @{ Expression = { $_.Value }; Descending = $true }, @{ Expression = { $_.Key }; Descending = $true } | Select-Object -First 1).Key
		      $best = $votes.GetEnumerator() | Where-Object { $_.Key.Length -eq $bl } | Sort-Object @{ Expression = { $_.Value }; Descending = $true } | Select-Object -First 1
		      return ([int64]$best.Key).ToString('N0', [Globalization.CultureInfo]::InvariantCulture) + ' C$'
		    }
		    return $null
		  } finally { $img.Dispose() }
		}
		function Get-LfStats([string]$png) {
		  $lvl = '?'; $money = '?'
		  foreach ($f in $script:Flts) {
		    try {
		      $src = $png
		      if ($f) { $src = "$png.v.png"; Save-Filtered $png $src $f }
		      $cands = @()
		      foreach ($e in $script:Engines) {
		        $o = Read-Ocr $src $e
		        foreach ($ln in $o.Lines) {
		          $w = @($ln.Words)
		          for ($i = 0; $i -lt $w.Count - 1; $i++) {
		            if ($w[$i].Text -eq 'Max' -and $w[$i + 1].Text -eq 'Level') { $cands += [pscustomobject]@{ V = 'Max'; Ws = @($w[$i], $w[$i + 1]) } }
		            elseif ($w[$i].Text -eq 'Level' -and $w[$i + 1].Text -match '^\d+$') { $cands += [pscustomobject]@{ V = $w[$i + 1].Text; Ws = @($w[$i], $w[$i + 1]) } }
		          }
		        }
		        if ($cands.Count -gt 0 -or $o.Text -match 'Max\s*Level') { break }
		      }
		      if ($f) { Remove-Item $src -Force }
		      if ($lvl -eq '?') {
		        if ($cands.Count -gt 0) { $lvl = $cands[0].V }
		        elseif ($o.Text -match 'Max\s*Level') { $lvl = 'Max' }
		      }
		      foreach ($c in $cands) {
		        $m = Find-Money $png $c.Ws
		        if ($m) { $lvl = $c.V; $money = $m; break }
		      }
		    } catch { }
		    if ($money -ne '?') { break }
		  }
		  @{ Level = $lvl; Money = $money }
		}
		# Remember the last good Level/Money in $f; a failed read falls back to it (marked) instead of showing '?'.
		function Use-LfCache([string]$L, [string]$M, [string]$f) {
		  $cl = '?'; $cm = '?'
		  if (Test-Path $f) { $a = @(Get-Content $f -Encoding UTF8); if ($a.Count -ge 2) { $cl = $a[0]; $cm = $a[1] } }
		  $nl = $(if ($L -ne '?') { $L } else { $cl }); $nm = $(if ($M -ne '?') { $M } else { $cm })
		  try { Set-Content $f @($nl, $nm) -Encoding UTF8 } catch { }
		  @{ Level = $(if ($L -ne '?') { $L } elseif ($cl -ne '?') { "$cl (cached)" } else { '?' }); Money = $(if ($M -ne '?') { $M } elseif ($cm -ne '?') { "$cm (cached)" } else { '?' }) }
		}
	)
	return ps
}
