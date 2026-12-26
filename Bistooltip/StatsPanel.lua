BistooltipAddon = BistooltipAddon or {}
local AceGUI = LibStub("AceGUI-3.0")

local PANEL_WIDTH = 268
local PANEL_PADDING_X = 14
local PANEL_TOP_OFFSET = 30
local PANEL_BOTTOM_PADDING = 14

local CR_HIT_MELEE = _G.CR_HIT_MELEE or 6
local CR_HIT_RANGED = _G.CR_HIT_RANGED or 7
local CR_HIT_SPELL = _G.CR_HIT_SPELL or 8
local CR_CRIT_MELEE = _G.CR_CRIT_MELEE or 9
local CR_CRIT_RANGED = _G.CR_CRIT_RANGED or 10
local CR_CRIT_SPELL = _G.CR_CRIT_SPELL or 11
local CR_HASTE_MELEE = _G.CR_HASTE_MELEE or 18
local CR_HASTE_RANGED = _G.CR_HASTE_RANGED or 19
local CR_HASTE_SPELL = _G.CR_HASTE_SPELL or 20
local CR_MASTERY = _G.CR_MASTERY or 26

local READY_ICON = "|TInterface\\RaidFrame\\ReadyCheck-Ready:12:12:0:0|t"

local CLASS_TO_TOKEN = {
    ["Death knight"] = "DEATHKNIGHT",
    ["Druid"] = "DRUID",
    ["Hunter"] = "HUNTER",
    ["Mage"] = "MAGE",
    ["Monk"] = "MONK",
    ["Paladin"] = "PALADIN",
    ["Priest"] = "PRIEST",
    ["Rogue"] = "ROGUE",
    ["Shaman"] = "SHAMAN",
    ["Warlock"] = "WARLOCK",
    ["Warrior"] = "WARRIOR",
}

local STAT_COLORS = {
    hit = { 0.35, 0.78, 1.00 },
    hit_spell = { 0.35, 0.78, 1.00 },
    hit_melee = { 0.35, 0.78, 1.00 },
    hit_ranged = { 0.35, 0.78, 1.00 },
    exp = { 0.35, 0.78, 1.00 },
    exp_melee = { 0.35, 0.78, 1.00 },
    exp_ranged = { 0.35, 0.78, 1.00 },
    haste = { 1.00, 0.78, 0.25 },
    crit = { 1.00, 0.48, 0.45 },
    mastery = { 0.78, 0.56, 1.00 },
    spirit = { 0.45, 0.72, 1.00 },
    dodge = { 0.52, 0.88, 0.68 },
    parry = { 0.52, 0.88, 0.68 },
}

local STAT_DISPLAY_NAMES = {
    haste = "Haste",
    crit = "Crit",
    mastery = "Mastery",
    spirit = "Spirit",
    dodge = "Dodge",
    parry = "Parry",
    hit = "Hit",
    exp = "Expertise",
}

local side_widget = nil
local parent_main_frame = nil
local content_holder = nil
local active_class = nil
local active_spec = nil
local stat_event_frame = nil
local aura_throttle_pending = false
local aura_throttle_elapsed = 0

-- Saved original widget properties to restore cleanly before AceGUI:Release
local orig_close_button = nil
local orig_close_shown = nil
local orig_status_bg = nil
local orig_status_shown = nil
local orig_title_frame = nil
local orig_title_mouse = nil
local orig_movable = nil
local closing_stats_panel = false

-- Reusable child widget pools (avoids frame leaks on repeated refreshes)
local font_strings = {}
local textures = {}
local status_bars = {}
local used_fs = 0
local used_tex = 0
local used_bars = 0

local function formatComma(num)
    local n = math.floor((tonumber(num) or 0) + 0.5)
    local sign = ""
    if n < 0 then
        sign = "-"
        n = -n
    end
    local s = tostring(n)
    local formatted = s
    while true do
        local next_s, k = string.gsub(formatted, "^(%d+)(%d%d%d)", "%1,%2")
        formatted = next_s
        if k == 0 then
            break
        end
    end
    return sign .. formatted
