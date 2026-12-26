BistooltipAddon = BistooltipAddon or {}
local AceConfigDialog = LibStub("AceConfigDialog-3.0")
local AceGUI = LibStub("AceGUI-3.0")
local LDB = LibStub("LibDataBroker-1.1", true)
local LDBIcon = LDB and LibStub("LibDBIcon-1.0", true)
local icon_loaded = false
local icon_name = "BisTooltipIcon"

Bistooltip_source_to_name = {
    ["wowsims"] = "WoWSims MoP",
    ["wowhead"] = "Wowhead MoP",
    ["wowtbc"] = "WoWTBC MoP"
}

Bistooltip_source_order = { "wowsims", "wowhead", "wowtbc" }

Bistooltip_source_to_url = {
    ["wowsims"] = "https://www.wowsims.com/mop/",
    ["wowhead"] = "https://www.wowhead.com/mop-classic/",
    ["wowtbc"] = "https://wowtbc.gg/mop/"
}

local db_defaults = {
    char = {
        class_index = 1,
        spec_index = 1,
        phase_index = 1,
        filter_specs = {},
        highlight_spec = {},
        data_source = "wowsims",
        minimap_icon = true,
        tooltip_with_ctrl = false,
        show_stats_panel = true
    }
}

local configTable = {
    type = "group",
    args = {
        minimap_icon = {
            name = "Show minimap icon",
            order = 0,
            desc = "Shows/hides minimap icon",
            type = "toggle",
            set = function(info, val)
                BistooltipAddon.db.char.minimap_icon = val
                if val == true then
                    if icon_loaded == true then
                        LDBIcon:Show(icon_name)
                    else
                        BistooltipAddon:addMapIcon()
                    end
                else
                    LDBIcon:Hide(icon_name)
                end
            end,
            get = function(info)
                return BistooltipAddon.db.char.minimap_icon
            end
        },
        filter_class_names = {
            name = "Hide class names",
            order = 1,
            desc = "Removes class name separators from item tooltips",
            type = "toggle",
            set = function(info, val)
                BistooltipAddon.db.char.filter_class_names = val
                if BistooltipAddon.RefreshTooltips then
                    BistooltipAddon:RefreshTooltips()
                end
            end,
            get = function(info)
                return BistooltipAddon.db.char.filter_class_names
            end
        },
        tooltip_with_ctrl = {
            name = "Show item tooltips with Ctrl",
            order = 2,
            desc = "Show item tooltips only when holding Ctrl key",
            type = "toggle",
            width = "double",
            set = function(info, val)
                BistooltipAddon.db.char.tooltip_with_ctrl = val
                if BistooltipAddon.RefreshTooltips then
                    BistooltipAddon:RefreshTooltips()
                end
            end,
            get = function(info)
                return BistooltipAddon.db.char.tooltip_with_ctrl
            end
        },
        data_source = {
            name = "Data source",
            order = 3,
            desc = "Changes BiS data source (WoWSims MoP, Wowhead MoP, or WoWTBC MoP)",
            type = "select",
            style = "dropdown",
            width = "double",
            values = Bistooltip_source_to_name,
            sorting = Bistooltip_source_order,
            set = function(info, key, val)
                BistooltipAddon.db.char.data_source = key
                BistooltipAddon:changeSpec(key)
            end,
            get = function(info, key)
                return BistooltipAddon.db.char.data_source
            end
        },
        filter_specs = {
            name = "Hide specs",
            order = 4,
            desc = "Removes unselected specs from item tooltips",
            type = "multiselect",
            values = {},
            set = function(info, key, val)
                local ci, si = strsplit(":", key)
                ci = tonumber(ci)
                si = tonumber(si)
                local cls = Bistooltip_classes and Bistooltip_classes[ci]
                if not cls then return end
                local class_name = cls.name
                local spec_name = cls.specs[si]
                if not spec_name then return end
                if not BistooltipAddon.db.char.filter_specs[class_name] then
                    BistooltipAddon.db.char.filter_specs[class_name] = {}
                end
                BistooltipAddon.db.char.filter_specs[class_name][spec_name] = val
                if BistooltipAddon.RefreshTooltips then
                    BistooltipAddon:RefreshTooltips()
                end
            end,
            get = function(info, key)
                local ci, si = strsplit(":", key)
                ci = tonumber(ci)
                si = tonumber(si)
                local cls = Bistooltip_classes and Bistooltip_classes[ci]
                if not cls then return true end
                local class_name = cls.name
                local spec_name = cls.specs[si]
                if not spec_name then return true end
                if not BistooltipAddon.db.char.filter_specs[class_name] then
                    BistooltipAddon.db.char.filter_specs[class_name] = {}
                end
                if BistooltipAddon.db.char.filter_specs[class_name][spec_name] == nil then
                    BistooltipAddon.db.char.filter_specs[class_name][spec_name] = true
                end
                return BistooltipAddon.db.char.filter_specs[class_name][spec_name]
            end
        },
        highlight_spec = {
            name = "Highlight spec",
            order = 5,
            desc = "Highlights selected spec in item tooltips",
            type = "multiselect",
            values = {},
            set = function(info, key, val)
                if val then
                    local ci, si = strsplit(":", key)
                    ci = tonumber(ci)
                    si = tonumber(si)
                    local cls = Bistooltip_classes and Bistooltip_classes[ci]
                    if not cls then return end
                    local class_name = cls.name
                    local spec_name = cls.specs[si]
                    if not spec_name then return end
                    BistooltipAddon.db.char.highlight_spec = {
                        key = key,
                        class_name = class_name,
                        spec_name = spec_name
                    }
                else
                    BistooltipAddon.db.char.highlight_spec = {}
                end

                if BistooltipAddon.RefreshTooltips then
                    BistooltipAddon:RefreshTooltips()
                end
            end,
            get = function(info, key)
                return BistooltipAddon.db.char.highlight_spec.key == key
            end
        }
    }
}

