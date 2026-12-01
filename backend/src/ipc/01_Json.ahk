Json_Raw(text) {
	return {__raw: text}
}

Json_True() {
	return {__raw: "true"}
}

Json_False() {
	return {__raw: "false"}
}

Json_Bool(v) {
	return v ? Json_True() : Json_False()
}

Json_Parse(s) {
	p := 1
	return JP_Value(s, p)
}

JP_Skip(ByRef s, ByRef p) {
	n := StrLen(s)
	while (p <= n)
		{
		c := SubStr(s, p, 1)
		if (c = " " or c = "`t" or c = "`n" or c = "`r")
			p++
		else
			break
		}
}

JP_Value(ByRef s, ByRef p) {
	JP_Skip(s, p)
	c := SubStr(s, p, 1)
	if (c = "{")
		{
		obj := {}
		p++
		JP_Skip(s, p)
		if (SubStr(s, p, 1) = "}")
			{
			p++
			return obj
			}
		Loop
			{
			JP_Skip(s, p)
			key := JP_String(s, p)
			JP_Skip(s, p)
			p++
			obj[key] := JP_Value(s, p)
			JP_Skip(s, p)
			c2 := SubStr(s, p, 1)
			p++
			if (c2 != ",")
				break
			}
		return obj
		}
	if (c = "[")
		{
		arr := []
		p++
		JP_Skip(s, p)
		if (SubStr(s, p, 1) = "]")
			{
			p++
			return arr
			}
		Loop
			{
			arr.Push(JP_Value(s, p))
			JP_Skip(s, p)
			c2 := SubStr(s, p, 1)
			p++
			if (c2 != ",")
				break
			}
		return arr
		}
	if (c = """")
		return JP_String(s, p)
	if (SubStr(s, p, 4) = "true")
		{
		p += 4
		return 1
		}
	if (SubStr(s, p, 5) = "false")
		{
		p += 5
		return 0
		}
	if (SubStr(s, p, 4) = "null")
		{
		p += 4
		return ""
		}
	if RegExMatch(s, "A)-?\d+(\.\d+)?([eE][+-]?\d+)?", m, p)
		{
		p += StrLen(m)
		return m
		}
	p++
	return ""
}

JP_String(ByRef s, ByRef p) {
	out := ""
	p++
	n := StrLen(s)
	while (p <= n)
		{
		c := SubStr(s, p, 1)
		if (c = """")
			{
			p++
			return out
			}
		if (c = "\")
			{
			p++
			e := SubStr(s, p, 1)
			if (e = "n")
				out .= "`n"
			else if (e = "r")
				out .= "`r"
			else if (e = "t")
				out .= "`t"
			else if (e = "b")
				out .= "`b"
			else if (e = "f")
				out .= "`f"
			else if (e = "u")
				{
				hx := "0x" . SubStr(s, p + 1, 4)
				out .= Chr(hx + 0)
				p += 4
				}
			else
				out .= e
			}
		else
			out .= c
		p++
		}
	return out
}

Json_Dump(v) {
	if (!IsObject(v))
		{
		if (v != "" and RegExMatch(v, "^-?(0|[1-9]\d*)(\.\d+)?$"))
			return v
		return JD_Str(v)
		}
	if (v.HasKey("__raw"))
		return v.__raw
	if (v.MaxIndex() != "")
		{
		out := "["
		for i, x in v
			out .= (i > 1 ? "," : "") . Json_Dump(x)
		return out . "]"
		}
	out := "{"
	first := true
	for k, x in v
		{
		out .= (first ? "" : ",") . JD_Str(k) . ":" . Json_Dump(x)
		first := false
		}
	return out . "}"
}

JD_Str(s) {
	s := StrReplace(s, "\", "\\")
	s := StrReplace(s, """", "\""")
	s := StrReplace(s, "`n", "\n")
	s := StrReplace(s, "`r", "\r")
	s := StrReplace(s, "`t", "\t")
	s := StrReplace(s, "`b", "\b")
	s := StrReplace(s, "`f", "\f")
	return """" . s . """"
}
