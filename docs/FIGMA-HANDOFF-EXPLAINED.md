# Figma hand-off, explained

What every screen needs: its purpose, every input, every button, and when things are shown, hidden, enabled or
disabled. This is a requirements document for design. It says nothing about how it is built.

How to read the **Allowed** column: the old app only checked "is it a number" (or "is it one of these options"). Where a table lists a bound such as "1 or more" or "0-100", that is a sensible limit for the design to communicate, not something the old app enforced. Design validation messages only for the hard rule (non-numeric = refused) unless you decide to add the bounds.

Terms used below:

- **Field** = one saved setting. "Default" is what a brand-new profile contains.
- **Help (?)** = a small round `?` next to a field. Hovering it shows the help text in a tooltip. Every `?` below lists what the tooltip must say (summarised).
- **Profile setting** = saved per profile. **App setting** = saved once for the whole app.
- **Colour list** = a text field holding one or more hex colours, plus a small swatch showing the first colour. Empty box = swatch shows a dark neutral.
- Numbers: "whole number" fields reject decimals; "decimal" fields allow a dot; anything non-numeric must show an error and not be saved.

---

## 0. Whole-app requirements

### 0.1 Window

- Fixed size 502 x 308 px, not resizable, no maximize. Custom title bar (not the Windows one).
- Title bar contains: small fish icon (left), the title "LazyFish BETA" (centred), and three round buttons on the right: Minimize (green), Maximize (grey, disabled, present only for looks), Close (red). The title bar is the drag handle.
- Closing the window exits the app and stops the macro.
- The taskbar icon is the fish icon.

### 0.2 Top tab strip (page navigation)

Tabs, in order: **READ THIS, General, Cast, Shake, Minigame, Utilities, Profiles**.

- Exactly one tab is selected at a time; the selected tab looks raised and joined to the page below.
- Totem, Aquarium, Keeper and Webhook are **sub-pages of Utilities**, not tabs. While one of them is open, the Utilities tab stays selected.
- First-run lock: until the user ticks the box on READ THIS, every other tab still shows but clicking one returns to READ THIS and shows the lock notice (see 0.6).

### 0.3 Bottom bar (always visible, under every page)

Row 1:
- Label "Profile:" then a **previous** button (`<`), a read-only box with the active profile name, a **next** button (`>`). Previous/next cycle through saved profiles and wrap around; switching loads that profile immediately.
- Label "Status:" then a read-only box that shows what the macro is doing right now.

Row 2:
- **Start (F1)** button. While the macro is running it reads **Stop (F1)**. Pressing it toggles the macro. If the user has not accepted READ THIS it does not start and shows the lock notice instead.
- **Reload (F2)** button: restarts the whole app/backend.
- **Exit (F3)** button: closes the app and stops the macro. (F1 alone starts/stops the macro; F3 is the only key that exits.)
- Right-aligned: version text "v1.2.0", with Discord and GitHub icons to its left (icons are links; destinations to be decided).
- The key shown in each button label is the currently configured hotkey (General page), not a fixed F1/F2/F3.

Status box values: "Idle", "Running", or a short live message such as "Current Task: Casting Rod", "Action: Press Shift", "Waiting for the Roblox window to come back...", "Reclaiming focus - Roblox was not in front". It updates continuously while running and shows "Idle" when stopped.

### 0.4 Hotkeys (work even when the app is not focused)

| Key (default) | Action |
|---|---|
| F1 | Start / stop toggle |
| F2 | Reload |
| F3 | Stop |
| F9 | Open the screen colour picker (see Color Manager) |

### 0.5 Saving behaviour

- Editing a field marks the profile as changed. Nothing is written until the user presses **Save** (Profiles page), unless **Auto-save** is on, in which case it saves about 1 second after the last change.
- Saving keeps one backup so **Undo last save** can restore it.
- If any numeric field holds a non-number, saving is refused and the offending field names are listed in a message.
- After a successful save the Save button briefly reads "Saved" (about 1.5 s), then returns to "Save".

### 0.6 Notices and dialogs the app must be able to show

| When | Message (summary) | Buttons |
|---|---|---|
| Start pressed before READ THIS is accepted | "Read the READ THIS page first, then tick the box under its title to unlock Start and the other tabs." | OK (also jumps to READ THIS) |
| Roblox not found on Start | "Could not find the Roblox game window. Make sure Roblox is running, then try again." | OK |
| Roblox window lost while running | status text only ("Waiting for the Roblox window to come back...") | none |
| Invalid number on Save | "One or more fields contain an invalid number and were not saved:" + list | OK |
| A profile file had bad values on load | "One or more settings in <profile> were invalid and have been reset to defaults:" + list | OK |
| New / Duplicate profile name rejected | "Profile names can't contain \ / : * ? \" < > |" or "A profile named X already exists." | OK |
| Delete profile | "Delete profile X? This can't be undone." | Yes / No |
| Delete Default or the only profile | "The Default profile can't be deleted." / "You can't delete the only remaining profile." | OK |
| Settings code problems | see Profiles page | OK |
| Webhook test | success "Test message sent." / failure "Could not send. Check the URL is a full Discord webhook link and that you are online." / empty URL "Enter a webhook URL first." | OK |
| Keeper position problems | see Keeper page | OK |

### 0.7 Global look and behaviour rules

- All controls look native-classic: glossy rounded buttons (hover and pressed states), checkboxes with a blue tick, dropdowns with a blue arrow block, white text boxes with a thin border.
- Disabled controls are greyed and show no hover.
- Section headings inside a page are bold and underlined; each group of related fields sits in a bordered box.
- Pages taller than the window scroll vertically (mouse wheel) with a slim scrollbar on the right.
- Text boxes holding a colour update their swatch as the user types.

---

## 1. READ THIS

**Purpose:** the user must confirm they set up the game correctly before anything else works.

**Content, top to bottom**

1. Heading "Read this first" (with a warning sign) and the line "These must be set exactly like this before you press Start."
2. A status line that reads either "Unlocked - you can use every tab and Start." (green/neutral) or "Locked - tick the box below to unlock the other tabs and Start." (red).
3. **Unlock box:** one checkbox "I have read all of this and set everything above" and the note "Ticking this unlocks the other tabs and Start. It is remembered."
4. **Fisch settings (Menu)** box, bulleted:
   - Extra Brightness: slider all the way to the right (max)
   - Camera Shake: off
   - Fishing Minigame Shake: slider all the way to the left (0)
   - Show Enchant Info: off
