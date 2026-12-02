

BuildGui:

ColorBG := "E0E0E0"
ColorPanel := "E0E0E0"
ColorCard := "E0E0E0"
ColorInput := "FFFFFF"
ColorAccent := "0067C0"
ColorText := "000000"
ColorMuted := "555555"
ColorBorder := "A0A0A0"
ColorGreen := "22C55E"
ColorRed := "EF4444"
ColorAmber := "F59E0B"
ColorDark := "1F2937"

ColorWhite := "FFFFFF"
ColorTextBGR := BGR(ColorText)
ColorWhiteBGR := BGR(ColorWhite)
ColorPanelBGR := BGR(ColorPanel)
ColorCardBGR := BGR(ColorCard)
ColorInputBGR := BGR(ColorInput)
ColorDarkBGR := BGR(ColorDark)
ColorMutedBGR := BGR(ColorMuted)
ColorAccentBGR := BGR(ColorAccent)
ColorGreenBGR := BGR(ColorGreen)
ColorAmberBGR := BGR(ColorAmber)
ColorYellowBGR := BGR("FACC15")
ColorRedBGR := BGR(ColorRed)

hBrushFace := DllCall("CreateSolidBrush", "UInt", BGR("E3E3E3"), "Ptr")
hBrushBG := DllCall("CreateSolidBrush", "UInt", BGR(ColorBG), "Ptr")
hBrushPanel := DllCall("CreateSolidBrush", "UInt", BGR(ColorPanel), "Ptr")
hBrushCard := DllCall("CreateSolidBrush", "UInt", BGR(ColorCard), "Ptr")
hBrushInput := DllCall("CreateSolidBrush", "UInt", BGR(ColorInput), "Ptr")
hBrushGreen := DllCall("CreateSolidBrush", "UInt", BGR(ColorGreen), "Ptr")
hBrushRed := DllCall("CreateSolidBrush", "UInt", BGR(ColorRed), "Ptr")
hBrushBorder := DllCall("CreateSolidBrush", "UInt", BGR(ColorBorder), "Ptr")
hBrushSbTrack := DllCall("CreateSolidBrush", "UInt", BGR("E6E6E6"), "Ptr")
hBrushSbThumb := DllCall("CreateSolidBrush", "UInt", BGR("CDCDCD"), "Ptr")
hBrushAmber := DllCall("CreateSolidBrush", "UInt", BGR(ColorAmber), "Ptr")
hBrushAccent := DllCall("CreateSolidBrush", "UInt", BGR(ColorAccent), "Ptr")

SpecialBrushes := {}

OnMessage(0x138, "WM_CTLCOLORSTATIC")

GeneralCtrls := []
CastCtrls := []
NormalCastCtrls := []
PerfectCastCtrls := []
ShakeCtrls := []
UtilCtrls := []
TotemCtrls := []
TotemBodyCtrls := []
AquariumCtrls := []
AquariumBodyCtrls := []
KeeperCtrls := []
KeeperBodyCtrls := []
WebhookCtrls := []
WebhookBodyCtrls := []
ReadThisCtrls := []
ProfilesCtrls := []
ThemedCtrls := []
CMCtrls := []
NavHwnd := {}

OUTW := 502
OUTH := 308
OX := 3
OY := 24
WINW := 496
WINH := 275
ViewBot := 233
SX := 0.836
SY := 0.8
HEADH := 0
BARH := 0
CARDX := 188
CARDW := 556
CX := 204
LW := 230
IX := 442
IW := 200
SWX := 678
SWW := 44
QX := 652
DX := 586
DW := 56
RH := 26
TXW := 524
ContentTop := 136

Gui, +HwndGuiHwnd -MaximizeBox -Caption
Gui, Color, E3E3E3
Gui, Font, s8 Norm c%ColorText%, Tahoma
Gui, Margin, 0, 0

NavDefs := [ ["ReadThis","README"], ["General","General"], ["Cast","Cast"], ["Shake","Shake"], ["Minigame","Minigame"], ["Utilities","Utilities"], ["Profiles","Profiles"] ]
HudGdipStart()
Gui, Add, Text, x0 y0 w%OUTW% h%OUTH% 0xE HwndhCanvas

IconTips := {}
OnMessage(0x200, "WM_MOUSEMOVE")
OnMessage(0x20A, "WM_MOUSEWHEEL")
OnMessage(0x201, "Skin_LDown")

ty := OY + 241
tyb := OY + 240
Gui, Font, s8 Bold c%ColorText%, Tahoma
Gui, Add, Text, x8 y%ty% w75 h15 HwndhL1, Profile:
SpecialBrushes[hL1] := {brush: hBrushFace, text: ColorTextBGR}
tx := OX + 177
Gui, Add, Text, x%tx% y%ty% w40 h15 HwndhL2, Status:
SpecialBrushes[hL2] := {brush: hBrushFace, text: ColorTextBGR}
Gui, Font, s8 Norm c%ColorText%, Tahoma
tx := OX + 82
Gui, Add, Button, x%tx% y%tyb% w10 h15 gProfPrev, <
tx := OX + 165
Gui, Add, Button, x%tx% y%tyb% w10 h15 gProfNext, >
tx := OX + 93
Gui, Add, Text, x%tx% y%ty% w71 h13 Center vProfileNameBox HwndhProfName, %ActiveProfile%
SpecialBrushes[hProfName] := {brush: hBrushFace, text: ColorTextBGR}
tx := OX + 222
Gui, Add, Text, x%tx% y%ty% w271 h13 vRunStatusText HwndhRunStatus, Idle
SpecialBrushes[hRunStatus] := {brush: hBrushFace, text: ColorTextBGR}

StartStopLabel := MacroRunning ? "Stop (" . StartStopKey . ")" : "Start (" . StartStopKey . ")"
by := OY + 260
bx := OX + 5
Gui, Add, Button, x%bx% y%by% w65 h20 -Wrap vStartStopDisplay gPreviewOrToggle HwndhStartStopBtnHwnd, %StartStopLabel%
bx := OX + 75
Gui, Add, Button, x%bx% y%by% w65 h20 -Wrap gDoReload, % "Reload (" . ReloadKey . ")"
bx := OX + 145
Gui, Add, Button, x%bx% y%by% w65 h20 -Wrap gStopMacro, % "Stop (" . ExitKey . ")"
SkinVerW := 34
bx := OX + 494 - SkinVerW
by := OY + 264
Gui, Add, Text, x%bx% y%by% w%SkinVerW% h15 HwndhVer, v1.3.1
SpecialBrushes[hVer] := {brush: hBrushFace, text: ColorTextBGR}
