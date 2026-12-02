

BuildCastHud:
CastHudIds := []
for idx, spec in [["CkA","fish",0xFFFFCF31], ["CkB","fish",0xFFFFCF31], ["CkC","arrow",0xFFECECEC], ["CkD","arrow",0xFFECECEC], ["CkE","fish",0xFF888888], ["CkF","fish",0xFF888888]]
	{
	nm := spec[1]
	Gui, %nm%:New, -Caption +AlwaysOnTop +ToolWindow +E0x80020 +HwndhMk
	Gui, %nm%:Margin, 0, 0
	Gui, %nm%:Show, NoActivate Hide x0 y0 w22 h20
	CastMarkPaint(hMk, spec[2], Mod(idx, 2) = 0, spec[3])
	CastHudIds.Push(hMk)
	}
CastHudBuilt := true
CH_LastG := -9999
CH_LastT := -9999
CH_LastB := -9999
return

; one-time paint of a 22x20 layered marker; mirror = faces left (right-hand marker)
CastMarkPaint(hwnd, shape, mirror, argb) {
	w := 22
	h := 20
	if (!HudGdipStart())
		return
	hdcS := DllCall("GetDC", "Ptr", 0, "Ptr")
	hdc := DllCall("CreateCompatibleDC", "Ptr", hdcS, "Ptr")
	DllCall("ReleaseDC", "Ptr", 0, "Ptr", hdcS)
	VarSetCapacity(bi, 40, 0)
	NumPut(40, bi, 0, "UInt"), NumPut(w, bi, 4, "Int"), NumPut(-h, bi, 8, "Int")
	NumPut(1, bi, 12, "UShort"), NumPut(32, bi, 14, "UShort")
	hbm := DllCall("CreateDIBSection", "Ptr", hdc, "Ptr", &bi, "UInt", 0, "Ptr*", bits, "Ptr", 0, "UInt", 0, "Ptr")
	old := DllCall("SelectObject", "Ptr", hdc, "Ptr", hbm, "Ptr")
	DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", w, "Int", h, "Int", w * 4, "Int", 0xE200B, "Ptr", bits, "Ptr*", bmp)
	DllCall("gdiplus\GdipGetImageGraphicsContext", "Ptr", bmp, "Ptr*", g)
	DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", g, "Int", 4)
	if (shape = "fish")
		{
		s := 20 / 576
		HudShapeDraw(g, "fish", mirror ? 21 : 1, 10 - 256 * s, mirror ? -s : s, 0, 0, s, argb)
		}
	else
		{
		s := 14 / 863.83
		HudShapeDraw(g, "arrow", mirror ? 15 : 7, 3, mirror ? -s : s, 0, 0, s, argb)
		}
	VarSetCapacity(sz, 8, 0)
	NumPut(w, sz, 0, "Int"), NumPut(h, sz, 4, "Int")
	VarSetCapacity(pt, 8, 0)
	VarSetCapacity(bf, 4, 0)
	NumPut(255, bf, 2, "UChar"), NumPut(1, bf, 3, "UChar")
	DllCall("UpdateLayeredWindow", "Ptr", hwnd, "Ptr", 0, "Ptr", 0, "Ptr", &sz, "Ptr", hdc, "Ptr", &pt, "UInt", 0, "Ptr", &bf, "UInt", 2)
	DllCall("gdiplus\GdipDeleteGraphics", "Ptr", g)
	DllCall("gdiplus\GdipDisposeImage", "Ptr", bmp)
	DllCall("SelectObject", "Ptr", hdc, "Ptr", old)
	DllCall("DeleteObject", "Ptr", hbm)
	DllCall("DeleteDC", "Ptr", hdc)
}

ShowCastHud:
if (!CastHudBuilt)
	gosub, BuildCastHud
CH_LX := WindowLeft + PCGreenL - 28
CH_RX := WindowLeft + PCGreenR + 8
CH_LastG := -9999
CH_LastT := -9999
CH_LastB := -9999
for idx, id in CastHudIds
	DllCall("ShowWindow", "Ptr", id, "Int", 8)
return

HideCastHud:
if (!CastHudBuilt)
	return
for idx, id in CastHudIds
	DllCall("ShowWindow", "Ptr", id, "Int", 0)
return

CastHudMark(gy, wt, wb, gl, gr) {
	global CastHudBuilt, CastHudIds, WindowLeft, WindowTop, CH_LX, CH_RX, CH_LastG, CH_LastT, CH_LastB
	if (!CastHudBuilt)
		return
	lx := WindowLeft + gl - 28
	rx := WindowLeft + gr + 8
	moved := (lx != CH_LX or rx != CH_RX)
	if (moved)
		{
		CH_LX := lx
		CH_RX := rx
		}
	if (gy != CH_LastG or moved)
		{
		CH_LastG := gy
		ay := WindowTop + gy - 10
		DllCall("SetWindowPos", "Ptr", CastHudIds[1], "Ptr", -1, "Int", CH_LX, "Int", ay, "Int", 22, "Int", 20, "UInt", 0x0010)
		DllCall("SetWindowPos", "Ptr", CastHudIds[2], "Ptr", -1, "Int", CH_RX, "Int", ay, "Int", 22, "Int", 20, "UInt", 0x0010)
		}
	if (wt != CH_LastT or moved)
		{
		CH_LastT := wt
		ay := WindowTop + wt - 10
		DllCall("SetWindowPos", "Ptr", CastHudIds[3], "Ptr", -1, "Int", CH_LX, "Int", ay, "Int", 22, "Int", 20, "UInt", 0x0010)
		DllCall("SetWindowPos", "Ptr", CastHudIds[4], "Ptr", -1, "Int", CH_RX, "Int", ay, "Int", 22, "Int", 20, "UInt", 0x0010)
		}
	if (wb != CH_LastB or moved)
		{
		CH_LastB := wb
		ay := WindowTop + wb - 10
		DllCall("SetWindowPos", "Ptr", CastHudIds[5], "Ptr", -1, "Int", CH_LX, "Int", ay, "Int", 22, "Int", 20, "UInt", 0x0010)
		DllCall("SetWindowPos", "Ptr", CastHudIds[6], "Ptr", -1, "Int", CH_RX, "Int", ay, "Int", 22, "Int", 20, "UInt", 0x0010)
		}
}


PerfectCastRelease:

PCGreenRGB := ColMain(PerfectGreenColor)
PCWhiteBGR := ToBGR(ColMain(PerfectWhiteColor))
PCSearchTop := Round(WindowHeight * 0.13)
PCSearchBottom := Round(WindowHeight * 0.90)
PCGreenY := -1
PCGreenL := -1
PCGreenR := -1
PCReachedBottom := false
PCLastFill := -1
PCSpeedSum := 0.0
PCSpeedCount := 0
PCReleased := false
PCLostCount := 0
PCValidFrames := 0
PCFrameDt := 0
PCTipT := 0
PCCycles := 0
PCSawTop := false
PCDir := 0
PCWaitN := PerfectWaitCycles + 0
if (PCWaitN < 0 or PCWaitN > 5)
	PCWaitN := 1

DllCall("QueryPerformanceCounter", "Int64*", PCStart)
PCLastT := PCStart
PCCapT := PCStart
