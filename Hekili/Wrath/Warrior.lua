setfenv( 1, select( 2, ... ).CompatEnv ) -- WoW 3.3.5a API layer (Compat.lua)
if UnitClassBase( 'player' ) ~= 'WARRIOR' then return end

local addon, ns = ...
local Hekili = _G.Hekili
local class, state = Hekili.Class, Hekili.State
local FindUnitDebuffByID = ns.FindUnitDebuffByID

local IsCurrentSpell = _G.IsCurrentSpell

local spec = Hekili:NewSpecialization( 1 )


local function rage_amount( isOffhand )
    local d
    if isOffhand then d = select( 3, UnitDamage( "player" ) ) * 0.7
    else d = UnitDamage( "player" ) * 0.7 end

    local c = ( state.level > 70 and 1.4139 or 1 ) * ( 0.0091107836 * ( state.level ^ 2 ) + 3.225598133 * state.level + 4.2652911 )
    local f = isOffhand and 1.75 or 3.5
    local s = isOffhand and ( select( 2, UnitAttackSpeed( "player" ) ) or 2.5 ) or UnitAttackSpeed( "player" )

    return min( ( 15 * d ) / ( 4 * c ) + ( f * s * 0.5 ), 15 * d / c ) * ( state.talent.endless_rage.enabled and 1.25 or 1 ) * ( state.buff.defensive_stance.up and 0.95 or 1 )
end

spec:RegisterResource( Enum.PowerType.Rage, {
    anger_management = {
        talent = "anger_management",

        last = function ()
            local app = state.buff.anger_management.applied
            local t = state.query_time

            return app + floor( t - app )
        end,

        interval = 3,
        value = 1
    },

    bloodrage = {
        aura = "bloodrage",

        last = function ()
            local app = state.buff.bloodrage.applied
            local t = state.query_time

            return app + floor( t - app )
        end,

        interval = 1,
        value = 1
    },

    second_wind = {
        aura = "second_wind",

        last = function ()
            local app = state.buff.second_wind.applied
            local t = state.query_time

            return app + floor( t - app )
        end,

        interval = 2,
        value = function() return talent.second_wind.rank * 2 end,
    },

    mainhand = {
        swing = "mainhand",

        last = function ()
            local swing = state.combat == 0 and state.now or state.swings.mainhand
            local t = state.query_time

            return swing + ( floor( ( t - swing ) / state.swings.mainhand_speed ) * state.swings.mainhand_speed )
        end,

        interval = "mainhand_speed",

        stop = function () return state.swings.mainhand == 0 end,
        value = function( now )
            return state.buff.heroic_strike.expires < now and state.buff.cleave.expires < now and rage_amount() or 0
        end,
    },

    offhand = {
        swing = "offhand",

        last = function ()
            local swing = state.combat == 0 and state.now or state.swings.offhand
            local t = state.query_time

            return swing + ( floor( ( t - swing ) / state.swings.offhand_speed ) * state.swings.offhand_speed )
        end,

        interval = "offhand_speed",

        stop = function () return state.swings.offhand == 0 end,
        value = function( now )
            return rage_amount( true ) or 0
        end,
    },
} )

-- Talents
spec:RegisterTalents( {
    anger_management                = {   137, 1, 12296 },
    anticipation                    = {   138, 5, 12297, 12750, 12751, 12752, 12753 },
    armored_to_the_teeth            = {  2250, 3, 61216, 61221, 61222 },
    bladestorm                      = {  1863, 1, 46924 },
    blood_craze                     = {   661, 3, 16487, 16489, 16492 },
    blood_frenzy                    = {  1664, 2, 29836, 29859 },
    bloodsurge                      = {  1866, 3, 46913, 46914, 46915 },
    bloodthirst                     = {   167, 1, 23881 },
    booming_voice                   = {   158, 2, 12321, 12835 },
    commanding_presence             = {   154, 5, 12318, 12857, 12858, 12860, 12861 },
    concussion_blow                 = {   152, 1, 12809 },
    critical_block                  = {  1893, 3, 47294, 47295, 47296 },
    cruelty                         = {   157, 5, 12320, 12852, 12853, 12855, 12856 },
    damage_shield                   = {  2246, 2, 58872, 58874 },
    death_wish                      = {   165, 1, 12292 },
    deep_wounds                     = {   121, 3, 12834, 12849, 12867 },
    deflection                      = {   130, 5, 16462, 16463, 16464, 16465, 16466 },
    devastate                       = {  1666, 1, 20243 },
    dual_wield_specialization       = {  1581, 5, 23584, 23585, 23586, 23587, 23588 },
    endless_rage                    = {  1661, 1, 29623 },
    enrage                          = {   155, 5, 12317, 13045, 13046, 13047, 13048 },
    flurry                          = {   156, 5, 12319, 12971, 12972, 12973, 12974 },
    focused_rage                    = {  1660, 3, 29787, 29790, 29792 },
    furious_attacks                 = {  1865, 2, 46910, 46911 },
    gag_order                       = {   149, 2, 12311, 12958 },
    heroic_fury                     = {  1868, 1, 60970 },
    impale                          = {   662, 2, 16493, 16494 },
    improved_berserker_rage         = {  1541, 2, 20500, 20501 },
    improved_berserker_stance       = {  1658, 5, 29759, 29760, 29761, 29762, 29763 },
    improved_bloodrage              = {   142, 2, 12301, 12818 },
    improved_charge                 = {   126, 2, 12285, 12697 },
    improved_cleave                 = {   166, 3, 12329, 12950, 20496 },
    improved_defensive_stance       = {  1652, 2, 29593, 29594 },
    improved_demoralizing_shout     = {   161, 5, 12324, 12876, 12877, 12878, 12879 },
    improved_disarm                 = {   151, 2, 12313, 12804 },
    improved_disciplines            = {   150, 2, 12312, 12803 },
    improved_execute                = {  1542, 2, 20502, 20503 },
    improved_hamstring              = {   129, 3, 12289, 12668, 23695 },
    improved_heroic_strike          = {   124, 3, 12282, 12663, 12664 },
    improved_intercept              = {  1543, 2, 29888, 29889 },
    improved_mortal_strike          = {  1824, 3, 35446, 35448, 35449 },
    improved_overpower              = {   131, 2, 12290, 12963 },
    improved_rend                   = {   127, 2, 12286, 12658 },
    improved_revenge                = {   147, 2, 12797, 12799 },
    improved_slam                   = {  2233, 2, 12862, 12330 },
    improved_spell_reflection       = {  2247, 2, 59088, 59089 },
    improved_thunder_clap           = {   141, 3, 12287, 12665, 12666 },
    improved_whirlwind              = {  1655, 2, 29721, 29776 },
    incite                          = {   144, 3, 50685, 50686, 50687 },
    intensify_rage                  = {  1864, 3, 46908, 46909, 56924 },
    iron_will                       = {   641, 3, 12300, 12959, 12960 },
    juggernaut                      = {  2283, 1, 64976 },
    last_stand                      = {   153, 1, 12975 },
    mace_specialization             = {   125, 5, 12284, 12701, 12702, 12703, 12704 },
    mortal_strike                   = {   135, 1, 12294 },
    onehanded_weapon_specialization = {   702, 5, 16538, 16539, 16540, 16541, 16542 },
    piercing_howl                   = {   160, 1, 12323 },
    poleaxe_specialization          = {   132, 5, 12700, 12781, 12783, 12784, 12785 },
    precision                       = {  1657, 3, 29590, 29591, 29592 },
    puncture                        = {   146, 3, 12308, 12810, 12811 },
    rampage                         = {  1659, 1, 29801 },
    safeguard                       = {  1870, 2, 46945, 46949 },
    second_wind                     = {  1663, 2, 29834, 29838 },
    shield_mastery                  = {  1654, 2, 29598, 29599 },
    shield_specialization           = {  1601, 5, 12298, 12724, 12725, 12726, 12727 },
    shockwave                       = {  1872, 1, 46968 },
    strength_of_arms                = {  1862, 2, 46865, 46866 },
    sudden_death                    = {  1662, 3, 29723, 29725, 29724 },
    sweeping_strikes                = {   133, 1, 12328 },
    sword_and_board                 = {  1871, 3, 46951, 46952, 46953 },
    sword_specialization            = {   123, 5, 12281, 12812, 12813, 12814, 12815 },
    tactical_mastery                = {   128, 3, 12295, 12676, 12677 },
    taste_for_blood                 = {  2232, 3, 56636, 56637, 56638 },
    titans_grip                     = {  1867, 1, 46917 },
    toughness                       = {   140, 5, 12299, 12761, 12762, 12763, 12764 },
    trauma                          = {  1859, 2, 46854, 46855 },
    twohanded_weapon_specialization = {   136, 3, 12163, 12711, 12712 },
    unbridled_wrath                 = {   159, 5, 12322, 12999, 13000, 13001, 13002 },
    unending_fury                   = {  2234, 5, 56927, 56929, 56930, 56931, 56932 },
    unrelenting_assault             = {  1860, 2, 46859, 46860 },
    vigilance                       = {   148, 1, 50720 },
    vitality                        = {  1653, 3, 29140, 29143, 29144 },
    warbringer                      = {  2236, 1, 57499 },
    weapon_mastery                  = {   134, 2, 20504, 20505 },
    wrecking_crew                   = {  2231, 5, 46867, 56611, 56612, 56613, 56614 },
} )


