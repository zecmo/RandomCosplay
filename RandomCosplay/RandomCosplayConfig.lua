-- RandomCosplayConfig.lua -- shipped set catalog, descriptions, groupings,
-- and the stateless set/tag helper functions. Constants and cross-file
-- helpers are published on the shared private table RC.
local addon, RC = ...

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
function RC.GetUngroupedDefaultTags()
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
-- Macro names cap at 16 characters; tag names run to 24. Every place
-- that names, finds, or deletes a set's macro goes through this clamp
-- so long tag names stay consistent everywhere.
--------------------------------------------------------------------
function RC.MacroNameForSet(cat)
	return strsub(cat, 1, 16)
end

function RC.GetCustomTags()
	return (rcSettings and rcSettings.customTags) or {}
end

-- Rail display order for shipped sets, recency-ordered (see
-- ToggleSetVisibility) rather than RC_DEFAULT_TAGS' fixed catalog
-- order. Falls back to that catalog order before saved variables load
-- (RebuildTagRail runs once at file-load time, before ADDON_LOADED) --
function RC.GetShippedOrder()
	return (rcSettings and rcSettings.shippedOrder) or RC_DEFAULT_TAGS
end

-- Custom sets render in Okabe-Ito "sky blue" (colorblind-safe cyan)
-- everywhere they're listed, distinguishing them from shipped sets.
-- Done as an inline color escape so buttons/menus that swap font
-- objects on hover can't clobber it --
function RC.CustomSetLabel(tag)
	return "|cff56B4E9" .. tag .. "|r"
end

-- All and Any (the two derived pseudo-sets) render in the same gold
-- used throughout the default UI, in the rail only -- NORMAL_FONT_COLOR
-- is that "yellow used everywhere" (button text, titles, etc.) --
function RC.PseudoSetLabel(tag)
	return NORMAL_FONT_COLOR:WrapTextInColorCode(tag)
end

function RC.IsShippedTag(tag)
	for _, t in ipairs(RC_DEFAULT_TAGS) do
		if t == tag then return true end
	end
	return false
end

-- Removes tag from list if present, then appends it -- used to send a
-- just-toggled-on set to the bottom of its list (recency ordering) --
function RC.MoveTagToEnd(list, tag)
	for i, t in ipairs(list) do
		if t == tag then
			table.remove(list, i)
			break
		end
	end
	table.insert(list, tag)
end

-- A set unchecked in the Sets menu is out of use entirely: no rail
-- entry, no macro. Config mode ignores the filter -- defaults curation
-- needs every shipped set reachable --
function RC.IsSetHidden(tag)
	return not rcConfigMode and rcSettings and rcSettings.hiddenSets
		and rcSettings.hiddenSets[tag] or false
end

local function rcPrintError(msg)
	print("|cffff5555Random Cosplay:|r " .. msg)
end

function RC.ValidateNewTagName(name)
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
	for _, t in ipairs(RC.GetCustomTags()) do
		if t:lower() == name:lower() then
			rcPrintError('Set "' .. t .. '" already exists.')
			return nil
		end
	end
	return name
end

function RC.ToyHasTag(toyID, tag)
	local opt = rcOptions[toyID]
	local entry = opt and opt[tag]
	return entry and entry.list and true or false
end

-- True when a toy belongs to no set at all -- RC_DEFAULT_TAGS covers
-- the shipped sets, so "All" (forced onto every toy) doesn't count --
function RC.ToyIsUntagged(opt)
	if not opt then return true end
	for _, tag in ipairs(RC_DEFAULT_TAGS) do
		local e = opt[tag]
		if e and e.list then return false end
	end
	for _, tag in ipairs(RC.GetCustomTags()) do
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
function RC.IsToyInAny(opt)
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
	for _, tag in ipairs(RC.GetCustomTags()) do
		if rcSettings.categoryEnabled[tag] then
			local e = opt[tag]
			if e and e.list and e.pool then return true end
		end
	end
	return false
end

function RC.GetAnyToyIds()
	local ids = {}
	for i = 1, #RC.toys do
		local data = RC.toys[i]
		if data.owned and PlayerHasToy(data.id) and C_ToyBox.IsToyUsable(data.id) ~= false
				and RC.IsToyInAny(rcOptions[data.id]) then
			table.insert(ids, data.id)
		end
	end
	return ids
end

--------------------------------------------------------------------
-- Publish shared constants on RC for the other files to localize.
--------------------------------------------------------------------
RC.debug = rcDebug
RC.configMode = rcConfigMode
RC.CATEGORIES = CATEGORIES
RC.CATEGORY_DESCRIPTIONS = CATEGORY_DESCRIPTIONS
RC.CATEGORY_ABBR = CATEGORY_ABBR
RC.CATEGORY_RENAMES = CATEGORY_RENAMES
RC.UNTAGGED = UNTAGGED
RC.DEFAULT_SET_GROUPS = DEFAULT_SET_GROUPS
RC.RAIL_TAGS = RAIL_TAGS
RC.DEFAULT_VISIBLE_SETS = DEFAULT_VISIBLE_SETS
RC.RESERVED_TAG_NAMES = RESERVED_TAG_NAMES
