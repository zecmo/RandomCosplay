local addon = ...

local rcDebug = false

-- true : curating shipped defaults. The grid's checkbox toggles LIST
--        membership rather than pool/active state, and filters to
--        whatever set is selected same as normal mode -- select All
--        (its list is forced true for every toy) to browse the full
--        collection and check new toys into a category; select any
--        other set to review/prune just what's already in its list.
-- false: normal use. The grid's checkbox toggles pool/active state,
--        filtered to toys already checked into the selected category
--        -- i.e. the list you've settled on. Unchecking one still
--        removes it from that category (and it disappears from view,
--        since it's no longer in the list).
local rcConfigMode = false

--------------------------------------------------------------------
-- Macro Categories
--   The original shipped sets. Any set can maintain a macro now, so
--   this list's remaining jobs are save-file migration and seeding the
--   defaults for a fresh install. ["Any" the derived grab-bag pseudo-set
--   lives outside this list, like "All" -- see GetAnyToyIds -- since
--   neither ever stores per-toy list/pool data of its own.]
--------------------------------------------------------------------

local CATEGORIES = {"Full", "Fight", "Fragile", "Flair", "Props", "Incap", "All"}

-- Fill these in with whatever blurb you want shown in each set's rail
-- hover tooltip -- every shipped tag (RC_DEFAULT_TAGS below) can have
-- an entry here --
local CATEGORY_DESCRIPTIONS = {
	Full = "Complete - Transformed during combat and mounts",
	Fight = "Combat - Combat does not break, but not visible while mounted",
	Fragile = "Dollar Store - Broken by mounting, combat, damage... moving",
	Flair = "Clothes - Items worn by, carried, or attached to your character",
	Props = "Stuff - Carried/placed items, summons, other effects",
	Incap = "Risky - Toys that incapacitate or cause loss of control",
	All = "Everything - Customize every toy you have in your collection!",
	Any = "Grab Bag - Auto-pools from every set currently maintaining a macro",

	-- Placeholder blurbs for the newer shipped tags -- edit freely --
	Ports = "Portals - Teleports and ways to get somewhere else",
	Hearth = "Hearthstones - Toys that send you home",
	Pets = "Companions - Battle pet and critter themed toys",
	Corpse = "Morbid - Honor or taunt a slain player",
	Zone = "Location - Toys tied to specific zones",
	Lures = "Fishing - Lures, bobbers, and fishing bait",
	Eng = "Engineering - Gadgets, gizmos, and tinker toys",
	Rafts = "Water - Rafts and ways across the water",
	Friends = "Social - Toys aimed at or shared with other players",
	Fires = "Campfires - Cooking fires and cozy flames",
	Banner = "Banners - Standards, flags, and pennants",
	Summon = "Summons - NPCs, vendors, and helpers you can call",
	Mail = "Mailboxes - Portable mail access",
	Maps = "Flight Paths - Unlock FPs more easily",
	Placed = "Ground - Toys that take a second click to place on the ground",

	-- Placeholder blurbs for the newest batch of shipped tags -- edit freely --
	Hats = "Headgear - Hats and helms worn on your head",
	Fall = "Featherfall - Slows or negates fall damage",
	Noisy = "Sound Effects - Toys that play a sound or tune",
	Firework = "Fireworks - Pyrotechnic shows and sparklers",
	Seat = "Seating - Chairs, cushions, and places to sit",
	Dummy = "Target Dummy - Punching bags and practice dummies",
	Clone = "Duplication - Toys that copy you or something else",
	Critter = "Critters - Summon or slay a non-combat companion",
	Remote = "Remote Control - Drive a vehicle from the sidelines",
	Mount = "Mount-Themed - Target your mount and see!",
	Snacks = "Snacks - Food and drink spreads",
	Brew = "Brewfest - Kegs, mugs, and Brewfest revelry",
	React = "Reactions - Toys that trigger a scripted response",
	Rings = "Rings - Jewelry worn on the hand",
}

-- Short tags shown on each toy cell for categories it's already in --
local CATEGORY_ABBR = {
	Full = "Fu",
	Fight = "Fi",
	Fragile = "Fr",
	Flair = "Fl",
	Props = "Pr",
	Incap = "In",
	All = "Al",
}

-- Add an old->new pair here whenever you rename an entry in CATEGORIES,
-- so existing per-toy list/pool data, the categoryEnabled flag, and the
-- category's macro carry over instead of resetting. Safe to leave old
-- entries in permanently -- once migrated there's nothing left under
-- the old name to move. Point every historical name straight at its
-- current final name (not at an intermediate old name) so a save file
-- that skips several versions still lands in the right place.
local CATEGORY_RENAMES = {
	Accessory = "Flair",
	External = "Props",
	Semi = "Fight",
	Clothes = "Flair",
}

--------------------------------------------------------------------
-- Tags [the left rail]
--   The shipped categories double as shipped tags, listed in this
--   order. "All" leads as the browse-everything view. Users add
--   their own custom tags after these (rcSettings.customTags), which
--   reuse the same per-toy {list, pool} data shape as categories --
--   list = "has the tag", pool = active in that tag's rotation.
--------------------------------------------------------------------

-- "No Set" is a pure filter view, not a set: it matches toys belonging
-- to no set at all (shipped or custom), the complement of every other
-- filter. Nothing is ever stored under this name -- mainly a
-- debug/triage view for finding toys that slipped through curation --
local UNTAGGED = "No Set"

-- The shipped tag list, in rail display order. Lives here (not in
-- RandomCosplayDefaults.lua, which only carries per-toy memberships)
-- so each tag's description in CATEGORY_DESCRIPTIONS above sits next
-- to it. Shipping a new tag: add its name here, give it a blurb above,
-- and paste its toy memberships into the defaults file (the Export
-- Defaults button produces both) --
RC_DEFAULT_TAGS = {
	"Full",
	"Fight",
	"Fragile",
	"Flair",
	"Props",
	"Incap",
	"Ports",
	"Hearth",
	"Pets",
	"Corpse",
	"Zone",
	"Lures",
	"Eng",
	"Rafts",
	"Friends",
	"Fires",
	"Banner",
	"Summon",
	"Mail",
	"Maps",
	"Placed",
	"Hats",
	"Fall",
	"Noisy",
	"Firework",
	"Seat",
	"Dummy",
	"Clone",
	"Critter",
	"Remote",
	"Mount",
	"Snacks",
	"Brew",
	"React",
	"Rings",
}

-- Grouping/order for the shipped sets as they appear in the two popups
-- (the Sets menu's "Default Sets" section, and a rail row's right-click
-- "Inherit" flyout) -- edit this table by hand to reorder groups,
-- reorder tags within a group, rename a header, or move a tag to a
-- different group. This is popup-only: the rail itself still lists
-- shipped sets in RC_DEFAULT_TAGS order, untouched by this table.
-- Every RC_DEFAULT_TAGS entry must appear exactly once somewhere below
-- -- ValidateDefaultSetGroups (right after this table) warns on load if
-- one's missing, duplicated, or misspelled --
local DEFAULT_SET_GROUPS = {
	{header = "Cosplay", tags = {"Full", "Fight", "Flair", "Fragile", "Hats", "Rings"}},
	{header = "Stuff", tags = {"Props", "Placed", "Brew", "Snacks", "Seat", "Remote"}},
	{header = "Needs Target", tags = {"Friends", "Pets", "Critter", "Mount", "Dummy","Corpse"}},
	{header = "Cheers", tags = {"Firework", "Noisy", "Summon","Clone", "React"}},
	{header = "Travel", tags = {"Hearth", "Ports", "Rafts", "Fall"}},
	{header = "Professions", tags = {"Lures", "Eng", "Fires"}},
	{header = "Special", tags = {"Mail", "Incap", "Zone", "Maps", "Banner"}},	
}

local function ValidateDefaultSetGroups()
	local seen = {}
	for _, group in ipairs(DEFAULT_SET_GROUPS) do
		for _, tag in ipairs(group.tags) do
			if seen[tag] then
				print('|cffff5555Random Cosplay:|r DEFAULT_SET_GROUPS lists "' .. tag .. '" more than once.')
			end
			seen[tag] = true
		end
	end
	for _, tag in ipairs(RC_DEFAULT_TAGS) do
		if not seen[tag] then
			print('|cffff5555Random Cosplay:|r "' .. tag .. '" is missing from DEFAULT_SET_GROUPS -- it won\'t show in the Sets/Inherit popups.')
		end
		seen[tag] = nil
	end
	for tag in pairs(seen) do
		print('|cffff5555Random Cosplay:|r DEFAULT_SET_GROUPS lists "' .. tag .. '", which isn\'t a shipped set.')
	end
end
ValidateDefaultSetGroups()

-- Any RC_DEFAULT_TAGS entry not covered by DEFAULT_SET_GROUPS. Normally none
-- (ValidateDefaultSetGroups warns at load if the shipped catalog and the
-- curated grouping table drift apart) -- but a set added at runtime via
-- config mode's "+ New Set" always starts here, since it can't know which
-- group it belongs in. Surfaced in the Sets/Inherit popups as its own
-- section, positioned like Custom Sets, instead of being invisible until a
-- dev manually slots it into DEFAULT_SET_GROUPS and ships it --
local function GetUngroupedDefaultTags()
	local grouped = {}
	for _, group in ipairs(DEFAULT_SET_GROUPS) do
		for _, tag in ipairs(group.tags) do
			grouped[tag] = true
		end
	end
	local ungrouped = {}
	for _, tag in ipairs(RC_DEFAULT_TAGS) do
		if not grouped[tag] then
			table.insert(ungrouped, tag)
		end
	end
	return ungrouped
end

-- The rail's shipped entries: All (empty filter), then the shipped tags
-- from RC_DEFAULT_TAGS, then Untagged (complement filter). Custom tags
-- follow at runtime.
local RAIL_TAGS = {"All", "Any"}
for _, tag in ipairs(RC_DEFAULT_TAGS) do
	table.insert(RAIL_TAGS, tag)
end
table.insert(RAIL_TAGS, UNTAGGED)

-- Sets visible in the rail on a fresh install (or the first load after
-- the Sets filter menu shipped). All and No Set stay visible as core
-- navigation; Any starts hidden like every other shipped set. Every
-- other shipped set starts hidden until checked in the Sets menu --
local DEFAULT_VISIBLE_SETS = {"All", "Full", "Fight", "Flair", "Friends", "Fires", "Lures", "Hearth", "Mail", UNTAGGED}

-- Names a custom tag can never take: every shipped category and rail
-- pseudo-entry, plus the historical names in CATEGORY_RENAMES --
-- MigrateCategoryRenames would silently swallow a custom tag named
-- after an old key on next login --
local RESERVED_TAG_NAMES = {}
for _, cat in ipairs(CATEGORIES) do RESERVED_TAG_NAMES[cat:lower()] = true end
for _, tag in ipairs(RAIL_TAGS) do RESERVED_TAG_NAMES[tag:lower()] = true end
for oldName in pairs(CATEGORY_RENAMES) do RESERVED_TAG_NAMES[oldName:lower()] = true end

--------------------------------------------------------------------
-- Toys can only be used through a button click, so each set with a
-- macro gets an invisible secure button for its macro to click. Any
-- set -- shipped tag or custom -- can drive a macro, so buttons are
-- created on demand (see EnsureCatButton, defined alongside the rest
-- of the rotation machinery further down).
--------------------------------------------------------------------

--------------------------------------------------------------------
-- Toy List [built from the player's collection, not hardcoded]
--   rcToys    : sorted array of {id, name, icon, spellId, owned}
--   rcToysByID: id -> same table, for quick lookup
--------------------------------------------------------------------

local rcToys, rcToysByID = {}, {}

-- GetNumToys/GetToyFromIndex read through the account's saved Collection
-- Journal filters (collected-only, source, expansion, search text) -- not
-- a true unfiltered list. We force every filter open, read the list, then
-- put the player's real filter settings back the way we found them.
local rcToyFilterString = ""
hooksecurefunc(C_ToyBox, "SetFilterString", function(s) rcToyFilterString = s or "" end)

-- The real Toy Box UI (Blizzard_Collections) only seeds its own sane
-- filter defaults (Collected shown, everything else on) the first time
-- its actual frame is shown -- which may never happen at all for a player
-- who only ever uses this addon's own panel. If we scan before that's
-- happened, every filter reads as an honest "false" (not nil), and a pure
-- save/restore just perpetuates that same all-hidden state forever, since
-- nothing else in a normal session would ever flip it to something sane.
-- So: establish sane defaults ourselves exactly once per login/reload,
-- then trust and preserve whatever's there (ours or the player's own
-- later edits via the real Journal) on every call after that.
local rcFiltersBaselined = false

-- Every SetFilter/ForceToyRefilter call below fires TOYS_UPDATED. Our own
-- event handler reacts to TOYS_UPDATED by rescanning -- which refilters --
-- which fires TOYS_UPDATED again, looping forever and churning garbage every
-- frame (the "memory keeps climbing" symptom). We arm this short window at the
-- start of every scan and ignore the TOYS_UPDATED echoes that land inside it.
-- NEW_TOY_ADDED is never an echo (refiltering doesn't fire it), so it's always
-- honored regardless of this window.
local rcSuppressRescanUntil = 0

local function BuildToyList()
	wipe(rcToys)
	wipe(rcToysByID)

	-- Arm the echo-suppression window before we touch any filters (see
	-- rcSuppressRescanUntil). Covers the whole scan plus the TOYS_UPDATED
	-- events it queues, which arrive over the next frame or two.
	rcSuppressRescanUntil = GetTime() + 0.5

	local tx = C_ToyBox
	local savedFilterString = rcToyFilterString
	local savedCollected, savedUncollected = tx.GetCollectedShown(), tx.GetUncollectedShown()
	local savedSources, savedExpansions = {}, {}
	for i = 1, C_PetJournal.GetNumPetSources() do
		savedSources[i] = tx.IsSourceTypeFilterChecked(i)
	end
	for i = 1, GetNumExpansions() do
		savedExpansions[i] = tx.IsExpansionTypeFilterChecked(i)
	end

	-- A snapshot in which nothing could ever display isn't a player
	-- choice -- it's the unseeded/reset state (see rcFiltersBaselined)
	-- showing up again. Loading screens can hand us exactly that even
	-- after we've baselined once: a TOYS_UPDATED mid-port schedules a
	-- rescan while the toy box's session filter state still reads
	-- all-false, and restoring that writes the zeroed state back for
	-- real (the "every Toy Box filter unchecked after teleporting" bug).
	-- So a degenerate snapshot is never restored -- it falls through to
	-- the sane-defaults branch below. Costs one edge case: a player who
	-- deliberately unchecks EVERY source (or expansion) box will find
	-- them reset to all-on, which beats silently zeroing filters.
	local anySource, anyExpansion = false, false
	for i = 1, #savedSources do
		if savedSources[i] then anySource = true break end
	end
	for i = 1, #savedExpansions do
		if savedExpansions[i] then anyExpansion = true break end
	end
	local snapshotSane = (savedCollected or savedUncollected) and anySource and anyExpansion

	tx.SetFilterString("")
	tx.SetCollectedShown(true)
	tx.SetUncollectedShown(rcSettings.showAllToys == true)
	tx.SetAllSourceTypeFilters(true)
	tx.SetAllExpansionTypeFilters(true)
	tx.ForceToyRefilter()

	for i = 1, tx.GetNumFilteredToys() do
		local id = tx.GetToyFromIndex(i)
		if id and id > 0 then
			local owned = PlayerHasToy(id)
			if owned or rcSettings.showAllToys then
				local _, name, icon = tx.GetToyInfo(id)
				if name then
					local _, spellId = C_Item.GetItemSpell(id)
					local data = {id = id, name = name, icon = icon, spellId = spellId, owned = owned,
						favorited = owned and tx.GetIsFavorite(id) or false}
					table.insert(rcToys, data)
					rcToysByID[id] = data
				end
			end
		end
	end

	tx.SetFilterString(savedFilterString)
	if rcFiltersBaselined and snapshotSane then
		-- Already established a real baseline this session and the
		-- snapshot is a state a player could actually be using --
		-- preserve exactly what we captured.
		tx.SetCollectedShown(savedCollected)
		tx.SetUncollectedShown(savedUncollected)
		for i = 1, C_PetJournal.GetNumPetSources() do
			tx.SetSourceTypeFilter(i, savedSources[i])
		end
		for i = 1, GetNumExpansions() do
			tx.SetExpansionTypeFilter(i, savedExpansions[i])
		end
	else
		-- Either the first scan this session (Blizzard's own defaults may
		-- never have been seeded -- see rcFiltersBaselined) or we caught
		-- the filters in a degenerate reset state mid-loading-screen. Set
		-- sane defaults instead of preserving a state that was never
		-- actually initialized by anything.
		tx.SetCollectedShown(true)
		tx.SetUncollectedShown(true)
		tx.SetAllSourceTypeFilters(true)
		tx.SetAllExpansionTypeFilters(true)
		rcFiltersBaselined = true
	end
	tx.ForceToyRefilter()

	SortToyList()
end

-- Owned toys lead, uncollected trail, alphabetical within each group.
-- With Favorites first on, the player's Toy Box favorites (always
-- owned) rise to the very top -- still alphabetical among themselves.
-- Split out of BuildToyList so the checkbox can re-sort without a full
-- collection rescan --
function SortToyList()
	local favoritesFirst = rcSettings and rcSettings.favoritesFirst
	table.sort(rcToys, function(a, b)
		if favoritesFirst and a.favorited ~= b.favorited then return a.favorited end
		if a.owned ~= b.owned then return a.owned end
		return a.name < b.name
	end)
end

--------------------------------------------------------------------
-- UI in Options panel [rcContent holds all the actual UI, and gets
-- reparented between the embedded Settings canvas (default, reached
-- via Options > AddOns) and a standalone freefloating window (opened
-- via /cos or /cosplay) -- same content, same state, two homes]
--------------------------------------------------------------------

local COMMON_WIDTH = SettingsPanel.Container:GetWidth()

local rcOptionsPanel = CreateFrame("Frame")
rcOptionsPanel.name = "Random Cosplay [/cos, /cosplay]"
rcOptionsPanel.OnCommit = function() RCOptionsOkay(); end
rcOptionsPanel.OnDefault = function() end
rcOptionsPanel.OnRefresh = function() end
local rcCategory = Settings.RegisterCanvasLayoutCategory(rcOptionsPanel, "Random Cosplay [/cos]")
Settings.RegisterAddOnCategory(rcCategory)

-- Standalone window, used only when opened via /cos or /cosplay --
local rcFloatingWindow = CreateFrame("Frame", "RandomCosplayFloatingWindow", UIParent, "BasicFrameTemplateWithInset")
rcFloatingWindow:SetSize(COMMON_WIDTH + 30, 560)
rcFloatingWindow:SetPoint("CENTER")
rcFloatingWindow:SetFrameStrata("HIGH")
rcFloatingWindow:SetClampedToScreen(true)
rcFloatingWindow:Hide()
rcFloatingWindow.TitleText:SetText("Random Cosplay")
rcFloatingWindow:SetMovable(true)
rcFloatingWindow:EnableMouse(true)
rcFloatingWindow:RegisterForDrag("LeftButton")
rcFloatingWindow:SetScript("OnDragStart", rcFloatingWindow.StartMoving)
rcFloatingWindow:SetScript("OnDragStop", rcFloatingWindow.StopMovingOrSizing)
tinsert(UISpecialFrames, "RandomCosplayFloatingWindow")

-- The actual UI. Lives in rcOptionsPanel by default; moves into
-- rcFloatingWindow while that's open, and back when it closes.
-- [OnShow/OnHide scripts for rcFloatingWindow are wired up further down,
-- once BuildToyList/RebuildToyRows/etc. exist]
local rcContent = CreateFrame("Frame", nil, rcOptionsPanel)
rcContent:SetPoint("TOPLEFT")
rcContent:SetPoint("BOTTOMRIGHT")

-- Title --
local rcTitle = CreateFrame("Frame", nil, rcContent)
rcTitle:SetPoint("TOPLEFT", 10, -10)
rcTitle:SetWidth(COMMON_WIDTH-35)
rcTitle:SetHeight(1)
rcTitle.text = rcTitle:CreateFontString(nil, "OVERLAY", "GameFontNormal")
rcTitle.text:SetPoint("TOPLEFT", rcTitle, 0, 0)
rcTitle.text:SetText("Random Cosplay")
rcTitle.text:SetFont("Fonts\\FRIZQT__.TTF", 18)

-- Thanks --
rcContent.Thanks = rcContent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
rcContent.Thanks:SetPoint("BOTTOMRIGHT", -5, 5)
rcContent.Thanks:SetText("For all my collection completionists <3 \n zecmo - Runetotem")
rcContent.Thanks:SetFont("Fonts\\FRIZQT__.TTF", 9)
rcContent.Thanks:SetJustifyH("RIGHT")

-- Jumps straight to the Blizzard macro panel, for editing the macros
-- this addon maintains --
local rcMacrosButton = CreateFrame("Button", nil, rcContent, "UIPanelButtonTemplate")
rcMacrosButton:SetSize(100, 22)
rcMacrosButton:SetPoint("TOPRIGHT", -10, -10)
rcMacrosButton:SetText("Macros")
rcMacrosButton:SetScript("OnClick", function()
	if MacroFrame and MacroFrame:IsShown() then
		HideUIPanel(MacroFrame)
	else
		SlashCmdList["MACRO"]("")
	end
end)

-- Jumps straight to the Blizzard Toy Box, for cross-checking toys --
local rcToyBoxButton = CreateFrame("Button", nil, rcContent, "UIPanelButtonTemplate")
rcToyBoxButton:SetSize(150, 22)
rcToyBoxButton:SetPoint("TOPRIGHT", rcMacrosButton, "TOPLEFT", -8, 0)
rcToyBoxButton:SetText("Toy Collection")
rcToyBoxButton:SetScript("OnClick", function()
	ToggleCollectionsJournal(3) -- Collections Journal tab order: Mounts, Pets, Toys, Heirlooms
end)

--------------------------------------------------------------------
-- Main content [one screen now: the toy grid with the set rail down
-- the left. The old Cosplays tab's per-set info lives on in the rail:
-- descriptions and counts in the hover tooltips, the macro toggle on
-- each row. The Sets button (created in the rail section below) opens
-- the set visibility menu.]
--------------------------------------------------------------------

local rcTabToys = CreateFrame("Frame", nil, rcContent)
rcTabToys:SetPoint("TOPLEFT", 5, -70)
rcTabToys:SetPoint("BOTTOMRIGHT", -5, 5)

--------------------------------------------------------------------
-- Macro names cap at 16 characters; tag names run to 24. Every place
-- that names, finds, or deletes a set's macro goes through this clamp
-- so long tag names stay consistent everywhere.
--------------------------------------------------------------------
local function MacroNameForSet(cat)
	return strsub(cat, 1, 16)
end

--------------------------------------------------------------------
-- Removes a category's macro entirely once its "Maintain macro"
-- toggle is switched off, rather than leaving it orphaned/stale.
--------------------------------------------------------------------
function DeleteCategoryMacro(cat)
	if InCombatLockdown() then return end
	local macroIndex = GetMacroIndexByName(MacroNameForSet(cat))
	if macroIndex > 0 then
		DeleteMacro(macroIndex)
	end
end

--------------------------------------------------------------------
-- The set rail + toy grid [styled after OPie's "Add a new slice"
-- picker: the Sets button caps the rail (its menu leads with "New
-- Set"), custom then shipped sets fill the rest of the rail; the
-- search box sits over the toy grid filling the rest]
--------------------------------------------------------------------

local RAIL_WIDTH = 118
local RAIL_BUTTON_HEIGHT = 20

-- Config mode starts on Full (All is hidden there -- nothing to curate);
-- normal mode starts on the browse-everything view --
local rcCurrentCategory = rcConfigMode and "Full" or "All"

-- Assigned further down; forward-declared so closures compiled earlier
-- in this section (rail clicks, toy cell right-clicks) bind these locals
-- instead of falling through to globals --
local RebuildTagRail, OpenToyTagMenu, OpenRailTagMenu, OpenDefaultSetRailMenu, ShowRailTagTooltip
local OpenToyInToyBox

local function GetCustomTags()
	return (rcSettings and rcSettings.customTags) or {}
end

-- Rail display order for shipped sets, recency-ordered (see
-- ToggleSetVisibility) rather than RC_DEFAULT_TAGS' fixed catalog
-- order. Falls back to that catalog order before saved variables load
-- (RebuildTagRail runs once at file-load time, before ADDON_LOADED) --
local function GetShippedOrder()
	return (rcSettings and rcSettings.shippedOrder) or RC_DEFAULT_TAGS
end

-- Custom sets render in Okabe-Ito "sky blue" (colorblind-safe cyan)
-- everywhere they're listed, distinguishing them from shipped sets.
-- Done as an inline color escape so buttons/menus that swap font
-- objects on hover can't clobber it --
local function CustomSetLabel(tag)
	return "|cff56B4E9" .. tag .. "|r"
end

-- All and Any (the two derived pseudo-sets) render in the same gold
-- used throughout the default UI, in the rail only -- NORMAL_FONT_COLOR
-- is that "yellow used everywhere" (button text, titles, etc.) --
local function PseudoSetLabel(tag)
	return NORMAL_FONT_COLOR:WrapTextInColorCode(tag)
end

local function IsShippedTag(tag)
	for _, t in ipairs(RC_DEFAULT_TAGS) do
		if t == tag then return true end
	end
	return false
end

-- Removes tag from list if present, then appends it -- used to send a
-- just-toggled-on set to the bottom of its list (recency ordering) --
local function MoveTagToEnd(list, tag)
	for i, t in ipairs(list) do
		if t == tag then
			table.remove(list, i)
			break
		end
	end
	table.insert(list, tag)
end

-- Left rail --
local rcTagRail = CreateFrame("Frame", nil, rcTabToys)
rcTagRail:SetPoint("TOPLEFT", 5, -2)
rcTagRail:SetPoint("BOTTOMLEFT", 5, 5)
rcTagRail:SetWidth(RAIL_WIDTH)

-- Sets button caps the rail; opens the set menu [New Set entry, custom
-- sets, then the visibility checkboxes -- OnClick wired further down,
-- once the rail helpers exist] --
local rcSetsButton = CreateFrame("Button", nil, rcTagRail, "UIPanelButtonTemplate")
rcSetsButton:SetPoint("TOPLEFT", 0, 0)
rcSetsButton:SetSize(RAIL_WIDTH, 22)
rcSetsButton:SetText("Sets")

-- Search box [over the toy grid; filters the grid by toy name within
-- whatever set is selected]
local rcSearchBox = CreateFrame("EditBox", nil, rcTabToys, "SearchBoxTemplate")
rcSearchBox:SetPoint("TOPLEFT", RAIL_WIDTH + 33, -2)
rcSearchBox:SetSize(175, 20)

-- Thin divider between the set rail and the toy grid --
local rcRailDivider = rcTabToys:CreateTexture(nil, "ARTWORK")
rcRailDivider:SetColorTexture(1, 1, 1, 0.15)
rcRailDivider:SetWidth(1)
rcRailDivider:SetPoint("TOPLEFT", rcTagRail, "TOPRIGHT", 10, 0)
rcRailDivider:SetPoint("BOTTOMLEFT", rcTagRail, "BOTTOMRIGHT", 10, 0)

-- The tag list scrolls (mousewheel only -- a scrollbar would steal
-- width from an already-tight rail) in case custom tags outgrow the
-- panel height. Runs the full height of the rail below the Sets button
-- now that "New Set" lives in that button's menu --
local rcRailScroll = CreateFrame("ScrollFrame", nil, rcTagRail)
rcRailScroll:SetPoint("TOPLEFT", 0, -26)
rcRailScroll:SetPoint("BOTTOMRIGHT", 0, 0)
local rcRailChild = CreateFrame("Frame", nil, rcRailScroll)
rcRailScroll:SetScrollChild(rcRailChild)
rcRailChild:SetSize(RAIL_WIDTH, 1)
rcRailScroll:EnableMouseWheel(true)
rcRailScroll:SetScript("OnMouseWheel", function(self, delta)
	local maxScroll = math.max(0, rcRailChild:GetHeight() - self:GetHeight())
	self:SetVerticalScroll(math.min(maxScroll, math.max(0, self:GetVerticalScroll() - delta * RAIL_BUTTON_HEIGHT * 2)))
end)

-- Rail buttons [flat category-list style, same textures OPie's action
-- picker uses; reused across rebuilds like the toy cells are]
local rcRailButtons = {}
local rcRailButtonByTag = {}

-- Per-set rotation state [keyed by set name, populated lazily -- any
-- set, shipped tag or custom, can drive a macro]. Declared up here
-- (rather than beside the rest of the rotation machinery further down,
-- where this data is actually populated) so the rail buttons -- built
-- above, secure so a middle-click can fire a toy directly -- and
-- RebuildTagRail below can read/sync it too. See SyncRailMacroButton --
local rcCatList, rcCatSrc, rcCatPrevToy, rcCatCurrentToy = {}, {}, {}, {}

-- Every rail entry gets a macro-enable toggle on its row. Any set,
-- shipped or custom, can maintain a macro; only the No Set filter view
-- is excluded, having no pool behind it --

-- Turns a rail row's macro on, exactly like checking its macroCheck box --
-- shared by the checkbox's own OnClick and by middle-clicking an inactive
-- row (see the MiddleButton branch in GetOrCreateRailButton's OnClick
-- below), so both paths land on the same enabled state --
local function EnableRailMacro(b)
	local cat = b.tagName
	rcSettings.categoryEnabled[cat] = true
	b.macroCheck:SetChecked(true)
	RefreshCategoryPool(cat)
	SelectRandomCosplayToy(cat)
end

local function GetOrCreateRailButton(i)
	local b = rcRailButtons[i]
	if not b then
		-- SecureActionButtonTemplate so a middle-click can fire the selected
		-- set's macro toy directly (using a toy is a protected action, same
		-- reason the toy grid cells use it -- see CreateToyButtonShell). The
		-- type3/toy attributes are kept in sync with whichever set currently
		-- occupies this row by SyncRailMacroButton, called from
		-- RebuildTagRail (row reassigned) and SelectRandomCosplayToy (new
		-- toy drawn) -- our own clicks ride a HookScript below so the
		-- template's secure OnClick isn't clobbered. Same combat cost as the
		-- toy cells: this row can't be moved/shown/hidden in combat, so
		-- RebuildTagRail bails out and replays once combat ends --
		b = CreateFrame("Button", nil, rcRailChild, "SecureActionButtonTemplate")
		b:SetSize(RAIL_WIDTH, RAIL_BUTTON_HEIGHT)
		b:SetPoint("TOPLEFT", 0, -(i-1) * RAIL_BUTTON_HEIGHT)
		b:SetNormalTexture("Interface/AchievementFrame/UI-Achievement-Category-Background")
		b:SetHighlightTexture("Interface/AchievementFrame/UI-Achievement-Category-Highlight")
		b:GetNormalTexture():SetTexCoord(7/256, 162/256, 5/32, 24/32)
		b:GetHighlightTexture():SetTexCoord(7/256, 163/256, 5/32, 24/32)
		b:GetNormalTexture():SetVertexColor(0.6, 0.6, 0.6)
		b:SetNormalFontObject(GameFontHighlight)
		b:SetHighlightFontObject(GameFontHighlight)
		b:SetPushedTextOffset(0, 0)
		b:SetText(" ")
		local fs = b:GetFontString()
		fs:SetPoint("LEFT", 6, 0)
		fs:SetPoint("RIGHT", -6, 0)
		fs:SetJustifyH("CENTER")
		fs:SetMaxLines(1)
		-- Middle and (Shift+)Left both go on the DOWN phase, like the toy
		-- cells -- protected toy-firing attribute clicks only fire on down,
		-- and single-phase per button avoids double-firing plain left-click
		-- too. Right stays on Up, unchanged --
		b:RegisterForClicks("LeftButtonDown", "RightButtonUp", "MiddleButtonDown")
		-- HookScript, not SetScript: the secure template installs its own
		-- OnClick to fire the row's set macro toy on MiddleButton and
		-- Shift+Left (via the type3/shift-type1/toy attributes -- see
		-- SyncRailMacroButton), and this insecure hook runs after it for
		-- select/menu --
		b:HookScript("OnClick", function(self, mouseButton)
			if mouseButton == "RightButton" then
				-- Rename/Delete only exist for user-created tags; shipped
				-- sets get a trimmed-down menu with just Hide (see
				-- OpenDefaultSetRailMenu) -- All/Any/No Set get neither --
				if self.isCustom then
					OpenRailTagMenu(self)
				elseif not rcConfigMode and IsShippedTag(self.tagName) then
					OpenDefaultSetRailMenu(self)
				end
				return
			end
			if mouseButton == "MiddleButton" or (mouseButton == "LeftButton" and IsShiftKeyDown()) then
				-- If this row already had a macro toy, the secure OnClick
				-- fired it above and there's nothing left to do. If it
				-- didn't (no macro enabled yet), that click was silent --
				-- turn the macro on now so this row starts working, same
				-- as checking its macroCheck box. It stays on afterward;
				-- the next middle-click/Shift+Left (and every one after)
				-- fires it --
				if not rcConfigMode and self.tagName ~= UNTAGGED
						and not (rcSettings.categoryEnabled and rcSettings.categoryEnabled[self.tagName]) then
					EnableRailMacro(self)
				end
				return
			end
			PlaySound(SOUNDKIT.U_CHAT_SCROLL_BUTTON)
			SelectToyCategory(self.tagName)
		end)
		b:SetScript("OnEnter", function(self)
			ShowRailTagTooltip(self)
		end)
		b:SetScript("OnLeave", function() GameTooltip:Hide() end)

		-- Macro toggle [shown for every entry but No Set -- see
		-- ConfigureRailMacroCheck]. Enabling brings the macro up
		-- immediately; disabling deletes it --
		b.macroCheck = CreateFrame("CheckButton", nil, b, "UICheckButtonTemplate")
		b.macroCheck:SetPoint("RIGHT", -1, 0)
		b.macroCheck:SetSize(18, 18)
		b.macroCheck.Text:Hide()
		b.macroCheck:SetScript("OnClick", function(self)
			local cat = b.tagName
			if self:GetChecked() then
				EnableRailMacro(b)
			else
				rcSettings.categoryEnabled[cat] = false
				DeleteCategoryMacro(cat)
				-- SelectRandomCosplayToy syncs the row's middle-click
				-- attributes itself when enabling; disabling skips that
				-- call, so clear them here instead --
				SyncRailMacroButton(cat)
			end
			-- The tooltip is still up (the cursor's on this button), so
			-- re-fire it to flip its Create/Remove title to the new state --
			if GameTooltip:GetOwner() == self then
				self:GetScript("OnEnter")(self)
			end
		end)
		-- Tooltip title says what a click will do from the current state --
		b.macroCheck:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(self:GetChecked() and "Remove Macro" or "Create Macro")
			GameTooltip:AddLine('Maintains a macro named "' .. b.tagName .. '" that uses a random toy from this set\'s selections.', 1, 1, 1, true)
			GameTooltip:Show()
		end)
		b.macroCheck:SetScript("OnLeave", function() GameTooltip:Hide() end)

		rcRailButtons[i] = b
	end
	return b
end

-- Shows/hides one rail row's macro toggle and gives the label room for
-- it. Config mode hides all toggles -- it's for curating lists, not for
-- driving macros --
local function ConfigureRailMacroCheck(b)
	local hasMacro = (not rcConfigMode and b.tagName ~= UNTAGGED) or false
	b.macroCheck:SetShown(hasMacro)
	if hasMacro then
		b.macroCheck:SetChecked(rcSettings and rcSettings.categoryEnabled
			and rcSettings.categoryEnabled[b.tagName] or false)
	end
	b:GetFontString():SetPoint("RIGHT", hasMacro and -18 or -6, 0)
end

-- A set unchecked in the Sets menu is out of use entirely: no rail
-- entry, no macro. Config mode ignores the filter -- defaults curation
-- needs every shipped set reachable --
local function IsSetHidden(tag)
	return not rcConfigMode and rcSettings and rcSettings.hiddenSets
		and rcSettings.hiddenSets[tag] or false
end

-- Set true when a rail refresh is requested during combat, since the rail
-- buttons are protected (secure template, for middle-click use) and can't
-- be moved/shown/hidden then. PLAYER_REGEN_ENABLED replays it once combat
-- ends -- same pattern as rcRefreshDeferred for the toy grid --
local rcRailRefreshDeferred = false

function RebuildTagRail()
	if InCombatLockdown() then rcRailRefreshDeferred = true return end
	wipe(rcRailButtonByTag)
	local shown = 0
	local function AddEntry(tag, isCustom)
		shown = shown + 1
		local b = GetOrCreateRailButton(shown)
		b.tagName, b.isCustom = tag, isCustom
		local label = tag
		if isCustom then
			label = CustomSetLabel(tag)
		elseif tag == "All" or tag == "Any" then
			label = PseudoSetLabel(tag)
		end
		b:SetText(label)
		ConfigureRailMacroCheck(b)
		b:Show()
		rcRailButtonByTag[tag] = b
		-- This row's frame object may have belonged to a different set
		-- before this rebuild (rail buttons are reused by position) --
		-- resync its middle-click attributes to whichever set it holds now --
		SyncRailMacroButton(tag)
	end
	-- Display order: All and Any lead, pinned. All stays available in
	-- config mode too -- its list is forced true by SyncNewToysIntoOptions,
	-- so it's the "browse everything, check new toys into a category"
	-- escape hatch while curating (see ReflowToyGrid). Any stays hidden
	-- in config mode -- it's fully derived, nothing of its own to curate.
	-- Then the user's custom sets, then the shipped sets, with the No Set
	-- filter view closing the list. Custom and shipped sets are ordered
	-- by rcSettings.customTags/shippedOrder rather than a fixed catalog
	-- order -- toggling one on (via the Sets menu) sends it to the
	-- bottom of its list, so recently re-enabled sets don't reshuffle
	-- ones you already rely on. Config mode ignores the recency order and
	-- shows every shipped set in RC_DEFAULT_TAGS' fixed order -- curating
	-- defaults needs every one of them reachable regardless of recency --
	if not IsSetHidden("All") then
		AddEntry("All", false)
	end
	if not rcConfigMode and not IsSetHidden("Any") then
		AddEntry("Any", false)
	end
	-- Custom sets are hidden entirely in config mode -- that's for
	-- curating shipped defaults, and custom sets never ship (they're
	-- excluded from the export too), so showing them here only invites
	-- mixing the two up --
	if not rcConfigMode then
		for _, tag in ipairs(GetCustomTags()) do
			if not IsSetHidden(tag) then
				AddEntry(tag, true)
			end
		end
	end
	if rcConfigMode then
		for _, tag in ipairs(RC_DEFAULT_TAGS) do
			AddEntry(tag, false)
		end
	else
		for _, tag in ipairs(GetShippedOrder()) do
			if not IsSetHidden(tag) then
				AddEntry(tag, false)
			end
		end
	end
	if not IsSetHidden(UNTAGGED) then
		AddEntry(UNTAGGED, false)
	end
	for i = shown + 1, #rcRailButtons do
		rcRailButtons[i]:Hide()
	end
	rcRailChild:SetHeight(math.max(1, shown * RAIL_BUTTON_HEIGHT))
	for tag, b in pairs(rcRailButtonByTag) do
		if tag == rcCurrentCategory then b:LockHighlight() else b:UnlockHighlight() end
	end
end

-- Keeps a rail row's middle-click/Shift+Left-click attributes lined up
-- with its set's current macro toy -- called whenever that could have
-- changed: the row was just (re)assigned to this set (RebuildTagRail), a
-- new toy was just drawn for it (SelectRandomCosplayToy), or its macro was
-- just switched off (the macroCheck handler above). No-ops quietly if the
-- set has no rail row right now (hidden, or config mode hiding custom
-- sets) -- global, not local, so it's callable from all three regardless
-- of definition order in this file (see the comment where rcCatCurrentToy
-- is declared, up by the rail buttons) --
function SyncRailMacroButton(cat)
	local railBtn = rcRailButtonByTag[cat]
	if not railBtn then return end
	local enabled = rcSettings and rcSettings.categoryEnabled and rcSettings.categoryEnabled[cat]
	local cur = enabled and rcCatCurrentToy[cat]
	if cur then
		railBtn:SetAttribute("type3", "toy")
		railBtn:SetAttribute("shift-type1", "toy")
		railBtn:SetAttribute("toy", cur.id)
	else
		railBtn:SetAttribute("type3", nil)
		railBtn:SetAttribute("shift-type1", nil)
		railBtn:SetAttribute("toy", nil)
	end
end

--------------------------------------------------------------------
-- Shared hover tooltip for a menu row that names a set: the set name
-- plus its CATEGORY_DESCRIPTIONS blurb (No Set gets a fixed line;
-- custom sets have no blurb, so they show just the name). Used by both
-- the Sets menu's checkboxes and the Inherit flyout's entries.
--
-- The menu system anchors the tooltip itself, only AFTER the SetTooltip
-- callback returns and again when it Show()s, so it lands bottom-left
-- by default. We want it right of the row: the callback names the
-- intended owner in rcMenuTooltipOwner, and the one-time GameTooltip
-- OnShow hook re-anchors the instant it shows -- same frame as the
-- framework's placement, so there's no flash at the old spot. A
-- next-frame C_Timer backstop (in the callback) covers the rare case
-- where OnShow doesn't fire, e.g. the tooltip staying up while moving
-- directly between two rows. Guarded on owner identity throughout, so
-- neither ever touches an unrelated tooltip.
--------------------------------------------------------------------
local rcMenuTooltipOwner
GameTooltip:HookScript("OnShow", function(self)
	if rcMenuTooltipOwner and self:GetOwner() == rcMenuTooltipOwner then
		self:ClearAllPoints()
		self:SetPoint("LEFT", rcMenuTooltipOwner, "RIGHT", 0, 0)
	end
end)

local function AttachSetInfoTooltip(elementDescription, tag)
	elementDescription:SetTooltip(function(tooltip)
		GameTooltip_SetTitle(tooltip, tag)
		local desc = CATEGORY_DESCRIPTIONS[tag]
		if tag == UNTAGGED then
			desc = "Toys not in any set"
		end
		if desc and desc ~= "" then
			GameTooltip_AddNormalLine(tooltip, desc)
		end
		local owner = tooltip:GetOwner()
		if owner then
			rcMenuTooltipOwner = owner
			C_Timer.After(0, function()
				if tooltip:GetOwner() == owner and tooltip:IsShown() then
					tooltip:ClearAllPoints()
					tooltip:SetPoint("LEFT", owner, "RIGHT", 0, 0)
				end
			end)
		end
	end)
end

--------------------------------------------------------------------
-- The Sets menu [the header's Sets button]: "New Set" leads, then the
-- custom sets (if any), then a checkbox per set -- shipped then custom
-- -- controlling whether that set is in use. Checked shows it in the
-- rail; unchecking hides it AND retires its macro. Same menu style as
-- the toy right-click menu.
--------------------------------------------------------------------

local function ToggleSetVisibility(tag)
	if rcSettings.hiddenSets[tag] then
		-- Coming back into use: recency sends it to the bottom of its
		-- list (shipped or custom). All/Any/No Set are pinned -- neither
		-- list owns them, so nothing to reorder --
		rcSettings.hiddenSets[tag] = nil
		if IsShippedTag(tag) then
			MoveTagToEnd(rcSettings.shippedOrder, tag)
		elseif tag ~= "All" and tag ~= "Any" and tag ~= UNTAGGED then
			MoveTagToEnd(rcSettings.customTags, tag)
		end
	else
		rcSettings.hiddenSets[tag] = true
		if IsShippedTag(tag) then
			-- Drop from the order too, so a later re-show is judged
			-- fresh (bottom again), not wherever it used to sit --
			for i, t in ipairs(rcSettings.shippedOrder) do
				if t == tag then
					table.remove(rcSettings.shippedOrder, i)
					break
				end
			end
		end
		-- Hidden means fully off: an out-of-use set keeps no macro --
		if rcSettings.categoryEnabled[tag] then
			rcSettings.categoryEnabled[tag] = false
		end
		DeleteCategoryMacro(tag)
	end
	RebuildTagRail()
	-- Falls back to a sane view if the set being viewed was just hidden --
	SelectToyCategory(rcCurrentCategory)
end

rcSetsButton:SetScript("OnClick", function(self)
	local menu = MenuUtil.CreateContextMenu(self, function(owner, rootDescription)
		local function AddEntry(parent, tag, label)
			local checkbox = parent:CreateCheckbox(label or tag,
				function() return not rcSettings.hiddenSets[tag] end,
				function() ToggleSetVisibility(tag) end)
			AttachSetInfoTooltip(checkbox, tag)
		end
		-- "New Set" leads the list. In config mode this drafts a new SHIPPED
		-- set (see AddDefaultTag) instead of a custom one -- custom sets are
		-- hidden from config mode entirely, so creating one here would just
		-- vanish from view --
		rootDescription:CreateButton(rcConfigMode and "+ New Default Set" or "+ New Set", function()
			StaticPopup_Show("RANDOMCOSPLAY_NEW_TAG", nil, nil, rcConfigMode and {isDefaultTag = true} or nil)
		end)
		rootDescription:CreateDivider()
		-- The three pseudo/filter views, ungrouped -- All and Any are
		-- both fully derived, No Set is the complement filter --
		AddEntry(rootDescription, "All")
		AddEntry(rootDescription, "Any")
		AddEntry(rootDescription, UNTAGGED)
		rootDescription:CreateDivider()
		-- Custom sets next, mirroring the rail's display order --
		local customTags = GetCustomTags()
		if #customTags > 0 then
			rootDescription:CreateTitle("Custom Sets")
			for _, tag in ipairs(customTags) do
				AddEntry(rootDescription, tag, CustomSetLabel(tag))
			end
			rootDescription:CreateDivider()
		end
		rootDescription:CreateTitle("Default Sets")
		-- Checkbox rows have no real indent of their own, so each group
		-- is a genuine submenu instead of a flat title + rows -- its
		-- members fly out properly nested under the group name --
		for _, group in ipairs(DEFAULT_SET_GROUPS) do
			local groupMenu = rootDescription:CreateButton(group.header)
			for _, tag in ipairs(group.tags) do
				AddEntry(groupMenu, tag)
			end
		end
		-- Shipped sets not yet slotted into a DEFAULT_SET_GROUPS group --
		-- in practice, only a set just drafted via "+ New Default Set" this
		-- session (see AddDefaultTag). Flat, positioned like Custom Sets,
		-- until a dev files it into a real group and ships it --
		local ungroupedDefaults = GetUngroupedDefaultTags()
		if #ungroupedDefaults > 0 then
			rootDescription:CreateDivider()
			rootDescription:CreateTitle("New Sets")
			for _, tag in ipairs(ungroupedDefaults) do
				AddEntry(rootDescription, tag)
			end
		end
	end)
	-- Anchor the popup's top-left to the button's top-right, rather than
	-- wherever the Menu system's default context-menu placement lands --
	if menu then
		menu:ClearAllPoints()
		menu:SetPoint("TOPLEFT", self, "TOPRIGHT", 2, 0)
	end
end)

--------------------------------------------------------------------
-- Custom tags [user-created labels living in rcSettings.customTags;
-- each reuses the per-toy {list, pool} shape under its own name, so
-- the grid, search, and pool toggles all work unchanged. Shipped tag
-- assignments stay locked outside config mode -- these are the user's
-- own to create, rename, delete, and paint onto toys via right-click]
--------------------------------------------------------------------

local function rcPrintError(msg)
	print("|cffff5555Random Cosplay:|r " .. msg)
end

local function ValidateNewTagName(name)
	name = name and strtrim(name) or ""
	if name == "" then return nil end
	if #name > 24 then
		rcPrintError("Set names are capped at 24 characters.")
		return nil
	end
	if RESERVED_TAG_NAMES[name:lower()] then
		rcPrintError('"' .. name .. '" is a built-in name.')
		return nil
	end
	for _, t in ipairs(GetCustomTags()) do
		if t:lower() == name:lower() then
			rcPrintError('Set "' .. t .. '" already exists.')
			return nil
		end
	end
	return name
end

local function ToyHasTag(toyID, tag)
	local opt = rcOptions[toyID]
	local entry = opt and opt[tag]
	return entry and entry.list and true or false
end

-- True when a toy belongs to no set at all -- RC_DEFAULT_TAGS covers
-- the shipped sets, so "All" (forced onto every toy) doesn't count --
local function ToyIsUntagged(opt)
	if not opt then return true end
	for _, tag in ipairs(RC_DEFAULT_TAGS) do
		local e = opt[tag]
		if e and e.list then return false end
	end
	for _, tag in ipairs(GetCustomTags()) do
		local e = opt[tag]
		if e and e.list then return false end
	end
	return true
end

-- "Any" is the modern rebirth of the old grab-bag idea: instead of a
-- hardcoded four categories, it unions whichever sets -- All, shipped,
-- or custom -- currently maintain a macro (categoryEnabled), pulling in
-- a toy the moment any one of its enabled sets has it pooled. Fully
-- derived, like "All", so there's nothing of its own to store or
-- curate --
local function IsToyInAny(opt)
	if not opt then return false end
	if rcSettings.categoryEnabled["All"] then
		local e = opt["All"]
		if e and e.list and e.pool then return true end
	end
	for _, tag in ipairs(RC_DEFAULT_TAGS) do
		if rcSettings.categoryEnabled[tag] then
			local e = opt[tag]
			if e and e.list and e.pool then return true end
		end
	end
	for _, tag in ipairs(GetCustomTags()) do
		if rcSettings.categoryEnabled[tag] then
			local e = opt[tag]
			if e and e.list and e.pool then return true end
		end
	end
	return false
end

local function GetAnyToyIds()
	local ids = {}
	for i = 1, #rcToys do
		local data = rcToys[i]
		if data.owned and PlayerHasToy(data.id) and C_ToyBox.IsToyUsable(data.id) ~= false
				and IsToyInAny(rcOptions[data.id]) then
			table.insert(ids, data.id)
		end
	end
	return ids
end

-- Hover tooltip for a rail entry: set name, its CATEGORY_DESCRIPTIONS
-- blurb (shipped sets only -- custom sets have no description), and an
-- "active/total toys active" count (e.g. "12/18") -- total in green for
-- a shipped set with nothing left uncollected. "No Set" and "Any" have
-- no list of their own, so they keep a plain single-number count --
function ShowRailTagTooltip(railButton)
	local tag = railButton.tagName
	GameTooltip:SetOwner(railButton, "ANCHOR_NONE")
	GameTooltip:SetPoint("LEFT", railButton, "RIGHT")
	GameTooltip:SetText(tag)
	local desc = CATEGORY_DESCRIPTIONS[tag]
	if tag == UNTAGGED then
		desc = "Toys not in any set"
	end
	if desc and desc ~= "" then
		GameTooltip:AddLine(desc, 1, 1, 1, true)
	end
	local countText
	if tag == UNTAGGED then
		local count = 0
		for i = 1, #rcToys do
			local data = rcToys[i]
			if data.owned and ToyIsUntagged(rcOptions[data.id]) then count = count + 1 end
		end
		countText = count == 1 and "1 toy" or (count .. " toys")
	elseif tag == "Any" then
		local count = 0
		for i = 1, #rcToys do
			local data = rcToys[i]
			if data.owned and IsToyInAny(rcOptions[data.id]) then count = count + 1 end
		end
		countText = count == 1 and "1 toy selected" or (count .. " toys selected")
	else
		-- "Active" is owned toys pooled into rotation -- always scoped to
		-- rcToys/rcOptions, the live per-toy state --
		local active = 0
		for i = 1, #rcToys do
			local data = rcToys[i]
			if data.owned then
				local opt = rcOptions[data.id]
				local entry = opt and opt[tag]
				if entry and entry.list and entry.pool then active = active + 1 end
			end
		end
		-- "Total" is every toy in the set's list, owned or not. Shipped
		-- sets read their total straight from the static defaults catalog
		-- (RC_DEFAULT_TOY_LISTS/PlayerHasToy) so it's accurate even with
		-- "Show All Toys" off, which leaves uncollected toys out of
		-- rcToys/rcOptions entirely. Custom sets have no such catalog, so
		-- they fall back to whatever toys are currently scanned in --
		-- best effort, and the reason custom sets never get the green
		-- "fully collected" treatment below --
		local total, uncollected = 0, false
		if IsShippedTag(tag) then
			for id, list in pairs(RC_DEFAULT_TOY_LISTS) do
				if list[tag] then
					total = total + 1
					if not PlayerHasToy(id) then uncollected = true end
				end
			end
		else
			for i = 1, #rcToys do
				local data = rcToys[i]
				local opt = rcOptions[data.id]
				local entry = opt and opt[tag]
				if entry and entry.list then
					total = total + 1
					if not data.owned then uncollected = true end
				end
			end
		end
		local totalPart = total .. " toys"
		if IsShippedTag(tag) and total > 0 and not uncollected then
			totalPart = GREEN_FONT_COLOR:WrapTextInColorCode(totalPart)
		end
		countText = active .. "/" .. totalPart .. " active"
	end
	GameTooltip:AddLine(countText, 0.7, 0.7, 0.7)
	GameTooltip:Show()
end

-- Painting/unpainting a custom tag on one toy. Adding seeds pool = true
-- so a newly tagged toy is immediately active in that tag's rotation,
-- matching how shipped defaults seed; removing drops the whole entry to
-- keep saves sparse --
local function ToggleCustomToyTag(toyID, tag)
	local opt = rcOptions[toyID]
	if not opt then
		opt = {}
		rcOptions[toyID] = opt
	end
	local entry = opt[tag]
	if entry and entry.list then
		opt[tag] = nil
	else
		opt[tag] = {list = true, pool = true}
	end
	SelectToyCategory(rcCurrentCategory)
end

-- Config-mode-only editing of a shipped tag's assignment; unlike custom
-- tags the entry is kept on removal, preserving the toy's pool state
-- exactly like unchecking it in the config-mode grid does --
local function ToggleShippedToyTag(toyID, tag)
	local opt = rcOptions[toyID]
	if not opt then
		opt = {}
		rcOptions[toyID] = opt
	end
	local entry = opt[tag]
	if not entry then
		opt[tag] = {list = true, pool = true}
	else
		entry.list = not entry.list
	end
	SelectToyCategory(rcCurrentCategory)
end

local function AddCustomTag(name, applyToToyID)
	table.insert(rcSettings.customTags, name)
	if applyToToyID then
		ToggleCustomToyTag(applyToToyID, name)
	end
	RebuildTagRail()
	if not applyToToyID then
		-- Created from the rail button: jump straight into the new (empty)
		-- tag, ready to be filled via right-click from other views --
		SelectToyCategory(name)
	end
end

-- Config mode's counterpart to AddCustomTag: "+ New Set" while curating
-- defaults should draft a new SHIPPED set, not a custom one -- custom sets
-- are deliberately excluded from the defaults export and hidden from config
-- mode entirely (see the rail's rendering), so a custom tag created here
-- would be created, then immediately invisible. This appends straight to the
-- live RC_DEFAULT_TAGS -- not a SavedVariable, so the draft only lasts the
-- session, same as any other in-memory edit -- until it's promoted for real
-- by hand-editing RC_DEFAULT_TAGS/DEFAULT_SET_GROUPS and shipping the
-- Export Defaults output. Marked reserved immediately so nothing else can
-- collide with the name while it's still a draft --
local function AddDefaultTag(name)
	table.insert(RC_DEFAULT_TAGS, name)
	RESERVED_TAG_NAMES[name:lower()] = true
	RebuildTagRail()
	SelectToyCategory(name)
end

local function RenameCustomTag(oldName, newName)
	for i, t in ipairs(rcSettings.customTags) do
		if t == oldName then
			rcSettings.customTags[i] = newName
			break
		end
	end
	for _, opt in pairs(rcOptions) do
		if type(opt) == "table" and opt[oldName] ~= nil then
			opt[newName] = opt[oldName]
			opt[oldName] = nil
		end
	end
	-- Carry the macro across the rename: move the enabled flag, retire
	-- the old name's macro and rotation state, and (if it was active)
	-- bring the macro back up under the new name [ReleaseSetRotationState
	-- and the pool functions are globals defined further down] --
	if rcSettings.categoryEnabled[oldName] ~= nil then
		rcSettings.categoryEnabled[newName] = rcSettings.categoryEnabled[oldName]
		rcSettings.categoryEnabled[oldName] = nil
	end
	if rcSettings.hiddenSets[oldName] then
		rcSettings.hiddenSets[newName] = true
		rcSettings.hiddenSets[oldName] = nil
	end
	DeleteCategoryMacro(oldName)
	ReleaseSetRotationState(oldName)
	if rcSettings.categoryEnabled[newName] then
		RefreshCategoryPool(newName)
		SelectRandomCosplayToy(newName)
	end
	if rcCurrentCategory == oldName then
		rcCurrentCategory = newName
	end
	RebuildTagRail()
	SelectToyCategory(rcCurrentCategory)
end

local function DeleteCustomTag(name)
	for i, t in ipairs(rcSettings.customTags) do
		if t == name then
			table.remove(rcSettings.customTags, i)
			break
		end
	end
	for _, opt in pairs(rcOptions) do
		if type(opt) == "table" then
			opt[name] = nil
		end
	end
	-- Retire the set's macro and settings along with it --
	rcSettings.categoryEnabled[name] = nil
	rcSettings.hiddenSets[name] = nil
	DeleteCategoryMacro(name)
	ReleaseSetRotationState(name)
	RebuildTagRail()
	-- SelectToyCategory falls back to a sane default if the deleted tag
	-- was the one being viewed --
	SelectToyCategory(rcCurrentCategory)
end

-- The rebirth of the old "Any" idea, as a one-shot copy instead of a
-- live union: pulls every toy that's list-true under sourceTag into
-- targetTag, carrying over sourceTag's pool (active) flag for those
-- toys. Merges rather than replaces -- toys already in targetTag but
-- not in sourceTag are left untouched --
local function InheritSetInto(targetTag, sourceTag)
	for _, opt in pairs(rcOptions) do
		if type(opt) == "table" then
			local srcEntry = opt[sourceTag]
			if srcEntry and srcEntry.list then
				opt[targetTag] = {list = true, pool = srcEntry.pool and true or false}
			end
		end
	end
	if rcSettings.categoryEnabled[targetTag] then
		RefreshCategoryPool(targetTag)
	end
	SelectToyCategory(rcCurrentCategory)
end

-- StaticPopup moved its editbox behind a getter in recent clients;
-- support both so a client-version bump doesn't silently break tags --
local function GetDialogEditBox(dialog)
	return dialog.GetEditBox and dialog:GetEditBox() or dialog.editBox
end

-- Shared by both "+ New Set" flows -- data.isDefaultTag routes to
-- AddDefaultTag (config mode, drafting a shipped set) instead of
-- AddCustomTag (normal mode, or config mode's per-toy tag menu isn't
-- reachable here anyway since it lists RC_DEFAULT_TAGS directly) --
local function AddNewTagFromDialog(name, data)
	if data and data.isDefaultTag then
		AddDefaultTag(name)
	else
		AddCustomTag(name, data and data.toyID)
	end
end

StaticPopupDialogs["RANDOMCOSPLAY_NEW_TAG"] = {
	text = "Name the new set:",
	button1 = ACCEPT,
	button2 = CANCEL,
	hasEditBox = 1,
	maxLetters = 24,
	OnAccept = function(dialog, data)
		local name = ValidateNewTagName(GetDialogEditBox(dialog):GetText())
		if name then
			AddNewTagFromDialog(name, data)
		end
	end,
	EditBoxOnEnterPressed = function(editBox)
		local dialog = editBox:GetParent()
		local name = ValidateNewTagName(editBox:GetText())
		if name then
			AddNewTagFromDialog(name, dialog.data)
		end
		dialog:Hide()
	end,
	EditBoxOnEscapePressed = function(editBox) editBox:GetParent():Hide() end,
	timeout = 0,
	whileDead = 1,
	hideOnEscape = 1,
}

StaticPopupDialogs["RANDOMCOSPLAY_RENAME_TAG"] = {
	text = 'Rename set "%s" to:',
	button1 = ACCEPT,
	button2 = CANCEL,
	hasEditBox = 1,
	maxLetters = 24,
	OnShow = function(dialog, data)
		local editBox = GetDialogEditBox(dialog)
		editBox:SetText(data or "")
		editBox:HighlightText()
	end,
	OnAccept = function(dialog, data)
		local name = ValidateNewTagName(GetDialogEditBox(dialog):GetText())
		if name then
			RenameCustomTag(data, name)
		end
	end,
	EditBoxOnEnterPressed = function(editBox)
		local dialog = editBox:GetParent()
		local name = ValidateNewTagName(editBox:GetText())
		if name then
			RenameCustomTag(dialog.data, name)
		end
		dialog:Hide()
	end,
	EditBoxOnEscapePressed = function(editBox) editBox:GetParent():Hide() end,
	timeout = 0,
	whileDead = 1,
	hideOnEscape = 1,
}

StaticPopupDialogs["RANDOMCOSPLAY_DELETE_TAG"] = {
	text = 'Delete set "%s"? Toys keep their other sets.',
	button1 = OKAY,
	button2 = CANCEL,
	OnAccept = function(dialog, data)
		DeleteCustomTag(data)
	end,
	timeout = 0,
	whileDead = 1,
	hideOnEscape = 1,
}

-- Right-click menu on a toy cell: the user's custom sets as checkboxes
-- plus "New set...". Config mode swaps this out for the shipped set
-- assignments instead (locked otherwise) -- custom sets are hidden
-- there entirely, matching the config-mode rail, so the two never get
-- mixed up while curating defaults --
function OpenToyTagMenu(cellButton)
	local toyID = cellButton.toyID
	local toy = rcToysByID[toyID]
	MenuUtil.CreateContextMenu(cellButton, function(owner, rootDescription)
		rootDescription:CreateTitle(toy and toy.name or "Toy")
		if rcConfigMode then
			rootDescription:CreateTitle("Default sets")
			for _, tag in ipairs(RC_DEFAULT_TAGS) do
				rootDescription:CreateCheckbox(tag,
					function() return ToyHasTag(toyID, tag) end,
					function() ToggleShippedToyTag(toyID, tag) end)
			end
		else
			for _, tag in ipairs(GetCustomTags()) do
				rootDescription:CreateCheckbox(CustomSetLabel(tag),
					function() return ToyHasTag(toyID, tag) end,
					function() ToggleCustomToyTag(toyID, tag) end)
			end
			rootDescription:CreateButton("New set...", function()
				StaticPopup_Show("RANDOMCOSPLAY_NEW_TAG", nil, nil, {toyID = toyID})
			end)
		end
	end)
end

-- Right-click menu on a custom tag's rail entry --
function OpenRailTagMenu(railButton)
	local tag = railButton.tagName
	MenuUtil.CreateContextMenu(railButton, function(owner, rootDescription)
		rootDescription:CreateTitle(tag)
		-- "Inherit" flies out into every other set on hover; picking one
		-- merges its toys (and their active/pool state) into this set --
		local inheritMenu = rootDescription:CreateButton("Inherit")
		inheritMenu:CreateButton("All", function() InheritSetInto(tag, "All") end)
		inheritMenu:CreateDivider()
		-- Same nesting the Sets menu uses (see rcSetsButton's OnClick): each
		-- group is a genuine submenu, flying out under its own arrow, instead
		-- of a flat title + indented rows dumped straight into Inherit --
		for _, group in ipairs(DEFAULT_SET_GROUPS) do
			local groupMenu = inheritMenu:CreateButton(group.header)
			for _, srcTag in ipairs(group.tags) do
				local button = groupMenu:CreateButton(srcTag, function() InheritSetInto(tag, srcTag) end)
				-- Name + description, anchored right of the row (see
				-- AttachSetInfoTooltip) --
				AttachSetInfoTooltip(button, srcTag)
			end
		end
		-- Shipped sets not yet slotted into a group (see GetUngroupedDefaultTags
		-- and the matching section in the Sets menu) -- in practice, only a set
		-- just drafted this session via config mode's "+ New Default Set" --
		local ungroupedDefaults = GetUngroupedDefaultTags()
		if #ungroupedDefaults > 0 then
			inheritMenu:CreateDivider()
			for _, srcTag in ipairs(ungroupedDefaults) do
				local button = inheritMenu:CreateButton(srcTag, function() InheritSetInto(tag, srcTag) end)
				AttachSetInfoTooltip(button, srcTag)
			end
		end
		local otherCustomTags = GetCustomTags()
		if #otherCustomTags > 0 then
			inheritMenu:CreateDivider()
			for _, srcTag in ipairs(otherCustomTags) do
				if srcTag ~= tag then
					inheritMenu:CreateButton(CustomSetLabel(srcTag), function()
						InheritSetInto(tag, srcTag)
					end)
				end
			end
		end
		rootDescription:CreateDivider()
		rootDescription:CreateButton("Rename...", function()
			StaticPopup_Show("RANDOMCOSPLAY_RENAME_TAG", tag, nil, tag)
		end)
		rootDescription:CreateButton("Delete", function()
			StaticPopup_Show("RANDOMCOSPLAY_DELETE_TAG", tag, nil, tag)
		end)
	end)
end

-- Right-click menu on a shipped tag's rail entry -- trimmed down to just
-- Hide, since Rename/Delete/Inherit don't apply to shipped sets. Behaves
-- exactly like unchecking the set in the Sets menu (see ToggleSetVisibility) --
function OpenDefaultSetRailMenu(railButton)
	local tag = railButton.tagName
	MenuUtil.CreateContextMenu(railButton, function(owner, rootDescription)
		rootDescription:CreateTitle(tag)
		rootDescription:CreateButton("Hide", function() ToggleSetVisibility(tag) end)
	end)
end

-- Description [its own line in the header band, above the Sets button
-- and the search box]
local rcDesc = rcTabToys:CreateFontString(nil, "OVERLAY", "GameFontNormal")
rcDesc:SetPoint("TOPLEFT", rcContent, "TOPLEFT", 15, -48)
rcDesc:SetPoint("RIGHT", rcContent, "TOPRIGHT", -15, 0)
rcDesc:SetJustifyH("LEFT")
rcDesc:SetText(rcConfigMode
	and "Toggle which toys are candidates for the selected set's list. Right-click a toy for its sets."
	or "Choose/create a set: Left-click toggles, Right-click configs, Middle-click uses.")
rcDesc:SetFont("Fonts\\FRIZQT__.TTF", 13)

-- Show-all-toys setting [beside the search box, over the grid; wired up
-- below, once BuildToyList/RebuildToyRows exist]
local rcShowAllToysCheck = CreateFrame("CheckButton", nil, rcTabToys, "UICheckButtonTemplate")
rcShowAllToysCheck:SetPoint("LEFT", rcSearchBox, "RIGHT", 8, 0)
rcShowAllToysCheck:SetSize(25, 25)
rcShowAllToysCheck.Text:SetText(" Uncollected")
rcShowAllToysCheck.Text:SetTextColor(1, 1, 1, 1)
rcShowAllToysCheck.Text:SetFont("Fonts\\FRIZQT__.TTF", 12)

-- Sort the player's Toy Box favorites to the top of the grid [wired up
-- below alongside the show-all toggle] --
local rcFavoritesFirstCheck = CreateFrame("CheckButton", nil, rcTabToys, "UICheckButtonTemplate")
rcFavoritesFirstCheck:SetPoint("LEFT", rcShowAllToysCheck.Text, "RIGHT", 8, 0)
rcFavoritesFirstCheck:SetSize(25, 25)
rcFavoritesFirstCheck.Text:SetText(" Favorites")
rcFavoritesFirstCheck.Text:SetTextColor(1, 1, 1, 1)
rcFavoritesFirstCheck.Text:SetFont("Fonts\\FRIZQT__.TTF", 12)

-- Narrows the grid to only toys currently on cooldown [wired up below;
-- the filter itself lives in ReflowToyGrid] --
local rcOnCooldownCheck = CreateFrame("CheckButton", nil, rcTabToys, "UICheckButtonTemplate")
rcOnCooldownCheck:SetPoint("LEFT", rcFavoritesFirstCheck.Text, "RIGHT", 8, 0)
rcOnCooldownCheck:SetSize(25, 25)
rcOnCooldownCheck.Text:SetText(" On Cooldown")
rcOnCooldownCheck.Text:SetTextColor(1, 1, 1, 1)
rcOnCooldownCheck.Text:SetFont("Fonts\\FRIZQT__.TTF", 12)

-- The 25px squares are small targets, so make each label a hotspot too: an
-- invisible button sized to the label forwards the click to its checkbox and
-- runs the very same OnClick the square would. That handler is assigned much
-- further down, so it's looked up at click time rather than captured here.
-- No sound, matching the squares -- their SetScript replaces the template's
-- OnClick, so a direct square click is silent as well.
local function MakeCheckLabelClickable(check)
	local hit = CreateFrame("Button", nil, check:GetParent())
	hit:SetAllPoints(check.Text)
	hit:SetFrameLevel(check:GetFrameLevel() + 1)
	hit:RegisterForClicks("LeftButtonUp")
	hit:SetScript("OnClick", function()
		check:SetChecked(not check:GetChecked())
		local onClick = check:GetScript("OnClick")
		if onClick then onClick(check) end
	end)
	-- Same highlight cue the squares give, so the label reads as clickable --
	hit:SetScript("OnEnter", function() check.Text:SetTextColor(1, 0.82, 0) end)
	hit:SetScript("OnLeave", function() check.Text:SetTextColor(1, 1, 1, 1) end)
	return hit
end
MakeCheckLabelClickable(rcShowAllToysCheck)
MakeCheckLabelClickable(rcFavoritesFirstCheck)
MakeCheckLabelClickable(rcOnCooldownCheck)

-- Scroll Frame [starts to the right of the set rail, with breathing
-- room so the grid doesn't crowd the rail's edge]
local rcOptionsScroll = CreateFrame("ScrollFrame", nil, rcTabToys, "UIPanelScrollFrameTemplate")
rcOptionsScroll:SetPoint("TOPLEFT", RAIL_WIDTH + 25, -28)
-- 45, not lower: rcDivider hangs 10px below this frame and must clear
-- the Select/Deselect buttons (top edge at y=30) --
rcOptionsScroll:SetPoint("BOTTOMRIGHT", -20, 45)

-- Divider
local rcDivider = rcOptionsScroll:CreateLine()
rcDivider:SetStartPoint("BOTTOMLEFT", 0, -10)
rcDivider:SetEndPoint("BOTTOMRIGHT", 0, -10)
rcDivider:SetColorTexture(0.25, 0.25, 0.25, 1)
rcDivider:SetThickness(1.2)

-- Scroll Frame child
local rcScrollChild = CreateFrame("Frame")
rcOptionsScroll:SetScrollChild(rcScrollChild)
rcScrollChild:SetWidth(COMMON_WIDTH - 65 - RAIL_WIDTH)
rcScrollChild:SetHeight(1)

--------------------------------------------------------------------
-- Toy row buttons [visual copied from OPie's Custom Ring "Toys" slice
-- picker: quickslot-bordered icon + name + tooltip, in a 2-column grid],
-- but click behaves as an on/off toggle rather than "add to ring", and
-- toggles membership in whichever category is currently selected above.
--------------------------------------------------------------------

local COLS = 3
local GRID_WIDTH = COMMON_WIDTH - 65 - RAIL_WIDTH
local COL_OFFSET = math.floor(GRID_WIDTH / COLS)
local ROW_WIDTH, ROW_HEIGHT, ROW_STEP, ICON_SIZE = COL_OFFSET - 6, 42, 44, 28

local function PlayCheckboxSound(self)
	PlaySound(SOUNDKIT[self:GetChecked() and "IG_MAINMENU_OPTION_CHECKBOX_ON" or "IG_MAINMENU_OPTION_CHECKBOX_OFF"])
end

-- Sole visual for the checked state (the cells deliberately set no
-- checked texture -- a glow over the icon was too loud): frames the
-- whole cell, border and background both, so a checked toy is obviously
-- checked without anything covering its icon.
local DEFAULT_BORDER_COLOR = {0.3, 0.3, 0.3, 1}
local SELECTED_BORDER_COLOR = {1, 0.82, 0, 1}
local function UpdateToyCellSelection(f)
	local selected = f:GetChecked() and true or false
	local color = selected and SELECTED_BORDER_COLOR or DEFAULT_BORDER_COLOR
	f.borderTop:SetColorTexture(unpack(color))
	f.borderBottom:SetColorTexture(unpack(color))
	f.borderLeft:SetColorTexture(unpack(color))
	f.borderRight:SetColorTexture(unpack(color))
	f.cellBg:SetColorTexture(1, 1, 1, selected and 0.14 or 0.06)
end

-- The item-cooldown global was folded into C_Item; keep a fallback --
local GetToyCooldown = (C_Item and C_Item.GetItemCooldown) or GetItemCooldown

-- Whether a toy is actively on cooldown, plus the raw start/duration for the
-- swipe. Shared by the cell display and the "On cooldown" grid filter so the
-- two never disagree about what counts as on cooldown --
local function ToyCooldownInfo(id)
	local start, duration, enable = GetToyCooldown(id)
	if enable ~= 0 and start and start > 0 and duration and duration > 0 then
		return true, start, duration
	end
	return false
end

-- Mirrors a toy's item cooldown onto its cell icon. Only owned toys have a
-- real cooldown; everything else clears the swipe. Safe in combat (SetCooldown
-- and Clear are display-only, not protected) so cooldowns keep updating even
-- while the protected grid layout is frozen mid-combat --
local function UpdateToyCellCooldown(f)
	if not (f.toyID and f.owned) then
		f.cooldown:Clear()
		return
	end
	local onCD, start, duration = ToyCooldownInfo(f.toyID)
	if onCD then
		f.cooldown:SetCooldown(start, duration)
	else
		f.cooldown:Clear()
	end
end

-- Cooldown countdown numbers default to a size tuned for action-bar buttons,
-- which overruns a 28px toy icon -- give them a smaller font object of our
-- own. Outlined so they stay legible against the dark cooldown swipe --
local rcCooldownFont = CreateFont("RandomCosplayCooldownFont")
rcCooldownFont:SetFont("Fonts\\FRIZQT__.TTF", 11, "OUTLINE")
rcCooldownFont:SetTextColor(1, 0.82, 0)

-- Darker background for the toy hover tooltip -- the default is fairly
-- see-through against the grid, which hurts readability. A plain texture
-- drawn over GameTooltip's own background, rather than recoloring its
-- backdrop directly -- this client's tooltip doesn't consistently expose
-- SetBackdropColor/GetBackdropColor, and this way there's no shared state
-- to restore on other tooltips either: just Show/Hide alongside ours --
local rcTooltipDarken = GameTooltip:CreateTexture(nil, "BACKGROUND", nil, 1)
rcTooltipDarken:SetAllPoints(GameTooltip)
rcTooltipDarken:SetColorTexture(0, 0, 0, 0.6)
rcTooltipDarken:Hide()

local function CreateToyButtonShell(parent)
	-- SecureActionButtonTemplate so a middle-click can fire the toy directly
	-- (using a toy is a protected action). The "toy"/type3 attributes are set
	-- per-cell in RebuildToyRows; our own curation clicks ride on a HookScript
	-- below so the template's secure OnClick isn't clobbered. The cost of the
	-- secure template: the cell is now a protected frame, so it can't be moved
	-- or shown/hidden in combat -- RebuildToyRows and ReflowToyGrid both bail
	-- out during combat and re-run once it ends (see PLAYER_REGEN_ENABLED) --
	local f = CreateFrame("CheckButton", nil, parent, "SecureActionButtonTemplate")
	f:SetSize(ROW_WIDTH, ROW_HEIGHT)

	-- Subtle cell background so each toy reads as a contained card
	-- instead of floating in empty space --
	f.cellBg = f:CreateTexture(nil, "BACKGROUND", nil, -2)
	f.cellBg:SetAllPoints(f)
	f.cellBg:SetColorTexture(1, 1, 1, 0.06)

	-- Thin border, same grey tone as the dividers used elsewhere in this UI
	-- -- stored on f (not local) so UpdateToyCellSelection can recolor them
	-- when this cell is checked --
	local borderColor = DEFAULT_BORDER_COLOR
	f.borderTop = f:CreateTexture(nil, "BORDER")
	local borderTop = f.borderTop
	borderTop:SetColorTexture(unpack(borderColor))
	borderTop:SetPoint("TOPLEFT", 0, 0)
	borderTop:SetPoint("TOPRIGHT", 0, 0)
	borderTop:SetHeight(1)
	f.borderBottom = f:CreateTexture(nil, "BORDER")
	local borderBottom = f.borderBottom
	borderBottom:SetColorTexture(unpack(borderColor))
	borderBottom:SetPoint("BOTTOMLEFT", 0, 0)
	borderBottom:SetPoint("BOTTOMRIGHT", 0, 0)
	borderBottom:SetHeight(1)
	f.borderLeft = f:CreateTexture(nil, "BORDER")
	local borderLeft = f.borderLeft
	borderLeft:SetColorTexture(unpack(borderColor))
	borderLeft:SetPoint("TOPLEFT", 0, 0)
	borderLeft:SetPoint("BOTTOMLEFT", 0, 0)
	borderLeft:SetWidth(1)
	f.borderRight = f:CreateTexture(nil, "BORDER")
	local borderRight = f.borderRight
	borderRight:SetColorTexture(unpack(borderColor))
	borderRight:SetPoint("TOPRIGHT", 0, 0)
	borderRight:SetPoint("BOTTOMRIGHT", 0, 0)
	borderRight:SetWidth(1)

	f.icon = f:CreateTexture(nil, "ARTWORK")
	f.icon:SetSize(ICON_SIZE, ICON_SIZE)
	f.icon:SetPoint("LEFT", 3, 0)

	-- Quickslot-style border, same textures OPie uses for its action icons,
	-- dimmed to half so the ring doesn't outshine the icon itself --
	local bg = f:CreateTexture(nil, "BACKGROUND", nil, -1)
	bg:SetTexture("Interface/Buttons/UI-EmptySlot-Disabled")
	bg:SetPoint("CENTER", f.icon, "CENTER")
	bg:SetSize(1.5*ICON_SIZE, 1.5*ICON_SIZE)
	bg:SetVertexColor(0.5, 0.5, 0.5)
	local edge = f:CreateTexture(nil, "OVERLAY", nil, -1)
	edge:SetTexture("Interface/Buttons/UI-Quickslot2")
	edge:SetSize(1.625*ICON_SIZE, 1.625*ICON_SIZE)
	edge:SetPoint("CENTER", f.icon, "CENTER", 0.25, -0.25)
	edge:SetVertexColor(0.5, 0.5, 0.5)
	local mask = f:CreateMaskTexture()
	mask:SetTexture("Interface/FrameGeneral/UIFrameIconMask")
	mask:SetAllPoints(f.icon)
	f.icon:AddMaskTexture(mask)

	-- Cooldown swipe mirroring the toy's item cooldown. The Cooldown frame
	-- animates itself down once given a start/duration, so it only needs
	-- (re)setting when a cooldown starts or the cell is rebound to another
	-- toy -- see UpdateToyCellCooldown / RefreshToyCooldowns. Mouse stays
	-- disabled so it never eats the cell's clicks or hover --
	f.cooldown = CreateFrame("Cooldown", nil, f, "CooldownFrameTemplate")
	f.cooldown:SetAllPoints(f.icon)
	f.cooldown:SetDrawEdge(false)
	f.cooldown:EnableMouse(false)
	if f.cooldown.SetCountdownFont then
		f.cooldown:SetCountdownFont("RandomCosplayCooldownFont")
	end

	-- Toy Box favorite star, riding the icon's top-left corner -- same
	-- texture the Collections Journal stamps on favorites. Shown per-toy
	-- in RebuildToyRows --
	f.favorite = f:CreateTexture(nil, "OVERLAY")
	f.favorite:SetTexture("Interface/Common/FavoritesIcon")
	f.favorite:SetSize(18, 18)
	f.favorite:SetPoint("CENTER", f.icon, "TOPLEFT", 3, -3)
	f.favorite:Hide()

	-- Hover highlight only -- no checked glow over the icon; selected
	-- state is carried entirely by the cell border and background (see
	-- UpdateToyCellSelection) --
	f:SetHighlightTexture("Interface/Buttons/ButtonHilight-Square")
	f:GetHighlightTexture():SetBlendMode("ADD")
	f:GetHighlightTexture():SetAllPoints(f.icon)

	-- Full width of the column, allowed to wrap to a second line instead
	-- of being truncated. In config mode, a small tag line sits below it
	-- listing which other categories this toy is already assigned to --
	-- outside config mode there's no tag line, so the name is vertically
	-- centered against the icon instead of pinned to the top.
	f.name = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	f.name:SetNonSpaceWrap(true)
	f.name:SetPoint("RIGHT", -2, 0)
	f.name:SetJustifyH("LEFT")
	if rcConfigMode then
		f.name:SetHeight(ROW_HEIGHT - 14)
		f.name:SetJustifyV("TOP")
		f.name:SetPoint("TOPLEFT", ICON_SIZE + 7, -2)
	else
		f.name:SetHeight(ROW_HEIGHT - 4)
		f.name:SetJustifyV("MIDDLE")
		f.name:SetPoint("LEFT", ICON_SIZE + 7, 0)
	end

	-- Abbreviation tags are only meaningful while curating lists in config
	-- mode -- outside it they're just clutter, so the fontstring is never
	-- shown (and RebuildToyRows skips computing its text entirely) --
	f.tags = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	f.tags:SetPoint("BOTTOMLEFT", ICON_SIZE + 7, 2)
	f.tags:SetPoint("RIGHT", -2, 0)
	f.tags:SetJustifyH("LEFT")
	f.tags:SetShown(rcConfigMode)

	f:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_NONE")
		GameTooltip:SetPoint("TOPLEFT", self, "TOPRIGHT")
		GameTooltip:SetToyByItemID(self.toyID)
		rcTooltipDarken:Show()
		GameTooltip:Show()
	end)
	f:SetScript("OnLeave", function()
		GameTooltip:Hide()
		rcTooltipDarken:Hide()
	end)
	-- Right-clicks (menu) fire on the up phase. Everything that can fire a toy
	-- goes on the DOWN phase -- like the set macros' secure buttons, toys only
	-- trigger on down -- so both the plain left-click (curation, no secure
	-- action) and the toy-firing clicks (middle, and Shift+Left via the
	-- shift-type1 attribute set in RebuildToyRows) live on LeftButtonDown /
	-- MiddleButtonDown. Single-phase per button keeps the CheckButton's auto
	-- toggle firing exactly once --
	f:RegisterForClicks("LeftButtonDown", "RightButtonUp", "MiddleButtonDown")
	-- HookScript, not SetScript: the secure template installs its own OnClick
	-- to fire the toy (middle-click and Shift+Left, owned toys only -- see
	-- RebuildToyRows), and this insecure hook runs after it for curation and
	-- the uncollected fallback --
	f:HookScript("OnClick", function(self, mouseButton)
		if mouseButton == "MiddleButton" or (mouseButton == "LeftButton" and IsShiftKeyDown()) then
			-- Middle-click and Shift+Left both mean "use this toy". Owned toys
			-- were just fired by the secure OnClick above; nothing to do but
			-- undo the CheckButton's automatic toggle (neither curates). Unowned
			-- toys have no secure action, so fall back to opening the Toy Box
			-- searched to this toy instead --
			self:SetChecked(not self:GetChecked())
			if not self.owned then
				OpenToyInToyBox(self.toyID)
			end
			return
		end
		if mouseButton == "RightButton" then
			-- A CheckButton flips its checked state on ANY registered click
			-- before OnClick runs -- undo that, right-click is menu-only --
			self:SetChecked(not self:GetChecked())
			UpdateToyCellSelection(self)
			OpenToyTagMenu(self)
			return
		end
		if rcCurrentCategory == UNTAGGED or rcCurrentCategory == "Any" then
			-- Pure filter views, nothing stored under either name -- No
			-- Set has no pool to toggle, and Any is fully derived from
			-- whichever sets are enabled; right-click a toy's own set(s)
			-- from another view to change what lands here --
			self:SetChecked(false)
			UpdateToyCellSelection(self)
			return
		end
		if not self.owned and not rcConfigMode then
			-- Uncollected toys can only be pre-added to a category's list
			-- (config mode), not activated in its pool -- you can't use
			-- a toy you don't have yet --
			self:SetChecked(false)
			UpdateToyCellSelection(self)
			return
		end
		PlayCheckboxSound(self)
		local opt = rcOptions[self.toyID]
		if not opt then
			opt = {}
			rcOptions[self.toyID] = opt
		end
		local entry = opt[rcCurrentCategory]
		if not entry then
			entry = {list = false, pool = false}
			opt[rcCurrentCategory] = entry
		end
		if rcConfigMode then
			entry.list = self:GetChecked() and true or false
		else
			entry.pool = self:GetChecked() and true or false
		end
		UpdateToyCellSelection(self)
		if not rcConfigMode then
			ReflowToyGrid()
		end
	end)

	return f
end

-- Reuse row frames across rescans instead of recreating them --
local rcToyButtons = {}
local function GetOrCreateToyButton(i)
	if not rcToyButtons[i] then
		rcToyButtons[i] = CreateToyButtonShell(rcScrollChild)
	end
	return rcToyButtons[i]
end

--------------------------------------------------------------------
-- Positions only the rows matching the current search text, in order,
-- and hides the rest. Select All / Deselect All still act on every toy.
--------------------------------------------------------------------

-- Shown when the grid comes up empty -- mostly so a brand-new custom
-- tag explains how to fill itself instead of just sitting blank --
local rcEmptyHint = rcTabToys:CreateFontString(nil, "OVERLAY", "GameFontDisable")
rcEmptyHint:SetPoint("CENTER", rcOptionsScroll, "CENTER", 0, 20)
rcEmptyHint:SetJustifyH("CENTER")
rcEmptyHint:Hide()

-- Search also matches a toy's tooltip text -- both its compact tooltip
-- lines (flavor text, "Use:" line) AND its linked spell's full
-- description, which is where most of the actual detail lives (a
-- toy's own tooltip line is often just a short "Use:" summary; the
-- spell description behind it -- data.spellId, already resolved in
-- BuildToyList -- is the fuller text, and is what a word like "cook"/
-- "cooking" is actually far more likely to appear in). Neither source
-- is cheap to fetch, so the combined text is memoized per toy the first
-- time it's needed -- a search box redraw shouldn't be re-querying on
-- every keystroke for toys whose name already matched (the "or" below
-- short-circuits past this call whenever it can). Only cached once both
-- sources have actually resolved; toys still loading are retried on the
-- next search rather than getting stuck with a half-empty cache entry --
local rcToyTooltipTextCache = {}
local function GetToyTooltipText(toyID, spellId)
	local cached = rcToyTooltipTextCache[toyID]
	if cached then return cached end
	local parts = {}
	local haveTooltip = false
	local info = C_TooltipInfo.GetToyByItemID(toyID)
	if info and info.lines then
		haveTooltip = true
		for _, line in ipairs(info.lines) do
			if line.leftText then table.insert(parts, line.leftText) end
			if line.rightText then table.insert(parts, line.rightText) end
		end
	end
	local haveDesc = not spellId
	if spellId then
		local desc = C_Spell.GetSpellDescription(spellId)
		if desc and desc ~= "" then
			table.insert(parts, desc)
			haveDesc = true
		end
	end
	local text = table.concat(parts, " "):lower()
	if haveTooltip and haveDesc then
		rcToyTooltipTextCache[toyID] = text
	end
	return text
end

-- Search also matches by set/tag name -- e.g. typing "flair" turns up
-- every toy currently in the Flair set, regardless of which view you're
-- browsing. Only sets the toy actually belongs to (list = true) count --
local function ToyMatchesSetNameSearch(toyID, query)
	local opt = rcOptions[toyID]
	if not opt then return false end
	for _, tag in ipairs(RC_DEFAULT_TAGS) do
		local e = opt[tag]
		if e and e.list and tag:lower():find(query, 1, true) then return true end
	end
	for _, tag in ipairs(GetCustomTags()) do
		local e = opt[tag]
		if e and e.list and tag:lower():find(query, 1, true) then return true end
	end
	return false
end

-- Set true when a grid refresh is requested during combat, since the toy
-- cells are protected (secure template) and can't be moved/shown/hidden then.
-- PLAYER_REGEN_ENABLED replays the refresh once combat ends --
local rcRefreshDeferred = false

function ReflowToyGrid()
	if InCombatLockdown() then rcRefreshDeferred = true return end
	local query = rcSearchBox:GetText():lower()
	local shown = 0
	for i = 1, #rcToys do
		local row = rcToyButtons[i]
		local data = rcToys[i]
		local matchesSearch = query == "" or data.name:lower():find(query, 1, true)
			or GetToyTooltipText(data.id, data.spellId):find(query, 1, true)
			or ToyMatchesSetNameSearch(data.id, query)
		local inList = true
		if rcCurrentCategory == UNTAGGED then
			-- The one filter that applies in config mode too -- its whole
			-- point is spotting toys that slipped through curation --
			inList = ToyIsUntagged(rcOptions[data.id])
		elseif rcCurrentCategory == "Any" then
			inList = IsToyInAny(rcOptions[data.id])
		else
			-- Filters in config mode too now -- selecting a set (any set
			-- but All) reviews just what's already checked into its list,
			-- same as normal mode. All's list is forced true for every
			-- toy (see SyncNewToysIntoOptions), so selecting All is what
			-- gets you the unfiltered "browse everything, check new toys
			-- into a category" view while curating --
			local opt = rcOptions[data.id]
			local entry = opt and opt[rcCurrentCategory]
			inList = entry and entry.list and true or false
		end
		-- "On cooldown" filter: only owned toys that are actively ticking. An
		-- unowned toy is never on cooldown, so it's always excluded here --
		local passesCooldown = true
		if rcSettings.onCooldownOnly then
			passesCooldown = data.owned and ToyCooldownInfo(data.id) or false
		end
		if matchesSearch and inList and passesCooldown then
			shown = shown + 1
			local col = (shown - 1) % COLS
			local r = math.floor((shown - 1) / COLS)
			row:ClearAllPoints()
			row:SetPoint("TOPLEFT", 2 + col * COL_OFFSET, -(r * ROW_STEP))
			row:Show()
		else
			row:Hide()
		end
	end
	rcScrollChild:SetHeight(math.max(1, math.ceil(shown / COLS) * ROW_STEP))

	if shown == 0 then
		local railBtn = rcRailButtonByTag[rcCurrentCategory]
		if rcSettings.onCooldownOnly and query == "" then
			rcEmptyHint:SetText("No toys are on cooldown right now.")
		elseif query ~= "" then
			rcEmptyHint:SetText("No matching toys.")
		elseif rcCurrentCategory == UNTAGGED then
			rcEmptyHint:SetText("Every toy is in at least one set.")
		elseif rcCurrentCategory == "Any" then
			rcEmptyHint:SetText("No set is currently maintaining a macro.")
		elseif railBtn and railBtn.isCustom then
			rcEmptyHint:SetText('No toys in "' .. rcCurrentCategory .. '" yet.\n\nRight-click any toy in another view\nto add/remove to your sets.')
		else
			rcEmptyHint:SetText("No toys here yet.")
		end
		rcEmptyHint:Show()
	else
		rcEmptyHint:Hide()
	end
end
rcSearchBox:SetScript("OnTextChanged", function(self)
	SearchBoxTemplate_OnTextChanged(self)
	ReflowToyGrid()
end)

--------------------------------------------------------------------
-- Binds current rcToys/rcOptions data (for rcCurrentCategory) onto
-- the (reused) row frames
--------------------------------------------------------------------
-- Re-syncs every cell's cooldown swipe. Cheap and non-protected, so unlike
-- RebuildToyRows it's fine to run in combat; it bails immediately when the
-- panel is hidden, which is the common case while these cooldown events (which
-- fire constantly) are flying. All cells are updated -- not just visible ones --
-- so that when the "On cooldown" filter later shows a cell it already carries
-- the right swipe --
local function RefreshToyCooldowns()
	if not rcContent:IsVisible() then return end
	for i = 1, #rcToyButtons do
		UpdateToyCellCooldown(rcToyButtons[i])
	end
end

-- SPELL_UPDATE_COOLDOWN can fire many times a second, so coalesce the bursts
-- into at most one grid-wide refresh per 100ms. Skips scheduling entirely
-- while the panel is hidden (the swipes animate themselves regardless). While
-- the "On cooldown" filter is active, a cooldown starting or ending changes
-- which toys qualify, so re-run the grid filter too --
local rcCooldownRefreshScheduled = false
local function RequestCooldownRefresh()
	if rcCooldownRefreshScheduled or not rcContent:IsVisible() then return end
	rcCooldownRefreshScheduled = true
	C_Timer.After(0.1, function()
		rcCooldownRefreshScheduled = false
		RefreshToyCooldowns()
		if rcSettings.onCooldownOnly then
			ReflowToyGrid()
		end
	end)
end

local function RebuildToyRows()
	if InCombatLockdown() then rcRefreshDeferred = true return end
	for i = 1, #rcToys do
		local data = rcToys[i]
		local f = GetOrCreateToyButton(i)
		f.toyID = data.id
		f.owned = data.owned
		-- Bind (or clear) the "use this toy" secure action for both triggers:
		-- middle-click (type3) and Shift+Left (shift-type1), sharing the one
		-- "toy" value. Only owned toys get it -- you can't use one you don't
		-- have, so those fall through to the Toy Box search in the click hook.
		-- Safe to SetAttribute here because RebuildToyRows bails while in combat --
		if data.owned then
			f:SetAttribute("type3", "toy")
			f:SetAttribute("shift-type1", "toy")
			f:SetAttribute("toy", data.id)
		else
			f:SetAttribute("type3", nil)
			f:SetAttribute("shift-type1", nil)
			f:SetAttribute("toy", nil)
		end
		f.icon:SetTexture(data.icon)
		f.icon:SetDesaturated(not data.owned)
		f.favorite:SetShown(data.favorited and true or false)
		f.name:SetText(data.name)
		f.name:SetTextColor(data.owned and 1 or 0.5, data.owned and 1 or 0.5, data.owned and 1 or 0.5)
		local opt = rcOptions[data.id]
		local flag
		if rcCurrentCategory == "Any" then
			flag = IsToyInAny(opt)
		else
			local entry = opt and opt[rcCurrentCategory]
			flag = entry and (rcConfigMode and entry.list or entry.pool)
		end
		f:SetChecked((data.owned or rcConfigMode) and flag and true or false)
		UpdateToyCellSelection(f)

		if rcConfigMode then
			-- Iterating RC_DEFAULT_TAGS rather than CATEGORIES also keeps
			-- "All" out of this line -- every toy has it, so it says nothing --
			local otherCats = {}
			if opt then
				for _, c in ipairs(RC_DEFAULT_TAGS) do
					if c ~= rcCurrentCategory then
						local e = opt[c]
						if e and e.list then table.insert(otherCats, CATEGORY_ABBR[c] or c) end
					end
				end
				for _, c in ipairs(GetCustomTags()) do
					if c ~= rcCurrentCategory then
						local e = opt[c]
						if e and e.list then table.insert(otherCats, c) end
					end
				end
			end
			f.tags:SetText(#otherCats > 0 and ("Also: " .. table.concat(otherCats, ", ")) or "")
		end
	end
	for i = #rcToys + 1, #rcToyButtons do
		rcToyButtons[i]:Hide()
	end
	ReflowToyGrid()
	RefreshToyCooldowns()
end

-- Global so closures compiled earlier in the file can call it by name --
-- Lua resolves that lookup at call time, not when they were created --
function SelectToyCategory(tag)
	-- Falls back to a sane view when asked for a set with no rail entry
	-- (just hidden via the Sets menu, or a custom set that was just
	-- deleted): "All" when visible, else the first entry still in the
	-- rail --
	if not rcRailButtonByTag[tag] then
		tag = rcConfigMode and "Full" or "All"
		if not rcRailButtonByTag[tag] then
			-- Even "All" is hidden -- take the rail's topmost entry
			-- (rcRailButtons is in display order) --
			for _, b in ipairs(rcRailButtons) do
				if b:IsShown() then tag = b.tagName break end
			end
		end
	end
	rcCurrentCategory = tag
	for name, b in pairs(rcRailButtonByTag) do
		if name == tag then b:LockHighlight() else b:UnlockHighlight() end
	end
	RebuildToyRows()
end

-- First build of the rail: custom tags aren't loaded yet (saved
-- variables arrive at ADDON_LOADED, which rebuilds), but this puts the
-- shipped tags up and applies the initial selection highlight --
RebuildTagRail()

local function SyncNewToysIntoOptions()
	for i = 1, #rcToys do
		local id = rcToys[i].id
		local opt = rcOptions[id]
		if type(opt) == "boolean" then
			-- migrate from the oldest single-pool format
			local converted = {}
			for _, cat in ipairs(CATEGORIES) do converted[cat] = {list = opt, pool = opt} end
			opt = converted
			rcOptions[id] = opt
		elseif type(opt) ~= "table" then
			opt = {}
			rcOptions[id] = opt
		end
		-- "Any" is fully derived (see GetAnyToyIds) -- it never stores
		-- per-toy data of its own, so wipe any stale entry an old save
		-- (from when it briefly had its own storage) might still carry --
		opt["Any"] = nil
		for _, cat in ipairs(CATEGORIES) do
			do
				local entry = opt[cat]
				if type(entry) == "boolean" then
					-- migrate from the single-flag-per-category format
					opt[cat] = {list = entry, pool = entry}
				elseif type(entry) ~= "table" then
					-- First time we've seen this toy in this category (fresh
					-- install, or a toy just acquired). Seed both flags from the
					-- shipped default: list = true makes it a candidate, and
					-- pool = true activates it straight into rotation, so an
					-- enabled category works out of the box instead of showing
					-- an empty pool until the user hand-toggles every toy. Toys
					-- not shipped in this category seed to false/false as before.
					local shipped = RC_DEFAULT_TOY_LISTS[id]
					local seedList = shipped and shipped[cat] or false
					opt[cat] = {list = seedList, pool = seedList}
				else
					if entry.list == nil then entry.list = false end
					if entry.pool == nil then entry.pool = false end
				end

				-- "All" means literally every toy -- it ignores curated/shipped
				-- list membership entirely and is always considered "in the
				-- list", so nothing needs to be individually checked into it --
				if cat == "All" then
					opt[cat].list = true
				end
			end
		end

		-- Shipped tag membership is curated via the defaults file and
		-- locked in the UI, so it's authoritative on every load -- NOT
		-- just seeded at first sight like it used to be. Without this, a
		-- defaults update never reaches an existing save: entries seeded
		-- under an older defaults file kept their stale list flags
		-- forever (the "shipped six show nothing on machines with old
		-- saved variables" bug). Pool stays the player's own: preserved
		-- wherever the toy keeps its tag, seeded active when a defaults
		-- update newly grants one. Config mode is exempt from the
		-- reconcile -- that's where the defaults themselves get curated,
		-- and forcing them back on every load would wipe un-exported
		-- work between Export Defaults runs.
		local shipped = RC_DEFAULT_TOY_LISTS[id]
		for _, tag in ipairs(RC_DEFAULT_TAGS) do
			local shouldHave = shipped and shipped[tag] and true or false
			local entry = opt[tag]
			if not entry then
				-- First sight of this toy/tag pair (tags beyond the six
				-- macro categories stay sparse -- no entry until one is
				-- warranted) --
				if shouldHave then
					opt[tag] = {list = true, pool = true}
				end
			elseif not rcConfigMode and (entry.list and true or false) ~= shouldHave then
				entry.list = shouldHave
				if shouldHave then
					entry.pool = true
				end
			end
		end
	end
end

-- Moves saved data from a renamed category's old key to its new one
-- (see CATEGORY_RENAMES above), and deletes the now-stale macro left
-- behind under the old name --
local function MigrateCategoryRenames()
	for oldName, newName in pairs(CATEGORY_RENAMES) do
		if rcSettings.categoryEnabled[oldName] ~= nil then
			if rcSettings.categoryEnabled[newName] == nil then
				rcSettings.categoryEnabled[newName] = rcSettings.categoryEnabled[oldName]
			end
			rcSettings.categoryEnabled[oldName] = nil
		end

		for _, opt in pairs(rcOptions) do
			if type(opt) == "table" and opt[oldName] ~= nil then
				if opt[newName] == nil then
					opt[newName] = opt[oldName]
				end
				opt[oldName] = nil
			end
		end

		local oldMacroIndex = GetMacroIndexByName(oldName)
		if oldMacroIndex > 0 then
			DeleteMacro(oldMacroIndex)
		end
	end
end

rcShowAllToysCheck:SetScript("OnClick", function(self)
	rcSettings.showAllToys = self:GetChecked() and true or false
	BuildToyList()
	SyncNewToysIntoOptions()
	RebuildToyRows()
end)

rcFavoritesFirstCheck:SetScript("OnClick", function(self)
	rcSettings.favoritesFirst = self:GetChecked() and true or false
	-- Only the order changes -- re-sort what's already scanned --
	SortToyList()
	RebuildToyRows()
end)

rcOnCooldownCheck:SetScript("OnClick", function(self)
	rcSettings.onCooldownOnly = self:GetChecked() and true or false
	-- Pure visibility filter -- no rescan or re-sort, just re-run the grid.
	-- Refresh swipes first so cells the filter is about to reveal are current --
	RefreshToyCooldowns()
	ReflowToyGrid()
end)

-- Select All button --
local rcSelectAll = CreateFrame("Button", nil, rcTabToys, "UIPanelButtonTemplate")
rcSelectAll:SetPoint("BOTTOMLEFT", RAIL_WIDTH + 30, 5)
rcSelectAll:SetSize(100, 25)
rcSelectAll:SetText("Select all")
-- Bulk-selecting straight from the full collection is too blunt while
-- curating the list itself -- only offered in pool mode --
rcSelectAll:SetShown(not rcConfigMode)
rcSelectAll:SetScript("OnClick", function(self)
	-- Untagged and Any are pure filter views -- bulk pool edits would
	-- write entries under a name that must never hold data --
	if rcCurrentCategory == UNTAGGED or rcCurrentCategory == "Any" then return end
	for i = 1, #rcToys do
		local data = rcToys[i]
		if data.owned then
			local opt = rcOptions[data.id]
			if not opt then
				opt = {}
				rcOptions[data.id] = opt
			end
			local entry = opt[rcCurrentCategory]
			if not entry then
				entry = {list = false, pool = false}
				opt[rcCurrentCategory] = entry
			end
			if rcConfigMode then
				entry.list = true
				rcToyButtons[i]:SetChecked(true)
				UpdateToyCellSelection(rcToyButtons[i])
			elseif entry.list then
				-- Pool mode only activates toys already in this category's list --
				entry.pool = true
				rcToyButtons[i]:SetChecked(true)
				UpdateToyCellSelection(rcToyButtons[i])
			end
		end
	end
	if not rcConfigMode then
		ReflowToyGrid()
	end
end)

-- Deselect All button --
local rcDeselectAll = CreateFrame("Button", nil, rcTabToys, "UIPanelButtonTemplate")
rcDeselectAll:SetPoint("BOTTOMLEFT", RAIL_WIDTH + 145, 5)
rcDeselectAll:SetSize(100, 25)
rcDeselectAll:SetText("Deselect all")
rcDeselectAll:SetShown(not rcConfigMode)
rcDeselectAll:SetScript("OnClick", function(self)
	if rcCurrentCategory == UNTAGGED or rcCurrentCategory == "Any" then return end
	for i = 1, #rcToys do
		local data = rcToys[i]
		local opt = rcOptions[data.id]
		if not opt then
			opt = {}
			rcOptions[data.id] = opt
		end
		local entry = opt[rcCurrentCategory]
		if not entry then
			entry = {list = false, pool = false}
			opt[rcCurrentCategory] = entry
		end
		if rcConfigMode then
			entry.list = false
			rcToyButtons[i]:SetChecked(false)
			UpdateToyCellSelection(rcToyButtons[i])
		elseif entry.list then
			-- Pool mode only affects toys already in this category's list --
			entry.pool = false
			rcToyButtons[i]:SetChecked(false)
			UpdateToyCellSelection(rcToyButtons[i])
		end
	end
	if not rcConfigMode then
		ReflowToyGrid()
	end
end)

--------------------------------------------------------------------
-- Export Defaults [config mode only, since that's where list membership
-- is actually curated -- dumps current picks in the exact format
-- RandomCosplayDefaults.lua expects, ready to copy/paste in]
--------------------------------------------------------------------

local rcExportWindow = CreateFrame("Frame", "RandomCosplayExportWindow", UIParent, "BasicFrameTemplateWithInset")
rcExportWindow:SetSize(500, 500)
rcExportWindow:SetPoint("CENTER")
rcExportWindow:SetFrameStrata("DIALOG")
rcExportWindow:SetClampedToScreen(true)
rcExportWindow:Hide()
rcExportWindow.TitleText:SetText("Random Cosplay - Export Defaults")
rcExportWindow:SetMovable(true)
rcExportWindow:EnableMouse(true)
rcExportWindow:RegisterForDrag("LeftButton")
rcExportWindow:SetScript("OnDragStart", rcExportWindow.StartMoving)
rcExportWindow:SetScript("OnDragStop", rcExportWindow.StopMovingOrSizing)
tinsert(UISpecialFrames, "RandomCosplayExportWindow")

local rcExportHint = rcExportWindow:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
rcExportHint:SetPoint("TOPLEFT", 12, -30)
rcExportHint:SetPoint("RIGHT", -12, 0)
rcExportHint:SetJustifyH("LEFT")
rcExportHint:SetText("Ctrl+A to select, Ctrl+C to copy -- paste the RC_DEFAULT_TOY_LISTS table over the one in RandomCosplayDefaults.lua, and the RC_DEFAULT_TAGS table over the one in RandomCosplay.lua (give new sets a CATEGORY_DESCRIPTIONS blurb), then /reload. Only shipped sets are exported -- custom sets are excluded.")

local rcExportScroll = CreateFrame("ScrollFrame", nil, rcExportWindow, "UIPanelScrollFrameTemplate")
rcExportScroll:SetPoint("TOPLEFT", 12, -50)
rcExportScroll:SetPoint("BOTTOMRIGHT", -30, 40)

local rcExportBox = CreateFrame("EditBox", nil, rcExportScroll)
rcExportBox:SetMultiLine(true)
rcExportBox:SetFontObject(ChatFontNormal)
rcExportBox:SetWidth(440)
rcExportBox:SetAutoFocus(false)
rcExportBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
rcExportScroll:SetScrollChild(rcExportBox)

local rcExportClose = CreateFrame("Button", nil, rcExportWindow, "UIPanelButtonTemplate")
rcExportClose:SetPoint("BOTTOM", 0, 10)
rcExportClose:SetSize(90, 22)
rcExportClose:SetText("Close")
rcExportClose:SetScript("OnClick", function() rcExportWindow:Hide() end)

-- Only list membership is exported -- pool is a runtime "currently
-- active" flag, not a curation choice. On import, a shipped list entry
-- seeds pool to match (see SyncNewToysIntoOptions), so exporting pool
-- separately would be redundant --

-- Custom tag names can hold anything (spaces, punctuation), so names
-- that aren't clean Lua identifiers get the ["bracket"] key form --
local function TagKeyForExport(tag)
	if tag:match("^[%a_][%w_]*$") then
		return tag
	end
	return string.format("[%q]", tag)
end

local function BuildDefaultsExportString()
	-- Shipped tags only -- custom sets are deliberately excluded so they
	-- never bleed into the shipped defaults blob (they're also hidden
	-- from config mode entirely). Promoting a set to shipped is now a
	-- manual step: add its name to RC_DEFAULT_TAGS by hand --
	local exportTags = {}
	for _, tag in ipairs(RC_DEFAULT_TAGS) do
		table.insert(exportTags, tag)
	end

	local ids = {}
	for id, opt in pairs(rcOptions) do
		if type(opt) == "table" then
			table.insert(ids, id)
		end
	end
	table.sort(ids)

	local lines = {"RC_DEFAULT_TAGS = {"}
	for _, tag in ipairs(exportTags) do
		table.insert(lines, string.format("\t%q,", tag))
	end
	table.insert(lines, "}")
	table.insert(lines, "")
	table.insert(lines, "RC_DEFAULT_TOY_LISTS = {")
	for _, id in ipairs(ids) do
		local opt = rcOptions[id]
		local catsOut = {}
		-- exportTags already excludes "All" (forced list = true on every
		-- toy -- shipping that would just be noise) --
		for _, tag in ipairs(exportTags) do
			local entry = opt[tag]
			if entry and entry.list then
				table.insert(catsOut, TagKeyForExport(tag) .. " = true")
			end
		end
		if #catsOut > 0 then
			local toy = rcToysByID[id]
			local comment = toy and (" -- " .. toy.name) or ""
			table.insert(lines, string.format("\t[%d] = { %s },%s", id, table.concat(catsOut, ", "), comment))
		end
	end
	table.insert(lines, "}")
	return table.concat(lines, "\n")
end

local rcExportButton = CreateFrame("Button", nil, rcTabToys, "UIPanelButtonTemplate")
rcExportButton:SetPoint("BOTTOMLEFT", RAIL_WIDTH + 30, 5)
rcExportButton:SetSize(140, 25)
rcExportButton:SetText("Export Defaults")
rcExportButton:SetShown(rcConfigMode)
rcExportButton:SetScript("OnClick", function()
	rcExportBox:SetText(BuildDefaultsExportString())
	rcExportBox:HighlightText()
	rcExportBox:SetFocus()
	rcExportWindow:Show()
end)

--------------------------------------------------------------------
-- C_ToyBox's filter functions (SetFilterString, SetAllSourceTypeFilters,
-- ForceToyRefilter, etc.) are backed by Blizzard_Collections, which is
-- load-on-demand -- on a fresh install the player hasn't necessarily
-- opened the Collections Journal yet this session, so it may not be
-- loaded when BuildToyList first runs, leaving the toy list empty.
--------------------------------------------------------------------
local function EnsureCollectionsLoaded()
	if not C_AddOns.IsAddOnLoaded("Blizzard_Collections") then
		C_AddOns.LoadAddOn("Blizzard_Collections")
	end
end

--------------------------------------------------------------------
-- Opens the Collections Journal on the Toy tab and searches it down to
-- a single toy, so middle-clicking a cell lands you right on that toy
-- ready to use. The filter is applied a frame later (C_Timer.After(0)):
-- opening the Toy Box runs its own OnShow, which seeds default filters --
-- deferring lets ours win instead of being overwritten. Assigns the
-- local forward-declared up top so the toy cells' OnClick binds it.
--------------------------------------------------------------------
function OpenToyInToyBox(toyID)
	EnsureCollectionsLoaded()
	local info = rcToysByID[toyID]
	local toyName = info and info.name
	if not toyName then
		local _, name = C_ToyBox.GetToyInfo(toyID)
		toyName = name
	end
	if not (CollectionsJournal and CollectionsJournal:IsShown()) then
		ToggleCollectionsJournal(3) -- tab order: Mounts, Pets, Toys, Heirlooms
	else
		CollectionsJournal_SetTab(CollectionsJournal, 3)
	end
	if toyName and toyName ~= "" then
		C_Timer.After(0, function()
			-- Drive the Toy Box's own search box so the text is visible and
			-- its clear "X" button appears (SetText fires OnTextChanged, which
			-- applies the filter). Also hit the filter API directly as a
			-- belt-and-suspenders in case the search box moves/renames --
			local searchBox = ToyBox and ToyBox.searchBox
			if searchBox then
				searchBox:SetText(toyName)
			end
			C_ToyBox.SetFilterString(toyName)
			C_ToyBox.ForceToyRefilter()
		end)
	end
end

--------------------------------------------------------------------
-- Coalesces a burst of collection-change events into a single rescan a
-- short debounce later, instead of rescanning once per event. BuildToyList
-- arms rcSuppressRescanUntil, so the TOYS_UPDATED echoes its own refiltering
-- produces are ignored (see the note there) rather than looping back in.
--------------------------------------------------------------------
local rcRescanScheduled = false
local function RequestRescan()
	if rcRescanScheduled then return end
	rcRescanScheduled = true
	C_Timer.After(0.2, function()
		rcRescanScheduled = false
		if not rcOptions then return end
		BuildToyList()
		SyncNewToysIntoOptions()
		RebuildToyRows()
	end)
end

--------------------------------------------------------------------
-- Init/Awake AddonLoaded Msg Handling & Loading
--------------------------------------------------------------------
local rcListener = CreateFrame("Frame")
rcListener:RegisterEvent("ADDON_LOADED")
rcListener:RegisterEvent("NEW_TOY_ADDED")
rcListener:RegisterEvent("TOYS_UPDATED")
rcListener:RegisterEvent("PLAYER_REGEN_ENABLED")
rcListener:RegisterEvent("SPELL_UPDATE_COOLDOWN")
rcListener:RegisterEvent("BAG_UPDATE_COOLDOWN")
rcListener:SetScript("OnEvent", function(self, event, arg1)
	if event == "SPELL_UPDATE_COOLDOWN" or event == "BAG_UPDATE_COOLDOWN" then
		RequestCooldownRefresh()
		return
	end
	if event == "PLAYER_REGEN_ENABLED" then
		-- Leaving combat: replay any grid refresh that was skipped because the
		-- protected toy cells couldn't be moved/shown/hidden while locked down --
		if rcRefreshDeferred and rcOptions then
			rcRefreshDeferred = false
			RebuildToyRows()
		end
		-- Same, for a rail refresh skipped because the protected rail
		-- buttons couldn't be moved/shown/hidden while locked down --
		if rcRailRefreshDeferred then
			rcRailRefreshDeferred = false
			RebuildTagRail()
		end
		return
	end
	if event == "ADDON_LOADED" and arg1 == addon then
		EnsureCollectionsLoaded()
		rcOptions = rcOptions or {}
		rcSettings = rcSettings or {}
		rcSettings.categoryEnabled = rcSettings.categoryEnabled or {}
		rcSettings.customTags = rcSettings.customTags or {}
		-- A custom set whose name a dev later added to RC_DEFAULT_TAGS
		-- (manual promotion to shipped) stops being listed as custom
		-- here -- its per-toy data lives under the same name either way,
		-- so nothing else needs to move --
		for i = #rcSettings.customTags, 1, -1 do
			if RESERVED_TAG_NAMES[rcSettings.customTags[i]:lower()] then
				table.remove(rcSettings.customTags, i)
			end
		end
		MigrateCategoryRenames()
		for _, cat in ipairs(CATEGORIES) do
			if rcSettings.categoryEnabled[cat] == nil then
				-- New users start with only Full active; every other
				-- category's macro defaults to inactive --
				rcSettings.categoryEnabled[cat] = (cat == "Full")
			end
		end
		-- First load with the Sets menu: seed which sets are in use.
		-- DEFAULT_VISIBLE_SETS stays visible, every other shipped set
		-- starts hidden; custom sets are always the user's own choice,
		-- so they start visible --
		if rcSettings.hiddenSets == nil then
			rcSettings.hiddenSets = {}
			local visible = {}
			for _, tag in ipairs(DEFAULT_VISIBLE_SETS) do visible[tag] = true end
			for _, tag in ipairs(RAIL_TAGS) do
				if not visible[tag] then
					rcSettings.hiddenSets[tag] = true
				end
			end
		end
		-- Hidden means fully off -- a set hidden by the seed above (or by
		-- any out-of-band edit) never keeps a macro --
		for tag in pairs(rcSettings.hiddenSets) do
			if rcSettings.categoryEnabled[tag] then
				rcSettings.categoryEnabled[tag] = false
				DeleteCategoryMacro(tag)
			end
		end
		-- Reconcile the shipped-sets recency order against reality: drop
		-- anything now hidden or no longer a real shipped tag (renamed/
		-- removed), then append -- in RC_DEFAULT_TAGS order -- any
		-- visible shipped tag missing from it (first-ever load, or a
		-- defaults update that added a new one; both land at the bottom,
		-- same as any other freshly-shown set) --
		rcSettings.shippedOrder = rcSettings.shippedOrder or {}
		for i = #rcSettings.shippedOrder, 1, -1 do
			local tag = rcSettings.shippedOrder[i]
			if IsSetHidden(tag) or not IsShippedTag(tag) then
				table.remove(rcSettings.shippedOrder, i)
			end
		end
		local present = {}
		for _, tag in ipairs(rcSettings.shippedOrder) do present[tag] = true end
		for _, tag in ipairs(RC_DEFAULT_TAGS) do
			if not present[tag] and not IsSetHidden(tag) then
				table.insert(rcSettings.shippedOrder, tag)
			end
		end
		rcShowAllToysCheck:SetChecked(rcSettings.showAllToys == true)
		rcFavoritesFirstCheck:SetChecked(rcSettings.favoritesFirst == true)
		rcOnCooldownCheck:SetChecked(rcSettings.onCooldownOnly == true)
		RebuildTagRail() -- custom tags are only known once saved variables load
		BuildToyList()
		SyncNewToysIntoOptions()
		RebuildToyRows()
		self:UnregisterEvent("ADDON_LOADED")
	elseif (event == "NEW_TOY_ADDED" or event == "TOYS_UPDATED") and rcOptions then
		-- TOYS_UPDATED is often just the echo of our own BuildToyList
		-- refiltering; ignore the ones that land inside the suppression
		-- window so we don't loop (see rcSuppressRescanUntil). NEW_TOY_ADDED
		-- is always a genuine change, so it's never suppressed.
		if event == "TOYS_UPDATED" and GetTime() < rcSuppressRescanUntil then
			return
		end
		RequestRescan()
	end
end)

--------------------------------------------------------------------
-- Toy collection data isn't always fully populated by the time
-- ADDON_LOADED fires, so a rescan on ADDON_LOADED alone can render an
-- empty/stale list on first open. Rescanning every time the panel is
-- actually shown guarantees it reflects current data.
--------------------------------------------------------------------
rcOptionsPanel:SetScript("OnShow", function()
	if not rcOptions then return end
	BuildToyList()
	SyncNewToysIntoOptions()
	RebuildToyRows()
end)

-- Same idea, but for the standalone window, which also has to move
-- rcContent into itself (and back to rcOptionsPanel when it closes) --
rcFloatingWindow:SetScript("OnShow", function()
	rcContent:SetParent(rcFloatingWindow)
	rcContent:ClearAllPoints()
	rcContent:SetPoint("TOPLEFT", 8, -30)
	rcContent:SetPoint("BOTTOMRIGHT", -8, 8)
	if rcOptions then
		BuildToyList()
		SyncNewToysIntoOptions()
		RebuildToyRows()
	end
end)
rcFloatingWindow:SetScript("OnHide", function()
	RCOptionsOkay()
	rcContent:SetParent(rcOptionsPanel)
	rcContent:ClearAllPoints()
	rcContent:SetPoint("TOPLEFT")
	rcContent:SetPoint("BOTTOMRIGHT")
end)

--------------------------------------------------------------------
-- Assigned methods to the UI Panel's Confirm/Okay
--------------------------------------------------------------------
function RCOptionsOkay()
	for cat, enabled in pairs(rcSettings.categoryEnabled) do
		if enabled then
			RefreshCategoryPool(cat)
			SelectRandomCosplayToy(cat)
		end
	end
end

-- rcCatList/rcCatSrc/rcCatPrevToy/rcCatCurrentToy (this module's rotation
-- state) are declared up near the rail buttons now -- see the comment
-- there -- since a rail row's own secure click needs them too.

-- Wipes everything a set's macro left behind at runtime -- called (by
-- global name) when a custom tag is renamed or deleted, so a stale
-- rcCatCurrentToy entry can't resurrect the old name's macro from a
-- spellcast event --
function ReleaseSetRotationState(cat)
	rcCatList[cat] = nil
	rcCatSrc[cat] = nil
	rcCatPrevToy[cat] = nil
	rcCatCurrentToy[cat] = nil