5. **Windows / Roblox** box, bulleted:
   - Run Roblox in fullscreen; if detection fails use windowed fullscreen instead.
   - Windows display scale must be 100% (Settings > System > Display > Scale), then restart the PC.
   - Turn off HDR in Windows; HDR changes the colours the macro looks for.
   - Do not resize, move or un-fullscreen the Roblox window while the macro runs; it is measured once at Start.
   - Set Roblox graphics quality to low, or leave "Auto-lower graphics" ticked on the General page.
6. Up to three reference screenshots below the Fisch settings box (optional images, shown full width when present).

**Inputs / buttons**

| Control | Type | Default | Behaviour |
|---|---|---|---|
| "I have read all of this and set everything above" | Checkbox (app setting) | Off | On: unlocks tabs + Start, remembered across launches, status line flips to Unlocked, and the app jumps to General. Off: re-locks everything. |

No other buttons. The page is the default page until accepted; afterwards the app opens on General.

---

## 2. General

**Purpose:** hotkeys, window behaviour, the automatic game set-up steps, and recovery settings.

### 2.1 Box "Hotkeys & window"

| Label | Input | Default | Allowed | Notes |
|---|---|---|---|---|
| Start/Stop key | Key-capture box (press a key to set) | F1 | any single key or combo | App setting. Updates the Start button label immediately. |
| Reload key | Key-capture box | F2 | same | Updates the Reload button label. |
| Stop key | Key-capture box | F3 | same | Updates the Stop button label. |
| Window always on top | Checkbox | Off | | App setting, applies instantly. |

New requirement (the old app did not check): the three keys should be different from each other; show an error if the same key is chosen twice.

### 2.2 Box "Automatic game set-up" (each row = a checkbox plus its delay)

Column headers: (blank) and "delay ms". Each checkbox turns that step on; the box on the right is how long to wait after the step.


| Label | Input | Default | Allowed | Shown / enabled when | What it is for (help text) |
|---|---|---|---|---|---|
| Auto-lower graphics | Checkbox | On |  |  | Lowers in-game graphics before fishing. |
|   delay (ms) | Number (whole) | 50 | 0 or more |  |  |
| Auto-zoom camera | Checkbox | On |  | **Forced off and disabled while Cast mode = Perfect** | Zooms the camera in. |
|   delay (ms) | Number (whole) | 50 | 0 or more | Same lock as above |  |
| Auto-enable camera mode | Checkbox | On |  | **Forced off and disabled while Auto Totem, Auto Aquarium or Auto Keeperbound is on** (they need the UI visible) | Turns camera mode on. |
|   delay (ms) | Number (whole) | 5 | 0 or more | Same lock as above |  |
| Auto-look down | Checkbox | On |  |  | Looks the camera down. |
|   delay (ms) | Number (whole) | 200 | 0 or more |  |  |
| Auto-blur camera | Checkbox | Off |  |  | Turns camera blur on. |
|   delay (ms) | Number (whole) | 50 | 0 or more |  |  |


When a lock applies, the page should make the reason visible (for example a small note next to the disabled row: "Off while Perfect cast is selected" / "Off while an add-on needs the UI").

### 2.3 Box "Recovery"


| Label | Input | Default | Allowed | Shown / enabled when | What it is for (help text) |
|---|---|---|---|---|---|
| Restart delay (ms) | Number (whole) | 1000 | 0 or more |  | Pause before the macro restarts a cast cycle. |
| Re-equip after N failed casts | Number (whole) | 2 | 1 or more |  | After this many casts in a row that get stuck, the rod is un-equipped and re-equipped. |
| Rod hotbar slot key | Text (one key) + Help (?) | 1 | a single key |  | The hotbar key the fishing rod sits on. Used to unequip/re-equip when a cast gets stuck on the ground. |
| Equipment bag key | Text (one key) + Help (?) | 2 | a single key, may be empty |  | Hotbar key for the equipment bag. If set, the macro switches to it and back to the rod to un-stick a cast; if empty it just presses the rod key twice. |


---

## 3. Cast

**Purpose:** choose how the rod is cast and tune it.

### 3.1 Box "Cast mode"

| Label | Input | Default | Options | Notes |
|---|---|---|---|---|
| Cast mode | Dropdown + Help (?) | Normal | Normal, Perfect | Changing it swaps the lower boxes (below) and applies the Auto-zoom lock on General. |

Help text: **Normal** holds the mouse for a fixed time then lets go (simple, reliable). **Perfect** watches the cast power bar and lets go the instant it fills, for a perfect cast every time; needs the green and white bar colours picked.

### 3.2 When Cast mode = Normal

Box with two numbers:


| Label | Input | Default | Allowed | Shown / enabled when | What it is for (help text) |
|---|---|---|---|---|---|
| Hold rod cast duration (ms) | Number (whole) + Help (?) | 1000 | 1 or more |  | How long the mouse is held to cast. Higher = casts further out, lower = closer in. |
| Wait for bobber delay (ms) | Number (whole) + Help (?) | 1000 | 0 or more |  | How long to wait after casting before looking for the shake button. Raise it if shaking starts before the bobber has landed. |


Box "Quick rules - Normal" (read-only text):
- Casts a fixed distance every time.
- Raise the hold duration to cast further out.
- Raise the bobber delay on laggy servers.
- No colours to calibrate - this always works.

### 3.3 When Cast mode = Perfect


