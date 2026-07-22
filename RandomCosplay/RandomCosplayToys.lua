-- RandomCosplayToys.lua -- scans the player's toy collection into rcToys /
-- rcToysByID, keeps them synced with saved per-toy set data, and drives
-- the Toy Box cross-links. Collection state is published on RC.
local addon, RC = ...

local rcConfigMode = RC.configMode
local CATEGORIES = RC.CATEGORIES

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
-- honored regardless of this window. Published on RC because the TOYS_UPDATED
-- handler that consults it lives in the UI file.
RC.suppressRescanUntil = 0

function RC.BuildToyList()
	wipe(rcToys)
	wipe(rcToysByID)

	-- Arm the echo-suppression window before we touch any filters (see
	-- rcSuppressRescanUntil). Covers the whole scan plus the TOYS_UPDATED
	-- events it queues, which arrive over the next frame or two.
	RC.suppressRescanUntil = GetTime() + 0.5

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

	RC.SortToyList()
end

-- Owned toys lead, uncollected trail, alphabetical within each group.
-- With Favorites first on, the player's Toy Box favorites (always
-- owned) rise to the very top -- still alphabetical among themselves.
-- Split out of BuildToyList so the checkbox can re-sort without a full
-- collection rescan --
function RC.SortToyList()
	local favoritesFirst = rcSettings and rcSettings.favoritesFirst
	table.sort(rcToys, function(a, b)
		if favoritesFirst and a.favorited ~= b.favorited then return a.favorited end
		if a.owned ~= b.owned then return a.owned end
		return a.name < b.name
	end)
end

function RC.SyncNewToysIntoOptions()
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

--------------------------------------------------------------------
-- C_ToyBox's filter functions (SetFilterString, SetAllSourceTypeFilters,
-- ForceToyRefilter, etc.) are backed by Blizzard_Collections, which is
-- load-on-demand -- on a fresh install the player hasn't necessarily
-- opened the Collections Journal yet this session, so it may not be
-- loaded when BuildToyList first runs, leaving the toy list empty.
--------------------------------------------------------------------
function RC.EnsureCollectionsLoaded()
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
function RC.OpenToyInToyBox(toyID)
	RC.EnsureCollectionsLoaded()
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
function RC.RequestRescan()
	if rcRescanScheduled then return end
	rcRescanScheduled = true
	C_Timer.After(0.2, function()
		rcRescanScheduled = false
		if not rcOptions then return end
		RC.BuildToyList()
		RC.SyncNewToysIntoOptions()
		RC.RebuildToyRows()
	end)
end

RC.toys = rcToys
RC.toysByID = rcToysByID
