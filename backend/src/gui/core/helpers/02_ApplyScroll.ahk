
ApplyScroll() {
	global VisibleCtrls, CtrlBaseX, CtrlBaseY, CtrlW, CtrlH, CtrlRgnR, CtrlClip
	global SecScroll, SecMaxScroll, TargetSection, WINH, WINW, SecTopEdge, GuiHwnd
	global SbTrack, SbThumb, SbTrackH, SbThumbH, SbShown, DpiF, SecViewTop, ViewBot, SX, SY, CtrlCombo, OX, OY
	bot := 0
	for i, h in VisibleCtrls
		{
		if (!CtrlBaseY.HasKey(h))
			continue
		bb := CtrlBaseY[h] + CtrlH[h]
		if (bb > bot)
			bot := bb
		}
	viewBaseH := (ViewBot - SecViewTop) / SY
	mx := bot + 14 - (SecTopEdge + viewBaseH)
	if (mx < 0)
		mx := 0
	SecMaxScroll := mx
	off := SecScroll.HasKey(TargetSection) ? SecScroll[TargetSection] : 0
	if (off > mx)
		off := mx
	if (off < 0)
		off := 0
	SecScroll[TargetSection] := off

	if (SbTrack and SbThumb)
		{
		SbTop := SecViewTop + 2
		SbH := ViewBot - SbTop - 2
		SbX := OX + WINW - 11
		if (mx <= 0 or SbH < 40)
			{
			if (SbShown != 0)
				{
				SbShown := 0
				GuiControl, 1:Hide, %SbTrack%
				GuiControl, 1:Hide, %SbThumb%
				}
			}
		else
			{
			SbView := viewBaseH
			SbTh := Round(SbH * SbView / (SbView + mx))
			if (SbTh < 30)
				SbTh := 30
			if (SbTh > SbH)
				SbTh := SbH
			SbY := SbTop + Round((SbH - SbTh) * off / mx)
			GuiControl, 1:Move, %SbTrack%, % "x" . SbX . " y" . (SbTop + OY) . " w9 h" . SbH
			GuiControl, 1:Move, %SbThumb%, % "x" . SbX . " y" . (SbY + OY) . " w9 h" . SbTh
			if (SbTrackH != SbH)
				{
				SbTrackH := SbH
				SbRgn := DllCall("CreateRoundRectRgn", "Int", 0, "Int", 0, "Int", Round(9 * DpiF) + 1, "Int", Round(SbH * DpiF) + 1
					, "Int", Round(9 * DpiF), "Int", Round(9 * DpiF), "Ptr")
				DllCall("SetWindowRgn", "Ptr", SbTrack, "Ptr", SbRgn, "Int", true)
				}
			if (SbThumbH != SbTh)
				{
				SbThumbH := SbTh
				SbRgn := DllCall("CreateRoundRectRgn", "Int", 0, "Int", 0, "Int", Round(9 * DpiF) + 1, "Int", Round(SbTh * DpiF) + 1
					, "Int", Round(9 * DpiF), "Int", Round(9 * DpiF), "Ptr")
				DllCall("SetWindowRgn", "Ptr", SbThumb, "Ptr", SbRgn, "Int", true)
				}
			if (SbShown != 1)
				{
				SbShown := 1
				GuiControl, 1:Show, %SbTrack%
				GuiControl, 1:Show, %SbThumb%
				}
			}
		}

	n := VisibleCtrls.MaxIndex()
	if (!n)
		return
	hdwp := DllCall("BeginDeferWindowPos", "Int", n, "Ptr")
	for i, h in VisibleCtrls
		{
		if (!CtrlBaseY.HasKey(h))
			continue
		ny := CtrlBaseY[h] - off
		px := 5 + (CtrlBaseX[h] - 188) * SX
		pw := CtrlW[h] * SX
		if (!IsCard(h))
			{
			if (ny < SecTopEdge)
				ny := -6000
			py := SecViewTop + (ny - SecTopEdge) * SY
			ph := CtrlH[h] * SY
			if (ny = -6000 or py + ph > ViewBot)
				py := -6000
			if (CtrlCombo.HasKey(h))
				ph := CtrlH[h]
			hdwp := DllCall("DeferWindowPos", "Ptr", hdwp, "Ptr", h, "Ptr", 0
				, "Int", Round((px + OX) * DpiF), "Int", (py = -6000) ? py : Round((py + OY) * DpiF), "Int", Round(pw * DpiF), "Int", Round(ph * DpiF), "UInt", 0x0014, "Ptr")
			continue
			}
		ch := CtrlH[h]
		nh := ch
		if (ny + ch <= SecTopEdge)
			ny := -6000
		else if (ny < SecTopEdge)
			{
			nh := ch - (SecTopEdge - ny)
			ny := SecTopEdge
			}
		py := SecViewTop + (ny - SecTopEdge) * SY
		ph := nh * SY
		if (ny = -6000 or py >= ViewBot)
			py := -6000
		else if (py + ph > ViewBot)
			ph := ViewBot - py
		hdwp := DllCall("DeferWindowPos", "Ptr", hdwp, "Ptr", h, "Ptr", 0
			, "Int", Round((px + OX) * DpiF), "Int", (py = -6000) ? py : Round((py + OY) * DpiF)
			, "Int", Round(pw * DpiF), "Int", Round(ph * DpiF), "UInt", 0x0014, "Ptr")
		}
	DllCall("EndDeferWindowPos", "Ptr", hdwp)

	DllCall("RedrawWindow", "Ptr", GuiHwnd, "Ptr", 0, "Ptr", 0, "UInt", 0x0385)
}

