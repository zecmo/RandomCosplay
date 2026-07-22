-- RandomCosplayMacros.lua -- the per-set toy rotation: builds each set's
-- usable-toy pool, rolls a random non-repeating pick, and keeps that
-- set's macro pointed at it. Also owns the spellcast/zone event handling.
local addon, RC = ...

local rcDebug = RC.debug
local rcToys = RC.toys
local rcToysByID = RC.toysByID

-- Per-set rotation state, keyed by set name and populated lazily. Any
-- set (shipped or custom) can drive a macro. rcCatCurrentToy is published
-- on RC so the UI's rail rows can mirror the current pick for middle-click.
local rcCatList, rcCatSrc, rcCatPrevToy, rcCatCurrentToy = {}, {}, {}, {}
RC.catCurrentToy = rcCatCurrentToy

--------------------------------------------------------------------
-- Removes a category's macro entirely once its "Maintain macro"
-- toggle is switched off, rather than leaving it orphaned/stale.
--------------------------------------------------------------------
function RC.DeleteCategoryMacro(cat)
	if InCombatLockdown() then return end
	local macroIndex = GetMacroIndexByName(RC.MacroNameForSet(cat))
	if macroIndex > 0 then
		DeleteMacro(macroIndex)
	end
end

--------------------------------------------------------------------
-- Assigned methods to the UI Panel's Confirm/Okay
--------------------------------------------------------------------
function RC.RCOptionsOkay()
	for cat, enabled in pairs(rcSettings.categoryEnabled) do
		if enabled then
			RC.RefreshCategoryPool(cat)
			RC.SelectRandomCosplayToy(cat)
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
function RC.ReleaseSetRotationState(cat)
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
			RC.SelectRandomCosplayToy(cat)
		end)
	end)
	rcCatButtons[cat] = btn
	return btn
end

--------------------------------------------------------------------
-- Generate the list of valid, enabled toys for one category
--------------------------------------------------------------------
function RC.RefreshCategoryPool(cat)
	-- IsToyUsable(id) == false means the client already knows the toy
	-- can't be used right now (wrong faction, holiday over, etc.) --
	-- silence it from this rotation only. List/pool membership is
	-- untouched, so it returns on its own once usable again. Compared
	-- against false explicitly: anything non-committal from the API
	-- (uncached item data) counts as usable rather than losing the toy.
	local list
	if cat == "Any" then
		-- Already applies the same PlayerHasToy/IsToyUsable filtering --
		list = RC.GetAnyToyIds()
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
local function GetRandomIndexForCategory(cat, size)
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
function RC.SelectRandomCosplayToy(cat)
	if not rcCatList[cat] or #rcCatList[cat] == 0 then
		RC.RefreshCategoryPool(cat)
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
		RC.UpdateCategoryMacro(cat, "Hearthstone", 134414)
		RC.SyncRailMacroButton(cat)
		return
	end

	local data = rcToysByID[toyID]

	rcCatCurrentToy[cat] = data
	EnsureCatButton(cat):SetAttribute("toy", toyID)
	RC.UpdateCategoryMacro(cat, data.name, data.icon)
	RC.SyncRailMacroButton(cat)

	table.remove(rcCatList[cat], rnd)

	if rcDebug then
		print("=== [" .. cat .. "] Selected: " .. data.name)
	end
end

--------------------------------------------------------------------
-- Update/Create a category's macro [macro name == category name]
--------------------------------------------------------------------
function RC.UpdateCategoryMacro(cat, name, icon)
	if InCombatLockdown() then return end
	local body = "#showtooltip " .. name .. rcCatSrc[cat]
	local macroName = RC.MacroNameForSet(cat)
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
function RC.WaitThenSetRandomCosplay(cat)
	C_Timer.After(1, function()
		local ticker
		ticker = C_Timer.NewTicker(1, function()
			RC.SelectRandomCosplayToy(cat)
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
				RC.RefreshCategoryPool(cat)
				RC.SelectRandomCosplayToy(cat)
			end
		end
		self:UnregisterEvent("PLAYER_ENTERING_WORLD")
	elseif event == "UNIT_SPELLCAST_SUCCEEDED" and arg1 == "player" then
		for cat, cur in pairs(rcCatCurrentToy) do
			if cur.spellId == arg3 then
				rcCatPendingUse[cat] = nil
				RC.SelectRandomCosplayToy(cat)
			end
		end
	elseif event == "UNIT_SPELLCAST_FAILED" and arg1 == "player" then
		for cat, cur in pairs(rcCatCurrentToy) do
			if cur.spellId == arg3 then
				rcCatPendingUse[cat] = nil
				RC.WaitThenSetRandomCosplay(cat)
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
					RC.RefreshCategoryPool(cat)
					RC.SelectRandomCosplayToy(cat)
				end
			end
		end
	end
end)
