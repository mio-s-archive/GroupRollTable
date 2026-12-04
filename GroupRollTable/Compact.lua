local _, addon = ...

addon.compactWidth = 252
local width = addon.compactWidth - 37
local cardHeight, playerHeight = 44, 22
local maxHeight = 6 * cardHeight

local function label(parent, font, x, y, w, align)
    local text = parent:CreateFontString(nil, "OVERLAY", font)
    text:SetPoint("TOPLEFT", x, -y)
    text:SetWidth(w)
    text:SetJustifyH(align or "LEFT")
    text:SetWordWrap(false)
    return text
end

local function icon(parent, x, y, size)
    local image = parent:CreateTexture(nil, "ARTWORK")
    image:SetPoint("TOPLEFT", x, -y)
    image:SetSize(size, size)
    return image
end

local function hideTip(owner)
    if GameTooltip:IsOwned(owner) then GameTooltip:Hide() end
end

local function hover(region, enter)
    region:SetMouseMotionEnabled(true)
    region:SetScript("OnEnter", enter)
    region:SetScript("OnLeave", hideTip)
    region:SetScript("OnHide", hideTip)
end

local function playerTip(row)
    local player = row.player
    if not player then return end
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    GameTooltip:SetText(player.name)
    local class = LOCALIZED_CLASS_NAMES_MALE[player.class]
    if class then GameTooltip:AddLine(class, 1, 1, 1) end
    GameTooltip:AddLine(player.choice .. "  " .. player.number, 1, 1, 1)
    if player.won then GameTooltip:AddLine("Winner", 1, 0.82, 0) end
    GameTooltip:Show()
end

local function itemTip(card)
    if not card.item.link then return end
    GameTooltip:SetOwner(card, "ANCHOR_RIGHT")
    GameTooltip:SetHyperlink(card.item.link)
    GameTooltip:Show()
end

local function makeResult(parent, left, top)
    local row = CreateFrame("Frame", nil, parent)
    row:SetPoint("TOPLEFT", left, -top)
    local w = width - left - 3
    row:SetSize(w, playerHeight)
    row.icon = icon(row, 0, 3, 15)
    row.icon:SetTexture("Interface\\WorldStateFrame\\Icons-Classes")
    row.name = label(row, "GameFontHighlight", 19, 3, w - 68)
    row.choiceIcon = icon(row, w - 47, 2, 16)
    row.number = label(row, "GameFontHighlight", w - 29, 3, 29, "RIGHT")
    hover(row, playerTip)
    return row
end

local function bindResult(row, player)
    row.player = player
    row:SetShown(player ~= nil)
    if not player then return end
    local coords = CLASS_ICON_TCOORDS[player.class]
    if coords then row.icon:SetTexCoord(unpack(coords)) end
    row.icon:SetShown(coords ~= nil)
    row.name:SetText(player.name)
    local color = RAID_CLASS_COLORS[player.class] or HIGHLIGHT_FONT_COLOR
    row.name:SetTextColor(color:GetRGB())
    if player.icon then row.choiceIcon:SetAtlas(player.icon) end
    row.choiceIcon:SetShown(player.icon ~= nil)
    row.number:SetText(player.number)
    if player.won then row.number:SetTextColor(1, 0.82, 0)
    else row.number:SetTextColor(1, 1, 1) end
    if GameTooltip:IsOwned(row) then playerTip(row) end
end

local function makeCard(parent, toggle)
    local card = CreateFrame("Button", nil, parent)
    card:SetSize(width, cardHeight)
    card:SetScript("OnClick", function(self) toggle(self.index) end)
    hover(card, itemTip)
    card.disclosure = icon(card, 0, 14, 14)
    card.portrait = icon(card, 17, 5, 33)
    card.portrait:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    card.title = label(card, "GameFontHighlightMedium", 56, 4, width - 59)
    card.status = label(card, "GameFontHighlight", 56, 23, width - 59)
    card.result = makeResult(card, 56, 20)
    card.result:SetMouseClickEnabled(false)
    local rule = card:CreateTexture(nil, "BACKGROUND")
    rule:SetPoint("BOTTOMLEFT", 17, 0)
    rule:SetSize(width - 20, 1)
    rule:SetColorTexture(1, 1, 1, 0.08)
    return card
end

local function identity(item)
    if not item.encounterID then return item end -- Preview drops have stable table identities.
    return item.encounterID .. ":" .. item.key .. ":" .. tostring(item.time)
end

