local addonName, addon = ...

local panel = CreateFrame("Frame", "GroupRollTableWindow", UIParent, "BackdropTemplate")
panel:Hide()
panel:SetSize(524, 422)
panel:SetPoint("RIGHT", UIParent, "RIGHT", -36, 0)
panel:SetFrameStrata("DIALOG")
panel:SetClampedToScreen(true)
panel:SetMovable(true)
panel:EnableMouse(true)
panel:RegisterForDrag("LeftButton")
panel:SetScript("OnDragStart", panel.StartMoving)
local compactMode, minimized = false, false
local settings = addon.Settings

local function validPosition(pos)
    return type(pos) == "table" and type(pos.x) == "number" and type(pos.y) == "number"
end

local function rememberPosition()
    local x, top = panel:GetLeft(), panel:GetTop()
    if x and top then
        local scale = panel:GetScale()
        x = x * scale
        local y = top * scale - UIParent:GetHeight()
        settings().position = { x = x, y = y }
        panel:ClearAllPoints()
        panel:SetPoint("TOPLEFT", UIParent, "TOPLEFT", x / scale, y / scale)
    end
end
panel:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    rememberPosition()
end)
panel:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 14,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
})
panel:SetBackdropColor(0.055, 0.06, 0.075, 0.97)
panel:SetBackdropBorderColor(0.66, 0.49, 0.24, 1)

local function label(parent, font, x, y, width, align)
    local text = parent:CreateFontString(nil, "OVERLAY", font)
    text:SetPoint("TOPLEFT", x, y)
    text:SetWidth(width)
    text:SetJustifyH(align or "LEFT")
    text:SetWordWrap(false)
    return text
end

local function texture(parent, x, y, width, height, layer)
    local region = parent:CreateTexture(nil, layer or "ARTWORK")
    region:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    region:SetSize(width, height)
    return region
end

local dice = "Interface\\Buttons\\UI-GroupLoot-Dice-Up"
local detailView = CreateFrame("Frame", nil, panel)
detailView:SetAllPoints(panel)
local compactView = addon.CreateCompactView(panel)
compactView:Hide()
texture(detailView, 16, -10, 28, 28):SetTexture(dice)
local title = label(detailView, "GameFontNormalLarge", 49, -16, 191)
title:SetText("Group Roll Table")
local close = CreateFrame("Button", nil, panel, "UIPanelCloseButton")
close:SetPoint("TOPRIGHT", -4, -4)
close:SetScript("OnClick", function() panel:Hide() end)
local titleBar = CreateFrame("Frame", nil, panel)
titleBar:SetPoint("TOPLEFT", 10, -5)
titleBar:SetSize(174, 24)
texture(titleBar, 0, -2, 20, 20):SetTexture(dice)
label(titleBar, "GameFontNormal", 25, -5, 146):SetText("Group Roll Table")
titleBar:Hide()

local minimize = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
local closeWidth, closeHeight = close:GetSize()
minimize:SetSize(closeWidth - 4, closeHeight - 6)
minimize:SetPoint("RIGHT", close, "LEFT", -3, 0)
minimize:SetHitRectInsets(-2, -2, -3, -3)
local function goldStroke(width, height)
    local stroke = minimize:CreateTexture(nil, "OVERLAY")
    stroke:SetSize(width, height)
    stroke:SetPoint("CENTER")
    stroke:SetColorTexture(1, 0.82, 0, 1)
    return stroke
end
goldStroke(10, 2)
local plusStem = goldStroke(2, 10)

local layoutButton = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
layoutButton:SetSize(70, 20)
layoutButton:SetPoint("RIGHT", minimize, "LEFT", -4, 0)

texture(detailView, 12, -46, 500, 67, "BACKGROUND"):SetColorTexture(0.15, 0.12, 0.085, 1)
texture(detailView, 12, -113, 500, 1):SetColorTexture(0.65, 0.48, 0.23, 0.8)
local portraitBorder = texture(detailView, 20, -54, 51, 51, "BORDER")
portraitBorder:SetColorTexture(0.67, 0.50, 0.29, 1)
local portrait = texture(detailView, 22, -56, 47, 47)
portrait:SetTexCoord(0.07, 0.93, 0.07, 0.93)
local itemLink = label(detailView, "GameFontHighlightLarge", 83, -61, 418)
local context = label(detailView, "GameFontHighlightSmall", 84, -87, 417)
local itemHover = CreateFrame("Frame", nil, detailView)
itemHover:SetPoint("TOPLEFT", panel, "TOPLEFT", 12, -46)
itemHover:SetSize(500, 67)
itemHover:EnableMouse(true)

