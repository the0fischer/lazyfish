IpcStart:
IpcHIn := DllCall("GetStdHandle", "Int", -10, "Ptr")
IpcHOut := DllCall("GetStdHandle", "Int", -11, "Ptr")
IpcBuf := ""
IpcQueue := []
IpcActionName := ""
IpcStatusText := "Idle"
StartStopKeyCtrl := StartStopKey
ReloadKeyCtrl := ReloadKey
ExitKeyCtrl := ExitKey

IpcTypes := {}
for i, f in ProfileFields
	IpcTypes[f[2]] := f[4]

IpcExtra := {}
IpcExtra["ReadThisAccepted"] := {sec: "GUI", key: "ReadThisAccepted", type: "flag"}
IpcExtra["GuiAutoSave"] := {sec: "GUI", key: "AutoSave", type: "flag"}
IpcExtra["WebhookURL"] := {type: "str"}
IpcExtra["WebhookOn"] := {type: "flag"}
IpcExtra["WebhookShot"] := {type: "flag"}
IpcExtra["WebhookSummaryMin"] := {type: "num"}
IpcExtra["WebhookStallMin"] := {type: "num"}
IpcExtra["WebhookOnCatch"] := {type: "flag"}
IpcExtra["WebhookOnAlert"] := {type: "flag"}
IpcExtra["StartStopKeyCtrl"] := {type: "str"}
IpcExtra["ReloadKeyCtrl"] := {type: "str"}
IpcExtra["ExitKeyCtrl"] := {type: "str"}

SetTimer, IpcPoll, 15
IpcSend({type: "ready", version: DFBetaVersion, ipc: 1})
return

IpcPoll:
if (IpcPolling)
	return
IpcPolling := true
IpcPump()
IpcPolling := false
return

IpcRunAction:
act := IpcActionName
IpcActionName := ""
if (act = "start")
	{
	if (!MacroRunning)
		gosub, ToggleMacro
	}
else if (act = "stop")
	{
	if (MacroRunning)
		gosub, ToggleMacro
	}
else if (act = "toggle")
	gosub, ToggleMacro
else if (act = "save")
	{
	gosub, SaveSettings
	IpcSend({type: "saved"})
	}
else if (act = "reload")
	gosub, DoReload
else if (act = "quit")
	gosub, DoExit
return

IpcPump() {
	global IpcHIn, IpcBuf
	if (!IpcHIn or IpcHIn = -1)
		return
	avail := 0
	ok := DllCall("PeekNamedPipe", "Ptr", IpcHIn, "Ptr", 0, "UInt", 0, "Ptr", 0, "UInt*", avail, "Ptr", 0)
	if (!ok)
		{
		ExitApp
		}
	if (avail < 1)
		return
	VarSetCapacity(rb, avail + 1, 0)
	got := 0
	DllCall("ReadFile", "Ptr", IpcHIn, "Ptr", &rb, "UInt", avail, "UInt*", got, "Ptr", 0)
	IpcBuf .= StrGet(&rb, got, "UTF-8")
	while (p := InStr(IpcBuf, "`n"))
		{
		line := Trim(SubStr(IpcBuf, 1, p - 1), "`r ")
		IpcBuf := SubStr(IpcBuf, p + 1)
		if (line != "")
			IpcHandle(line)
		}
}

IpcSend(obj) {
	global IpcHOut
	if (!IpcHOut or IpcHOut = -1)
		return
	s := Json_Dump(obj) . "`n"
	n := StrPut(s, "UTF-8") - 1
	VarSetCapacity(ob, n + 1, 0)
	StrPut(s, &ob, "UTF-8")
	w := 0
	DllCall("WriteFile", "Ptr", IpcHOut, "Ptr", &ob, "UInt", n, "UInt*", w, "Ptr", 0)
}

IpcEvent(type, key := "", val := "") {
	o := {type: type}
	if (key != "")
		o[key] := val
	IpcSend(o)
}

IpcReply(msg, obj) {
	if (msg.HasKey("id"))
		obj.id := msg.id
	IpcSend(obj)
}

