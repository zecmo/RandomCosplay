--------------------------------------------------------------------
-- Shipped defaults: which tags a toy starts with.
--
-- The shipped tag list itself (RC_DEFAULT_TAGS) lives in
-- RandomCosplay.lua, next to the per-tag descriptions -- this file only
-- carries the per-toy memberships.
--
-- Generated with the "Export Defaults" button (Toys tab, config mode):
-- copy/paste its RC_DEFAULT_TOY_LISTS output over the table below, then
-- /reload to pick it up. Only tags already in RC_DEFAULT_TAGS are
-- exported -- custom sets are excluded and stay local to each account.
-- To promote a custom set to shipped: add its exact name to
-- RC_DEFAULT_TAGS (plus a description) in RandomCosplay.lua and /reload
-- -- its existing toy memberships carry over automatically, since
-- they're stored by tag name either way -- then re-run Export Defaults
-- and paste the result here.
-- Tags beyond the original six categories are tag-only for now -- no
-- macro or Cosplays row until the Sets phase decouples those.
--
-- RC_DEFAULT_TOY_LISTS format: [toyID] = { TagName = true, ... }
-- Only list membership is captured here. On a fresh install (or when a
-- listed toy is first acquired) a shipped entry seeds BOTH list and pool,
-- so the toy is active in rotation out of the box -- see the seeding branch
-- in SyncNewToysIntoOptions. Toys the player later curates keep whatever
-- pool state they set; this default only affects the first-seen seed.
--------------------------------------------------------------------