local function columnHeader(caption, x, width, align)
    label(detailView, "GameFontNormalSmall", x, -128, width, align):SetText(caption)
end
columnHeader("Player", 18, 188)
columnHeader("Roll type", 212, 145)
columnHeader("Roll", 361, 45, "RIGHT")
texture(detailView, 365, -124, 17, 17):SetTexture(dice)
columnHeader("Result", 421, 66)

local scroll = CreateFrame("ScrollFrame", "GroupRollTableScroll", detailView, "UIPanelScrollFrameTemplate")
scroll:SetPoint("TOPLEFT", 18, -149)
scroll:SetPoint("BOTTOMRIGHT", -36, 74)
local content = CreateFrame("Frame", nil, scroll)
content:SetSize(470, 1)
scroll:SetScrollChild(content)

local empty = label(detailView, "GameFontHighlight", 20, -190, 484, "CENTER")
local counter = label(detailView, "GameFontHighlightSmall", 161, -391, 202, "CENTER")

local function pageButton(caption, point, offset)
    local button = CreateFrame("Button", nil, detailView, "UIPanelButtonTemplate")
    button:SetSize(112, 24)
    button:SetPoint(point, panel, point, offset, 14)
    button:SetText(caption)
    return button
end
local previous = pageButton("Previous item", "BOTTOMLEFT", 16)
local nextItem = pageButton("Next item", "BOTTOMRIGHT", -16)
local clearFinished = CreateFrame("Button", nil, detailView, "UIPanelButtonTemplate")
clearFinished:SetSize(148, 20)
clearFinished:SetPoint("RIGHT", layoutButton, "LEFT", -4, 0)
clearFinished:SetText("Clear finished rolls")

local autoClear = CreateFrame("CheckButton", nil, detailView, "UICheckButtonTemplate")
autoClear:SetSize(22, 22)
autoClear:SetPoint("BOTTOMLEFT", 15, 44)
autoClear.Text:SetText("Clear finished rolls on dungeon entry")
autoClear:SetHitRectInsets(0, -autoClear.Text:GetStringWidth(), 0, 0)
autoClear:SetScript("OnClick", function(self)
    settings().autoClearOnDungeonEntry = self:GetChecked() == true
    addon.RefreshOptions()
end)

local simulateEntry = CreateFrame("Button", nil, detailView, "UIPanelButtonTemplate")
simulateEntry:SetSize(168, 22)
simulateEntry:SetPoint("BOTTOMRIGHT", -16, 44)
simulateEntry:SetText("Simulate dungeon entry")
simulateEntry:Hide()

local rows = {}
local items = {}
local selectedIndex = 0
local previewIndex
local previewItems
local previewSource
local function filterPreview()
    local db = settings()
    local selected = previewItems and previewItems[previewIndex]
    previewItems = {}
    previewIndex = 1
    for _, item in ipairs(previewSource) do
        if addon.MatchesRarity(item.link, db.minimumQuality) then
            if not item.cleared then
                previewItems[#previewItems + 1] = item
                if item == selected then previewIndex = #previewItems end
            end
            if db.latestOnly then break end
        end
    end
end
local function displayedItem()
    if previewIndex then return previewItems[previewIndex] end
    return items[selectedIndex]
end

local function showTooltip()
    local item = displayedItem()
    if item and item.link and item.link ~= "" then
        GameTooltip:SetOwner(itemHover, "ANCHOR_RIGHT")
        GameTooltip:SetHyperlink(item.link)
        GameTooltip:Show()
    end
end
itemHover:SetScript("OnEnter", showTooltip)
local function hideOwnedTooltip(owner)
    if GameTooltip:IsOwned(owner) then GameTooltip:Hide() end
end
itemHover:SetScript("OnLeave", hideOwnedTooltip)
itemHover:SetScript("OnHide", hideOwnedTooltip)
minimize:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:SetText(minimized and "Restore roll table" or "Minimize roll table")
    GameTooltip:Show()
end)
minimize:SetScript("OnLeave", hideOwnedTooltip)
minimize:SetScript("OnHide", hideOwnedTooltip)

