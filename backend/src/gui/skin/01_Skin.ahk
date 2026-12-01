Sk_Argb(hex, a := 255) {
	x := "0x" . hex
	return (a << 24) | (x + 0)
}

Sk_Fill(g, x, y, w, h, hex, a := 255) {
	DllCall("gdiplus\GdipCreateSolidFill", "UInt", Sk_Argb(hex, a), "Ptr*", br)
	DllCall("gdiplus\GdipFillRectangleI", "Ptr", g, "Ptr", br, "Int", x, "Int", y, "Int", w, "Int", h)
	DllCall("gdiplus\GdipDeleteBrush", "Ptr", br)
}

Sk_VGrad(g, x, y, w, h, hex1, hex2) {
	if (h < 1 or w < 1)
		return
	VarSetCapacity(p1, 8, 0)
	NumPut(x, p1, 0, "Int")
	NumPut(y, p1, 4, "Int")
	VarSetCapacity(p2, 8, 0)
	NumPut(x, p2, 0, "Int")
	NumPut(y + h, p2, 4, "Int")
	DllCall("gdiplus\GdipCreateLineBrushI", "Ptr", &p1, "Ptr", &p2, "UInt", Sk_Argb(hex1), "UInt", Sk_Argb(hex2), "Int", 3, "Ptr*", br)
	DllCall("gdiplus\GdipFillRectangleI", "Ptr", g, "Ptr", br, "Int", x, "Int", y, "Int", w, "Int", h)
	DllCall("gdiplus\GdipDeleteBrush", "Ptr", br)
}

Sk_RoundPath(x, y, w, h, r) {
	DllCall("gdiplus\GdipCreatePath", "Int", 0, "Ptr*", gpath)
	d := r * 2
	DllCall("gdiplus\GdipAddPathArcI", "Ptr", gpath, "Int", x, "Int", y, "Int", d, "Int", d, "Float", 180, "Float", 90)
	DllCall("gdiplus\GdipAddPathArcI", "Ptr", gpath, "Int", x + w - d, "Int", y, "Int", d, "Int", d, "Float", 270, "Float", 90)
	DllCall("gdiplus\GdipAddPathArcI", "Ptr", gpath, "Int", x + w - d, "Int", y + h - d, "Int", d, "Int", d, "Float", 0, "Float", 90)
	DllCall("gdiplus\GdipAddPathArcI", "Ptr", gpath, "Int", x, "Int", y + h - d, "Int", d, "Int", d, "Float", 90, "Float", 90)
	DllCall("gdiplus\GdipClosePathFigure", "Ptr", gpath)
	return gpath
}

Sk_StrokePath(g, gpath, hex, a := 255) {
	DllCall("gdiplus\GdipCreatePen1", "UInt", Sk_Argb(hex, a), "Float", 1, "Int", 2, "Ptr*", pen)
	DllCall("gdiplus\GdipDrawPath", "Ptr", g, "Ptr", pen, "Ptr", gpath)
	DllCall("gdiplus\GdipDeletePen", "Ptr", pen)
}

Sk_FillPathGrad(g, gpath, y, h, cols, pos) {
	VarSetCapacity(p1, 8, 0)
	NumPut(0, p1, 0, "Int")
	NumPut(y, p1, 4, "Int")
	VarSetCapacity(p2, 8, 0)
	NumPut(0, p2, 0, "Int")
	NumPut(y + h, p2, 4, "Int")
	DllCall("gdiplus\GdipCreateLineBrushI", "Ptr", &p1, "Ptr", &p2, "UInt", Sk_Argb(cols[1]), "UInt", Sk_Argb(cols[cols.MaxIndex()]), "Int", 3, "Ptr*", br)
	n := cols.MaxIndex()
	VarSetCapacity(ca, 4 * n, 0)
	VarSetCapacity(pa, 4 * n, 0)
	for i, c in cols
		{
		NumPut(Sk_Argb(c), ca, 4 * (i - 1), "UInt")
		NumPut(pos[i], pa, 4 * (i - 1), "Float")
		}
	DllCall("gdiplus\GdipSetLinePresetBlend", "Ptr", br, "Ptr", &ca, "Ptr", &pa, "Int", n)
	DllCall("gdiplus\GdipFillPath", "Ptr", g, "Ptr", br, "Ptr", gpath)
	DllCall("gdiplus\GdipDeleteBrush", "Ptr", br)
}

