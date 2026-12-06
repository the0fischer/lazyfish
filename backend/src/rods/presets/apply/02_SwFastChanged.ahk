
SwFastChanged:
GuiControlGet, SwFastV, 1:, SwFastClicks
if (!ErrorLevel)
	SwFastClicks := SwFastV ? true : false
gosub, QueueAutoSave
return

SwRetryChanged:
GuiControlGet, SwRetryV, 1:, SwRetryClicks
if (!ErrorLevel)
	SwRetryClicks := SwRetryV ? true : false
gosub, QueueAutoSave
return

FairyKeyChanged:
GuiControlGet, FairyKeyV, 1:, FairyKeyMs
if FairyKeyV is not number
	return
FairyKeyMs := FairyKeyV
gosub, QueueAutoSave
return

RecordKeyChanged:
GuiControlGet, RecordKeyV, 1:, RecordKeyMs
if RecordKeyV is not number
	return
RecordKeyMs := RecordKeyV
gosub, QueueAutoSave
return

SpecialRodChanged:
GuiControlGet, SpecialRod, 1:, SpecialRod
gosub, SpecialRodPreset
TargetSection := "Minigame"
gosub, ShowSection
gosub, QueueAutoSave
return

; Mode + recommended colours for the chosen rod; also run by the Electron UI's "set SpecialRod" (ipc/02_Ipc.ahk).
SpecialRodPreset:
if (SpecialRod = "Requiem" or SpecialRod = "Darkheart" or SpecialRod = "Lullaby"
	or SpecialRod = "Verdant Oath" or SpecialRod = "Black Fairy")
	ControlMode := "Lines"
if (SpecialRod = "Remembrance")
	ControlMode := "Lines"
if (SpecialRod = "MiguRod" or SpecialRod = "Halibut Harpoon" or SpecialRod = "Tryhard Rod" or SpecialRod = "Stellarwave Melody" or SpecialRod = "Recordbreaker" or SpecialRod = "Xorcist")
	ControlMode := "Precision"
gosub, ApplyNoRodPreset
if (SpecialRod = "Halibut Harpoon")
	gosub, ApplyHalibutPreset
if (SpecialRod = "Noiseform")
	gosub, ApplyNoiseformPreset
if (SpecialRod = "Remembrance")
	gosub, ApplyRemembrancePreset
if (SpecialRod = "MiguRod")
	gosub, ApplyMiguRodPreset
if (SpecialRod = "Recordbreaker")
	gosub, ApplyRecordbreakerPreset
if (SpecialRod = "Verdant Oath")
	gosub, ApplyVerdantOathPreset
if (SpecialRod = "Nates Blade")
	gosub, ApplyNatesBladePreset
if (SpecialRod = "Ruinous Oath")
	gosub, ApplyRuinousOathPreset
gosub, RefreshControlModes
return
