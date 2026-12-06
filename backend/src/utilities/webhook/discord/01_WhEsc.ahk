
WhEsc(t) {
	t := StrReplace(t, "\", "\\")
	t := StrReplace(t, """", "\""")
	t := StrReplace(t, "`r", "")
	t := StrReplace(t, "`n", "\n")
	t := StrReplace(t, "`t", " ")
	return t
}

WhField(nm, val, inline := true) {
	return "{""name"":""" . WhEsc(nm) . """,""value"":""" . WhEsc(val) . """,""inline"":" . (inline ? "true" : "false") . "}"
}

WhStamp() {
	ts := A_NowUTC
	FormatTime, d, %ts%, yyyy-MM-dd
	FormatTime, t, %ts%, HH:mm:ss
	return d . "T" . t . ".000Z"
}

WhBuildJson(title, desc, color, fieldsJson, footer, img := "") {
	j := "{""username"":""LazyFish"",""embeds"":[{"
	j .= """title"":""" . WhEsc(title) . ""","
	if (desc != "")
		j .= """description"":""" . WhEsc(desc) . ""","
	j .= """color"":" . color . ","
	if (fieldsJson != "")
		j .= """fields"":[" . fieldsJson . "],"
	if (img != "")
		j .= """image"":{""url"":""attachment://" . img . """},"
	j .= """footer"":{""text"":""" . WhEsc(footer) . """},"
	j .= """timestamp"":""" . WhStamp() . """"
	j .= "}]}"
	return j
}

WhPost(json) {
	global WebhookURL
	if (WebhookURL = "" or InStr(WebhookURL, "discord") = 0)
		return false
	try
		{
		req := ComObjCreate("WinHttp.WinHttpRequest.5.1")
		req.SetTimeouts(4000, 4000, 4000, 6000)
		req.Open("POST", WebhookURL, false)
		req.SetRequestHeader("Content-Type", "application/json; charset=utf-8")
		req.Send(json)
		; Discord answers 204 on success, 404 for a deleted/invalid webhook
		return (req.Status >= 200 and req.Status < 300)
		}
	catch e
		return false
}

; Backs the UI's "Send test message": sends regardless of the on/off switch and reports a rejected URL as an error.
; A GET on a webhook URL is answered by Discord (200 valid / 404 gone) without posting anything, so it validates before the async send.
WhCheck() {
	global WebhookURL
	if (InStr(WebhookURL, "discord") = 0)
		return false
	try
		{
		req := ComObjCreate("WinHttp.WinHttpRequest.5.1")
		req.SetTimeouts(4000, 4000, 4000, 6000)
		req.Open("GET", WebhookURL, false)
		req.Send()
		return (req.Status >= 200 and req.Status < 300)
		}
	catch e
		return false
}

WhTest() {
	global WebhookURL, WebhookShot
	if (WebhookURL = "")
		return {type: "error", error: "no webhook URL set"}
	if (!WhCheck())
		return {type: "error", error: "Discord rejected the webhook URL or could not be reached"}
	plain := WhBuildJson("Test message", "LazyFish can reach this webhook.", 16764721, WhCommonFields(), "LazyFish")
	cf := WhCommonFields() . "," . WhField("Level", "@@LEVEL@@", true) . "," . WhField("Money", "@@MONEY@@", true)
	if (!WhSendShot(WhBuildJson("Test message", "LazyFish can reach this webhook.", 16764721, cf, "LazyFish", WebhookShot ? "shot.jpg" : ""), plain, WebhookShot))
		WhPost(plain)
	return {type: "ack", action: "webhook.test"}
}

WhTick:
if (!WebhookOn or WebhookURL = "" or !MacroRunning)
	return
if (WebhookSummaryMin >= 1 and (A_TickCount - WhLastSummary) >= (WebhookSummaryMin * 60000))
	{
	WhLastSummary := A_TickCount
	WhEvent("summary")
	}
if (WebhookOnAlert and !WhStalled and WebhookStallMin >= 1)
	{
	WhRef := WhLastCatchTick ? WhLastCatchTick : WhStartTick
	if (WhRef and (A_TickCount - WhRef) >= (WebhookStallMin * 60000))
		{
		WhStalled := true
		WhEvent("stall")
		}
	}
return


WhSendShot(json, fallback := "", attach := true) {
	global WebhookURL
	if (WebhookURL = "")
		return false
	cu := A_WinDir . "\System32\curl.exe"
	if (!FileExist(cu))
		return WhSendAsync(fallback != "" ? fallback : json)
	stamp := A_TickCount
	jf := A_Temp . "\lazyfish_wh_" . stamp . ".json"
	pf := A_Temp . "\lazyfish_shot_" . stamp . ".jpg"
	nf := A_Temp . "\lazyfish_shot_" . stamp . ".png"
	sf := A_Temp . "\lazyfish_shot_" . stamp . ".ps1"
	FileDelete, %jf%
	FileAppend, % json, %jf%, UTF-8-RAW
	if (!FileExist(jf))
		return false
	ps := WhStatsPs() . "`n"
	ps .= "$ErrorActionPreference='SilentlyContinue'`n"
	ps .= "$J='" . jf . "'; $P='" . pf . "'; $N='" . nf . "'; $S='" . sf . "'; $A=" . (attach ? 1 : 0) . "`n"
	ps .= "$C='" . cu . "'; $U='" . WebhookURL . "'; $K='" . DataDir . "\stats.cache'; $L='?'; $M='?'`n"
	; the level/money HUD is hidden during the minigame, so retry a few times before giving up
	ps .= "for($i=0;$i -lt 5;$i++){`n"
	ps .= "if($i){Start-Sleep 3; $b.Dispose()}`n"
	ps .= "$b=Grab " . A_ScreenWidth . " " . A_ScreenHeight . "`n"
	ps .= "$b.Save($N,[System.Drawing.Imaging.ImageFormat]::Png)`n"
	ps .= "$st=Get-LfStats $N`n"
	ps .= "if($st.Level -ne '?'){$L=$st.Level}; if($st.Money -ne '?'){$M=$st.Money}`n"
	ps .= "if($L -ne '?' -and $M -ne '?'){break}`n"
	ps .= "}`n"
	ps .= "$st=Use-LfCache $L $M $K`n"
	ps .= "$body=[IO.File]::ReadAllText($J).Replace('@@LEVEL@@',$st.Level).Replace('@@MONEY@@',$st.Money)`n"
	ps .= "[IO.File]::WriteAllText($J,$body,(New-Object Text.UTF8Encoding $false))`n"
	ps .= "if($A){`n"
	ps .= "$enc=[System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }`n"
	ps .= "$ep=New-Object System.Drawing.Imaging.EncoderParameters 1`n"
	ps .= "$ep.Param[0]=New-Object System.Drawing.Imaging.EncoderParameter -ArgumentList ([System.Drawing.Imaging.Encoder]::Quality), ([long]75)`n"
	ps .= "$b.Save($P,$enc,$ep)`n"
	ps .= "$ca=@('-s','-m','30','-F',""payload_json=<$J"",'-F',""files[0]=@$P;filename=shot.jpg"",$U)`n"
	ps .= "}else{`n"
	ps .= "$ca=@('-s','-m','30','-H','Content-Type: application/json','--data-binary',""@$J"",$U)`n"
	ps .= "}`n"
	ps .= "$b.Dispose()`n"
	ps .= "& $C @ca`n"
	ps .= "Remove-Item $J,$P,$N,$S -Force -ErrorAction SilentlyContinue`n"
	FileDelete, %sf%
	FileAppend, % ps, %sf%, UTF-8-RAW
	if (!FileExist(sf))
		{
		FileDelete, %jf%
		return false
		}
	Run, powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%sf%", , Hide
	return true
}

WhSendAsync(json) {
	global WebhookURL
	if (WebhookURL = "")
		return false
	tf := A_Temp . "\lazyfish_wh_" . A_TickCount . ".json"
	FileDelete, %tf%
	FileAppend, % json, %tf%, UTF-8-RAW
	if (!FileExist(tf))
		return false
	cu := A_WinDir . "\System32\curl.exe"
	if (FileExist(cu))
		{
		cmd := A_ComSpec . " /c """"" . cu . """ -s -m 15 -H ""Content-Type: application/json"" --data-binary @""" . tf . """ """ . WebhookURL . """ & del """ . tf . """"""
		Run, %cmd%, , Hide
		return true
		}
	WhPost(json)
	FileDelete, %tf%
	return true
}

WhRuntimeText() {
	global WhStartTick
	if (!WhStartTick)
		return "0h 0m"
	ms := A_TickCount - WhStartTick
	tsec := ms // 1000
	th := tsec // 3600
	tm := Mod(tsec, 3600) // 60
	return th . "h " . tm . "m"
}

WhCommonFields() {
	global WhCatches, WhStartTick, ActiveProfile
	global TotemAuto, TotemTime, TotemWeather
	ms := WhStartTick ? (A_TickCount - WhStartTick) : 0
	hrs := (ms > 0) ? (ms / 3600000.0) : 0
	rate := (hrs > 0.01) ? Round(WhCatches / hrs) : 0
	f := WhField("Runtime", WhRuntimeText(), true)
	f .= "," . WhField("Fish", WhCatches . "", true)
	f .= "," . WhField("Per hour", rate . "", true)
	f .= "," . WhField("Profile", ActiveProfile, true)
	if (TotemAuto)
		{
		st := (TotemTime = "" ? "?" : TotemTime)
		st .= " / " . (TotemWeather = "" ? "?" : TotemWeather)
		f .= "," . WhField("Server", st, true)
		}
	return f
}