Sk_Rect(g, x, y, w, h, hex) {
	Sk_Fill(g, x, y, w, 1, hex)
	Sk_Fill(g, x, y + h - 1, w, 1, hex)
	Sk_Fill(g, x, y, 1, h, hex)
	Sk_Fill(g, x + w - 1, y, 1, h, hex)
}

Sk_FontObjs(size, bold, ByRef fam, ByRef font) {
	DllCall("gdiplus\GdipCreateFontFamilyFromName", "WStr", "Tahoma", "Ptr", 0, "Ptr*", fam)
	DllCall("gdiplus\GdipCreateFont", "Ptr", fam, "Float", size, "Int", bold ? 1 : 0, "Int", 3, "Ptr*", font)
}

Sk_Text(g, txt, x, y, w, h, hex, align := 1, bold := false, size := 8, vcenter := true) {
	Sk_FontObjs(size, bold, fam, font)
	DllCall("gdiplus\GdipCreateStringFormat", "Int", 0x1000, "Int", 0, "Ptr*", fmt)
	DllCall("gdiplus\GdipSetStringFormatAlign", "Ptr", fmt, "Int", align)
	DllCall("gdiplus\GdipSetStringFormatLineAlign", "Ptr", fmt, "Int", vcenter ? 1 : 0)
	DllCall("gdiplus\GdipSetStringFormatHotkeyPrefix", "Ptr", fmt, "Int", 0)
	DllCall("gdiplus\GdipCreateSolidFill", "UInt", Sk_Argb(hex), "Ptr*", br)
	VarSetCapacity(rc, 16, 0)
	NumPut(x, rc, 0, "Float")
	NumPut(y, rc, 4, "Float")
	NumPut(w, rc, 8, "Float")
	NumPut(h, rc, 12, "Float")
	DllCall("gdiplus\GdipDrawString", "Ptr", g, "WStr", txt, "Int", -1, "Ptr", font, "Ptr", &rc, "Ptr", fmt, "Ptr", br)
	DllCall("gdiplus\GdipDeleteBrush", "Ptr", br)
	DllCall("gdiplus\GdipDeleteStringFormat", "Ptr", fmt)
	DllCall("gdiplus\GdipDeleteFont", "Ptr", font)
	DllCall("gdiplus\GdipDeleteFontFamily", "Ptr", fam)
}

Sk_TextW(g, txt, bold := false, size := 8) {
	Sk_FontObjs(size, bold, fam, font)
	DllCall("gdiplus\GdipCreateStringFormat", "Int", 0x1800, "Int", 0, "Ptr*", fmt)
	VarSetCapacity(rl, 16, 0)
	NumPut(1000, rl, 8, "Float")
	NumPut(100, rl, 12, "Float")
	VarSetCapacity(ro, 16, 0)
	DllCall("gdiplus\GdipMeasureString", "Ptr", g, "WStr", txt, "Int", -1, "Ptr", font, "Ptr", &rl, "Ptr", fmt, "Ptr", &ro, "Int*", 0, "Int*", 0)
	w := NumGet(ro, 8, "Float")
	DllCall("gdiplus\GdipDeleteStringFormat", "Ptr", fmt)
	DllCall("gdiplus\GdipDeleteFont", "Ptr", font)
	DllCall("gdiplus\GdipDeleteFontFamily", "Ptr", fam)
	return Round(w)
}

