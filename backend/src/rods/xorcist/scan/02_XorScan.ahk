
; Xorcist bar + fish. Bar: template (tools/gen-xorcist.py) found via its long white top border. Fish: the white Y sprite, found as the
; densest cluster of bright pixels in the band above the bar (measured: ~60 px at the fish vs ~11 anywhere else), ~10x cheaper than matching it.
; The UI is fixed-pixel but follows the camera, so several bar scales are tried and the winner is remembered.
; shortcut: scales are a fixed list; a camera distance outside 0.7x-1.5x needs the list extended.
XorReset() {
	global XorBx, XorBy, XorAbsY, XorFullBarT, XorFullFishT, XorTick, XorFound, XorFishX, XorFishT, XorLastFishX, XorBarT, XorChkT, XorClickT, XorBusy, XorIconX, XorIconT
	XorBx := "", XorBy := "", XorAbsY := "", XorFullBarT := 0, XorFullFishT := 0, XorTick := "", XorFound := false, XorFishX := -1, XorFishT := 0, XorLastFishX := -1, XorBarT := 0, XorChkT := 0, XorClickT := 0, XorBusy := false, XorIconX := "", XorIconT := 0
}

; Never throws: a bad frame must not take the macro down. Lost detection just reports "not found".
XorScan() {
	global XorFound, XorFishX, XorTick
	; BarPresent, FishLineVisible and GetFishPos all call this each loop: reuse the result until 12 ms after the last scan ended
	if (XorTick != "" and A_TickCount - XorTick < 12)
		return XorFound
	try
		r := XorScanCore()
	catch
		{
		XorFound := false
		XorFishX := -1
		r := false
		}
	XorTick := A_TickCount
	return r
}

XorScanCore() {
	global WindowWidth, WindowHeight, XorTpl, XorBarPts, XorBarCPts, XorW, XorH, XorOx, XorOy, XorBarL, XorBarW, XorFishX, XorFound
	global XorBx, XorBy, XorAbsY, XorFullBarT, XorS, XorFishT, XorLastFishX, XorBarT, TrackLeft, TrackRight, XorInited, XorIconX, XorIconT, XorIconTpl
	if (!XorInited)
		{
		; timers must be numbers: an empty value makes "A_TickCount - x >= n" a string compare
		XorReset()
		XorInited := true
		}
	t := A_TickCount
	XorFound := false
	XorFishX := -1
	if (!IsObject(XorTpl))
		{
		XorTpl := XorTemplates()
		XorBarPts := XorParse(XorTpl.bar)
		XorBarCPts := XorParse(XorTpl.barC)
		}
	s := XorS ? XorS : 1.0
	; no bar yet: the full-screen search is ~0.4 s, so while idle (no bar seen for 4 s) try only once per 1.2 s, without even capturing
	if (XorBx = "" and A_TickCount - XorFullBarT < ((t - XorBarT > 4000) ? 1200 : 250))
		return false
	; once the bar is known only a thin band around it is captured (6x cheaper); otherwise the whole lower area
	if (XorBx != "" and t - XorBarT < 600)
		{
		oy := XorAbsY - Round(120 * s)
		hh := Round(210 * s)
		}
	else
		{
		oy := Round(WindowHeight * 0.20)
		hh := Round(WindowHeight * 0.80)
		}
	if (!XorGrab(oy, hh))
		{
		XorLogT("grab", "grab failed (window " . WindowWidth . "x" . WindowHeight . ")", 2000)
		return false
		}
	if (XorBx != "")
		XorBy := XorAbsY - XorOy
	sc := 0
	if (XorBx != "")
		{
		; the bar moves sideways only: exact last spot, then the same rows across the whole width
		sc := XorScore(XorBarPts, XorBx, XorBy, s, 0.85)
		if (sc)
			bx := XorBx, by := XorBy
		else
			{
			sc := XorFindBar(bx, by, s2, XorBy - 3, XorBy + 3, s)
			if (!sc)
				sc := XorFindBar(bx, by, s2, XorBy - 16, XorBy + 16, s)
			}
		}
	; full search is ~0.4 s, so wait 250 ms after the last one ended instead of running it back to back
	if (!sc and A_TickCount - XorFullBarT >= 250)
		{
		; mid-minigame the scale is known: do not burn time trying every camera scale
		sc := XorFindBar(bx, by, s2, 2, "", (XorS and t - XorBarT < 4000) ? XorS : 0)
		XorFullBarT := A_TickCount
		if (sc)
			s := s2, XorS := s2
		}
	if (!sc and XorBx != "" and t - XorBarT < 500)
		{
		; tilt/flicker frame: keep the last bar position for 500 ms instead of aborting the minigame
		sc := 1
		bx := XorBx, by := XorBy
		}
	else if (sc)
		XorBarT := t
	if (!sc)
		{
		if (XorBx != "")
			XorLog("bar lost")
		XorLogT("nobar", "no bar (scan " . XorW . "x" . XorH . ", scale " . s . ")", 3000)
		XorDump()
		XorBx := ""
		return false
		}
	if (XorBx = "")
		XorLog("bar found at " . (XorOx + bx) . "," . (XorOy + by) . " scale " . s . " score " . Round(sc, 2))
	XorBx := bx, XorBy := by, XorAbsY := XorOy + by
	XorBarL := XorOx + bx
	XorBarW := Round(XorTpl.barW * s)
	XorFound := true
	; Where the track is: the UI's mouse icon sits at a fixed offset from the bar's resting (leftmost) spot, so it pins the track.
	; Everything outside [rest, rest + ~900px] (scenery, other bright things) is ignored when looking for the fish.
	if ((XorIconX != "" and t - XorIconT > 700) or (XorIconX = "" and t - XorIconT > 2000))
		{
		ic := XorFindIcon(bx, by, s, ix)
		XorIconT := t
		if (ic)
			{
			if (XorIconX = "")
				XorLog("track anchored: icon score " . Round(ic, 2) . " rest=" . (XorOx + ix - Round(XorIconTpl.dx * s)))
			XorIconX := ix
			}
		else if (XorIconX != "" and t - XorBarT > 3000)
			XorIconX := ""
		}
	if (XorIconX != "")
		{
		rest := XorIconX - Round(XorIconTpl.dx * s)
		fx0 := rest - 40 * s, fx1 := rest + 920 * s
		TrackLeft := XorOx + rest
		TrackRight := TrackLeft + 900 * s
		}
	else
		{
		; icon not seen: stay near the bar (fish cannot be far outside its reach) and let the chase logic run unclamped
		fx0 := bx - 60 * s, fx1 := bx + 560 * s
		TrackLeft := 0
		TrackRight := WindowWidth
		}
	fx := XorFindFish(bx, by, s, fx0, fx1)
	if (fx >= 0)
		{
		if (XorFishT = 0 or t - XorFishT > 400)
			XorLog("fish found x=" . Round(fx))
		XorLastFishX := fx
		XorFishT := t
		XorFishX := fx
		}
	else if (XorFishT and t - XorFishT < 250)
		; brief occlusion (glow, effects over the fish): keep the last known spot for 250 ms
		XorFishX := XorLastFishX
	return true
}