end

--------------------------------------------------------------------
-- Some blocked uses (wrong faction, "You can't use that here", toy on
-- cooldown) reject client-side without firing ANY spellcast event, so
-- the rotation never learns the press happened and the macro stays
-- stuck on a dead toy. PostClick on our own secure buttons fires
-- either way: note the attempt, and if no cast activity for that
-- category lands shortly after, assume it was silently blocked and
-- roll past it. Any spellcast event for the current toy (start,
-- channel, success, failure) clears the pending attempt below.
--------------------------------------------------------------------
local rcCatPendingUse = {}

--------------------------------------------------------------------
-- The invisible secure button a set's macro clicks, created the first
-- time that set needs one. The frame name goes into the macro body as
-- "/click <name>", where spaces act as argument separators -- so names
-- are stripped to alphanumerics, with a numeric suffix if two sets
-- collide there ("My Tag" vs "MyTag").
--------------------------------------------------------------------
local rcCatButtons = {}
local function EnsureCatButton(cat)
	local btn = rcCatButtons[cat]
	if btn then return btn end
	local base = "rcButton" .. cat:gsub("%W", "")
	local name = base
	local n = 2
	while _G[name] do
		name = base .. n
		n = n + 1
	end
	btn = CreateFrame("Button", name, nil, "SecureActionButtonTemplate")
	btn:RegisterForClicks("LeftButtonDown", "LeftButtonUp")
	btn:SetAttribute("type", "toy")
	btn:HookScript("PostClick", function()
		local token = GetTime()
		rcCatPendingUse[cat] = token
		C_Timer.After(0.6, function()
			if rcCatPendingUse[cat] ~= token then return end
			rcCatPendingUse[cat] = nil
			-- Macros/attributes can't be rewritten in combat; an
			-- in-combat press just stays on the same toy, matching the
			-- existing no-rotation-in-combat behavior --
			if InCombatLockdown() then return end
			SelectRandomCosplayToy(cat)
		end)
	end)
	rcCatButtons[cat] = btn
	return btn