local function buildFilterSpecOptions()
    if type(Bistooltip_classes) ~= "table" then
        return
    end
    local filter_specs_options = {}
    for ci, class in ipairs(Bistooltip_classes) do
        local classIcons = Bistooltip_spec_icons[class.name]
        for si, spec in ipairs(class.specs) do
            local icon = (classIcons and classIcons[spec]) or "Interface\\Icons\\INV_Misc_QuestionMark"
            local option_val = "|T" .. icon .. ":16|t " .. class.name .. " " .. spec
            local option_key = ci .. ":" .. si
            filter_specs_options[option_key] = option_val
        end
    end
    configTable.args.filter_specs.values = filter_specs_options
    configTable.args.highlight_spec.values = filter_specs_options
end

local function migrateAddonDB()
    if not BistooltipAddon.db.char.version or BistooltipAddon.db.char.version < 7.0 then
        BistooltipAddon.db.char.version = 7.0
        BistooltipAddon.db.char.highlight_spec = {}
        BistooltipAddon.db.char.filter_specs = {}
        BistooltipAddon.db.char.class_index = 1
        BistooltipAddon.db.char.spec_index = 1
        BistooltipAddon.db.char.phase_index = 1
    end

    if not Bistooltip_source_to_name[BistooltipAddon.db.char.data_source] then
        BistooltipAddon.db.char.data_source = "wowsims"
    end
end

function BistooltipAddon:openConfigDialog()
    -- Standard 5.4.8 workaround: calling OpenToCategory twice ensures Blizzard's
    -- InterfaceOptionsFrame opens directly to the addon panel on first click.
    InterfaceOptionsFrame_OpenToCategory(BistooltipAddon.AceAddonName)
    InterfaceOptionsFrame_OpenToCategory(BistooltipAddon.AceAddonName)
end

local function isRealId(id)
    return id and id > 0
end

local function itemFaction(id)
    if type(Bistooltip_item_faction) == "table" then
        return Bistooltip_item_faction[id]
    end
    return nil
end

local function buildMirrorToMine(pf)
    local m = {}
    if type(Bistooltip_horde_to_ali) == "table" then
        for a, b in pairs(Bistooltip_horde_to_ali) do
            local fa = itemFaction(a)
            local fb = itemFaction(b)
            if fa == pf and fb and fb ~= pf then
                m[b] = a
            elseif fb == pf and fa and fa ~= pf then
                m[a] = b
            end
        end
    end
    return m
end

local function resolveId(id, mirror, pf)
    if mirror[id] then
        id = mirror[id]
    end
    if not isRealId(id) then
        return nil
    end
    local fr = itemFaction(id)
    if fr and pf and fr ~= pf then
        return nil
    end
    return id
end

