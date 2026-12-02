BuildProfilesSection:

hC := AddPanel(CARDX, 120, CARDW, 100)
ProfilesCtrls.Push(hC)
hC := AddPanel(CARDX, 232, CARDW, 66)
ProfilesCtrls.Push(hC)
hC := AddPanel(CARDX, 308, CARDW, 66)
ProfilesCtrls.Push(hC)

Gui, Font, s8 Bold Underline c%ColorText%, Tahoma
Gui, Add, Text, x%CX% y130 w%TXW% h16 HwndhL, PROFILE
ProfilesCtrls.Push(hL)
Gui, Add, Text, x%CX% y242 w%TXW% h16 HwndhL, MINIGAME CODE
ProfilesCtrls.Push(hL)
Gui, Add, Text, x%CX% y318 w%TXW% h16 HwndhL, SAVE
ProfilesCtrls.Push(hL)
Gui, Font, s8 Norm c%ColorText%, Tahoma

Gui, Add, Text, x%CX% y152 w%LW% h20 HwndhL, Active profile:
ProfilesCtrls.Push(hL)
Gui, Add, DropDownList, x%IX% y152 w%IW% h240 vProfileSelect gProfileSelect HwndhProfileSelect
ProfilesCtrls.Push(hProfileSelect)
ThemedCtrls.Push(hProfileSelect)
gosub, RefreshProfileList

Gui, Add, Button, x%CX% y190 w168 h20 gProfileNew HwndhTipNew, New
ProfilesCtrls.Push(hTipNew)
IconTips[hTipNew] := "New profile"
Gui, Add, Button, x376 y190 w168 h20 gProfileDuplicate HwndhTipDup, Duplicate
ProfilesCtrls.Push(hTipDup)
IconTips[hTipDup] := "Duplicate current profile"
Gui, Add, Button, x548 y190 w168 h20 gProfileDelete HwndhTipDel, Delete
ProfilesCtrls.Push(hTipDel)
IconTips[hTipDel] := "Delete current profile"

Gui, Add, Edit, x%CX% y266 w%LW% h20 -Multi vMgCodeBox gMgCodeBoxChanged HwndhMgCodeBox
ProfilesCtrls.Push(hMgCodeBox)
MgCodeBoxPrevLen := 0
MgCodeCue("Paste minigame code here")
IconTips[hMgCodeBox] := "Paste a Minigame settings code someone sent you.`nIt is applied and saved as soon as you paste it."
Gui, Add, Button, x%IX% y266 w%IW% h20 gMgCopyCode HwndhTipCopy, Copy my Minigame code
ProfilesCtrls.Push(hTipCopy)
IconTips[hTipCopy] := "Copy your Minigame settings as a code"

Gui, Add, Button, x%CX% y342 w168 h20 vSaveStatusText gSaveSettings HwndhTipSave, Save
ProfilesCtrls.Push(hTipSave)
IconTips[hTipSave] := "Save settings to current profile"
Gui, Add, Button, x376 y342 w168 h20 gRevertSettings HwndhTipRevert, Undo last save
ProfilesCtrls.Push(hTipRevert)
IconTips[hTipRevert] := "Undo the last save (restores the previous saved values)"
autoChk := GuiAutoSave ? "Checked" : ""
Gui, Add, CheckBox, x548 y343 w168 h20 vGuiAutoSave %autoChk% gToggleAutoSave HwndhTipAuto, Auto-save
ProfilesCtrls.Push(hTipAuto)
IconTips[hTipAuto] := "Save automatically whenever a setting changes"

return
