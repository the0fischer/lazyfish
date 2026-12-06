
HudRender() {
	global pHudGfx, pHudBmp, hHudDC, hHudGui, HudSurfW, HudSurfH, HudGpOk, HudBuilt
	global HudAimX, HudFishCur, HudBarCur, HudNoteX, HudNote2X, HudZoneShown, HudFish2Cur, HudBar2Cur, HudBar2W, TrackLeft, TrackRight
	global FishBarLeft, FishBarRight, MaxLeftBar, MaxRightBar, RunWidth, WhiteBarSize
	global SpecialRod, HudAimNote, NoteAllX, NoteAllY, NoteAllN, NoteOriginX, NoteOriginY, NoteH, HudPad, FishBarTooltipHeight
	bx := -1
	bw := -1
	if (!HudBuilt or !HudGpOk or !pHudGfx)
		return
	W := HudSurfW
	H := HudSurfH

	DllCall("gdiplus\GdipSetCompositingMode", "Ptr", pHudGfx, "Int", 1)
	DllCall("gdiplus\GdipGraphicsClear", "Ptr", pHudGfx, "UInt", 0x00000000)
	DllCall("gdiplus\GdipSetCompositingMode", "Ptr", pHudGfx, "Int", 0)

	trY := 22 + HudPad
	trH := 16
	trR := trH / 2

	HudRoundRect(0, trY, W, trH, trR, 0xCC101010)
	HudRoundOutline(0.5, trY + 0.5, W - 1, trH - 1, trR, 0xFF333333, 1)

	if (HudBarCur >= 0)
		HudBarDraw(HudBarCur, HudBarW(), W, trY, trH)
	if (HudBar2Cur >= 0 and HudBar2W > 0)
		HudBarDraw(HudBar2Cur, HudBar2W, W, trY, trH)

	if (HudNote2X >= 0)
		{
		nx := Min(Max(Round(HudNote2X - TrackLeft), 0), W)
		HudRoundRect(nx - 1, trY + 2, 2, trH - 4, 1, 0x99888888)
		}
	if (HudNoteX >= 0)
		{
		nx := Min(Max(Round(HudNoteX - TrackLeft), 0), W)
		HudRoundRect(nx - 1, trY + 2, 2, trH - 4, 1, 0xFFBBBBBB)
		}

	; Pinions Aria: every tracked note drops toward the track; the one being chased is highlighted
	hit := -1
	if (SpecialRod = "Pinions Aria" and NoteAllN > 0)
		{
		if (HudAimNote and HudAimX >= 0)
			{
			best := 70
			Loop, %NoteAllN%
				{
				d := Abs(NoteOriginX + NoteAllX[A_Index] - HudAimX)
				if (d < best)
					{
					best := d
					hit := A_Index
					}
				}
			}
		Loop, %NoteAllN%
			{
			nx := Min(Max(Round(NoteOriginX + NoteAllX[A_Index] - TrackLeft), 0), W)
			; the window is taller than the track by HudPad, so ny is where the note really is on screen
			ny := Min(Max(NoteOriginY + NoteAllY[A_Index] + 6 - (Round(FishBarTooltipHeight) - 24 - HudPad), 4), trY - 2)
			if (A_Index = hit)
				{
				HudRoundRect(nx - 1.5, ny, 3, trY - ny, 1, 0xAAFFCF31)
				HudDot(nx, ny, 6, 0xFFFFCF31)
				}
			else
				{
				HudRoundRect(nx - 0.5, ny, 1, trY - ny, 0.5, 0x66C8D2E6)
				HudDot(nx, ny, 4, 0xCCC8D2E6)
				}
			}
		}
	if (HudAimX >= 0 and HudAimNote)
		{
		ax := Min(Max(HudAimX - TrackLeft, 0), W)
		HudRoundOutline(ax - 8, trY + (trH / 2) - 8, 16, 16, 8, 0xFFFFCF31, 2)
		HudDot(ax, trY + (trH / 2), 4, 0xFFFFCF31)
		}
	else if (HudAimX >= 0)
		HudFishDraw(Min(Max(HudAimX - TrackLeft, 0), W), trY - 2, 0.034, 0xFFFFCF31)
	if (HudBarCur >= 0)
		{
		bw := HudBarW()
		bc := Min(Max(HudBarCur - TrackLeft, 0), W)
		HudArrowUp(bc, trY + trH + 3, 14, 0xFFECECEC)
		if (HudAimX >= 0)
			{
			err := (HudAimX - HudBarCur) / bw
			n := (Abs(err) > 0.9) ? 3 : ((Abs(err) > 0.4) ? 2 : ((Abs(err) > 0.12) ? 1 : 0))
			dir := (err > 0) ? 1 : -1
			Loop, %n%
				HudArrowDraw(bc + dir * ((bw / 2) + 7 + (A_Index - 1) * 8), trY + (trH / 2), dir, 12, 0xFFFFCF31)
			}
		}
	if (HudFishCur >= 0)
		HudX(Min(Max(HudFishCur - TrackLeft, 0), W), trY + (trH / 2), 4, 0xFFECECEC)
	if (HudFish2Cur >= 0)
		HudX(Min(Max(HudFish2Cur - TrackLeft, 0), W), trY + (trH / 2), 4, 0xFFECECEC)

	DllCall("gdiplus\GdipFlush", "Ptr", pHudGfx, "Int", 0)
	VarSetCapacity(hsz, 8, 0)
	NumPut(W, hsz, 0, "Int")
	NumPut(H, hsz, 4, "Int")
	VarSetCapacity(hpt, 8, 0)
	VarSetCapacity(hbf, 4, 0)
	NumPut(0, hbf, 0, "UChar")
	NumPut(0, hbf, 1, "UChar")
	NumPut(255, hbf, 2, "UChar")
	NumPut(1, hbf, 3, "UChar")
	DllCall("UpdateLayeredWindow", "Ptr", hHudGui, "Ptr", 0, "Ptr", 0, "Ptr", &hsz
		, "Ptr", hHudDC, "Ptr", &hpt, "UInt", 0, "Ptr", &hbf, "UInt", 2)
}