local function showClassTooltip(owner)
    if owner.className then
        GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
        GameTooltip:SetText(owner.className)
        GameTooltip:Show()
    end
end

local function rowAt(index)
    if rows[index] then return rows[index] end
    local row = CreateFrame("Frame", nil, content)
    row:SetSize(470, 23)
    row:SetPoint("TOPLEFT", 0, -(index - 1) * 23)
    if index % 2 == 1 then
        local stripe = row:CreateTexture(nil, "BACKGROUND")
        stripe:SetAllPoints()
        stripe:SetColorTexture(1, 1, 1, 0.045)
    end
    row.winnerTint = texture(row, 0, 0, 470, 23, "BORDER")
    row.winnerTint:SetColorTexture(0.78, 0.54, 0.15, 0.17)
    row.classIcon = texture(row, 4, -3, 17, 17)
    row.classIcon:SetTexture("Interface\\WorldStateFrame\\Icons-Classes")
    row.classHover = CreateFrame("Frame", nil, row)
    row.classHover:SetAllPoints(row.classIcon)
    row.classHover:SetMouseMotionEnabled(true)
    row.classHover:SetScript("OnEnter", showClassTooltip)
    row.classHover:SetScript("OnLeave", hideOwnedTooltip)
    row.classHover:SetScript("OnHide", hideOwnedTooltip)
    row.name = label(row, "GameFontHighlight", 26, -4, 162)
    row.choiceIcon = texture(row, 194, -3, 17, 17)
    row.choice = label(row, "GameFontHighlight", 216, -4, 126)
    row.number = label(row, "GameFontHighlight", 343, -4, 45, "RIGHT")
    row.coin = texture(row, 403, -4, 15, 15)
    row.coin:SetAtlas("coin-gold")
    row.result = label(row, "GameFontNormal", 422, -4, 48)
    rows[index] = row
    return row
end

