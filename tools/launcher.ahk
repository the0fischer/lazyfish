#NoTrayIcon
; "LazyFish.exe --dev" opens the backend's dev console
dev := ""
for i, a in A_Args
	if (a = "--dev")
		dev := " --dev"
Run, % """" A_ScriptDir "\packages\LazyFishApp.exe""" dev, % A_ScriptDir "\packages"