HudBarDraw(cx, bw, W, trY, trH) {
	global TrackLeft
	if (bw > W)
		bw := W
	bx := Round(cx - TrackLeft - (bw / 2))
	bx := Min(Max(bx, 0), W - bw)
	HudRoundRect(bx, trY, bw, trH, trH / 2, 0x40ECECEC)
	HudRoundOutline(bx + 0.75, trY + 0.75, bw - 1.5, trH - 1.5, trH / 2, 0xFF888888, 1.5)
}

; svg arrow (points right in its own space; 502.5 x 863.8). h = size across the arrow
HudArrowDraw(x, y, dir, h, argb) {
	global pHudGfx
	s := h / 863.83
	HudShapeDraw(pHudGfx, "arrow", x - dir * 251.25 * s, y - 431.9 * s, dir * s, 0, 0, s, argb)
}

; same arrow rotated to point up, tip at (cx, tipY)
HudArrowUp(cx, tipY, h, argb) {
	global pHudGfx
	s := h / 863.83
	HudShapeDraw(pHudGfx, "arrow", cx - 431.9 * s, tipY + 502.5 * s, 0, s, -s, 0, argb)
}

HudFishStr() {
	return "
(Join,
M,180.5,141.5
B,219.7,108.5,272.6,80,336,80
B,399.4,80,452.3,108.5,491.5,141.5
B,530.6,174.5,558.4,213.9,572.5,241.3
B,577.2,250.5,577.2,261.4,572.5,270.6
B,558.4,298,530.6,337.4,491.5,370.4
B,452.3,403.5,399.4,432,336,432
B,272.6,432,219.7,403.5,180.5,370.5
B,164.3,356.8,150,342,137.8,327.4
L,48.1,379.6
B,35.6,386.9,19.7,384.9,9.4,374.7
B,-0.9,364.5,-3,348.7,4.2,336.1
L,50,256
L,4.2,175.9
B,-3,163.3,-0.8,147.5,9.5,137.3
B,19.8,127.1,35.6,125.1,48.2,132.4
L,137.9,184.7
B,150.1,170.1,164.4,155.3,180.6,141.6
Z
E,416,256,32
)"
}