local function groupBySlotName(slots)
    local g = {}
    for _, s in ipairs(slots) do
        local n = s.slot_name
        g[n] = g[n] or {}
        g[n][#g[n] + 1] = s
    end
    return g
end

local function packSlot(slot_name, enhs, result)
    local merged = { slot_name = slot_name, enhs = enhs or {} }
    for col = 1, 6 do
        merged[col] = result[col] or -1
    end
    return merged
end

local function mergeSlot(oldSlot, wsList, mirror, pf, pairedExcludeId)
    local result = {}
    local seen = {}
    local function add(id, allowPaired)
        id = resolveId(id, mirror, pf)
        if not id then return end
        if not allowPaired and pairedExcludeId and id == pairedExcludeId then
            return
        end
        if not seen[id] and #result < 6 then
            seen[id] = true
            result[#result + 1] = id
        end
    end

    local enhs = oldSlot.enhs
    if wsList then
        for j = 1, #wsList do
            local wsSlot = wsList[j]
            if j == 1 and wsSlot.enhs and #wsSlot.enhs > 0 then
                enhs = wsSlot.enhs
            end
            for col = 1, 6 do
                add(wsSlot[col], col == 1)
            end
        end
    end
    for col = 1, 6 do
        add(oldSlot[col], false)
    end
    return packSlot(oldSlot.slot_name, enhs, result)
end

local function translateSlots(slots, mirror, pf)
    if type(slots) ~= "table" then return slots end
    local out = {}
    for i, slot in ipairs(slots) do
        local result = {}
        local seen = {}
        for col = 1, 6 do
            local id = resolveId(slot[col], mirror, pf)
            if id and not seen[id] then
                seen[id] = true
                result[#result + 1] = id
            end
        end
        out[i] = packSlot(slot.slot_name, slot.enhs, result)
    end
    return out
end

local function mergeSpecPhase(wsSlots, oldSlots, mirror, pf)
    if type(oldSlots) ~= "table" then
        return translateSlots(wsSlots, mirror, pf)
    end
    local g = (type(wsSlots) == "table") and groupBySlotName(wsSlots) or nil

    -- Identify paired primary Top 1 IDs (Finger 1/2, Trinket 1/2) so Ring 1's BiS doesn't pollute Ring 2's alts
    local top1BySlot = {}
    for _, oldSlot in ipairs(oldSlots) do
        local name = oldSlot.slot_name
        local wsList = g and g[name] or nil
        local topId = (wsList and wsList[1] and resolveId(wsList[1][1], mirror, pf))
            or resolveId(oldSlot[1], mirror, pf)
        if topId then
            top1BySlot[name] = topId
        end
    end
    local pairedExclude = {
        ["Finger 1"] = top1BySlot["Finger 2"],
        ["Finger 2"] = top1BySlot["Finger 1"],
        ["Trinket 1"] = top1BySlot["Trinket 2"],
        ["Trinket 2"] = top1BySlot["Trinket 1"],
    }

    local out = {}
    local covered = {}
    for i, oldSlot in ipairs(oldSlots) do
        local name = oldSlot.slot_name
        local wsList = g and g[name] or nil
        covered[name] = true
        out[#out + 1] = mergeSlot(oldSlot, wsList, mirror, pf, pairedExclude[name])
    end
    if type(wsSlots) == "table" then
        for _, wsSlot in ipairs(wsSlots) do
            if not covered[wsSlot.slot_name] then
                covered[wsSlot.slot_name] = true
                local translated = translateSlots({ wsSlot }, mirror, pf)
                if translated and translated[1] then
                    out[#out + 1] = translated[1]
                end
            end
        end
    end
    return out
end

local function getPlayerFactionContext()
    local faction = UnitFactionGroup("player")
    local pf = (faction == "Horde") and 2 or 1
    return pf, buildMirrorToMine(pf)
end

local function assembleWowsimsBislists()
    local pf, mirror = getPlayerFactionContext()
    local primary = Bistooltip_wowsims_primary
    local fallback = Bistooltip_wowsims_bislists
    local active = {}

    if type(fallback) == "table" then
        for className, specs in pairs(fallback) do
            active[className] = active[className] or {}
            local wsClass = primary and primary[className]
            for specName, phases in pairs(specs) do
                active[className][specName] = active[className][specName] or {}
                local wsSpec = wsClass and wsClass[specName]
                for phaseName, oldSlots in pairs(phases) do
                    local wsSlots = wsSpec and wsSpec[phaseName]
                    active[className][specName][phaseName] = mergeSpecPhase(wsSlots, oldSlots, mirror, pf)
                end
            end
        end
    end

    if type(primary) == "table" then
        for className, specs in pairs(primary) do
            active[className] = active[className] or {}
            for specName, phases in pairs(specs) do
                active[className][specName] = active[className][specName] or {}
                for phaseName, wsSlots in pairs(phases) do
                    if active[className][specName][phaseName] == nil then
                        active[className][specName][phaseName] = translateSlots(wsSlots, mirror, pf)
                    end
                end
            end
        end
    end

    Bistooltip_bislists = active
end

local function assembleSimpleBislists(src)
    local pf, mirror = getPlayerFactionContext()
    local active = {}
    if type(src) == "table" then
        for className, specs in pairs(src) do
            active[className] = {}
            for specName, phases in pairs(specs) do
                active[className][specName] = {}
                for phaseName, slots in pairs(phases) do
                    active[className][specName][phaseName] = translateSlots(slots, mirror, pf)
                end
            end
        end
    end
    Bistooltip_bislists = active
end

local function enableSpec(spec_name)
    if spec_name == "wowtbc" then
        Bistooltip_classes = Bistooltip_wowtbc_classes
        Bistooltip_phases = Bistooltip_wowtbc_phases
        assembleSimpleBislists(Bistooltip_wowtbc_bislists)
    elseif spec_name == "wowhead" then
        Bistooltip_classes = Bistooltip_wh_classes
        Bistooltip_phases = Bistooltip_wh_phases
        assembleSimpleBislists(Bistooltip_wh_bislists)
    else
        Bistooltip_classes = Bistooltip_wowsims_classes
        Bistooltip_phases = Bistooltip_wowsims_phases
        assembleWowsimsBislists()
    end

    if type(Bistooltip_phases) ~= "table" then
        return
    end

    Bistooltip_phases_string = ""
    for i, phase in ipairs(Bistooltip_phases) do
        if i ~= 1 then
            Bistooltip_phases_string = Bistooltip_phases_string .. "/"
        end
        Bistooltip_phases_string = Bistooltip_phases_string .. phase
    end

    buildFilterSpecOptions()

    if BistooltipAddon.InvalidateEquipmentScan then
        BistooltipAddon:InvalidateEquipmentScan()
    end
end

function BistooltipAddon:addMapIcon()
    if BistooltipAddon.db.char.minimap_icon then
        icon_loaded = true
        local LDB = LibStub("LibDataBroker-1.1", true)
        local LDBIcon = LDB and LibStub("LibDBIcon-1.0", true)
        if LDB then
            local PC_MinimapBtn = LDB:NewDataObject(icon_name, {
                type = "launcher",
                text = icon_name,
                icon = "Interface\\Icons\\inv_weapon_glave_01",
                OnClick = function(_, button)
                    if button == "LeftButton" then
                        BistooltipAddon:createMainFrame()
                    end
                    if button == "RightButton" then
                        BistooltipAddon:openConfigDialog()
                    end
                end,
                OnTooltipShow = function(tt)
                    tt:AddLine(BistooltipAddon.AddonNameAndVersion)
                    tt:AddLine("|cffffff00Left click|r to open the BiS lists window")
                    tt:AddLine("|cffffff00Right click|r to open addon configuration window")
                end
            })
            if LDBIcon then
                LDBIcon:Register(icon_name, PC_MinimapBtn, BistooltipAddon.db.char)
            end
        end
    end
end

function BistooltipAddon:changeSpec(spec_name)
    if not Bistooltip_source_to_name[spec_name] then
        spec_name = "wowsims"
    end
    BistooltipAddon.db.char.data_source = spec_name
    enableSpec(spec_name)
    BistooltipAddon:initBislists()
    BistooltipAddon:reloadData()
    if BistooltipAddon.RefreshTooltips then
        BistooltipAddon:RefreshTooltips()
    end
end

function BistooltipAddon:initConfig()
    BistooltipAddon.db = LibStub("AceDB-3.0"):New("BisTooltipDB", db_defaults, "Default")

    migrateAddonDB()

    enableSpec(BistooltipAddon.db.char.data_source or "wowsims")

    buildFilterSpecOptions()

    LibStub("AceConfig-3.0"):RegisterOptionsTable(BistooltipAddon.AceAddonName, configTable)
    AceConfigDialog:AddToBlizOptions(BistooltipAddon.AceAddonName, BistooltipAddon.AceAddonName)
end