function addon.CreateCompactView(panel)
    local view = CreateFrame("Frame", nil, panel)
    view:SetAllPoints(panel)
    local title = label(view, "GameFontNormal", 12, 11, addon.compactWidth - 158)
    local scroll = CreateFrame("ScrollFrame", "GroupRollTableCompactScroll", view, "UIPanelScrollFrameTemplate")
    scroll.scrollBarHideable = true
    scroll.ScrollBar:Hide()
    scroll:SetPoint("TOPLEFT", 9, -35)
    scroll:SetPoint("BOTTOMRIGHT", -28, 8)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(width, 1)
    scroll:SetScrollChild(content)
    local empty = label(content, "GameFontHighlightSmall", 0, 8, width, "CENTER")
    local items, cache, cards, rows = {}, {}, {}, {}
    local expanded, expandedIndex, extraHeight, viewport = nil, nil, 0, 1

    local function playersFor(index)
        if not cache[index] then cache[index] = addon.GetPlayers(items[index]) end
        return cache[index]
    end

    local function cardTop(index)
        local extra = expandedIndex and index > expandedIndex and extraHeight or 0
        return (index - 1) * cardHeight + extra
    end

    local function indexAt(offset)
        if expandedIndex and offset >= expandedIndex * cardHeight then
            if offset < expandedIndex * cardHeight + extraHeight then return expandedIndex end
            offset = offset - extraHeight
        end
        return math.floor(offset / cardHeight) + 1
    end

    local function toggle(index)
        local key = identity(items[index])
        local screenY = cardTop(index) - scroll:GetVerticalScroll()
        if expanded == key then expanded = nil else expanded = key end
        view:Display(items, view.preview, false, index, screenY)
    end

    local function render(offset)
        local used = 0
        for i = indexAt(offset), #items do
            local y = cardTop(i)
            if y >= offset + viewport then break end
            if y + cardHeight > offset then
                used = used + 1
                local card = cards[used] or makeCard(content, toggle)
                cards[used] = card
                local item = items[i]
                card.item, card.index = item, i
                card:SetPoint("TOPLEFT", 0, -y)
                card.title:SetText(item.link or "Unknown item")
                local image = item.link and C_Item.GetItemIconByID(item.link)
                if issecretvalue(image) then image = nil end
                card.portrait:SetTexture(image or item.fallbackIcon or 134400)
                card.disclosure:SetTexture(i == expandedIndex and "Interface\\Buttons\\UI-MinusButton-UP" or "Interface\\Buttons\\UI-PlusButton-UP")
                local winner
                for _, player in ipairs(playersFor(i)) do
                    if player.won then winner = player break end
                end
                bindResult(card.result, winner)
                card.status:SetShown(not winner)
                if not winner then
                    card.status:SetText(item.allPassed and "All passed" or item.finished and "Finished" or "Rolling…")
                    if item.finished or item.allPassed then card.status:SetTextColor(0.68, 0.68, 0.68)
                    else card.status:SetTextColor(1, 0.82, 0.35) end
                end
                card:Show()
                if GameTooltip:IsOwned(card) then hideTip(card); itemTip(card) end
            end
        end
        for i = used + 1, #cards do cards[i]:Hide() end
    end

    function view:Display(list, preview, resetScroll, clicked, screenY)
        local offset = scroll:GetVerticalScroll()
        local anchorIndex = indexAt(offset)
        local anchor = items[anchorIndex]
        local within = offset - cardTop(anchorIndex)
        local first = list[1] and identity(list[1])
        local latestOnly = addon.Settings().latestOnly
        local newLatest = latestOnly and first ~= (items[1] and identity(items[1]))
        if self.resetOnDisplay or self.preview ~= preview or newLatest then
            expanded = (preview or latestOnly) and first or nil
            anchor, offset = nil, 0
            self.resetOnDisplay = false
        end
        self.preview = preview
        items = list
        if not clicked then cache = {} end
        title:SetText(preview and "Loot Rolls · Test" or "Loot Rolls")
        expandedIndex = nil
        local anchorKey = anchor and identity(anchor)
        local anchorNew
        for i, item in ipairs(items) do
            local key = identity(item)
            if key == expanded then expandedIndex = i end
            if key == anchorKey then anchorNew = i end
        end
        if not expandedIndex then expanded = nil end
        local players = expandedIndex and playersFor(expandedIndex)
        extraHeight = players and math.max(1, #players) * playerHeight or 0
        local top = (expandedIndex or 0) * cardHeight
        for i, player in ipairs(players or {}) do
            local row = rows[i]
            if not row then
                row = makeResult(content, 32, 0)
                row.winnerTint = row:CreateTexture(nil, "BACKGROUND")
                row.winnerTint:SetPoint("TOPLEFT", -4, -1)
                row.winnerTint:SetPoint("BOTTOMRIGHT", 2, 1)
                row.winnerTint:SetColorTexture(0.94, 0.65, 0.16, 0.25)
                rows[i] = row
            end
            row:SetPoint("TOPLEFT", 32, -(top + (i - 1) * playerHeight))
            row.winnerTint:SetShown(player.won == true)
            bindResult(row, player)
        end
        for i = (players and #players or 0) + 1, #rows do rows[i]:Hide() end
        empty:SetShown(#items == 0 or (players and #players == 0) or false)
        empty:SetPoint("TOPLEFT", 0, -(top + 5))
        if #items == 0 then
            empty:SetText((addon.Settings().minimumQuality or 0) > 0 and "No rolls match your rarity setting." or "No group loot yet")
        else
            empty:SetText("Awaiting rolls")
        end
        local height = math.max(28, #items * cardHeight + extraHeight)
        viewport = math.min(height, maxHeight)
        panel:SetHeight(35 + viewport + 8)
        content:SetHeight(height)
        if clicked then offset = cardTop(clicked) - screenY
        elseif offset > 0 and anchorNew then offset = cardTop(anchorNew) + within
        elseif resetScroll or not anchorNew then offset = 0 end
        offset = math.max(0, math.min(offset, height - viewport))
        scroll:SetVerticalScroll(offset)
        render(offset)
    end
    scroll:HookScript("OnVerticalScroll", function(_, offset) render(offset) end)
    function view:Reset()
        self.resetOnDisplay = true
    end
    return view
end