| Label | Input | Default | Allowed | Shown / enabled when | What it is for (help text) |
|---|---|---|---|---|---|
| Green tolerance | Number (whole) + Help (?) | 0 | 0 or more |  | How closely the green marker on the cast bar must match. Higher = more forgiving; too high matches the wrong thing. |
| White tolerance | Number (whole) + Help (?) | 0 | 0 or more |  | How closely the white fill bar must match. Too high matches other white UI. |
| Fail timeout (s) | Number (whole) + Help (?) | 20 | 1 or more |  | How long to wait for a perfect release before giving up and letting go anyway. Stops the macro hanging if the bar is never found. |
| Release timing | Number (decimal, may be negative) + Help (?) | 0 | e.g. -2 to 2, steps of 0.5 |  | Nudges when it lets go. Negative = release earlier (if it releases too late), positive = later (if too early). 0 = default. |
| Wait swings | Number (whole) + Help (?) | 1 | 0 or more |  | How many full up-and-down swings of the white bar to watch before releasing. 1 = steadier but about 0.8 s slower per cast; 0 = release on the first swing. |
| Green bar colour | Colour list + swatch | 0x60AA4A | One or more hex colours like 0x434B5B, comma-separated. Empty allowed only where noted. |  | Colour of the green marker; picked with the Color Manager. |
| White bar colour | Colour list + swatch | 0xFFFEF3 | One or more hex colours like 0x434B5B, comma-separated. Empty allowed only where noted. |  | Colour of the white fill; picked with the Color Manager. |


Button: **Color Manager (F9)** - opens the Color Manager (section 6) at the cast-bar colours.

Box "Quick rules - Perfect" (read-only text):
- Releases too late? Lower Release timing by 0.5.
- Releases too early? Raise it by 0.5.
- Never releases at all? Re-pick the green and white colours in the Color Manager, or raise the tolerances.
- Falls back to a normal cast if the bar is never found, so a bad calibration cannot hang it.

---

## 4. Shake

**Purpose:** how the macro handles the shake (reel-in prompt) part of fishing.

### 4.1 Box "Mode"


| Label | Input | Default | Allowed | Shown / enabled when | What it is for (help text) |
|---|---|---|---|---|---|
| Shake mode | Dropdown | Navigation | Navigation, Disabled |  | Navigation = press the in-game navigation key to hit the shake button. Disabled = the macro does not shake. |
| In-game navigation key | Text (one key) | \ | a single key |  | The key that selects the shake button in Fisch. |


### 4.2 Box "Search area" (limits where the macro looks, as % of the Roblox window)


| Label | Input | Default | Allowed | Shown / enabled when | What it is for (help text) |
|---|---|---|---|---|---|
| Navigation failsafe (s) | Number (whole) | 30 | 1 or more |  | Give up shaking after this many seconds. |
| Navigation spam delay (ms) | Number (whole) | 10 | 0 or more |  | Pause between navigation key presses. |
| Search area left (%) | Number (whole) | 21 | 0-100, less than right |  |  |
| Search area right (%) | Number (whole) | 79 | 0-100, more than left |  |  |
| Search area top (%) | Number (whole) | 25 | 0-100, less than bottom |  |  |
| Search area bottom (%) | Number (whole) | 88 | 0-100, more than top |  |  |


Nice-to-have for design: a small preview rectangle showing the search area as a box inside a miniature game window.

---

## 5. Minigame

**Purpose:** tell the macro how to read and steer the reeling bar, per rod.

The page has **two views**, switched by two wide buttons at the top: **Setup** (default) and **Color Manager** (section 6). The selected one looks pressed/disabled. The Setup view is a vertical stack of boxes; **which boxes are visible depends on the Detection mode and the Special rod** (see 5.1).

### 5.1 Box "Detection" (always visible, always first)

| Label | Input | Default | Options | Notes |
|---|---|---|---|---|
| Detection mode | Dropdown + Help (?) | Precision | Manual, Precision, Lines | Changing it re-shows/hides boxes below. |
| Special rod (use default skin) | Dropdown + Help (?) | None | None, Pinions Aria, Requiem, Darkheart, Bellona's Waraxe, Dreambreaker, Tranquility, Noiseform, Verdant Oath, Lullaby, Castbound, Remembrance, MiguRod, Halibut Harpoon, Splitbranch Twig, Tryhard Rod, Stellarwave Melody, Black Fairy, Recordbreaker | Choosing a rod automatically sets the Detection mode and loads that rod's recommended colours/tuning (see 5.2). |

Help (Detection mode): **Precision** looks at the bar every frame and tracks how fast the fish is moving, so it aims where the fish is going; almost no tuning needed. **Lines** reads the bar's edges instead of matching colours, so colours don't need picking. **Manual** is the older steering with many tuning numbers.
Help (Special rod): extra behaviour for rods with their own mechanics; always use the **default rod skin** because other skins change how the bar looks and break detection. Includes one-line notes for Splitbranch Twig (clicks one of two fish when asked) and Stellarwave Melody (clicks zodiac signs).

**Automatic mode choice when a rod is picked:** Requiem, Darkheart, Lullaby, Verdant Oath, Black Fairy -> Lines. Remembrance -> its own mode with Lines. MiguRod, Halibut Harpoon, Tryhard Rod and similar -> Precision. The user can still change the mode afterwards.

### 5.2 Which boxes show (the visibility rules)

Always shown, in this order: Detection, then whichever of the blocks below apply, then Steering, Bar behaviour, Quick rules, Detection check.

| Box | Shown when |
|---|---|
| Colours | Special rod is not Pinions Aria, not Tryhard Rod, not Stellarwave Melody, **and** (Detection mode is not Lines **or** the rod is Remembrance) |
| Notes | Special rod = Pinions Aria (replaces Colours) |
| Halibut Harpoon | rod = Halibut Harpoon |
| Remembrance | rod = Remembrance |
| Stellarwave | rod = Stellarwave Melody (also shows the Stellarwave colours box) |
| Tryhard colours | rod = Tryhard Rod |
| Castbound colours | rod = Castbound |
| Requiem reel | rod = Requiem |
| Black Fairy key timing | rod = Black Fairy |
| Recordbreaker key timing | rod = Recordbreaker |
| Manual steering + Manual quick rules | Detection mode = Manual |
| Precision steering + Precision quick rules | Detection mode is Precision or Lines |
| Bar behaviour, Detection check | always |

### 5.3 Box "Colours"