; filled circle centred on (cx, cy)
HudDot(cx, cy, r, argb) {
	global pHudGfx
	DllCall("gdiplus\GdipCreateSolidFill", "UInt", argb, "Ptr*", br)
	DllCall("gdiplus\GdipFillEllipse", "Ptr", pHudGfx, "Ptr", br, "Float", cx - r, "Float", cy - r, "Float", r * 2, "Float", r * 2)
	DllCall("gdiplus\GdipDeleteBrush", "Ptr", br)
}

; X with rounded ends (round pen caps); r = half size
HudX(cx, cy, r, argb) {
	global pHudGfx
	DllCall("gdiplus\GdipCreatePen1", "UInt", argb, "Float", 3, "Int", 2, "Ptr*", pen)
	DllCall("gdiplus\GdipSetPenStartCap", "Ptr", pen, "Int", 2)
	DllCall("gdiplus\GdipSetPenEndCap", "Ptr", pen, "Int", 2)
	DllCall("gdiplus\GdipDrawLine", "Ptr", pHudGfx, "Ptr", pen, "Float", cx - r, "Float", cy - r, "Float", cx + r, "Float", cy + r)
	DllCall("gdiplus\GdipDrawLine", "Ptr", pHudGfx, "Ptr", pen, "Float", cx - r, "Float", cy + r, "Float", cx + r, "Float", cy - r)
	DllCall("gdiplus\GdipDeletePen", "Ptr", pen)
}

HudArrowStr() {
	return "
(Join,
M,24.98,24.98
B,0,49.98,0,90.49,24.98,115.48
L,341.78,432.28
L,24.98,749.08
B,0.73,774.19,1.08,814.11,25.76,838.8
B,50.45,863.48,90.37,863.83,115.48,839.58
L,477.53,477.53
B,502.51,452.54,502.51,412.02,477.53,387.03
L,115.48,24.98
B,90.49,0,49.98,0,24.98,24.98
Z
)"
}

HudShapePts(name) {
	global HudFishPts, HudArrowPts
	if (name = "fish")
		{
		if (!IsObject(HudFishPts))
			HudFishPts := StrSplit(HudFishStr(), ",")
		return HudFishPts
		}
	if (!IsObject(HudArrowPts))
		HudArrowPts := StrSplit(HudArrowStr(), ",")
	return HudArrowPts
}

; fish nose points down at (cx, tipY); s = px per svg unit
HudFishDraw(cx, tipY, s, argb) {
	global pHudGfx
	HudShapeDraw(pHudGfx, "fish", cx - 256 * s, tipY - 576 * s, 0, s, s, 0, argb)
}

