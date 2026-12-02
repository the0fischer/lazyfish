

BuildReadThisSection:

ReadThisGroups := [ ["FISCH SETTINGS (MENU)"
		, [ "Extra Brightness: slider all the way to the right (max)"
		  , "Camera Shake: off"
		  , "Fishing Minigame Shake: slider all the way to the left (0)"
		  , "Show Enchant Info: off" ] ]
	, ["WINDOWS / ROBLOX"
		, [ "Run Roblox in fullscreen; if detection fails use windowed fullscreen instead."
		  , "Windows display scale must be 100% (Settings > System > Display > Scale), then restart the PC."
		  , "Turn off HDR in Windows; HDR changes the colours the macro looks for."
		  , "Do not resize, move or un-fullscreen the Roblox window while the macro runs; it is measured once at Start."
		  , "Set Roblox graphics quality to low, or leave ""Auto-lower graphics"" ticked on the General page." ] ] ]

Gui, Font, s13 Bold c%ColorRed%, Tahoma
Gui, Add, Text, x%CARDX% y120 w%CARDW% h30 HwndhC, ⚠  Read this first
ReadThisCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushBG, text: ColorRedBGR}
Gui, Font, s8 Norm c%ColorMuted%, Tahoma
Gui, Add, Text, x%CARDX% y152 w%CARDW% h18 HwndhC, These must be set exactly like this before you press Start.
ReadThisCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushBG, text: ColorMutedBGR}
RtY := 180
for gi, grp in ReadThisGroups
	{
	RtCardH := 36
	RtHeights := []
	for i, ln in grp[2]
		{
		RtN := Ceil(StrLen(ln) / 88)
		if (RtN < 1)
			RtN := 1
		RtHeights.Push(RtN * 16 + 8)
		RtCardH += RtN * 16 + 8
		}
	hC := AddPanel(CARDX, RtY, CARDW, RtCardH)
	ReadThisCtrls.Push(hC)
	Gui, Font, s8 Bold c%ColorRed%, Tahoma
	RtLY := RtY + 10
	Gui, Add, Text, x%CX% y%RtLY% w%TXW% h16 HwndhC, % grp[1]
	ReadThisCtrls.Push(hC)
	SpecialBrushes[hC] := {brush: hBrushCard, text: ColorRedBGR}
	Gui, Font, s8 Norm c000000, Tahoma
	RtLY += 24
	for i, ln in grp[2]
		{
		RtH := RtHeights[i] - 8
		Gui, Add, Text, x%CX% y%RtLY% w%TXW% h%RtH% HwndhC, % "•  " . ln
		ReadThisCtrls.Push(hC)
		SpecialBrushes[hC] := {brush: hBrushCard, text: 0x000000}
		RtLY += RtHeights[i]
		}
	RtY += RtCardH + 10
	}
Gui, Font, s8 Norm c%ColorMuted%, Tahoma

return