IpcHandle(line) {
	global IpcActionName
	msg := Json_Parse(line)
	if (!IsObject(msg))
		return
	t := msg.type
	if (t = "hello")
		IpcReply(msg, {type: "hello", app: "LazyFish", ipc: 1})
	else if (t = "ping")
		IpcReply(msg, {type: "pong"})
	else if (t = "getState")
		IpcReply(msg, IpcState())
	else if (t = "set")
		IpcReply(msg, IpcSet(msg.key, msg.value))
	else if (t = "setMany")
		{
		res := {type: "setMany", errors: {}}
		for k, v in msg.values
			{
			r := IpcSet(k, v)
			if (r.HasKey("error"))
				res.errors[k] := r.error
			}
		IpcReply(msg, res)
		}
	else if (t = "webhook.test")
		IpcReply(msg, WhTest())
	else if (t = "stats.get")
		IpcReply(msg, WhStatsCached())
	else if (t = "profile.select")
		IpcReply(msg, IpcProfileSelect(msg.name))
	else if (t = "start" or t = "stop" or t = "toggle" or t = "save" or t = "reload" or t = "quit")
		{
		IpcActionName := t
		SetTimer, IpcRunAction, -1
		IpcReply(msg, {type: "ack", action: t})
		}
	else
		IpcReply(msg, {type: "error", error: "unknown message type: " . t})
}

IpcState() {
	global ProfileFields, IpcExtra, MacroRunning, ActiveProfile, ProfilesDir, DFBetaVersion
	global StartStopKey, ReloadKey, ExitKey, ReadThisAccepted, GuiAutoSave, IpcStatusText
	vals := {}
	for i, f in ProfileFields
		{
		key := f[2]
		v := IpcGetVar(key)
		if (f[4] = "bool")
			v := Json_Bool(v)
		else if (v = "")
			v := Json_Raw("""""")
		vals[key] := v
		}
	extra := {}
	for k, d in IpcExtra
		{
		v := IpcGetVar(k)
		if (d.type = "flag")
			v := Json_Bool(v = 1)
		else if (v = "")
			v := Json_Raw("""""")
		extra[k] := v
		}
	profs := []
	Loop, Files, %ProfilesDir%\*.ini
		{
		SplitPath, A_LoopFileName, , , , nm
		profs.Push(nm)
		}
	return {type: "state", version: DFBetaVersion, running: Json_Bool(MacroRunning), status: IpcStatusText
		, activeProfile: ActiveProfile, profiles: profs
		, hotkeys: {start: StartStopKey, reload: ReloadKey, stop: ExitKey}
		, settings: vals, app: extra}
}

IpcSet(key, value) {
	global IpcTypes, IpcExtra, GuiAutoSave, SettingsFile
	if (IpcTypes.HasKey(key))
		{
		type := IpcTypes[key]
		isExtra := false
		}
	else if (IpcExtra.HasKey(key))
		{
		type := IpcExtra[key].type
		isExtra := true
		}
	else
		return {type: "error", error: "unknown setting: " . key}
	if (type = "bool" or type = "flag")
		{
		on := (value = 1 or value = "true" or value = "1")
		if (type = "bool")
			IpcSetVar(key, on ? true : false)
		else
			IpcSetVar(key, on ? 1 : 0)
		}
	else if (type = "num")
		{
		if value is not number
			return {type: "error", error: key . " must be a number"}
		IpcSetVar(key, value)
		}
	else
		IpcSetVar(key, key = "WebhookURL" ? Trim(value) : value)
	if (key = "SpecialRod")
		{
		XorLog("set SpecialRod=[" . value . "] now=[" . IpcGetVar("SpecialRod") . "]")
		gosub, SpecialRodPreset
		}
	if (isExtra)
		{
		d := IpcExtra[key]
		if (d.HasKey("sec"))
			{
			w := IpcGetVar(key)
			IniWrite, %w%, %SettingsFile%, % d.sec, % d.key
			}
		}
	else if (type = "controlmode" or type = "specialrod" or type = "remembrancemode" or type = "castmode")
		gosub, RefreshControlModes
	if (GuiAutoSave and !isExtra)
		SetTimer, AutoSaveNow, -1200
	return {type: "set", key: key}
}

IpcProfileSelect(name) {
	global ProfilesDir, ActiveProfile, ActiveProfileFile, SettingsFile
	if (StrLen(name) < 1 or StrLen(name) > 64 or name = "." or name = ".."
		or RegExMatch(name, "[\\/:*?""<>|\x00-\x1F]") or RegExMatch(name, "[. ]$"))
		return {type: "error", error: "invalid profile name"}
	f := ProfilesDir . "\" . name . ".ini"
	if (!FileExist(f))
		return {type: "error", error: "no such profile: " . name}
	ActiveProfile := name
	ActiveProfileFile := f
	IniWrite, %ActiveProfile%, %SettingsFile%, Profiles, ActiveProfile
	gosub, LoadActiveProfile
	return IpcState()
}

IpcGetVar(ipcName) {
	global
	ipcOut := %ipcName%
	return ipcOut
}

IpcSetVar(ipcName, ipcVal) {
	global
	%ipcName% := ipcVal
}