| Label | Input | Default | Allowed | Shown / enabled when | What it is for (help text) |
|---|---|---|---|---|---|
| Fish line colour | Colour list + swatch | 0x434B5B | One or more hex colours like 0x434B5B, comma-separated. Empty allowed only where noted. |  | The thin marker that slides along the bar. |
| Bar left-end colour | Colour list + swatch | 0xF1F1F1 | One or more hex colours like 0x434B5B, comma-separated. Empty allowed only where noted. |  | Left end of the reeling bar. Each entry is a LIST: if the bar changes shade as it fills, add every shade its left end takes. |
| Bar right-end colour | Colour list + swatch | 0xF1F1F1 | One or more hex colours like 0x434B5B, comma-separated. Empty allowed only where noted. |  | Right end of the bar; same idea as left. |
| Bar arrow colour | Colour list + swatch | 0x848587 | One or more hex colours like 0x434B5B, comma-separated. Empty allowed only where noted. |  | The small arrow drawn inside the bar. |
| Bar colour tolerance | Number (whole) + Help (?) | 3 | 0 or more |  | How closely picked colours must match. Higher = more forgiving; too high matches the wrong thing. Better to add another shade in the Color Manager than to widen this. |
| Fish line tolerance | Number (whole) + Help (?) | 3 | 0 or more |  | How closely a pixel must match the fish-line colour. Raise it if the minigame is never detected; too high mistakes scenery for the fish. |
| Arrow tolerance | Number (whole) + Help (?) | 3 | 0 or more |  | How closely the arrow's colour must match. Higher helps if the rod shifts hue or the screen shakes. |


Buttons in this box:
- **Color Manager (F9)** with the note "Every entry holds a LIST - add each shade." - opens the Color Manager.
- **Restore defaults** with the note "Resets Setup and every Color Manager colour." - asks nothing. It resets every Minigame setting, every rod-specific setting (extra colours, Stellarwave, Halibut, Black Fairy, Recordbreaker...), the fish-line tolerance and the two cast-bar colours of the active profile back to their defaults. Other pages are untouched.

### 5.4 Box "Notes" (Pinions Aria only)


| Label | Input | Default | Allowed | Shown / enabled when | What it is for (help text) |
|---|---|---|---|---|---|
| Note colour | Colour list + swatch | 0xB2CFFF | One or more hex colours like 0x434B5B, comma-separated. Empty allowed only where noted. |  | Colour of the falling notes. |
| Note tolerance | Number (whole) + Help (?) | 15 | 0-25 (capped at 25) |  | Leave at 15. Pink note line missing while notes fall: raise to 18-22. Fish icon getting marked as a note: lower to 10-12. |
| Note priority | Number (whole) + Help (?) | 100 | 0-100 |  | Leave at 100. 0 = ignore notes. Lower to 80 or 60 if fish are lost while the bar is off chasing a note. |
| Resonance hand-off (px) | Number (whole) + Help (?) | 50 | 0 or more |  | Resonance state only. Pixels before a note lands to start moving to the next one. 0 = never leave early. |


Button **Color Manager (F9)** with the note "Notes are hunted across the Shake search area."

### 5.5 Rod-specific boxes

**Halibut Harpoon** - one checkbox:

| Label | Input | Default | Allowed | Shown / enabled when | What it is for (help text) |
|---|---|---|---|---|---|
| Play minigame | Checkbox + Help (?) | On |  |  | On = the bar goes for the exclamation mark when it appears (harpoon minigame). Off = the bar stays on the fish line and ignores the mark. |


**Remembrance** - heading "REMEMBRANCE":

| Label | Input | Default | Allowed | Shown / enabled when | What it is for (help text) |
|---|---|---|---|---|---|
| Rod state | Dropdown + Help (?) | Living | Living, Departed |  | Which state the rod is in. Both put a second black fish line on the bar. Living: sitting on both lines pauses progress. Departed: sitting on both loses progress, so the bar keeps clear of the black line. |


Note under it: "Switching state re-fills the bar colours - they differ between the two."

**Stellarwave Melody** - three checkboxes:

| Label | Input | Default | Allowed | Shown / enabled when | What it is for (help text) |
|---|---|---|---|---|---|
| Click the signs | Checkbox + Help (?) | On |  |  | On = clicks the zodiac signs on the bar in the order shown above it while still reeling. Off = only reels. |
| Fast sign clicks | Checkbox + Help (?) | Off |  |  | On = clicks each sign as soon as it appears with a shorter click. Off = waits until each sign is fully drawn. Turning it on/off also reloads the rod preset. |
| Retry failed clicks | Checkbox + Help (?) | Off |  |  | On = keeps trying a sign whose click did not go through (up to 3 more times) and clicks a sign that does not look like the expected one. Off = fewer retries. |


**Stellarwave colours** (heading "STELLARWAVE COLORS - ONLY IF THE BAR OR FISH IS NOT PICKED UP"; sub-note "Filled in with the rod's own colours. Empty a box to go back to its normal colour."). Each colour has a tolerance row beneath it:

| Label | Input | Default | Allowed | Shown / enabled when | What it is for (help text) |
|---|---|---|---|---|---|
| Bar colour | Colour list + swatch | 0x55446D | One or more hex colours like 0x434B5B, comma-separated. Empty allowed only where noted. |  | The thin dark purple frame around the bar (not the colourful inside). Normal colour 0x55446D. |
| Bar tolerance | Number (whole) + Help (?) | 26 | 0 or more |  | How closely a pixel must match. Leave at the default. |
| Fish colour | Colour list + swatch | 0xAFDAE8 | One or more hex colours like 0x434B5B, comma-separated. Empty allowed only where noted. |  | The light-blue line of the fish. Normal colour 0xAFDAE8. |
| Fish tolerance | Number (whole) + Help (?) | 22 | 0 or more |  |  |
| Fish head colour | Colour list + swatch | 0xFFFFFF | One or more hex colours like 0x434B5B, comma-separated. Empty allowed only where noted. |  | The white note head just above the bar. Normal colour 0xFFFFFF. |
| Fish head tolerance | Number (whole) + Help (?) | 30 | 0 or more |  |  |


Button **Color Manager (F9)** with the note "Pick from screen, then click that part in game."

**Tryhard Rod colours** (heading "EXTRA COLORS - ONLY IF THE BAR OR FISH IS NOT PICKED UP"; sub-note "Empty = the rod's own detection, exactly as before. These are added on top of it."):