Sk_Orb(g, cx, cy, kind) {
	if (kind = "green")
		c := ["65814E", "98D076", "A4D584", "D6EDB5", "FFFFFF"]
	else if (kind = "grey")
		c := ["7A7A7A", "D8D8D8", "CBCBCB", "E7E7E7", "FFFFFF"]
	else
		c := ["A5504E", "F48B87", "F9615E", "FEAFAD", "FFFFFF"]
	x := cx - 6
	y := cy - 6
	DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", g, "Int", 4)
	VarSetCapacity(p1, 8, 0)
	NumPut(x, p1, 0, "Int")
	NumPut(y, p1, 4, "Int")
	VarSetCapacity(p2, 8, 0)
	NumPut(x, p2, 0, "Int")
	NumPut(y + 12, p2, 4, "Int")
	DllCall("gdiplus\GdipCreateLineBrushI", "Ptr", &p1, "Ptr", &p2, "UInt", Sk_Argb(c[2]), "UInt", Sk_Argb(c[4]), "Int", 3, "Ptr*", br)
	DllCall("gdiplus\GdipFillEllipseI", "Ptr", g, "Ptr", br, "Int", x, "Int", y, "Int", 12, "Int", 12)
	DllCall("gdiplus\GdipDeleteBrush", "Ptr", br)
	DllCall("gdiplus\GdipCreatePen1", "UInt", Sk_Argb(c[1]), "Float", 1, "Int", 2, "Ptr*", pen)
	DllCall("gdiplus\GdipDrawEllipseI", "Ptr", g, "Ptr", pen, "Int", x, "Int", y, "Int", 11, "Int", 11)
	DllCall("gdiplus\GdipDeletePen", "Ptr", pen)
	DllCall("gdiplus\GdipCreateSolidFill", "UInt", Sk_Argb(c[5], 170), "Ptr*", br2)
	DllCall("gdiplus\GdipFillEllipseI", "Ptr", g, "Ptr", br2, "Int", x + 3, "Int", y + 1, "Int", 6, "Int", 4)
	DllCall("gdiplus\GdipDeleteBrush", "Ptr", br2)
	DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", g, "Int", 0)
}

Sk_FishPoly(gp, k, ox, oy, pts) {
	i := 1
	while (i + 7 <= pts.MaxIndex())
		{
		DllCall("gdiplus\GdipAddPathBezier", "Ptr", gp, "Float", ox + (pts[i] - 80) * k, "Float", oy + (pts[i + 1] - 150) * k
			, "Float", ox + (pts[i + 2] - 80) * k, "Float", oy + (pts[i + 3] - 150) * k
			, "Float", ox + (pts[i + 4] - 80) * k, "Float", oy + (pts[i + 5] - 150) * k
			, "Float", ox + (pts[i + 6] - 80) * k, "Float", oy + (pts[i + 7] - 150) * k)
		i += 6
		}
}

Sk_Fish(g, x, y) {
	k := 0.056
	DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", g, "Int", 4)
	DllCall("gdiplus\GdipCreateSolidFill", "UInt", Sk_Argb("0D3B9A"), "Ptr*", br)
	DllCall("gdiplus\GdipCreatePath", "Int", 0, "Ptr*", gp1)
	Sk_FishPoly(gp1, k, x, y, [192, 256, 152, 238, 122, 214, 80, 178, 106, 222, 106, 290, 80, 334, 122, 298, 152, 274, 192, 256])
	DllCall("gdiplus\GdipClosePathFigure", "Ptr", gp1)
	DllCall("gdiplus\GdipFillPath", "Ptr", g, "Ptr", br, "Ptr", gp1)
	DllCall("gdiplus\GdipDeletePath", "Ptr", gp1)
	DllCall("gdiplus\GdipCreatePath", "Int", 0, "Ptr*", gp2)
	Sk_FishPoly(gp2, k, x, y, [436, 256, 396, 158, 262, 150, 172, 256, 262, 362, 396, 354, 436, 256])
	DllCall("gdiplus\GdipClosePathFigure", "Ptr", gp2)
	DllCall("gdiplus\GdipFillPath", "Ptr", g, "Ptr", br, "Ptr", gp2)
	DllCall("gdiplus\GdipDeletePath", "Ptr", gp2)
	DllCall("gdiplus\GdipDeleteBrush", "Ptr", br)
	DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", g, "Int", 0)
}

