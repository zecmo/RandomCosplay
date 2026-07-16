--------------------------------------------------------------------
-- Shipped defaults: which tags exist, and which a toy starts with.
--
-- Generated with the "Export Defaults" button (Toys tab, config mode):
-- it dumps both tables in this exact format -- copy/paste the output
-- over the two tables below, then /reload to pick it up.
--
-- RC_DEFAULT_TAGS is the shipped tag list, in rail display order. The
-- export appends any custom tags on the exporting (dev) account, which
-- is how a tag gets promoted to shipped: curate it as a custom tag in
-- config mode, export, paste. Tags beyond the original six categories
-- are tag-only for now -- no macro or Cosplays row until the Sets
-- phase decouples those.
--
-- RC_DEFAULT_TOY_LISTS format: [toyID] = { TagName = true, ... }
-- Only list membership is captured here. On a fresh install (or when a
-- listed toy is first acquired) a shipped entry seeds BOTH list and pool,
-- so the toy is active in rotation out of the box -- see the seeding branch
-- in SyncNewToysIntoOptions. Toys the player later curates keep whatever
-- pool state they set; this default only affects the first-seen seed.
--------------------------------------------------------------------

RC_DEFAULT_TAGS = {
	"Full",
	"Fight",
	"Fragile",
	"Flair",
	"Props",
	"Incap",
}