end

--------------------------------------------------------------------
-- Generate the list of valid, enabled toys for one category
--------------------------------------------------------------------
function RefreshCategoryPool(cat)
	-- IsToyUsable(id) == false means the client already knows the toy
	-- can't be used right now (wrong faction, holiday over, etc.) --
	-- silence it from this rotation only. List/pool membership is
	-- untouched, so it returns on its own once usable again. Compared
	-- against false explicitly: anything non-committal from the API
	-- (uncached item data) counts as usable rather than losing the toy.
	local list
	if cat == "Any" then
		-- Already applies the same PlayerHasToy/IsToyUsable filtering --
		list = GetAnyToyIds()
	else
		list = {}
		for i = 1, #rcToys do
			local data = rcToys[i]
			local opt = rcOptions[data.id]
			local entry = opt and opt[cat]
			if entry and entry.list and entry.pool and PlayerHasToy(data.id)
					and C_ToyBox.IsToyUsable(data.id) ~= false then
				table.insert(list, data.id)
			end
		end
	end
	rcCatList[cat] = list

	if #rcCatList[cat] == 0 then
		rcCatSrc[cat] = "\n/cry"
	else
		local btnName = EnsureCatButton(cat):GetName()
		rcCatSrc[cat] = "\n/click " .. btnName .. " 1\n/click " .. btnName .. " LeftButton 1"
	end
