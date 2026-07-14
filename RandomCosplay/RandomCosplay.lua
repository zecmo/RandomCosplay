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

local function BuildToyList()
	wipe(rcToys)
	wipe(rcToysByID)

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
	if rcFiltersBaselined then
		-- Already established a real baseline this session -- trust and
		-- preserve exactly whatever we just captured, no matter what it is.
		tx.SetCollectedShown(savedCollected)
		tx.SetUncollectedShown(savedUncollected)
		for i = 1, C_PetJournal.GetNumPetSources() do
			tx.SetSourceTypeFilter(i, savedSources[i])
		end
		for i = 1, GetNumExpansions() do
			tx.SetExpansionTypeFilter(i, savedExpansions[i])
		end
	else
		-- First scan this session -- Blizzard's own defaults may never
		-- have been seeded (see comment above rcFiltersBaselined). Set
		-- them ourselves, exactly once, instead of preserving a state
		-- that was never actually initialized by anything.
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
-- Tab: Toys [pick a category first, like OPie's Custom Rings ring
-- list, then toggle which toys belong to that category's pool]
--------------------------------------------------------------------

local rcCurrentCategory = CATEGORIES[1]

local rcCategoryButtons = {}
local rcVisibleCatCount = 0
for _, cat in ipairs(CATEGORIES) do
	-- "All" has nothing to curate (see SyncNewToysIntoOptions -- it always
	-- forces list = true), so there's no reason to expose it while
	-- curating other categories' shipped defaults. "Any" is fully derived
	-- (see GetAnyToyIds) and never has its own per-toy list/pool data, so
	-- it never gets a button at all, in either mode --
	local shown = cat ~= "Any" and (cat ~= "All" or not rcConfigMode)
	local b = CreateFrame("Button", nil, rcTabToys, "UIPanelButtonTemplate")
	b:SetSize(76, 22)
	b:SetText(cat)
	b:SetShown(shown)
	if shown then
		rcVisibleCatCount = rcVisibleCatCount + 1
		b:SetPoint("TOPLEFT", 5 + (rcVisibleCatCount-1)*80, -2)
	end
	rcCategoryButtons[cat] = b
end

-- Description [fixed text, placed beside the category buttons instead of
-- its own line, to leave more vertical room for the toy grid below]
local rcDesc = rcTabToys:CreateFontString(nil, "OVERLAY", "GameFontNormal")
rcDesc:SetPoint("LEFT", rcTabButtons["Toys"], "RIGHT", 10, 0)
rcDesc:SetPoint("RIGHT", rcContent, "TOPRIGHT", -15, -53)
rcDesc:SetJustifyH("LEFT")
rcDesc:SetText(rcConfigMode
	and "Toggle which toys are candidates for the Selected Set's list."
	or "Toggle which toys are active in the pool of the Selected Set.")
rcDesc:SetFont("Fonts\\FRIZQT__.TTF", 13)

-- Search box
local rcSearchBox = CreateFrame("EditBox", nil, rcTabToys, "SearchBoxTemplate")
rcSearchBox:SetPoint("TOPLEFT", 15, -28)
rcSearchBox:SetSize(200, 20)

-- Show-all-toys setting [wired up below, once BuildToyList/RebuildToyRows exist]
local rcShowAllToysCheck = CreateFrame("CheckButton", nil, rcTabToys, "UICheckButtonTemplate")
rcShowAllToysCheck:SetPoint("LEFT", rcSearchBox, "RIGHT", 20, 0)
rcShowAllToysCheck:SetSize(25, 25)
rcShowAllToysCheck.Text:SetText("  Include uncollected toys")
rcShowAllToysCheck.Text:SetTextColor(1, 1, 1, 1)
rcShowAllToysCheck.Text:SetFont("Fonts\\FRIZQT__.TTF", 12)

-- Scroll Frame
local rcOptionsScroll = CreateFrame("ScrollFrame", nil, rcTabToys, "UIPanelScrollFrameTemplate")
rcOptionsScroll:SetPoint("TOPLEFT", 0, -58)
rcOptionsScroll:SetPoint("BOTTOMRIGHT", -20, 50)

-- Divider
local rcDivider = rcOptionsScroll:CreateLine()
rcDivider:SetStartPoint("BOTTOMLEFT", 20, -10)
rcDivider:SetEndPoint("BOTTOMRIGHT", 0, -10)
rcDivider:SetColorTexture(0.25, 0.25, 0.25, 1)
rcDivider:SetThickness(1.2)

-- Scroll Frame child
local rcScrollChild = CreateFrame("Frame")
rcOptionsScroll:SetScrollChild(rcScrollChild)
rcScrollChild:SetWidth(COMMON_WIDTH-55)
rcScrollChild:SetHeight(1)

--------------------------------------------------------------------
-- Toy row buttons [visual copied from OPie's Custom Ring "Toys" slice
-- picker: quickslot-bordered icon + name + tooltip, in a 2-column grid],
-- but click behaves as an on/off toggle rather than "add to ring", and
-- toggles membership in whichever category is currently selected above.
--------------------------------------------------------------------

local COLS = 3
local GRID_WIDTH = COMMON_WIDTH-55
local COL_OFFSET = math.floor(GRID_WIDTH / COLS)
local ROW_WIDTH, ROW_HEIGHT, ROW_STEP, ICON_SIZE = COL_OFFSET - 6, 42, 44, 28

local function PlayCheckboxSound(self)
	PlaySound(SOUNDKIT[self:GetChecked() and "IG_MAINMENU_OPTION_CHECKBOX_ON" or "IG_MAINMENU_OPTION_CHECKBOX_OFF"])
end

local function CreateToyButtonShell(parent)
	local f = CreateFrame("CheckButton", nil, parent)
	f:SetSize(ROW_WIDTH, ROW_HEIGHT)

	-- Subtle cell background so each toy reads as a contained card
	-- instead of floating in empty space --
	f.cellBg = f:CreateTexture(nil, "BACKGROUND", nil, -2)
	f.cellBg:SetAllPoints(f)
	f.cellBg:SetColorTexture(1, 1, 1, 0.06)

	-- Thin border, same grey tone as the dividers used elsewhere in this UI --
	local borderColor = {0.3, 0.3, 0.3, 1}
	local borderTop = f:CreateTexture(nil, "BORDER")
	borderTop:SetColorTexture(unpack(borderColor))
	borderTop:SetPoint("TOPLEFT", 0, 0)
	borderTop:SetPoint("TOPRIGHT", 0, 0)
	borderTop:SetHeight(1)
	local borderBottom = f:CreateTexture(nil, "BORDER")
	borderBottom:SetColorTexture(unpack(borderColor))
	borderBottom:SetPoint("BOTTOMLEFT", 0, 0)
	borderBottom:SetPoint("BOTTOMRIGHT", 0, 0)
	borderBottom:SetHeight(1)
	local borderLeft = f:CreateTexture(nil, "BORDER")
	borderLeft:SetColorTexture(unpack(borderColor))
	borderLeft:SetPoint("TOPLEFT", 0, 0)
	borderLeft:SetPoint("BOTTOMLEFT", 0, 0)
	borderLeft:SetWidth(1)
	local borderRight = f:CreateTexture(nil, "BORDER")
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
	f:SetScript("OnClick", function(self)
		if not self.owned and not rcConfigMode then
			-- Uncollected toys can only be pre-added to a category's list
			-- (config mode), not activated in its pool -- you can't use
			-- a toy you don't have yet --
			self:SetChecked(false)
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
function ReflowToyGrid()
	local query = rcSearchBox:GetText():lower()
	local shown = 0
	for i = 1, #rcToys do
		local row = rcToyButtons[i]
		local data = rcToys[i]
		local matchesSearch = query == "" or data.name:lower():find(query, 1, true)
		local inList = true
		if not rcConfigMode then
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

		if rcConfigMode then
			local otherCats = {}
			if opt then
				for _, c in ipairs(CATEGORIES) do
					if c ~= rcCurrentCategory then
						local e = opt[c]
						local v = e and (rcConfigMode and e.list or e.pool)
						if v then table.insert(otherCats, CATEGORY_ABBR[c] or c) end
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

for _, cat in ipairs(CATEGORIES) do
	rcCategoryButtons[cat]:SetScript("OnClick", function(self)
		rcCurrentCategory = cat
		for c, b in pairs(rcCategoryButtons) do
			if c == cat then b:LockHighlight() else b:UnlockHighlight() end
		end
		RebuildToyRows()
	end)
end
rcCategoryButtons[rcCurrentCategory]:LockHighlight()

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
					local shipped = RC_DEFAULT_TOY_LISTS[id]
					local seedList = shipped and shipped[cat] or false
					opt[cat] = {list = seedList, pool = false}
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
rcSelectAll:SetPoint("BOTTOMLEFT", 15, 5)
rcSelectAll:SetSize(100, 25)
rcSelectAll:SetText("Select all")
-- Bulk-selecting straight from the full collection is too blunt while
-- curating the list itself -- only offered in pool mode --
rcSelectAll:SetShown(not rcConfigMode)
rcSelectAll:SetScript("OnClick", function(self)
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
			elseif entry.list then
				-- Pool mode only activates toys already in this category's list --
				entry.pool = true
				rcToyButtons[i]:SetChecked(true)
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
rcDeselectAll:SetPoint("BOTTOMLEFT", 130, 5)
rcDeselectAll:SetSize(100, 25)
rcDeselectAll:SetText("Deselect all")
rcDeselectAll:SetShown(not rcConfigMode)
rcDeselectAll:SetScript("OnClick", function(self)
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
		elseif entry.list then
			-- Pool mode only affects toys already in this category's list --
			entry.pool = false
			rcToyButtons[i]:SetChecked(false)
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
rcExportHint:SetText("Ctrl+A to select, Ctrl+C to copy -- then paste over the RC_DEFAULT_TOY_LISTS table in RandomCosplayDefaults.lua and /reload.")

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
-- active" flag, not a curation choice, so it has no place in a shipped
-- default (see the "each pool field defaults to false" rule) --
local function BuildDefaultsExportString()
	local ids = {}
	for id, opt in pairs(rcOptions) do
		if type(opt) == "table" then
			table.insert(ids, id)
		end
	end
	table.sort(ids)

	local lines = {"RC_DEFAULT_TOY_LISTS = {"}
	for _, id in ipairs(ids) do
		local opt = rcOptions[id]
		local catsOut = {}
		for _, cat in ipairs(CATEGORIES) do
			-- "All" is always list = true (see SyncNewToysIntoOptions) --
			-- shipping that for every toy would just be noise --
			local entry = opt[cat]
			if cat ~= "All" and entry and entry.list then
				table.insert(catsOut, cat .. " = true")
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
rcExportButton:SetPoint("BOTTOMLEFT", 15, 5)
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
		BuildToyList()
		SyncNewToysIntoOptions()
		RebuildToyRows()
		self:UnregisterEvent("ADDON_LOADED")
	elseif (event == "NEW_TOY_ADDED" or event == "TOYS_UPDATED") and rcOptions then
		BuildToyList()
		SyncNewToysIntoOptions()
		RebuildToyRows()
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
-- Generate the list of valid, enabled toys for one category
--------------------------------------------------------------------
function RefreshCategoryPool(cat)
	if cat == "Any" then
		rcCatList[cat] = GetAnyToyIds()
	else
		rcCatList[cat] = {}
		for i = 1, #rcToys do
			local data = rcToys[i]
			local opt = rcOptions[data.id]
			local entry = opt and opt[cat]
			if entry and entry.list and entry.pool and PlayerHasToy(data.id) then
				table.insert(rcCatList[cat], data.id)
			end
		end
	end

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

	if #rcCatList[cat] == 0 then
		rcCatCurrentToy[cat] = nil
		UpdateCategoryMacro(cat, "Hearthstone", 134414)
		return
	end

	local rnd = GetRandomIndexForCategory(cat, #rcCatList[cat])
	local toyID = rcCatList[cat][rnd]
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
				SelectRandomCosplayToy(cat)
			end
		end
	elseif event == "UNIT_SPELLCAST_FAILED" and arg1 == "player" then
		for _, cat in ipairs(CATEGORIES) do
			local cur = rcCatCurrentToy[cat]
			if cur and cur.spellId == arg3 then
				WaitThenSetRandomCosplay(cat)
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