end

local function formatPct(num)
    return string.format("%.2f%%", tonumber(num) or 0)
end

local function colorHex(r, g, b)
    return string.format("|cff%02x%02x%02x", math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5))
end

local function getBaseFont()
    if parent_main_frame and parent_main_frame.titletext and parent_main_frame.titletext.GetFont then
        local path, _, flags = parent_main_frame.titletext:GetFont()
        if path and path ~= "" then
            return path, flags or ""
        end
    end
    if GameFontNormal and GameFontNormal.GetFont then
        local path, _, flags = GameFontNormal:GetFont()
        if path and path ~= "" then
            return path, flags or ""
        end
    end
    return "Fonts\\FRIZQT__.TTF", ""
end

local function isSameClassAsPlayer(className)
    local _, playerToken = UnitClass("player")
    if not playerToken or not className then
        return false
    end
    return CLASS_TO_TOKEN[className] == playerToken
end

local function readPlayerStatValue(statKey, role, wantKind)
    if statKey == "hit_spell" then
        local ratingBonus = (GetCombatRatingBonus and GetCombatRatingBonus(CR_HIT_SPELL)) or 0
        local spellMod = (GetSpellHitModifier and GetSpellHitModifier()) or 0
        return ratingBonus + spellMod
    elseif statKey == "hit_melee" then
        local ratingBonus = (GetCombatRatingBonus and GetCombatRatingBonus(CR_HIT_MELEE)) or 0
        local hitMod = (GetHitModifier and GetHitModifier()) or 0
        return ratingBonus + hitMod
    elseif statKey == "hit_ranged" then
        local ratingBonus = (GetCombatRatingBonus and GetCombatRatingBonus(CR_HIT_RANGED)) or 0
        local hitMod = (GetHitModifier and GetHitModifier()) or 0
        return ratingBonus + hitMod
    elseif statKey == "exp_melee" then
        if GetExpertise then
            local mh = GetExpertise()
            return mh or 0
        end
        return 0
    elseif statKey == "exp_ranged" then
        if GetExpertise then
            local mh, _, ranged = GetExpertise()
            return ranged or mh or 0
        end
        return 0
    elseif statKey == "haste" then
        if wantKind == "rating" then
            local cr = CR_HASTE_SPELL
            if role == "melee" or role == "tank" then
                cr = CR_HASTE_MELEE
            elseif role == "ranged" then
                cr = CR_HASTE_RANGED
            end
            return (GetCombatRating and GetCombatRating(cr)) or 0
        else
            if role == "caster" or role == "healer" then
                return (UnitSpellHaste and UnitSpellHaste("player")) or (GetHaste and GetHaste()) or 0
            elseif role == "ranged" then
                return (GetRangedHaste and GetRangedHaste()) or (GetHaste and GetHaste()) or 0
            else
                return (GetMeleeHaste and GetMeleeHaste()) or (GetHaste and GetHaste()) or 0
            end
        end
    elseif statKey == "crit" then
        if wantKind == "rating" then
            local cr = CR_CRIT_SPELL
            if role == "melee" or role == "tank" then
                cr = CR_CRIT_MELEE
            elseif role == "ranged" then
                cr = CR_CRIT_RANGED
            end
            return (GetCombatRating and GetCombatRating(cr)) or 0
        else
            if role == "caster" or role == "healer" then
                if GetSpellCritChance then
                    local minCrit = GetSpellCritChance(2) or 0
                    for i = 3, 7 do
                        local c = GetSpellCritChance(i)
                        if c and c < minCrit then
                            minCrit = c
                        end
                    end
                    return minCrit
                end
                return 0
            elseif role == "ranged" then
                return (GetRangedCritChance and GetRangedCritChance()) or 0
            else
                return (GetCritChance and GetCritChance()) or 0
            end
        end
    elseif statKey == "mastery" then
        if wantKind == "rating" then
            return (GetCombatRating and GetCombatRating(CR_MASTERY)) or 0
        else
            return (GetMasteryEffect and GetMasteryEffect()) or 0
        end
    elseif statKey == "spirit" then
        if UnitStat then
            local _, effective = UnitStat("player", 5)
            return effective or 0
        end
        return 0
    elseif statKey == "dodge" then
        return (GetDodgeChance and GetDodgeChance()) or 0
    elseif statKey == "parry" then
        return (GetParryChance and GetParryChance()) or 0
    end
    return 0