Sk_ImageB64(b64) {
	n := 0
	DllCall("crypt32\CryptStringToBinaryW", "WStr", b64, "UInt", 0, "UInt", 1, "Ptr", 0, "UInt*", n, "Ptr", 0, "Ptr", 0)
	hMem := DllCall("GlobalAlloc", "UInt", 2, "UPtr", n, "Ptr")
	pMem := DllCall("GlobalLock", "Ptr", hMem, "Ptr")
	DllCall("crypt32\CryptStringToBinaryW", "WStr", b64, "UInt", 0, "UInt", 1, "Ptr", pMem, "UInt*", n, "Ptr", 0, "Ptr", 0)
	DllCall("GlobalUnlock", "Ptr", hMem)
	DllCall("ole32\CreateStreamOnHGlobal", "Ptr", hMem, "Int", 1, "Ptr*", pStream)
	DllCall("gdiplus\GdipCreateBitmapFromStream", "Ptr", pStream, "Ptr*", pBmp)
	return pBmp
}

Skin_Region() {
	global GuiHwnd, OUTW, OUTH
	r1 := DllCall("CreateRoundRectRgn", "Int", 0, "Int", 0, "Int", OUTW + 1, "Int", OUTH + 1, "Int", 9, "Int", 9, "Ptr")
	r2 := DllCall("CreateRectRgn", "Int", 0, "Int", 20, "Int", OUTW, "Int", OUTH, "Ptr")
	DllCall("CombineRgn", "Ptr", r1, "Ptr", r1, "Ptr", r2, "Int", 2)
	DllCall("DeleteObject", "Ptr", r2)
	DllCall("SetWindowRgn", "Ptr", GuiHwnd, "Ptr", r1, "Int", true)
}