end

--------------------------------------------------------------------
-- Gets random index without allowing the same toy twice in a row
--------------------------------------------------------------------
function GetRandomIndexForCategory(cat, size)
	local list = rcCatList[cat]
	if size > 1 then
		local rando = math.random(1, size)
		if list[rando] == rcCatPrevToy[cat] then
			rando = (rando == 1) and size or (rando - 1)
		end
		rcCatPrevToy[cat] = list[rando]
		return rando
	end

	if size == 1 then
		rcCatPrevToy[cat] = list[1]
		return 1
	end

	return 0
end

--------------------------------------------------------------------
-- Set random toy for a category without repeating from a diminishing pool
--------------------------------------------------------------------
function SelectRandomCosplayToy(cat)
	if not rcCatList[cat] or #rcCatList[cat] == 0 then
		RefreshCategoryPool(cat)
	end

	-- Usability can change between pool refreshes (zoning, a holiday
	-- ending), so re-check each draw and discard dead picks instead of
	-- putting one in the macro --
	local rnd, toyID
	while #rcCatList[cat] > 0 and not toyID do
		rnd = GetRandomIndexForCategory(cat, #rcCatList[cat])
		local candidate = rcCatList[cat][rnd]
		if C_ToyBox.IsToyUsable(candidate) == false then
			table.remove(rcCatList[cat], rnd)
		else
			toyID = candidate
		end
	end

	if not toyID then
		rcCatCurrentToy[cat] = nil
		UpdateCategoryMacro(cat, "Hearthstone", 134414)
		SyncRailMacroButton(cat)
		return
	end

	local data = rcToysByID[toyID]

	rcCatCurrentToy[cat] = data
	EnsureCatButton(cat):SetAttribute("toy", toyID)
	UpdateCategoryMacro(cat, data.name, data.icon)
	SyncRailMacroButton(cat)

	table.remove(rcCatList[cat], rnd)

	if rcDebug then
		print("=== [" .. cat .. "] Selected: " .. data.name)
	end
end

--------------------------------------------------------------------
-- Update/Create a category's macro [macro name == category name]
--------------------------------------------------------------------
function UpdateCategoryMacro(cat, name, icon)
	if InCombatLockdown() then return end
	local body = "#showtooltip " .. name .. rcCatSrc[cat]
	local macroName = MacroNameForSet(cat)
	local macroIndex = GetMacroIndexByName(macroName)
	if macroIndex > 0 then
		EditMacro(macroIndex, macroName, icon, body)
	else
		CreateMacro(macroName, icon, body, nil)
	end
end

--------------------------------------------------------------------
-- A little wait avoids clobbering the macro mid-cast on failure.
--------------------------------------------------------------------
function WaitThenSetRandomCosplay(cat)
	C_Timer.After(1, function()
		local ticker
		ticker = C_Timer.NewTicker(1, function()
			SelectRandomCosplayToy(cat)
			ticker:Cancel()
		end)
	end)
end

--------------------------------------------------------------------
-- WoW client events we want to know about, once per category
--------------------------------------------------------------------
local rcActionListener = CreateFrame("Frame")
rcActionListener:RegisterEvent("PLAYER_ENTERING_WORLD")
rcActionListener:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
rcActionListener:RegisterEvent("UNIT_SPELLCAST_FAILED")
rcActionListener:RegisterEvent("UNIT_SPELLCAST_START")
rcActionListener:RegisterEvent("UNIT_SPELLCAST_CHANNEL_START")
rcActionListener:RegisterEvent("ZONE_CHANGED_NEW_AREA")
rcActionListener:SetScript("OnEvent", function(self, event, arg1, arg2, arg3)
	if InCombatLockdown() then return end

	if event == "PLAYER_ENTERING_WORLD" then
		for cat, enabled in pairs(rcSettings.categoryEnabled) do
			if enabled then
				RefreshCategoryPool(cat)
				SelectRandomCosplayToy(cat)
			end
		end
		self:UnregisterEvent("PLAYER_ENTERING_WORLD")
	elseif event == "UNIT_SPELLCAST_SUCCEEDED" and arg1 == "player" then
		for cat, cur in pairs(rcCatCurrentToy) do
			if cur.spellId == arg3 then
				rcCatPendingUse[cat] = nil
				SelectRandomCosplayToy(cat)
			end
		end
	elseif event == "UNIT_SPELLCAST_FAILED" and arg1 == "player" then
		for cat, cur in pairs(rcCatCurrentToy) do
			if cur.spellId == arg3 then
				rcCatPendingUse[cat] = nil
				WaitThenSetRandomCosplay(cat)
			end
		end
	elseif (event == "UNIT_SPELLCAST_START" or event == "UNIT_SPELLCAST_CHANNEL_START") and arg1 == "player" then
		-- A cast beginning means the client accepted the use -- the press
		-- wasn't silently blocked, so the PostClick watchdog stands down;
		-- SUCCEEDED/FAILED above handles the outcome as always. Without
		-- this, a toy with a cast time longer than the watchdog window
		-- would get re-rolled mid-cast.
		for cat, cur in pairs(rcCatCurrentToy) do
			if cur.spellId == arg3 then
				rcCatPendingUse[cat] = nil
			end
		end
	elseif event == "ZONE_CHANGED_NEW_AREA" and rcSettings then
		-- Usability is zone-dependent: after a zone change, re-roll any
		-- enabled set whose current pick the client now reports
		-- unusable -- or that had gone empty and fell back to the
		-- Hearthstone placeholder macro --
		for cat, enabled in pairs(rcSettings.categoryEnabled) do
			if enabled then
				local cur = rcCatCurrentToy[cat]
				if not cur or C_ToyBox.IsToyUsable(cur.id) == false then
					RefreshCategoryPool(cat)
					SelectRandomCosplayToy(cat)
				end
			end
		end
	end
end)

--------------------------------------------------------------------
-- Create slash commands
--------------------------------------------------------------------
SLASH_RandomCosplay1 = "/cosplay"
SLASH_RandomCosplay2 = "/cos"
function SlashCmdList.RandomCosplay(msg, editbox)
	if rcFloatingWindow:IsShown() then
		rcFloatingWindow:Hide()
	else
		rcFloatingWindow:Show()
	end
end