| Label | Input | Default | Allowed | Shown / enabled when | What it is for (help text) |
|---|---|---|---|---|---|
| Extra bar colours | Colour list + swatch | (empty) | One or more hex colours like 0x434B5B, comma-separated. Empty allowed only where noted. | May be empty | Click the bar while the fish is inside it (bright red) and while it is outside (dark red). Placeholder: e.g. 0x9E0406, 0x37080C. |
| Bar tolerance | Number (whole) + Help (?) | 20 | 0 or more |  | Leave at the default. |
| Extra fish colours | Colour list + swatch | (empty) | One or more hex colours like 0x434B5B, comma-separated. Empty allowed only where noted. | May be empty | Click the dark marker that sticks out above the bar. Placeholder: e.g. 0x30070C. |
| Fish tolerance | Number (whole) + Help (?) | 14 | 0 or more |  |  |
| Extra track colours | Colour list + swatch | (empty) | One or more hex colours like 0x434B5B, comma-separated. Empty allowed only where noted. | May be empty | Only if the bar is still not found: click the dark red track beside the bar. Placeholder: e.g. 0x1F121A. |
| Track tolerance | Number (whole) + Help (?) | 20 | 0 or more |  |  |


**Castbound colours** (same layout and sub-note; heading "...ONLY IF THE BAR OR SWORD IS NOT PICKED UP"):

| Label | Input | Default | Allowed | Shown / enabled when | What it is for (help text) |
|---|---|---|---|---|---|
| Extra track colours | Colour list + swatch | (empty) | One or more hex colours like 0x434B5B, comma-separated. Empty allowed only where noted. | May be empty | Pick this first. Click the purple track the bar slides on; add a click where it runs over bright scenery too. |
| Track tolerance | Number (whole) + Help (?) | 20 | 0 or more |  |  |
| Extra sword colours | Colour list + swatch | 0x5522A3 | One or more hex colours like 0x434B5B, comma-separated. Empty allowed only where noted. |  | 0x5522A3 is the normal sword colour and changes nothing on its own. Add your own picks after it: click the purple sword marker the bar chases. |
| Sword tolerance | Number (whole) + Help (?) | 20 | 0 or more |  |  |
| Extra bar colours | Colour list + swatch | (empty) | One or more hex colours like 0x434B5B, comma-separated. Empty allowed only where noted. | May be empty | Only helps if the bar looks very dark on your screen. Click the bar. |
| Bar tolerance | Number (whole) + Help (?) | 20 | 0 or more |  |  |


Each of these colour boxes also has the **Color Manager (F9)** button.

**Requiem reel:**

| Label | Input | Default | Allowed | Shown / enabled when | What it is for (help text) |
|---|---|---|---|---|---|
| Min hold (ms) | Number (whole) + Help (?) | 200 | 0 or more |  | Once the mouse is pressed it will not release for at least this long. Raise it if the reel keeps snapping; too high is sluggish. |
| Min release (ms) | Number (whole) + Help (?) | 200 | 0 or more |  | Once released it will not press again for at least this long. |


**Black Fairy / Recordbreaker** (one row each, own box):

| Label | Input | Default | Allowed | Shown / enabled when | What it is for (help text) |
|---|---|---|---|---|---|
| Key timing (ms) - Black Fairy | Number (whole, may be negative) + Help (?) | 0 |  | rod = Black Fairy | Presses this many ms earlier. Raise it if the needle stops after the star, lower it if it stops before. |
| Key timing (ms) - Recordbreaker | Number (whole, may be negative) + Help (?) | 0 |  | rod = Recordbreaker | Same idea; relative to the yellow part. |


### 5.6 Box "Manual steering" (Detection mode = Manual)

Heading "MANUAL STEERING" with a warning line "Wrong values break tracking. Hover a ? to learn more." Ten decimal fields, each with Help (?):

| Label | Input | Default | Allowed | Shown / enabled when | What it is for (help text) |
|---|---|---|---|---|---|
| Stable Right Multiplier | Number (decimal) + Help (?) | 2.1 | positive number | Detection mode = Manual | Gas pedal for moving right. Too high = shoots past the fish, too low = never catches up. |
| Stable Right Division | Number (decimal) + Help (?) | 1.4 | positive number | Detection mode = Manual | Brakes after moving right. Bigger = weaker brakes (slides past); smaller = stronger (stops early). Works backwards. |
| Stable Left Multiplier | Number (decimal) + Help (?) | 1.1 | positive number | Detection mode = Manual | Gas pedal for moving left. |
| Stable Left Division | Number (decimal) + Help (?) | 1.0 | positive number | Detection mode = Manual | Brakes after moving left. |
| Unstable Right Multiplier | Number (decimal) + Help (?) | 2.4 | positive number | Detection mode = Manual | Gas pedal for right, used only when the macro cannot see the bar and is guessing. |
| Unstable Right Division | Number (decimal) + Help (?) | 1.5 | positive number | Detection mode = Manual | Brakes for the guessing right move. |
| Unstable Left Multiplier | Number (decimal) + Help (?) | 1.3 | positive number | Detection mode = Manual | Gas pedal for left while guessing. |
| Unstable Left Division | Number (decimal) + Help (?) | 1.1 | positive number | Detection mode = Manual | Brakes for the guessing left move. |
| Right Ankle Break Multiplier | Number (decimal) + Help (?) | 1 | positive number | Detection mode = Manual | Tiny pause before turning round to go right. Too high = smooth but slow; too low = jittery. |
| Left Ankle Break Multiplier | Number (decimal) + Help (?) | 0.9 | positive number | Detection mode = Manual | Tiny pause before turning round to go left. |


Box "Quick rules - Manual" (read-only): Right values should be higher than left values. Unstable values higher than stable. Keep every Division between 1.0 and 1.5. Overshoots the fish? Lower the multiplier. Too slow to catch up? Raise it. Change one value at a time, by about 15%.

### 5.7 Box "Precision steering" (Detection mode = Precision or Lines)

Heading "PRECISION STEERING". Four decimal fields with Help (?):

| Label | Input | Default | Allowed | Shown / enabled when | What it is for (help text) |
|---|---|---|---|---|---|
| Kp | Number (decimal) + Help (?) | 0.5 | safe range 0.3-0.8 | Precision / Lines | How hard it steers based on distance from the fish. Too high = overshoots and wobbles; too low = drifts. |
| Kd | Number (decimal) + Help (?) | 0.3 |  | Precision / Lines | How hard it steers based on speed (the most important value). Too high = sluggish; too low = oscillates. |
| Velocity Smoothing | Number (decimal) + Help (?) | 0.2 | 0-1 | Precision / Lines | How much it trusts the newest speed reading (0.2 = 20% new). Higher reacts faster but jitters. |
| Stopping Distance | Number (decimal) + Help (?) | 3.0 | positive | Precision / Lines | How early it starts braking. Too high = crawls; too low = sails past. |