Skin_Redraw() {
	global SkinTab, SkinTabX, SkinTabW, NavDefs, OUTW, OUTH, OX, OY, hCanvas, DpiF, SkinDiscord, SkinGithub, SkinVerW
	if (!HudGdipStart())
		return
	bw := Round(OUTW * DpiF)
	bh := Round(OUTH * DpiF)
	DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", bw, "Int", bh, "Int", 0, "Int", 0x26200A, "Ptr", 0, "Ptr*", pBmp)
	DllCall("gdiplus\GdipGetImageGraphicsContext", "Ptr", pBmp, "Ptr*", g)
	DllCall("gdiplus\GdipScaleWorldTransform", "Ptr", g, "Float", DpiF, "Float", DpiF, "Int", 0)
	DllCall("gdiplus\GdipSetTextRenderingHint", "Ptr", g, "Int", 3)
	W := OUTW
	H := OUTH
	Sk_Fill(g, 0, 0, W, H, "E3E3E3")
	Sk_VGrad(g, 1, 2, W - 2, 22, "E1DFE0", "CDCCCD")
	Sk_Fill(g, 2, 1, W - 4, 1, "F7F8F5")
	Sk_Fill(g, 1, 24, 1, H - 27, "BEBEBE")
	Sk_Fill(g, 2, 24, 1, H - 27, "D6D6D6")
	Sk_Fill(g, W - 2, 24, 1, H - 27, "BEBEBE")
	Sk_Fill(g, W - 3, 24, 1, H - 27, "D6D6D6")
	Sk_Fill(g, 2, H - 3, W - 4, 1, "D6D6D6")
	Sk_Fill(g, 1, H - 2, W - 2, 1, "BEBEBE")
	DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", g, "Int", 4)
	gpath := Sk_RoundPath(0, 0, W - 1, H + 40, 4)
	Sk_StrokePath(g, gpath, "828282")
	DllCall("gdiplus\GdipDeletePath", "Ptr", gpath)
	DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", g, "Int", 0)
	Sk_Fish(g, 5, 6)
	Sk_Text(g, "LazyFish BETA", 0, 1, W, 23, "000000", 1, true, 8)
	Sk_Orb(g, 444, 12, "green")
	Sk_Orb(g, 466, 12, "grey")
	Sk_Orb(g, 486, 12, "red")

	Sk_Fill(g, 3, 47, W - 6, 216, "E0E0E0")
	Sk_Fill(g, 1, 43, W - 2, 1, "BDBDBD")
	Sk_Fill(g, 3, 44, W - 6, 2, "FAFAFA")
	Sk_Fill(g, 3, 46, W - 6, 1, "BDBDBD")
	Sk_Fill(g, 3, 259, W - 6, 1, "696969")
	Sk_Fill(g, 3, 262, W - 6, 1, "BEBEBE")

	SkinTabX := []
	SkinTabW := []
	tx := 1
	for i, d in NavDefs
		{
		tw := Sk_TextW(g, d[2]) + 8
		SkinTabX.Push(tx)
		SkinTabW.Push(tw)
		if (i = SkinTab)
			{
			Sk_Fill(g, tx, 24, tw, 22, "FAFAFA")
			Sk_Fill(g, tx, 24, 1, 23, "BDBDBD")
			Sk_Fill(g, tx + tw - 1, 24, 1, 23, "BDBDBD")
			Sk_Fill(g, tx + 2, 24, tw - 4, 1, "BDBDBD")
			Sk_Fill(g, tx, 24, 1, 1, "CDCCCD")
			Sk_Fill(g, tx + tw - 1, 24, 1, 1, "CDCCCD")
			Sk_Fill(g, tx + 1, 25, 1, 1, "BDBDBD")
			Sk_Fill(g, tx + tw - 2, 25, 1, 1, "BDBDBD")
			}
		Sk_Text(g, d[2], tx, 26, tw, 19, "000000", 1)
		tx += tw
		}

	Sk_Rect(g, OX + 92, OY + 240, 73, 15, "999999")
	Sk_Rect(g, OX + 220, OY + 240, 275, 15, "999999")

	if (!SkinDiscord)
		SkinDiscord := Sk_ImageB64(SkinB64("discord"))
	if (!SkinGithub)
		SkinGithub := Sk_ImageB64(SkinB64("github"))
	vx := OX + 494 - SkinVerW
	DllCall("gdiplus\GdipDrawImageRectI", "Ptr", g, "Ptr", SkinDiscord, "Int", vx - 48, "Int", OY + 263, "Int", 21, "Int", 16)
	DllCall("gdiplus\GdipDrawImageRectI", "Ptr", g, "Ptr", SkinGithub, "Int", vx - 23, "Int", OY + 262, "Int", 18, "Int", 18)

	DllCall("gdiplus\GdipCreateHBITMAPFromBitmap", "Ptr", pBmp, "Ptr*", hbm, "UInt", 0xFFE3E3E3)
	DllCall("gdiplus\GdipDeleteGraphics", "Ptr", g)
	DllCall("gdiplus\GdipDisposeImage", "Ptr", pBmp)
	old := DllCall("SendMessage", "Ptr", hCanvas, "UInt", 0x172, "Ptr", 0, "Ptr", hbm, "Ptr")
	if (old)
		DllCall("DeleteObject", "Ptr", old)
}

Skin_SetTab(i) {
	global SkinTab
	if (SkinTab = i)
		return
	SkinTab := i
	Skin_Redraw()
}

