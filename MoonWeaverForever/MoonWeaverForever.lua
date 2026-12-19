-- MoonWeaver: WoW Forever 1.60.x
local RECIPE, FELCLOTH = 18560, 14256
-- Coordinates are approximate. Distance is straight-line, not travel time.
local wells = {
    { 1453, .356, .657, "Stormwind Park", "Alliance" },
    { 1457, .392, .860, "Darnassus (unverified)", "Alliance" },
    { 1440, .601, .728, "Ashenvale south" },
    { 1440, .592, .599, "Ashenvale Sentinel post", "Alliance" },
    { 1440, .536, .461, "Ashenvale Shael'dryn's well" },
    { 1440, .621, .510, "Ashenvale Raynewood Retreat", "Alliance" },
    { 1439, .377, .441, "Darkshore Auberdine", "Alliance" },
    { 1450, .461, .454, "Moonglade" },
    { 1450, .525, .414, "Moonglade Nighthaven" },
    { 1450, .486, .333, "Moonglade north" },
    { 1443, .676, .099, "Desolace Nijel's Point", "Alliance" },
    { 1431, .491, .335, "Duskwood Twilight Grove" },
    { 1442, .367, .079, "Stonetalon Peak", "Alliance" },
    { 1448, .323, .666, "Felwood Jadefire (corrupted)" },
    { 1448, .351, .597, "Felwood Jaedenar (corrupted)" },
    { 1451, .490, .377, "Silithus Cenarion Hold" },
    { 1444, .581, .441, "Feralas Dire Maul west (hostile)" },
    { 1444, .602, .463, "Feralas Dire Maul east (hostile)" },
    { 1438, .560, .620, "Teldrassil Dolanaar", "Alliance" },
    { 1444, .326, .439, "Feralas Feathermoon", "Alliance" },
    { 1444, .896, .463, "Feralas Thalanaar" },
}
local frame = CreateFrame("Frame")
local button = CreateFrame("Button", "MoonWeaverForeverButton", UIParent, "BackdropTemplate")
button:SetSize(190, 44)
button:SetPoint("CENTER", UIParent, "CENTER", 0, -180)
button:SetMovable(true)
button:EnableMouse(true)
button:RegisterForDrag("LeftButton")
button:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
button:SetBackdropColor(.08, .05, .16, .95)
button:SetBackdropBorderColor(.65, .5, .95, 1)
local text = button:CreateFontString(nil, "OVERLAY", "GameFontNormal")
text:SetPoint("CENTER")
text:SetText("Mooncloth ready!\nClick: nearest moonwell")
button:Hide()
local notified = false
local felclothWarned = false
local tradeSkillOpen = false
local recentCraftUntil = 0
local testState
local function say(message) print("|cffc3a6ffMoonWeaver Forever:|r " .. message) end
local function remaining()
    if testState then return math.max(0, testState.readyAt - time()) end
    return math.max(0, (MoonWeaverDB.readyAt or 0) - time())
end
local function status()
    if testState then
        if remaining() > 0 then return "TEST: Mooncloth cooldown approaching; simulated Felcloth: 0/2." end
        return "TEST: Mooncloth cooldown ready; simulated Felcloth: 0/2."
    end
    if not MoonWeaverDB.known then return "Open Tailoring once to detect your Mooncloth recipe." end
    local seconds = remaining()
    if seconds > 0 then
        local minutes = math.ceil(seconds / 60)
        return string.format("Mooncloth cooldown: %dd %dh %dm.", math.floor(minutes / 1440), math.floor(minutes / 60) % 24, minutes % 60)
    end
    local count = C_Item.GetItemCount(FELCLOTH, false, false) or 0
    return string.format("Mooncloth cooldown ready; Felcloth in bags: %d/2. A moonwell is required.", count)
