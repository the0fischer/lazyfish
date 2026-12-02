



SkinTabGo:
TargetSection := NavDefs[SkinPendingTab][1]
gosub, ShowSection
return

OpenDiscord:
; Same as the React app: the server's current widget invite, else the plain server link.
discordUrl := "https://discord.com/channels/1576440769248497816"
try
	{
	req := ComObjCreate("WinHttp.WinHttpRequest.5.1")
	req.SetTimeouts(5000, 5000, 5000, 5000)
	req.Open("GET", "https://discord.com/api/guilds/1576440769248497816/widget.json", false)
	req.Send()
	if RegExMatch(req.ResponseText, "i)""instant_invite""\s*:\s*""(https://discord\.(gg|com)/[^""]+)""", dm)
		discordUrl := dm1
	}
Run, %discordUrl%
return

SkinClose:
gosub, DoExit
return

ProfPrev:
ProfCycle(-1)
return

ProfNext:
ProfCycle(1)
return


ReadThisLockedNotice:
if (IpcMode)
	{
	IpcEvent("notice", "text", "Read the README page first.")
	return
	}
if (!WinExist("LazyFish BETA"))
	Gui, 1:Show
TargetSection := "ReadThis"
gosub, ShowSection
msgbox, 4144, LazyFish, Read the README page first.
return

ApplyReadThisLock:
return



MiniTabClick:
MiniTab := (A_GuiControl = "MiniTabColors") ? "Colors" : "Setup"
TargetSection := "Minigame"
gosub, ShowSection
return

ProfCycle(step) {
	global ProfileNames, ActiveProfile
	names := StrSplit(Trim(ProfileNames, "|"), "|")
	n := names.MaxIndex()
	if (!n)
		return
	idx := 1
	for i, nm in names
		{
		if (nm = ActiveProfile)
			idx := i
		}
	idx += step
	if (idx < 1)
		idx := n
	if (idx > n)
		idx := 1
	GuiControl, 1:ChooseString, ProfileSelect, % names[idx]
	gosub, ProfileSelect
}

StatusSay(txt) {
	global StatusLast, IpcMode, IpcStatusText, SpecialRod
	if (txt = StatusLast)
		return
	StatusLast := txt
	if (SpecialRod = "Xorcist")
		XorLog("status: " . txt)
	if (IpcMode)
		{
		IpcStatusText := txt
		IpcEvent("status", "text", txt)
		return
		}
	GuiControl, 1:, RunStatusText, %txt%
}
