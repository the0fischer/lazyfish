; Dev console. Started with --dev (LazyFish.exe --dev, `AutoHotkeyU64.exe LazyFish.ahk --dev`, or `pnpm dev`): the backend opens its own
; console window and runs what you type. Add a command: one more branch in DevExec; return the text to print.
DevConsoleOpen() {
	global DevHIn, DevHOut, DevLine
	DllCall("AllocConsole")
	DllCall("SetConsoleTitle", "Str", "LazyFish dev console")
	DevHOut := DllCall("CreateFile", "Str", "CONOUT$", "UInt", 0xC0000000, "UInt", 3, "Ptr", 0, "UInt", 3, "UInt", 0, "Ptr", 0, "Ptr")
	DevHIn := DllCall("CreateFile", "Str", "CONIN$", "UInt", 0xC0000000, "UInt", 3, "Ptr", 0, "UInt", 3, "UInt", 0, "Ptr", 0, "Ptr")
	; raw key events (no line mode / echo / Ctrl+C) so the AHK thread never blocks waiting for Enter
	DllCall("SetConsoleMode", "Ptr", DevHIn, "UInt", 0)
	; closing the console would kill the backend (and Electron would restart it): remove the X, use "exit" instead
	hw := DllCall("GetConsoleWindow", "Ptr")
	DllCall("DeleteMenu", "Ptr", DllCall("GetSystemMenu", "Ptr", hw, "Int", 0, "Ptr"), "UInt", 0xF060, "UInt", 0)
	DevLine := ""
	DevOut("LazyFish dev console - type help`nlazyfish> ")
	SetTimer, DevPoll, 40
}

DevPoll:
DevPollKeys()
return

DevPollKeys() {
	global DevHIn, DevLine
	n := 0
	DllCall("GetNumberOfConsoleInputEvents", "Ptr", DevHIn, "UInt*", n)
	VarSetCapacity(rec, 20, 0)
	Loop, %n%
		{
		got := 0
		DllCall("ReadConsoleInputW", "Ptr", DevHIn, "Ptr", &rec, "UInt", 1, "UInt*", got)
		if (NumGet(rec, 0, "UShort") != 1 or !NumGet(rec, 4, "Int"))
			continue
		ch := NumGet(rec, 14, "UShort")
		if (ch = 13)
			{
			cmd := DevLine
			DevLine := ""
			DevOut("`n")
			if (cmd != "")
				DevOut(DevExec(cmd) . "`n")
			DevOut("lazyfish> ")
			}
		else if (ch = 8)
			{
			if (StrLen(DevLine))
				{
				DevLine := SubStr(DevLine, 1, -1)
				DevOut("`b `b")
				}
			}
		else if (ch >= 32)
			{
			DevLine .= Chr(ch)
			DevOut(Chr(ch))
			}
		}
}

DevOut(text) {
	global DevHOut
	text := StrReplace(StrReplace(text, "`r`n", "`n"), "`n", "`r`n")
	DllCall("WriteConsoleW", "Ptr", DevHOut, "Str", text, "UInt", StrLen(text), "UInt*", 0, "Ptr", 0)
}

DevExec(line) {
	if (!RegExMatch(line, "^\s*(\S+)\s*(.*?)\s*$", m))
		return ""
	cmd := m1
	rest := m2
	if (cmd = "help")
		return "help                      this list`n"
			. "webhook send <kind>       kind: start stop stall summary catch totem aquarium keeper`n"
			. "webhook status            webhook settings`n"
			. "ocr screen                read level + money from the screen now`n"
			. "ocr <image.png>           read level + money from an image file`n"
			. "exit                      close LazyFish (same as the Exit hotkey)"
	if (cmd = "webhook")
		return DevWebhook(rest)
	if (cmd = "ocr")
		return DevOcr(rest)
	if (cmd = "exit" or cmd = "quit")
		{
		SetTimer, HotkeyExit, -1
		return "closing..."
		}
	return "unknown command: " . cmd . " (try: help)"
}

DevWebhook(rest) {
	global WebhookOn, WebhookURL, WebhookOnAlert, WebhookOnCatch, WebhookShot, WebhookSummaryMin, WebhookStallMin
	if (rest = "status")
		return "url set: " . (WebhookURL != "" ? "yes" : "no") . "`non: " . WebhookOn . "  alerts: " . WebhookOnAlert . "  on-catch: " . WebhookOnCatch
			. "  screenshot: " . WebhookShot . "`nsummary every " . WebhookSummaryMin . " min, stall after " . WebhookStallMin . " min"
	if (!RegExMatch(rest, "^send\s+(\S+)$", m))
		return "usage: webhook send <kind> | webhook status"
	kind := m1
	if kind not in start,stop,stall,summary,catch,totem,aquarium,keeper
		return "unknown kind: " . kind
	if (WebhookURL = "")
		return "no webhook URL set"
	; WhEvent skips when the webhook/alerts are off; force them for the test, then restore
	was := [WebhookOn, WebhookOnAlert]
	WebhookOn := 1
	WebhookOnAlert := 1
	WhEvent(kind, "[dev] test message")
	WebhookOn := was[1]
	WebhookOnAlert := was[2]
	return "sent " . kind . " (async" . (kind = "summary" or kind = "stall" ? "; the screen read takes a few seconds" : "") . ")"
}

DevOcr(target) {
	if (target = "")
		return "usage: ocr screen | ocr <image.png>"
	if (target = "screen")
		src := "$p=Join-Path $env:TEMP 'lazyfish_dev_screen.png'; $b=Grab " . A_ScreenWidth . " " . A_ScreenHeight . "; $b.Save($p,[System.Drawing.Imaging.ImageFormat]::Png); $b.Dispose()"
	else if (FileExist(target))
		src := "$p='" . StrReplace(target, "'", "''") . "'"
	else
		return "no such file: " . target
	ps := WhStatsPs() . "`n$ErrorActionPreference='Stop'`n" . src . "`n"
	ps .= "'raw:'; (Read-Ocr $p).Text`n$st=Get-LfStats $p`n'Level: '+$st.Level`n'Money: '+$st.Money`n"
	if (target = "screen")
		ps .= "Remove-Item $p -Force`n"
	sf := A_Temp . "\lazyfish_dev_" . A_TickCount . ".ps1"
	of := sf . ".out"
	FileDelete, %sf%
	FileAppend, % ps, %sf%, UTF-8
	RunWait, %ComSpec% /c powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%sf%" > "%of%" 2>&1, , Hide
	FileRead, out, %of%
	FileDelete, %sf%
	FileDelete, %of%
	return Trim(out, "`r`n ")
}
