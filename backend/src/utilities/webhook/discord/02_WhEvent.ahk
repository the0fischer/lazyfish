
WhEvent(kind, detail := "") {
	global WebhookOn, WebhookURL, WebhookOnAlert, WebhookShot, ActiveProfile
	if (!WebhookOn or WebhookURL = "")
		return
	if (kind = "start")
		j := WhBuildJson("Macro started", "", 16764721, WhCommonFields(), "LazyFish")
	else if (kind = "stop")
		{
		if (!WebhookOnAlert)
			return
		j := WhBuildJson("Macro stopped", "The macro is no longer running.", 15158332, WhCommonFields(), "LazyFish")
		}
	else if (kind = "stall")
		{
		if (!WebhookOnAlert)
			return
		j := WhBuildJson("No fish caught recently", "The macro is running but has not landed a fish for a while.", 16764721, WhCommonFields(), "LazyFish")
		if (WebhookShot)
			{
			cf := WhCommonFields()
			WhSendShot(WhBuildJson("No fish caught recently", "The macro is running but has not landed a fish for a while.", 16764721, cf, "LazyFish", "shot.jpg"), j)
			return
			}
		}
	else if (kind = "summary")
		{
		; always grabs the screen to read level/money; the picture itself is only attached when WebhookShot is on
		j := WhBuildJson("Status report", "", 16764721, WhCommonFields(), "LazyFish")
		cf := WhCommonFields() . "," . WhField("Level", "@@LEVEL@@", true) . "," . WhField("Money", "@@MONEY@@", true)
		if (!WhSendShot(WhBuildJson("Status report", "", 16764721, cf, "LazyFish", WebhookShot ? "shot.jpg" : ""), j, WebhookShot))
			WhSendAsync(j)
		return
		}
	else if (kind = "catch")
		j := WhBuildJson("Fish caught", "", 16764721, WhCommonFields(), "LazyFish")
	else if (kind = "totem")
		j := WhBuildJson("Totem used", detail, 16764721, WhCommonFields(), "LazyFish")
	else if (kind = "aquarium")
		j := WhBuildJson("Aquarium", detail, 16764721, WhCommonFields(), "LazyFish")
	else if (kind = "keeper")
		j := WhBuildJson("Keeperbound recharge", detail, 16764721, WhCommonFields(), "LazyFish")
	else
		return
	WhSendAsync(j)
}