RC_DEFAULT_TOY_LISTS = {
	[1973] = { Full = true }, -- Orb of Deception
	[13379] = { Flair = true }, -- Piccolo of the Flaming Fire
	[23767] = { Props = true }, -- Crashin' Thrashin' Robot
	[30690] = { Props = true }, -- Power Converter
	[32542] = { Props = true }, -- Imp in a Ball
	[32566] = { Props = true }, -- Picnic Basket
	[32782] = { Fight = true }, -- Time-Lost Figurine
	[33219] = { Props = true }, -- Goblin Gumbo Kettle
	[33223] = { Props = true }, -- Fishing Chair
	[33927] = { Props = true }, -- Brewfest Pony Keg
	[34480] = { Props = true }, -- Romantic Picnic Basket
	[34499] = { Props = true }, -- Paper Flying Machine Kit
	[34686] = { Fragile = true, Props = true }, -- Brazier of Dancing Flames
	[35227] = { Props = true }, -- Goblin Weather Machine - Prototype 01-B
	[35275] = { Full = true }, -- Orb of the Sin'dorei
	[36862] = { Props = true }, -- Worn Troll Dice
	[36863] = { Props = true }, -- Decahedral Dwarven Dice
	[37254] = { Full = true, Fight = true, Flair = true }, -- Super Simian Sphere
	[37710] = { Props = true, Incap = true }, -- Crashin' Thrashin' Racer Controller
	[38301] = { Props = true }, -- D.I.S.C.O.
	[43499] = { Fight = true }, -- Iron Boot Flask
	[44430] = { Props = true }, -- Titanium Seal of Dalaran
	[44606] = { Props = true }, -- Toy Train Set
	[44719] = { Fight = true }, -- Frenzyheart Brew
	[45013] = { Props = true }, -- Thunder Bluff Banner
	[45015] = { Props = true }, -- Sen'jin Banner
	[45016] = { Props = true }, -- Undercity Banner
	[45017] = { Props = true }, -- Silvermoon City Banner
	[45057] = { Props = true }, -- Wind-Up Train Wrecker
	[45063] = { Props = true }, -- Foam Sword Rack
	[45984] = { Props = true }, -- Unusual Compass
	[46709] = { Props = true, Incap = true }, -- MiniZep Controller
	[46780] = { Props = true }, -- Ogre Pinata
	[46843] = { Props = true }, -- Argent Crusader's Banner
	[49703] = { Props = true }, -- Perpetual Purple Firework
	[50471] = { Props = true }, -- The Heartbreaker
	[52201] = { Full = true }, -- Muradin's Favor
	[52253] = { Props = true }, -- Sylvanas' Music Box
	[53057] = { Full = true }, -- Faded Wizard Hat
	[54212] = { Incap = true }, -- Instant Statue Pedestal
	[54343] = { Props = true, Incap = true }, -- Blue Crashin' Thrashin' Racer Controller
	[54437] = { Props = true }, -- Tiny Green Ragdoll
	[54438] = { Props = true }, -- Tiny Blue Ragdoll
	[63141] = { Props = true }, -- Tol Barad Searchlight
	[63269] = { Props = true }, -- Loaded Gnomish Dice
	[64358] = { Full = true, Props = true }, -- Highborne Soul Mirror
	[64361] = { Props = true }, -- Druid and Priest Statue Set
	[64373] = { Props = true }, -- Chalice of the Mountain Kings
	[64383] = { Props = true }, -- Kaldorei Wind Chimes
	[64456] = { Props = true }, -- Arrival of the Naaru
	[64481] = { Fragile = true }, -- Blessing of the Old God
	[64482] = { Props = true }, -- Puzzle Box of Yogg-Saron
	[64646] = { Fight = true }, -- Bones of Transformation
	[64651] = { Fragile = true }, -- Wisp Amulet
	[64881] = { Props = true }, -- Pendant of the Scarab Storm
	[64997] = { Props = true }, -- Tol Barad Searchlight
	[66888] = { Fight = true }, -- Stave of Fur and Claw
	[67097] = { Props = true }, -- Grim Campfire
	[68806] = { Full = true }, -- Kalytha's Haunted Locket
	[69215] = { Props = true }, -- War Party Hitching Post
	[69227] = { Props = true }, -- Fool's Gold
	[69775] = { Flair = true }, -- Vrykul Drinking Horn
	[69776] = { Incap = true }, -- Ancient Amber
	[69777] = { Props = true }, -- Haunted War Drum
	[69895] = { Props = true }, -- Green Balloon
	[69896] = { Props = true }, -- Yellow Balloon
	[70159] = { Props = true }, -- Mylune's Call
	[70161] = { Props = true }, -- Mushroom Chair
	[70722] = { Props = true }, -- Little Wickerman
	[71137] = { Props = true }, -- Brewfest Keg Pony
	[71259] = { Full = true }, -- Leyara's Locket
	[71628] = { Props = true }, -- Sack of Starfish
	[72159] = { Fight = true }, -- Magical Ogre Idol
	[72161] = { Incap = true }, -- Spurious Sarcophagus
	[75042] = { Props = true }, -- Flimsy Yellow Balloon
	[79769] = { Full = true, Flair = true }, -- Demon Hunter's Aspect
	[80822] = { Props = true }, -- The Golden Banana
	[82467] = { Props = true }, -- Ruthers' Harness
	[86568] = { Full = true }, -- Mr. Smite's Brass Compass
	[86571] = { Flair = true }, -- Kang's Bindstone
	[86573] = { Fragile = true, Incap = true }, -- Shard of Archstone
	[86575] = { Flair = true }, -- Chalice of Secrets
	[86586] = { Props = true }, -- Panflute of Pandaria
	[86588] = { Props = true }, -- Pandaren Firework Launcher
	[86589] = { Full = true, Flair = true }, -- Ai-Li's Skymirror
	[86593] = { Full = true, Flair = true }, -- Hozen Beach Ball
	[86596] = { Props = true }, -- Nat's Fishing Chair
	[87528] = { Flair = true }, -- Honorary Brewmaster Keg
	[88370] = { Props = true }, -- Puntable Marmot
	[88375] = { Props = true }, -- Turnip Punching Bag
	[88381] = { Props = true }, -- Silversage Incense
	[88387] = { Props = true }, -- Shushen's Spittoon
	[88417] = { Fragile = true, Flair = true }, -- Gokk'lok's Shell
	[88531] = { Props = true }, -- Lao Chin's Last Mug
	[88566] = { Full = true }, -- Krastinov's Bag of Horrors
	[88579] = { Props = true }, -- Jin Warmkeg's Brew
	[88584] = { Props = true }, -- Totem of Harmony
	[88801] = { Props = true }, -- Flippable Table
	[88802] = { Props = true, Incap = true }, -- Foxicopter Controller
	[89205] = { Props = true }, -- Mini Mana Bomb
	[89869] = { Props = true }, -- Pandaren Scarecrow
	[90427] = { Flair = true, Props = true, Incap = true }, -- Pandaren Brewpack
	[90899] = { Props = true }, -- Darkmoon Whistle
	[91904] = { Props = true }, -- Stackable Stag
	[92738] = { Flair = true }, -- Safari Hat
	[95590] = { Props = true }, -- Glorious Standard of the Sunreaver Onslaught
	[97921] = { Props = true }, -- Bom'bay's Color-Seein' Sauce
	[97942] = { Props = true }, -- Sen'jin Spirit Drum
	[97994] = { Props = true }, -- Darkmoon Seesaw
	[98132] = { Props = true, Incap = true }, -- Shado-Pan Geyser Gun
	[98136] = { Props = true, Incap = true }, -- Gastropod Shell
	[98552] = { Props = true }, -- Xan'tish's Flute
	[101571] = { Flair = true }, -- Moonfang Shroud
	[103685] = { Full = true }, -- Celestial Defender's Medallion
	[104262] = { Flair = true }, -- Odd Polished Stone
	[104294] = { Full = true }, -- Rime of the Time-Lost Mariner
	[104302] = { Flair = true }, -- Blackflame Daggers
	[104309] = { Props = true }, -- Eternal Kiln
	[104318] = { Props = true, Incap = true }, -- Crashin' Thrashin' Flyer Controller
	[104331] = { Props = true }, -- Warning Sign
	[105898] = { Fight = true }, -- Moonfang's Paw
	[108631] = { Props = true, Incap = true }, -- Crashin' Thrashin' Roller Controller
	[108632] = { Props = true, Incap = true }, -- Crashin' Thrashin' Flamer Controller
	[108633] = { Props = true, Incap = true }, -- Crashin' Thrashin' Cannon Controller
	[108634] = { Props = true, Incap = true }, -- Crashin' Thrashin' Mortar Controller
	[108635] = { Props = true, Incap = true }, -- Crashin' Thrashin' Killdozer Controller
	[108735] = { Props = true }, -- Arena Master's War Horn
	[108739] = { Flair = true }, -- Pretty Draenor Pearl
	[108743] = { Flair = true }, -- Deceptia's Smoldering Boots
	[108745] = { Props = true }, -- Personal Hologram
	[109739] = { Props = true }, -- Star Chart
	[111476] = { Flair = true }, -- Stolen Breath
	[112324] = { Props = true }, -- Nightmarish Hitching Post
	[113096] = { Fight = true }, -- Bloodmane Charm
	[113375] = { Flair = true }, -- Vindicator's Armor Polish Kit
	[113542] = { Flair = true }, -- Whispers of Rai'Vosh
	[113570] = { Incap = true }, -- Ancient's Bloom
	[113670] = { Props = true }, -- Mournful Moan of Murmur
	[114227] = { Props = true }, -- Bubble Wand
	[115468] = { Flair = true }, -- Permanent Frost Essence
	[116067] = { Fight = true }, -- Ring of Broken Promises
	[116115] = { Full = true, Flair = true }, -- Blazing Wings
	[116120] = { Props = true, Incap = true }, -- Tasty Talador Lunch
	[116122] = { Props = true }, -- Burning Legion Missive
	[116125] = { Incap = true }, -- Klikixx's Webspinner
	[116139] = { Props = true }, -- Haunting Memento
	[116435] = { Props = true }, -- Cozy Bonfire
	[116440] = { Fight = true }, -- Burning Defender's Medallion
	[116456] = { Props = true }, -- Scroll of Storytelling
	[116651] = { Props = true }, -- True Love Prism
	[116689] = { Props = true }, -- Pineapple Lounge Cushion
	[116690] = { Props = true }, -- Safari Lounge Cushion
	[116691] = { Props = true }, -- Zhevra Lounge Cushion
	[116692] = { Props = true }, -- Fuzzy Green Lounge Cushion
	[116757] = { Props = true }, -- Steamworks Sausage Grill
	[116758] = { Flair = true }, -- Brewfest Banner
	[116763] = { Props = true, Incap = true }, -- Crashin' Thrashin' Shredder Controller
	[116856] = { Flair = true }, -- "Blooming Rose" Contender's Costume
	[116888] = { Flair = true }, -- "Night Demon" Contender's Costume
	[116889] = { Flair = true }, -- "Purple Phantom" Contender's Costume
	[116890] = { Flair = true }, -- "Santo's Sun" Contender's Costume
	[116891] = { Flair = true }, -- "Snowy Owl" Contender's Costume
	[117550] = { Props = true }, -- Angry Beehive
	[117569] = { Flair = true, Props = true }, -- Giant Deathweb Egg
	[117573] = { Props = true }, -- Wayfarer's Bonfire
	[118191] = { Props = true }, -- Archmage Vargoth's Spare Staff
	[118222] = { Props = true }, -- Spirit of Bashiok
	[118244] = { Full = true }, -- Iron Buccaneer's Hat
	[118427] = { Props = true }, -- Autographed Hearthstone Card
	[118716] = { Fragile = true }, -- Goren Garb
	[118937] = { Full = true }, -- Gamon's Braid
	[118938] = { Full = true }, -- Manastorm's Duplicator
	[119001] = { Props = true }, -- Mystery Keg
	[119003] = { Props = true }, -- Void Totem
	[119039] = { Props = true }, -- Lilian's Warning Sign
	[119083] = { Props = true }, -- Fruit Basket
	[119092] = { Full = true, Flair = true }, -- Moroes' Famous Polish
	[119134] = { Flair = true }, -- Sargerei Disguise
	[119145] = { Props = true }, -- Firefury Totem
	[119160] = { Props = true }, -- Tickle Totem
	[119180] = { Props = true }, -- Goren "Log" Roller
	[119182] = { Props = true }, -- Soul Evacuation Crystal
	[119210] = { Props = true }, -- Hearthstone Board
	[119211] = { Incap = true }, -- Golden Hearthstone Card: Lord Jaraxxus
	[119212] = { Props = true }, -- Winning Hand
	[119215] = { Full = true }, -- Robo-Gnomebulator
	[119421] = { Full = true }, -- Sha'tari Defender's Medallion
	[119432] = { Incap = true }, -- Botani Camouflage
	[120276] = { Full = true }, -- Outrider's Bridle Chain
	[122117] = { Fight = true }, -- Cursed Feather of Ikzan
	[122119] = { Props = true }, -- Everlasting Darkmoon Firework
	[122121] = { Incap = true }, -- Darkmoon Gazer
	[122122] = { Props = true, Incap = true }, -- Darkmoon Tonk Controller
	[122123] = { Props = true }, -- Darkmoon Ring-Flinger
	[122126] = { Props = true }, -- Attraction Sign
	[122129] = { Props = true }, -- Fire-Eater's Vial
	[122283] = { Fight = true }, -- Rukhmar's Sacred Memory
	[122293] = { Flair = true }, -- Trans-Dimensional Bird Whistle
	[122298] = { Full = true, Flair = true }, -- Bodyguard Miniaturization Device
	[122674] = { Props = true, Incap = true }, -- S.E.L.F.I.E. Camera MkII
	[122700] = { Props = true }, -- Portable Audiophone
	[123851] = { Props = true }, -- Photo B.O.M.B.
	[126931] = { Props = true }, -- Seafarer's Slidewhistle
	[127394] = { Fragile = true }, -- Podling Camouflage
	[127652] = { Props = true }, -- Felflame Campfire
	[127659] = { Fight = true }, -- Ghostly Iron Buccaneer's Hat
	[127666] = { Incap = true }, -- Vial of Red Goo
	[127668] = { Full = true }, -- Jewel of Hellfire
	[127670] = { Flair = true }, -- Accursed Tome of the Sargerei
	[127709] = { Fragile = true }, -- Throbbing Blood Orb
	[127766] = { Props = true }, -- The Perfect Blossom
	[127859] = { Props = true }, -- Dazzling Rod
	[127864] = { Props = true }, -- Personal Spotlight
	[128310] = { Flair = true, Props = true }, -- Burning Blade
	[128328] = { Props = true }, -- Skoller's Bag of Squirrel Treats
	[128471] = { Flair = true }, -- Frostwolf Grunt's Battlegear
	[128536] = { Props = true }, -- Leylight Brazier
	[128636] = { Props = true, Incap = true }, -- Endothermic Blaster
	[128776] = { Incap = true }, -- Red Wooden Sled
	[128794] = { Props = true }, -- Sack of Spectral Spiders
	[128807] = { Full = true }, -- Coin of Many Faces
	[129055] = { Flair = true }, -- Shoe Shine Kit
	[129093] = { Flair = true }, -- Ravenbear Disguise
	[129113] = { Full = true }, -- Faintly Glowing Flagon of Mead
	[129149] = { Full = true, Flair = true }, -- Death's Door Charm
	[129165] = { Fragile = true }, -- Barnacle-Encrusted Gem
	[129211] = { Props = true }, -- Steamy Romance Novel Kit
	[129279] = { Props = true }, -- Enchanted Stone Whistle
	[129926] = { Full = true }, -- Mark of the Ashtongue
	[129938] = { Full = true }, -- Will of Northrend
	[129952] = { Props = true }, -- Hourglass of Eternity
	[129956] = { Props = true }, -- Leather Love Seat
	[130147] = { Fragile = true }, -- Thistleleaf Branch
	[130151] = { Props = true }, -- The "Devilsaur" Lunchbox
	[130158] = { Flair = true }, -- Path of Elothir
	[130169] = { Props = true }, -- Tournament Favor
	[130170] = { Props = true }, -- Tear of the Green Aspect
	[130171] = { Incap = true }, -- Cursed Orb
	[130191] = { Props = true }, -- Trapped Treasure Chest Kit
	[130199] = { Props = true }, -- Legion Pocket Portal
	[130209] = { Props = true }, -- Never Ending Toy Chest
	[130214] = { Props = true }, -- Worn Doll
	[130232] = { Props = true }, -- Moonfeather Statue
	[130251] = { Props = true }, -- JewelCraft
	[130254] = { Props = true }, -- Chatterstone
	[131724] = { Props = true }, -- Crystalline Eye of Undravius
	[131812] = { Flair = true }, -- Darkshard Fragment
	[131814] = { Props = true }, -- Whitewater Carp
	[131933] = { Props = true }, -- Critter Hand Cannon
	[132518] = { Props = true }, -- Blingtron's Circuit Design Tutorial
	[133511] = { Full = true }, -- Gurboggle's Gleaming Bauble
	[133542] = { Incap = true }, -- Tosselwrench's Mega-Accurate Simulation Viewfinder
	[133997] = { Flair = true }, -- Black Ice
	[133998] = { Props = true }, -- Rainbow Generator
	[134004] = { Flair = true }, -- Noble's Eternal Elementium Signet
	[134007] = { Flair = true }, -- Eternal Black Diamond Ring
	[134019] = { Full = true, Flair = true, Props = true }, -- Don Carlos' Famous Hat
	[134020] = { Flair = true }, -- Chef's Hat
	[134021] = { Props = true }, -- X-52 Rocket Helmet
	[134022] = { Full = true }, -- Burgy Blackheart's Handsome Hat
	[134026] = { Flair = true }, -- Honorable Pennant
	[134031] = { Flair = true }, -- Prestigious Pennant
	[134032] = { Flair = true }, -- Elite Pennant
	[134034] = { Flair = true }, -- Esteemed Pennant
	[134831] = { Flair = true }, -- Doomsayer's Robes
	[136855] = { Props = true }, -- Hunter's Call
	[136934] = { Props = true }, -- Raging Elemental Stone
	[136935] = { Props = true }, -- Tadpole Cloudseeder
	[136937] = { Props = true }, -- Vol'jin's Serpent Totem
	[138202] = { Flair = true }, -- Sparklepony XL
	[138415] = { Props = true }, -- Slightly-Chewed Insult Book
	[138873] = { Fragile = true, Flair = true }, -- Mystical Frosh Hat
	[138878] = { Full = true, Flair = true }, -- Copy of Daglop's Contract
	[138900] = { Flair = true }, -- Gravil Goldbraid's Famous Sausage Hat
	[139337] = { Full = true, Flair = true, Props = true }, -- Disposable Winter Veil Suits
	[140160] = { Fight = true }, -- Stormforged Vrykul Horn
	[140309] = { Flair = true, Props = true }, -- Prismatic Bauble
	[140325] = { Fragile = true, Flair = true }, -- Home Made Party Mask
	[140363] = { Props = true }, -- Pocket Fel Spreader
	[140632] = { Props = true }, -- Lava Fountain
	[140780] = { Fragile = true }, -- Fal'dorei Egg
	[140786] = { Flair = true }, -- Ley Spider Eggs
	[141297] = { Props = true }, -- Arcano-Shower
	[141298] = { Incap = true }, -- Displacer Meditation Stone
	[141299] = { Props = true }, -- Kaldorei Light Globe
	[141301] = { Props = true }, -- Unstable Powder Box
	[141306] = { Flair = true }, -- Wisp in a Bottle
	[141331] = { Full = true }, -- Vial of Green Goo
	[141649] = { Incap = true }, -- Set of Matches
	[141862] = { Flair = true }, -- Mote of Light
	[141879] = { Incap = true }, -- Berglrgl Perrgl Girggrlf
	[142265] = { Props = true }, -- Big Red Raygun
	[142452] = { Fight = true }, -- Lingering Wyrmtongue Essence
	[142536] = { Props = true }, -- Memory Cube
	[143534] = { Props = true }, -- Wand of Simulated Life
	[143660] = { Props = true }, -- Mrgrglhjorn
	[143727] = { Fragile = true }, -- Champion's Salute
	[143827] = { Fragile = true }, -- Red Dragon Head Costume
	[143828] = { Fragile = true }, -- Red Dragon Body Costume
	[143829] = { Fragile = true }, -- Red Dragon Tail Costume
	[144072] = { Props = true }, -- Adopted Puppy Crate
	[144339] = { Props = true }, -- Sturdy Love Fool
	[147537] = { Flair = true, Props = true }, -- A Tiny Set of Warglaives
	[147708] = { Props = true, Incap = true }, -- Legion Invasion Simulator
	[147838] = { Props = true }, -- Akazamzarak's Spare Hat
	[147843] = { Fight = true }, -- Sira's Extra Cloak
	[147867] = { Props = true }, -- Pilfered Sweeper
	[150547] = { Flair = true }, -- Jolly Roger
	[151184] = { Props = true }, -- Verdant Throwing Sphere
	[151265] = { Fragile = true }, -- Blight Boar Microphone
	[151270] = { Fragile = true }, -- Horse Tail Costume
	[151271] = { Fragile = true }, -- Horse Head Costume
	[151348] = { Flair = true, Props = true }, -- Toy Weapon Set
	[151349] = { Flair = true, Props = true }, -- Toy Weapon Set
	[152556] = { Props = true }, -- Trawler Totem
	[152982] = { Full = true }, -- Vixx's Chest of Tricks
	[153039] = { Props = true }, -- Crystalline Campfire
	[153124] = { Props = true }, -- Spire of Spite
	[153126] = { Props = true, Incap = true }, -- Micro-Artillery Controller
	[153179] = { Flair = true }, -- Blue Conservatory Scroll
	[153180] = { Flair = true }, -- Yellow Conservatory Scroll
	[153181] = { Flair = true }, -- Red Conservatory Scroll
	[153183] = { Props = true }, -- Barrier Generator
	[153253] = { Props = true, Incap = true }, -- S.F.E. Interceptor
	[156649] = { Props = true }, -- Zandalari Effigy Amulet
	[156871] = { Flair = true }, -- Spitzy
	[158149] = { Flair = true }, -- Overtuned Corgi Goggles
	[159749] = { Flair = true, Props = true }, -- Haw'li's Hot & Spicy Chili
	[159753] = { Props = true }, -- Desert Flute
	[160509] = { Flair = true, Props = true }, -- Echoes of Rezan
	[160740] = { Props = true }, -- Croak Crock
	[160751] = { Props = true }, -- Dance of the Dead
	[161342] = { Props = true }, -- Gem of Acquiescence
	[162539] = { Fragile = true, Props = true }, -- Hot Buttered Popcorn
	[162642] = { Flair = true }, -- Toy Armor Set
	[163210] = { Props = true }, -- Party Totem
	[163211] = { Props = true }, -- Akunda's Firesticks
	[163463] = { Props = true }, -- Dead Ringer
	[163713] = { Flair = true, Props = true }, -- Brazier Cap
	[163735] = { Props = true }, -- Foul Belly
	[163736] = { Full = true, Flair = true }, -- Spectral Visage
	[163738] = { Flair = true }, -- Syndicate Mask
	[163742] = { Flair = true }, -- Heartsbane Grimoire
	[163744] = { Props = true }, -- Coldrage's Cooler
	[163745] = { Props = true }, -- Witherbark Gong
	[163750] = { Full = true }, -- Kovork Kostume
	[163775] = { Flair = true }, -- Molok Morion
	[163795] = { Fragile = true }, -- Oomgut Ritual Drum
	[163828] = { Props = true, Incap = true }, -- Toy Siege Tower
	[163829] = { Props = true, Incap = true }, -- Toy War Machine
	[163924] = { Flair = true }, -- Whiskerwax Candle
	[164310] = { Flair = true }, -- Glorious Pennant
	[164373] = { Fragile = true }, -- Enchanted Soup Stone
	[164374] = { Fragile = true }, -- Magic Monkey Banana
	[164375] = { Fragile = true }, -- Bad Mojo Banana
	[165671] = { Fragile = true }, -- Blue Dragon Head Costume
	[165672] = { Fragile = true }, -- Blue Dragon Body Costume
	[165673] = { Fragile = true }, -- Blue Dragon Tail Costume
	[165674] = { Fragile = true, Flair = true }, -- Green Dragon Head Costume
	[165675] = { Fragile = true, Flair = true }, -- Green Dragon Body Costume
	[165676] = { Fragile = true, Flair = true }, -- Green Dragon Tail Costume
	[165791] = { Flair = true }, -- Worn Cloak
	[166247] = { Props = true }, -- Citizens Brigade Whistle
	[166308] = { Full = true }, -- For da Blood God!
	[166544] = { Fragile = true }, -- Dark Ranger's Spare Cowl
	[166663] = { Flair = true, Props = true }, -- Hand Anchor
	[166678] = { Props = true }, -- Brynja's Beacon
	[166702] = { Props = true }, -- Proudmoore Music Box
	[166703] = { Props = true }, -- Goldtusk Inn Breakfast Buffet
	[166704] = { Props = true }, -- Bowl of Glowing Pufferfish
	[166743] = { Props = true, Incap = true }, -- Blight Bomber
	[166744] = { Props = true, Incap = true }, -- Glaive Tosser
	[166779] = { Full = true, Props = true }, -- Transmorpher Beacon
	[166785] = { Flair = true }, -- Detoxified Blight Grenade
	[166787] = { Incap = true }, -- Twiddle Twirler: Sentinel's Glaive
	[166788] = { Incap = true }, -- Twiddle Twirler: Shredder Blade
	[166790] = { Fragile = true }, -- Highborne Memento
	[166808] = { Props = true }, -- Bewitching Tea Set
	[166877] = { Props = true }, -- Azerite Firework Launcher
	[166879] = { Props = true }, -- Rallying War Banner
	[166880] = { Props = true }, -- Meerah's Jukebox
	[167698] = { Flair = true }, -- Secret Fish Goggles
	[167931] = { Flair = true }, -- Mechagonian Sawblades
	[168012] = { Props = true }, -- Apexis Focusing Shard
	[168014] = { Flair = true }, -- Banner of the Burning Blade
	[168016] = { Props = true }, -- Hyper-Compressed Ocean
	[168123] = { Flair = true }, -- Twitching Eyeball
	[168824] = { Props = true }, -- Ocean Simulator
	[169108] = { Props = true }, -- Rustbolt Banner
	[169303] = { Full = true, Flair = true }, -- Hell-Bent Bracers
	[169347] = { Props = true }, -- Judgment of Mechagon
	[169768] = { Fragile = true, Props = true }, -- Heart of a Champion
	[169796] = { Props = true }, -- Azeroth Mini Collection: Mechagon
	[169865] = { Props = true }, -- Brewfest Chowdown Trophy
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
	[172222] = { Props = true, Incap = true }, -- Crashin' Thrashin' Juggernaught
	[173984] = { Full = true, Flair = true }, -- Scroll of Aeons
	[174830] = { Flair = true }, -- Shadowy Disguise
	[174873] = { Fight = true }, -- Trans-mogu-rifier
	[174874] = { Flair = true }, -- Budget K'thir Disguise
	[174920] = { Props = true }, -- Coifcurl's Close Shave Kit
	[174924] = { Props = true }, -- Void-Touched Souvenir Totem
	[174926] = { Flair = true }, -- Overly Sensitive Void Spectacles
	[174928] = { Props = true }, -- Rotten Apple
	[177951] = { Flair = true, Props = true }, -- Glimmerflies on Strings
	[179393] = { Full = true, Flair = true }, -- Mirror of Envious Dreams
	[180873] = { Flair = true }, -- Smolderheart
	[180947] = { Flair = true }, -- Tithe Collector's Vessel
	[181794] = { Fragile = true, Props = true }, -- Orophea's Lyre
	[182694] = { Props = true }, -- Stylish Black Parasol
	[182695] = { Props = true }, -- Weathered Purple Parasol
	[182696] = { Props = true }, -- The Countess's Parasol
	[182732] = { Full = true, Flair = true }, -- The Necronom-i-nom
	[182780] = { Props = true }, -- Muckpool Cookpot
	[182890] = { Fragile = true, Props = true }, -- Rapid Recitation Quill
	[183847] = { Full = true }, -- Acolyte's Guise
	[183856] = { Fragile = true }, -- Mystical Orb of Meditation
	[183876] = { Props = true }, -- Quill of Correspondence
	[183900] = { Props = true }, -- Sinvyr Tea Set
	[183901] = { Props = true }, -- Bonestorm Top
	[183903] = { Fight = true }, -- Smelly Jelly
	[183986] = { Flair = true, Props = true }, -- Bondable Sinstone
	[183988] = { Flair = true, Props = true }, -- Bondable Val'kyr Diadem
	[183989] = { Incap = true }, -- Dredger Barrow Racer
	[184075] = { Props = true }, -- Stonewrought Sentry
	[184218] = { Props = true }, -- Vulgarity Arbiter
	[184223] = { Full = true }, -- Helm of the Dominated
	[184318] = { Props = true }, -- Battlecry of Krexus
	[184396] = { Props = true }, -- Malfunctioning Goliath Gauntlet
	[184404] = { Props = true }, -- Ever-Abundant Hearth
	[184410] = { Props = true }, -- Aspirant's Stretcher
	[184413] = { Props = true }, -- Mnemonic Attunement Pane
	[184415] = { Props = true }, -- Soothing Vesper
	[184418] = { Props = true }, -- Acrobatic Steward
	[184476] = { Props = true }, -- Regenerating Slime Vial
	[184487] = { Props = true }, -- Gormling in a Bag
	[184489] = { Incap = true }, -- Fae Harp
	[184490] = { Flair = true, Props = true }, -- Fae Pipes
	[184495] = { Props = true, Incap = true }, -- Infested Arachnid Casing
	[186501] = { Props = true }, -- Doomwalker Trophy Stand
	[186686] = { Props = true }, -- Pallid Oracle Bones
	[186702] = { Props = true }, -- Pallid Bone Flute
	[186974] = { Props = true }, -- Experimental Anima Cell
	[187075] = { Props = true }, -- Box of Rattling Chains
	[187113] = { Fragile = true, Incap = true }, -- Personal Ball and Chain
	[187139] = { Fragile = true }, -- Bottled Shade Heart
	[187140] = { Props = true }, -- Ring of Duplicity
	[187154] = { Props = true }, -- Ancient Korthian Runes
	[187155] = { Fragile = true }, -- Guise of the Changeling
	[187159] = { Props = true }, -- Shadow Slicing Shortsword
	[187176] = { Props = true }, -- Vesper of Harmony
	[187184] = { Props = true }, -- Vesper of Clarity
	[187185] = { Props = true }, -- Vesper of Faith
	[187344] = { Props = true }, -- Offering Kit Maker
	[187416] = { Incap = true }, -- Jailer's Cage
	[187417] = { Incap = true }, -- Adamant Vaults Cell
	[187420] = { Props = true }, -- Maw-Ocular Viewfinder
	[187422] = { Props = true, Incap = true }, -- Rockin' Rollin' Racer Customizer 19.9.3
	[187591] = { Fragile = true, Props = true }, -- Nightborne Guard's Vigilance
	[187689] = { Incap = true }, -- Dance Dance Darkmoon
	[187705] = { Props = true }, -- Choofa's Call
	[187793] = { Incap = true }, -- Personal Containment Trap
	[187840] = { Flair = true }, -- Sparkle Wings
	[187860] = { Incap = true }, -- Mortis Mover
	[188694] = { Props = true }, -- Spring Florist's Pouch
	[188695] = { Fragile = true }, -- Summer Cranial Skillet
	[188699] = { Fragile = true, Incap = true }, -- Insulated Dancing Insoles
	[188701] = { Flair = true, Props = true }, -- Fire Festival Batons
	[190177] = { Fragile = true, Incap = true }, -- Sphere of Enlightened Cogitation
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
	[192495] = { Fragile = true, Props = true }, -- Malfunctioning Stealthman 54
	[193032] = { Props = true }, -- Jeweled Offering
	[193033] = { Incap = true }, -- Convergent Prism
	[193476] = { Props = true }, -- Gnoll Tent
	[193478] = { Props = true }, -- Tuskarr Beanbag
	[194056] = { Fragile = true, Incap = true }, -- Duck-Stuffed Duck Lovie
	[194057] = { Props = true }, -- Cushion of Time Travel
	[194058] = { Props = true }, -- Cold Cushion
	[194059] = { Props = true }, -- Market Tent
	[194060] = { Props = true }, -- Dragonscale Expedition's Expedition Tent
	[197719] = { Props = true }, -- Artisan's Sign
	[197961] = { Flair = true, Incap = true }, -- Whelps on Strings
	[197986] = { Flair = true }, -- Murglasses
	[198039] = { Props = true }, -- Rock of Appreciation
	[198090] = { Incap = true }, -- Jar of Excess Slime
	[198173] = { Full = true, Props = true }, -- Atomic Recalibrator
	[198206] = { Props = true }, -- Environmental Emulator
	[198227] = { Flair = true }, -- Giggle Goggles
	[198264] = { Props = true }, -- Centralized Precipitation Emitter
	[198402] = { Props = true }, -- Maruuk Cooking Pot
	[198409] = { Incap = true }, -- Personal Shell
	[198474] = { Incap = true }, -- Artist's Easel
	[198537] = { Props = true }, -- Taivan's Trumpet
	[198646] = { Props = true }, -- Ornate Dragon Statue
	[198720] = { Props = true }, -- Soft Purple Pillow
	[198721] = { Props = true }, -- Skinny Reliquary Pillow
	[198722] = { Props = true }, -- Small Triangular Pillow
	[198728] = { Props = true }, -- Explorers' League Banner
	[198729] = { Props = true }, -- Reliquary Banner
	[198827] = { Incap = true }, -- Magical Snow Sled
	[198857] = { Props = true }, -- Lucky Duck
	[199337] = { Props = true }, -- Bag of Furious Winds
	[199554] = { Props = true }, -- S.E.A.T.
	[199649] = { Props = true }, -- Dragon Tea Set
	[199650] = { Props = true }, -- Whale Bone Tea Set
	[199767] = { Props = true }, -- Red Dragon Banner
	[199768] = { Props = true }, -- Black Dragon Banner
	[199769] = { Props = true }, -- Blue Dragon Banner
	[199770] = { Props = true }, -- Bronze Dragon Banner
	[199771] = { Props = true }, -- Green Dragon Banner
	[199830] = { Props = true }, -- Tuskarr Training Dummy
	[199892] = { Props = true }, -- Tuskarr Traveling Soup Pot
	[199894] = { Props = true }, -- Fisherman's Folly
	[199896] = { Props = true }, -- Rubbery Fish Head
	[199897] = { Props = true }, -- Blue-Covered Beanbag
	[199899] = { Props = true }, -- Iskaara Tug Sled
	[199900] = { Props = true }, -- Secondhand Survey Tools
	[199902] = { Flair = true }, -- Wayfinder's Compass
	[200148] = { Props = true }, -- A Collection of Me
	[200160] = { Props = true }, -- Notfar's Favorite Food
	[200178] = { Fragile = true }, -- Infected Ichor
	[200198] = { Incap = true }, -- Primalist Prison
	[200249] = { Incap = true }, -- Mage's Chewed Wand
	[200550] = { Props = true }, -- Very Comfortable Pelt
	[200551] = { Props = true }, -- Comfortable Pile of Pelts
	[200628] = { Props = true }, -- Somewhat-Stabilized Arcana
	[200631] = { Props = true }, -- Happy Tuskarr Palooza
	[200636] = { Fight = true }, -- Primal Invocation Quintessence
	[200640] = { Props = true }, -- Obsidian Egg Clutch
	[200707] = { Flair = true, Props = true }, -- Armoire of Endless Cloaks
	[200857] = { Fight = true }, -- Talisman of Sargha
	[200869] = { Props = true }, -- Ohn Lite Branded Horn
	[200878] = { Props = true, Incap = true }, -- Wheeled Floaty Boaty Controller
	[200926] = { Incap = true }, -- Compendium of Love
	[200960] = { Fragile = true }, -- Seed of Renewed Souls
	[200999] = { Props = true }, -- The Super Shellkhan Gang
	[201435] = { Props = true, Incap = true }, -- Shuffling Sands
	[201927] = { Props = true }, -- Gleaming Arcanocrystal
	[201931] = { Props = true }, -- Warcraft Rumble Toy: Maiev
	[201933] = { Props = true }, -- Black Dragon's Challenge Dummy
	[202019] = { Props = true }, -- Golden Dragon Goblet
	[202020] = { Props = true }, -- Chasing Storm
	[202022] = { Props = true }, -- Yennu's Kite
	[202042] = { Flair = true, Props = true }, -- Aquatic Shades
	[202253] = { Fight = true }, -- Primal Stave of Claw and Fur
	[202261] = { Props = true }, -- Warcraft Rumble Toy: Sneed
	[202283] = { Flair = true }, -- Reading Glasses
	[202309] = { Props = true }, -- Defective Doomsday Device
	[202711] = { Fragile = true, Flair = true }, -- Lost Compass
	[202851] = { Props = true }, -- Warcraft Rumble Toy: Night Elf Huntress
	[202856] = { Props = true }, -- Warcraft Rumble Toy: Stonehoof Tauren
	[202859] = { Props = true }, -- Warcraft Rumble Toy: Undead Ghoul
	[202862] = { Props = true }, -- Warcraft Rumble Toy: Murloc
	[202865] = { Props = true }, -- Warcraft Rumble Toy: Whelp Egg
	[203725] = { Props = true }, -- Display of Strength
	[203734] = { Incap = true }, -- Snow Blanket
	[203757] = { Props = true }, -- Brazier of Madness
	[203852] = { Fragile = true }, -- Spore-Bound Essence
	[204220] = { Fragile = true, Props = true }, -- Hraxian's Unbreakable Will
	[204256] = { Props = true }, -- Holoviewer: The Scarlet Queen
	[204257] = { Props = true }, -- Holoviewer: The Lady of Dreams
	[204262] = { Props = true }, -- Holoviewer: The Timeless One
	[204389] = { Props = true }, -- Stone Breaker
	[204405] = { Props = true }, -- Stuffed Bear
	[204686] = { Incap = true }, -- Titan Containment Device
	[204687] = { Props = true }, -- Obsidian Battle Horn
	[205418] = { Fragile = true, Flair = true }, -- Blazing Shadowflame Cinder
	[205419] = { Props = true }, -- Dinn's Drum
	[205463] = { Props = true }, -- Molten Lava Ball
	[205688] = { Flair = true, Props = true }, -- Glutinous Glitterscale Glob
	[205796] = { Props = true, Incap = true }, -- Molten Lava Pack
	[205904] = { Fight = true }, -- Vibrant Clacking Claw
	[205908] = { Props = true }, -- Inherited Wisdom of Senegos
	[205963] = { Props = true }, -- Sniffin' Salts
	[206008] = { Props = true }, -- Nightmare Banner
	[206038] = { Props = true }, -- Flamin' Ring of Flashiness
	[206043] = { Props = true }, -- Fyrakk's Frenzy
	[206268] = { Props = true }, -- Ethereal Transmogrifier
	[206347] = { Fragile = true }, -- Mannequin Charm
	[206565] = { Fragile = true, Props = true }, -- Plagued Grain
	[206696] = { Flair = true }, -- Tricked-Out Thinking Cap
	[206993] = { Full = true, Flair = true }, -- Investi-gator's Pocketwatch
	[207092] = { Props = true }, -- Portable Party Platter
	[207099] = { Props = true }, -- Tiny Box of Tiny Rocks
	[207730] = { Flair = true }, -- Idol of Ohn'ahra
	[208058] = { Props = true }, -- Minute Glass
	[208092] = { Props = true }, -- Torch of Pyrreth
	[208096] = { Props = true }, -- Familiar Journal
	[208186] = { Props = true }, -- Boffins
	[208415] = { Incap = true }, -- Stasis Sand
	[208421] = { Incap = true }, -- Compendium of the New Moon
	[208658] = { Full = true }, -- Mirror of Humility
	[208825] = { Props = true }, -- Junior Timekeeper's Racing Belt
	[208883] = { Incap = true }, -- Sandbox Storm Gryphon
	[209052] = { Props = true }, -- Brew Barrel
	[209859] = { Props = true }, -- Festive Trans-Dimensional Bird Whistle
	[209944] = { Props = true }, -- Friendsurge Defenders
	[210411] = { Props = true }, -- Fast Growing Seed
	[210467] = { Full = true, Props = true }, -- Magical Murkmorpher
	[210656] = { Flair = true }, -- Winter Veil Socks
	[210725] = { Props = true }, -- Owl Post
	[210864] = { Props = true }, -- Improvised Leafbed
	[210975] = { Props = true }, -- Date Simulation Modulator
	[211931] = { Props = true }, -- Abyss Caller Horn
	[211946] = { Props = true }, -- Hearthstone Game Table
	[212500] = { Props = true }, -- Delicate Silk Parasol
	[212518] = { Flair = true }, -- Vial of Endless Draconic Scales
	[212523] = { Props = true }, -- Delicate Jade Parasol
	[212524] = { Props = true }, -- Delicate Crimson Parasol
	[212525] = { Props = true }, -- Delicate Ebony Parasol
	[216881] = { Fragile = true }, -- Duck Disguiser
	[217723] = { Flair = true }, -- Fury of Xuen
	[217724] = { Flair = true }, -- Kindness of Chi-Ji
	[217725] = { Flair = true }, -- Essence of Yu'lon
	[217726] = { Flair = true }, -- Fortitude of Niuzao
	[218112] = { Props = true }, -- Colorful Beach Chair
	[218308] = { Props = true }, -- Winter Veil Cracker
	[218310] = { Props = true }, -- Box of Puntables
	[219387] = { Props = true }, -- Barrel of Fireworks
	[219403] = { Props = true }, -- Stonebound Lantern
	[220692] = { Props = true, Incap = true }, -- X-treme Water Blaster Display
	[220777] = { Flair = true, Props = true }, -- Cherry Blossom Trail
	[221962] = { Fragile = true, Incap = true }, -- Defective Escape Pod
	[221964] = { Fragile = true, Props = true }, -- Filmless Camera
	[223146] = { Props = true }, -- Satchel of Stormborn Seeds
	[224192] = { Fragile = true, Incap = true }, -- Practice Ravager
	[224251] = { Props = true }, -- Memory Chord
	[224552] = { Props = true }, -- Cave Spelunker's Torch
	[224554] = { Fragile = true, Flair = true }, -- Silver Linin' Scepter
	[224783] = { Full = true, Flair = true, Props = true }, -- Sovereign's Finery Chest
	[225347] = { Props = true }, -- Web-Vandal's Spinning Wheel
	[225547] = { Flair = true }, -- Toxic Victory
	[225556] = { Props = true }, -- Ancient Construct
	[225641] = { Fight = true }, -- Illusive Kobyss Lure
	[225659] = { Fragile = true, Incap = true }, -- Arathi Book Collection
	[225910] = { Fight = true }, -- Pileus Delight
	[226373] = { Full = true }, -- Everlasting Noggenfogger Elixir
	[228413] = { Flair = true, Props = true }, -- Lampyridae Lure
	[228698] = { Props = true, Incap = true }, -- Candleflexer's Dumbbell
	[228705] = { Fight = true }, -- Arachnoserum
	[228706] = { Incap = true }, -- Rockslidomancer's Stone
	[228707] = { Props = true, Incap = true }, -- Trial of Burning Light
	[228789] = { Flair = true }, -- Coldflame Ring
	[228914] = { Flair = true }, -- Arachnophile Spectacles
	[228966] = { Flair = true }, -- Starry-Eyed Goggles
	[229828] = { Props = true }, -- 20th Anniversary Balloon Chest
	[230727] = { Props = true }, -- Explosive Victory
	[230924] = { Props = true }, -- Spotlight Materializer 1000
	[233202] = { Fight = true }, -- G.O.L.E.M, Jr.
	[233486] = { Props = true }, -- Hallowfall Supply Cache
	[234950] = { Full = true, Props = true }, -- Atomic Regoblinator
	[234951] = { Flair = true, Props = true }, -- Uncracked Cold Ones
	[235015] = { Props = true }, -- Awakened Supply Crate
	[235017] = { Fight = true }, -- Glittering Vault Shard
	[235041] = { Flair = true }, -- Cyrce's Circlet
	[235050] = { Props = true }, -- Desk-in-a-Box
	[235220] = { Fragile = true, Flair = true }, -- Fireworks Hat
	[235669] = { Props = true }, -- Steamwheedle Cartel Banner
	[235670] = { Props = true }, -- Bilgewater Cartel Banner
	[235671] = { Props = true }, -- Blackwater Cartel Banner
	[235672] = { Props = true }, -- Venture Co. Banner
	[235807] = { Props = true }, -- Storefront-in-a-Box
	[236749] = { Flair = true, Props = true }, -- Take-Home Torq
	[236751] = { Flair = true, Props = true }, -- Take-Home Flarendo
	[236769] = { Props = true }, -- Gallagio Pipeline Rerouter
	[237382] = { Flair = true, Props = true }, -- Undermine Supply Crate
	[238850] = { Props = true }, -- Arathi Entertainer's Flame
	[238852] = { Props = true }, -- Flame's Radiance Banner
	[239007] = { Props = true }, -- Dastardly Banner
	[239018] = { Props = true }, -- Winner's Podium
	[242323] = { Flair = true }, -- Chowdar's Favorite Ribbon
	[242520] = { Props = true }, -- Festival Hot Air Balloon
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
	[246227] = { Props = true }, -- Lightning-Blessed Spire
	[246903] = { Full = true, Flair = true }, -- Guise of the Phase Diver
	[246905] = { Flair = true }, -- Overtuned K'areshi Goggles
	[246907] = { Flair = true, Props = true }, -- Broker Supply Crate
	[246908] = { Flair = true, Props = true }, -- K'areshi Supply Crate
	[249468] = { Incap = true }, -- Twilight's Blade Top Secret Strategy Training Guide
	[249713] = { Fight = true }, -- Cartel Transmorpher
	[250319] = { Flair = true }, -- Researcher's Shadowgraft
	[250722] = { Props = true }, -- Ethereal Stall
	[250974] = { Fragile = true, Flair = true }, -- Akil'zon's Updraft
	[251633] = { Props = true }, -- Bursting Bounty Bundle
	[251903] = { Fragile = true, Flair = true, Props = true }, -- Potatoad Egg
	[252265] = { Fragile = true }, -- Hexed Potatoad Mucus
	[256552] = { Fragile = true, Incap = true }, -- Verdant Rutaani Seed
	[256881] = { Fragile = true }, -- Steward's Bauble
	[256893] = { Fragile = true }, -- Wretched Dredger's Brand
	[259084] = { Props = true }, -- Gift of the Cycle
	[259240] = { Flair = true, Props = true }, -- Sin'dorei Wine
	[259899] = { Fragile = true, Incap = true }, -- Ashen Horn of the Fallen Keeper
	[260170] = { Props = true }, -- Oathstone Fragment
	[262431] = { Props = true }, -- Bouncy Mushroom
	[263198] = { Props = true }, -- Valdekar's Special
	[263244] = { Props = true }, -- Enigmatic Fountain
	[264413] = { Fragile = true, Flair = true }, -- Dominating Victory
	[264805] = { Flair = true }, -- Brann-O-Vision 3000
	[267139] = { Incap = true }, -- Hungry Black Hole
	[267323] = { Incap = true }, -- Troll Scroll of Rainbow Roll
	[267456] = { Flair = true, Props = true }, -- Lil' Scoots' Pillow
	[268717] = { Fight = true }, -- Pango Plating
	[272287] = { Props = true, Incap = true }, -- Nap Mat
}