local addon = ...

local rcDebug = false

-- true : the Toys tab grid shows every toy, so you can curate/toggle freely.
-- false: the grid only shows toys already checked into the selected
--        category -- i.e. the list you've settled on, for reviewing or
--        pruning. Unchecking one still removes it from that category
--        (and it disappears from view, since it's no longer in the list).
local rcConfigMode = false

--------------------------------------------------------------------
-- Macro Categories
--   Each one gets its own toy pool and its own auto-updating macro,
--   named after the category itself.
--------------------------------------------------------------------

local CATEGORIES = {"Full", "Fight", "Fragile", "Flair", "Any", "Props", "Incap", "All"}

-- Fill these in with whatever blurb you want shown next to each
-- category's name on the Cosplays tab --
local CATEGORY_DESCRIPTIONS = {
	Full = "Complete - Transformed during combat and mounts",
	Fight = "Combat - Combat does not break, but not visible while mounted",
	Fragile = "Dollar Store - Broken by mounting, combat, damage... moving",
	Flair = "Clothes - Items worn by, carried, or attached to your character",
	Props = "Stuff - Carried/placed items, summons, other effects",
	Incap = "Risky - Toys that incapacitate or cause loss of control",
	Any = "Grab Bag - Auto-pool from your active Full/Fight/Fragile/Flair sets",
	All = "Everything - Customize every toy you have in your collection!",
}

-- Short tags shown on each toy cell for categories it's already in --
local CATEGORY_ABBR = {
	Full = "Fu",
	Fight = "Fi",
	Fragile = "Fr",
	Flair = "Fl",
	Props = "Pr",
	Incap = "In",
	Any = "An",
	All = "Al",
}

-- The categories that feed "Any" -- deliberately just the four "look"
-- categories, not Props/Incap/All --
local ANY_SOURCE_CATEGORIES = {"Full", "Fight", "Fragile", "Flair"}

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
-- Tags [the Toys tab's left rail]
--   The shipped categories double as shipped tags, listed in this
--   order. "Any" is fully derived (see GetAnyToyIds) so it never
--   appears; "All" leads as the browse-everything view. Users add
--   their own custom tags after these (rcSettings.customTags), which
--   reuse the same per-toy {list, pool} data shape as categories --
--   list = "has the tag", pool = active in that tag's rotation.
--------------------------------------------------------------------

-- "Untagged" is a pure filter view, not a tag: it matches toys carrying
-- no tag at all (shipped or custom), the complement of every other
-- filter. Nothing is ever stored under this name -- mainly a
-- debug/triage view for finding toys that slipped through curation --
local UNTAGGED = "Untagged"

-- The rail's shipped entries: All (empty filter), then the shipped tags
-- from RC_DEFAULT_TAGS (RandomCosplayDefaults.lua -- shipping a new tag
-- is one name added there, by hand or via Export Defaults), then
-- Untagged (complement filter). Custom tags follow at runtime.
local RAIL_TAGS = {"All"}
for _, tag in ipairs(RC_DEFAULT_TAGS) do
	table.insert(RAIL_TAGS, tag)
end
table.insert(RAIL_TAGS, UNTAGGED)

-- Names a custom tag can never take: every shipped category and rail
-- pseudo-entry, plus the historical names in CATEGORY_RENAMES --
-- MigrateCategoryRenames would silently swallow a custom tag named
-- after an old key on next login --
local RESERVED_TAG_NAMES = {}
for _, cat in ipairs(CATEGORIES) do RESERVED_TAG_NAMES[cat:lower()] = true end
for _, tag in ipairs(RAIL_TAGS) do RESERVED_TAG_NAMES[tag:lower()] = true end
for oldName in pairs(CATEGORY_RENAMES) do RESERVED_TAG_NAMES[oldName:lower()] = true end

--------------------------------------------------------------------
-- Toys can only be used through a button click, so we create one
-- invisible secure button per category for that category's macro to click.
--------------------------------------------------------------------

local rcCatButtons = {}
for _, cat in ipairs(CATEGORIES) do
	local btn = CreateFrame("Button", "rcButton" .. cat, nil, "SecureActionButtonTemplate")
	btn:RegisterForClicks("LeftButtonDown", "LeftButtonUp")
	btn:SetAttribute("type", "toy")
	rcCatButtons[cat] = btn
end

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
					local data = {id = id, name = name, icon = icon, spellId = spellId, owned = owned}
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

	table.sort(rcToys, function(a, b)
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

-- Jumps straight to the Blizzard Toy Box, for cross-checking toys --
local rcToyBoxButton = CreateFrame("Button", nil, rcContent, "UIPanelButtonTemplate")
rcToyBoxButton:SetSize(150, 22)
rcToyBoxButton:SetPoint("TOPRIGHT", -10, -10)
rcToyBoxButton:SetText("Toy Collection")
rcToyBoxButton:SetScript("OnClick", function()
	ToggleCollectionsJournal(3) -- Collections Journal tab order: Mounts, Pets, Toys, Heirlooms
end)

--------------------------------------------------------------------
-- Tabs [Cosplays = category overview, like OPie's Ring Bindings.
--       Toys    = the toggle-select toy grid, like OPie's Custom Rings.]
--------------------------------------------------------------------

local rcTabMacros = CreateFrame("Frame", nil, rcContent)
rcTabMacros:SetPoint("TOPLEFT", 5, -70)
rcTabMacros:SetPoint("BOTTOMRIGHT", -5, 5)

local rcTabToys = CreateFrame("Frame", nil, rcContent)
rcTabToys:SetPoint("TOPLEFT", 5, -70)
rcTabToys:SetPoint("BOTTOMRIGHT", -5, 5)

local rcTabButtons = {}
local rcLastTab = "Cosplays"
local function SetActiveTab(tabName)
	rcLastTab = tabName
	rcTabMacros:SetShown(tabName == "Cosplays")
	rcTabToys:SetShown(tabName == "Toys")
	for name, b in pairs(rcTabButtons) do
		if name == tabName then b:LockHighlight() else b:UnlockHighlight() end
	end
end

for i, tabName in ipairs({"Cosplays", "Toys"}) do
	local b = CreateFrame("Button", nil, rcContent, "UIPanelButtonTemplate")
	b:SetSize(100, 22)
	b:SetPoint("TOPLEFT", 10 + (i-1)*104, -42)
	b:SetText(tabName)
	b:SetScript("OnClick", function() SetActiveTab(tabName) end)
	rcTabButtons[tabName] = b
end
SetActiveTab("Cosplays")

--------------------------------------------------------------------
-- Tab: Cosplays [one row per category: name, enabled toy count, and
-- a toggle for whether this addon should keep maintaining that macro]
--------------------------------------------------------------------

local rcMacroTabDesc = rcTabMacros:CreateFontString(nil, "OVERLAY", "GameFontNormal")
rcMacroTabDesc:SetPoint("TOPLEFT", 15, -5)
rcMacroTabDesc:SetText("Each set below creates a macro to randomly choose toys from your toggled selections.")
--rcMacroTabDesc:SetText("Each category below maintains its own randomly-rotating macro of the same name.")
rcMacroTabDesc:SetFont("Fonts\\FRIZQT__.TTF", 13)

-- Category rows are few enough (and now compact enough) to just fit
-- directly in the tab, no scrollbar needed --
local rcMacroScrollChild = CreateFrame("Frame", nil, rcTabMacros)
rcMacroScrollChild:SetPoint("TOPLEFT", 5, -30)
rcMacroScrollChild:SetPoint("TOPRIGHT", -5, -30)
rcMacroScrollChild:SetHeight(1)

local MACRO_ROW_HEIGHT = 46
local MACRO_CHECK_INDENT = 4
local MACRO_NAME_INDENT = 34
local MACRO_NAME_COL_WIDTH = 70
local MACRO_DESC_INDENT = MACRO_NAME_INDENT + MACRO_NAME_COL_WIDTH + 10
local rcMacroCatRows = {}
for i, cat in ipairs(CATEGORIES) do
	local row = CreateFrame("Frame", nil, rcMacroScrollChild)
	row:SetPoint("TOPLEFT", 10, -(i-1)*MACRO_ROW_HEIGHT)
	row:SetSize(COMMON_WIDTH-90, MACRO_ROW_HEIGHT)

	-- Divider along the top of every row -- since rows stack with no gap,
	-- this doubles as the line between each pair of categories, and gives
	-- Full a line above it too, same as every other category gets --
	local topDivider = row:CreateTexture(nil, "BACKGROUND")
	topDivider:SetColorTexture(0.25, 0.25, 0.25, 1)
	topDivider:SetHeight(1)
	topDivider:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
	topDivider:SetPoint("TOPRIGHT", row, "TOPRIGHT", 0, 0)

	-- Toggle sits to the left of the category name, centered on the full
	-- row height -- no label needed, its position next to the name says
	-- what it's for --
	row.enable = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
	row.enable:SetPoint("LEFT", row, "LEFT", MACRO_CHECK_INDENT, 0)
	row.enable:SetSize(22, 22)
	row.enable.Text:Hide()
	row.enable:SetScript("OnClick", function(self)
		local enabled = self:GetChecked() and true or false
		rcSettings.categoryEnabled[cat] = enabled
		if not enabled then
			DeleteCategoryMacro(cat)
		end
	end)

	-- Fixed-width column so every category name lines up, and a little
	-- top padding so it doesn't sit flush against the divider above it --
	row.name = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	row.name:SetPoint("TOPLEFT", MACRO_NAME_INDENT, -8)
	row.name:SetWidth(MACRO_NAME_COL_WIDTH)
	row.name:SetJustifyH("LEFT")
	row.name:SetFont("Fonts\\FRIZQT__.TTF", 15)
	row.name:SetText(cat)

	row.count = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	row.count:SetPoint("TOPLEFT", row.name, "TOPLEFT", 0, -18)
	row.count:SetText("0 toy(s) enabled")

	-- Free-text blurb, filled in via CATEGORY_DESCRIPTIONS above -- bigger
	-- than the name/count text and vertically centered in the row, since
	-- it isn't tied to the name/count stack sitting at the top --
	row.desc = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	row.desc:SetPoint("LEFT", row, "LEFT", MACRO_DESC_INDENT, 0)
	row.desc:SetPoint("RIGHT", row, "RIGHT", -10, 0)
	row.desc:SetJustifyH("LEFT")
	row.desc:SetFont("Fonts\\FRIZQT__.TTF", 13)
	row.desc:SetText(CATEGORY_DESCRIPTIONS[cat] or "")

	-- Tapping anywhere on the row (other than the enable checkbox, which
	-- already owns its own clicks) jumps straight to this category's toy
	-- list on the Toys tab -- SelectToyCategory is a global so it can be
	-- referenced here even though it's defined further down, alongside
	-- the rest of the Toys tab setup --
	local rowHighlight = row:CreateTexture(nil, "OVERLAY")
	rowHighlight:SetColorTexture(1, 1, 1, 0.06)
	rowHighlight:SetAllPoints(row)
	rowHighlight:Hide()
	row:EnableMouse(true)
	row:SetScript("OnEnter", function() rowHighlight:Show() end)
	row:SetScript("OnLeave", function() rowHighlight:Hide() end)
	row:SetScript("OnMouseUp", function()
		SetActiveTab("Toys")
		SelectToyCategory(cat)
	end)

	rcMacroCatRows[cat] = row
end

-- Closing line under the last category, mirroring the one above the first --
local rcMacroBottomDivider = rcMacroScrollChild:CreateTexture(nil, "BACKGROUND")
rcMacroBottomDivider:SetColorTexture(0.25, 0.25, 0.25, 1)
rcMacroBottomDivider:SetHeight(1)
rcMacroBottomDivider:SetPoint("TOPLEFT", rcMacroCatRows[CATEGORIES[#CATEGORIES]], "BOTTOMLEFT", 0, 0)
rcMacroBottomDivider:SetPoint("TOPRIGHT", rcMacroCatRows[CATEGORIES[#CATEGORIES]], "BOTTOMRIGHT", 0, 0)

rcMacroScrollChild:SetHeight(#CATEGORIES * MACRO_ROW_HEIGHT)

--------------------------------------------------------------------
-- "Any" has no list/pool of its own -- it's the union of every toy
-- currently pooled (list+pool) in whichever of the four costume
-- categories are themselves enabled (maintaining a macro). Fully
-- computed on demand, nothing to curate or toggle per-toy.
--------------------------------------------------------------------
local function GetAnyToyIds()
	local ids = {}
	for i = 1, #rcToys do
		local data = rcToys[i]
		local opt = data.owned and rcOptions[data.id]
		if opt then
			for _, cat in ipairs(ANY_SOURCE_CATEGORIES) do
				if rcSettings.categoryEnabled[cat] then
					local entry = opt[cat]
					if entry and entry.list and entry.pool then
						table.insert(ids, data.id)
						break
					end
				end
			end
		end
	end
	return ids
end

function RefreshMacroTabCounts()
	local counts = {}
	for _, cat in ipairs(CATEGORIES) do counts[cat] = 0 end
	for i = 1, #rcToys do
		local data = rcToys[i]
		local opt = data.owned and rcOptions[data.id]
		if opt then
			for _, cat in ipairs(CATEGORIES) do
				if cat ~= "Any" then
					local entry = opt[cat]
					if entry and entry.list and entry.pool then
						counts[cat] = counts[cat] + 1
					end
				end
			end
		end
	end
	counts["Any"] = #GetAnyToyIds()
	for _, cat in ipairs(CATEGORIES) do
		local n = counts[cat]
		local text
		if n == 0 then
			text = "No toys"
		elseif n == 1 then
			text = "1 toy"
		else
			text = n .. " toys"
		end
		rcMacroCatRows[cat].count:SetText(text)
	end
end

--------------------------------------------------------------------
-- Removes a category's macro entirely once its "Maintain macro"
-- toggle is switched off, rather than leaving it orphaned/stale.
--------------------------------------------------------------------
function DeleteCategoryMacro(cat)
	if InCombatLockdown() then return end
	local macroIndex = GetMacroIndexByName(cat)
	if macroIndex > 0 then
		DeleteMacro(macroIndex)
	end
end

--------------------------------------------------------------------
-- Tab: Toys [styled after OPie's "Add a new slice" picker: a tag rail
-- down the left (search box on top, shipped tags then custom tags,
-- New Tag button pinned at the bottom) with the toy grid filling the
-- rest -- a tag can also be picked by tapping a Cosplays tab row]
--------------------------------------------------------------------

local RAIL_WIDTH = 118
local RAIL_BUTTON_HEIGHT = 20

-- Config mode starts on Full (All is hidden there -- nothing to curate);
-- normal mode starts on the browse-everything view --
local rcCurrentCategory = rcConfigMode and "Full" or "All"

-- Assigned further down; forward-declared so closures compiled earlier
-- in this section (rail clicks, toy cell right-clicks) bind these locals
-- instead of falling through to globals --
local RebuildTagRail, OpenToyTagMenu, OpenRailTagMenu

local function GetCustomTags()
	return (rcSettings and rcSettings.customTags) or {}
end

-- Left rail --
local rcTagRail = CreateFrame("Frame", nil, rcTabToys)
rcTagRail:SetPoint("TOPLEFT", 5, -2)
rcTagRail:SetPoint("BOTTOMLEFT", 5, 5)
rcTagRail:SetWidth(RAIL_WIDTH)

-- Search box [top of the rail, like OPie's picker; still filters the
-- grid by toy name within whatever tag is selected]
local rcSearchBox = CreateFrame("EditBox", nil, rcTagRail, "SearchBoxTemplate")
rcSearchBox:SetPoint("TOPLEFT", 8, -2)
rcSearchBox:SetSize(RAIL_WIDTH - 10, 20)

local rcNewTagButton = CreateFrame("Button", nil, rcTagRail, "UIPanelButtonTemplate")
rcNewTagButton:SetPoint("BOTTOMLEFT", 0, 0)
rcNewTagButton:SetSize(RAIL_WIDTH, 22)
rcNewTagButton:SetText("+ New Tag")

-- The tag list scrolls (mousewheel only -- a scrollbar would steal
-- width from an already-tight rail) in case custom tags outgrow the
-- panel height --
local rcRailScroll = CreateFrame("ScrollFrame", nil, rcTagRail)
rcRailScroll:SetPoint("TOPLEFT", 0, -26)
rcRailScroll:SetPoint("BOTTOMRIGHT", 0, 26)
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

local function GetOrCreateRailButton(i)
	local b = rcRailButtons[i]
	if not b then
		b = CreateFrame("Button", nil, rcRailChild)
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
		b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
		b:SetScript("OnClick", function(self, mouseButton)
			if mouseButton == "RightButton" then
				-- Rename/Delete only exist for user-created tags --
				if self.isCustom then OpenRailTagMenu(self) end
				return
			end
			PlaySound(SOUNDKIT.U_CHAT_SCROLL_BUTTON)
			SelectToyCategory(self.tagName)
		end)
		b:SetScript("OnEnter", function(self)
			if self:GetFontString():IsTruncated() then
				GameTooltip:SetOwner(self, "ANCHOR_NONE")
				GameTooltip:SetPoint("LEFT", self, "RIGHT")
				GameTooltip:SetText(self.tagName)
				GameTooltip:Show()
			end
		end)
		b:SetScript("OnLeave", function() GameTooltip:Hide() end)
		rcRailButtons[i] = b
	end
	return b
end

function RebuildTagRail()
	wipe(rcRailButtonByTag)
	local shown = 0
	for _, tag in ipairs(RAIL_TAGS) do
		-- "All" has nothing to curate (SyncNewToysIntoOptions forces its
		-- list = true), so it's hidden while curating shipped defaults --
		if tag ~= "All" or not rcConfigMode then
			shown = shown + 1
			local b = GetOrCreateRailButton(shown)
			b.tagName, b.isCustom = tag, false
			b:SetText(tag)
			b:Show()
			rcRailButtonByTag[tag] = b
		end
	end
	for _, tag in ipairs(GetCustomTags()) do
		shown = shown + 1
		local b = GetOrCreateRailButton(shown)
		b.tagName, b.isCustom = tag, true
		b:SetText(tag)
		b:Show()
		rcRailButtonByTag[tag] = b
	end
	for i = shown + 1, #rcRailButtons do
		rcRailButtons[i]:Hide()
	end
	rcRailChild:SetHeight(math.max(1, shown * RAIL_BUTTON_HEIGHT))
	for tag, b in pairs(rcRailButtonByTag) do
		if tag == rcCurrentCategory then b:LockHighlight() else b:UnlockHighlight() end
	end
end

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
		rcPrintError("Tag names are capped at 24 characters.")
		return nil
	end
	if RESERVED_TAG_NAMES[name:lower()] then
		rcPrintError('"' .. name .. '" is a built-in name.')
		return nil
	end
	for _, t in ipairs(GetCustomTags()) do
		if t:lower() == name:lower() then
			rcPrintError('Tag "' .. t .. '" already exists.')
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

-- True when a toy carries no tag at all -- RC_DEFAULT_TAGS covers the
-- shipped tags, so "All" (forced onto every toy) and "Any" (never has
-- per-toy data) don't count --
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
	RebuildTagRail()
	-- SelectToyCategory falls back to a sane default if the deleted tag
	-- was the one being viewed --
	SelectToyCategory(rcCurrentCategory)
end

-- StaticPopup moved its editbox behind a getter in recent clients;
-- support both so a client-version bump doesn't silently break tags --
local function GetDialogEditBox(dialog)
	return dialog.GetEditBox and dialog:GetEditBox() or dialog.editBox
end

StaticPopupDialogs["RANDOMCOSPLAY_NEW_TAG"] = {
	text = "Name the new tag:",
	button1 = ACCEPT,
	button2 = CANCEL,
	hasEditBox = 1,
	maxLetters = 24,
	OnAccept = function(dialog, data)
		local name = ValidateNewTagName(GetDialogEditBox(dialog):GetText())
		if name then
			AddCustomTag(name, data and data.toyID)
		end
	end,
	EditBoxOnEnterPressed = function(editBox)
		local dialog = editBox:GetParent()
		local name = ValidateNewTagName(editBox:GetText())
		if name then
			AddCustomTag(name, dialog.data and dialog.data.toyID)
		end
		dialog:Hide()
	end,
	EditBoxOnEscapePressed = function(editBox) editBox:GetParent():Hide() end,
	timeout = 0,
	whileDead = 1,
	hideOnEscape = 1,
}

StaticPopupDialogs["RANDOMCOSPLAY_RENAME_TAG"] = {
	text = 'Rename tag "%s" to:',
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
	text = 'Delete tag "%s"? Toys keep their other tags.',
	button1 = OKAY,
	button2 = CANCEL,
	OnAccept = function(dialog, data)
		DeleteCustomTag(data)
	end,
	timeout = 0,
	whileDead = 1,
	hideOnEscape = 1,
}

-- Right-click menu on a toy cell: the user's custom tags as checkboxes
-- plus "New tag..."; in config mode the shipped tag assignments appear
-- too (they're locked otherwise) --
function OpenToyTagMenu(cellButton)
	local toyID = cellButton.toyID
	local toy = rcToysByID[toyID]
	MenuUtil.CreateContextMenu(cellButton, function(owner, rootDescription)
		rootDescription:CreateTitle(toy and toy.name or "Toy")
		for _, tag in ipairs(GetCustomTags()) do
			rootDescription:CreateCheckbox(tag,
				function() return ToyHasTag(toyID, tag) end,
				function() ToggleCustomToyTag(toyID, tag) end)
		end
		rootDescription:CreateButton("New tag...", function()
			StaticPopup_Show("RANDOMCOSPLAY_NEW_TAG", nil, nil, {toyID = toyID})
		end)
		if rcConfigMode then
			rootDescription:CreateDivider()
			rootDescription:CreateTitle("Default tags")
			for _, tag in ipairs(RC_DEFAULT_TAGS) do
				rootDescription:CreateCheckbox(tag,
					function() return ToyHasTag(toyID, tag) end,
					function() ToggleShippedToyTag(toyID, tag) end)
			end
		end
	end)
end

-- Right-click menu on a custom tag's rail entry --
function OpenRailTagMenu(railButton)
	local tag = railButton.tagName
	MenuUtil.CreateContextMenu(railButton, function(owner, rootDescription)
		rootDescription:CreateTitle(tag)
		rootDescription:CreateButton("Rename...", function()
			StaticPopup_Show("RANDOMCOSPLAY_RENAME_TAG", tag, nil, tag)
		end)
		rootDescription:CreateButton("Delete", function()
			StaticPopup_Show("RANDOMCOSPLAY_DELETE_TAG", tag, nil, tag)
		end)
	end)
end

rcNewTagButton:SetScript("OnClick", function()
	StaticPopup_Show("RANDOMCOSPLAY_NEW_TAG")
end)

-- Description [fixed text in the header strip beside the tab buttons]
local rcDesc = rcTabToys:CreateFontString(nil, "OVERLAY", "GameFontNormal")
rcDesc:SetPoint("LEFT", rcTabButtons["Toys"], "RIGHT", 10, 0)
rcDesc:SetPoint("RIGHT", rcContent, "TOPRIGHT", -15, -53)
rcDesc:SetJustifyH("LEFT")
rcDesc:SetText(rcConfigMode
	and "Toggle which toys are candidates for the selected tag's list. Right-click a toy for its tags."
	or "Toggle which toys are active in the selected tag's pool. Right-click a toy for its tags.")
rcDesc:SetFont("Fonts\\FRIZQT__.TTF", 13)

-- Show-all-toys setting [wired up below, once BuildToyList/RebuildToyRows exist]
local rcShowAllToysCheck = CreateFrame("CheckButton", nil, rcTabToys, "UICheckButtonTemplate")
rcShowAllToysCheck:SetPoint("TOPLEFT", RAIL_WIDTH + 12, 0)
rcShowAllToysCheck:SetSize(25, 25)
rcShowAllToysCheck.Text:SetText("  Include uncollected toys")
rcShowAllToysCheck.Text:SetTextColor(1, 1, 1, 1)
rcShowAllToysCheck.Text:SetFont("Fonts\\FRIZQT__.TTF", 12)

-- Scroll Frame [starts to the right of the tag rail]
local rcOptionsScroll = CreateFrame("ScrollFrame", nil, rcTabToys, "UIPanelScrollFrameTemplate")
rcOptionsScroll:SetPoint("TOPLEFT", RAIL_WIDTH + 10, -28)
-- 45, not lower: rcDivider hangs 10px below this frame and must clear
-- the Select/Deselect buttons (top edge at y=30) --
rcOptionsScroll:SetPoint("BOTTOMRIGHT", -20, 45)

-- Divider
local rcDivider = rcOptionsScroll:CreateLine()
rcDivider:SetStartPoint("BOTTOMLEFT", 20, -10)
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

-- The built-in checked texture only covers the icon (see SetCheckedTexture
-- below), so a selected toy barely reads as selected at a glance. This
-- frames the whole cell -- border and background both -- so a checked
-- toy is obviously checked, not just its icon.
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

local function CreateToyButtonShell(parent)
	local f = CreateFrame("CheckButton", nil, parent)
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
	f.icon:SetPoint("LEFT", 1, 0)

	-- Quickslot-style border, same textures OPie uses for its action icons --
	local bg = f:CreateTexture(nil, "BACKGROUND", nil, -1)
	bg:SetTexture("Interface/Buttons/UI-EmptySlot-Disabled")
	bg:SetPoint("CENTER", f.icon, "CENTER")
	bg:SetSize(1.5*ICON_SIZE, 1.5*ICON_SIZE)
	local edge = f:CreateTexture(nil, "OVERLAY", nil, -1)
	edge:SetTexture("Interface/Buttons/UI-Quickslot2")
	edge:SetSize(1.625*ICON_SIZE, 1.625*ICON_SIZE)
	edge:SetPoint("CENTER", f.icon, "CENTER", 0.25, -0.25)
	local mask = f:CreateMaskTexture()
	mask:SetTexture("Interface/FrameGeneral/UIFrameIconMask")
	mask:SetAllPoints(f.icon)
	f.icon:AddMaskTexture(mask)

	f:SetHighlightTexture("Interface/Buttons/ButtonHilight-Square")
	f:GetHighlightTexture():SetBlendMode("ADD")
	f:GetHighlightTexture():SetAllPoints(f.icon)
	f:SetCheckedTexture("Interface/Buttons/CheckButtonHilight")
	f:GetCheckedTexture():SetBlendMode("ADD")
	f:GetCheckedTexture():SetAllPoints(f.icon)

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
		f.name:SetPoint("TOPLEFT", ICON_SIZE + 5, -2)
	else
		f.name:SetHeight(ROW_HEIGHT - 4)
		f.name:SetJustifyV("MIDDLE")
		f.name:SetPoint("LEFT", ICON_SIZE + 5, 0)
	end

	-- Abbreviation tags are only meaningful while curating lists in config
	-- mode -- outside it they're just clutter, so the fontstring is never
	-- shown (and RebuildToyRows skips computing its text entirely) --
	f.tags = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	f.tags:SetPoint("BOTTOMLEFT", ICON_SIZE + 5, 2)
	f.tags:SetPoint("RIGHT", -2, 0)
	f.tags:SetJustifyH("LEFT")
	f.tags:SetShown(rcConfigMode)

	f:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetToyByItemID(self.toyID)
		GameTooltip:Show()
	end)
	f:SetScript("OnLeave", function() GameTooltip:Hide() end)
	f:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	f:SetScript("OnClick", function(self, mouseButton)
		if mouseButton == "RightButton" then
			-- A CheckButton flips its checked state on ANY registered click
			-- before OnClick runs -- undo that, right-click is menu-only --
			self:SetChecked(not self:GetChecked())
			UpdateToyCellSelection(self)
			OpenToyTagMenu(self)
			return
		end
		if rcCurrentCategory == UNTAGGED then
			-- Pure filter view, nothing stored under this name -- there's
			-- no pool to toggle; right-click is how these toys get their
			-- first tag (which also graduates them out of this view) --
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
		RefreshMacroTabCounts()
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

function ReflowToyGrid()
	local query = rcSearchBox:GetText():lower()
	local shown = 0
	for i = 1, #rcToys do
		local row = rcToyButtons[i]
		local data = rcToys[i]
		local matchesSearch = query == "" or data.name:lower():find(query, 1, true)
		local inList = true
		if rcCurrentCategory == UNTAGGED then
			-- The one filter that applies in config mode too -- its whole
			-- point is spotting toys that slipped through curation --
			inList = ToyIsUntagged(rcOptions[data.id])
		elseif not rcConfigMode then
			local opt = rcOptions[data.id]
			local entry = opt and opt[rcCurrentCategory]
			inList = entry and entry.list and true or false
		end
		if matchesSearch and inList then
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
		if query ~= "" then
			rcEmptyHint:SetText("No matching toys.")
		elseif rcCurrentCategory == UNTAGGED then
			rcEmptyHint:SetText("Every toy has at least one tag.")
		elseif railBtn and railBtn.isCustom then
			rcEmptyHint:SetText('No toys tagged "' .. rcCurrentCategory .. '" yet.\n\nRight-click any toy in another view\nto add or remove your tags.')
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
local function RebuildToyRows()
	for i = 1, #rcToys do
		local data = rcToys[i]
		local f = GetOrCreateToyButton(i)
		f.toyID = data.id
		f.owned = data.owned
		f.icon:SetTexture(data.icon)
		f.icon:SetDesaturated(not data.owned)
		f.name:SetText(data.name)
		f.name:SetTextColor(data.owned and 1 or 0.5, data.owned and 1 or 0.5, data.owned and 1 or 0.5)
		local opt = rcOptions[data.id]
		local entry = opt and opt[rcCurrentCategory]
		local flag = entry and (rcConfigMode and entry.list or entry.pool)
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
	RefreshMacroTabCounts()
end

-- Global so the Cosplays tab's per-row click handlers (defined earlier in
-- the file, before this exists) can still call it by name -- Lua resolves
-- that lookup at call time, not when those closures were created. Shared
-- by the rail buttons and a row tap on the Cosplays tab --
function SelectToyCategory(tag)
	-- Falls back to a sane default when asked for a tag with no rail
	-- entry -- "Any" from the Cosplays tab (fully derived, nothing to
	-- curate), or a custom tag that was just deleted --
	if not rcRailButtonByTag[tag] then
		tag = rcConfigMode and "Full" or "All"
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
		for _, cat in ipairs(CATEGORIES) do
			if cat == "Any" then
				-- "Any" has no per-toy data of its own at all -- its pool
				-- is fully derived from the other categories every time
				-- it's needed (see GetAnyToyIds), so there's nothing to
				-- store or migrate, and any stale entry gets wiped --
				opt[cat] = nil
			else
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

-- Select All button --
local rcSelectAll = CreateFrame("Button", nil, rcTabToys, "UIPanelButtonTemplate")
rcSelectAll:SetPoint("BOTTOMLEFT", RAIL_WIDTH + 15, 5)
rcSelectAll:SetSize(100, 25)
rcSelectAll:SetText("Select all")
-- Bulk-selecting straight from the full collection is too blunt while
-- curating the list itself -- only offered in pool mode --
rcSelectAll:SetShown(not rcConfigMode)
rcSelectAll:SetScript("OnClick", function(self)
	-- Untagged is a pure filter view -- bulk pool edits would write
	-- entries under a name that must never hold data --
	if rcCurrentCategory == UNTAGGED then return end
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
	RefreshMacroTabCounts()
	if not rcConfigMode then
		ReflowToyGrid()
	end
end)

-- Deselect All button --
local rcDeselectAll = CreateFrame("Button", nil, rcTabToys, "UIPanelButtonTemplate")
rcDeselectAll:SetPoint("BOTTOMLEFT", RAIL_WIDTH + 130, 5)
rcDeselectAll:SetSize(100, 25)
rcDeselectAll:SetText("Deselect all")
rcDeselectAll:SetShown(not rcConfigMode)
rcDeselectAll:SetScript("OnClick", function(self)
	if rcCurrentCategory == UNTAGGED then return end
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
	RefreshMacroTabCounts()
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
rcExportHint:SetText("Ctrl+A to select, Ctrl+C to copy -- then paste over the RC_DEFAULT_TAGS and RC_DEFAULT_TOY_LISTS tables in RandomCosplayDefaults.lua and /reload. Custom tags on this account are exported as shipped tags -- delete any line that shouldn't ship.")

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
	-- Shipped tags plus every custom tag on this (dev) account -- which
	-- is exactly how a tag gets promoted to shipped: curate it as a
	-- custom tag in config mode, export, paste. A name that shouldn't
	-- ship just gets deleted from the pasted output --
	local exportTags = {}
	for _, tag in ipairs(RC_DEFAULT_TAGS) do
		table.insert(exportTags, tag)
	end
	for _, tag in ipairs(GetCustomTags()) do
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
		-- toy -- shipping that would just be noise) and "Any" (never has
		-- per-toy data) --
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
rcExportButton:SetPoint("BOTTOMLEFT", RAIL_WIDTH + 15, 5)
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
rcListener:SetScript("OnEvent", function(self, event, arg1)
	if event == "ADDON_LOADED" and arg1 == addon then
		EnsureCollectionsLoaded()
		rcOptions = rcOptions or {}
		rcSettings = rcSettings or {}
		rcSettings.categoryEnabled = rcSettings.categoryEnabled or {}
		rcSettings.customTags = rcSettings.customTags or {}
		-- A custom tag promoted into RC_DEFAULT_TAGS (the dev workflow:
		-- curate as custom in config mode, export, paste) stops being
		-- listed as custom here -- its per-toy data lives under the same
		-- name either way, so nothing else needs to move --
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
			rcMacroCatRows[cat].enable:SetChecked(rcSettings.categoryEnabled[cat])
		end
		rcShowAllToysCheck:SetChecked(rcSettings.showAllToys == true)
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
	for _, cat in ipairs(CATEGORIES) do
		if rcSettings.categoryEnabled[cat] then
			RefreshCategoryPool(cat)
			SelectRandomCosplayToy(cat)
		end
	end
end

--------------------------------------------------------------------
-- Per-category rotation state
--------------------------------------------------------------------
local rcCatList, rcCatSrc, rcCatPrevToy, rcCatCurrentToy = {}, {}, {}, {}
for _, cat in ipairs(CATEGORIES) do
	rcCatList[cat] = {}
	rcCatPrevToy[cat] = -1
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
for _, cat in ipairs(CATEGORIES) do
	rcCatButtons[cat]:HookScript("PostClick", function()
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
	local list = {}
	if cat == "Any" then
		for _, id in ipairs(GetAnyToyIds()) do
			if C_ToyBox.IsToyUsable(id) ~= false then
				table.insert(list, id)
			end
		end
	else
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
		rcCatSrc[cat] = "\n/click rcButton" .. cat .. " 1\n/click rcButton" .. cat .. " LeftButton 1"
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
	if #rcCatList[cat] == 0 then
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
		return
	end

	local data = rcToysByID[toyID]

	rcCatCurrentToy[cat] = data
	rcCatButtons[cat]:SetAttribute("toy", toyID)
	UpdateCategoryMacro(cat, data.name, data.icon)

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
	local macroIndex = GetMacroIndexByName(cat)
	if macroIndex > 0 then
		EditMacro(macroIndex, cat, icon, body)
	else
		CreateMacro(cat, icon, body, nil)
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
		for _, cat in ipairs(CATEGORIES) do
			if rcSettings.categoryEnabled[cat] then
				RefreshCategoryPool(cat)
				SelectRandomCosplayToy(cat)
			end
		end
		self:UnregisterEvent("PLAYER_ENTERING_WORLD")
	elseif event == "UNIT_SPELLCAST_SUCCEEDED" and arg1 == "player" then
		for _, cat in ipairs(CATEGORIES) do
			local cur = rcCatCurrentToy[cat]
			if cur and cur.spellId == arg3 then
				rcCatPendingUse[cat] = nil
				SelectRandomCosplayToy(cat)
			end
		end
	elseif event == "UNIT_SPELLCAST_FAILED" and arg1 == "player" then
		for _, cat in ipairs(CATEGORIES) do
			local cur = rcCatCurrentToy[cat]
			if cur and cur.spellId == arg3 then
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
		for _, cat in ipairs(CATEGORIES) do
			local cur = rcCatCurrentToy[cat]
			if cur and cur.spellId == arg3 then
				rcCatPendingUse[cat] = nil
			end
		end
	elseif event == "ZONE_CHANGED_NEW_AREA" and rcSettings then
		-- Usability is zone-dependent: after a zone change, re-roll any
		-- enabled category whose current pick the client now reports
		-- unusable -- or that had gone empty and fell back to the
		-- Hearthstone placeholder macro --
		for _, cat in ipairs(CATEGORIES) do
			if rcSettings.categoryEnabled[cat] then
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
		SetActiveTab(rcLastTab)
		rcFloatingWindow:Show()
	end
end
