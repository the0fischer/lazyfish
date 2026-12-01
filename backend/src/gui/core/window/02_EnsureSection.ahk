Gui, Font, s8 Norm c%ColorText%, Tahoma
Gui, Add, Button, x7 y49 w230 h18 vMiniTabSetup gMiniTabClick HwndhMT, Setup
MiniTabSetupH := hMT
Gui, Add, Button, x239 y49 w230 h18 vMiniTabColors gMiniTabClick HwndhMT, Color Manager
MiniTabColorsH := hMT

AllManaged := []
NeedSection := "Profiles"
gosub, EnsureSection
NeedSection := "General"
gosub, EnsureSection

TargetSection := ReadThisAccepted ? "General" : "ReadThis"
gosub, ApplyCastModeLocks
gosub, ShowSection

if (GuiAlwaysOnTop)
	Gui, +AlwaysOnTop

SbX := OX + WINW - 11
SbY0 := OY + 27
Gui, Add, Text, x%SbX% y%SbY0% w9 h200 HwndSbTrack
SpecialBrushes[SbTrack] := {brush: hBrushSbTrack, text: 0x000000}
Gui, Add, Text, x%SbX% y%SbY0% w9 h60 HwndSbThumb
SpecialBrushes[SbThumb] := {brush: hBrushSbThumb, text: 0x000000}
DllCall("SetWindowPos", "Ptr", SbThumb, "Ptr", 0, "Int", 0, "Int", 0, "Int", 0, "Int", 0, "UInt", 0x13)
GuiControl, 1:Hide, %SbTrack%
GuiControl, 1:Hide, %SbThumb%

IconFile := A_ScriptDir . "\..\images\fish.ico"
if (FileExist(IconFile))
	{
	hIconBig := DllCall("LoadImage", "Ptr", 0, "Str", IconFile, "UInt", 1, "Int", 32, "Int", 32, "UInt", 0x10, "Ptr")
	hIconSmall := DllCall("LoadImage", "Ptr", 0, "Str", IconFile, "UInt", 1, "Int", 16, "Int", 16, "UInt", 0x10, "Ptr")
	DllCall("SetClassLongPtr", "Ptr", GuiHwnd, "Int", -14, "Ptr", hIconBig, "Ptr")
	DllCall("SetClassLongPtr", "Ptr", GuiHwnd, "Int", -34, "Ptr", hIconSmall, "Ptr")
	SendMessage, 0x80, 1, hIconBig, , ahk_id %GuiHwnd%
	SendMessage, 0x80, 0, hIconSmall, , ahk_id %GuiHwnd%
	Menu, Tray, Icon, %IconFile%
	}
Skin_AttachAll()
Gui, Show, w%OUTW% h%OUTH%, LazyFish BETA
Skin_Region()
Skin_Redraw()

gosub, RepaintGui

return


EnsureSection:
if (SectionBuilt.HasKey(NeedSection))
	return
SectionBuilt[NeedSection] := 1
ThemedMark := ThemedCtrls.MaxIndex()
if (!ThemedMark)
	ThemedMark := 0
NewLists := []
if (NeedSection = "General")
	{
	gosub, BuildGeneralSection
	NewLists := [GeneralCtrls]
	}
else if (NeedSection = "Cast")
	{
	gosub, BuildCastSection
	NewLists := [CastCtrls, NormalCastCtrls, PerfectCastCtrls]
	}
else if (NeedSection = "Shake")
	{
	gosub, BuildShakeSection
	NewLists := [ShakeCtrls]
	}
else if (NeedSection = "Minigame")
	{
	gosub, BuildMinigameSection
	gosub, BuildColorManagerSection
	NewLists := [MgAllCtrls, CMCtrls]
	}
else if (NeedSection = "Utilities")
	{
	gosub, BuildUtilitiesSection
	NewLists := [UtilCtrls]
	}
else if (NeedSection = "Totem")
	{
	gosub, BuildTotemSection
	NewLists := [TotemCtrls]
	}
else if (NeedSection = "Aquarium")
	{
	gosub, BuildAquariumSection
	NewLists := [AquariumCtrls]
	}
else if (NeedSection = "Keeper")
	{
	gosub, BuildKeeperSection
	NewLists := [KeeperCtrls]
	}
else if (NeedSection = "Webhook")
	{
	gosub, BuildWebhookSection
	NewLists := [WebhookCtrls]
	}
else if (NeedSection = "Profiles")
	{
	gosub, BuildProfilesSection
	NewLists := [ProfilesCtrls]
	}
else if (NeedSection = "ReadThis")
	{
	gosub, BuildReadThisSection
	NewLists := [ReadThisCtrls]
	}
else
	return

Skin_AttachAll()
for i, lst in NewLists
	{
	FixCardBrushes(lst)
	SnapshotBase(lst)
	for j, h in lst
		AllManaged.Push(h)
	}
if (NeedSection = "Minigame")
	gosub, RefreshControlModes
if (NeedSection = "Cast")
	gosub, ApplyCastModeLocks
return

RepaintGui:
DllCall("InvalidateRect", "Ptr", GuiHwnd, "Ptr", 0, "Int", true)
DllCall("RedrawWindow", "Ptr", GuiHwnd, "Ptr", 0, "Ptr", 0, "UInt", 0x0385)
return

RefreshRunChip:
gosub, SyncRunKeys
if (IpcMode)
	{
	IpcStatusText := MacroRunning ? "Running" : "Idle"
	IpcEvent("running", "value", Json_Bool(MacroRunning))
	IpcEvent("status", "text", IpcStatusText)
	return
	}
if (!hRunStatus)
	return
if (MacroRunning)
	{
	SpecialBrushes[hRunStatus] := {brush: hBrushFace, text: ColorTextBGR}
	StatusLast := ""
	GuiControl, 1:, RunStatusText, Running
	}
else
	{
	SpecialBrushes[hRunStatus] := {brush: hBrushFace, text: ColorTextBGR}
	StatusLast := ""
	GuiControl, 1:, RunStatusText, Idle
	}
DllCall("RedrawWindow", "Ptr", hRunStatus, "Ptr", 0, "Ptr", 0, "UInt", 0x0005)
return