; Icon anchor: template-match the UI's mouse icon; ix = its origin x in band coords. Returns the score (0 = not found).
XorFindIcon(bx, by, s, ByRef ix) {
	global XorIconX, XorIconTpl, XorIconPts
	if (!IsObject(XorIconTpl))
		{
		XorIconTpl := XorIconTemplate()
		XorIconPts := XorParse(XorIconTpl.pts)
		}
	cy := by + Round(XorIconTpl.dy * s)
	sc := 0
	if (XorIconX != "")
		sc := XorBest("", XorIconPts, XorIconX, cy, 12 * s, 4 * s, 1, 1, s, 0.80, ix, iy)
	if (!sc)
		; the bar's resting spot lies 0-870px left of where the bar is now, so the icon is within that span (+ its own offset)
		sc := XorBest("", XorIconPts, bx + Round(XorIconTpl.dx * s) - 440 * s, cy, 445 * s, 4 * s, 2, 2, s, 0.80, ix, iy)
	return sc
}

; Fish x (window coords) or -1. The sprite's bright Y arms sit 58-88 px above the bar top; the densest 32px cluster of bright
; pixels there is the fish, and its spike lies ~7 px left of that cluster's centre (measured on live frames).
XorFindFish(bx, by, s, x0, x1) {
	global XorBits, XorW, XorH, XorOx
	x0 := Round(x0), x1 := Round(x1)
	if (x0 < 2)
		x0 := 2
	if (x1 > XorW - 3)
		x1 := XorW - 3
	y0 := Round(by - 88 * s), y1 := Round(by - 58 * s)
	if (y0 < 2 or x1 - x0 < 64)
		return -1
	bins := []
	Loop, % (x1 - x0) // 8 + 2
		bins.Push(0)
	y := y0
	while (y <= y1)
		{
		x := x0
		rowOff := y * XorW * 4
		while (x < x1)
			{
			px := NumGet(XorBits + 0, rowOff + x * 4, "UInt")
			b := px & 0xFF, g := (px >> 8) & 0xFF, r := (px >> 16) & 0xFF
			mn := r < g ? (r < b ? r : b) : (g < b ? g : b)
			mx := r > g ? (r > b ? r : b) : (g > b ? g : b)
			if (mn >= 200 and mx - mn < 40)
				bins[(x - x0) // 8 + 1] += 1
			x += 2
			}
		y += 2
		}
	best := 0, bi := 0
	Loop, % bins.Length() - 3
		{
		c := bins[A_Index] + bins[A_Index + 1] + bins[A_Index + 2] + bins[A_Index + 3]
		if (c > best)
			best := c, bi := A_Index
		}
	if (best < 30)
		return -1
	return XorOx + x0 + (bi - 1) * 8 + 16 - 7 * s
}

; Row scan for the bar's long white top border (scale independent), then pixel-exact template check per scale.
; yA..yB limit the rows (default: whole capture); onlyS pins a single scale (tracking).
XorFindBar(ByRef bx, ByRef by, ByRef sOut, yA := 2, yB := "", onlyS := 0) {
	global XorBits, XorW, XorH, XorTpl, XorBarPts, XorS
	if (yB = "" or yB > XorH - 40)
		yB := XorH - 40
	if (yA < 2)
		yA := 2
	minRun := Floor(XorTpl.barW * 0.7 * 0.75 / 6)
	maxRun := XorW // 6 + 2
	; hard time budget: a busy scene (waterfall, chat text) must never stall the macro
	deadline := A_TickCount + 350
	runs := []
	y := yA
	while (y <= yB and runs.Length() < 30000 and A_TickCount < deadline)
		{
		rowOff := y * XorW * 4
		run := 0, xs := 0, xe := 0, gap := 0, x := 2
		while (x < XorW - 2)
			{
			px := NumGet(XorBits + 0, rowOff + x * 4, "UInt")
			b := px & 0xFF, g := (px >> 8) & 0xFF, r := (px >> 16) & 0xFF
			mx := r > g ? (r > b ? r : b) : (g > b ? g : b)
			mn := r < g ? (r < b ? r : b) : (g < b ? g : b)
			if (mn >= 165 and mx - mn < 60)
				{
				if (!run)
					xs := x
				run++
				xe := x
				gap := 0
				}
			else if (run)
				{
				gap++
				if (gap > 3)
					{
					if (run >= minRun and run <= maxRun)
						runs.Push(y, xs, xe)
					run := 0
					}
				}
			x += 6
			}
		if (run >= minRun and run <= maxRun)
			runs.Push(y, xs, xe)
		y++
		}
	if (onlyS)
		scales := [onlyS]
	else
		scales := XorS ? [XorS, 1.0, 0.9, 1.1, 0.8, 1.2, 0.7, 1.35, 1.5] : [1.0, 0.9, 1.1, 0.8, 1.2, 0.7, 1.35, 1.5]
	for k, sc in scales
		{
		wpx := XorTpl.barW * sc
		hpx := Ceil(XorTpl.barH * sc)
		best := 0
		i := 1
		while (i <= runs.Length() and A_TickCount < deadline + 150)
			{
			y := runs[i]
			rl := runs[i + 2] - runs[i + 1] + 6
			; the border line is at least as long as the bar and may continue into the track's top edge, so the bar sits at
			; the run's left or right end: check only those two spots instead of every x along the line
			if (y + hpx < XorH - 3 and rl >= wpx * 0.85)
				{
				; cheap look at the would-be left edge (white line, dark inside) before the expensive template check
				if (XorEdgeOk(runs[i + 1], y, sc))
					XorCheckRun(XorBarPts, runs[i + 1] - 10, runs[i + 1] + 10 + Floor(wpx * 0.8), y, wpx, sc, 0.85, best, bx, by)
				if (rl > wpx * 1.15 and XorEdgeOk(runs[i + 2] - Ceil(wpx), y, sc))
					XorCheckRun(XorBarPts, runs[i + 2] - Ceil(wpx) - 10, runs[i + 2] - Ceil(wpx) + 10 + Floor(wpx * 0.8), y, wpx, sc, 0.85, best, bx, by)
				}
			i += 3
			}
		if (best)
			{
			sOut := sc
			return best
			}
		}
	return 0
}

; Is there a bar left edge near x (top border row y)? A bright vertical line on the left and dark fill just inside it.
XorEdgeOk(x, y, s) {
	global XorBits, XorW, XorTpl
	hh := Round(XorTpl.barH * s)
	row := y + hh // 2
	found := false
	xx := x - 8
	while (xx <= x + 3)
		{
		px := NumGet(XorBits + 0, (row * XorW + xx) * 4, "UInt")
		b := px & 0xFF, g := (px >> 8) & 0xFF, r := (px >> 16) & 0xFF
		mn := r < g ? (r < b ? r : b) : (g < b ? g : b)
		if (mn >= 165)
			{
			found := true
			break
			}
		xx++
		}
	if (!found)
		return false
	; inside the bar, 40px in: dark (the bar fill is near black)
	px := NumGet(XorBits + 0, ((y + hh // 3) * XorW + x + Round(40 * s)) * 4, "UInt")
	b := px & 0xFF, g := (px >> 8) & 0xFF, r := (px >> 16) & 0xFF
	mx := r > g ? (r > b ? r : b) : (g > b ? g : b)
	return mx < 120
}

; screenshot of the band (window y oy..oy+h, x 10%-90%) the Xorcist UI lives in; origin XorOx/XorOy
XorGrab(oy, h) {
	global WindowLeft, WindowTop, WindowWidth, WindowHeight
	global XorBits, XorW, XorH, XorOx, XorOy, XorDC, XorBM, XorOld, XorNoGrab
	if (XorNoGrab) ; test hook: buffer, XorW/XorH/XorOx/XorOy preloaded
		return true
	w := Round(WindowWidth * 0.80)
	if (oy < 0)
		oy := 0
	if (oy + h > WindowHeight)
		h := WindowHeight - oy
	if (w < 200 or h < 100)
		return false
	if (XorW != w or XorH != h or !XorDC)
		{
		if (XorDC)
			{
			DllCall("SelectObject", "Ptr", XorDC, "Ptr", XorOld)
			DllCall("DeleteObject", "Ptr", XorBM)
			DllCall("DeleteDC", "Ptr", XorDC)
			}
		hSD := DllCall("GetDC", "Ptr", 0, "Ptr")
		XorDC := DllCall("CreateCompatibleDC", "Ptr", hSD, "Ptr")
		VarSetCapacity(bi, 40, 0)
		NumPut(40, bi, 0, "UInt"), NumPut(w, bi, 4, "Int"), NumPut(-h, bi, 8, "Int")
		NumPut(1, bi, 12, "UShort"), NumPut(32, bi, 14, "UShort")
		XorBM := DllCall("CreateDIBSection", "Ptr", XorDC, "Ptr", &bi, "UInt", 0, "Ptr*", XorBits, "Ptr", 0, "UInt", 0, "Ptr")
		if (!XorBM or !XorBits)
			{
			DllCall("DeleteDC", "Ptr", XorDC)
			XorDC := 0
			DllCall("ReleaseDC", "Ptr", 0, "Ptr", hSD)
			return false
			}
		XorOld := DllCall("SelectObject", "Ptr", XorDC, "Ptr", XorBM, "Ptr")
		DllCall("ReleaseDC", "Ptr", 0, "Ptr", hSD)
		XorW := w, XorH := h
		}
	XorOx := Round(WindowWidth * 0.10)
	XorOy := oy
	hSD := DllCall("GetDC", "Ptr", 0, "Ptr")
	DllCall("BitBlt", "Ptr", XorDC, "Int", 0, "Int", 0, "Int", w, "Int", h, "Ptr", hSD, "Int", WindowLeft + XorOx, "Int", WindowTop + XorOy, "UInt", 0x00CC0020)
	DllCall("ReleaseDC", "Ptr", 0, "Ptr", hSD)
	return true
}

XorParse(str) {
	pts := []
	nw := 0, nd := 0
	Loop, Parse, str, |
		{
		p := StrSplit(A_LoopField, ",")
		pts.Push(p[1] + 0, p[2] + 0, p[3] + 0)
		if (p[3] + 0)
			nw++
		else
			nd++
		}
	pts.w := nw, pts.d := nd
	return pts
}

XorCheckRun(ByRef pts, xs, xe, y, wpx, s, minFrac, ByRef best, ByRef bx, ByRef by) {
	global XorW
	x := xs - 8
	if (x < 2)
		x := 2
	last := xe - Floor(wpx * 0.8)
	if (last > XorW - Ceil(wpx) - 3)
		last := XorW - Ceil(wpx) - 3
	while (x <= last)
		{
		sc := XorScore(pts, x, y, s, minFrac)
		if (sc > best)
			best := sc, bx := x, by := y
		x++
		}
}

XorBest(ByRef coarse, ByRef pts, cx, cy, rx, ry, stx, sty, s, minFrac, ByRef bx, ByRef by) {
	global XorW, XorH
	maxX := 0, maxY := 0
	for k, v in pts
		{
		if (Mod(k, 3) = 1 and v > maxX)
			maxX := v
		else if (Mod(k, 3) = 2 and v > maxY)
			maxY := v
		}
	maxX := Ceil(maxX * s), maxY := Ceil(maxY * s)
	x0 := cx - rx, x1 := cx + rx, y0 := cy - ry, y1 := cy + ry
	if (rx >= XorW)
		x0 := 2, x1 := XorW
	if (ry >= XorH)
		y0 := 0, y1 := XorH
	if (x0 < 2)
		x0 := 2
	if (y0 < 2)
		y0 := 2
	if (x1 > XorW - maxX - 3)
		x1 := XorW - maxX - 3
	if (y1 > XorH - maxY - 3)
		y1 := XorH - maxY - 3
	best := 0
	hits := 0
	y := y0
	while (y <= y1)
		{
		x := x0
		while (x <= x1)
			{
			if (IsObject(coarse))
				{
				if (XorScore(coarse, x, y, s, 0.95))
					{
					hits++
					if (hits > 60)
						return best
					yy := y - 2
					while (yy <= y + 2)
						{
						xx := x - 2
						while (xx <= x + 2)
							{
							if (xx >= 0 and yy >= 0)
								{
								sc := XorScore(pts, xx, yy, s, minFrac)
								if (sc > best)
									best := sc, bx := xx, by := yy
								}
							xx++
							}
						yy++
						}
					if (best >= 0.97)
						return best
					}
				}
			else
				{
				sc := XorScore(pts, x, y, s, minFrac)
				if (sc > best)
					best := sc, bx := x, by := y
				}
			x += stx
			}
		y += sty
		}
	return best
}

XorScore(ByRef pts, ox, oy, s, minFrac) {
	global XorBits, XorW
	nw := pts.w, nd := pts.d
	maxW := Floor(nw * (1 - minFrac)), maxD := Floor(nd * (1 - minFrac))
	mw := 0, md := 0
	i := 1
	n3 := pts.Length()
	while (i <= n3)
		{
		; quick reject: a real match gets most of its first dozen points right
		if ((i = 19 or i = 37) and mw + md > 3)
			return 0
		px := NumGet(XorBits + 0, ((oy + Round(pts[i + 1] * s)) * XorW + ox + Round(pts[i] * s)) * 4, "UInt")
		b := px & 0xFF, g := (px >> 8) & 0xFF, r := (px >> 16) & 0xFF
		mx := r > g ? (r > b ? r : b) : (g > b ? g : b)
		mn := r < g ? (r < b ? r : b) : (g < b ? g : b)
		if (pts[i + 2])
			{
			if (pts[i + 2] = 3)
				ok := (mx >= 90) ; any lit pixel (the mouse icon changes colour with the ability state)
			else
				{
				ok := (mn >= 165 and mx - mn < 60)
				if (!ok and pts[i + 2] = 2)
					ok := XorBrightNear((oy + Round(pts[i + 1] * s)), ox + Round(pts[i] * s))
				}
			if (!ok)
				{
				mw++
				if (mw > maxW)
					return 0
				}
			}
		else if (mx >= 75)
			{
			md++
			if (md > maxD)
				return 0
			}
		i += 3
		}
	; both classes must hold: the lower rate is the score
	sw := nw ? 1 - mw / nw : 1
	sd := nd ? 1 - md / nd : 1
	return sw < sd ? sw : sd
}

XorBrightNear(y, x) {
	global XorBits, XorW
	yy := y - 1
	while (yy <= y + 1)
		{
		xx := x - 1
		while (xx <= x + 1)
			{
			px := NumGet(XorBits + 0, (yy * XorW + xx) * 4, "UInt")
			b := px & 0xFF, g := (px >> 8) & 0xFF, r := (px >> 16) & 0xFF
			mx := r > g ? (r > b ? r : b) : (g > b ? g : b)
			mn := r < g ? (r < b ? r : b) : (g < b ? g : b)
			if (mn >= 165 and mx - mn < 60)
				return true
			xx++
			}
		yy++
		}
	return false
}
