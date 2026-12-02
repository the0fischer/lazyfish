
; Xorcist ability: when the "RMB" prompt badge (dark rounded box, white border + text) shows above the track, click right mouse.
; The badge is template-matched in the scanner's own capture (XorBits) at a fixed offset from the bar (165px right, 61px above; tools/gen-xorcist-badge.py).
XorcistStep() {
	global XorBusy, XorClickT, XorChkT, XorFound
	if (!XorFound or XorBusy)
		return
	; check at most every 120 ms, and wait 1 s after a click (the badge needs time to go away)
	if (A_TickCount - XorChkT < 120 or A_TickCount - XorClickT < 1000)
		return
	XorChkT := A_TickCount
	if (XorcistBadge())
		{
		XorBusy := true
		send {rbutton down}
		sleep 40
		send {rbutton up}
		XorBusy := false
		XorClickT := A_TickCount
		XorLog("RMB clicked")
		}
}

XorcistBadge() {
	global XorBx, XorBy, XorS, XorBadgeTpl, XorBadgePts, XorIconX, XorIconTpl, XorBadgeOn
	if (XorBx = "")
		return false
	if (!IsObject(XorBadgeTpl))
		{
		XorBadgeTpl := XorBadgeTemplate()
		XorBadgePts := XorParse(XorBadgeTpl.pts)
		}
	s := XorS ? XorS : 1.0
	; the badge is part of the fixed UI: it sits 165px right of the bar's RESTING spot, not of where the bar is now.
	; The icon anchor gives the resting spot; without it fall back to the bar (right only while the bar rests).
	if (XorIconX != "" and IsObject(XorIconTpl))
		cx := XorIconX - Round(XorIconTpl.dx * s) + Round(XorBadgeTpl.dx * s)
	else
		cx := XorBx + Round(XorBadgeTpl.dx * s)
	cy := XorBy + Round(XorBadgeTpl.dy * s)
	; a few pixels of slack for sprite wobble
	sc := XorBest("", XorBadgePts, cx, cy, 6, 5, 1, 1, s, 0.80, hx, hy)
	if ((sc > 0) != XorBadgeOn)
		{
		XorBadgeOn := (sc > 0)
		XorLog("badge " . (XorBadgeOn ? "visible" : "gone") . " score " . Round(sc, 2))
		}
	return sc > 0
}
