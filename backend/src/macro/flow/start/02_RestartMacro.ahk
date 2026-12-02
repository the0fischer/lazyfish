
RestartMacro:

if (!MacroRunning)
	goto Idle
XorLogT("cycle", "cycle: rod=[" . SpecialRod . "] mode=" . ControlMode . " shake=" . ShakeMode . " window=" . WindowWidth . "x" . WindowHeight, 3000)

if (SwPressK)
	SwPressEnd()
SwWantK := 0
RodKeyEnd()
if (SpecialRod = "Black Fairy")
	FairyReset()
if (SpecialRod = "Recordbreaker")
	RbReset()
send {lbutton up}
send {rbutton up}
if (SwPreK)
	{
	SwPreEnd("restart")
	while (SwParkAt and SwParkWait())
		sleep 5
	}

if (KeeperAuto and !KbBusy and KbCatches >= Round(KeeperEveryCatches))
	gosub, KeeperRun

if (!MacroRunning)
	goto Idle

if (AquariumAuto and !AqBusy and (AqNextTick = 0 or A_TickCount >= AqNextTick))
	gosub, AquariumRun

if (!MacroRunning)
	goto Idle

tooltip, , , , 9

StatusSay("Current Task: AutoLookDownCamera")
if (AutoLookDownCamera == true)
	{
	send {rbutton up}
	sleep %AutoLookDelay%
	mousemove, LookDownX, LookDownY
	StatusSay("Action: Position Mouse")
	sleep %AutoLookDelay%
	send {rbutton down}
	StatusSay("Action: Hold Right Click")
	sleep %AutoLookDelay%
	DllCall("mouse_event", "UInt", 0x01, "UInt", 0, "UInt", 10000)
	StatusSay("Action: Move Mouse Down")
	sleep %AutoLookDelay%
	send {rbutton up}
	StatusSay("Action: Release Right Click")
	sleep %AutoLookDelay%
	mousemove, LookDownX, LookDownY
	StatusSay("Action: Position Mouse")
	sleep %AutoLookDelay%
	}
if (SpecialRod = "Recordbreaker")
	RbCursorPark()
	
if (!MacroRunning)
	goto Idle

StatusSay("Current Task: AutoBlurCamera")
if (AutoBlurCamera == true)
	{
	sleep %AutoBlurDelay%
	send {m}
	StatusSay("Action: Press M")
	sleep %AutoBlurDelay%
	}

if (!MacroRunning)
	goto Idle

if (!CamModeOn and RodSlotKey != "" and !RodEquippedOnce)
	ForceReEquip := true

if (RodSlotKey != "" and (ForceReEquip or (UnstickAfter > 0 and CastFailCount >= UnstickAfter)))
	{
	StatusSay("Current Task: Re-equipping Rod (stuck bobber)")
	send {lbutton up}
	send {rbutton up}
	sleep 120
	if (BagSlotKey != "")
		send {%BagSlotKey%}
	else
		send {%RodSlotKey%}
	sleep 400
	send {%RodSlotKey%}
	sleep 600
	CastFailCount := 0
	ForceReEquip := false
	RodEquippedOnce := true
	if (!MacroRunning)
		goto Idle
	}

gosub, TotemMaybeRun
if (!MacroRunning)
	goto Idle
StatusSay("Current Task: Casting Rod")
CastHolding := true
if (CastMode = "Perfect")
	{
	send {lbutton down}
	gosub, PerfectCastRelease
	if (!PCReleased)
		send {lbutton up}
	}
else
	{
	send {lbutton down}
	StatusSay("Action: Casting For " . HoldRodCastDuration . "ms")
	sleep %HoldRodCastDuration%
	send {lbutton up}
	}
CastHolding := false
if (!MacroRunning)
	goto Idle
StatusSay("Action: Waiting For Bobber (" . WaitForBobberDelay . "ms)")
sleep %WaitForBobberDelay%
if (!MacroRunning)
	goto Idle

if (ShakeMode == "Disabled")
goto BarMinigame
else
goto NavigationShakeMode