RC_DEFAULT_TOY_LISTS = {
	[1973] = { Full = true }, -- Orb of Deception
	[13379] = { Flair = true, Noisy = true, React = true }, -- Piccolo of the Flaming Fire
	[17716] = { Eng = true }, -- Snowmaster 9000
	[18660] = { Eng = true }, -- World Enlarger
	[18984] = { Ports = true, Eng = true }, -- Dimensional Ripper - Everlook
	[18986] = { Ports = true, Eng = true }, -- Ultrasafe Transporter: Gadgetzan
	[23767] = { Props = true, Remote = true }, -- Crashin' Thrashin' Robot
	[30542] = { Ports = true, Eng = true }, -- Dimensional Ripper - Area 52
	[30544] = { Ports = true, Eng = true }, -- Ultrasafe Transporter: Toshley's Station
	[30690] = { Props = true, Firework = true }, -- Power Converter
	[32542] = { Props = true }, -- Imp in a Ball
	[32566] = { Props = true }, -- Picnic Basket
	[32782] = { Fight = true }, -- Time-Lost Figurine
	[33219] = { Props = true }, -- Goblin Gumbo Kettle
	[33223] = { Props = true, Seat = true }, -- Fishing Chair
	[33927] = { Props = true, Placed = true, Brew = true }, -- Brewfest Pony Keg
	[34480] = { Props = true }, -- Romantic Picnic Basket
	[34499] = { Props = true }, -- Paper Flying Machine Kit
	[34686] = { Fragile = true, Props = true }, -- Brazier of Dancing Flames
	[35227] = { Props = true }, -- Goblin Weather Machine - Prototype 01-B
	[35275] = { Full = true }, -- Orb of the Sin'dorei
	[36862] = { Props = true }, -- Worn Troll Dice
	[36863] = { Props = true }, -- Decahedral Dwarven Dice
	[37254] = { Full = true, Fight = true, Flair = true }, -- Super Simian Sphere
	[37460] = { Pets = true }, -- Rope Pet Leash
	[37710] = { Props = true, Incap = true, Remote = true }, -- Crashin' Thrashin' Racer Controller
	[38301] = { Props = true, React = true }, -- D.I.S.C.O.
	[38578] = { Corpse = true }, -- The Flag of Ownership
	[40727] = { Eng = true }, -- Gnomish Gravity Well
	[40768] = { Mail = true }, -- MOLL-E
	[40895] = { Eng = true }, -- Gnomish X-Ray Specs
	[43499] = { Fight = true }, -- Iron Boot Flask
	[43824] = { Zone = true }, -- The Schools of Arcane Magic - Mastery
	[44430] = { Props = true }, -- Titanium Seal of Dalaran
	[44606] = { Props = true }, -- Toy Train Set
	[44719] = { Fight = true }, -- Frenzyheart Brew
	[44820] = { Pets = true }, -- Red Ribbon Pet Leash
	[45011] = { Banner = true }, -- Stormwind Banner
	[45013] = { Props = true, Banner = true }, -- Thunder Bluff Banner
	[45014] = { Banner = true }, -- Orgrimmar Banner
	[45015] = { Props = true, Banner = true }, -- Sen'jin Banner
	[45016] = { Props = true, Banner = true }, -- Undercity Banner
	[45017] = { Props = true, Banner = true }, -- Silvermoon City Banner
	[45018] = { Banner = true }, -- Ironforge Banner
	[45019] = { Banner = true }, -- Gnomeregan Banner
	[45020] = { Banner = true }, -- Exodar Banner
	[45021] = { Banner = true }, -- Darnassus Banner
	[45057] = { Props = true }, -- Wind-Up Train Wrecker
	[45063] = { Props = true }, -- Foam Sword Rack
	[45984] = { Props = true }, -- Unusual Compass
	[46709] = { Props = true, Incap = true, Remote = true }, -- MiniZep Controller
	[46780] = { Props = true, Placed = true, Dummy = true }, -- Ogre Pinata
	[46843] = { Props = true, Banner = true, Placed = true }, -- Argent Crusader's Banner
	[48933] = { Ports = true, Eng = true }, -- Wormhole Generator: Northrend
	[49703] = { Props = true, Firework = true }, -- Perpetual Purple Firework
	[50471] = { Props = true }, -- The Heartbreaker
	[52201] = { Full = true }, -- Muradin's Favor
	[52253] = { Props = true, Summon = true, Noisy = true }, -- Sylvanas' Music Box
	[53057] = { Full = true }, -- Faded Wizard Hat
	[54212] = { Incap = true }, -- Instant Statue Pedestal
	[54343] = { Props = true, Incap = true, Remote = true }, -- Blue Crashin' Thrashin' Racer Controller
	[54437] = { Props = true, Placed = true }, -- Tiny Green Ragdoll
	[54438] = { Props = true }, -- Tiny Blue Ragdoll
	[54452] = { Hearth = true }, -- Ethereal Portal
	[60854] = { Eng = true }, -- Loot-A-Rang
	[63141] = { Props = true }, -- Tol Barad Searchlight
	[63269] = { Props = true }, -- Loaded Gnomish Dice
	[64358] = { Full = true, Props = true, Summon = true, Noisy = true, Clone = true }, -- Highborne Soul Mirror
	[64361] = { Props = true }, -- Druid and Priest Statue Set
	[64373] = { Props = true, Summon = true }, -- Chalice of the Mountain Kings
	[64383] = { Props = true, Noisy = true }, -- Kaldorei Wind Chimes
	[64456] = { Props = true, Summon = true }, -- Arrival of the Naaru
	[64457] = { Ports = true }, -- The Last Relic of Argus
	[64481] = { Fragile = true }, -- Blessing of the Old God
	[64482] = { Props = true }, -- Puzzle Box of Yogg-Saron
	[64488] = { Hearth = true }, -- The Innkeeper's Daughter
	[64646] = { Fight = true }, -- Bones of Transformation
	[64651] = { Fragile = true }, -- Wisp Amulet
	[64881] = { Props = true }, -- Pendant of the Scarab Storm
	[64997] = { Props = true }, -- Tol Barad Searchlight
	[66888] = { Fight = true }, -- Stave of Fur and Claw
	[67097] = { Props = true, Fires = true }, -- Grim Campfire
	[68806] = { Full = true }, -- Kalytha's Haunted Locket
	[69215] = { Props = true, Mount = true }, -- War Party Hitching Post
	[69227] = { Props = true }, -- Fool's Gold
	[69775] = { Flair = true }, -- Vrykul Drinking Horn
	[69776] = { Incap = true }, -- Ancient Amber
	[69777] = { Props = true }, -- Haunted War Drum
	[69895] = { Props = true }, -- Green Balloon
	[69896] = { Props = true }, -- Yellow Balloon
	[70159] = { Props = true }, -- Mylune's Call
	[70161] = { Props = true, Seat = true }, -- Mushroom Chair
	[70722] = { Props = true, Fires = true }, -- Little Wickerman
	[71137] = { Props = true, Summon = true, Critter = true, Brew = true }, -- Brewfest Keg Pony
	[71259] = { Full = true }, -- Leyara's Locket
	[71628] = { Props = true }, -- Sack of Starfish
	[72159] = { Fight = true }, -- Magical Ogre Idol
	[72161] = { Incap = true }, -- Spurious Sarcophagus
	[75042] = { Props = true }, -- Flimsy Yellow Balloon
	[79769] = { Full = true, Flair = true }, -- Demon Hunter's Aspect
	[80822] = { Props = true }, -- The Golden Banana
	[82467] = { Props = true }, -- Ruthers' Harness
	[85500] = { Rafts = true }, -- Anglers Fishing Raft
	[86565] = { Zone = true }, -- Battle Horn
	[86568] = { Full = true }, -- Mr. Smite's Brass Compass
	[86571] = { Flair = true }, -- Kang's Bindstone
	[86573] = { Fragile = true, Incap = true }, -- Shard of Archstone
	[86575] = { Flair = true }, -- Chalice of Secrets
	[86578] = { Zone = true, Snacks = true }, -- Eternal Warrior's Sigil
	[86582] = { Zone = true }, -- Aqua Jewel
	[86583] = { Banner = true }, -- Salyin Battle Banner
	[86586] = { Props = true, Noisy = true, Critter = true }, -- Panflute of Pandaria
	[86588] = { Props = true, Firework = true }, -- Pandaren Firework Launcher
	[86589] = { Full = true, Flair = true, Friends = true }, -- Ai-Li's Skymirror
	[86590] = { Zone = true }, -- Essence of the Breeze
	[86593] = { Full = true, Flair = true }, -- Hozen Beach Ball
	[86594] = { Zone = true }, -- Helpful Wikky's Whistle
	[86596] = { Props = true, Seat = true }, -- Nat's Fishing Chair
	[87214] = { Eng = true }, -- Blingtron 4000
	[87215] = { Ports = true, Eng = true }, -- Wormhole Generator: Pandaria
	[87528] = { Flair = true }, -- Honorary Brewmaster Keg
	[88370] = { Props = true }, -- Puntable Marmot
	[88375] = { Props = true, Placed = true, Dummy = true }, -- Turnip Punching Bag
	[88377] = { Friends = true }, -- Turnip Paint "Gun"
	[88381] = { Props = true }, -- Silversage Incense
	[88385] = { Critter = true }, -- Hozen Idol
	[88387] = { Props = true }, -- Shushen's Spittoon
	[88417] = { Fragile = true, Flair = true }, -- Gokk'lok's Shell
	[88531] = { Props = true, Brew = true }, -- Lao Chin's Last Mug
	[88566] = { Full = true }, -- Krastinov's Bag of Horrors
	[88579] = { Props = true, Placed = true, Brew = true }, -- Jin Warmkeg's Brew
	[88580] = { Friends = true }, -- Ken-Ken's Mask
	[88584] = { Props = true }, -- Totem of Harmony
	[88589] = { Corpse = true }, -- Cremating Torch
	[88801] = { Props = true }, -- Flippable Table
	[88802] = { Props = true, Incap = true, Remote = true }, -- Foxicopter Controller
	[89139] = { Pets = true }, -- Chain Pet Leash
	[89205] = { Props = true }, -- Mini Mana Bomb
	[89222] = { Pets = true }, -- Cloud Ring
	[89614] = { Zone = true, Placed = true, Dummy = true }, -- Anatomical Dummy
	[89869] = { Props = true }, -- Pandaren Scarecrow
	[89999] = { Props = true, Firework = true }, -- Everlasting Alliance Firework
	[90000] = { Props = true, Firework = true }, -- Everlasting Horde Firework
	[90067] = { Friends = true }, -- B. F. F. Necklace
	[90175] = { Corpse = true }, -- Gin-Ji Knife Set
	[90427] = { Flair = true, Props = true, Incap = true, Brew = true }, -- Pandaren Brewpack
	[90883] = { Friends = true }, -- The Pigskin
	[90888] = { Friends = true }, -- Special Edition Foot Ball
	[90899] = { Props = true, Noisy = true, React = true }, -- Darkmoon Whistle
	[91904] = { Props = true }, -- Stackable Stag
	[92738] = { Flair = true, Hats = true }, -- Safari Hat
	[95567] = { Ports = true }, -- Kirin Tor Beacon
	[95568] = { Ports = true }, -- Sunreaver Beacon
	[95589] = { Banner = true }, -- Glorious Standard of the Kirin Tor Offensive
	[95590] = { Props = true }, -- Glorious Standard of the Sunreaver Onslaught
	[97921] = { Props = true }, -- Bom'bay's Color-Seein' Sauce
	[97942] = { Props = true, Noisy = true }, -- Sen'jin Spirit Drum
	[97994] = { Props = true }, -- Darkmoon Seesaw
	[98132] = { Props = true, Incap = true }, -- Shado-Pan Geyser Gun
	[98136] = { Props = true, Incap = true, Remote = true }, -- Gastropod Shell
	[98552] = { Props = true }, -- Xan'tish's Flute
	[101571] = { Flair = true, Hats = true, Noisy = true }, -- Moonfang Shroud
	[102467] = { Zone = true }, -- Censer of Eternal Agony
	[103685] = { Full = true }, -- Celestial Defender's Medallion
	[104262] = { Flair = true }, -- Odd Polished Stone
	[104294] = { Full = true }, -- Rime of the Time-Lost Mariner
	[104302] = { Flair = true }, -- Blackflame Daggers
	[104309] = { Props = true, Fires = true }, -- Eternal Kiln
	[104318] = { Props = true, Incap = true, Remote = true }, -- Crashin' Thrashin' Flyer Controller
	[104323] = { Friends = true }, -- The Swineskin
	[104324] = { Friends = true }, -- Foot Ball
	[104329] = { Zone = true }, -- Ash-Covered Horn
	[104331] = { Props = true }, -- Warning Sign
	[105898] = { Fight = true }, -- Moonfang's Paw
	[108631] = { Props = true, Incap = true, Remote = true }, -- Crashin' Thrashin' Roller Controller
	[108632] = { Props = true, Incap = true, Remote = true }, -- Crashin' Thrashin' Flamer Controller
	[108633] = { Props = true, Incap = true, Remote = true }, -- Crashin' Thrashin' Cannon Controller
	[108634] = { Props = true, Incap = true, Remote = true }, -- Crashin' Thrashin' Mortar Controller
	[108635] = { Props = true, Incap = true, Remote = true }, -- Crashin' Thrashin' Killdozer Controller
	[108735] = { Props = true, Summon = true, Noisy = true }, -- Arena Master's War Horn
	[108739] = { Flair = true }, -- Pretty Draenor Pearl
	[108743] = { Flair = true }, -- Deceptia's Smoldering Boots
	[108745] = { Props = true, Summon = true, Clone = true }, -- Personal Hologram
	[109183] = { Eng = true }, -- World Shrinker
	[109739] = { Props = true }, -- Star Chart
	[110560] = { Ports = true }, -- Garrison Hearthstone
	[111476] = { Flair = true }, -- Stolen Breath
	[111821] = { Eng = true }, -- Blingtron 5000
	[112059] = { Ports = true, Eng = true }, -- Wormhole Centrifuge
	[112324] = { Props = true, Mount = true }, -- Nightmarish Hitching Post
	[113096] = { Fight = true }, -- Bloodmane Charm
	[113375] = { Flair = true }, -- Vindicator's Armor Polish Kit
	[113540] = { Zone = true, Snacks = true }, -- Ba'ruun's Bountiful Bloom
	[113542] = { Flair = true, Fall = true }, -- Whispers of Rai'Vosh
	[113543] = { Zone = true }, -- Spirit of Shinri
	[113570] = { Incap = true }, -- Ancient's Bloom
	[113631] = { Critter = true }, -- Hypnosis Goggles
	[113670] = { Props = true, Noisy = true }, -- Mournful Moan of Murmur
	[114227] = { Props = true }, -- Bubble Wand
	[115468] = { Flair = true }, -- Permanent Frost Essence
	[115501] = { Zone = true }, -- Kowalski's Music Box
	[115503] = { Zone = true }, -- Blazing Diamond Pendant
	[115506] = { Zone = true }, -- Treessassin's Guise
	[116067] = { Fight = true }, -- Ring of Broken Promises
	[116113] = { Zone = true }, -- Breath of Talador
	[116115] = { Full = true, Flair = true }, -- Blazing Wings
	[116120] = { Props = true, Incap = true, Snacks = true }, -- Tasty Talador Lunch
	[116122] = { Props = true }, -- Burning Legion Missive
	[116125] = { Incap = true }, -- Klikixx's Webspinner
	[116139] = { Props = true }, -- Haunting Memento
	[116400] = { Friends = true }, -- Silver-Plated Turkey Shooter
	[116435] = { Props = true, Fires = true }, -- Cozy Bonfire
	[116440] = { Fight = true }, -- Burning Defender's Medallion
	[116456] = { Props = true }, -- Scroll of Storytelling
	[116651] = { Props = true }, -- True Love Prism
	[116689] = { Props = true, Seat = true }, -- Pineapple Lounge Cushion
	[116690] = { Props = true, Seat = true }, -- Safari Lounge Cushion
	[116691] = { Props = true, Seat = true }, -- Zhevra Lounge Cushion
	[116692] = { Props = true, Seat = true }, -- Fuzzy Green Lounge Cushion
	[116757] = { Props = true, Fires = true }, -- Steamworks Sausage Grill
	[116758] = { Flair = true, Banner = true }, -- Brewfest Banner
	[116763] = { Props = true, Incap = true, Remote = true }, -- Crashin' Thrashin' Shredder Controller
	[116856] = { Flair = true }, -- "Blooming Rose" Contender's Costume
	[116888] = { Flair = true }, -- "Night Demon" Contender's Costume
	[116889] = { Flair = true }, -- "Purple Phantom" Contender's Costume
	[116890] = { Flair = true }, -- "Santo's Sun" Contender's Costume
	[116891] = { Flair = true }, -- "Snowy Owl" Contender's Costume
	[117550] = { Flair = true, Props = true }, -- Angry Beehive
	[117569] = { Flair = true, Props = true }, -- Giant Deathweb Egg
	[117573] = { Props = true, Fires = true }, -- Wayfarer's Bonfire
	[118191] = { Props = true, Summon = true }, -- Archmage Vargoth's Spare Staff
	[118221] = { Critter = true }, -- Petrification Stone
	[118222] = { Props = true }, -- Spirit of Bashiok
	[118244] = { Full = true }, -- Iron Buccaneer's Hat
	[118427] = { Props = true }, -- Autographed Hearthstone Card
	[118716] = { Fragile = true }, -- Goren Garb
	[118935] = { Zone = true, Snacks = true }, -- Ever-Blooming Frond
	[118937] = { Full = true }, -- Gamon's Braid
	[118938] = { Full = true }, -- Manastorm's Duplicator
	[119001] = { Props = true, Placed = true, Brew = true }, -- Mystery Keg
	[119003] = { Props = true }, -- Void Totem
	[119039] = { Props = true }, -- Lilian's Warning Sign
	[119083] = { Props = true }, -- Fruit Basket
	[119092] = { Full = true, Flair = true }, -- Moroes' Famous Polish
	[119093] = { Zone = true }, -- Aviana's Feather
	[119134] = { Flair = true }, -- Sargerei Disguise
	[119144] = { Flair = true }, -- Touch of the Naaru
	[119145] = { Props = true }, -- Firefury Totem
	[119160] = { Props = true, Placed = true, React = true }, -- Tickle Totem
	[119163] = { Corpse = true }, -- Soul Inhaler
	[119178] = { Zone = true }, -- Black Whirlwind
	[119180] = { Props = true }, -- Goren "Log" Roller
	[119182] = { Props = true }, -- Soul Evacuation Crystal
	[119210] = { Props = true }, -- Hearthstone Board
	[119211] = { Incap = true }, -- Golden Hearthstone Card: Lord Jaraxxus
	[119212] = { Props = true }, -- Winning Hand
	[119215] = { Full = true }, -- Robo-Gnomebulator
	[119217] = { Corpse = true }, -- Alliance Flag of Victory
	[119218] = { Corpse = true }, -- Horde Flag of Victory
	[119219] = { Corpse = true }, -- Warlord's Flag of Victory
	[119421] = { Full = true }, -- Sha'tari Defender's Medallion
	[119432] = { Incap = true }, -- Botani Camouflage
	[120276] = { Full = true }, -- Outrider's Bridle Chain
	[122117] = { Fight = true }, -- Cursed Feather of Ikzan
	[122119] = { Props = true, Firework = true }, -- Everlasting Darkmoon Firework
	[122121] = { Incap = true, Remote = true }, -- Darkmoon Gazer
	[122122] = { Props = true, Incap = true, Remote = true }, -- Darkmoon Tonk Controller
	[122123] = { Props = true, React = true }, -- Darkmoon Ring-Flinger
	[122126] = { Props = true }, -- Attraction Sign
	[122129] = { Props = true }, -- Fire-Eater's Vial
	[122283] = { Fight = true }, -- Rukhmar's Sacred Memory
	[122293] = { Flair = true, Summon = true, Hats = true, Noisy = true }, -- Trans-Dimensional Bird Whistle
	[122298] = { Full = true, Flair = true }, -- Bodyguard Miniaturization Device
	[122674] = { Props = true, Incap = true }, -- S.E.L.F.I.E. Camera MkII
	[122681] = { Zone = true }, -- Sternfathom's Pet Journal
	[122700] = { Props = true, Noisy = true }, -- Portable Audiophone
	[123851] = { Props = true }, -- Photo B.O.M.B.
	[126931] = { Props = true, Noisy = true }, -- Seafarer's Slidewhistle
	[127394] = { Fragile = true }, -- Podling Camouflage
	[127652] = { Props = true, Fires = true }, -- Felflame Campfire
	[127655] = { Zone = true }, -- Sassy Imp
	[127659] = { Fight = true }, -- Ghostly Iron Buccaneer's Hat
	[127666] = { Incap = true }, -- Vial of Red Goo
	[127668] = { Full = true }, -- Jewel of Hellfire
	[127669] = { Zone = true }, -- Skull of the Mad Chief
	[127670] = { Flair = true }, -- Accursed Tome of the Sargerei
	[127695] = { Pets = true }, -- Spirit Wand
	[127696] = { Pets = true, Clone = true }, -- Magic Pet Mirror
	[127707] = { Pets = true }, -- Indestructible Bone
	[127709] = { Fragile = true }, -- Throbbing Blood Orb
	[127766] = { Props = true }, -- The Perfect Blossom
	[127859] = { Props = true, Incap = true, React = true }, -- Dazzling Rod
	[127864] = { Props = true }, -- Personal Spotlight
	[128223] = { Zone = true, Snacks = true }, -- Bottomless Stygana Mushroom Brew
	[128310] = { Flair = true, Props = true }, -- Burning Blade
	[128328] = { Props = true, Incap = true, Summon = true, Critter = true }, -- Skoller's Bag of Squirrel Treats
	[128471] = { Flair = true }, -- Frostwolf Grunt's Battlegear
	[128536] = { Props = true, Fires = true }, -- Leylight Brazier
	[128636] = { Props = true, Incap = true }, -- Endothermic Blaster
	[128776] = { Incap = true }, -- Red Wooden Sled
	[128794] = { Props = true }, -- Sack of Spectral Spiders
	[128807] = { Full = true }, -- Coin of Many Faces
	[129055] = { Flair = true }, -- Shoe Shine Kit
	[129057] = { Friends = true }, -- Dalaran Disc
	[129093] = { Flair = true }, -- Ravenbear Disguise
	[129113] = { Full = true }, -- Faintly Glowing Flagon of Mead
	[129149] = { Full = true, Flair = true }, -- Death's Door Charm
	[129165] = { Fragile = true }, -- Barnacle-Encrusted Gem
	[129211] = { Props = true }, -- Steamy Romance Novel Kit
	[129279] = { Props = true }, -- Enchanted Stone Whistle
	[129926] = { Full = true }, -- Mark of the Ashtongue
	[129929] = { Ports = true, Zone = true }, -- Ever-Shifting Mirror
	[129938] = { Full = true }, -- Will of Northrend
	[129952] = { Props = true, Summon = true, Clone = true }, -- Hourglass of Eternity
	[129956] = { Props = true, Seat = true }, -- Leather Love Seat
	[129958] = { Pets = true }, -- Leather Pet Leash
	[129960] = { Pets = true }, -- Leather Pet Bed
	[129961] = { Pets = true }, -- Flaming Hoop
	[129965] = { Zone = true }, -- Grizzlesnout's Fang
	[130147] = { Fragile = true }, -- Thistleleaf Branch
	[130151] = { Props = true, Zone = true, Snacks = true }, -- The "Devilsaur" Lunchbox
	[130158] = { Flair = true }, -- Path of Elothir
	[130169] = { Props = true }, -- Tournament Favor
	[130170] = { Props = true }, -- Tear of the Green Aspect
	[130171] = { Incap = true }, -- Cursed Orb
	[130191] = { Props = true }, -- Trapped Treasure Chest Kit
	[130199] = { Props = true }, -- Legion Pocket Portal
	[130209] = { Props = true }, -- Never Ending Toy Chest
	[130214] = { Props = true, Placed = true }, -- Worn Doll
	[130232] = { Props = true }, -- Moonfeather Statue
	[130251] = { Props = true }, -- JewelCraft
	[130254] = { Props = true }, -- Chatterstone
	[131717] = { Zone = true }, -- Starlight Beacon
	[131724] = { Props = true }, -- Crystalline Eye of Undravius
	[131811] = { Zone = true, Fall = true }, -- Rocfeather Skyhorn Kite
	[131812] = { Flair = true }, -- Darkshard Fragment
	[131814] = { Props = true }, -- Whitewater Carp
	[131900] = { Zone = true }, -- Majestic Elderhorn Hoof
	[131933] = { Props = true, Summon = true, Placed = true, Critter = true }, -- Critter Hand Cannon
	[132518] = { Props = true }, -- Blingtron's Circuit Design Tutorial
	[133511] = { Full = true }, -- Gurboggle's Gleaming Bauble
	[133542] = { Incap = true }, -- Tosselwrench's Mega-Accurate Simulation Viewfinder
	[133997] = { Flair = true, Rings = true }, -- Black Ice
	[133998] = { Props = true }, -- Rainbow Generator
	[134004] = { Flair = true }, -- Noble's Eternal Elementium Signet
	[134007] = { Flair = true, Rings = true }, -- Eternal Black Diamond Ring
	[134019] = { Full = true, Flair = true, Props = true, Summon = true, Hats = true }, -- Don Carlos' Famous Hat
	[134020] = { Flair = true, Hats = true }, -- Chef's Hat
	[134021] = { Props = true }, -- X-52 Rocket Helmet
	[134022] = { Full = true }, -- Burgy Blackheart's Handsome Hat
	[134023] = { Zone = true }, -- Bottled Tornado
	[134024] = { Zone = true }, -- Cursed Swabby Helmet
	[134026] = { Flair = true }, -- Honorable Pennant
	[134031] = { Flair = true }, -- Prestigious Pennant
	[134032] = { Flair = true }, -- Elite Pennant
	[134034] = { Flair = true }, -- Esteemed Pennant
	[134831] = { Flair = true }, -- Doomsayer's Robes
	[136849] = { Ports = true }, -- Nature's Beacon
	[136855] = { Props = true }, -- Hunter's Call
	[136934] = { Props = true }, -- Raging Elemental Stone
	[136935] = { Props = true }, -- Tadpole Cloudseeder
	[136937] = { Props = true, Summon = true, Critter = true }, -- Vol'jin's Serpent Totem
	[137294] = { Flair = true }, -- Dalaran Initiates' Pin
	[138202] = { Flair = true, Mount = true }, -- Sparklepony XL
	[138415] = { Props = true }, -- Slightly-Chewed Insult Book
	[138873] = { Fragile = true, Flair = true }, -- Mystical Frosh Hat
	[138878] = { Full = true, Flair = true }, -- Copy of Daglop's Contract
	[138900] = { Flair = true }, -- Gravil Goldbraid's Famous Sausage Hat
	[139337] = { Full = true, Flair = true, Props = true }, -- Disposable Winter Veil Suits
	[139773] = { Zone = true }, -- Emerald Winds
	[140160] = { Fight = true }, -- Stormforged Vrykul Horn
	[140192] = { Ports = true }, -- Dalaran Hearthstone
	[140231] = { Pets = true, Clone = true }, -- Narcissa's Mirror
	[140309] = { Flair = true, Props = true }, -- Prismatic Bauble
	[140325] = { Fragile = true, Flair = true }, -- Home Made Party Mask
	[140363] = { Props = true }, -- Pocket Fel Spreader
	[140632] = { Props = true }, -- Lava Fountain
	[140780] = { Fragile = true }, -- Fal'dorei Egg
	[140786] = { Flair = true }, -- Ley Spider Eggs
	[141296] = { Props = true }, -- Ancient Mana Basin
	[141297] = { Props = true, Placed = true }, -- Arcano-Shower
	[141298] = { Incap = true }, -- Displacer Meditation Stone
	[141299] = { Props = true }, -- Kaldorei Light Globe
	[141301] = { Props = true }, -- Unstable Powder Box
	[141306] = { Flair = true }, -- Wisp in a Bottle
	[141331] = { Full = true }, -- Vial of Green Goo
	[141605] = { Ports = true }, -- Flight Master's Whistle
	[141649] = { Incap = true }, -- Set of Matches
	[141862] = { Flair = true }, -- Mote of Light
	[141879] = { Incap = true }, -- Berglrgl Perrgl Girggrlf
	[142265] = { Props = true }, -- Big Red Raygun
	[142341] = { Rafts = true }, -- Love Boat
	[142452] = { Fight = true }, -- Lingering Wyrmtongue Essence
	[142494] = { Pets = true }, -- Purple Blossom
	[142495] = { Pets = true }, -- Fake Teeth
	[142496] = { Pets = true }, -- Dirty Spoon
	[142497] = { Pets = true }, -- Tiny Pack
	[142528] = { Lures = true }, -- Crate of Bobbers: Can of Worms
	[142529] = { Lures = true }, -- Crate of Bobbers: Cat Head
	[142530] = { Lures = true }, -- Crate of Bobbers: Tugboat
	[142531] = { Lures = true }, -- Crate of Bobbers: Squeaky Duck
	[142532] = { Lures = true }, -- Crate of Bobbers: Murloc Head
	[142536] = { Props = true }, -- Memory Cube
	[142542] = { Hearth = true }, -- Tome of Town Portal
	[143534] = { Props = true }, -- Wand of Simulated Life
	[143543] = { Incap = true, Noisy = true }, -- Twelve-String Guitar
	[143660] = { Props = true }, -- Mrgrglhjorn
	[143662] = { Lures = true }, -- Crate of Bobbers: Wooden Pepe
	[143727] = { Fragile = true }, -- Champion's Salute
	[143827] = { Fragile = true }, -- Red Dragon Head Costume
	[143828] = { Fragile = true }, -- Red Dragon Body Costume
	[143829] = { Fragile = true }, -- Red Dragon Tail Costume
	[144072] = { Props = true, Summon = true }, -- Adopted Puppy Crate
	[144339] = { Props = true, Placed = true, Dummy = true }, -- Sturdy Love Fool
	[147307] = { Full = true, Lures = true }, -- Crate of Bobbers: Carved Wooden Helm
	[147308] = { Lures = true }, -- Crate of Bobbers: Enchanted Bobber
	[147309] = { Lures = true }, -- Crate of Bobbers: Face of the Forest
	[147310] = { Lures = true }, -- Crate of Bobbers: Floating Totem
	[147311] = { Lures = true }, -- Crate of Bobbers: Replica Gondola
	[147312] = { Lures = true }, -- Crate of Bobbers: Demon Noggin
	[147537] = { Flair = true, Props = true, Summon = true, Hats = true, Noisy = true }, -- A Tiny Set of Warglaives
	[147708] = { Props = true, Incap = true, Remote = true }, -- Legion Invasion Simulator
	[147832] = { Pets = true }, -- Magical Saucer
	[147838] = { Props = true }, -- Akazamzarak's Spare Hat
	[147843] = { Fight = true }, -- Sira's Extra Cloak
	[147867] = { Props = true }, -- Pilfered Sweeper
	[150547] = { Flair = true }, -- Jolly Roger
	[150743] = { Maps = true }, -- Scouting Map: Surviving Kalimdor
	[150744] = { Maps = true }, -- Scouting Map: Walking Kalimdor with the Earthmother
	[150745] = { Maps = true }, -- Scouting Map: The Eastern Kingdoms Campaign
	[150746] = { Maps = true }, -- Scouting Map: Modern Provisioning of the Eastern Kingdoms
	[151016] = { Ports = true }, -- Fractured Necrolyte Skull
	[151184] = { Props = true }, -- Verdant Throwing Sphere
	[151265] = { Fragile = true }, -- Blight Boar Microphone
	[151270] = { Fragile = true }, -- Horse Tail Costume
	[151271] = { Fragile = true }, -- Horse Head Costume
	[151343] = { Props = true }, -- Hearthstation
	[151344] = { Props = true }, -- Hearthstation
	[151348] = { Flair = true, Props = true }, -- Toy Weapon Set
	[151349] = { Flair = true, Props = true }, -- Toy Weapon Set
	[151652] = { Eng = true }, -- Wormhole Generator: Argus
	[152556] = { Props = true }, -- Trawler Totem
	[152574] = { Friends = true }, -- Corbyn's Beacon
	[152982] = { Full = true }, -- Vixx's Chest of Tricks
	[153004] = { Ports = true }, -- Unstable Portal Emitter
	[153039] = { Props = true, Fires = true }, -- Crystalline Campfire
	[153124] = { Props = true, Summon = true, Critter = true }, -- Spire of Spite
	[153126] = { Props = true, Incap = true, Remote = true }, -- Micro-Artillery Controller
	[153179] = { Flair = true }, -- Blue Conservatory Scroll
	[153180] = { Flair = true }, -- Yellow Conservatory Scroll
	[153181] = { Flair = true }, -- Red Conservatory Scroll
	[153182] = { Friends = true }, -- Holy Lightsphere
	[153183] = { Props = true }, -- Barrier Generator
	[153193] = { Zone = true }, -- Baarut the Brisk
	[153253] = { Props = true, Incap = true, Remote = true }, -- S.F.E. Interceptor
	[153293] = { Zone = true }, -- Sightless Eye
	[156649] = { Props = true }, -- Zandalari Effigy Amulet
	[156833] = { Mail = true }, -- Katy's Stampwhistle
	[156871] = { Flair = true }, -- Spitzy
	[158149] = { Flair = true }, -- Overtuned Corgi Goggles
	[159749] = { Flair = true, Props = true }, -- Haw'li's Hot & Spicy Chili
	[159753] = { Props = true, Summon = true, Noisy = true, Critter = true }, -- Desert Flute
	[160509] = { Flair = true, Props = true }, -- Echoes of Rezan
	[160740] = { Props = true }, -- Croak Crock
	[160751] = { Props = true, Summon = true, Placed = true, Noisy = true }, -- Dance of the Dead
	[161342] = { Props = true }, -- Gem of Acquiescence
	[162539] = { Fragile = true, Props = true }, -- Hot Buttered Popcorn
	[162642] = { Flair = true }, -- Toy Armor Set
	[162643] = { Flair = true }, -- Toy Armor Set
	[162973] = { Hearth = true }, -- Greatfather Winter's Hearthstone
	[163045] = { Hearth = true }, -- Headless Horseman's Hearthstone
	[163201] = { Zone = true, Placed = true, Dummy = true }, -- Gnoll Targeting Barrel
	[163210] = { Props = true }, -- Party Totem
	[163211] = { Props = true, Fires = true, Placed = true }, -- Akunda's Firesticks
	[163463] = { Props = true, Noisy = true }, -- Dead Ringer
	[163603] = { Zone = true }, -- Lucille's Handkerchief
	[163697] = { Pets = true }, -- Laser Pointer
	[163704] = { Pets = true }, -- Tiny Mechanical Mouse
	[163705] = { Pets = true }, -- Imaginary Gun
	[163713] = { Flair = true, Props = true, Hats = true }, -- Brazier Cap
	[163735] = { Props = true }, -- Foul Belly
	[163736] = { Full = true, Flair = true }, -- Spectral Visage
	[163738] = { Flair = true, Hats = true }, -- Syndicate Mask
	[163740] = { Corpse = true }, -- Drust Ritual Knife
	[163741] = { Friends = true }, -- Magic Fun Rock
	[163742] = { Flair = true }, -- Heartsbane Grimoire
	[163744] = { Props = true }, -- Coldrage's Cooler
	[163745] = { Props = true, Noisy = true }, -- Witherbark Gong
	[163750] = { Full = true }, -- Kovork Kostume
	[163775] = { Flair = true }, -- Molok Morion
	[163795] = { Fragile = true }, -- Oomgut Ritual Drum
	[163828] = { Props = true, Incap = true, Remote = true }, -- Toy Siege Tower
	[163829] = { Props = true, Incap = true, Remote = true }, -- Toy War Machine
	[163924] = { Flair = true }, -- Whiskerwax Candle
	[164310] = { Flair = true }, -- Glorious Pennant
	[164373] = { Fragile = true }, -- Enchanted Soup Stone
	[164374] = { Fragile = true }, -- Magic Monkey Banana
	[164375] = { Fragile = true }, -- Bad Mojo Banana
	[164983] = { Zone = true }, -- Rhan'ka's Escape Plan
	[165669] = { Hearth = true }, -- Lunar Elder's Hearthstone
	[165670] = { Hearth = true }, -- Peddlefeet's Lovely Hearthstone
	[165671] = { Fragile = true }, -- Blue Dragon Head Costume
	[165672] = { Fragile = true }, -- Blue Dragon Body Costume
	[165673] = { Fragile = true }, -- Blue Dragon Tail Costume
	[165674] = { Fragile = true, Flair = true }, -- Green Dragon Head Costume
	[165675] = { Fragile = true, Flair = true }, -- Green Dragon Body Costume
	[165676] = { Fragile = true, Flair = true }, -- Green Dragon Tail Costume
	[165791] = { Flair = true }, -- Worn Cloak
	[165802] = { Hearth = true }, -- Noble Gardener's Hearthstone
	[166247] = { Props = true, Summon = true }, -- Citizens Brigade Whistle
	[166308] = { Full = true }, -- For da Blood God!
	[166461] = { Rafts = true }, -- Gnarlwood Waveboard
	[166544] = { Fragile = true }, -- Dark Ranger's Spare Cowl
	[166662] = { Pets = true }, -- Cranky Crab
	[166663] = { Flair = true, Props = true }, -- Hand Anchor
	[166678] = { Props = true }, -- Brynja's Beacon
	[166701] = { Corpse = true }, -- Warbeast Kraal Dinner Bell
	[166702] = { Props = true, Placed = true, Noisy = true }, -- Proudmoore Music Box
	[166703] = { Props = true, Placed = true, Snacks = true }, -- Goldtusk Inn Breakfast Buffet
	[166704] = { Props = true }, -- Bowl of Glowing Pufferfish
	[166743] = { Props = true, Incap = true, Remote = true }, -- Blight Bomber
	[166744] = { Props = true, Incap = true, Remote = true }, -- Glaive Tosser
	[166746] = { Hearth = true }, -- Fire Eater's Hearthstone
	[166747] = { Hearth = true }, -- Brewfest Reveler's Hearthstone
	[166779] = { Full = true, Props = true }, -- Transmorpher Beacon
	[166784] = { Corpse = true }, -- Narassin's Soul Gem
	[166785] = { Flair = true }, -- Detoxified Blight Grenade
	[166787] = { Incap = true }, -- Twiddle Twirler: Sentinel's Glaive
	[166788] = { Incap = true }, -- Twiddle Twirler: Shredder Blade
	[166790] = { Fragile = true }, -- Highborne Memento
	[166808] = { Props = true, Placed = true, Snacks = true }, -- Bewitching Tea Set
	[166877] = { Props = true, Firework = true }, -- Azerite Firework Launcher
	[166879] = { Props = true, Banner = true }, -- Rallying War Banner
	[166880] = { Props = true, Noisy = true }, -- Meerah's Jukebox
	[167698] = { Flair = true }, -- Secret Fish Goggles
	[167931] = { Flair = true }, -- Mechagonian Sawblades
	[168012] = { Props = true, Friends = true }, -- Apexis Focusing Shard
	[168014] = { Flair = true, Banner = true }, -- Banner of the Burning Blade
	[168016] = { Props = true }, -- Hyper-Compressed Ocean
	[168123] = { Flair = true, Hats = true }, -- Twitching Eyeball
	[168667] = { Eng = true }, -- Blingtron 7000
	[168807] = { Ports = true, Eng = true }, -- Wormhole Generator: Kul Tiras
	[168808] = { Ports = true, Eng = true }, -- Wormhole Generator: Zandalar
	[168824] = { Props = true, Noisy = true }, -- Ocean Simulator
	[168907] = { Hearth = true }, -- Holographic Digitalization Hearthstone
	[169108] = { Props = true, Banner = true }, -- Rustbolt Banner
	[169275] = { Banner = true }, -- Alliance War Banner
	[169276] = { Banner = true }, -- Horde War Banner
	[169277] = { Banner = true }, -- Horde War Standard
	[169278] = { Banner = true }, -- Alliance War Standard
	[169298] = { Ports = true }, -- Frostwolf Insignia
	[169303] = { Full = true, Flair = true }, -- Hell-Bent Bracers
	[169347] = { Props = true }, -- Judgment of Mechagon
	[169768] = { Fragile = true, Props = true }, -- Heart of a Champion
	[169796] = { Props = true }, -- Azeroth Mini Collection: Mechagon
	[169865] = { Props = true, Placed = true, Brew = true }, -- Brewfest Chowdown Trophy
	[170154] = { Full = true }, -- Book of the Unshackled
	[170187] = { Props = true }, -- Shadescale
	[170196] = { Props = true, Incap = true }, -- Shirakess Warning Sign
	[170197] = { Props = true }, -- Swarthy Warning Sign
	[170198] = { Flair = true }, -- Eternal Palace Dining Set
	[170199] = { Flair = true, Props = true }, -- Zanj'ir Weapon Rack
	[170203] = { Props = true }, -- Flopping Fish
	[170204] = { Flair = true }, -- Symbol of Gral
	[170380] = { Props = true }, -- Jar of Sunwarmed Sand
	[170469] = { Props = true }, -- Memento of the Deeps
	[170476] = { Props = true }, -- Underlight Sealamp
	[172179] = { Hearth = true }, -- Eternal Traveler's Hearthstone
	[172219] = { Mount = true }, -- Wild Holly
	[172222] = { Props = true, Incap = true, Remote = true }, -- Crashin' Thrashin' Juggernaught
	[172223] = { Incap = true, Remote = true }, -- Crashin' Thrashin' Battleship
	[172924] = { Ports = true, Eng = true }, -- Wormhole Generator: Shadowlands
	[173727] = { Zone = true }, -- Nomi's Vintage
	[173984] = { Full = true, Flair = true }, -- Scroll of Aeons
	[174830] = { Flair = true }, -- Shadowy Disguise
	[174871] = { Pets = true }, -- Mayhem Mind Melder
	[174873] = { Fight = true }, -- Trans-mogu-rifier
	[174874] = { Flair = true }, -- Budget K'thir Disguise
	[174920] = { Props = true }, -- Coifcurl's Close Shave Kit
	[174921] = { Friends = true }, -- Void-Touched Skull
	[174924] = { Props = true, Placed = true, Critter = true }, -- Void-Touched Souvenir Totem
	[174926] = { Flair = true, Hats = true }, -- Overly Sensitive Void Spectacles
	[174928] = { Props = true }, -- Rotten Apple
	[174995] = { Pets = true }, -- Void Tendril Pet Leash
	[175063] = { Friends = true }, -- Aqir Egg Cluster
	[177951] = { Flair = true, Props = true }, -- Glimmerflies on Strings
	[178530] = { Friends = true }, -- Wreath-A-Rang
	[179393] = { Full = true, Flair = true }, -- Mirror of Envious Dreams
	[180290] = { Ports = true, Hearth = true }, -- Night Fae Hearthstone
	[180873] = { Flair = true }, -- Smolderheart
	[180947] = { Flair = true }, -- Tithe Collector's Vessel
	[180993] = { Lures = true }, -- Bat Visage Bobber
	[181794] = { Fragile = true, Props = true }, -- Orophea's Lyre
	[181825] = { Zone = true }, -- Phial of Ravenous Slime
	[182694] = { Props = true, Fall = true }, -- Stylish Black Parasol
	[182695] = { Props = true, Fall = true }, -- Weathered Purple Parasol
	[182696] = { Props = true, Fall = true }, -- The Countess's Parasol
	[182729] = { Zone = true, Fall = true }, -- Hearty Dragon Plume
	[182732] = { Full = true, Flair = true }, -- The Necronom-i-nom
	[182773] = { Hearth = true }, -- Necrolord Hearthstone
	[182780] = { Props = true, Fires = true }, -- Muckpool Cookpot
	[182890] = { Fragile = true, Props = true }, -- Rapid Recitation Quill
	[183716] = { Hearth = true }, -- Venthyr Sinstone
	[183847] = { Full = true }, -- Acolyte's Guise
	[183856] = { Fragile = true }, -- Mystical Orb of Meditation
	[183876] = { Props = true }, -- Quill of Correspondence
	[183900] = { Props = true }, -- Sinvyr Tea Set
	[183901] = { Props = true, Summon = true, Placed = true }, -- Bonestorm Top
	[183903] = { Fight = true }, -- Smelly Jelly
	[183986] = { Flair = true, Props = true }, -- Bondable Sinstone
	[183988] = { Flair = true, Props = true }, -- Bondable Val'kyr Diadem
	[183989] = { Incap = true }, -- Dredger Barrow Racer
	[184075] = { Props = true }, -- Stonewrought Sentry
	[184218] = { Props = true }, -- Vulgarity Arbiter
	[184223] = { Full = true }, -- Helm of the Dominated
	[184292] = { Friends = true }, -- Ancient Elethium Coin
	[184312] = { Zone = true }, -- Borr-Geth's Fiery Brimstone
	[184318] = { Props = true }, -- Battlecry of Krexus
	[184353] = { Hearth = true }, -- Kyrian Hearthstone
	[184396] = { Props = true, Critter = true }, -- Malfunctioning Goliath Gauntlet
	[184404] = { Props = true, Fires = true }, -- Ever-Abundant Hearth
	[184410] = { Props = true }, -- Aspirant's Stretcher
	[184413] = { Props = true }, -- Mnemonic Attunement Pane
	[184415] = { Props = true }, -- Soothing Vesper
	[184418] = { Props = true }, -- Acrobatic Steward
	[184449] = { Pets = true }, -- Jiggles's Favorite Toy
	[184476] = { Props = true }, -- Regenerating Slime Vial
	[184487] = { Props = true, Summon = true, Placed = true }, -- Gormling in a Bag
	[184489] = { Incap = true, Noisy = true }, -- Fae Harp
	[184490] = { Flair = true, Props = true, Noisy = true }, -- Fae Pipes
	[184495] = { Props = true, Incap = true }, -- Infested Arachnid Casing
	[184508] = { Pets = true }, -- Mawsworn Pet Leash
	[186501] = { Props = true }, -- Doomwalker Trophy Stand
	[186686] = { Props = true }, -- Pallid Oracle Bones
	[186702] = { Props = true, Noisy = true }, -- Pallid Bone Flute
	[186973] = { Pets = true }, -- Anima-ted Leash
	[186974] = { Props = true }, -- Experimental Anima Cell
	[186985] = { Pets = true }, -- Elusive Pet Treat
	[187051] = { Pets = true }, -- Forgotten Feather
	[187075] = { Props = true, Summon = true }, -- Box of Rattling Chains
	[187113] = { Fragile = true, Incap = true }, -- Personal Ball and Chain
	[187139] = { Fragile = true }, -- Bottled Shade Heart
	[187140] = { Props = true, Clone = true }, -- Ring of Duplicity
	[187154] = { Props = true }, -- Ancient Korthian Runes
	[187155] = { Fragile = true }, -- Guise of the Changeling
	[187159] = { Props = true }, -- Shadow Slicing Shortsword
	[187174] = { Corpse = true }, -- Shaded Judgment Stone
	[187176] = { Props = true }, -- Vesper of Harmony
	[187184] = { Props = true }, -- Vesper of Clarity
	[187185] = { Props = true }, -- Vesper of Faith
	[187339] = { Zone = true }, -- Silver Shardhide Whistle
	[187344] = { Props = true }, -- Offering Kit Maker
	[187416] = { Incap = true }, -- Jailer's Cage
	[187417] = { Incap = true }, -- Adamant Vaults Cell
	[187420] = { Props = true }, -- Maw-Ocular Viewfinder
	[187422] = { Props = true, Incap = true, Remote = true }, -- Rockin' Rollin' Racer Customizer 19.9.3
	[187512] = { Critter = true }, -- Tome of Small Sins
	[187591] = { Fragile = true, Props = true }, -- Nightborne Guard's Vigilance
	[187689] = { Incap = true }, -- Dance Dance Darkmoon
	[187705] = { Props = true }, -- Choofa's Call
	[187793] = { Incap = true }, -- Personal Containment Trap
	[187840] = { Flair = true }, -- Sparkle Wings
	[187860] = { Incap = true }, -- Mortis Mover
	[187869] = { Maps = true }, -- Scouting Map: Into the Shadowlands
	[187875] = { Maps = true }, -- Scouting Map: United Fronts of the Broken Isles
	[187895] = { Maps = true }, -- Scouting Map: The Dangers of Draenor
	[187896] = { Maps = true }, -- Scouting Map: A Stormstout's Guide to Pandaria
	[187897] = { Maps = true }, -- Scouting Map: Cataclysm's Consequences
	[187898] = { Maps = true }, -- Scouting Map: True Cost of the Northrend Campaign
	[187899] = { Maps = true }, -- Scouting Map: The Many Curiosities of Outland
	[187900] = { Maps = true }, -- Scouting Map: The Wonders of Kul Tiras and Zandalar
	[188680] = { Noisy = true }, -- Winter Veil Chorus Book
	[188694] = { Props = true }, -- Spring Florist's Pouch
	[188695] = { Fragile = true }, -- Summer Cranial Skillet
	[188699] = { Fragile = true, Incap = true }, -- Insulated Dancing Insoles
	[188701] = { Flair = true, Props = true }, -- Fire Festival Batons
	[188952] = { Hearth = true }, -- Dominated Hearthstone
	[190177] = { Fragile = true, Incap = true }, -- Sphere of Enlightened Cogitation
	[190196] = { Hearth = true }, -- Enlightened Hearthstone
	[190237] = { Hearth = true }, -- Broker Translocation Matrix
	[190238] = { Props = true }, -- Xy'rath's Booby-Trapped Cache
	[190333] = { Props = true }, -- Jiro Circle of Song
	[190457] = { Fight = true }, -- Protopological Cube
	[190734] = { Props = true }, -- Makaris's Satchel of Mines
	[190754] = { Props = true }, -- Firim's Specimen Container
	[190853] = { Props = true }, -- Bushel of Mysterious Fruit
	[190926] = { Flair = true }, -- Infested Automa Core
	[191891] = { Fragile = true }, -- Professor Chirpsnide's Im-PECK-able Harpy Disguise
	[191925] = { Props = true }, -- Falling Star Flinger
	[191937] = { Flair = true, Props = true }, -- Falling Star Catcher
	[192443] = { Eng = true }, -- Element-Infused Rocket Helmet
	[192495] = { Fragile = true, Props = true }, -- Malfunctioning Stealthman 54
	[193032] = { Props = true }, -- Jeweled Offering
	[193033] = { Incap = true }, -- Convergent Prism
	[193476] = { Props = true }, -- Gnoll Tent
	[193478] = { Props = true, Seat = true }, -- Tuskarr Beanbag
	[193588] = { Hearth = true }, -- Timewalker's Hearthstone
	[194052] = { Corpse = true }, -- Forlorn Funeral Pall
	[194056] = { Fragile = true, Incap = true }, -- Duck-Stuffed Duck Lovie
	[194057] = { Props = true, Seat = true }, -- Cushion of Time Travel
	[194058] = { Props = true, Seat = true }, -- Cold Cushion
	[194059] = { Props = true }, -- Market Tent
	[194060] = { Props = true }, -- Dragonscale Expedition's Expedition Tent
	[194885] = { Mail = true }, -- Ohuna Perch
	[197719] = { Props = true }, -- Artisan's Sign
	[197961] = { Flair = true, Incap = true, Fall = true }, -- Whelps on Strings
	[197986] = { Flair = true }, -- Murglasses
	[198039] = { Props = true, Summon = true, Critter = true, Snacks = true }, -- Rock of Appreciation
	[198090] = { Incap = true }, -- Jar of Excess Slime
	[198156] = { Ports = true, Eng = true }, -- Wyrmhole Generator: Dragon Isles
	[198173] = { Full = true, Props = true }, -- Atomic Recalibrator
	[198206] = { Props = true }, -- Environmental Emulator
	[198227] = { Flair = true }, -- Giggle Goggles
	[198264] = { Props = true }, -- Centralized Precipitation Emitter
	[198402] = { Props = true, Fires = true }, -- Maruuk Cooking Pot
	[198409] = { Incap = true }, -- Personal Shell
	[198428] = { Rafts = true }, -- Tuskarr Dinghy
	[198474] = { Incap = true }, -- Artist's Easel
	[198537] = { Props = true, Pets = true, Summon = true }, -- Taivan's Trumpet
	[198646] = { Props = true }, -- Ornate Dragon Statue
	[198720] = { Props = true, Placed = true, Seat = true }, -- Soft Purple Pillow
	[198721] = { Props = true, Placed = true, Seat = true }, -- Skinny Reliquary Pillow
	[198722] = { Props = true, Placed = true, Seat = true }, -- Small Triangular Pillow
	[198728] = { Props = true, Banner = true }, -- Explorers' League Banner
	[198729] = { Props = true, Banner = true }, -- Reliquary Banner
	[198827] = { Incap = true }, -- Magical Snow Sled
	[198857] = { Props = true, Hats = true }, -- Lucky Duck
	[199337] = { Props = true, Critter = true }, -- Bag of Furious Winds
	[199554] = { Props = true, Seat = true }, -- S.E.A.T.
	[199649] = { Props = true, Placed = true, Snacks = true }, -- Dragon Tea Set
	[199650] = { Props = true, Placed = true, Snacks = true }, -- Whale Bone Tea Set
	[199767] = { Props = true, Banner = true }, -- Red Dragon Banner
	[199768] = { Full = true, Props = true, Banner = true }, -- Black Dragon Banner
	[199769] = { Props = true, Banner = true }, -- Blue Dragon Banner
	[199770] = { Props = true, Banner = true }, -- Bronze Dragon Banner
	[199771] = { Props = true, Banner = true }, -- Green Dragon Banner
	[199830] = { Props = true, Placed = true, Dummy = true }, -- Tuskarr Training Dummy
	[199892] = { Props = true, Fires = true }, -- Tuskarr Traveling Soup Pot
	[199894] = { Props = true }, -- Fisherman's Folly
	[199896] = { Props = true, Placed = true, Dummy = true }, -- Rubbery Fish Head
	[199897] = { Props = true, Seat = true }, -- Blue-Covered Beanbag
	[199899] = { Props = true }, -- Iskaara Tug Sled
	[199900] = { Props = true }, -- Secondhand Survey Tools
	[199902] = { Flair = true }, -- Wayfinder's Compass
	[200116] = { Zone = true }, -- Everlasting Horn of Lavaswimming
	[200148] = { Props = true, Summon = true, Clone = true }, -- A Collection of Me
	[200160] = { Props = true }, -- Notfar's Favorite Food
	[200178] = { Fragile = true }, -- Infected Ichor
	[200198] = { Incap = true }, -- Primalist Prison
	[200249] = { Incap = true }, -- Mage's Chewed Wand
	[200469] = { Corpse = true }, -- Khadgar's Disenchanting Rod
	[200550] = { Props = true, Seat = true }, -- Very Comfortable Pelt
	[200551] = { Props = true, Seat = true }, -- Comfortable Pile of Pelts
	[200597] = { Friends = true }, -- Lover's Bouquet
	[200628] = { Props = true }, -- Somewhat-Stabilized Arcana
	[200630] = { Hearth = true }, -- Ohn'ir Windsage's Hearthstone
	[200631] = { Props = true, Summon = true }, -- Happy Tuskarr Palooza
	[200636] = { Fight = true }, -- Primal Invocation Quintessence
	[200640] = { Props = true }, -- Obsidian Egg Clutch
	[200707] = { Flair = true, Props = true }, -- Armoire of Endless Cloaks
	[200857] = { Fight = true }, -- Talisman of Sargha
	[200869] = { Props = true, Brew = true }, -- Ohn Lite Branded Horn
	[200878] = { Props = true, Incap = true, Remote = true }, -- Wheeled Floaty Boaty Controller
	[200926] = { Incap = true, Noisy = true }, -- Compendium of Love
	[200960] = { Fragile = true }, -- Seed of Renewed Souls
	[200999] = { Props = true }, -- The Super Shellkhan Gang
	[201435] = { Props = true, Incap = true }, -- Shuffling Sands
	[201927] = { Props = true }, -- Gleaming Arcanocrystal
	[201931] = { Props = true }, -- Warcraft Rumble Toy: Maiev
	[201933] = { Props = true, Placed = true, Dummy = true }, -- Black Dragon's Challenge Dummy
	[202019] = { Props = true }, -- Golden Dragon Goblet
	[202020] = { Props = true }, -- Chasing Storm
	[202021] = { Corpse = true }, -- Breaker's Flag of Victory
	[202022] = { Props = true }, -- Yennu's Kite
	[202042] = { Flair = true, Props = true, Hats = true }, -- Aquatic Shades
	[202207] = { Lures = true }, -- Reusable Oversized Bobber
	[202253] = { Fight = true }, -- Primal Stave of Claw and Fur
	[202261] = { Props = true }, -- Warcraft Rumble Toy: Sneed
	[202283] = { Flair = true, Hats = true }, -- Reading Glasses
	[202309] = { Props = true }, -- Defective Doomsday Device
	[202360] = { Lures = true }, -- Dented Can
	[202711] = { Fragile = true, Flair = true }, -- Lost Compass
	[202851] = { Props = true }, -- Warcraft Rumble Toy: Night Elf Huntress
	[202856] = { Props = true }, -- Warcraft Rumble Toy: Stonehoof Tauren
	[202859] = { Props = true }, -- Warcraft Rumble Toy: Undead Ghoul
	[202862] = { Props = true }, -- Warcraft Rumble Toy: Murloc
	[202865] = { Props = true }, -- Warcraft Rumble Toy: Whelp Egg
	[203725] = { Props = true }, -- Display of Strength
	[203734] = { Incap = true }, -- Snow Blanket
	[203757] = { Props = true, Fires = true }, -- Brazier of Madness
	[203852] = { Fragile = true }, -- Spore-Bound Essence
	[204170] = { Banner = true }, -- Clan Banner
	[204220] = { Fragile = true, Props = true }, -- Hraxian's Unbreakable Will
	[204256] = { Props = true }, -- Holoviewer: The Scarlet Queen
	[204257] = { Props = true }, -- Holoviewer: The Lady of Dreams
	[204262] = { Props = true }, -- Holoviewer: The Timeless One
	[204389] = { Props = true }, -- Stone Breaker
	[204405] = { Props = true }, -- Stuffed Bear
	[204675] = { Mount = true }, -- A Drake's Big Basket of Eggs
	[204686] = { Incap = true }, -- Titan Containment Device
	[204687] = { Props = true, Noisy = true }, -- Obsidian Battle Horn
	[204818] = { Friends = true }, -- Mallard Mortar
	[205255] = { Ports = true }, -- Niffen Diggin' Mitts
	[205418] = { Fragile = true, Flair = true }, -- Blazing Shadowflame Cinder
	[205419] = { Props = true, Noisy = true }, -- Dinn's Drum
	[205463] = { Props = true }, -- Molten Lava Ball
	[205688] = { Flair = true, Props = true }, -- Glutinous Glitterscale Glob
	[205796] = { Props = true, Incap = true }, -- Molten Lava Pack
	[205904] = { Fight = true }, -- Vibrant Clacking Claw
	[205908] = { Props = true }, -- Inherited Wisdom of Senegos
	[205963] = { Props = true }, -- Sniffin' Salts
	[206008] = { Props = true, Banner = true }, -- Nightmare Banner
	[206038] = { Props = true }, -- Flamin' Ring of Flashiness
	[206043] = { Props = true, Critter = true }, -- Fyrakk's Frenzy
	[206195] = { Hearth = true }, -- Path of the Naaru
	[206268] = { Props = true }, -- Ethereal Transmogrifier
	[206347] = { Fragile = true }, -- Mannequin Charm
	[206565] = { Fragile = true, Props = true }, -- Plagued Grain
	[206696] = { Flair = true, Hats = true }, -- Tricked-Out Thinking Cap
	[206993] = { Full = true, Flair = true }, -- Investi-gator's Pocketwatch
	[207092] = { Props = true, Placed = true, Firework = true, Snacks = true }, -- Portable Party Platter
	[207730] = { Flair = true }, -- Idol of Ohn'ahra
	[208058] = { Props = true }, -- Minute Glass
	[208092] = { Props = true }, -- Torch of Pyrreth
	[208096] = { Props = true }, -- Familiar Journal
	[208186] = { Props = true }, -- Boffins
	[208415] = { Incap = true }, -- Stasis Sand
	[208421] = { Incap = true }, -- Compendium of the New Moon
	[208433] = { Zone = true }, -- Bronze Racer's Pennant
	[208658] = { Full = true }, -- Mirror of Humility
	[208704] = { Hearth = true }, -- Deepdweller's Earthen Hearthstone
	[208798] = { Zone = true }, -- Recorded Memories of Tyr's Guard
	[208825] = { Props = true }, -- Junior Timekeeper's Racing Belt
	[208883] = { Incap = true }, -- Sandbox Storm Gryphon
	[209035] = { Hearth = true }, -- Hearthstone of the Flame
	[209859] = { Props = true }, -- Festive Trans-Dimensional Bird Whistle
	[209944] = { Props = true }, -- Friendsurge Defenders
	[210411] = { Props = true }, -- Fast Growing Seed
	[210455] = { Hearth = true }, -- Draenic Hologem
	[210467] = { Full = true, Props = true }, -- Magical Murkmorpher
	[210656] = { Flair = true }, -- Winter Veil Socks
	[210725] = { Props = true }, -- Owl Post
	[210864] = { Props = true }, -- Improvised Leafbed
	[210975] = { Props = true }, -- Date Simulation Modulator
	[211864] = { Rafts = true }, -- Exquisite Love Boat
	[211931] = { Props = true }, -- Abyss Caller Horn
	[211946] = { Props = true }, -- Hearthstone Game Table
	[212337] = { Hearth = true }, -- Stone of the Hearth
	[212500] = { Props = true, Fall = true }, -- Delicate Silk Parasol
	[212518] = { Flair = true, Mount = true }, -- Vial of Endless Draconic Scales
	[212523] = { Props = true, Fall = true }, -- Delicate Jade Parasol
	[212524] = { Props = true, Fall = true }, -- Delicate Crimson Parasol
	[212525] = { Props = true, Fall = true }, -- Delicate Ebony Parasol
	[215145] = { Corpse = true }, -- Remembrance Stone
	[215147] = { Critter = true }, -- Beautification Iris
	[216881] = { Fragile = true }, -- Duck Disguiser
	[217723] = { Flair = true }, -- Fury of Xuen
	[217724] = { Flair = true }, -- Kindness of Chi-Ji
	[217725] = { Flair = true }, -- Essence of Yu'lon
	[217726] = { Flair = true }, -- Fortitude of Niuzao
	[218112] = { Props = true, Seat = true }, -- Colorful Beach Chair
	[218308] = { Props = true }, -- Winter Veil Cracker
	[218310] = { Props = true }, -- Box of Puntables
	[219387] = { Props = true, Placed = true, Firework = true, Dummy = true }, -- Barrel of Fireworks
	[219403] = { Props = true, Fires = true }, -- Stonebound Lantern
	[220692] = { Props = true, Incap = true }, -- X-treme Water Blaster Display
	[220777] = { Flair = true, Props = true }, -- Cherry Blossom Trail
	[221962] = { Fragile = true, Incap = true }, -- Defective Escape Pod
	[221964] = { Fragile = true, Props = true }, -- Filmless Camera
	[221966] = { Ports = true, Eng = true }, -- Wormhole Generator: Khaz Algar
	[223146] = { Props = true }, -- Satchel of Stormborn Seeds
	[223312] = { Friends = true }, -- Trusty Hat
	[224192] = { Fragile = true, Incap = true }, -- Practice Ravager
	[224251] = { Props = true, Summon = true, Clone = true }, -- Memory Chord
	[224552] = { Props = true }, -- Cave Spelunker's Torch
	[224554] = { Fragile = true, Flair = true }, -- Silver Linin' Scepter
	[224643] = { Pets = true, Fires = true }, -- Pet-Sized Candle
	[224783] = { Full = true, Flair = true, Props = true }, -- Sovereign's Finery Chest
	[225347] = { Props = true }, -- Web-Vandal's Spinning Wheel
	[225547] = { Flair = true }, -- Toxic Victory
	[225556] = { Props = true, Placed = true, Dummy = true }, -- Ancient Construct
	[225641] = { Fight = true }, -- Illusive Kobyss Lure
	[225659] = { Fragile = true, Incap = true }, -- Arathi Book Collection
	[225910] = { Fight = true }, -- Pileus Delight
	[225969] = { Corpse = true }, -- Forged Flag of Victory
	[226191] = { Pets = true }, -- Web Pet Leash
	[226373] = { Full = true }, -- Everlasting Noggenfogger Elixir
	[228413] = { Flair = true, Props = true }, -- Lampyridae Lure
	[228698] = { Props = true, Incap = true }, -- Candleflexer's Dumbbell
	[228705] = { Fight = true }, -- Arachnoserum
	[228706] = { Incap = true }, -- Rockslidomancer's Stone
	[228707] = { Props = true, Incap = true }, -- Trial of Burning Light
	[228789] = { Flair = true, Rings = true }, -- Coldflame Ring
	[228914] = { Flair = true }, -- Arachnophile Spectacles
	[228940] = { Hearth = true }, -- Notorious Thread's Hearthstone
	[228966] = { Flair = true, Hats = true }, -- Starry-Eyed Goggles
	[229828] = { Props = true }, -- 20th Anniversary Balloon Chest
	[230727] = { Props = true }, -- Explosive Victory
	[230850] = { Ports = true }, -- Delve-O-Bot 7001
	[230924] = { Props = true }, -- Spotlight Materializer 1000
	[231064] = { Zone = true }, -- Throwaway Gangster Disguise
	[233202] = { Fight = true }, -- G.O.L.E.M, Jr.
	[233486] = { Props = true }, -- Hallowfall Supply Cache
	[234473] = { Incap = true, Seat = true }, -- Soweezi's Comfy Lawn Chair
	[234950] = { Full = true, Props = true }, -- Atomic Regoblinator
	[234951] = { Flair = true, Props = true, Placed = true, Snacks = true }, -- Uncracked Cold Ones
	[235015] = { Props = true }, -- Awakened Supply Crate
	[235016] = { Hearth = true }, -- Redeployment Module
	[235017] = { Fight = true }, -- Glittering Vault Shard
	[235041] = { Flair = true, Rings = true }, -- Cyrce's Circlet
	[235050] = { Props = true, Incap = true }, -- Desk-in-a-Box
	[235220] = { Fragile = true, Flair = true, Hats = true, Firework = true }, -- Fireworks Hat
	[235669] = { Props = true, Banner = true }, -- Steamwheedle Cartel Banner
	[235670] = { Props = true, Banner = true }, -- Bilgewater Cartel Banner
	[235671] = { Props = true, Banner = true }, -- Blackwater Cartel Banner
	[235672] = { Props = true, Banner = true }, -- Venture Co. Banner
	[235799] = { Friends = true }, -- Throwin' Sawblade
	[235801] = { Rafts = true }, -- Personal Fishing Barge
	[235807] = { Props = true }, -- Storefront-in-a-Box
	[236687] = { Hearth = true }, -- Explosive Hearthstone
	[236749] = { Flair = true, Props = true }, -- Take-Home Torq
	[236751] = { Flair = true, Props = true }, -- Take-Home Flarendo
	[236769] = { Props = true }, -- Gallagio Pipeline Rerouter
	[237345] = { Lures = true }, -- Limited Edition Rocket Bobber
	[237346] = { Lures = true }, -- Artisan Beverage Goblet Bobber
	[237347] = { Lures = true }, -- Organically-Sourced Wellington Bobber
	[237382] = { Flair = true, Props = true }, -- Undermine Supply Crate
	[238850] = { Props = true }, -- Arathi Entertainer's Flame
	[238852] = { Props = true, Banner = true }, -- Flame's Radiance Banner
	[239007] = { Props = true, Banner = true }, -- Dastardly Banner
	[239018] = { Props = true }, -- Winner's Podium
	[239693] = { Mail = true }, -- Radiant Lynx Whistle
	[242323] = { Flair = true }, -- Chowdar's Favorite Ribbon
	[242520] = { Props = true }, -- Festival Hot Air Balloon
	[243056] = { Ports = true }, -- Delver's Mana-Bound Ethergate
	[243146] = { Fragile = true, Flair = true }, -- Ren'dorei Struggle
	[243304] = { Incap = true }, -- Jubilant Snowman Costume
	[244470] = { Fragile = true, Flair = true }, -- Etheric Victory
	[244792] = { Full = true, Props = true }, -- Etheric Brannmorpher
	[244888] = { Props = true }, -- Echo of Xal'atath, Blade of the Black Empire
	[245567] = { Fragile = true }, -- K'aresh Memory Crystal
	[245580] = { Props = true, Incap = true }, -- Rolling Snowball
	[245631] = { Full = true }, -- Royal Visage
	[245942] = { Props = true }, -- Sea-Blessed Shrine
	[245946] = { Props = true }, -- Brewer's Balloon
	[245970] = { Hearth = true }, -- P.O.S.T. Master's Express Hearthstone
	[246227] = { Props = true }, -- Lightning-Blessed Spire
	[246565] = { Hearth = true }, -- Cosmic Hearthstone
	[246903] = { Full = true, Flair = true }, -- Guise of the Phase Diver
	[246905] = { Flair = true }, -- Overtuned K'areshi Goggles
	[246907] = { Flair = true, Props = true }, -- Broker Supply Crate
	[246908] = { Flair = true, Props = true }, -- K'areshi Supply Crate
	[249468] = { Incap = true }, -- Twilight's Blade Top Secret Strategy Training Guide
	[249713] = { Fight = true }, -- Cartel Transmorpher
	[250319] = { Flair = true }, -- Researcher's Shadowgraft
	[250722] = { Props = true }, -- Ethereal Stall
	[250974] = { Fragile = true, Flair = true }, -- Akil'zon's Updraft
	[251491] = { Pets = true }, -- Magical Pet Clicker
	[251633] = { Props = true }, -- Bursting Bounty Bundle
	[251903] = { Fragile = true, Flair = true, Props = true }, -- Potatoad Egg
	[252265] = { Fragile = true }, -- Hexed Potatoad Mucus
	[253629] = { Ports = true }, -- Personal Key to the Arcantina
	[256552] = { Fragile = true, Incap = true }, -- Verdant Rutaani Seed
	[256881] = { Fragile = true }, -- Steward's Bauble
	[256893] = { Fragile = true }, -- Wretched Dredger's Brand
	[257736] = { Hearth = true }, -- Lightcalled Hearthstone
	[258963] = { Zone = true, Fall = true }, -- Shroom Jumper's Parachute
	[259084] = { Props = true }, -- Gift of the Cycle
	[259240] = { Flair = true, Props = true }, -- Sin'dorei Wine
	[259899] = { Fragile = true, Incap = true }, -- Ashen Horn of the Fallen Keeper
	[260170] = { Props = true }, -- Oathstone Fragment
	[262431] = { Props = true, Zone = true }, -- Bouncy Mushroom
	[263198] = { Props = true }, -- Valdekar's Special
	[263244] = { Props = true }, -- Enigmatic Fountain
	[263871] = { Pets = true }, -- Holy Pet Leash
	[263933] = { Hearth = true }, -- Preyseeker's Hearthstone
	[264367] = { Hearth = true }, -- Mycomancer's Hearthspore
	[264413] = { Fragile = true, Flair = true }, -- Dominating Victory
	[264414] = { Zone = true }, -- Midnight Delver's Flare Gun
	[264517] = { Corpse = true }, -- Galactic Flag of Victory
	[264666] = { Corpse = true }, -- Rod of Exanguishation
	[264672] = { Corpse = true }, -- Cosmic Ritual Stone
	[264695] = { Mail = true }, -- Interdimensional Parcel Signal
	[264805] = { Flair = true }, -- Brann-O-Vision 3000
	[265100] = { Hearth = true }, -- Corewarden's Hearthstone
	[267139] = { Incap = true }, -- Hungry Black Hole
	[267323] = { Incap = true }, -- Troll Scroll of Rainbow Roll
	[267456] = { Flair = true, Props = true }, -- Lil' Scoots' Pillow
	[268717] = { Fight = true }, -- Pango Plating
	[272287] = { Props = true, Incap = true }, -- Nap Mat
}