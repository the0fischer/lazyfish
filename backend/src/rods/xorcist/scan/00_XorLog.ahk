
; Xorcist trace: <data>\xorcist.log, so a failed run shows which stage stopped (scan, minigame entry, steering, exit).
; Capped at ~200 KB; XorLogT rate-limits a repeating message per key.
XorLog(msg) {
	global DataDir
	if (DataDir = "")
		return
	f := DataDir . "\xorcist.log"
	if (FileExist(f))
		{
		FileGetSize, sz, %f%
		if (sz > 200000)
			FileDelete, %f%
		}
	FileAppend, % A_Hour . ":" . A_Min . ":" . A_Sec . "." . A_MSec . " " . msg . "`n", %f%
}

XorLogT(key, msg, ms := 500) {
	static last := {}
	if (A_TickCount - (last.HasKey(key) ? last[key] : 0) < ms)
		return
	last[key] := A_TickCount
	XorLog(msg)
}

; Rolling dump of what the scanner captured (8 slots, one every 1.5 s) as top-down BMP: <data>\xordump<N>.bmp
XorDump() {
	global DataDir, XorBits, XorW, XorH
	static n := 0, last := 0
	; opt-in: only while a file named xordebug.on exists in the data folder (the dumps are ~8 MB each)
	if (DataDir = "" or !XorBits or A_TickCount - last < 1500 or !FileExist(DataDir . "\xordebug.on"))
		return
	last := A_TickCount
	n := Mod(n, 8) + 1
	sz := XorW * XorH * 4
	f := FileOpen(DataDir . "\xordump" . n . ".bmp", "w")
	if (!f)
		return
	VarSetCapacity(hd, 54, 0)
	NumPut(0x4D42, hd, 0, "UShort"), NumPut(54 + sz, hd, 2, "UInt"), NumPut(54, hd, 10, "UInt"), NumPut(40, hd, 14, "UInt")
	NumPut(XorW, hd, 18, "Int"), NumPut(-XorH, hd, 22, "Int"), NumPut(1, hd, 26, "UShort"), NumPut(32, hd, 28, "UShort"), NumPut(sz, hd, 34, "UInt")
	f.RawWrite(hd, 54)
	f.RawWrite(XorBits + 0, sz)
	f.Close()
}