local function draw(resetScroll)
    if minimized then return end
    if previewIndex then filterPreview() end
    local list = previewIndex and previewItems or items
    simulateEntry:SetShown(previewIndex ~= nil and not compactMode)
    if compactMode then
        compactView:Display(list, previewIndex ~= nil, resetScroll)
        return
    end
    local item = displayedItem()
    local players = item and addon.GetPlayers(item) or {}
    local page = previewIndex or selectedIndex
    local count = #list
    itemLink:SetText(item and (item.link or "Unknown item") or "Group loot")
    local icon = item and item.link and C_Item.GetItemIconByID(item.link)
    if issecretvalue(icon) then icon = nil end
    portrait:SetTexture(icon or (item and (item.fallbackIcon or 134400)) or dice)
    local detail = item and item.encounter or ""
    if item and item.allPassed then detail = detail .. "  ·  All passed" end
    context:SetText(detail)
    for i, player in ipairs(players) do
        local row = rowAt(i)
        local coords = CLASS_ICON_TCOORDS[player.class]
        if coords then row.classIcon:SetTexCoord(unpack(coords)) end
        row.classIcon:SetShown(coords ~= nil)
        row.classHover.className = coords and LOCALIZED_CLASS_NAMES_MALE[player.class]
        row.classHover:SetShown(row.classHover.className ~= nil)
        if GameTooltip:IsOwned(row.classHover) then
            GameTooltip:SetText(row.classHover.className)
        end
        row.name:SetText(player.name)
        local nameColor = RAID_CLASS_COLORS[player.class] or HIGHLIGHT_FONT_COLOR
        row.name:SetTextColor(nameColor:GetRGB())
        row.choice:SetText(player.choice)
        if player.icon then row.choiceIcon:SetAtlas(player.icon) end
        row.choiceIcon:SetShown(player.icon ~= nil)
        row.number:SetText(player.number)
        row.result:SetText(player.won and "Winner" or "")
        row.coin:SetShown(player.won == true)
        row.winnerTint:SetShown(player.won == true)
        row:Show()
    end
    for i = #players + 1, #rows do rows[i]:Hide() end
    content:SetHeight(math.max(1, #players * 23))
    local offset = resetScroll and 0 or scroll:GetVerticalScroll()
    scroll:SetVerticalScroll(math.min(offset, math.max(0, content:GetHeight() - scroll:GetHeight())))
    empty:SetText(item and "No player rolls available." or
        (settings().minimumQuality or 0) > 0 and "No rolls match your rarity setting." or "No group loot in the current loot history.")
    empty:SetShown(#players == 0)
    counter:SetText(item and ("Item %d of %d"):format(page, count) or "")
    previous:SetEnabled(page > 1)
    nextItem:SetEnabled(page < count)
    previous:SetShown(not settings().latestOnly)
    nextItem:SetShown(not settings().latestOnly)
    counter:SetShown(not settings().latestOnly)
    local canClear = false
    for _, entry in ipairs(list) do
        if (previewIndex and addon.IsFinished(entry)) or (entry.finished and entry.time) then
            canClear = true
            break
        end
    end
    clearFinished:SetEnabled(canClear)
    if GameTooltip:IsOwned(itemHover) then
        GameTooltip:Hide()
        showTooltip()
    end
end

local followNewest = false
local function refresh(clear)
    if previewIndex then
        draw(true)
        return
    end
    local old = items[selectedIndex]
    local db = settings()
    items = addon.GetItems(clear, db.latestOnly, db.minimumQuality)
    if old and not followNewest then
        for i, item in ipairs(items) do
            if old.encounterID == item.encounterID and old.key == item.key then
                selectedIndex = i
                draw(false)
                return
            end
        end
    end
    selectedIndex = #items > 0 and 1 or 0
    local first = items[selectedIndex]
    draw(not (old and first and old.encounterID == first.encounterID and old.key == first.key))
end

local function clearFinishedPreviewRolls(list)
    local removed, total = 0, 0
    for _, item in ipairs(list) do
        if not item.cleared then
            total = total + 1
            if addon.IsFinished(item) then
                item.cleared = true
                removed = removed + 1
            end
        end
    end
    draw(true)
    return removed, total
end

clearFinished:SetScript("OnClick", function()
    if previewIndex then
        clearFinishedPreviewRolls(previewItems)
    else
        refresh(true)
    end
end)

simulateEntry:SetScript("OnClick", function()
    if not previewIndex then return end
    if settings().autoClearOnDungeonEntry ~= true then
        print("Auto-clear is off. Check 'Clear finished rolls on dungeon entry' to try it in the preview.")
        return
    end
    local removed, total = clearFinishedPreviewRolls(previewSource)
    print(("Dungeon entry simulated. Cleared %d of %d sample rolls."):format(removed, total))
end)

local function step(delta)
    if previewIndex then
        previewIndex = previewIndex + delta
    else
        selectedIndex = selectedIndex + delta
        followNewest = compactMode and selectedIndex == 1
    end
    draw(true)
end
previous:SetScript("OnClick", function() step(-1) end)
nextItem:SetScript("OnClick", function() step(1) end)

local function applyLayout()
    local db = settings()
    local scale = (db.scalePercent or 100) / 100
    panel:SetScale(scale)
    autoClear:SetChecked(db.autoClearOnDungeonEntry == true)
    compactMode = db.compact == true
    if not validPosition(db.position) then
        local pos = compactMode and db.compactPosition or db.detailPosition
        if not validPosition(pos) then
            pos = compactMode and db.detailPosition or db.compactPosition
        end
        if validPosition(pos) then db.position = pos end
    end
    minimized = db.minimized == true
    titleBar:SetShown(minimized)
    plusStem:SetShown(minimized)
    layoutButton:SetShown(not minimized)
    detailView:SetShown(not minimized and not compactMode)
    compactView:SetShown(not minimized and compactMode)
    layoutButton:SetText(compactMode and "Detailed" or "Compact")
    panel:SetWidth(compactMode and addon.compactWidth or 524)
    if minimized then panel:SetHeight(36)
    elseif not compactMode then panel:SetHeight(422) end
    panel:ClearAllPoints()
    local pos = db.position
    if validPosition(pos) then
        panel:SetPoint("TOPLEFT", UIParent, "TOPLEFT", pos.x / scale, pos.y / scale)
    elseif compactMode then
        panel:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 36, -120)
    else
        panel:SetPoint("RIGHT", UIParent, "RIGHT", -36, 0)
    end
end

function addon.OptionsChanged(key)
    addon.RefreshOptions()
    if key == "showMinimapButton" then addon.RefreshMinimap() end
    if not panel:IsShown() then return end
    if key == "scalePercent" and not validPosition(settings().position) then rememberPosition() end
    applyLayout()
    if key == "latestOnly" or key == "minimumQuality" then
        compactView:Reset()
        followNewest = true
        refresh()
    end
end

minimize:SetScript("OnClick", function()
    rememberPosition()
    settings().minimized = not minimized
    hideOwnedTooltip(minimize)
    applyLayout()
    draw(false)
end)

layoutButton:SetScript("OnClick", function()
    if not validPosition(settings().position) then rememberPosition() end
    settings().compact = not compactMode
    applyLayout()
    if compactMode and not previewIndex then
        followNewest = true
        refresh()
    else
        draw(true)
    end
end)

-- nil means no reliable location yet; false means outside a party dungeon.
local lastDungeon
local function onEnteringWorld(isLogin, isReload)
    local _, kind, difficulty, _, _, _, _, mapID = GetInstanceInfo()
    if issecretvalue(kind) or type(kind) ~= "string" or kind == "" then return end
    if kind ~= "party" then
        -- Releasing to an outdoor graveyard and running back continues the same run.
        local ghost = UnitIsGhost("player")
        if not issecretvalue(ghost) and not ghost then lastDungeon = false end
        return
    end
    if issecretvalue(mapID) or type(mapID) ~= "number" or mapID <= 0 then return end
    if issecretvalue(difficulty) or type(difficulty) ~= "number" then return end
    local dungeon = mapID .. ":" .. difficulty
    local entered = lastDungeon ~= nil and lastDungeon ~= dungeon and not isLogin and not isReload
    lastDungeon = dungeon
    if entered and settings().autoClearOnDungeonEntry == true then
        addon.GetItems(true)
    end
end

local function releaseNumber(label)
    if type(label) ~= "string" then return end
    -- Direct GitHub installs use the Forever ZIP filename as their version label.
    label = label:gsub("^GroupRollTable%-", ""):gsub("%-forever%.zip$", "")
    return label:match("^v?(%d+%.%d+%.%d+)$")
end

local function isNewerRelease(latest, loaded)
    local installed = loaded:gmatch("%d+")
    for part in latest:gmatch("%d+") do
        local new, old = tonumber(part), tonumber(installed())
        if new ~= old then return new > old end
    end
    return false
end

local function printVersion()
    local version = C_AddOns.GetAddOnMetadata(addonName, "Version")
    local message = "Group Roll Table " .. version
    local updates = type(WOWUP_DATA) == "table" and WOWUP_DATA.updateAddonsList
    if type(updates) == "table" then
        local entry = updates[addonName] or updates["Group Roll Table"]
        local latest = type(entry) == "table" and releaseNumber(entry[2])
        local loaded = releaseNumber(version)
        if latest and loaded and isNewerRelease(latest, loaded) then
            message = message .. " — Version " .. latest .. " is available in WowUp."
        end
    end
    print(message)
end

local function queueRefresh()
    panel:SetScript("OnUpdate", function(self)
        self:SetScript("OnUpdate", nil)
        refresh()
    end)
end

local function restoreForNewRoll()
    local db = settings()
    if not db.minimized or db.restoreOnNewRoll == false then return end
    db.minimized = false
    followNewest = true
    compactView:Reset()
    hideOwnedTooltip(minimize)
    if panel:IsShown() then applyLayout() end
end

local function onRollStart(rollID, retry)
    if not panel:IsShown() and settings().autoOpen == false then return end
    if retry then
        local left = GetLootRollTimeLeft(rollID)
        if issecretvalue(left) or type(left) ~= "number" or left <= 0 then return end
    end
    local minimum = settings().minimumQuality or 0
    if minimum > 0 then
        if issecretvalue(rollID) or type(rollID) ~= "number" then return end
        local _, _, _, quality = GetLootRollItemInfo(rollID)
        if issecretvalue(quality) then return end
        if quality == nil then
            local link = GetLootRollItemLink(rollID)
            if not issecretvalue(link) then quality = addon.ItemQuality(link) end
        end
        if quality == nil then
            C_Timer.After(0.25, function() onRollStart(rollID, true) end)
            return
        end
        if quality < minimum then return end
    end
    if previewIndex or not panel:IsShown() then followNewest = true end
    previewIndex = nil
    restoreForNewRoll()
    if panel:IsShown() then queueRefresh() else panel:Show() end
end

local events = { "LOOT_HISTORY_UPDATE_DROP", "LOOT_HISTORY_UPDATE_ENCOUNTER" }
panel:RegisterEvent("PLAYER_LOGIN")
panel:RegisterEvent("START_LOOT_ROLL")
panel:RegisterEvent("LOOT_HISTORY_CLEAR_HISTORY")
panel:RegisterEvent("PLAYER_ENTERING_WORLD")
panel:SetScript("OnEvent", function(self, event, ...)
    if event == "PLAYER_LOGIN" then
        addon.RefreshMinimap()
        printVersion()
        self:UnregisterEvent(event)
        return
    end
    if event == "PLAYER_ENTERING_WORLD" then
        onEnteringWorld(...)
        if not self:IsShown() then return end
    end
    if event == "LOOT_HISTORY_CLEAR_HISTORY" then
        GroupRollTableCleared = nil
        if not self:IsShown() then return end
    end
    if event == "START_LOOT_ROLL" then
        local rollID = ...
        onRollStart(rollID)
        return
    end
    if previewIndex then return end
    -- Multiple drops may change in a single frame.
    queueRefresh()
end)
panel:SetScript("OnShow", function(self)
    applyLayout()
    if compactMode then followNewest = true end
    for _, event in ipairs(events) do self:RegisterEvent(event) end
    refresh()
end)
panel:SetScript("OnHide", function(self)
    compactView:Reset()
    previewIndex = nil
    followNewest = false
    for _, event in ipairs(events) do self:UnregisterEvent(event) end
    self:SetScript("OnUpdate", nil)
    if GameTooltip:IsOwned(itemHover) then GameTooltip:Hide() end
end)

SLASH_GROUPROLLTABLE1 = "/rolltable"
SLASH_GROUPROLLTABLE2 = "/grt"
SLASH_GROUPROLLTABLE3 = "/rt"
local function startPreview(nextRoll)
    compactView:Reset()
    local sample = addon.sampleItems[1]
    if nextRoll and previewIndex then
        for i, original in ipairs(addon.sampleItems) do
            if original.link == previewSource[1].link then
                previewSource[1].rollInfos = CopyTable(original.rollInfos)
                previewSource[1].encounter = original.encounter
                previewSource[1].allPassed = original.allPassed
                sample = addon.sampleItems[i % #addon.sampleItems + 1]
                break
            end
        end
        for i, item in ipairs(previewSource) do
            if item.link == sample.link then table.remove(previewSource, i) break end
        end
        table.insert(previewSource, 1, CopyTable(sample))
    else
        previewSource = CopyTable(addon.sampleItems)
    end
    previewItems = nil
    previewIndex = 1
    local rolling = previewSource[1]
    if addon.MatchesRarity(rolling.link, settings().minimumQuality) then restoreForNewRoll() end
    rolling.allPassed = false
    rolling.encounter = sample.encounter .. " · In progress"
    for _, player in ipairs(rolling.rollInfos) do
        player.state = Enum.EncounterLootDropRollState.NoRoll
        player.roll = nil
        player.isWinner = nil
    end
    if panel:IsShown() then draw(true) else panel:Show() end

    local nextPlayer, elapsed = 1, 0
    panel:SetScript("OnUpdate", function(self, delta)
        elapsed = elapsed + delta
        if elapsed < 2 then return end
        elapsed = 0
        local roll = sample.rollInfos[nextPlayer]
        if roll then
            local player = rolling.rollInfos[nextPlayer]
            player.state, player.roll = roll.state, roll.roll
            nextPlayer = nextPlayer + 1
        else
            for i, player in ipairs(rolling.rollInfos) do
                player.isWinner = sample.rollInfos[i].isWinner
            end
            rolling.encounter = sample.encounter
            rolling.allPassed = sample.allPassed
            self:SetScript("OnUpdate", nil)
        end
        draw(false)
    end)
end

SlashCmdList.GROUPROLLTABLE = function(message)
    local command = (message or ""):lower():match("^%s*(.-)%s*$")
    if command == "version" then
        printVersion()
    elseif command == "options" then
        addon.ToggleOptions()
    elseif command == "test" then
        startPreview()
    elseif command == "test next" then
        startPreview(true)
    elseif previewIndex then
        panel:SetScript("OnUpdate", nil)
        previewIndex = nil
        if compactMode then followNewest = true end
        refresh()
    else
        panel:SetShown(not panel:IsShown())
    end
end