end
local function refresh()
    if not MoonWeaverDB then return end
    if testState and time() >= testState.endsAt then
        notified, felclothWarned = testState.notified, testState.felclothWarned
        testState = nil
        say("Alert test finished.")
    end
    local seconds = remaining()
    local known = testState or MoonWeaverDB.known
    local ready = known and seconds <= 0
    if known and seconds > 0 and seconds <= 3600 and not felclothWarned then
        local count = testState and 0 or (C_Item.GetItemCount(FELCLOTH, false, false) or 0)
        if count < 2 then
            local message = string.format("Mooncloth is ready in %d min. Felcloth in bags: %d/2; get %d more!", math.ceil(seconds / 60), count, 2 - count)
            if testState then message = "TEST: " .. message end
            say(message)
            if UIErrorsFrame then UIErrorsFrame:AddMessage(message, 1, .7, .2) end
            if PlaySound and SOUNDKIT then PlaySound(SOUNDKIT.RAID_WARNING or 8959) end
            felclothWarned = true
        end
    elseif seconds > 3600 then
        felclothWarned = false
    end
    if ready then
        text:SetText(testState and "TEST: Mooncloth ready!\nClick: nearest moonwell" or "Mooncloth ready!\nClick: nearest moonwell")
        button:Show()
        if not notified then
            say(status())
            if PlaySound and SOUNDKIT then PlaySound(SOUNDKIT.RAID_WARNING or 8959) end
            notified = true
        end
    else
        button:Hide()
        notified = false
    end
end
local function scan()
    if not tradeSkillOpen or not C_TradeSkillUI or not C_TradeSkillUI.GetAllRecipeIDs then return end
    if C_TradeSkillUI.IsDataSourceChanging and C_TradeSkillUI.IsDataSourceChanging() then return end
    if C_TradeSkillUI.IsTradeSkillLinked and C_TradeSkillUI.IsTradeSkillLinked() then return end
    if C_TradeSkillUI.IsTradeSkillGuild and C_TradeSkillUI.IsTradeSkillGuild() then return end
    local ids = C_TradeSkillUI.GetAllRecipeIDs()
    if not ids then return end
    for _, id in ipairs(ids) do
        if id == RECIPE then
            local info = C_TradeSkillUI.GetRecipeInfo(id)
            if info and info.learned then
                local seconds = C_TradeSkillUI.GetRecipeCooldown(id)
                if not seconds or seconds <= 0 then
                    if time() < recentCraftUntil or (MoonWeaverDB.known and (MoonWeaverDB.readyAt or 0) > time()) then return end
                end
                MoonWeaverDB.known = true
                MoonWeaverDB.provisional = nil
                MoonWeaverDB.readyAt = time() + (seconds or 0)
                refresh()
            end
            return
        end
    end
end
local function waypoint()
    if not C_Map or not C_Map.GetBestMapForUnit or not CreateVector2D then say("Map position is unavailable."); return end
    local map = C_Map.GetBestMapForUnit("player")
    local pos = map and C_Map.GetPlayerMapPosition(map, "player")
    if not pos then say("Your map position is unavailable here. Try again outside."); return end
    local continent, world = C_Map.GetWorldPosFromMapPos(map, pos)
    if not continent or not world then say("Your world position is unavailable here. Try again outside."); return end
    local wx, wy = world:GetXY()
    local faction = UnitFactionGroup("player")
    local closest, best
    for _, well in ipairs(wells) do
        if (faction ~= "Horde" or well[5] ~= "Alliance") and C_Map.CanSetUserWaypointOnMap(well[1]) then
            local area, p = C_Map.GetWorldPosFromMapPos(well[1], CreateVector2D(well[2], well[3]))
            if area == continent and p then
                local x, y = p:GetXY()
                local distance = (x - wx)^2 + (y - wy)^2
                if not best or distance < best then closest, best = well, distance end
            end
        end
    end
    if not closest then say("No listed moonwell can be compared from this location. Try again on an outdoor continent."); return end
    if not C_Map.CanSetUserWaypointOnMap(closest[1]) then say("A map waypoint cannot be set in " .. closest[4] .. "."); return end
    local point = UiMapPoint.CreateFromCoordinates(closest[1], closest[2], closest[3])
    if C_Map.SetUserWaypoint(point) then
        if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then C_SuperTrack.SetSuperTrackedUserWaypoint(true) end
        say(string.format("Waypoint: %s (%.1f, %.1f). Straight-line closest; watch for guards and enemies.", closest[4], closest[2] * 100, closest[3] * 100))
    else
        say("Could not set the waypoint. " .. closest[4] .. string.format(" is at %.1f, %.1f.", closest[2] * 100, closest[3] * 100))
    end
