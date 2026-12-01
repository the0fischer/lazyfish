

AquariumRun:

AqBusy := true
SetBatchLines, -1
AqBuys := 0
AqUses := 0
AqUseOnly := false
AqHoverOk := false
AqLastResult := ""
AqStatus := "opening"
MouseGetPos, AqSaveX, AqSaveY
send {lbutton up}
send {rbutton up}
StatusSay("Current Task: Auto Aquarium")
StatusSay("Action: Open Aquariums")

if (RobloxHwnd)
	{
	WinActivate, ahk_id %RobloxHwnd%
	WinWaitActive, ahk_id %RobloxHwnd%, , 3
	sleep 350
	}

if (!AqPanelSure())
	{
	AqTap(AqNavX, AqNavY)
	AqWaitPanel(1)
	}
if (!AqPanelSure())
	AqRecoverRow()
if (!AqPanelSure())
	{
	AqLastResult := "could not find the fish food panel"
	AqStatus := "failed"
	WhEvent("aquarium", "Failed: " . AqLastResult)
	MouseMove, AqSaveX, AqSaveY
	tooltip, , , , 8
	AqNextTick := A_TickCount + (Round(AquariumEveryMin) * 60000)
	AqBusy := false
	SetBatchLines, -1
	return
	}

AqStatus := "feeding"
AqCap := Round(AquariumFoodCount)
if (AqCap < 10)
	AqCap := 10

StatusSay("Action: Scroll To Start")
AqMeasurePitch()

AqUseOnly := false
gosub, AquariumSweep

if (AqBuys > 0 and MacroRunning)
	{
	StatusSay("Action: Use New Fish Food")
	AqUseOnly := true
	gosub, AquariumSweep
	}

StatusSay("Action: Back To Start")
AqScrollHome()

AqLastResult := "bought " . AqBuys . ", used " . AqUses
AqStatus := "done"

AquariumClose:
StatusSay("Action: Close Aquariums")
if (AqPanelSure())
	{
	AqTap(AqNavX, AqNavY)
	AqWaitPanel(0)
	}
MouseMove, AqSaveX, AqSaveY
tooltip, , , , 8
AqNextTick := A_TickCount + (Round(AquariumEveryMin) * 60000)
if (AqStatus = "done")
	WhEvent("aquarium", "Done: " . AqLastResult)
else
	WhEvent("aquarium", "Stopped: " . ((AqLastResult != "") ? AqLastResult : AqStatus))
AqBusy := false
SetBatchLines, -1
return



AquariumSweep:
AqDone := 0
AqHitShop := false
AqScrollHome()

AqShiftAcc := 0
AqSeenMax := -999999
AqHalf := AqCardPitch // 2
if (AqHalf < 20)
	AqHalf := 20
AqStep := 1
AqStall := 0
AqGuard := 0
AqScan()
Loop
	{
	AqGuard++
	if (AqGuard > 60 or !MacroRunning or AqDone >= AqCap)
		break
	gosub, AquariumHandleNew
	if (AqHitShop)
		break
	AqPrevLeft := AqLeftX()
	AqOldX := []
	AqOldN := AqBtnN
	AqI := 1
	while (AqI <= AqOldN)
		{
		AqOldX.Push(AqBtnCX[AqI])
		AqI++
		}
	StatusSay("Action: Next Fish Food")
	if (!AqWheel(AqStep, 1))
		break
	if (AqScan() < 1)
		{
		AqBack := 0
		while (AqBack < AqStep + 3)
			{
			AqBack++
			if (!AqWheel(1, -1))
				break
			if (AqScan() >= 1)
				break
			}
		if (AqBtnN >= 1)
			{
			AqShiftAcc := AqShiftAcc + AqShiftBetween(AqOldX, AqOldN, AqBtnCX, AqBtnN, AqCardPitch)
			gosub, AquariumHandleNew
			}
		break
		}
	if (AqLeftX() = AqPrevLeft)
		{
		AqStall++
		if (AqStall >= 5)
			break
		}
	else
		AqStall := 0
	AqMoved := AqShiftBetween(AqOldX, AqOldN, AqBtnCX, AqBtnN, AqCardPitch)
	AqShiftAcc := AqShiftAcc + AqMoved
	}
return