Box "Quick rules - Precision / Lines" (read-only): try the defaults first; wobbles on the fish? raise Kd; slow to catch a fish that bolts? raise Kp; sails past? raise Stopping Distance; crawls? lower it; Kd matters most, Kp near 0.5 and Kd near 0.3 is a good start; change one value at a time by about 0.1.

### 5.8 Box "Bar behaviour" (always)


| Label | Input | Default | Allowed | Shown / enabled when | What it is for (help text) |
|---|---|---|---|---|---|
| Minigame failsafe (s) | Number (whole) + Help (?) | 60 | 1 or more |  | Max seconds for one minigame including waiting for the bar. If exceeded the macro re-equips the rod and starts a fresh cast. |
| Stabilizer clicks | Number (whole) + Help (?) | 10 | 1 or more |  | Rapid clicks after each move to hold the bar still. Higher = steadier; lower = reacts faster. |
| Side bar ratio | Number (decimal) + Help (?) | 0.8 | 0-1 |  | How far in from the edges the amber markers sit. |
| Side wait multiplier | Number (decimal) + Help (?) | 4.5 | positive |  | How long it waits at the far edges before coming back. |


### 5.9 Box "Detection check" (always, last)

- Button **Test detection** (becomes **Stop test** while running). Beside it a live output line.
- Output line shows: "Stop the macro first - the test needs the capture to itself." if the macro is running; "Test stopped." after stopping; otherwise live text about what the macro currently picks up (fish, bar, arrow...), refreshed about four times a second.
- Caption: "Press Test, then cast your rod and play a minigame to see what it picks up."

### 5.10 Fields that exist in a profile but had no control in the old app (decide whether to expose)

Lullaby tuning: LullRadiusPct, LullPivotUp, LullLightLum, LullArmDelta, LullTrigPct, LullClearMs, LullMinDeg. Notes: NoteRegionHeight. MiguRod: ManiaLead. Rods: HalibutPlayMinigame is exposed; none of the others above are.

---

## 6. Color Manager (second view of the Minigame page, also opened from every "Color Manager (F9)" button)

**Purpose:** pick, review and edit the colour lists the macro matches against.

Layout: a left column of targets and a right panel for the selected target.

**Left column "COLOR"** - a vertical list of targets; click one to select it (selected one highlighted). Targets shown depend on the current rod and cast mode:

| Target | Used for | Hint shown |
|---|---|---|
| Fish line | the sliding marker | "The thin marker that slides along the bar - the fish you are chasing." |
| Bar - left end | left end of bar | "The LEFT end of the reeling bar. Add every shade it takes if the bar changes colour as it fills." |
| Bar - right end | right end | same for right |
| Bar arrow | arrow inside bar | "The small arrow drawn inside the reeling bar." |
| Falling note | Pinions Aria notes | "A falling note. Pinions Aria only." |
| Cast bar - green | Perfect cast green marker | "The green perfect-cast marker on the cast power bar." |
| Cast bar - white | Perfect cast white fill | "The white fill of the cast power bar." |
| Tryhard bar / fish / track | Tryhard Rod extras | rod hints (see 5.5) |
| Castbound bar / sword / track | Castbound extras | rod hints |
| Stellarwave bar / fish / fish head | Stellarwave Melody | rod hints |

Buttons under the list:
- **Pick from screen (F9)** - starts the screen picker (6.1) for the selected target; each click adds a colour to that target's list.
- **Type a hex value** - asks for a colour typed as 0xRRGGBB (also accepts plain 6 hex digits or a decimal number up to 16777215); invalid input shows "That is not a hex color. Use six hex digits, like 0xF1F1F1."
- **Clear this list** - empties the selected target's list.

**Right panel**
- Title = the selected target name; below it the hint text.
- A list of up to **9 rows**; each row shows a colour swatch, the hex value, and a delete (x) button that removes that one colour.
- When the list is empty: "Nothing picked for this one yet. Use "Pick from screen" and click the colour in game."
- For Bar left-end and Bar right-end only: button **Copy to the other end** (copies this list to the opposite end).

### 6.1 Screen picker (opened by F9 or the Pick button)

A full-screen overlay (outside the app window) that freezes the screen so the user can click a pixel in the game:
- A magnifier ("loupe") follows the mouse showing a zoomed area with the centre pixel marked and its hex value.
- Bottom hint line: "Click the colour in game - number keys switch" and "Right-click or Esc to finish".
- Number keys switch which target is being picked.
- Each left-click adds that pixel's colour to the target's list (duplicates ignored, up to 9).
- Right-click or Esc ends picking and returns to the app, showing the updated lists.

---

## 7. Utilities (hub)

**Purpose:** switch optional add-ons on/off and open their settings.

- Title "Fishing Utilities", subtitle "Extras that run alongside fishing. Turn one on and open it to set it up."
- Four rows, each a bordered box containing: the add-on name (bold), a checkbox **On**, and a button **Open**.

| Row | On checkbox controls | Open goes to |
|---|---|---|
| Auto Totem | Auto Totem on/off | Totem |
| Auto Aquarium | Auto Aquarium on/off | Aquarium |
| Auto Keeperbound Recharge | Keeper on/off | Keeper |
| Discord Webhook | Webhook on/off | Webhook |

- The **On** checkbox here and the **On** checkbox at the top of each add-on page are the same setting and must always agree.
- On every add-on page, when its **On** checkbox is off only the header box is shown; the settings boxes below it are hidden until it is switched on.
- Turning Totem, Aquarium or Keeper on forces Auto-enable camera mode off on the General page.
- Footer notes: "More add-ons will appear here as they are added. Auto Totem only works in a private server. Totem and Aquarium both turn camera mode off - it hides the UI they read."

Every add-on page shares the same header: a back link **"< Fishing Add-ons"** (returns to this hub), a box with the add-on name, an **On** checkbox, and a **Hide** button (also returns to the hub).

---

## 8. Totem

**Purpose:** automatically pop totems to reach a wanted day/night/weather event. Private servers only.

Header as above (name "Auto Totem", On, Hide).

### 8.1 Box "Target events" and timing