IsCard(h) {
	global CtrlRgnR, CtrlH
	if (!CtrlRgnR.HasKey(h) or !CtrlH.HasKey(h))
		return false
	return (CtrlRgnR[h] > 0 and CtrlH[h] > 44)
}


ScrollBy(delta) {
	global SecScroll, SecMaxScroll, TargetSection, GuiHwnd
	off := SecScroll.HasKey(TargetSection) ? SecScroll[TargetSection] : 0
	nw := off + delta
	if (nw < 0)
		nw := 0
	if (nw > SecMaxScroll)
		nw := SecMaxScroll
	if (nw = off)
		return
	SecScroll[TargetSection] := nw
	if (GuiHwnd)
		{
		DllCall("SendMessage", "Ptr", GuiHwnd, "UInt", 0x000B, "Ptr", 0, "Ptr", 0)
		ApplyScroll()
		DllCall("SendMessage", "Ptr", GuiHwnd, "UInt", 0x000B, "Ptr", 1, "Ptr", 0)
		DllCall("RedrawWindow", "Ptr", GuiHwnd, "Ptr", 0, "Ptr", 0, "UInt", 0x0385)
		}
	else
		ApplyScroll()
}


MgCodeCue(txt) {
	global hMgCodeBox
	if (hMgCodeBox)
		DllCall("SendMessage", "Ptr", hMgCodeBox, "UInt", 0x1501, "Ptr", 1, "WStr", txt)
}

MgBlockOpen(name, cardY, h) {
	global MgBlocks, MgAllCtrls, CARDX, CARDW
	hc := AddPanel(CARDX, cardY, CARDW, h)
	MgBlocks[name] := {card: hc, y: cardY, h: h, ctrls: [], dxs: [], dys: []}
	MgAllCtrls.Push(hc)
}

MgAdd(name, h) {
	global MgBlocks, MgAllCtrls, CtrlW, CtrlH
	b := MgBlocks[name]
	if (!IsObject(b))
		return
	CtrlSnapPos(h, cx, cy, cw, ch)
	b.ctrls.Push(h)
	b.dxs.Push(cx)
	b.dys.Push(cy - b.y)
	if (!CtrlW.HasKey(h))
		CtrlW[h] := cw
	if (!CtrlH.HasKey(h))
		CtrlH[h] := ch
	MgAllCtrls.Push(h)
}