end

local function formatOtherStatDisplay(statKey, role)
    if statKey == "spirit" then
        return formatComma(readPlayerStatValue("spirit", role, "rating"))
    elseif statKey == "haste" then
        return string.format("%.1f%%", readPlayerStatValue("haste", role, "pct"))
    elseif statKey == "crit" then
        return string.format("%.1f%%", readPlayerStatValue("crit", role, "pct"))
    elseif statKey == "mastery" then
        return string.format("%.1f%%", readPlayerStatValue("mastery", role, "pct"))
    elseif statKey == "dodge" then
        return string.format("%.1f%%", readPlayerStatValue("dodge", role, "pct"))
    elseif statKey == "parry" then
        return string.format("%.1f%%", readPlayerStatValue("parry", role, "pct"))
    end
    return "-"
end

local function resetPool()
    for i = 1, used_fs do
        local fs = font_strings[i]
        fs:Hide()
        fs:ClearAllPoints()
        fs:SetWidth(0)
        fs:SetText("")
    end
    for i = 1, used_tex do
        local t = textures[i]
        t:Hide()
        t:ClearAllPoints()
    end
    for i = 1, used_bars do
        local b = status_bars[i]
        b:Hide()
        b:ClearAllPoints()
    end
    used_fs = 0
    used_tex = 0
    used_bars = 0
end

local function acquireFS(fontPath, size, flags, r, g, b, justifyH)
    used_fs = used_fs + 1
    local fs = font_strings[used_fs]
    if not fs then
        fs = content_holder:CreateFontString(nil, "OVERLAY")
        fs:SetShadowOffset(1, -1)
        fs:SetShadowColor(0, 0, 0, 0.85)
        font_strings[used_fs] = fs
    end
    fs:SetFont(fontPath, size, flags or "")
    fs:SetTextColor(r or 1, g or 1, b or 1, 1)
    fs:SetJustifyH(justifyH or "LEFT")
    fs:SetJustifyV("TOP")
    fs:SetWordWrap(false)
    fs:Show()
    return fs
end

local function acquireDivider(yOffset, innerWidth)
    used_tex = used_tex + 1
    local line = textures[used_tex]
    if not line then
        line = content_holder:CreateTexture(nil, "ARTWORK")
        line:SetTexture("Interface\\Buttons\\WHITE8X8")
        textures[used_tex] = line
    end
    line:SetVertexColor(1, 1, 1, 0.14)
    line:SetHeight(1)
    line:SetWidth(innerWidth)
    line:SetPoint("TOPLEFT", content_holder, "TOPLEFT", 0, -yOffset)
    line:Show()
    return line
end

local function acquireBar(yOffset, innerWidth, pct, r, g, b)
    used_bars = used_bars + 1
    local bar = status_bars[used_bars]
    if not bar then
        bar = CreateFrame("StatusBar", nil, content_holder)
        bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
        bar:SetMinMaxValues(0, 100)
        local bg = bar:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints(bar)
        bg:SetTexture("Interface\\Buttons\\WHITE8X8")
        bg:SetVertexColor(0.08, 0.08, 0.10, 0.90)
        bar._bg = bg
        status_bars[used_bars] = bar
    end
    bar:SetSize(innerWidth, 4)
    bar:SetPoint("TOPLEFT", content_holder, "TOPLEFT", 0, -yOffset)
    bar:SetStatusBarColor(r, g, b, 0.95)
    bar:SetValue(math.max(0, math.min(100, pct)))
    bar:Show()
    return bar