| Label | Input | Default | Allowed | Shown / enabled when | What it is for (help text) |
|---|---|---|---|---|---|
| Share Totem settings across all profiles | Checkbox + Help (?) |  |  |  | On = one set of Totem settings shared by every profile. Off = each profile keeps its own. (App setting.) |
| Target Event 1 | Dropdown | Aurora | None, Day, Night, Clearcast, Aurora, Starfall, Eclipse, Tempest, Windset, Smokescreen, Shiny, Sparkling, Mutation |  | First event to chase. |
| Target Event 2 | Dropdown | None | same list |  | Second choice. |
| Target Event 3 | Dropdown | None | same list |  | Third choice. |
| Check every (s) | Number (whole) | 20 | 1 or more |  | How often the macro reads the current time and weather. |
| Pop delay (ms) | Number (whole) | 2500 | 0 or more |  | Pause between the steps of popping a totem. |


Selecting the same event twice should be prevented or cleaned up (the old app silently cleans duplicates).

### 8.2 Box "Hotbar keys" (one text box per totem; a row is only meaningful for totems used by the selected events)


| Label | Input | Default | Allowed | Shown / enabled when | What it is for (help text) |
|---|---|---|---|---|---|
| Sundial (day/night) | Text (up to 6 characters) | (empty) | a hotbar key or key combo |  | Hotbar key that totem sits on. |
| Clearcast (clears weather) | Text (up to 6 characters) | (empty) | a hotbar key or key combo |  | Hotbar key that totem sits on. |
| Tempest (Rain) | Text (up to 6 characters) | (empty) | a hotbar key or key combo |  | Hotbar key that totem sits on. |
| Windset (Windy) | Text (up to 6 characters) | (empty) | a hotbar key or key combo |  | Hotbar key that totem sits on. |
| Smokescreen (Foggy) | Text (up to 6 characters) | (empty) | a hotbar key or key combo |  | Hotbar key that totem sits on. |
| Eclipse | Text (up to 6 characters) | (empty) | a hotbar key or key combo |  | Hotbar key that totem sits on. |
| Aurora | Text (up to 6 characters) | (empty) | a hotbar key or key combo |  | Hotbar key that totem sits on. |
| Starfall | Text (up to 6 characters) | (empty) | a hotbar key or key combo |  | Hotbar key that totem sits on. |
| Shiny | Text (up to 6 characters) | (empty) | a hotbar key or key combo |  | Hotbar key that totem sits on. |
| Sparkling | Text (up to 6 characters) | (empty) | a hotbar key or key combo |  | Hotbar key that totem sits on. |
| Mutation | Text (up to 6 characters) | (empty) | a hotbar key or key combo |  | Hotbar key that totem sits on. |


### 8.3 Box "Status" (read-only, live, refreshed about once a second while the page is open)

- Off: "Auto Totem is off."
- Before the first reading: "Waiting for the first check..."
- Otherwise: "Time: <day/night/?>   Weather: <weather/?>" plus any detected events, and a second line with "Unknown icon = ..." and cooldown info when relevant.
- Footnote: "Private servers only - totems cannot be used in public ones. Camera mode hides the weather icons, so it stays off while Auto Totem is on."

---

## 9. Aquarium

**Purpose:** periodically open the Aquariums menu, buy fish food and use it, then go back to fishing.

Header (name "Auto Aquarium", On, Hide).


| Label | Input | Default | Allowed | Shown / enabled when | What it is for (help text) |
|---|---|---|---|---|---|
| Run every (minutes) | Number (whole) + Help (?) | 63 | 1 or more |  | How long to fish between aquarium trips. Fish food lasts one hour, so 60 keeps it always active. |
| Cards per trip | Number (whole) + Help (?) | 12 | 10 or more (smaller values are treated as 10) |  | Safety cap on how many cards are pressed in one trip. The row holds owned foods first and then the shop; the sweep stops on its own at the end of the row. |
| Buy limit per trip | Number (whole) + Help (?) | 8 | 0 or more |  | Most Buy buttons pressed in one trip. Every card is pressed once, so keep it above the number of foods on sale; it only stops a runaway from spending. |
| Step delay (ms) | Number (whole) + Help (?) | 320 | 0 or more |  | Pause after each click so the button can change from Buy to Use. |
| Menu delay (ms) | Number (whole) + Help (?) | 1500 | 0 or more |  | Pause after opening or closing the Aquariums menu. Raise it if the panel is slow to appear. |
| Scroll sweep (notches) | Number (whole) + Help (?) | 14 | 1 or more |  | Wheel notches per nudge when winding the row back to the start; it keeps nudging until the row stops moving. |


Live status line (read-only, about once a second): "Off." / "Waiting for the macro to start." / "Next trip: on the next cast." / "Next trip in 12m 30s." / "Running now - <step>..." followed by "Last trip: <result>." when known.

Footnote: "Presses Aquariums at the top of the screen, buys each fish food and uses it, then closes the menu and carries on fishing. It only runs between casts, never during a minigame. Camera mode is forced off."

---

## 10. Keeper (Auto Keeperbound Recharge)

**Purpose:** re-enchant a Keeperbound rod every N catches.

Header (name "Auto Keeperbound Recharge", On, Hide).

Two always-visible warnings in their own box: "Requires the ENCHANT ANYWHERE gamepass - without it this does nothing." and "You MUST manually recharge ONCE before starting the macro."


| Label | Input | Default | Allowed | Shown / enabled when | What it is for (help text) |
|---|---|---|---|---|---|
| Every (catches) | Number (whole) + Help (?) | 20 | 1 or more |  | Catches between recharges. A Keeperbound rod loses about 0.2% power per catch, so 50 catches is roughly 10% lost. |
| Recharges per trip | Number (whole) + Help (?) | 1 | 1 or more |  | How many times to enchant in one visit; each refills about 5%. |
| Relic hotbar key | Text (one key) + Help (?) | (empty) | a hotbar number | Required: with it empty the add-on stays idle ("Set a relic hotbar key to enable.") | The hotbar slot the Enchant Relic sits on. |
| Inventory key | Text (one key) + Help (?) | g | a single key |  | Key that opens the inventory (G in Fisch). |
| Between relics (ms) | Number (whole) + Help (?) | 2000 | 0 or more |  | Pause between one enchant and the next; too quick and only the first registers. Keep about 2000. |
| Step delay (ms) | Number (whole) + Help (?) | 100 | 0 or more |  | Pause after each click. |
| Menu delay (ms) | Number (whole) + Help (?) | 100 | 0 or more |  | Pause after opening or closing the inventory. |