-- Auras
spec:RegisterAuras( {
    my_battle_shout = {
        duration = function() return 120 * ( 1 + talent.booming_voice.rank * 0.25 ) end,
        max_stack = 1,
        generate = function( t )
            for i, id in ipairs( class.auras.battle_shout.copy ) do
                local name, _, count, _, duration, expires, caster = FindUnitBuffByID( "player", id, "PLAYER" )

                if name then
                    t.name = name
                    t.count = 1
                    t.expires = expires
                    t.applied = expires - duration
                    t.caster = caster
                    return
                end
            end

            t.count = 0
            t.expires = 0
            t.applied = 0
            t.caster = "nobody"
        end,
    },
    anger_management = {
        id = 12296,
        duration = 3600,
        tick_time = 3,
        max_stack = 1,
    },
    battle_stance = { -- TODO: Check Aura (https://wowhead.com/wotlk/spell=2457)
        id = 2457,
        duration = 3600,
        max_stack = 1,
    },
    -- Immune to Fear, Sap and Incapacitate effects.  Generating extra rage when taking damage.
    berserker_rage = {
        id = 18499,
        duration = 10,
        max_stack = 1,
    },
    berserker_stance = { -- TODO: Check Aura (https://wowhead.com/wotlk/spell=2458)
        id = 2458,
        duration = 3600,
        max_stack = 1,
    },
    -- You cannot be stopped and perform a Whirlwind every $t1 sec.  No other abilities can be used.
    bladestorm = {
        id = 46924,
        duration = 6,
        tick_time = 1,
        max_stack = 1,
    },
    -- Regenerates $o1% of your total Health over $d.
    blood_craze = {
        id = 16491,
        duration = 6,
        tick_time = 1,
        max_stack = 1,
        copy = { 16491, 16490, 16488 },
    },
    -- Increases physical damage taken by $s1%.
    blood_frenzy = {
        id = 30070,
        duration = 3600,
        max_stack = 1,
        copy = { 30069, 30070 },
    },
    -- Generating $/10;s1 Rage per second.
    bloodrage = {
        id = 29131,
        duration = 10,
        tick_time = 1,
        max_stack = 1,
    },
    -- Taunted.
    challenging_shout = {
        id = 1161,
        duration = 6,
        max_stack = 1,
    },
    -- Stunned.
    charge_stun = {
        id = 7922,
        duration = 1.5,
        max_stack = 1,
    },
    cleave = {
        duration = function () return swings.mainhand_speed end,
        max_stack = 1,
    },
    my_commanding_shout = {
        duration = function() return 120 * ( 1 + talent.booming_voice.rank * 0.25 ) end,
        max_stack = 1,
        generate = function( t )
            for i, id in ipairs( class.auras.commanding_shout.copy ) do
                local name, _, count, _, duration, expires, caster = FindUnitBuffByID( "player", id, "PLAYER" )

                if name then
                    t.name = name
                    t.count = 1
                    t.expires = expires
                    t.applied = expires - duration
                    t.caster = caster
                    return
                end
            end

            t.count = 0
            t.expires = 0
            t.applied = 0
            t.caster = "nobody"
        end,
    },
    -- Stunned.
    concussion_blow = {
        id = 12809,
        duration = 5,
        max_stack = 1,
    },
    -- Dazed.
    dazed = {
        id = 29703,
        duration = 6,
        max_stack = 1,
    },
    -- Increases physical damage by $s1%.  Increases all damage taken by $s3%.
    death_wish = {
        id = 12292,
        duration = 30,
        max_stack = 1,
    },
    defensive_stance = {
        id = 71,
        duration = 3600,
        max_stack = 1,
    },
    deep_wound = {
        id = 43104,
        duration = 12,
        max_stack = 1,
    },
    -- Disarmed!
    disarm = {
        id = 676,
        duration = function() return 10 + talent.improved_disarm.rank end,
        max_stack = 1,
    },
    -- Physical damage increased by $s1%.
    enrage = {
        id = 57522,
        duration = 12,
        max_stack = 1,
        copy = { 12880, 14201, 14202, 14203, 14204, 57514, 57516, 57518, 57519, 57520, 57521, 57522 },
    },
    -- Regenerates $s1% of your total health every $t1 sec.
    enraged_regeneration = {
        id = 55694,
        duration = 10,
        tick_time = 1,
        max_stack = 1,
    },
    -- Attack speed increased by $s1%.
    flurry = {
        id = 12970,
        duration = 15,
        max_stack = 1,
        copy = { 12966, 12967, 12968, 12969, 12970, 16257, 16277, 16278, 16279, 16280 },
    },
    -- All healing reduced by $s1%.
    furious_attacks = {
        id = 56112,
        duration = 10,
        max_stack = 2,
    },
    -- Glyph.
    glyph_of_revenge = {
        id = 58363,
        duration = 10,
        max_stack = 1,
    },
    -- Movement slowed by $s1%.
    hamstring = {
        id = 1715,
        duration = 15,
        max_stack = 1,
    },
    heroic_strike = {
        duration = function () return swings.mainhand_speed end,
        max_stack = 1,
    },
    -- Immobilized.
    improved_hamstring = {
        id = 23694,
        duration = 5,
        max_stack = 1,
        copy = { 12668, 12289 },
    },
    -- Stunned.
    intercept_stun = {
        id = 25274,
        duration = 3,
        max_stack = 1,
        copy = { 20253, 20614, 20615, 25273, 25274, 30153, 30195, 30197, 47995, 58747, 67573 },
    },
    -- The next melee or ranged attack made against you will be made against the intervening warrior instead.
    intervene = {
        id = 3411,
        duration = 10,
        max_stack = 1,
    },
    -- Cowering in fear.
    intimidating_shout = {
        id = 20511,
        duration = 8,
        max_stack = 1,
        copy = { 20511, 5246 },
    },
    -- Your next Slam or Mortal Strike has an additional $65156s1% chance to critically hit.
    juggernaut = {
        id = 65156,
        duration = 10,
        max_stack = 1,
    },
    last_stand = {
        id = 12976,
        duration = 20,
        max_stack = 1,
    },
    -- Taunted.
    mocking_blow = {
        id = 694,
        duration = 6,
        max_stack = 1,
        copy = { 694, 7400, 7402, 20559, 20560, 25266 },
    },
    -- Healing effects reduced by $s1%.
    mortal_strike = {
        id = 12294,
        duration = 10,
        max_stack = 1,
        copy = { 12294, 21551, 21552, 21553, 25248, 27580, 30330, 47485, 47486, 65926, 71552 },
    },
    -- Allows the use of Overpower.
    overpower_ready = {
        id = 68051,
        duration = 6,
        max_stack = 1,
    },
    -- Dazed.
    piercing_howl = {
        id = 12323,
        duration = 6,
        max_stack = 1,
    },
    -- Special ability attacks have an additional $s1% chance to critically hit but all damage taken is increased by $s2%.
    recklessness = {
        id = 1719,
        duration = function() return 15 end,
        max_stack = 1,
    },
    -- Bleeding for $s1 plus a percentage of weapon damage every $t1 seconds.  If used while the victim is above $s2% health, Rend does $s3% more damage.
    rend = {
        id = 47465,
        duration = function() return glyph.rending.enabled and 21 or 27 end,
        tick_time = 3,
        max_stack = 1,
        copy = { 772, 6546, 6547, 6548, 11572, 11573, 11574, 25208, 46845, 47465 },
    },
    -- Counterattacking all melee attacks.
    retaliation = {
        id = 20230,
        duration = function() return 15 end,
        max_stack = 1,
    },
    revenge_stun = {
        id = 12798,
        duration = 3,
        max_stack = 1,
    },
    revenge_usable = {
        duration = 5,
        max_stack = 1,
    },
    -- All damage taken reduced by $s1%.
    safeguard = {
        id = 46947,
        duration = 6,
        max_stack = 1,
        copy = { 46946, 46947 },
    },
    second_wind = {
        id = 29842,
        duration = 3600,
        max_stack = 1,
    },
    shield_bash_silenced = {
        id = 18498,
        duration = 3,
        max_stack = 1,
    },
    -- Block chance and block value increased by $s1%.
    shield_block = {
        id = 2565,
        duration = function() return talent.improved_shield_block.enabled and 6 or 5 end,
        max_stack = 1,
    },
    -- All damage taken reduced by $s1%.
    shield_wall = {
        id = 871,
        duration = function() return 10 + ( talent.improved_shield_wall.rank == 2 and 5 or talent.improved_shield_wall.rank == 1 and 2 or 0 ) end,
        max_stack = 1,
    },
    -- Stunned.
    shockwave = {
        id = 46968,
        duration = 4,
        max_stack = 1,
    },
    -- Silenced.
    silenced_gag_order = {
        id = 18498,
        duration = 3,
        max_stack = 1,
    },
    -- Your next Slam is instant.
    slam = {
        id = 46916,
        duration = 5,
        max_stack = 1,
        copy = "bloodsurge"
    },
    -- Reflects the next spell cast on you.
    spell_reflection = {
        id = 23920,
        duration = 5,
        max_stack = 1,
    },
    -- You may use Execute regardless of target's health.
    sudden_death = {
        id = 52437,
        duration = 10,
        max_stack = 1,
    },
    -- Your next $n melee attacks strike an additional nearby opponent.
    sweeping_strikes = {
        id = 12328,
        duration = 30,
        max_stack = 5,
    },
    -- Shield Slam rage cost reduced by $s1%.
    sword_and_board = {
        id = 50227,
        duration = 5,
        max_stack = 1,
    },
    -- Allows the use of Overpower.
    taste_for_blood = {
        id = 60503,
        duration = 9,
        max_stack = 1,
    },
    taste_for_blood_prediction = {
        duration = 6,
        max_stack = 1,
    },
    -- Taunted.
    taunt = {
        id = 355,
        duration = 3,
        max_stack = 1,
    },
    -- Attack speed reduced by $s2%.
    thunder_clap = {
        id = 47502,
        duration = 30,
        max_stack = 1,
        shared = "target",
        copy = { 6343, 8198, 8204, 8205, 11580, 11581, 13532, 25264, 47501, 47502 },
    },
    -- Bleed effects cause an additional $s1% damage.
    trauma = {
        id = 46857,
        duration = 60,
        max_stack = 1,
        copy = { 46856, 46857 },
    },
    victory_rush = {
        duration = 25,
        max_stack = 1,
    },
    -- Damage taken reduced by $s1% and $s3% of all threat transferred to warrior.
    vigilance = {
        id = 50720,
        duration = 1800,
        max_stack = 1,
        no_ticks = true,
        friendly = true,
        dot = "buff",
    },

    -- Aliases / polybuffs.
    stance = {
        alias = { "battle_stance", "defensive_stance", "berserker_stance" },
        aliasMode = "first",
        aliasType = "buff",
    },
    shout = {
        alias = { "my_battle_shout", "my_commanding_shout" },
        aliasMode = "first",
        aliasType = "buff"
    }
} )


-- Glyphs
spec:RegisterGlyphs( {
    [12297] = "anticipation",
    [12320] = "cruelty",
    [58365] = "barbaric_insults",
    [58095] = "battle",
    [63324] = "bladestorm",
    [58375] = "blocking",
    [58096] = "bloodrage",
    [58369] = "bloodthirst",
    [58097] = "charge",
    [58366] = "cleaving",
    [68164] = "command",
    [58388] = "devastate",
    [58104] = "enduring_victory",
    [63327] = "enraged_regeneration",
    [58367] = "execution",
    [58372] = "hamstring",
    [58357] = "heroic_strike",
    [58377] = "intervene",
    [58376] = "last_stand",
    [58099] = "mocking_blow",
    [58368] = "mortal_strike",
    [58386] = "overpower",
    [58355] = "rapid_charge",
    [58385] = "rending",
    [58356] = "resonating_power",
    [58364] = "revenge",
    [63329] = "shield_wall",
    [63325] = "shockwave",
    [63328] = "spell_reflection",
    [58387] = "sunder_armor",
    [58384] = "sweeping_strikes",
    [58353] = "taunt",
    [58098] = "thunder_clap",
    [58382] = "victory_rush",
    [63326] = "vigilance",
    [58370] = "whirlwind",
} )


-- Gear Sets
spec:RegisterGear( "tier7", 40525, 40528, 40529, 40527, 40530, 43739, 43744, 43746, 43741, 43748, 39606, 39605, 39607, 39609, 39608 )
-- Prot
spec:RegisterGear( "tier10prot", 50846, 50847, 50848, 50849, 50850, 51215, 51216, 51217, 51218, 51219, 51220, 51221, 51222, 51223, 51224)

local enemy_revenge_trigger = 0
local enemy_dodged = 0

local misses = {
    DODGE = true,
    PARRY = true,
    BLOCK = true
}

-- Combat log handlers
local attack_events = {
    SPELL_CAST_SUCCESS = true
}

local application_events = {
    SPELL_AURA_APPLIED      = true,
    SPELL_AURA_APPLIED_DOSE = true,
    SPELL_AURA_REFRESH      = true,
}

local removal_events = {
    SPELL_AURA_REMOVED      = true,
    SPELL_AURA_BROKEN       = true,
    SPELL_AURA_BROKEN_SPELL = true,
}

local death_events = {
    UNIT_DIED               = true,
    UNIT_DESTROYED          = true,
    UNIT_DISSIPATES         = true,
    PARTY_KILL              = true,
    SPELL_INSTAKILL         = true,
}

local tick_events = {
    SPELL_PERIODIC_DAMAGE   = true
}

local rend_tracker = {
    buffer = 0.5,
    tfb = {
        lastApplied = 0,
        lastRemoved = 0,
        next = 0
    },
    target = {}
}

spec:RegisterEvent( "COMBAT_LOG_EVENT_UNFILTERED", function()
    local _, subtype, _,  sourceGUID, sourceName, _, _, destGUID, destName, destFlags, _, actionType, _, _, _, _, _, critical = CombatLogGetCurrentEventInfo()

    if sourceGUID == state.GUID and subtype:match( "_MISSED$" ) and ( actionType == "DODGE" or state.glyph.overpower.enabled and actionType == "PARRY" ) then
        enemy_dodged = GetTime()
    elseif destGUID == state.GUID and subtype:match( "_MISSED$" ) and misses[ actionType ] then
        enemy_revenge_trigger = GetTime()
    end

    if sourceGUID == state.GUID then
        local is_rend = state.class.auras[actionType] and state.class.auras[actionType].id == 47465
        if attack_events[subtype] then
        end

        if application_events[subtype] then

            if is_rend then
                ApplyRend(destGUID, GetTime())
            end
            if actionType == 60503 then
                ApplyTFB(GetTime())
            end
        end

        if tick_events[subtype] then
        end

        if removal_events[subtype] then
            if is_rend then
                RemoveRend(destGUID)
            end
        end

        if death_events[subtype] then
            if is_rend then
                RemoveRend(destGUID)
            end
        end
    end
end )

function ApplyRend(destGUID, time)
    if not rend_tracker.target[destGUID] then
        rend_tracker.target[destGUID] = {
            ticks = {}
        }
    else
        RemoveRend(destGUID)
    end
    for i=time+3,time+state.debuff.rend.duration,state.debuff.rend.tick_time do
        rend_tracker.target[destGUID].ticks[tostring(i)] = i
    end
    AssessNextTFB()
end
function RemoveRend(destGUID, time)
    if not rend_tracker.target[destGUID] then
        return
    end
    if not time then
        table.wipe(rend_tracker.target[destGUID].ticks)
    else
        time = time - 3
        for i,v in pairs(rend_tracker.target[destGUID].ticks) do
            if v <= time then
                rend_tracker.target[destGUID].ticks[i] = nil
            end
        end
    end
end
function ApplyTFB(time)
    rend_tracker.tfb.lastApplied = time
    AssessNextTFB()
end
function AssessNextTFB()
    rend_tracker.tfb.next = GetNextTFB(GetTime(), rend_tracker.tfb.lastApplied)
end
function GetNextTFB(time, lastApplied)
    if not time then
        return
    end

    local next_possible_tfb = ((lastApplied or 0) == 0 and time) or (lastApplied + 6)
    local next_prediction = 0
    for i,v in pairs(rend_tracker.target) do
        for i2,v2 in pairs(rend_tracker.target[i].ticks) do
            local tick_after_next_possible = tonumber(v2) + rend_tracker.buffer >= tonumber(next_possible_tfb)
            local lowest_match = next_prediction == 0 or tonumber(v2) <= tonumber(next_prediction)
            if tick_after_next_possible and lowest_match then
                next_prediction = v2
            end
        end
    end

    return next_prediction
end

local avg_rage_amount = rage_amount()+rage_amount(true)
spec:RegisterStateExpr("rage_gain", function()
    return avg_rage_amount+(buff.bloodrage.up and 1 or 0)
end)

spec:RegisterStateExpr("rend_tracker", function()
    return rend_tracker
end)

spec:RegisterStateExpr("next_tfb", function()
    return rend_tracker.tfb.next
end)


spec:RegisterStateFunction( "swap_stance", function( stance )
    removeBuff( "battle_stance" )
    removeBuff( "defensive_stance" )
    removeBuff( "berserker_stance" )

    local swap = rage.current - ( ( IsSpellKnown( 12678 ) and 10 or 0 ) + 5 * talent.tactical_mastery.rank )
    if swap > 0 then
        spend( swap, "rage" )
    end

    if stance then applyBuff( stance )
    else applyBuff( "stance" ) end
end )


local finish_heroic_strike = setfenv( function()
    spend( 15, "rage" )
end, state )

spec:RegisterStateFunction( "start_heroic_strike", function()
    applyBuff( "heroic_strike", swings.time_to_next_mainhand )
    state:QueueAuraExpiration( "heroic_strike", finish_heroic_strike, buff.heroic_strike.expires )
end )


local finish_cleave = setfenv( function()
    spend( 20, "rage" )
end, state )

spec:RegisterStateFunction( "start_cleave", function()
    applyBuff( "cleave", swings.time_to_next_mainhand )
    state:QueueAuraExpiration( "cleave", finish_cleave, buff.cleave.expires )
end )


local apply_tfb = setfenv( function()
    applyBuff("taste_for_blood")
end, state )

spec:RegisterStateFunction( "start_tfb_prediction", function(time_to_tfb)
    applyBuff("taste_for_blood_prediction", time_to_tfb)
    state:QueueAuraExpiration( "taste_for_blood_prediction", apply_tfb, buff.taste_for_blood_prediction.expires )
end )


local shout_spell_assigned = false
local main_gcd_spell_assigned = false
spec:RegisterHook( "reset_precast", function()
    if not main_gcd_spell_assigned then
        class.abilityList.main_gcd_spell = "|cff00ccff[Main GCD]|r"
        class.abilities.main_gcd_spell = class.abilities[ settings.main_gcd_spell or "slam" ]
        main_gcd_spell_assigned = true
    end
    if not shout_spell_assigned then
        class.abilityList.shout_spell = "|cff00ccff[Assigned Shout]|r"
        class.abilities.shout_spell = class.abilities[ settings.shout_spell or "commanding_shout" ]
        shout_spell_assigned = true
    end

    local form = GetShapeshiftForm()
    if form == 1 then applyBuff( "battle_stance" )
    elseif form == 2 then applyBuff( "defensive_stance" )
    elseif form == 3 then applyBuff( "berserker_stance" )
    else removeBuff( "stance" ) end

    if IsCurrentSpell( class.abilities.heroic_strike.id ) then
        start_heroic_strike()
        Hekili:Debug( "Starting Heroic Strike, next swing in %.2f...", buff.heroic_strike.remains )
    end

    if IsCurrentSpell( class.abilities.cleave.id ) then
        start_cleave()
        Hekili:Debug( "Starting Cleave, next swing in %.2f...", buff.cleave.remains )
    end

    if now == query_time then
        if IsUsableSpell( class.abilities.overpower.id ) then
            if enemy_dodged > 0 and now - enemy_dodged < 6 then
                applyBuff( "overpower_ready", enemy_dodged + 5 - now )
            else
                applyBuff( "overpower_ready" )
            end
        end
        if IsUsableSpell( class.abilities.revenge.id ) then
            if enemy_revenge_trigger > 0 and now - enemy_revenge_trigger < 5 then
                applyBuff( "revenge_usable", enemy_revenge_trigger + 5 - now )
            else
                applyBuff( "revenge_usable" )
            end
        end
        if IsUsableSpell( class.abilities.victory_rush.id ) then
            applyBuff( "victory_rush" )
        end

        if settings.predict_tfb and talent.taste_for_blood.rank == 3 and rend_tracker.tfb.next > 0 then
            local time_to_tfb = max(rend_tracker.tfb.next - now, 0)
            if (time_to_tfb > 0) then
                start_tfb_prediction(time_to_tfb)
            end
        end
    end
end )


-- Abilities
spec:RegisterAbilities( {
    -- The warrior shouts, increasing attack power of all raid and party members within 30 yards by 550.  Lasts 2 min.
    battle_shout = {
        id = 47436,
        cast = 0,
        cooldown = 0,
        gcd = "spell",

        spend = function() return 10 - talent.focused_rage.rank end,
        spendType = "rage",

        startsCombat = false,
        texture = 132333,

        usable = function()
            if talent.commanding_presence.rank < 5 then return not (buff.blessing_of_might.up or buff.greater_blessing_of_might.up) , "BoM might be skilled, can't overbuff" end
            return (buff.blessing_of_might.remains + buff.greater_blessing_of_might.remains) <= buff.battle_shout.duration, "BoM duration currently greater battle_shout duration"
        end,


        handler = function( rank )
            if buff.my_commanding_shout.up then
                removeBuff( "commanding_shout" )
                removeBuff( "my_commanding_shout" )
                removeBuff( "shout" )
            end
            applyBuff( "battle_shout" )
            applyBuff( "my_battle_shout" )
            applyBuff( "shout" )
        end,

        copy = { 6673, 2048, 25289, 11551, 11550, 11549, 6192, 5242 }
    },


    -- A balanced combat stance that increases the armor penetration of all of your attacks by 10%.
    battle_stance = {
        id = 2457,
        cast = 0,
        cooldown = 1,
        gcd = "off",

        spend = 0,
        spendType = "rage",

        startsCombat = false,
        texture = 132349,

        nobuff = "battle_stance",

        timeToReady = function () return max(cooldown.berserker_stance.remains, cooldown.battle_stance.remains, cooldown.defensive_stance.remains) end,

        handler = function()
            swap_stance( "battle_stance" )
        end
    },


    -- The warrior enters a berserker rage, removing and granting immunity to Fear, Sap and Incapacitate effects and generating extra rage when taking damage.  Lasts 10 sec.
    berserker_rage = {
        id = 18499,
        cast = 0,
        cooldown = function() return 30 * ( 1 - 0.11 * talent.intensify_rage.rank ) end,
        gcd = "spell",

        spend = 0,
        spendType = "rage",

        startsCombat = false,
        texture = 136009,

        buff = "berserker_stance",

        handler = function()
            applyBuff( "berserker_rage" )
            if talent.improved_berserker_rage.enabled then
                gain( 10 * talent.improved_berserker_rage.rank, "rage" )
            end
        end
    },


    -- An aggressive stance.  Critical hit chance is increased by 3% and all damage taken is increased by 5%.
    berserker_stance = {
        id = 2458,
        cast = 0,
        cooldown = 1,
        gcd = "off",

        spend = 0,
        spendType = "rage",

        startsCombat = false,
        texture = 132275,

        nobuff = "berserker_stance",

        timeToReady = function () return max(cooldown.berserker_stance.remains, cooldown.battle_stance.remains, cooldown.defensive_stance.remains) end,

        handler = function()
            swap_stance( "berserker_stance" )
        end
    },


    -- Instantly Whirlwind up to 4 nearby targets and for the next 6 sec you will perform a whirlwind attack every 1 sec.  While under the effects of Bladestorm, you can move but cannot perform any other abilities but you do not feel pity or remorse or fear and you cannot be stopped unless killed.
    bladestorm = {
        id = 46924,
        cast = 0,
        cooldown = function() return glyph.bladestorm.enabled and 75 or 90 end,
        gcd = "spell",

        spend = 25,
        spendType = "rage",

        talent = "bladestorm",
        startsCombat = true,
        texture = 236303,

        toggle = "cooldowns",

        handler = function ()
            applyBuff( "bladestorm" )
            setCooldown( "global_cooldown", 6 )
        end,
    },


    -- Generates 20 rage at the cost of health, and then generates an additional 10 rage over 10 sec.
    bloodrage = {
        id = 2687,
        cast = 0,
        cooldown = function() return 60 * ( 1 - 0.11 * talent.intensify_rage.rank ) end,
        gcd = "off",

        spend = function() return glyph.bloodrage.enabled and 0 or 1299 end,
        spendType = "health",

        startsCombat = false,
        texture = 132277,

        toggle = "cooldowns",

        handler = function()
            gain( 20 * ( 1 + 0.25 * talent.improved_bloodrage.rank ), "rage" )
            applyBuff( "bloodrage" )
        end
    },


    -- Instantly attack the target causing 1092 damage.  In addition, the next 3 successful melee attacks will restore 1% of max health.  This effect lasts 8 sec.  Damage is based on your attack power.
    bloodthirst = {
        id = 23881,
        cast = 0,
        cooldown = 4,
        gcd = "spell",

        spend = 20,
        spendType = "rage",

        talent = "bloodthirst",
        startsCombat = true,
        texture = 136012,

        handler = function( rank )
            applyBuff( "bloodthirst", nil, 5 )
            -- TODO: if glyph.bloodthirst.enabled then [double health gain] end
        end,
    },


    -- Forces all enemies within 10 yards to focus attacks on you for 6 sec.
    challenging_shout = {
        id = 1161,
        cast = 0,
        cooldown = 180,
        gcd = "spell",

        spend = function() return 5 - talent.focused_rage.rank end,
        spendType = "rage",

        startsCombat = true,
        texture = 132091,

        toggle = "defensives",

        handler = function()
            applyDebuff( "target", "challenging_shout" )
        end
    },


    -- Charge an enemy, generate 15 rage, and stun it for 1.50 sec.  Cannot be used in combat.
    charge = {
        id = 11578,
        cast = 0,
        cooldown = function() return 15 * ( glyph.rapid_charge.enabled and 0.93 or 1 ) end,
        gcd = "off",

        spend = function() return -15 - 5 * talent.improved_charge.rank + ( talent.juggernaut.enabled and 5 or 0 ) end,
        spendType = "rage",

        startsCombat = true,
        texture = 132337,

        buff = function ()
            if talent.warbringer.enabled then return end
            return "battle_stance"
        end,
        usable = function()
            if talent.juggernaut.enabled then return target.minR > 7, "target must be outside your deadzone" end
            return (talent.warbringer.enabled or not combat) and target.minR > 7, "cannot be in combat; target must be outside your deadzone"
        end,

        handler = function( rank )
            setDistance( 7 )
            if not target.is_boss then applyDebuff( "target", "charge_stun" ) end
            applyBuff( "juggernaut" )
        end,
    },

    -- On next attack...
    cleave = {
        id = 47520,
        cast = 0,
        cooldown = 0,
        gcd = "off",

        spend = function() return 20 - talent.focused_rage.rank end,
        spendType = "rage",

        startsCombat = true,
        texture = 132338,

        nobuff = "cleave",

        usable = function()
            return (not buff.heroic_strike.up) and (not buff.cleave.up)
        end,

        handler = function( rank )
            gain( 20 - talent.focused_rage.rank, "rage" )
            start_cleave()
        end,

        copy = { 845, 7369, 11608, 11609, 20569, 25231 }
    },


    -- Increases maximum health of all party and raid members within 30 yards by 2255.  Lasts 2 min.
    commanding_shout = {
        id = 47440,
        cast = 0,
        cooldown = 0,
        gcd = "spell",

        spend = function() return 10 - talent.focused_rage.rank end,
        spendType = "rage",

        startsCombat = false,
        texture = 132351,

        handler = function()
            if buff.my_commanding_shout.up then
                removeBuff( "battle_shout" )
                removeBuff( "my_battle_shout" )
                removeBuff( "shout" )
            end
            applyBuff( "commanding_shout" )
            applyBuff( "my_commanding_shout" )
            applyBuff( "shout" )
        end
    },


    -- Stuns the opponent for 5 sec and deals 830 damage (based on attack power).
    concussion_blow = {
        id = 12809,
        cast = 0,
        cooldown = 30,
        gcd = "spell",

        spend = function() return 15 - talent.focused_rage.rank end,
        spendType = "rage",

        talent = "concussion_blow",
        startsCombat = true,
        texture = 132325,

        handler = function()
            applyDebuff( "target", "concussion_blow" )
        end
    },


    -- When activated you become enraged, increasing your physical damage by 20% but increasing all damage taken by 5%.  Lasts 30 sec.
    death_wish = {
        id = 12292,
        cast = 0,
        cooldown = function() return 180 * ( 1 - 0.11 * talent.intensify_rage.rank ) end,
        gcd = "spell",

        spend = 10,
        spendType = "rage",

        talent = "death_wish",
        startsCombat = true,
        texture = 136146,

        toggle = "cooldowns",

        handler = function ()
            applyBuff( "death_wish" )
            applyBuff( "enrage" )
        end,
    },


    -- A defensive combat stance.  Decreases damage taken by 10% and damage caused by 5%.  Increases threat generated.
    defensive_stance = {
        id = 71,
        cast = 0,
        cooldown = 1,
        gcd = "off",

        spend = 0,
        spendType = "rage",

        startsCombat = false,
        texture = 132341,

        nobuff = "defensive_stance",

        timeToReady = function () return max(cooldown.berserker_stance.remains, cooldown.battle_stance.remains, cooldown.defensive_stance.remains) end,

        handler = function()
            swap_stance( "defensive_stance" )
        end
    },


    -- Reduces the melee attack power of all enemies within 10 yards by 411 for 30 sec.
    demoralizing_shout = {
        id = 47437,
        cast = 0,
        cooldown = 0,
        gcd = "spell",

        spend = 10,
        spendType = "rage",

        startsCombat = true,
        texture = 132366,

        handler = function( rank )
            applyDebuff( "target", "demoralizing_shout" )
            active_dot.demoralizing_shout = active_enemies
        end,
    },


    -- Sunder the target's armor causing the Sunder Armor effect.  In addition, causes 120% of weapon damage plus 58 for each application of Sunder Armor on the target.  The Sunder Armor effect can stack up to 5 times.
    devastate = {
        id = 20243,
        cast = 0,
        cooldown = 0,
        gcd = "spell",

        spend = function() return 15 - talent.focused_rage.rank - talent.puncture.rank end,
        spendType = "rage",

        talent = "devastate",
        startsCombat = true,
        texture = 135291,

        handler = function( rank )
            applyDebuff( "target", "sunder_armor", nil, min( 5, debuff.sunder_armor.stack + ( glyph.devastate.enabled and 2 or 1 ) ) )
        end,
    },


    -- Disarm the enemy's main hand and ranged weapons for 10 sec.
    disarm = {
        id = 676,
        cast = 0,
        cooldown = function() return 60 - 10 * talent.improved_disarm.rank end,
        gcd = "spell",

        spend = 15,
        spendType = "rage",

        startsCombat = true,
        texture = 132343,

        toggle = "cooldowns",

        buff = "defensive_stance",

        handler = function ()
            applyDebuff( "target", "disarm" )
        end,
    },


    -- You regenerate 30% of your total health over 10 sec.  This ability requires an Enrage effect, consumes all Enrage effects and prevents any from affecting you for the full duration.
    enraged_regeneration = {
        id = 55694,
        cast = 0,
        cooldown = 180,
        gcd = "spell",

        spend = 15,
        spendType = "rage",

        startsCombat = false,
        texture = 132345,

        toggle = "cooldowns",
        buff = "enrage",

        handler = function ()
            removeBuff( "enrage" )
            applyBuff( "enraged_regeneration" )
        end,
    },


    -- Attempt to finish off a wounded foe, causing 1892 damage and converting each extra point of rage into 38 additional damage (up to a maximum cost of 30 rage).  Only usable on enemies that have less than 20% health.
    execute = {
        id = 47471,
        cast = 0,
        cooldown = 0,
        gcd = "spell",

        spend = function()
            return ( talent.improved_execute.rank == 2 and 10 or talent.improved_execute.rank == 1 and 13 or 15 ) - talent.focused_rage.rank
        end,
        spendType = "rage",

        startsCombat = true,
        texture = 135358,

        usable = function() return buff.sudden_death.up or target.health.pct < 20, "requires sudden_death or target health under 20 percent" end,

        handler = function( rank )
            removeBuff( "sudden_death" )
            spend( min( 30 - action.execute.spend, rage.current ), "rage" )
            if rage.current < ( 3.33 * talent.sudden_death.rank ) then
                gain( 3.33 * talent.sudden_death.rank - rage.current, "rage" )
            end
        end,
    },


    -- Maims the enemy, reducing movement speed by 50% for 15 sec.
    hamstring = {
        id = 1715,
        cast = 0,
        cooldown = 0,
        gcd = "spell",

        spend = function() return 10 - talent.focused_rage.rank end,
        spendType = "rage",

        startsCombat = true,
        texture = 132316,

        nobuff = "defensive_stance",

        handler = function( rank )
            applyDebuff( "target", "hamstring" )
        end,
    },


    -- Removes any Immobilization effects and refreshes the cooldown of your Intercept ability.
    heroic_fury = {
        id = 60970,
        cast = 0,
        cooldown = 45,
        gcd = "spell",

        spend = 0,
        spendType = "rage",

        talent = "heroic_fury",
        startsCombat = false,
        texture = 236171,

        handler = function ()
            setCooldown( "intercept", 0 )
        end,
    },


    -- On next attack...
    heroic_strike = {
        id = 47450,
        cast = 0,
        cooldown = 0,
        gcd = "off",

        spend = function()
            if buff.glyph_of_revenge.up then return 0 end
            return 15 - talent.focused_rage.rank - talent.improved_heroic_strike.rank
        end,

        spendType = "rage",

        startsCombat = true,
        texture = 132282,

        nobuff = "heroic_strike",

        usable = function()
            return (not buff.heroic_strike.up) and (not buff.cleave.up)
        end,

        handler = function( rank )
            gain( 15 - talent.focused_rage.rank - talent.improved_heroic_strike.rank, "rage" )
            start_heroic_strike()
        end,

        copy = { 78, 284, 285, 1608, 11564, 11565, 11566, 11567, 25286, 29707, 30324 }
    },


    -- Throws your weapon at the enemy causing 1104 damage (based on attack power).  This ability causes high threat.
    heroic_throw = {
        id = 57755,
        cast = 0,
        cooldown = 60,
        gcd = "spell",

        spend = 0,
        spendType = "rage",

        startsCombat = true,
        texture = 132453,

        toggle = "cooldowns",

        handler = function ()
            if talent.gag_order.rank == 2 then
                applyDebuff( "target", "silenced_gag_order" )
                interrupt()
            end
        end,
    },


    -- Charge an enemy, causing 262 damage (based on attack power) and stunning it for 3 sec.
    intercept = {
        id = 20252,
        cast = 0,
        cooldown = function() return 30 - 5 * talent.improved_intercept.rank end,
        gcd = "off",

        spend = function() return 10 - talent.focused_rage.rank end,
        spendType = "rage",

        startsCombat = true,
        texture = 132307,

        buff = function ()
            if talent.warbringer.enabled then return end
            return "berserker_stance"
        end,

        handler = function( rank )
            setDistance( 7 )
            applyDebuff( "target", "intercept_stun" )
        end,
    },


    -- Run at high speed towards a party member, intercepting the next melee or ranged attack made against them as well as reducing their total threat by 10%.
    intervene = {
        id = 3411,
        cast = 0,
        cooldown = 30,
        gcd = "off",

        spend = 10,
        spendType = "rage",

        startsCombat = false,
        texture = 132365,

        buff = function ()
            if talent.warbringer.enabled then return end
            return "defensive_stance"
        end,

        handler = function()
            applyBuff( "intervene" )
        end
    },


    -- The warrior shouts, causing up to 5 enemies within 8 yards to cower in fear.  The targeted enemy will be unable to move while cowering.  Lasts 8 sec.
    intimidating_shout = {
        id = 5246,
        cast = 0,
        cooldown = 120,
        gcd = "spell",

        spend = function() return 25 - talent.focused_rage.rank end,
        spendType = "rage",

        startsCombat = true,
        texture = 132154,

        toggle = "cooldowns",

        handler = function()
            applyDebuff( "target", "intimidating_shout" )
        end
    },


    -- When activated, this ability temporarily grants you 30% of your maximum health for 20 sec.  After the effect expires, the health is lost.
    last_stand = {
        id = 12975,
        cast = 0,
        cooldown = function() return glyph.last_stand.enabled and 120 or 180 end,
        gcd = "off",

        talent = "last_stand",
        startsCombat = false,
        texture = 135871,

        toggle = "defensives",

        handler = function()
            applyBuff( "last_stand" )
            health.max = health.max * 1.2
            gain( health.current * 0.2, "health" )
        end
    },


    -- A mocking attack that causes a moderate amount of threat and forces the target to focus attacks on you for 6 sec.  If the target is tauntable, also deals weapon damage.
    mocking_blow = {
        id = 694,
        cast = 0,
        cooldown = 60,
        gcd = "spell",

        spend = function() return 10 - talent.focused_rage.rank end,
        spendType = "rage",

        startsCombat = true,
        texture = 132350,

        toggle = "cooldowns",

        buff = "battle_stance",

        handler = function( rank )
            applyDebuff( "target", "mocking_blow" )
        end,
    },


    -- A vicious strike that deals weapon damage plus 85 and wounds the target, reducing the effectiveness of any healing by 50% for 10 sec.
    mortal_strike = {
        id = 12294,
        cast = 0,
        cooldown = function() return 6 - 0.3 * talent.improved_mortal_strike.rank end,
        gcd = "spell",

        spend = function() return 30 - talent.focused_rage.rank end,
        spendType = "rage",

        talent = "mortal_strike",
        startsCombat = true,
        texture = 132355,

        handler = function( rank )
            removeBuff( "juggernaut" )
            applyDebuff( "target", "mortal_strike" )
        end,
    },


    -- Instantly overpower the enemy, causing weapon damage.  Only useable after the target dodges.  The Overpower cannot be blocked, dodged or parried.
    overpower = {
        id = 7384,
        cast = 0,
        cooldown = 5,
        gcd = "spell",

        spend = function() return 5 - talent.focused_rage.rank end,
        spendType = "rage",

        startsCombat = true,
        texture = 132223,

        buff = "battle_stance",

        usable = function()
            return buff.taste_for_blood.up or buff.overpower_ready.up, "only usable after dodging or with taste_for_blood"
        end,

        handler = function( rank )
            removeBuff( "taste_for_blood" )
            removeBuff( "overpower_ready" )
        end,
    },


    -- Causes all enemies within 10 yards to be Dazed, reducing movement speed by 50% for 6 sec.
    piercing_howl = {
        id = 12323,
        cast = 0,
        cooldown = 0,
        gcd = "spell",

        spend = 10,
        spendType = "rage",

        talent = "piercing_howl",
        startsCombat = true,
        texture = 136147,

        handler = function()
            applyDebuff( "target", "piercing_howl" )
        end
    },


    -- Pummel the target, interrupting spellcasting and preventing any spell in that school from being cast for 4 sec.
    pummel = {
        id = 6552,
        cast = 0,
        cooldown = 10,
        gcd = "off",

        spend = 10,
        spendType = "rage",

        startsCombat = true,
        texture = 132938,

        buff = "berserker_stance",
        debuff = "casting",
        readyTime = state.timeToInterrupt,

        handler = function( rank )
            interrupt()
        end,
    },


    -- Your next 3 special ability attacks have an additional 100% to critically hit but all damage taken is increased by 20%.  Lasts 12 sec.
    recklessness = {
        id = 1719,
        cast = 0,
        cooldown = function() return 300 * ( 1 - 0.11 * talent.intensify_rage.rank ) - 30 * talent.improved_disciplines.rank end,
        gcd = "spell",

        spend = 0,
        spendType = "rage",

        startsCombat = false,
        texture = 132109,

        toggle = "cooldowns",

        buff = "berserker_stance",

        handler = function ()
            applyBuff( "recklessness" )
        end,
    },


    -- Wounds the target causing them to bleed for 380 damage plus an additional 780 (based on weapon damage) over 15 sec.  If used while your target is above 75% health, Rend does 35% more damage.
    rend = {
        id = 47465,
        cast = 0,
        cooldown = 0,
        gcd = "spell",

        spend = function() return 10 - talent.focused_rage.rank end,
        spendType = "rage",

        startsCombat = true,
        texture = 132155,

        nobuff = "berserker_stance",

        handler = function( rank )
            applyDebuff( "target", "rend" )
        end,
    },


    -- Instantly counterattack any enemy that strikes you in melee for 12 sec.  Melee attacks made from behind cannot be counterattacked.  A maximum of 20 attacks will cause retaliation.
    retaliation = {
        id = 20230,
        cast = 0,
        cooldown = function() return 300 - 30 * talent.improved_disciplines.rank end,
        gcd = "spell",

        spend = 0,
        spendType = "rage",

        startsCombat = false,
        texture = 132336,

        toggle = "cooldowns",

        buff = "battle_stance",

        handler = function()
            applyBuff( "retaliation" )
        end
    },


    -- Instantly counterattack an enemy for 2313 to 2675 damage.   Revenge is only usable after the warrior blocks, dodges or parries an attack.
    revenge = {
        id = 57823,
        cast = 0,
        cooldown = 5,
        gcd = "spell",

        spend = function() return 5 - talent.focused_rage.rank end,
        spendType = "rage",

        startsCombat = true,
        texture = 132353,

        buff = function()
            if buff.revenge_usable.up then return "defensive_stance" end
            return "revenge_usable"
        end,

        handler = function( rank )
            removeBuff( "revenge_usable" )
            if glyph.revenge.enabled then applyBuff( "glyph_of_revenge" ) end
        end,
    },


    -- Throws your weapon at the enemy causing 1104 damage (based on attack power), reducing the armor on the target by 20% for 10 sec or removing any invulnerabilities.
    shattering_throw = {
        id = 64382,
        cast = 1.5,
        cooldown = 300,
        gcd = "spell",

        spend = function() return 25 - talent.focused_rage.rank end,
        spendType = "rage",

        startsCombat = true,
        texture = 311430,

        toggle = "cooldowns",

        handler = function ()
            applyDebuff( "target", "shattering_throw" )
        end,
    },


    -- Bash the target with your shield dazing them and interrupting spellcasting, which prevents any spell in that school from being cast for 6 sec.
    shield_bash = {
        id = 72,
        cast = 0,
        cooldown = 12,
        gcd = "off",

        spend = function() return 10 - talent.focused_rage.rank end,
        spendType = "rage",

        startsCombat = true,
        texture = 132357,

        toggle = "interrupts",

        buff = function() return buff.battle_stance.up and "battle_stance" or "defensive_stance" end,
        equipped = "shield",
        readyTime = state.timeToInterrupt,
        debuff = "casting",

        handler = function( rank )
            interrupt()
            if talent.gag_order.rank == 2 then
                applyDebuff( "target", "silenced_gag_order" )
                interrupt()
            end
        end,
    },


    -- Increases your chance to block and block value by 100% for 10 sec.
    shield_block = {
        id = 2565,
        cast = 0,
        cooldown = function() return 60 - 10 * talent.shield_block.rank end,
        gcd = "off",

        spend = 0,
        spendType = "rage",

        startsCombat = false,
        texture = 132110,

        buff = "defensive_stance",

        handler = function()
            applyBuff( "shield_block" )
        end
    },


    -- Slam the target with your shield, causing 990 to 1040 damage, modified by your shield block value, and dispels 1 magic effect on the target.  Also causes a high amount of threat.
    shield_slam = {
        id = 47488,
        cast = 0,
        cooldown = 6,
        gcd = "spell",

        spend = function()
            if buff.sword_and_board.up then return 0 end
            return 20 - talent.focused_rage.rank
        end,
        spendType = "rage",

        startsCombat = true,
        texture = 134951,

        equipped = "shield",

        handler = function( rank )
            removeBuff( "sword_and_board" )
            removeBuff( "target", "dispellable_magic" )
        end,
    },


    -- Reduces all damage taken by 60% for 12 sec.
    shield_wall = {
        id = 871,
        cast = 0,
        cooldown = function() return ( glyph.shield_wall.enabled and 180 or 300 ) - 30 * talent.improved_disciplines.rank end,
        gcd = "off",

        spend = 0,
        spendType = "rage",

        startsCombat = false,
        texture = 132362,

        toggle = "defensives",

        buff = "defensive_stance",

        handler = function()
            applyBuff( "shield_wall" )
        end
    },


    -- Sends a wave of force in front of the warrior, causing 1638 damage (based on attack power) and stunning all enemy targets within 10 yards in a frontal cone for 4 sec.
    shockwave = {
        id = 46968,
        cast = 0,
        cooldown = function() return glyph.shockwave.enabled and 17 or 20 end,
        gcd = "spell",

        spend = 15,
        spendType = "rage",

        talent = "shockwave",
        startsCombat = true,
        texture = 236312,

        handler = function ()
            applyDebuff( "target", "shockwave" )
            if not target.is_boss then interrupt() end
        end,
    },


    -- Slams the opponent, causing weapon damage plus 250.
    slam = {
        id = 47475,
        cast = function()
            if buff.bloodsurge.up then return 0 end
            return 1.5 - 0.5 * talent.improved_slam.rank
        end,
        cooldown = 0,
        gcd = "spell",

        spend = function() return 15 - talent.focused_rage.rank end,
        spendType = "rage",

        startsCombat = true,
        texture = 132340,

        handler = function ()
            removeBuff( "bloodsurge" )
            removeBuff( "juggernaut" )
        end,
    },


    -- Raise your shield, reflecting the next spell cast on you.  Lasts 5 sec.
    spell_reflection = {
        id = 23920,
        cast = 0,
        cooldown = function() return glyph.spell_reflection.enabled and 9 or 10 end,
        gcd = "off",

        spend = 15,
        spendType = "rage",

        startsCombat = false,
        texture = 132361,

        toggle = "interrupts",
        debuff = "casting",
        equipped = "shield",
        readyTime = state.timeToInterrupt,

        usable = function()
            return UnitIsUnit("targettarget","player")
        end,

        handler = function()
            applyBuff( "spell_reflection" )
        end
    },


    -- Sunders the target's armor, reducing it by 4% per Sunder Armor and causes a high amount of threat.  Threat increased by attack power.  Can be applied up to 5 times.  Lasts 30 sec.
    sunder_armor = {
        id = 7386,
        cast = 0,
        cooldown = 0,
        gcd = "spell",

        spend = function() return 15 - talent.focused_rage.rank - talent.puncture.rank end,
        spendType = "rage",

        startsCombat = true,
        texture = 132363,

        handler = function( rank )
            applyDebuff( "target", "sunder_armor", nil, min( 5, debuff.sunder_armor.stack + 1 ) )
        end,
    },


    -- Your next 5 melee attacks strike an additional nearby opponent.
    sweeping_strikes = {
        id = 12328,
        cast = 0,
        cooldown = 30,
        gcd = "off",

        spend = function() return glyph.sweeping_strikes.enabled and 0 or 30 end,
        spendType = "rage",

        talent = "sweeping_strikes",
        startsCombat = false,
        texture = 132306,

        nobuff = "defensive_stance",

        handler = function()
            applyBuff( "sweeping_strikes", nil, 10 )
        end
    },


    -- Taunts the target to attack you, but has no effect if the target is already attacking you.
    taunt = {
        id = 355,
        cast = 0,
        cooldown = 8,
        gcd = "off",

        startsCombat = true,
        texture = 136080,

        buff = "defensive_stance",

        handler = function()
            applyDebuff( "target", "taunt" )
        end
    },


    -- Blasts nearby enemies increasing the time between their attacks by 10% for 30 sec and doing 300 damage to them.  Damage increased by attack power.  This ability causes additional threat.
    thunder_clap = {
        id = 47502,
        cast = 0,
        cooldown = 6,
        gcd = "spell",

        spend = function() return 20 - ( glyph.resonating_power.enabled and 5 or 0 ) - talent.focused_rage.rank - ( talent.improved_thunder_clap.rank == 3 and 4 or talent.improved_thunder_clap.rank == 2 and 2 or talent.improved_thunder_clap.rank == 1 and 1 or 0 ) end,
        spendType = "rage",

        startsCombat = true,
        texture = 136105,

        nobuff = "berserker_stance",

        handler = function( rank )
            applyDebuff( "target", "thunder_clap" )
            active_dot.thunder_clap = min( active_enemies, 4 + active_dot.thunder_clap )
        end,
    },


    -- Instantly attack the target causing 983 damage.  Can only be used within 20 sec after you kill an enemy that yields experience or honor.  Damage is based on your attack power.
    victory_rush = {
        id = 34428,
        cast = 0,
        cooldown = 0,
        gcd = "spell",

        spend = 0,
        spendType = "rage",

        startsCombat = true,
        texture = 132342,

        buff = "victory_rush",
        nobuff = "defensive_stance",

        handler = function()
            removeBuff( "victory_rush" )
        end
    },


    -- Focus your protective gaze on a group or raid target, reducing their damage taken by 3% and transfers -10% of the threat they cause to you.  In addition, each time they are hit by an attack your Taunt cooldown is refreshed.  Lasts 30 min.  This effect can only be on one target at a time.
    vigilance = {
        id = 50720,
        cast = 0,
        cooldown = 0,
        gcd = "spell",

        talent = "vigilance",
        startsCombat = false,
        texture = 236318,

        --usable = function() return active_dot.vigilance == 0, "can only have 1 active" end,
        usable = function() return FindRaidBuffByID(buff.vigilance.id) == 0, "can only have 1 active" end, -- tracking it properly is not possible without extending the function, so we just assume that there is only one Prot-Warri per Raid/Group

        handler = function ()
            active_dot.vigilance = 1
        end,
    },


    -- In a whirlwind of steel you attack up to 4 enemies within 8 yards, causing weapon damage from both melee weapons to each enemy.
    whirlwind = {
        id = 1680,
        cast = 0,
        cooldown = function() return 10 - talent.improved_whirlwind.rank - ( glyph.of_whirlwind.enabled and 2 or 0 ) end,
        gcd = "spell",

        spend = function() return 25 - talent.focused_rage.rank end,
        spendType = "rage",

        startsCombat = true,
        texture = 132369,

        buff = "berserker_stance",

        handler = function()
        end
    },
} )

spec:RegisterStateTable("assigned_shout", setmetatable( {}, {
    __index = function( t, k )
        return settings.shout_spell == k
    end
}))

spec:RegisterStateExpr("main_gcd_spell_slam", function()
    return settings.main_gcd_spell == "slam"
end)

spec:RegisterStateExpr("main_gcd_spell_bt", function()
    return settings.main_gcd_spell == "bloodthirst"
end)

spec:RegisterStateExpr("main_gcd_spell_ww", function()
    return settings.main_gcd_spell == "whirlwind"
end)

spec:RegisterStateExpr("rend_may_tick", function()
    if not debuff.rend.up then
        return false
    end

    local current_tick = dot.rend.next_tick
end)

local main_gcd_spell = {}
spec:RegisterSetting("main_gcd_spell", "slam", {
    type = "select",
    name = "Main Ability",
    desc = "The ability put first in the rotation.",
    width = "full",
    values = function()
        table.wipe(main_gcd_spell)
        main_gcd_spell.slam = class.abilityList.slam
        main_gcd_spell.bloodthirst = class.abilityList.bloodthirst
        main_gcd_spell.whirlwind = class.abilityList.whirlwind
        return main_gcd_spell
    end,
    set = function( _, val )
        Hekili.DB.profile.specs[ 1 ].settings.main_gcd_spell = val
        class.abilities.main_gcd_spell = class.abilities[ val ]
    end
})

local shout_spells = {}
spec:RegisterSetting("shout_spell", "commanding_shout", {
    type = "select",
    name = "Shout",
    desc = "The shout to keep up.",
    width = "full",
    values = function()
        table.wipe(shout_spells)
        shout_spells.commanding_shout = class.abilityList.commanding_shout
        shout_spells.battle_shout = class.abilityList.battle_shout
        return shout_spells
    end,
    set = function( _, val )
        Hekili.DB.profile.specs[ 1 ].settings.shout_spell = val
        class.abilities.shout_spell = class.abilities[ val ]
    end
})

spec:RegisterSetting("queueing_threshold", 60, {
    type = "range",
    name = "Heroic Strike / Cleave: Above Rage",
    desc = "Heroic Strike (or Cleave in AOE) is recommended when your rage is above this.",
    width = "full",
    min = 0,
    softMax = 100,
    step = 1,
    set = function( _, val )
        Hekili.DB.profile.specs[ 1 ].settings.queueing_threshold = val
    end
})

spec:RegisterSetting("predict_tfb", true, {
    type = "toggle",
    name = "Predict Taste for Blood",
    desc = "Arms: if checked, Taste for Blood procs are predicted and shown in the next icons.",
    width = "full",
    set = function( _, val )
        Hekili.DB.profile.specs[ 1 ].settings.predict_tfb = val
    end
})

spec:RegisterSetting("optimize_overpower", false, {
    type = "toggle",
    name = "Hold Overpower for Taste for Blood",
    desc = "Arms: if checked, Overpower waits until just before the next Taste for Blood proc.",
    width = "full",
    set = function( _, val )
        Hekili.DB.profile.specs[ 1 ].settings.optimize_overpower = val
    end
})

spec:RegisterSetting("debuffs_header", nil, {
    type = "header",
    name = "Debuffs"
})

spec:RegisterSetting("debuff_sunder_enabled", true, {
    type = "toggle",
    name = "Keep Up Sunder Armor",
    desc = "If checked, Sunder Armor is recommended.",
    width = "full",
    set = function( _, val )
        Hekili.DB.profile.specs[ 1 ].settings.debuff_sunder_enabled = val
    end
})

spec:RegisterSetting("debuff_demoshout_enabled", false, {
    type = "toggle",
    name = "Keep Up Demoralizing Shout",
    desc = "If checked, Demoralizing Shout is recommended when the target has no attack power debuff.",
    width = "full",
    set = function( _, val )
        Hekili.DB.profile.specs[ 1 ].settings.debuff_demoshout_enabled = val
    end
})

spec:RegisterSetting("execute_header", nil, {
    type = "header",
    name = "Execute Phase (target below 20%)",
})

spec:RegisterSetting("execute_queueing_enabled", true, {
    type = "toggle",
    name = "Heroic Strike / Cleave",
    desc = "If checked, Heroic Strike or Cleave can be recommended during the execute phase.",
    width = "full",
    set = function( _, val )
        Hekili.DB.profile.specs[ 1 ].settings.execute_queueing_enabled = val
    end
})

spec:RegisterSetting("execute_bloodthirst_enabled", true, {
    type = "toggle",
    name = "Bloodthirst",
    desc = "If checked, Bloodthirst can be recommended during the execute phase.",
    width = "full",
    set = function( _, val )
        Hekili.DB.profile.specs[ 1 ].settings.execute_bloodthirst_enabled = val
    end
})

spec:RegisterSetting("execute_whirlwind_enabled", true, {
    type = "toggle",
    name = "Whirlwind",
    desc = "If checked, Whirlwind can be recommended during the execute phase.",
    width = "full",
    set = function( _, val )
        Hekili.DB.profile.specs[ 1 ].settings.execute_whirlwind_enabled = val
    end
})

spec:RegisterSetting("execute_slam_prio", true, {
    type = "toggle",
    name = "Slam Before Execute",
    desc = "If checked, Slam goes before Execute during the execute phase.",
    width = "full",
    set = function( _, val )
        Hekili.DB.profile.specs[ 1 ].settings.execute_slam_prio = val
    end
})

spec:RegisterSetting("weaving_header", nil, {
    type = "header",
    name = "Stance Weaving (Fury)",
})

spec:RegisterSetting("weaving_enabled", false, {
    type = "toggle",
    name = "Stance Weaving",
    desc = "Fury: if checked, switching to Battle Stance for Rend and Overpower can be recommended.",
    width = "full",
    set = function( _, val )
        Hekili.DB.profile.specs[ 1 ].settings.weaving_enabled = val
    end
})

spec:RegisterSetting("weave_rage_threshold", 100, {
    type = "range",
    name = "Weaving: Up to Rage",
    desc = "Weaving is only recommended at or below this much rage.",
    width = "full",
    min = 0,
    softMax = 100,
    step = 1,
    set = function( _, val )
        Hekili.DB.profile.specs[ 1 ].settings.weave_rage_threshold = val
    end
})

spec:RegisterSetting("weave_health_threshold", 20, {
    type = "range",
    name = "Weaving: Target Health Above %",
    desc = "Weaving is only recommended while the target's health is above this %.",
    width = "full",
    min = 0,
    max = 100,
    step = 1,
    set = function( _, val )
        Hekili.DB.profile.specs[ 1 ].settings.weave_health_threshold = val
    end
})

spec:RegisterSetting("weave_cooldown_threshold", 1.5, {
    type = "range",
    name = "Weaving: Bloodthirst / Whirlwind Cooldown (seconds)",
    desc = "Weaving is only recommended when Bloodthirst and Whirlwind have at least this long left on their cooldowns.",
    width = "full",
    min = 0,
    softMax = 8,
    step = 0.1,
    set = function( _, val )
        Hekili.DB.profile.specs[ 1 ].settings.weave_cooldown_threshold = val
    end
})

spec:RegisterSetting("rend_refresh_time", 0, {
    type = "range",
    name = "Weaving: Refresh Rend (seconds left)",
    desc = "Rend is reapplied by weaving when this many seconds or less are left on it. 0 = only once it has ended.",
    width = "full",
    min = 0,
    softMax = 21,
    step = 0.1,
    set = function( _, val )
        Hekili.DB.profile.specs[ 1 ].settings.rend_refresh_time = val
    end
})


spec:RegisterOptions( {
    enabled = true,

    aoe = 2,

    gcd = 6673,

    nameplates = true,
    nameplateRange = 8,

    damage = false,
    damageExpiration = 6,

    potion = "speed",

    package = "Fury",
    usePackSelector = true
} )


spec:RegisterPack( "Arms", 20261215, [[Hekili:vNvFVTTnt8plbfWWEjtl25jTDB1b4PBdylaRdyU)TKOLOJ1IEBKuXnfg6Z(UJIwMKMu2nlRRdTjrM3X7fY7TFYHtdFF4IuIGg(Uzxo7LtNn96GlF11VC2RdxiESMgUOMKCp5o4Hssb87)pRGJl(yEfjf3mVQHLaecxSSjlx8lLHlTLiWunnj8DtdxSolnL2XcLN0jU24vvS24RcUk46VRn(3PLPx0g)Bpqz1vBOaLXVNWfufBVnVQkDYf4deqgIkwb8HFTIji5TXleSS7bwxsbMH)(tFGM0iOahlYjfGiYYZPSVVn(NPSQSK9Baf9pKtjpapVjtSUnMxtqjWaNpa8ywfSxWpFXlAJLw9T9p9LV93EB7TKerwvjpOMrtQkwseNp)BwszCk7EklIliLj0lYwnFzZQvbDFmiTAtP7DcpuqktZkVlIVUQrG7KW5z3vst7wjWMLrsjx8yeibrovXfQIEk2BzadqxiouUo5NUI7vn6XK88OUpgLNXfxG)kcZkMNvMj0zL3uMcNPewrfdTThiSmYYCAak7CWeL0h1VmTGYUJwM8OIIUSQBkkO56RWAk9yhEVoTje0uFIsuDIzjo9vpzzLsxrl5zpCG4SjiL4(BDdTHxeRjWPfUBb(GiaUV4zP0x7FllXKomt4IgonQA1QO7ssNpfLHm)aSGSKmXnZU0VmwlZ4GpJjCEKtsdJrlf3mNtfciyIh8Nn0gkgwjwZOW1FE6iubGVslPfzu(8PJotEkaX23Nt58s4h4ey04Z2hF0vfiQEnHt3UTx47wVxj0sK)0jdC4jRr88z(38518pXmRX9RJnL2T82T9lxqYkfWpkkdPX1WcuM6mOAZ(KamMkVHlqVnL2v20IzR6x2YUUcx3pD8wktqXMnEJkHM0mO9ku4JKKqHMdKHLjdBpb(GYIXpc)cpp4Vz)9oUCeJUcV0Jezfu)cSAxJouQJLcTFjqeK0hXdOUGeb2imcATfjp9act2UDShsqiuV9uvdgr2hHG2DIE7wNBBNRmn46jdCR(qwc059XiwdF9aLnCup1X52ntNnkPcYnGlBiSyxBD0f6x2k9yG4TnuATSpKSqd)Wuv7eWHk71pIHhlFE3w1T60MUqOZvK6pXdalyG0AlZ6Qbo9F(Tl)6QqozL600pBkNXpdPuqsK8SpAmYtFaANteHCjjURw2OZuU3H7FWWaJSQdJ(h5jNzG4ky(ruwNvu9aycgnyTcZLvj2hUI7Yv4TwQ22T(kaAyshQhdRu3MSNjWr2Oo74eyyATk28c4HUHoWAxrIQO0m6fv149fqlVHoFCBSYMfmWnqlofg1clw1gpcgN)YlBJN0gVDBBSAodnzDcA2i9Wu3k5TMsYfRdQteTXVPnwF4dVs1OpNPuTJfv9kvbIsNQp3v3vIVbGOi))1TXFD)XIERwepqY9YZJVsYjCN3gFEBCoa0dMBvszICLRobNqVPSPpCwV6li)rLs7qxK0MUKE8YbVrg72mv3Dd4bVr6LtobJ0AeHdStNJyCm1pxQEp8OsOKg5RKCPL2b53I1zmyCJE20zydqlFt2(sOsYGzUFwfEde1zKq6p21cqIPZ)jEYR7wyCZTHlGYyCWc0FfbKgX6kw4IFeq((HWfiSbU8LtqxrAYfWJVt(YkuHZHVf2I0ncxyJmRB3rDVWc0hdfGM8SzDtfefldlFrat05KLMzr2htOEUYJE6WXHC8)8WHfYjDJXhiodp1MoQRRFQ6YcHNPI0jIA5LprT4a4NHISPhI3KwQFO4cjqrDTAbyCO4IEiJ67xhSOSU5SldxOnGgAldedyaH8a5QqFbYfQsmacmzmO50wYcltns5Th4ePnws29aCD1vpk2mO2Plp2xmDhCZNxx9M)DDvFPupHcjJ92fbnqFGvr7AGKo7rWom3wd4QrrBxGxrn9kFL0KWxroETho6bWIm9T(YkCdHf3Y0l9vzbalO7yoWqa9B0dUoarRu((kD0pOTUsgRI3oeERr4OJPY3ni54byPpODaqVDsziGV9DzLtKj9rFv40Xalz0xzRdASCSdEmdDM9amAWInjzL(knfF1tSrhRBkUQt4kbEQVm4924X9W5D1LCdrvoiSISjm1tR0Kdp5QD3M(s7)N34LQ3xTady2so9vtq5VsE8vs4qWY6o1rbDVlDCiO3YE)(kV4m93v64iVj0s57R8ccgxx0GT2blVBcNdM7zGHCCm1Nqn1RJDvvlp(0kcOcdXNGz7Lf5(BGlwkq10B6l7yqRJBk(GjRReJShxZEDC18fcUzDVYyubxZxDCV6ZfsADZwFggxJkDsw9)zXvRFsynYMR51o(HXN49I1eagzjhcuv4O0XaLz0BsRx5AGxm4(rrW4m)VGWbrHzb1uGFt8QVe4pPQI2dbRaCUBexF63(7f2yEJH)6U33CW138SbvNF7ZUkMzFSCetsNTNbZz3)c)R)]] )

spec:RegisterPack( "Fury", 20230416, [[Hekili:fN1tpUoUn8pl5sGZ(EBAsM38MTatYHIIIU7H3LuGEZok2ktChh7uz5j7ueKp7LuYwwswYoE6GTa7FYikr(JuKuK0Hld)hHBtiCA4pwTy1dl(2YVpF5Qhx(q4w(7NPHBptIFL8c8JCYj4)(3QyVJl(EwbjbpBzrflgieUDFvAg)xZd37KHR(fyVNPXH)yz42JPjju5oPLXsUEB3)KWyPfSB7oJ)VuoS0b8p)70xtZsbPYkoKMbYIeZtlYlNFMrJloTNW)Y6)0EkRKYELYIk5K8y6xtpSEF1HdZL)58KIl53(nxNe(XjsEsA(lrLhlQ44jjLLPVKttKRm3EltfC(07rah4z06DHIqrX(i9aaDM4q46K)4cwjAuJjzzrY)mklTK)v8UDDAEkxFxLv5jG5KWovWqy9gHLs2NrNJSndqNG(u1Y0tu2l0843RPOZRZvNorZ0xHvL3fcEVeTjmV68WmR2ezXj9vVh2KqpqZltFRdNSjiyw7nmAobE2yEKmJNEIgXlIssPF9nswfDDqcvWnoJaNaU0sat17aVM(WIfZUELtaJkFU2bhqe0FNgxXPrNpskBesntosjz8JZphZFE1IbytZLCg5uuXBGHVMV1CCs71UU8UETKY5GAuQwxWbmI((e4(SIIe(Xugy)hRO0oBenhpsY9j0lWzYUKMNmArQo54eOmcPwAkMkDfQj2WW2amnFGnbbp(Z1Eo6XPy2U4xN9tblN)4xYGSWq44SzF5HbqfM62cutQ5(jY)QOM5rmAsLGnG751RbUKp436fwp)4SbWXjigGd)RfuuwaDC6xoRF0jngfzF5ZpnnUOidZkoxZHPHClr1vRI0ezge8qLvqeLE6dpbJw5eR1Ory5AqnCHEFUwxOK3AIs7tr3063josuZMJ4hzuGzzj9ylg1PH36EnJwwMd)RIbGc1UJekHFm6sA5rd6om41RzWs1QASbwJb1TmpUIXO58NxlHjUMge7KySJEjj1EK77saeztUe7NnfS1aBBwVCrZDpEq1DElwWLbMEabreMh4(GbM4(CXfLF39GLvlMgiGI6WGGjjVlI5LpvrkHmFqPzYeUaHHIRLMY8Il2z8qc4JEn56cSriQ4xVAVQcAZ0FX1UibS0keGO(91QsAubKC9L4K1lX3WfAn8gEACkFJ(ZHoyZrkRing(Bw6R(yLYaQuU)DfTIIAxR)gkdWsqZPNsPLRx6XBo4(FasjKAt4SEvK4mr2HpnnyZF4AWDwvAGZ3m08KSEQPFH2Mxbf5aVmoDI707xV2Zlw9kE86kLtpvAEX1Vll09gdA4cAJGehtZOmcU3rWbSWT2YMnYbJgpKdrGaGwjWDoTZfHDLJdhOwx2NJBvnY2cFpVxg3wANd2QiAZ0lx(OMM)OmdFckDVSqpGg5sq3hyBDOpcnvrz1jkkUy(IGdMFpMc)24bcvHOksw6)XOFE7sSXDjiQE5PjOT75hsIM9z2j1QY8REe04nl9dJATLP00cKvvY1lu02UBoJbBE3P76oynWzbJ4nTJkbXLnkXA5Iztd87sC96KoAYm)OvucfGPjAoAJV6iBU2wreWAojdW980tNzW6ALvmNrYFDZc9lk7U9h0EgUf4wjC26bHTA13c3EHWWM8ld3(RNoxW4q)I7((TDsHCBho1HY53(TWTIFjMnh9aPkJd)8hIz1v7Vg(xAgdw4w7X5ipDKCGDy9yHCadwhoMLI3peaMoFb92UP321(gUvFmTcx)XmuopGYPHOCSp6Yf2X38IeP7r3r90YqRj0yOP2heL1JdilRHbDNcs)uOu(E)sXXGIUpbzFWq8MCRA0HU8jSeDTaXi3wr6Yq539yGrHk8tK1d5yQKguDozsn3ylYkVP7bw6s(Zds6hwA8fHtoS7fWvkKpQ9OnHo4VGwEc3gCBNVr9jG0dlwCB3SB7UE92UUd9tWWA3c9LDC1nmu6017TDpFB3Qf6cXOQDxxfdlMj6jq0zNuj9pPqDC4Rmkxzs(8HKJjk6aCA7YvsNpFy1zQJoaLApUYqnmK6FOKMVoOpC6DBUTlq8ppEB3pR8572ZJWz)Ne7eNT1UVap)jhyPGYmXkp4Yvq(ceOvpnATAIcq(6EtAXdCd86q1E0PNf69mDyR3akI6F5JGANTZoeywlaJN9uxgLaYpj2vFtl0CdDghOG8K68QgfRRBjS65gng)5rBmg59IUAc(zgP4SlQbWZYfJgq9B22Swl(13Osh06(b4IRHUkIofrB67S7Wxn2NZRvdkwd)XGMrhJck69maxlGM5A0SIT64Hkhwc7r06kziUrX974F4Ut)ZiVCOjiYwUq3ruVDfPM6VLfhGg3JaZJ)f(XG5vsmhuFH1DSVYuIYsx6m6xRKDLwdOvG)Xx6GVbe3GuB9dnvsyAtrHelGQ6gxwxNzn9dxyTEtSg5EC1sUw3swK7V07ap5KBUsC2uUKKvqM0ZCwJ5ZFt6YtBeYR0Yz90cXwTEFrJxV1UdSVrsFOifvVt1bi(7OS)o8fP5w0YpDVwUdLSx3c9VNGGXR04S67q4Yq53bOBWApJMxC5IcSD88IsawoyU6ab5rvbQ9q7n8om(CjJZ14)DnEZ)p0y53vXLQ6330otLwnDbEl4ZifNv9ugiYEUm(NeYGfelTL(Q7slk2xnOTOQTAavxjwMm1wvF0dRXh9uFhYZx9WIf2vG7k3UrHoo(EhMDa5Tl127dGKRcE97pOpSFhGyp3k9sBdODkI1VqA)yaoeXLlTIWODYovrnOf8dyP6u2ZDzQ8Bu8N0XRrXN67pOoWDzV6bjUE0DM(JATPRecte52qvzTmCOxoWeiT6iRJL2Ur62Jp4hoXk9GZpFIE8VnzH89hqQUAARxR9c2OMTU5E5oMGAZt4(sG0TWgDdTGNKk(riN62)k9qXVlwk8)c]] )

spec:RegisterPack( "Protection", 20261215, [[Hekili:DR1xVTnos8plblGHDtISDCt29kIdWDV1(q3fWl27njrlrBZnYIAjPS3CiqF2VHu0Yu0KY2nPxsp0MGyXHdN))Bgkhoo83dNLIe4WVEZOBUB8nJVny0pF7D38lHZepvGdNvGsEeTe(JC0A43)gJkWjccnxU0tzuuQKfCAjlbwELquW)0WHB3UnylD7kmkniHUE4wQi7XHlljP4HjziohZhUfXyekByrdlhkq5pEn8rK8txNqPzP0T58RrZjzebbZVUydCkZljzIpNho3w2bbPaNe(1XGKqstX1KG5jHZMemj42pvfZlZtXSQ4nigbnpdZRIr5PvXIv4Q4)5VvfZWPLkPPkozfo5XQ4fK)gNguf)7Ria1fsHMiEQkw(P5iog2TKAfh0kDvSsxdaJeJUGKbc9p9tvX7TEvFr(53gHQ6lvFbP4gpOGHb)ZCK4YPd3qwsYq5j4RilMUKrll6jjBdokLkcAwD6i3BFEgLMYGyLRk54i6IfrltsNowYm5tdskzmCU4(69kdlwdkjjFzeFfTueaUU80EZlxSiO(bm8AejNF)078CI2SqEuqSfzzoovZuBsol(d)wKH9YBZLpp(IzCm7rmlIlu27dmy7c9bEL8iepWZHFcklCZptICtrkEboNlDL(orL8BtwGug6DX5jnhloaoescr8WKr9UGJfrZP5L8ai7MnEKSwq0hls84VxHylXgHVYNHYYIQ)yugHlUs(RizXQPKCIOfP6TV)j8veCwAeKVSQ1JlWatz4fz7sw3V2RQ2b8tYfIaVMB(Wu8ge4beQmXDffcWRXG8NN8uKUEHXoyL5ESciQIl6mzCoEnuh9HXN2M5qItMPfpayNYWbX(yMmTsSIr3QIGOCEDAGYgLvYfqmsVuSo1O9ouHw2S9LeMAZRKmmAZrQf9WuWfjazIh8xL4sSw6WqECwAVwuURQLIR11QUSFJRrMWlGF0EMpOPUXpwVHbx2VFtUKo2JNHw3uX4Mb72P5Q171w)eRuhveaNwCO7HM84wP6FONFInXm8gCUrEHnpoCH6KMmy9dnV9rlbOJNFw72fmqXKM10Y1RFcIhg0RXcyQb7mb9UqTnTmfvYvMximQ7D50Qc7s6cFyQpBQhntsWbrtVsqnFS(Pha(TNa7t(LccPprt6640sXRPmug5)0stBYsQ9QrsQulcrvshuAV(xOD4OIOMMvapWZp3xVWHC2O6GJf3jJtgCqOFRYJDLq5nAQVVqI7BvF4A35XxkPjAjCcFaI7hywEuI5iBLsxy4k4pQRKkiRXrcAukbFfTqArH1YkXt7xf7lxPkUh0J4OrvXdQIF(zOBojaMiWGxNWjlnNsDuL20(ST9R10SZPQo(MsCMhA8dvX9v))2Q4RBua92rmWzga2lzFQGK)bfLJdaAVSkodmJagMALbQNm5euczl)U1HgbSLEQKD4uVOr4wJ(tQw2AfHwBz77wj0(Go0V7v2aLUCCTWcM4KvKlm8dMwIJjCtvcNhA05iAv44cVD7hNS0FMgwt56MtqUmnirjuO)LAbJSqlAUtI3fxE8i4A2eHZ4WSpT6iRLVWOkqDBt(6t6BSfPgM(60Lud7wHzuscqeJ84RE)sTyUU6PtZNYZ9w1rLH)YO3MZRBghDES3SD8oqSfH2nH0S6bnR1SYBrhknh()RAsXihW1esMbup)SVyjNS7DDBpnYPzZVsjS54fYAvrqmfyZDliT6BEVi4zN7fdNHOhmAGBhZ7HEZcNTbZ4aLMxtiQuSIYcNnRSaZGb05HZuxA2VMBEfNvX)767Oeak(8FmiCMCWyU6(ovQl8xFvDdQ6WHW)fWz1obkSkMholHrKpajV)sleGwyHUqbcfG075KSRZFWj5eiiCMrLEPAaNWepNqRI4MS30FanfcTB0b(GsjT2rvSFCcvVH(Xkul33Gc7SCj(UpO)b72n8)Ucs1nHO7I1Bv84bUmNF0BOXEqgtRjilk4M6os9puWaLL0dWJlR8u)IUuoVTB5usSKS78qModwsYp7HeBWetT(iyuk95qidWXaA1h3VQp8knHsP7x8iDMOoDizMKDQsLlandj6F4nLwhVAkoEMaqgR4lhqEgJh59qSbFmpTJI9D4ewwyG2dw5ej0SYNF0qvA4K6XSu6KVQUMGCMAJHq6dP0wCTWlnf0UXmBewLK6RQDdgQIkFvEDgi0DbR6XfDJTUZN5VqMm0SD1JR9xf9YAAvOTQcKqTVA9wOGLqLzIUWiTV7(Aa2O630OCEVUG9QVn)UGTmUD)olhBDB)DvsS52)pafuFV)kmTjJ25g89gaCbx4R(AZBiORkSDxXWE09UQgA9YaAvqmX8MKvQ64w(mef3vzTdyTXw1DuPcDuUEhXn0cvDP9mCNck)lyeDfe6l4Y0umulpMp2ru4XfL3j3TMPoXnVAgxzohxRE3CBBM6LjGORm9xKA99)U3mvfha421IErAZzA2B1gSPC6QIIDbmTGsw0HO6dA5uVBUJ2GK(Ku3Ex4Sr(cBuJuux9rwe7BDWokNB083pot4v)An)(mAN5Rm9h3H2A1zzNdnTRVUUboN8chPQv)J(WYFLN001RE9eA4847)yZYEKzyD4g91cI1mTEho69XeRENZ5TBKvVd08J84K)F44xnFVP6clR570NP(P(M)PevDzRwF7)un2mQl0k)Zi1Ou3VhCW53cWoJvVB0zHS9Dkr(UrDHw8ANFwFAENk167tOZOvRV7ENZeOMBT7Hq)w6tzxoZ5iPEVkVVJZN7dsP5Ii29VW)7]] )



spec:RegisterPackSelector( "arms", "Arms", "|TInterface\\icons\\ability_rogue_eviscerate:0|t Arms",
    "If you have spent more points in |TInterface\\icons\\ability_rogue_eviscerate:0|t Arms than in any other tree, this priority will be automatically selected for you.",
    function( tab1, tab2, tab3 )
        return tab1 > max( tab2, tab3 )
    end )

spec:RegisterPackSelector( "fury", "Fury", "|TInterface\\icons\\ability_warrior_innerrage:0|t Fury",
    "If you have spent more points in |TInterface\\icons\\ability_warrior_innerrage:0|t Fury than in any other tree, this priority will be automatically selected for you.",
    function( tab1, tab2, tab3 )
        return tab2 > max( tab1, tab3 )
    end )

spec:RegisterPackSelector( "protection", "Protection", "|TInterface\\icons\\inv_shield_06:0|t Protection",
    "If you have spent more points in |TInterface\\icons\\inv_shield_06:0|t Protection than in any other tree, this priority will be automatically selected for you.",
    function( tab1, tab2, tab3 )
        return tab3 > max( tab1, tab2 )
    end )