end
button:SetScript("OnClick", waypoint)
button:SetScript("OnDragStart", function(self) self:StartMoving() end)
button:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local point, _, relativePoint, x, y = self:GetPoint()
    MoonWeaverDB.position = { point, relativePoint, x, y }
end)
button:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine("MoonWeaver Forever")
    GameTooltip:AddLine(status(), 1, 1, 1, true)
    GameTooltip:AddLine("Click to set a waypoint; drag to move.", .75, .7, 1, true)
    GameTooltip:Show()
end)
button:SetScript("OnLeave", function() GameTooltip:Hide() end)
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("TRADE_SKILL_SHOW")
frame:RegisterEvent("TRADE_SKILL_CLOSE")
frame:RegisterEvent("TRADE_SKILL_LIST_UPDATE")
frame:RegisterEvent("TRADE_SKILL_DATA_SOURCE_CHANGED")
frame:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
frame:SetScript("OnEvent", function(_, event, ...)
    if event == "ADDON_LOADED" then
        if ... ~= "MoonWeaverForever" then return end
        MoonWeaverDB = MoonWeaverDB or {}
        if not MoonWeaverDB.setupMessageShown then
            say("MoonWeaver Forever loaded. Open Tailoring to start tracking Mooncloth. Type /mw for help.")
            MoonWeaverDB.setupMessageShown = true
        end
        if MoonWeaverDB.provisional then
            MoonWeaverDB.known = nil
            MoonWeaverDB.readyAt = nil
            MoonWeaverDB.provisional = nil
        end
        if MoonWeaverDB.position then
            local p = MoonWeaverDB.position
            button:ClearAllPoints()
            button:SetPoint(p[1], UIParent, p[2], p[3], p[4])
        end
        C_Timer.After(2, refresh)
    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        local unit, _, spellID = ...
        if unit == "player" and (not issecretvalue or not issecretvalue(spellID)) and spellID == RECIPE then
            if testState then
                notified, felclothWarned = testState.notified, testState.felclothWarned
                testState = nil
                say("Alert test stopped because you crafted Mooncloth.")
            end
            MoonWeaverDB.known = true
            MoonWeaverDB.provisional = nil
            MoonWeaverDB.readyAt = time() + 342000
            recentCraftUntil = time() + 15
            refresh()
            C_Timer.After(2, scan)
        end
    elseif event == "TRADE_SKILL_CLOSE" then
        tradeSkillOpen = false
    else
        if event == "TRADE_SKILL_SHOW" then tradeSkillOpen = true end
        C_Timer.After(.5, scan)
    end
end)
local elapsed = 0
frame:SetScript("OnUpdate", function(_, delta)
    elapsed = elapsed + delta
    if elapsed >= 5 then elapsed = 0; refresh() end
end)
SLASH_MOONWEAVER1 = "/moonweaver"
SLASH_MOONWEAVER2 = "/mw"
SlashCmdList.MOONWEAVER = function(command)
    command = (command or ""):lower():match("^%s*(.-)%s*$")
    if command == "test" then
        if testState then say("Alert test is already running."); return end
        testState = { readyAt = time() + 15, endsAt = time() + 25, notified = notified, felclothWarned = felclothWarned }
        notified, felclothWarned = false, false
        say("Alert test started: simulated 0/2 Felcloth; ready alert in about 15 seconds.")
        refresh()
    elseif command == "well" then waypoint()
    elseif command == "reset" then
        MoonWeaverDB.position = nil
        button:ClearAllPoints()
        button:SetPoint("CENTER", UIParent, "CENTER", 0, -180)
        say("Button position reset.")
    else
        say(status())
        say("/mw well: nearest moonwell; /mw test: test alerts; /mw reset: reset button position.")
    end
end