### Box "Button positions"

Two rows, each: a label, a read-only value, a **Set** button and a **Clear** button.

| Row | Value text | Set | Clear |
|---|---|---|---|
| Enchant Rod | "set to X, Y" or "not set - found by looking" | Starts position picking for the Enchant Rod button | Resets to not set |
| Confirm | same | Starts position picking for the Confirm button | Resets to not set |

**Position picking flow:** the app window steps out of the way; a tooltip follows the mouse saying `Press U over the "Enchant Rod" button (open your inventory first)  -  Esc to cancel` (or the Confirm equivalent: "press Enchant Rod first"). Pressing **U** saves the mouse position relative to the Roblox window; **Esc** cancels. Then the app returns to this page.
Errors: "Could not find the Roblox window, so that position cannot be saved. Start Roblox first, then set the positions again." and "That spot is outside the Roblox window, so it was not saved." (with the window size and the picked point).

Live status line (read-only): "Off." / "Set a relic hotbar key to enable." / "Waiting for the macro to start." / "N more catches until the next recharge." / "Running now - <step>..." plus "Last: <result>."

---

## 11. Webhook (Discord)

**Purpose:** send status messages to a Discord channel.

Header (name "Discord Webhook", On, Hide).


| Label | Input | Default | Allowed | Notes |
|---|---|---|---|---|
| Webhook URL | Wide text box | (empty) | a full Discord webhook URL | Shown in its own box; consider masking the value. |
| Status report every (min) | Number (whole) | 10 | 1 or more | Interval for the periodic report. |
| Alert if no catch for (min) | Number (whole) | 10 | 1 or more | Sends a stall alert when nothing is caught this long. |
| Send alerts (stopped, stalled, re-equip) | Checkbox | Off | | |
| Send a message for every catch | Checkbox | Off | | |
| Attach a screenshot to status reports | Checkbox | Off | | Caption: "Captures the whole screen. It shows your username, level and cash, and is deleted right after it is sent." |

Button **Send test message** - sends "LazyFish connected - If you can read this, the webhook is working." to the URL; shows the success/failure/empty-URL messages from section 0.6.

All of these are app settings (not per profile).

---

## 12. Profiles

**Purpose:** manage profiles, share minigame settings, and save.

### 12.1 Box "Profile"

| Control | Type | Behaviour |
|---|---|---|
| Active profile | Dropdown listing every saved profile | Selecting one loads it immediately and updates the bottom bar profile box. |
| **New** | Button | Asks for a name (rules in 0.6). Creates a profile filled with defaults and switches to it. |
| **Duplicate** | Button | Asks for a name for a copy of the active profile and switches to the copy. |
| **Delete** | Button | Confirmation first. The Default profile and the last remaining profile cannot be deleted. After deleting, the Default profile becomes active. |

### 12.2 Box "Minigame code"

| Control | Type | Behaviour |
|---|---|---|
| Code box | Text box, placeholder "Paste minigame code here" | Pasting a code applies it immediately and saves. Typing small amounts does nothing; it reacts to a paste (a jump of 10+ characters). Hover text: "Paste a Minigame settings code someone sent you. It is applied and saved as soon as you paste it." |
| **Copy my Minigame code** | Button | Copies a code that contains every Minigame and Steering (Tuning) setting plus the fish-line tolerance, formatted `DF1;<signature>;...`. Hover text: "Copy your Minigame settings as a code." |

Code errors: "That is not a LazyFish settings code. A code starts with DF1 and is one long line." / "That code was made by a different version of LazyFish, so it cannot be read here." / "A settings code cannot hold a semicolon, and these fields contain one: ..." (when copying).

### 12.3 Box "Save"

| Control | Type | Behaviour |
|---|---|---|
| **Save** | Button | Saves the profile and app settings. Briefly reads "Saved". |
| **Undo last save** | Button | Restores the backup from before the last save and reloads the screen. Reads "Undone" afterwards, or "Nothing to undo" when there is no backup. |
| Auto-save | Checkbox (app setting) | Off by default. When on, changes save about 1 second after the last edit. |

---

## 13. Things drawn outside the app window (design references only)

These are separate always-on-top overlays over the game, not part of the window. They need a visual spec but are not React screens.

- **Minigame indicator:** a thin strip aligned to the game's reeling bar showing where the macro sees the fish, the bar span, the arrow and notes (small coloured markers and a bar outline).
- **Cast markers (Perfect cast):** six small markers at the edges of the cast power bar: two red (green target line), two yellow (white top), two cyan (white bottom).
- **Colour picker overlay and magnifier:** see section 6.1.
- **Keeper position picker tooltip:** see section 10.

---

## 14. Component inventory (what the Figma file should contain)

- Window frame: title bar (with the three orbs), tab strip, tab (selected / normal / hover), page body, scrollbar.
- Buttons: standard (normal / hover / pressed / disabled), small `<` `>` and `?` buttons, wide button with leading icon (Color Manager, Test detection).
- Inputs: number box, text box, wide text box, key-capture box, colour box with swatch, dropdown (closed / open / disabled), checkbox (off / on / disabled), row "checkbox + delay box".
- Group box with underlined bold title; read-only text box; status text line; tooltip for `?`; multi-line read-only text block (quick rules).
- Add-on header row (name, On checkbox, Hide button) and the hub row (name, On, Open).
- Colour manager: target list (normal / selected), colour row (swatch, hex, delete), empty-state text.
- Bottom bar: profile switcher, status box, Start / Reload / Stop buttons, version + icons.
- Dialogs: message with OK, confirm with Yes/No, name prompt with OK/Cancel.

## 15. States every page must work in

- Backend still starting / backend crashed (show a non-blocking banner; controls disabled).
- Macro running (Start becomes Stop; settings stay editable but a small "changes apply on next start" hint is wise).
- READ THIS not accepted (other pages locked).
- A field with an invalid value (inline error, Save refused).
- Disabled-by-rule controls (see the "Shown / enabled when" columns) with the reason visible.
