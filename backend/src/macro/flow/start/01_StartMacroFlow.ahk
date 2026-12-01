

StartMacroFlow:

TotemLastCheck := 0
TotemCool := {}
TotemLastPop := ""
WhStartTick := A_TickCount
WhCatches := 0
WhLastCatchTick := 0
WhLastSummary := A_TickCount
WhStalled := false
WhEvent("start")
settimer, WhTick, 30000
send {lbutton up}
send {rbutton up}
send {shift up}

gosub, ResolveRoblox
if (!RobloxHwnd)
	{
	MacroRunning := false
	msgbox, 4144, LazyFish, Could not find the Roblox game window. Make sure Roblox is running, then try again.
	return
	}
WinActivate, ahk_id %RobloxHwnd%
WinWaitActive, ahk_id %RobloxHwnd%, , 2
WinMaximize, ahk_id %RobloxHwnd%

gosub, Calculations
settimer, runtime, 1000

gosub, RefreshHints

tooltip, , , , 6
tooltip, , , , 10
tooltip, , , , 11
tooltip, , , , 12
tooltip, , , , 14
tooltip, , , , 16

StatusSay("Current Task: AutoLowerGraphics")
NoOpV := 0
f10counter := 0
if (AutoLowerGraphics == true)
	{
	send {shift}
	StatusSay("Action: Press Shift")
	sleep %AutoGraphicsDelay%
	send {shift down}
	StatusSay("Action: Hold Shift")
	sleep %AutoGraphicsDelay%
	loop, 20
		{
		f10counter++
		NoOpV := 0
		send {f10}
		StatusSay("Action: Press F10")
		sleep %AutoGraphicsDelay%
		}
	send {shift up}
	StatusSay("Action: Release Shift")
	sleep %AutoGraphicsDelay%
	}

StatusSay("Current Task: AutoZoomInCamera")
NoOpV := 0
NoOpV := 0
scrollcounter := 0
if (AutoZoomInCamera == true and CastMode != "Perfect")
	{
	sleep %AutoZoomDelay%
	loop, 20
		{
		scrollcounter++
		NoOpV := 0
		send {wheelup}
		StatusSay("Action: Scroll In")
		sleep %AutoZoomDelay%
		}
	send {wheeldown}
	NoOpV := 0
	StatusSay("Action: Scroll Out")
	ZoomSettleDelay := AutoZoomDelay*5
	sleep %ZoomSettleDelay%
	}
	
tooltip, , , , 10

StatusSay("Current Task: AutoEnableCameraMode")
NoOpV := 0
rightcounter := 0
CamModeOn := (AutoEnableCameraMode and !(TotemAuto or AquariumAuto or KeeperAuto))
if (CamModeOn == true)
	{
	PixelSearch, , , CameraCheckLeft, CameraCheckTop, CameraCheckRight, CameraCheckBottom, 0xFFFFFF, 0, Fast
	if (ErrorLevel == 0)
		{
		sleep %AutoCameraDelay%
		send {2}
		StatusSay("Action: Presss 2")
		sleep %AutoCameraDelay%
		send {1}
		StatusSay("Action: Press 1")
		sleep %AutoCameraDelay%
		send {%NavigationKey%}
		StatusSay("Action: Press " . NavigationKey)
		sleep %AutoCameraDelay%
		loop, 10
			{
			rightcounter++
			NoOpV := 0
			send {right}
			StatusSay("Action: Press Right")
			sleep %AutoCameraDelay%
			}
		send {enter}
		StatusSay("Action: Press Enter")
		sleep %AutoCameraDelay%
		}
	}
