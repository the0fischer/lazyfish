

NavigationShakeFailsafe:
NavigationFailsafeCount++
NoOpV := 0
if (NavigationFailsafeCount >= NavigationShakeFailsafe)
	{
	settimer, NavigationShakeFailsafe, off
	CastFailCount++
	ForceReset := true
	}
return

NavigationShakeMode:

StatusSay("Current Task: Shaking")
NoOpV := 0

NoOpV := 0

MgInPlay := false
if (SpecialRod = "Tranquility")
	TqResetAll()
if (SpecialRod = "Stellarwave Melody")
	SwFightReset()
NavigationFailsafeCount := 0
NavigationCounter := 0
ForceReset := false
MinigameSeen := 0
MgScore := 0
MgConf := 0
settimer, NavigationShakeFailsafe, 1000
NavigationShakeModeRedo:
if (!MacroRunning)
	goto Idle
if (ForceReset == true)
	{
	tooltip, , , , 10
	goto RestartMacro
	}
sleep %NavigationSpamDelay%
if (SpecialRod = "Splitbranch Twig")
	gosub, TwigMaybePick
gosub, CaptureFishBar
if (SpecialRod = "Tranquility")
	{
	MinigameSeen := ManiaVisible() ? MinigameSeen + 1 : 0
	MinigameHit := (MinigameSeen >= 2)
	}
else
	{
	MinigameHit := FishLineVisible()
	if (MinigameHit)
		MinigameSeen := 0
	else
		{
		MinigameSeen := MinigameVisible(6) ? MinigameSeen + 1 : 0
		if (MinigameSeen >= 2)
			MinigameHit := true
		}
	}
if (MinigameHit and (SpecialRod = "Tranquility" or SpecialRod = "Lullaby" or SpecialRod = "Stellarwave Melody" or UiStartGate()))
	{
	settimer, NavigationShakeFailsafe, off
	goto BarMinigame
	}
else
	{
	if (!MinigameHit)
		UiPhantomT := 0
	NavigationCounter++
	NoOpV := 0
	sleep 1
	send {enter}
	goto NavigationShakeModeRedo
	}
