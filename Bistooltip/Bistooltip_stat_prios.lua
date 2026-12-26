Bistooltip_stat_prios = {
    ["Death knight"] = {
        ["Blood"] = {
            role = "tank",
            raw = "Hit (7.5%) = Exp (7.5%) > Parry > Dodge > Crit > Mastery = Haste",
            prios = {
                { label = "Hit (7.5%) = Exp (7.5%)", stat = "hit" },
                { label = "Parry", stat = "parry" },
                { label = "Dodge", stat = "dodge" },
                { label = "Crit", stat = "crit" },
                { label = "Mastery = Haste", stat = "mastery" },
            },
            caps = {
                { stat = "hit_melee", label = "Hit", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
                { stat = "exp_melee", label = "Expertise", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
            },
            others = { "parry", "dodge", "crit", "mastery", "haste" },
        },
        ["Frost"] = {
            role = "melee",
            raw = "Hit (7.5%) = Exp (7.5%) > Mastery > Haste > Crit",
            prios = {
                { label = "Hit (7.5%) = Exp (7.5%)", stat = "hit" },
                { label = "Mastery", stat = "mastery" },
                { label = "Haste", stat = "haste" },
                { label = "Crit", stat = "crit" },
            },
            caps = {
                { stat = "hit_melee", label = "Hit", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
                { stat = "exp_melee", label = "Expertise", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
            },
            others = { "mastery", "haste", "crit" },
        },
        ["Unholy"] = {
            role = "melee",
            raw = "Hit (7.5%) = Exp (7.5%) > Crit > Haste > Mastery",
            prios = {
                { label = "Hit (7.5%) = Exp (7.5%)", stat = "hit" },
                { label = "Crit", stat = "crit" },
                { label = "Haste", stat = "haste" },
                { label = "Mastery", stat = "mastery" },
            },
            caps = {
                { stat = "hit_melee", label = "Hit", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
                { stat = "exp_melee", label = "Expertise", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
            },
            others = { "crit", "haste", "mastery" },
        },
    },
    ["Druid"] = {
        ["Balance"] = {
            role = "caster",
            raw = "Hit = Exp = Spi (15%) > Haste (5273/8089 T14 4p/10289) > Crit > Haste > Mastery",
            prios = {
                { label = "Hit = Exp = Spi", stat = "hit", tag = "15%" },
                { label = "Haste", stat = "haste", tag = "5,273 / 8,089 / 10,289" },
                { label = "Crit", stat = "crit" },
                { label = "Haste", stat = "haste", tag = "post-cap" },
                { label = "Mastery", stat = "mastery" },
            },
            caps = {
                { stat = "hit_spell", label = "Spell Hit", kind = "pct", values = { { val = 15, label = "15%" } } },
                { stat = "haste", label = "Haste", kind = "rating", values = { { val = 5273, label = "5273" }, { val = 8089, label = "8089 T14" }, { val = 10289, label = "10289" } } },
            },
            others = { "crit", "mastery" },
        },
        ["Feral"] = {
            role = "melee",
            raw = "Hit (7.5%) = Exp (7.5%) > Mastery > Crit > Haste",
            prios = {
                { label = "Hit (7.5%) = Exp (7.5%)", stat = "hit" },
                { label = "Mastery", stat = "mastery" },
                { label = "Crit", stat = "crit" },
                { label = "Haste", stat = "haste" },
            },
            caps = {
                { stat = "hit_melee", label = "Hit", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
                { stat = "exp_melee", label = "Expertise", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
            },
            others = { "mastery", "crit", "haste" },
        },
        ["Guardian"] = {
            role = "tank",
            raw = "Hit (7.5%) = Exp (15%) > Crit > Haste > Mastery",
            prios = {
                { label = "Hit (7.5%) = Exp (15%)", stat = "hit" },
                { label = "Crit", stat = "crit" },
                { label = "Haste", stat = "haste" },
                { label = "Mastery", stat = "mastery" },
            },
            caps = {
                { stat = "hit_melee", label = "Hit", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
                { stat = "exp_melee", label = "Expertise", kind = "pct", values = { { val = 15, label = "15%" } } },
            },
            others = { "crit", "haste", "mastery" },
        },
        ["Restoration"] = {
            role = "healer",
            raw = "Haste (3043/6652) > Mastery > Spirit > Crit > Haste",
            prios = {
                { label = "Haste", stat = "haste", tag = "3,043 / 6,652" },
                { label = "Mastery", stat = "mastery" },
                { label = "Spirit", stat = "spirit" },
                { label = "Crit", stat = "crit" },
                { label = "Haste", stat = "haste", tag = "post-cap" },
            },
            caps = {
                { stat = "haste", label = "Haste", kind = "rating", values = { { val = 3043, label = "3043" }, { val = 6652, label = "6652" } } },
            },
            others = { "mastery", "spirit", "crit" },
            note = "* The value of Spirit depends on fight length, damage, and playstyle.",
        },
    },
    ["Hunter"] = {
        ["Beast mastery"] = {
            role = "ranged",
            raw = "Hit = Exp (7.5%) > Crit => Haste => Mastery",
            prios = {
                { label = "Hit = Exp", stat = "hit", tag = "7.5%" },
                { label = "Crit", stat = "crit" },
                { label = "Haste", stat = "haste" },
                { label = "Mastery", stat = "mastery" },
            },
            caps = {
                { stat = "hit_ranged", label = "Hit", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
                { stat = "exp_ranged", label = "Expertise", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
            },
            others = { "crit", "haste", "mastery" },
        },
        ["Marksmanship"] = {
            role = "ranged",
            raw = "Hit = Exp (7.5%) > Crit > Haste > Mastery",
            prios = {
                { label = "Hit = Exp", stat = "hit", tag = "7.5%" },
                { label = "Crit", stat = "crit" },
                { label = "Haste", stat = "haste" },
                { label = "Mastery", stat = "mastery" },
            },
            caps = {
                { stat = "hit_ranged", label = "Hit", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
                { stat = "exp_ranged", label = "Expertise", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
            },
            others = { "crit", "haste", "mastery" },
        },
        ["Survival"] = {
            role = "ranged",
            raw = "Hit = Exp (7.5%) > Crit > Haste > Mastery",
            prios = {
                { label = "Hit = Exp", stat = "hit", tag = "7.5%" },
                { label = "Crit", stat = "crit" },
                { label = "Haste", stat = "haste" },
                { label = "Mastery", stat = "mastery" },
            },
            caps = {
                { stat = "hit_ranged", label = "Hit", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
                { stat = "exp_ranged", label = "Expertise", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
            },
            others = { "crit", "haste", "mastery" },
        },
    },
    ["Mage"] = {
        ["Arcane"] = {
            role = "caster",
            raw = "Hit = Exp (15%) > Mastery > Haste > Crit",
            prios = {
                { label = "Hit = Exp", stat = "hit", tag = "15%" },
                { label = "Mastery", stat = "mastery" },
                { label = "Haste", stat = "haste" },
                { label = "Crit", stat = "crit" },
            },
            caps = {
                { stat = "hit_spell", label = "Spell Hit", kind = "pct", values = { { val = 15, label = "15%" } } },
            },
            others = { "mastery", "haste", "crit" },
        },
        ["Fire"] = {
            role = "caster",
            raw = "Hit = Exp (15%) > Crit > Haste > Mastery",
            prios = {
                { label = "Hit = Exp", stat = "hit", tag = "15%" },
                { label = "Crit", stat = "crit" },
                { label = "Haste", stat = "haste" },
                { label = "Mastery", stat = "mastery" },
            },
            caps = {
                { stat = "hit_spell", label = "Spell Hit", kind = "pct", values = { { val = 15, label = "15%" } } },
            },
            others = { "crit", "haste", "mastery" },
        },
        ["Frost"] = {
            role = "caster",
            raw = "Hit = Exp (15%) > Haste (9522) > Crit (24%) > Mastery",
            prios = {
                { label = "Hit = Exp", stat = "hit", tag = "15%" },
                { label = "Haste", stat = "haste", tag = "9,522" },
                { label = "Crit", stat = "crit", tag = "24%" },
                { label = "Mastery", stat = "mastery" },
            },
            caps = {
                { stat = "hit_spell", label = "Spell Hit", kind = "pct", values = { { val = 15, label = "15%" } } },
                { stat = "haste", label = "Haste", kind = "rating", values = { { val = 9522, label = "9522" } } },
                { stat = "crit", label = "Crit", kind = "pct", values = { { val = 24, label = "24%" } } },
            },
            others = { "mastery" },
        },
    },
    ["Monk"] = {
        ["Brewmaster"] = {
            role = "tank",
            raw = "Hit (7.5%) = Exp (15%) > Crit > Haste > Mastery",
            prios = {
                { label = "Hit (7.5%) = Exp (15%)", stat = "hit" },
                { label = "Crit", stat = "crit" },
                { label = "Haste", stat = "haste" },
                { label = "Mastery", stat = "mastery" },
            },
            caps = {
                { stat = "hit_melee", label = "Hit", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
                { stat = "exp_melee", label = "Expertise", kind = "pct", values = { { val = 15, label = "15%" } } },
            },
            others = { "crit", "haste", "mastery" },
        },
        ["Mistweaver"] = {
            role = "healer",
            raw = "Spirit (5300) > Crit > Haste (3145/6141) > Spirit > Mastery > Haste",
            prios = {
                { label = "Spirit", stat = "spirit", tag = "5,300" },
                { label = "Crit", stat = "crit" },
                { label = "Haste", stat = "haste", tag = "3,145 / 6,141" },
                { label = "Spirit", stat = "spirit", tag = "post-cap" },
                { label = "Mastery", stat = "mastery" },
                { label = "Haste", stat = "haste", tag = "post-cap" },
            },
            caps = {
                { stat = "spirit", label = "Spirit", kind = "rating", values = { { val = 5300, label = "5300" } } },
                { stat = "haste", label = "Haste", kind = "rating", values = { { val = 3145, label = "3145" }, { val = 6141, label = "6141" } } },
            },
            others = { "crit", "mastery" },
            note = "* The value of Spirit depends on fight length, damage, and playstyle.",
        },
        ["Windwalker"] = {
            role = "melee",
            raw = "Hit (7.5%) = Exp (7.5%) > Haste > Crit > Mastery",
            prios = {
                { label = "Hit (7.5%) = Exp (7.5%)", stat = "hit" },
                { label = "Haste", stat = "haste" },
                { label = "Crit", stat = "crit" },
                { label = "Mastery", stat = "mastery" },
            },
            caps = {
                { stat = "hit_melee", label = "Hit", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
                { stat = "exp_melee", label = "Expertise", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
            },
            others = { "haste", "crit", "mastery" },
        },
    },
    ["Paladin"] = {
        ["Holy"] = {
            role = "healer",
            raw = "Mastery > Spirit => Crit > Haste",
            prios = {
                { label = "Mastery", stat = "mastery" },
                { label = "Spirit", stat = "spirit" },
                { label = "Crit", stat = "crit" },
                { label = "Haste", stat = "haste" },
            },
            caps = {
            },
            others = { "mastery", "spirit", "crit", "haste" },
            note = "* The value of Spirit depends on fight length, damage, and playstyle.",
        },
        ["Protection"] = {
            role = "tank",
            raw = "Hit (7.5%) = Exp (15%) > Haste > Mastery > Crit > Dodge = Parry",
            prios = {
                { label = "Hit (7.5%) = Exp (15%)", stat = "hit" },
                { label = "Haste", stat = "haste" },
                { label = "Mastery", stat = "mastery" },
                { label = "Crit", stat = "crit" },
                { label = "Dodge = Parry", stat = "dodge" },
            },
            caps = {
                { stat = "hit_melee", label = "Hit", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
                { stat = "exp_melee", label = "Expertise", kind = "pct", values = { { val = 15, label = "15%" } } },
            },
            others = { "haste", "mastery", "crit", "dodge", "parry" },
        },
        ["Retribution"] = {
            role = "melee",
            raw = "Hit (7.5%) = Exp (7.5%) > Haste > Mastery > Crit",
            prios = {
                { label = "Hit (7.5%) = Exp (7.5%)", stat = "hit" },
                { label = "Haste", stat = "haste" },
                { label = "Mastery", stat = "mastery" },
                { label = "Crit", stat = "crit" },
            },
            caps = {
                { stat = "hit_melee", label = "Hit", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
                { stat = "exp_melee", label = "Expertise", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
            },
            others = { "haste", "mastery", "crit" },
        },
    },
    ["Priest"] = {
        ["Discipline"] = {
            role = "healer",
            raw = "Crit > Spirit > Mastery > Haste",
            prios = {
                { label = "Crit", stat = "crit" },
                { label = "Spirit", stat = "spirit" },
                { label = "Mastery", stat = "mastery" },
                { label = "Haste", stat = "haste" },
            },
            caps = {
            },
            others = { "crit", "spirit", "mastery", "haste" },
            note = "* The value of Spirit depends on fight length, damage, and playstyle.",
        },
        ["Holy"] = {
            role = "healer",
            raw = "Mastery > Spirit > Crit > Haste",
            prios = {
                { label = "Mastery", stat = "mastery" },
                { label = "Spirit", stat = "spirit" },
                { label = "Crit", stat = "crit" },
                { label = "Haste", stat = "haste" },
            },
            caps = {
            },
            others = { "mastery", "spirit", "crit", "haste" },
            note = "* The value of Spirit depends on fight length, damage, and playstyle.",
        },
        ["Shadow"] = {
            role = "caster",
            raw = "Hit = Exp = Spi (15%) > Haste (18215) > Mastery (UVLS) > Crit > Mastery > Haste",
            prios = {
                { label = "Hit = Exp = Spi", stat = "hit", tag = "15%" },
                { label = "Haste", stat = "haste", tag = "18,215" },
                { label = "Mastery", stat = "mastery", tag = "UVLS" },
                { label = "Crit", stat = "crit" },
                { label = "Mastery", stat = "mastery" },
                { label = "Haste", stat = "haste", tag = "post-cap" },
            },
            caps = {
                { stat = "hit_spell", label = "Spell Hit", kind = "pct", values = { { val = 15, label = "15%" } } },
                { stat = "haste", label = "Haste", kind = "rating", values = { { val = 18215, label = "18215" } } },
            },
            others = { "mastery", "crit" },
        },
    },
    ["Rogue"] = {
        ["Assassination"] = {
            role = "melee",
            raw = "Hit (7.5%) = Exp (7.5%) > Mastery > Crit > Haste",
            prios = {
                { label = "Hit (7.5%) = Exp (7.5%)", stat = "hit" },
                { label = "Mastery", stat = "mastery" },
                { label = "Crit", stat = "crit" },
                { label = "Haste", stat = "haste" },
            },
            caps = {
                { stat = "hit_melee", label = "Hit", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
                { stat = "exp_melee", label = "Expertise", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
            },
            others = { "mastery", "crit", "haste" },
        },
        ["Combat"] = {
            role = "melee",
            raw = "Hit (7.5%) = Exp (7.5%) > Haste > Mastery > Crit",
            prios = {
                { label = "Hit (7.5%) = Exp (7.5%)", stat = "hit" },
                { label = "Haste", stat = "haste" },
                { label = "Mastery", stat = "mastery" },
                { label = "Crit", stat = "crit" },
            },
            caps = {
                { stat = "hit_melee", label = "Hit", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
                { stat = "exp_melee", label = "Expertise", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
            },
            others = { "haste", "mastery", "crit" },
        },
        ["Subtlety"] = {
            role = "melee",
            raw = "Hit (7.5%) = Exp (7.5%) > Haste > Crit > Mastery",
            prios = {
                { label = "Hit (7.5%) = Exp (7.5%)", stat = "hit" },
                { label = "Haste", stat = "haste" },
                { label = "Crit", stat = "crit" },
                { label = "Mastery", stat = "mastery" },
            },
            caps = {
                { stat = "hit_melee", label = "Hit", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
                { stat = "exp_melee", label = "Expertise", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
            },
            others = { "haste", "crit", "mastery" },
        },
    },
    ["Shaman"] = {
        ["Elemental"] = {
            role = "caster",
            raw = "Hit = Exp = Spi (15%) > Haste > Mastery > Crit",
            prios = {
                { label = "Hit = Exp = Spi", stat = "hit", tag = "15%" },
                { label = "Haste", stat = "haste" },
                { label = "Mastery", stat = "mastery" },
                { label = "Crit", stat = "crit" },
            },
            caps = {
                { stat = "hit_spell", label = "Spell Hit", kind = "pct", values = { { val = 15, label = "15%" } } },
            },
            others = { "haste", "mastery", "crit" },
        },
        ["Enhancement"] = {
            role = "melee",
            raw = "Hit (7.5%) = Exp (7.5%) > Mastery > Haste > Crit",
            prios = {
                { label = "Hit (7.5%) = Exp (7.5%)", stat = "hit" },
                { label = "Mastery", stat = "mastery" },
                { label = "Haste", stat = "haste" },
                { label = "Crit", stat = "crit" },
            },
            caps = {
                { stat = "hit_melee", label = "Hit", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
                { stat = "exp_melee", label = "Expertise", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
            },
            others = { "mastery", "haste", "crit" },
        },
        ["Restoration"] = {
            role = "healer",
            raw = "Haste (8785) > Crit > Haste > Mastery > Spirit",
            prios = {
                { label = "Haste", stat = "haste", tag = "8,785" },
                { label = "Crit", stat = "crit" },
                { label = "Haste", stat = "haste", tag = "post-cap" },
                { label = "Mastery", stat = "mastery" },
                { label = "Spirit", stat = "spirit" },
            },
            caps = {
                { stat = "haste", label = "Haste", kind = "rating", values = { { val = 8785, label = "8785" } } },
            },
            others = { "crit", "mastery", "spirit" },
            note = "* The value of Spirit depends on fight length, damage, and playstyle.",
        },
    },
    ["Warlock"] = {
        ["Affliction"] = {
            role = "caster",
            raw = "Hit = Exp (15%) > Haste (9778/13157) > Mastery > Haste > Crit",
            prios = {
                { label = "Hit = Exp", stat = "hit", tag = "15%" },
                { label = "Haste", stat = "haste", tag = "9,778 / 13,157" },
                { label = "Mastery", stat = "mastery" },
                { label = "Haste", stat = "haste", tag = "post-cap" },
                { label = "Crit", stat = "crit" },
            },
            caps = {
                { stat = "hit_spell", label = "Spell Hit", kind = "pct", values = { { val = 15, label = "15%" } } },
                { stat = "haste", label = "Haste", kind = "rating", values = { { val = 9778, label = "9778" }, { val = 13157, label = "13157" } } },
            },
            others = { "mastery", "crit" },
        },
        ["Demonology"] = {
            role = "caster",
            raw = "Hit = Exp (15%) > Haste (8097) > Crit > Mastery > Haste",
            prios = {
                { label = "Hit = Exp", stat = "hit", tag = "15%" },
                { label = "Haste", stat = "haste", tag = "8,097" },
                { label = "Crit", stat = "crit" },
                { label = "Mastery", stat = "mastery" },
                { label = "Haste", stat = "haste", tag = "post-cap" },
            },
            caps = {
                { stat = "hit_spell", label = "Spell Hit", kind = "pct", values = { { val = 15, label = "15%" } } },
                { stat = "haste", label = "Haste", kind = "rating", values = { { val = 8097, label = "8097" } } },
            },
            others = { "crit", "mastery" },
        },
        ["Destruction"] = {
            role = "caster",
            raw = "Hit = Exp (15%) > Mastery > Haste > Crit",
            prios = {
                { label = "Hit = Exp", stat = "hit", tag = "15%" },
                { label = "Mastery", stat = "mastery" },
                { label = "Haste", stat = "haste" },
                { label = "Crit", stat = "crit" },
            },
            caps = {
                { stat = "hit_spell", label = "Spell Hit", kind = "pct", values = { { val = 15, label = "15%" } } },
            },
            others = { "mastery", "haste", "crit" },
        },
    },
    ["Warrior"] = {
        ["Arms"] = {
            role = "melee",
            raw = "Hit (7.5%) = Exp (7.5%) > Crit > Mastery > Haste",
            prios = {
                { label = "Hit (7.5%) = Exp (7.5%)", stat = "hit" },
                { label = "Crit", stat = "crit" },
                { label = "Mastery", stat = "mastery" },
                { label = "Haste", stat = "haste" },
            },
            caps = {
                { stat = "hit_melee", label = "Hit", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
                { stat = "exp_melee", label = "Expertise", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
            },
            others = { "crit", "mastery", "haste" },
        },
        ["Fury"] = {
            role = "melee",
            raw = "Hit (7.5%) = Exp (7.5%) > Crit > Mastery > Haste",
            prios = {
                { label = "Hit (7.5%) = Exp (7.5%)", stat = "hit" },
                { label = "Crit", stat = "crit" },
                { label = "Mastery", stat = "mastery" },
                { label = "Haste", stat = "haste" },
            },
            caps = {
                { stat = "hit_melee", label = "Hit", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
                { stat = "exp_melee", label = "Expertise", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
            },
            others = { "crit", "mastery", "haste" },
        },
        ["Protection"] = {
            role = "tank",
            raw = "Hit (7.5%) = Exp (15%) > Parry > Dodge > Crit > Mastery > Haste",
            prios = {
                { label = "Hit (7.5%) = Exp (15%)", stat = "hit" },
                { label = "Parry", stat = "parry" },
                { label = "Dodge", stat = "dodge" },
                { label = "Crit", stat = "crit" },
                { label = "Mastery", stat = "mastery" },
                { label = "Haste", stat = "haste" },
            },
            caps = {
                { stat = "hit_melee", label = "Hit", kind = "pct", values = { { val = 7.5, label = "7.5%" } } },
                { stat = "exp_melee", label = "Expertise", kind = "pct", values = { { val = 15, label = "15%" } } },
            },
            others = { "parry", "dodge", "crit", "mastery", "haste" },
        },
    },
};