; draws shape points mapped by X = ox + a*px + b*py, Y = oy + c*px + d*py
HudShapeDraw(g, name, ox, oy, a, b, c, d, argb) {
	pts := HudShapePts(name)
	DllCall("gdiplus\GdipCreatePath", "Int", 0, "Ptr*", pth)
	i := 1
	n := pts.MaxIndex()
	while (i <= n)
		{
		t := pts[i]
		if (t = "M")
			{
			DllCall("gdiplus\GdipStartPathFigure", "Ptr", pth)
			px := ox + a * pts[i+1] + b * pts[i+2]
			py := oy + c * pts[i+1] + d * pts[i+2]
			i += 3
			}
		else if (t = "L")
			{
			nx := ox + a * pts[i+1] + b * pts[i+2]
			ny := oy + c * pts[i+1] + d * pts[i+2]
			DllCall("gdiplus\GdipAddPathLine", "Ptr", pth, "Float", px, "Float", py, "Float", nx, "Float", ny)
			px := nx, py := ny
			i += 3
			}
		else if (t = "B")
			{
			x1 := ox + a * pts[i+1] + b * pts[i+2], y1 := oy + c * pts[i+1] + d * pts[i+2]
			x2 := ox + a * pts[i+3] + b * pts[i+4], y2 := oy + c * pts[i+3] + d * pts[i+4]
			nx := ox + a * pts[i+5] + b * pts[i+6], ny := oy + c * pts[i+5] + d * pts[i+6]
			DllCall("gdiplus\GdipAddPathBezier", "Ptr", pth, "Float", px, "Float", py, "Float", x1, "Float", y1, "Float", x2, "Float", y2, "Float", nx, "Float", ny)
			px := nx, py := ny
			i += 7
			}
		else if (t = "E")
			{
			ex := ox + a * pts[i+1] + b * pts[i+2]
			ey := oy + c * pts[i+1] + d * pts[i+2]
			er := pts[i+3] * Sqrt(Abs(a * d - b * c))
			DllCall("gdiplus\GdipAddPathEllipse", "Ptr", pth, "Float", ex - er, "Float", ey - er, "Float", er * 2, "Float", er * 2)
			i += 4
			}
		else
			{
			DllCall("gdiplus\GdipClosePathFigure", "Ptr", pth)
			i += 1
			}
		}
	DllCall("gdiplus\GdipCreateSolidFill", "UInt", argb, "Ptr*", br)
	DllCall("gdiplus\GdipFillPath", "Ptr", g, "Ptr", br, "Ptr", pth)
	DllCall("gdiplus\GdipDeleteBrush", "Ptr", br)
	DllCall("gdiplus\GdipDeletePath", "Ptr", pth)
}

HudDestroySurface:
if (pHudGfx)
	{
	DllCall("gdiplus\GdipDeleteGraphics", "Ptr", pHudGfx)
	pHudGfx := 0
	}
if (pHudBmp)
	{
	DllCall("gdiplus\GdipDisposeImage", "Ptr", pHudBmp)
	pHudBmp := 0
	}
if (hHudDC)
	{
	if (hHudOldBM)
		DllCall("SelectObject", "Ptr", hHudDC, "Ptr", hHudOldBM)
	DllCall("DeleteDC", "Ptr", hHudDC)
	hHudDC := 0
	hHudOldBM := 0
	}
if (hHudBM)
	{
	DllCall("DeleteObject", "Ptr", hHudBM)
	hHudBM := 0
	}
pHudBits := 0
return


ShowHud:
if (!HudBuilt)
	gosub, BuildHud
HudNeedW := Round(TrackRight - TrackLeft)
if (HudNeedW < 40)
	HudNeedW := 40
; Pinions Aria: extend the window upward to the top of the note region so each tracked note's drop lane can be drawn
HudPad := 0
if (SpecialRod = "Pinions Aria")
	HudPad := Min(Max(Round(FishBarTooltipHeight) - 24 - NoteOriginY, 0), 800)
HudH := 49 + HudPad
if (HudNeedW != HudSurfW or HudH != HudSurfH or !HudGpOk)
	{
	HudW := HudNeedW
	HudGpOk := HudSurfaceMake(HudW, HudH)
	}
RobloxClientRect(RobloxHwnd, HudRX, HudRY)
HudX := HudRX + Round(TrackLeft)
HudY := HudRY + Round(FishBarTooltipHeight) - 24 - HudPad
Gui, Hud:Show, x%HudX% y%HudY% w%HudW% h%HudH% NoActivate
HudDirty := true
HudLastKey := ""
HudPrevT := 0
HudRenderAvg := 0
HudTickMs := 16
HudTickN := 0
settimer, HudSmooth, 16
return


HideHud:
settimer, HudSmooth, off
if (HudBuilt)
	Gui, Hud:Cancel
return
