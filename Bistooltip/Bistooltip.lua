BistooltipAddon = BistooltipAddon or {}
local eventFrame = CreateFrame("Frame", nil, UIParent)
Bistooltip_phases_string = ""

local DUMMY_REFRESH_LINK = "|cff9d9d9d|Hitem:3299:0:0:0:0:0:0:0:90:0:0|h[Fractured Canine]|h|r"

local function specHighlighted(class_name, spec_name)
    local hl = BistooltipAddon.db and BistooltipAddon.db.char and BistooltipAddon.db.char.highlight_spec
    return hl and (hl.spec_name == spec_name and hl.class_name == class_name)
end

function BistooltipAddon:RefreshTooltips()
    local tooltips = { GameTooltip, ItemRefTooltip }
    for _, tt in ipairs(tooltips) do
        if tt and tt.IsShown and tt:IsShown() then
            local _, link = tt:GetItem()
            if link then
                tt:SetHyperlink(DUMMY_REFRESH_LINK)
                tt:SetHyperlink(link)
            end
        end
    end
end

local function specFiltered(class_name, spec_name)
    if specHighlighted(class_name, spec_name) then
        return false
    end
    if IsAltKeyDown() then
        return false
    end
    local classFilter = BistooltipAddon.db.char.filter_specs and BistooltipAddon.db.char.filter_specs[class_name]
    if classFilter then
        if classFilter[spec_name] == nil then
            classFilter[spec_name] = true
        end
        return not classFilter[spec_name]
    end
    return false
end

local function classNamesFiltered()
    return BistooltipAddon.db and BistooltipAddon.db.char and BistooltipAddon.db.char.filter_class_names
end

function searchIDInBislistsClassSpec(structure, id, class, spec)
    if type(structure) ~= "table" or type(Bistooltip_phases) ~= "table" then
        return nil
    end

    local classTbl = structure[class]
    local specTbl = classTbl and classTbl[spec]
    if type(specTbl) ~= "table" then
        return nil
    end

    local paths = {}
    local seen = {}

    for _, phase in ipairs(Bistooltip_phases) do
        local items = specTbl[phase]
        if type(items) == "table" then
            for _, itemData in ipairs(items) do
                if type(itemData) == "table" and itemData[1] then
                    for i, itemId in ipairs(itemData) do
                        if itemId == id then
                            local phaseLabel
                            if i == 1 then
                                phaseLabel = phase .. " BIS"
                            else
                                phaseLabel = phase .. " alt " .. i
                            end

                            if not seen[phaseLabel] then
                                table.insert(paths, phaseLabel)
                                seen[phaseLabel] = true
                            end
                        end
                    end
                end
            end
        end
    end

    if #paths > 0 then
        return table.concat(paths, " / ")
    else
        return nil
    end
end

local function caseInsensitivePairs(t)
    local keys = {}
    for k in pairs(t) do
        table.insert(keys, k)
    end
    table.sort(keys, function(a, b)
        return a:lower() < b:lower()
    end)
    local i = 0
    return function()
        i = i + 1
        local k = keys[i]
        if k then
            return k, t[k]
        end
    end
end

local function listContains(tbl, element)
    for _, value in pairs(tbl) do
        if value == element then
            return true
        end
    end
    return false
end

local DataStore_Inventory = _G.DataStore_Inventory

local function GetItemSource(itemId)
    -- Fast O(1) lookup from MoP 5.4.8 item source table
    if type(Bistooltip_item_sources) == "table" then
        local srcLabel = Bistooltip_item_sources[itemId]
        if srcLabel then
            return "|cFFFFFFFFSource:|r |cFF00FF00" .. srcLabel .. "|r"
        end
    end

    -- Legacy lootTable fallback (if user extends Loot_Sources.lua manually)
    if type(lootTable) == "table" then
        for zone, bosses in pairs(lootTable) do
            for boss, items in pairs(bosses) do
                if listContains(items, itemId) then
                    return "|cFFFFFFFFSource:|r |cFF00FF00[" .. zone .. "] - " .. boss .. "|r"
                end
            end
        end
    end

    -- Optional DataStore_Inventory fallback
    if type(DataStore_Inventory) == "table" and type(DataStore_Inventory.GetSource) == "function" then
        local Instance, Boss = DataStore_Inventory:GetSource(itemId)
        if Instance and Boss then
            return "|cFFFFFFFFSource:|r |cFF00FF00[" .. Instance .. "] - " .. Boss .. "|r"
        end
    end

    return nil
end

local function OnGameTooltipSetItem(tooltip)
    if not (BistooltipAddon.db and BistooltipAddon.db.char) then
        return
    end
    if BistooltipAddon.db.char.tooltip_with_ctrl and not IsControlKeyDown() then
        return
    end

    local _, link = tooltip:GetItem()
    if not link then
        return
    end

    local itemId = tonumber(string.match(link, "item:(%d+)"))
    if not itemId then
        return
    end

    for class, specs in caseInsensitivePairs(Bistooltip_spec_icons) do
        for spec, icon in caseInsensitivePairs(specs) do
            if spec ~= "classIcon" and not specFiltered(class, spec) then
                local foundPhases = searchIDInBislistsClassSpec(Bistooltip_bislists, itemId, class, spec)

                if foundPhases then
                    local isHighlight = specHighlighted(class, spec)
                    local iconString = string.format("|T%s:18|t", icon)

                    local lineText
                    if classNamesFiltered() then
                        lineText = string.format("%s %s", iconString, spec)
                    else
                        lineText = string.format("%s %s - %s", iconString, class, spec)
                    end

                    if isHighlight then
                        tooltip:AddDoubleLine(lineText, foundPhases, 0, 1, 0, 0, 1, 0)
                    else
                        tooltip:AddDoubleLine(lineText, foundPhases, 1, 1, 0, 1, 1, 0)
                    end
                end
            end
        end
    end

    local itemSource = GetItemSource(itemId)
    if itemSource then
        tooltip:AddLine(" ", 1, 1, 0)
        tooltip:AddLine(itemSource, 1, 1, 1)
    end
end

function BistooltipAddon:initBisTooltip()
    eventFrame:RegisterEvent("MODIFIER_STATE_CHANGED")
    eventFrame:SetScript("OnEvent", function(_, _, e_key)
        if GameTooltip:GetOwner() then
            if GameTooltip:GetOwner().hasItem then
                return
            end

            if e_key == "RALT" or e_key == "LALT" then
                local _, link = GameTooltip:GetItem()
                if link then
                    GameTooltip:SetHyperlink(DUMMY_REFRESH_LINK)
                    GameTooltip:SetHyperlink(link)
                end
            end
        end
    end)

    GameTooltip:HookScript("OnTooltipSetItem", OnGameTooltipSetItem)
    ItemRefTooltip:HookScript("OnTooltipSetItem", OnGameTooltipSetItem)
end