end

local function shouldShowStatsPanel()
    if not (BistooltipAddon.db and BistooltipAddon.db.char) then
        return true
    end
    if BistooltipAddon.db.char.show_stats_panel == nil then
        BistooltipAddon.db.char.show_stats_panel = true
    end
    return BistooltipAddon.db.char.show_stats_panel
end

local function applyPanelHeight(neededHeight)
    if not (side_widget and side_widget.frame and parent_main_frame and parent_main_frame.frame) then
        return
    end
    local maxH = parent_main_frame.frame:GetHeight() or 590
    if maxH < 200 then
        maxH = 400
    end
    local finalH = math.min(neededHeight, maxH)
    if finalH < 160 then
        finalH = 160
    end
    side_widget:SetWidth(PANEL_WIDTH)
    side_widget:SetHeight(finalH)
end

local function renderStatsContent()
    if not (side_widget and side_widget.frame and content_holder) then
        return
    end
    if not shouldShowStatsPanel() then
        side_widget.frame:Hide()
        return
    end
    side_widget.frame:Show()

    resetPool()

    local fontPath, fontFlags = getBaseFont()
    local innerWidth = PANEL_WIDTH - (PANEL_PADDING_X * 2)
    local y = 0

    -- Spec subtitle with icon
    local iconPath = nil
    if Bistooltip_spec_icons and active_class and active_spec and Bistooltip_spec_icons[active_class] then
        iconPath = Bistooltip_spec_icons[active_class][active_spec]
    end
    local subText = (active_class or "") .. " - " .. (active_spec or "")
    if iconPath then
        subText = "|T" .. iconPath .. ":13:13:0:0|t " .. subText
    end
    local subFS = acquireFS(fontPath, 12, fontFlags, 0.90, 0.90, 0.92, "LEFT")
    subFS:SetWidth(innerWidth)
    subFS:SetPoint("TOPLEFT", content_holder, "TOPLEFT", 0, -y)
    subFS:SetText(subText)
    y = y + 18

    acquireDivider(y, innerWidth)
    y = y + 8

    local specData = Bistooltip_stat_prios
        and active_class
        and Bistooltip_stat_prios[active_class]
        and active_spec
        and Bistooltip_stat_prios[active_class][active_spec]

    if not specData then
        local emptyFS = acquireFS(fontPath, 11, fontFlags, 0.7, 0.7, 0.7, "LEFT")
        emptyFS:SetWidth(innerWidth)
        emptyFS:SetPoint("TOPLEFT", content_holder, "TOPLEFT", 0, -y)
        emptyFS:SetText("No stat priority data for this spec.")
        y = y + 24
        applyPanelHeight(PANEL_TOP_OFFSET + y + PANEL_BOTTOM_PADDING)
        return
    end

    -- 1. Priority list (ordered highest -> lowest)
    local prioHdr = acquireFS(fontPath, 10, fontFlags, 0.62, 0.62, 0.66, "LEFT")
    prioHdr:SetWidth(innerWidth)
    prioHdr:SetPoint("TOPLEFT", content_holder, "TOPLEFT", 0, -y)
    prioHdr:SetText("STAT PRIORITY (HIGHEST TO LOWEST)")
    y = y + 15

    for idx, entry in ipairs(specData.prios or {}) do
        local col = STAT_COLORS[entry.stat] or { 0.92, 0.92, 0.94 }
        local leftFS = acquireFS(fontPath, 12, fontFlags, 1, 1, 1, "LEFT")
        leftFS:SetPoint("TOPLEFT", content_holder, "TOPLEFT", 0, -y)
        leftFS:SetText("|cff888890" .. idx .. ".|r " .. colorHex(col[1], col[2], col[3]) .. entry.label .. "|r")

        if entry.tag and entry.tag ~= "" then
            local rightFS = acquireFS(fontPath, 11, fontFlags, 0.74, 0.74, 0.78, "RIGHT")
            rightFS:SetPoint("TOPRIGHT", content_holder, "TOPRIGHT", 0, -(y + 1))
            rightFS:SetText(entry.tag)
        end
        y = y + 16
    end

    local sameClass = isSameClassAsPlayer(active_class)
    local caps = specData.caps or {}

    -- 2. Caps section (only if spec has caps)
    if #caps > 0 then
        y = y + 5
        acquireDivider(y, innerWidth)
        y = y + 8

        local capHdrL = acquireFS(fontPath, 10, fontFlags, 0.62, 0.62, 0.66, "LEFT")
        capHdrL:SetPoint("TOPLEFT", content_holder, "TOPLEFT", 0, -y)
        capHdrL:SetText("CAPS")

        local capHdrR = acquireFS(fontPath, 10, fontFlags, 0.62, 0.62, 0.66, "RIGHT")
        capHdrR:SetPoint("TOPRIGHT", content_holder, "TOPRIGHT", 0, -y)
        capHdrR:SetText(sameClass and "CURRENT / CAP" or "OBJECTIVE")
        y = y + 15

        for _, cap in ipairs(caps) do
            local col = STAT_COLORS[cap.stat] or { 1, 0.82, 0 }
            local values = cap.values or {}
            local isPct = (cap.kind == "pct")

            local nameFS = acquireFS(fontPath, 12, fontFlags, col[1], col[2], col[3], "LEFT")
            nameFS:SetPoint("TOPLEFT", content_holder, "TOPLEFT", 0, -y)
            nameFS:SetText(cap.label)

            if sameClass and #values > 0 then
                local current = readPlayerStatValue(cap.stat, specData.role, cap.kind)
                -- Choose next unreached breakpoint, or highest if all reached
                local targetObj = values[#values]
                for _, bp in ipairs(values) do
                    if current + 0.005 < bp.val then
                        targetObj = bp
                        break
                    end
                end
                local target = targetObj.val
                local met = (current + 0.005 >= target)
                local pctFill = (target > 0) and ((current / target) * 100) or 100
                local sr, sg, sb
                if met then
                    sr, sg, sb = 0.22, 0.85, 0.48
                elseif pctFill >= 80 then
                    sr, sg, sb = 1.00, 0.78, 0.22
                else
                    sr, sg, sb = 0.96, 0.38, 0.36
                end

                local curStr = isPct and formatPct(current) or formatComma(current)
                local tgtStr = isPct and string.format("%g%%", target) or formatComma(target)
                local tailStr
                if met then
                    tailStr = " " .. READY_ICON
                else
                    local diff = current - target
                    if isPct then
                        tailStr = string.format(" %s(%.2f%%)|r", colorHex(sr, sg, sb), diff)
                    else
                        tailStr = string.format(" %s(%s)|r", colorHex(sr, sg, sb), formatComma(diff))
                    end
                end

                local valFS = acquireFS(fontPath, 11, fontFlags, 1, 1, 1, "RIGHT")
                valFS:SetPoint("TOPRIGHT", content_holder, "TOPRIGHT", 0, -(y + 1))
                valFS:SetText(colorHex(sr, sg, sb) .. curStr .. "|r|cff777780 / |r|cffccccd2" .. tgtStr .. "|r" .. tailStr)

                y = y + 15
                acquireBar(y, innerWidth, pctFill, sr, sg, sb)
                y = y + 7

                -- Multi-breakpoint compact breakdown line
                if #values > 1 then
                    local bpParts = {}
                    for _, bp in ipairs(values) do
                        local ok = (current + 0.005 >= bp.val)
                        if ok then
                            bpParts[#bpParts + 1] = "|cff38d97a" .. bp.label .. "|r"
                        elseif bp == targetObj then
                            bpParts[#bpParts + 1] = "|cffffd100>" .. bp.label .. "|r"
                        else
                            bpParts[#bpParts + 1] = "|cff777780" .. bp.label .. "|r"
                        end
                    end
                    local bpFS = acquireFS(fontPath, 10, fontFlags, 0.8, 0.8, 0.8, "LEFT")
                    bpFS:SetWidth(innerWidth)
                    bpFS:SetPoint("TOPLEFT", content_holder, "TOPLEFT", 0, -y)
                    bpFS:SetText(table.concat(bpParts, "  |cff55555e/|r  "))
                    y = y + 13
                end
                y = y + 3
            else
                -- Viewing another class: show target cap(s) cleanly without misleading stats
                local tgtLabels = {}
                for _, bp in ipairs(values) do
                    tgtLabels[#tgtLabels + 1] = isPct and bp.label or formatComma(bp.val)
                end
                local valFS = acquireFS(fontPath, 11, fontFlags, 0.85, 0.85, 0.88, "RIGHT")
                valFS:SetPoint("TOPRIGHT", content_holder, "TOPRIGHT", 0, -(y + 1))
                valFS:SetText(table.concat(tgtLabels, " / "))
                y = y + 16
            end
        end
    end

    -- 3. Other current stats (only when viewing player's own class)
    local others = specData.others or {}
    if sameClass and #others > 0 then
        y = y + 4
        acquireDivider(y, innerWidth)
        y = y + 8

        local othHdr = acquireFS(fontPath, 10, fontFlags, 0.62, 0.62, 0.66, "LEFT")
        othHdr:SetWidth(innerWidth)
        othHdr:SetPoint("TOPLEFT", content_holder, "TOPLEFT", 0, -y)
        othHdr:SetText(#caps > 0 and "OTHER STATS" or "CURRENT STATS")
        y = y + 15

        local colGap = 12
        local colW = math.floor((innerWidth - colGap) / 2)
        for i = 1, #others, 2 do
            local leftKey = others[i]
            local rightKey = others[i + 1]

            local lName = acquireFS(fontPath, 11, fontFlags, 0.68, 0.68, 0.72, "LEFT")
            lName:SetPoint("TOPLEFT", content_holder, "TOPLEFT", 0, -y)
            lName:SetText(STAT_DISPLAY_NAMES[leftKey] or leftKey)

            local lVal = acquireFS(fontPath, 11, fontFlags, 0.94, 0.94, 0.96, "RIGHT")
            lVal:SetPoint("TOPRIGHT", content_holder, "TOPLEFT", colW, -y)
            lVal:SetText(formatOtherStatDisplay(leftKey, specData.role))

            if rightKey then
                local rName = acquireFS(fontPath, 11, fontFlags, 0.68, 0.68, 0.72, "LEFT")
                rName:SetPoint("TOPLEFT", content_holder, "TOPLEFT", colW + colGap, -y)
                rName:SetText(STAT_DISPLAY_NAMES[rightKey] or rightKey)

                local rVal = acquireFS(fontPath, 11, fontFlags, 0.94, 0.94, 0.96, "RIGHT")
                rVal:SetPoint("TOPRIGHT", content_holder, "TOPRIGHT", 0, -y)
                rVal:SetText(formatOtherStatDisplay(rightKey, specData.role))
            end
            y = y + 15
        end
    elseif not sameClass then
        y = y + 4
        acquireDivider(y, innerWidth)
        y = y + 7
        local infoFS = acquireFS(fontPath, 10, fontFlags, 0.60, 0.60, 0.64, "LEFT")
        infoFS:SetWidth(innerWidth)
        infoFS:SetWordWrap(true)
        infoFS:SetPoint("TOPLEFT", content_holder, "TOPLEFT", 0, -y)
        infoFS:SetText("Live stats are shown when viewing your own class.")
        y = y + (infoFS:GetStringHeight() or 12) + 4
    end

    -- 4. Optional healer Spirit note
    if specData.note and specData.note ~= "" then
        y = y + 4
        acquireDivider(y, innerWidth)
        y = y + 7
        local noteFS = acquireFS(fontPath, 10, fontFlags, 0.62, 0.62, 0.66, "LEFT")
        noteFS:SetWidth(innerWidth)
        noteFS:SetWordWrap(true)
        noteFS:SetPoint("TOPLEFT", content_holder, "TOPLEFT", 0, -y)
        noteFS:SetText(specData.note)
        y = y + (noteFS:GetStringHeight() or 22) + 2
    end

    applyPanelHeight(PANEL_TOP_OFFSET + y + PANEL_BOTTOM_PADDING)
end

local function registerStatEvents()
    if not stat_event_frame then
        stat_event_frame = CreateFrame("Frame")
    end
    stat_event_frame:RegisterEvent("UNIT_STATS")
    stat_event_frame:RegisterEvent("COMBAT_RATING_UPDATE")
    stat_event_frame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
    stat_event_frame:RegisterEvent("MASTERY_UPDATE")
    stat_event_frame:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED")
    stat_event_frame:RegisterEvent("UNIT_AURA")

    stat_event_frame:SetScript("OnEvent", function(_, event, unit)
        if not side_widget then
            return
        end
        if (event == "UNIT_STATS" or event == "UNIT_AURA") and unit ~= "player" then
            return
        end
        if event == "UNIT_AURA" then
            aura_throttle_pending = true
            aura_throttle_elapsed = 0
            stat_event_frame:SetScript("OnUpdate", function(self, elapsed)
                aura_throttle_elapsed = aura_throttle_elapsed + elapsed
                if aura_throttle_elapsed >= 0.25 then
                    self:SetScript("OnUpdate", nil)
                    if aura_throttle_pending and side_widget then
                        aura_throttle_pending = false
                        renderStatsContent()
                    end
                end
            end)
            return
        end
        renderStatsContent()
    end)
end

local function unregisterStatEvents()
    aura_throttle_pending = false
    if stat_event_frame then
        stat_event_frame:UnregisterAllEvents()
        stat_event_frame:SetScript("OnEvent", nil)
        stat_event_frame:SetScript("OnUpdate", nil)
    end
end

local function ensureSideWidget()
    if side_widget then
        return true
    end
    if not (parent_main_frame and parent_main_frame.frame) then
        return false
    end

    side_widget = AceGUI:Create("Frame")
    side_widget:SetTitle("Stat Priority & Caps")
    side_widget:SetStatusText("")
    side_widget:EnableResize(false)
    side_widget:SetWidth(PANEL_WIDTH)
    side_widget:SetHeight(320)

    local sf = side_widget.frame
    orig_movable = sf:IsMovable()
    if sf._bistooltip_titleIcon then
        sf._bistooltip_titleIcon:Hide()
    end
    if sf.SetMinResize then
        sf:SetMinResize(200, 120)
    end
    sf:SetMovable(false)
    sf:SetParent(parent_main_frame.frame)
    sf:SetFrameStrata(parent_main_frame.frame:GetFrameStrata())
    sf:SetFrameLevel(parent_main_frame.frame:GetFrameLevel())
    sf:ClearAllPoints()
    sf:SetPoint("TOPLEFT", parent_main_frame.frame, "TOPRIGHT", 2, 0)

    -- Disable dragging on side panel header so it stays anchored to main_frame
    if side_widget.titletext and side_widget.titletext.GetParent then
        orig_title_frame = side_widget.titletext:GetParent()
        orig_title_mouse = orig_title_frame:IsMouseEnabled()
        orig_title_frame:EnableMouse(false)
    end

    -- Hide AceGUI status bar and default Close button on the side panel
    if side_widget.statustext and side_widget.statustext.GetParent then
        orig_status_bg = side_widget.statustext:GetParent()
        orig_status_shown = orig_status_bg:IsShown()
        orig_status_bg:Hide()
    end

    orig_close_button = nil
    orig_close_shown = nil
    if sf.GetChildren then
        for _, child in ipairs({ sf:GetChildren() }) do
            if child.GetObjectType and child:GetObjectType() == "Button"
                and child.GetText and child:GetText() == CLOSE then
                orig_close_button = child
                orig_close_shown = child:IsShown()
                child:Hide()
                break
            end
        end
    end

    if not content_holder then
        content_holder = CreateFrame("Frame", nil, sf)
    else
        content_holder:SetParent(sf)
    end
    content_holder:SetFrameStrata(sf:GetFrameStrata())
    content_holder:SetFrameLevel(sf:GetFrameLevel() + 2)
    content_holder:ClearAllPoints()
    content_holder:SetPoint("TOPLEFT", sf, "TOPLEFT", PANEL_PADDING_X, -PANEL_TOP_OFFSET)
    content_holder:SetPoint("BOTTOMRIGHT", sf, "BOTTOMRIGHT", -PANEL_PADDING_X, PANEL_BOTTOM_PADDING)
    content_holder:Show()

    return true
end

function BistooltipAddon:CreateStatsPanel(mainFrame, className, specName)
    BistooltipAddon:CloseStatsPanel()
    if not (mainFrame and mainFrame.frame) then
        return
    end

    parent_main_frame = mainFrame
    active_class = className
    active_spec = specName

    if not shouldShowStatsPanel() then
        return
    end

    if ensureSideWidget() then
        registerStatEvents()
        renderStatsContent()
    end
end

function BistooltipAddon:UpdateStatsPanel(className, specName)
    active_class = className
    active_spec = specName
    if side_widget and shouldShowStatsPanel() then
        renderStatsContent()
    end
end

function BistooltipAddon:SyncStatsPanelHeight(mainFrame)
    if mainFrame then
        parent_main_frame = mainFrame
    end
    if side_widget and shouldShowStatsPanel() then
        renderStatsContent()
    end
end

function BistooltipAddon:ToggleStatsPanel()
    if not (BistooltipAddon.db and BistooltipAddon.db.char) then
        return false
    end
    local nextState = not shouldShowStatsPanel()
    BistooltipAddon.db.char.show_stats_panel = nextState
    if nextState then
        if ensureSideWidget() then
            registerStatEvents()
            renderStatsContent()
        end
    else
        unregisterStatEvents()
        if side_widget and side_widget.frame then
            side_widget.frame:Hide()
        end
    end
    return nextState
end

function BistooltipAddon:IsStatsPanelShown()
    return shouldShowStatsPanel()
end

function BistooltipAddon:CloseStatsPanel()
    if closing_stats_panel then
        return
    end
    closing_stats_panel = true
    unregisterStatEvents()

    if content_holder then
        resetPool()
        content_holder:Hide()
        content_holder:SetParent(UIParent)
    end

    if side_widget then
        local widget = side_widget
        side_widget = nil

        -- Restore AceGUI pooled Frame state before releasing
        if orig_close_button and orig_close_shown then
            orig_close_button:Show()
        end
        if orig_status_bg and orig_status_shown then
            orig_status_bg:Show()
        end
        if orig_title_frame and orig_title_mouse ~= nil then
            orig_title_frame:EnableMouse(orig_title_mouse)
        end
        if widget.frame then
            if widget.frame.SetMinResize then
                widget.frame:SetMinResize(400, 200)
            end
            widget.frame:SetMovable(orig_movable ~= false)
            widget.frame:SetParent(UIParent)
        end

        orig_close_button = nil
        orig_close_shown = nil
        orig_status_bg = nil
        orig_status_shown = nil
        orig_title_frame = nil
        orig_title_mouse = nil
        orig_movable = nil

        AceGUI:Release(widget)
    end

    parent_main_frame = nil
    closing_stats_panel = false
end