Skin_LDown(wParam, lParam, msg, hwnd) {
	global GuiHwnd, DpiF, SkinTabX, SkinTabW, SkinPendingTab, OUTW, OX, OY, SkinVerW
	if (hwnd != GuiHwnd)
		return
	x := (lParam & 0xFFFF) / DpiF
	y := ((lParam >> 16) & 0xFFFF) / DpiF
	if (y >= OY + 262 and y < OY + 280)
		{
		vx := OX + 494 - SkinVerW
		if (x >= vx - 48 and x < vx - 27)
			{
			SetTimer, OpenDiscord, -1
			return 0
			}
		if (x >= vx - 23 and x < vx - 5)
			{
			Run, https://github.com/the0fischer/lazyfish
			return 0
			}
		}
	if (y >= 24 and y < 46)
		{
		for i, tx in SkinTabX
			{
			if (x >= tx and x < tx + SkinTabW[i])
				{
				SkinPendingTab := i
				SetTimer, SkinTabGo, -1
				return 0
				}
			}
		return
		}
	if (y < 24)
		{
		if (Abs(y - 12) <= 6)
			{
			if (Abs(x - 444) <= 6)
				{
				DllCall("ShowWindow", "Ptr", GuiHwnd, "Int", 6)
				return 0
				}
			if (Abs(x - 486) <= 6)
				{
				SetTimer, SkinClose, -1
				return 0
				}
			if (Abs(x - 466) <= 6)
				return 0
			}
		DllCall("ReleaseCapture")
		DllCall("PostMessage", "Ptr", GuiHwnd, "UInt", 0xA1, "Ptr", 2, "Ptr", 0)
		return 0
		}
}

Skin_AttachAll() {
	global GuiHwnd, SkinAttached, SkinCb
	if (!IsObject(SkinAttached))
		SkinAttached := {}
	if (!SkinCb)
		SkinCb := RegisterCallback("Skin_Proc", "F", 6)
	h := DllCall("GetWindow", "Ptr", GuiHwnd, "UInt", 5, "Ptr")
	while (h)
		{
		if (!SkinAttached.HasKey(h))
			{
			VarSetCapacity(cn, 64, 0)
			DllCall("GetClassName", "Ptr", h, "Str", cn, "Int", 32)
			style := DllCall("GetWindowLong", "Ptr", h, "Int", -16, "Int")
			kind := 0
			if (cn = "Button")
				{
				bt := style & 0xF
				if (bt = 0 or bt = 1)
					kind := 1
				else if (bt = 2 or bt = 3 or bt = 5 or bt = 6)
					kind := 2
				}
			else if (cn = "ComboBox" and (style & 3) = 3)
				kind := 3
			if (kind)
				{
				SkinAttached[h] := kind
				DllCall("comctl32\SetWindowSubclass", "Ptr", h, "Ptr", SkinCb, "UPtr", 1, "UPtr", kind)
				}
			}
		h := DllCall("GetWindow", "Ptr", h, "UInt", 2, "Ptr")
		}
}

Skin_Proc(hWnd, uMsg, wParam, lParam, uId, kind) {
	global SkinHot
	if (uMsg = 0x0F)
		{
		VarSetCapacity(ps, A_PtrSize = 8 ? 72 : 64, 0)
		hdc := DllCall("BeginPaint", "Ptr", hWnd, "Ptr", &ps, "Ptr")
		Skin_Paint(hWnd, hdc, kind)
		DllCall("EndPaint", "Ptr", hWnd, "Ptr", &ps)
		return 0
		}
	if (uMsg = 0x14)
		return 1
	if (uMsg = 0x200 and SkinHot != hWnd)
		{
		SkinHot := hWnd
		VarSetCapacity(tme, 16 + A_PtrSize, 0)
		NumPut(16 + A_PtrSize, tme, 0, "UInt")
		NumPut(2, tme, 4, "UInt")
		NumPut(hWnd, tme, 8, "Ptr")
		DllCall("TrackMouseEvent", "Ptr", &tme)
		DllCall("InvalidateRect", "Ptr", hWnd, "Ptr", 0, "Int", false)
		}
	else if (uMsg = 0x2A3)
		{
		if (SkinHot = hWnd)
			SkinHot := 0
		DllCall("InvalidateRect", "Ptr", hWnd, "Ptr", 0, "Int", false)
		}
	return DllCall("comctl32\DefSubclassProc", "Ptr", hWnd, "UInt", uMsg, "UPtr", wParam, "Ptr", lParam, "Ptr")
}

