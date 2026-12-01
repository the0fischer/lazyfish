

runtime:
runtimeS++
if (runtimeS >= 60)
	{
	runtimeS := 0
	runtimeM++
	}
if (runtimeM >= 60)
	{
	runtimeM := 0
	runtimeH++
	}


if WinActive("ahk_id " . RobloxHwnd)
	{
	RunDbg := MacroRunning ? "Y" : "N"
	KeyDbg := HotkeysArmed ? "armed" : "OFF"
	NoOpV := 0
	gosub, RefreshHints
	}
else
	{
	if (!CastHolding)
		send {lbutton up}
	send {rbutton up}
	send {shift up}
	RodKeyEnd()
	PrecisionDown := false
	MacroPaused := true
	PausedMs := 0
	while (MacroRunning and !WinActive("ahk_id " . RobloxHwnd))
		{
		if (!WinExist("ahk_id " . RobloxHwnd))
			{
			gosub, ResolveRoblox
			if (!RobloxHwnd)
				{
				StatusSay("Waiting for the Roblox window to come back...")
				sleep 1000
				continue
				}
			}
		WinActivate, ahk_id %RobloxHwnd%
		WinWaitActive, ahk_id %RobloxHwnd%, , 1
		PausedMs := PausedMs + 100
		StatusSay("Reclaiming focus - Roblox was not in front")
		if (!WinActive("ahk_id " . RobloxHwnd))
			sleep 100
		}
	MacroPaused := false
	if (!MacroRunning)
		goto Idle
	}
return


HotkeyToggle:

goto ToggleMacro

HotkeyReload:
goto DoReload

HotkeyExit:
if (IpcMode)
	{
	IpcSend({type: "quit"})
	goto DoExit
	}
goto StopMacro

ToggleMacro:
if (!MacroRunning and !ReadThisAccepted)
	{
	gosub, ReadThisLockedNotice
	return
	}
if (MacroRunning)
	{
	MacroRunning := false
	MacroPreview := false
	GuiControl, 1:, StartStopDisplay, % "Start (" . StartStopKey . ")"
	gosub, RefreshRunChip
	settimer, runtime, off
	settimer, NavigationShakeFailsafe, off
	settimer, BarCalculationFailsafe, off
	send {lbutton up}
	send {rbutton up}
	send {shift up}
	RodKeyEnd()
	StopSweepTicks := 0
	settimer, StopSweep, 25
	gosub, StopSweep
	return
	}
MacroRunning := true
LastAutoStop := 0
RodEquippedOnce := false
KbCatches := 0
KbBusy := false
AqNextTick := 0
AqBusy := false
WhStartTick := A_TickCount
WhLastSummary := A_TickCount
GuiControl, 1:, StartStopDisplay, % "Stop (" . StartStopKey . ")"
gosub, RefreshRunChip
goto StartMacroFlow

StopMacro:
if (MacroRunning)
	gosub, ToggleMacro
return

PreviewOrToggle:
gosub, ToggleMacro
return

HotkeyWatch:
if (FreezeActive)
	return
if (!WinExist("LazyFish BETA"))
	gosub, ArmHotkeys
gosub, SyncRunKeys
return

ArmHotkeys:
if (!HotkeysArmed)
	{
	Hotkey, % "$" . StartStopKey, On
	HotkeysArmed := true
	}
gosub, SyncRunKeys
return

SyncRunKeys:
MacroLive := (HotkeysArmed or MacroRunning)
if (MacroLive and !RunKeysArmed)
	{
	Hotkey, % "$" . ReloadKey, On
	Hotkey, % "$" . ExitKey, On
	RunKeysArmed := true
	}
else if (!MacroLive and RunKeysArmed)
	{
	Hotkey, % "$" . ReloadKey, Off
	Hotkey, % "$" . ExitKey, Off
	RunKeysArmed := false
	}
return