Skin_Paint(hWnd, hdc, kind) {
	global DpiF, SkinHot
	VarSetCapacity(rc, 16, 0)
	DllCall("GetClientRect", "Ptr", hWnd, "Ptr", &rc)
	w := Round(NumGet(rc, 8, "Int") / DpiF)
	h := Round(NumGet(rc, 12, "Int") / DpiF)
	if (w < 3 or h < 3)
		return
	style := DllCall("GetWindowLong", "Ptr", hWnd, "Int", -16, "Int")
	dis := (style & 0x08000000) ? true : false
	VarSetCapacity(tb, 1024, 0)
	DllCall("GetWindowTextW", "Ptr", hWnd, "Str", tb, "Int", 500)
	txt := tb
	if (kind = 3)
		{
		sel := DllCall("SendMessage", "Ptr", hWnd, "UInt", 0x147, "Ptr", 0, "Ptr", 0, "Ptr")
		txt := ""
		if (sel >= 0 and sel < 100000)
			{
			VarSetCapacity(lb, 1024, 0)
			DllCall("SendMessage", "Ptr", hWnd, "UInt", 0x148, "Ptr", sel, "Ptr", &lb, "Ptr")
			txt := StrGet(&lb, "UTF-16")
			}
		}
	st := DllCall("SendMessage", "Ptr", hWnd, "UInt", 0xF2, "Ptr", 0, "Ptr", 0, "Ptr")
	pressed := (st & 4) ? true : false
	chk := DllCall("SendMessage", "Ptr", hWnd, "UInt", 0xF0, "Ptr", 0, "Ptr", 0, "Ptr")
	hot := (SkinHot = hWnd) ? true : false
	DllCall("gdiplus\GdipCreateFromHDC", "Ptr", hdc, "Ptr*", g)
	DllCall("gdiplus\GdipScaleWorldTransform", "Ptr", g, "Float", DpiF, "Float", DpiF, "Int", 0)
	DllCall("gdiplus\GdipSetTextRenderingHint", "Ptr", g, "Int", 4)
	if (kind = 1)
		Skin_Button(g, w, h, txt, dis, pressed, hot)
	else if (kind = 2)
		Skin_Check(g, w, h, txt, dis, chk, hot)
	else
		Skin_Combo(g, w, h, txt, dis)
	DllCall("gdiplus\GdipDeleteGraphics", "Ptr", g)
}

Skin_Button(g, w, h, txt, dis, pressed, hot) {
	DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", g, "Int", 4)
	gpath := Sk_RoundPath(0, 0, w - 1, h - 1, 3)
	if (dis)
		{
		cols := ["F4F4F4", "EBEBEB", "E6E6E6", "F4F4F4"]
		bc := "ADB2B5"
		}
	else if (pressed)
		{
		cols := ["E5F4FC", "C4E5F6", "98D1EF", "68B3DB"]
		bc := "2C628B"
		}
	else if (hot)
		{
		cols := ["EAF6FD", "D9F0FC", "BEE6FD", "A7D9F5"]
		bc := "3C7FB1"
		}
	else
		{
		cols := ["F6F6F6", "E7E7E7", "E2E2E2", "FAFAFA"]
		bc := "727272"
		}
	Sk_FillPathGrad(g, gpath, 0, h, cols, [0, 0.49, 0.5, 1])
	Sk_StrokePath(g, gpath, bc)
	DllCall("gdiplus\GdipDeletePath", "Ptr", gpath)
	DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", g, "Int", 0)
	off := pressed ? 1 : 0
	Sk_Text(g, txt, off, off, w, h, dis ? "838383" : "000000", 1)
}

Skin_Check(g, w, h, txt, dis, chk, hot) {
	Sk_Fill(g, 0, 0, w, h, "E0E0E0")
	by := (h - 13) // 2
	DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", g, "Int", 4)
	gpath := Sk_RoundPath(0, by, 12, 12, 2)
	if (chk = 1)
		Sk_FillPathGrad(g, gpath, by, 13, ["E8F4FC", "B6D8F0"], [0, 1])
	else if (hot)
		Sk_FillPathGrad(g, gpath, by, 13, ["FFFFFF", "D6EEFB"], [0, 1])
	else
		Sk_FillPathGrad(g, gpath, by, 13, ["FFFFFF", "E4E4E4"], [0, 1])
	Sk_StrokePath(g, gpath, dis ? "B0B0B0" : (chk = 1 ? "2C628B" : "8E8F8F"))
	DllCall("gdiplus\GdipDeletePath", "Ptr", gpath)
	if (chk = 1)
		{
		DllCall("gdiplus\GdipCreatePen1", "UInt", Sk_Argb(dis ? "909090" : "1C3A6B"), "Float", 2, "Int", 2, "Ptr*", pen)
		VarSetCapacity(pt, 24, 0)
		NumPut(3, pt, 0, "Int")
		NumPut(by + 6, pt, 4, "Int")
		NumPut(5, pt, 8, "Int")
		NumPut(by + 9, pt, 12, "Int")
		NumPut(9, pt, 16, "Int")
		NumPut(by + 3, pt, 20, "Int")
		DllCall("gdiplus\GdipDrawLinesI", "Ptr", g, "Ptr", pen, "Ptr", &pt, "Int", 3)
		DllCall("gdiplus\GdipDeletePen", "Ptr", pen)
		}
	DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", g, "Int", 0)
	Sk_Text(g, txt, 18, 0, w - 18, h, dis ? "838383" : "000000", 0)
}

Skin_Combo(g, w, h, txt, dis) {
	Sk_Fill(g, 0, 0, w, h, dis ? "E8E8E8" : "FFFFFF")
	Sk_Rect(g, 0, 0, w, h, dis ? "ADB2B5" : "727272")
	bx := w - 17
	mid := h // 2
	if (dis)
		{
		Sk_VGrad(g, bx, 1, 16, mid - 1, "F4F4F4", "E4E4E4")
		Sk_VGrad(g, bx, mid, 16, h - mid - 1, "DCDCDC", "ECECEC")
		}
	else
		{
		Sk_VGrad(g, bx, 1, 16, mid - 1, "CADCEF", "6CACE3")
		Sk_VGrad(g, bx, mid, 16, h - mid - 1, "6CACE3", "BBF3FC")
		}
	Sk_Fill(g, bx - 1, 1, 1, h - 2, dis ? "ADB2B5" : "2E56A3")
	cx := bx + 8
	cy := h // 2
	DllCall("gdiplus\GdipCreateSolidFill", "UInt", Sk_Argb(dis ? "9A9A9A" : "000000"), "Ptr*", br)
	VarSetCapacity(pt, 24, 0)
	NumPut(cx - 3, pt, 0, "Int")
	NumPut(cy - 1, pt, 4, "Int")
	NumPut(cx + 3, pt, 8, "Int")
	NumPut(cy - 1, pt, 12, "Int")
	NumPut(cx, pt, 16, "Int")
	NumPut(cy - 4, pt, 20, "Int")
	DllCall("gdiplus\GdipFillPolygonI", "Ptr", g, "Ptr", br, "Ptr", &pt, "Int", 3, "Int", 0)
	VarSetCapacity(pt2, 24, 0)
	NumPut(cx - 3, pt2, 0, "Int")
	NumPut(cy + 1, pt2, 4, "Int")
	NumPut(cx + 3, pt2, 8, "Int")
	NumPut(cy + 1, pt2, 12, "Int")
	NumPut(cx, pt2, 16, "Int")
	NumPut(cy + 4, pt2, 20, "Int")
	DllCall("gdiplus\GdipFillPolygonI", "Ptr", g, "Ptr", br, "Ptr", &pt2, "Int", 3, "Int", 0)
	DllCall("gdiplus\GdipDeleteBrush", "Ptr", br)
	Sk_Text(g, txt, 4, 0, bx - 6, h, dis ? "838383" : "000000", 0)
}
