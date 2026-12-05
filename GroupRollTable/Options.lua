local _, addon = ...

function addon.Settings()
    if type(GroupRollTableDB) ~= "table" then GroupRollTableDB = {} end
    return GroupRollTableDB
end

local options = CreateFrame("Frame", "GroupRollTableOptions", UIParent, "BackdropTemplate")
options:Hide()
options:SetSize(370, 400)
options:SetPoint("CENTER")
options:SetFrameStrata("FULLSCREEN_DIALOG")
options:EnableMouse(true)
options:SetClampedToScreen(true)
options:SetMovable(true)
options:RegisterForDrag("LeftButton")
options:SetScript("OnDragStart", options.StartMoving)
options:SetScript("OnDragStop", options.StopMovingOrSizing)
options:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 14, insets = { left = 3, right = 3, top = 3, bottom = 3 },
})
options:SetBackdropColor(0.055, 0.06, 0.075, 0.98)
options:SetBackdropBorderColor(0.66, 0.49, 0.24, 1)
tinsert(UISpecialFrames, "GroupRollTableOptions")

local function label(text, font, x, y)
    local region = options:CreateFontString(nil, "OVERLAY", font)
    region:SetPoint("TOPLEFT", x, -y)
    region:SetText(text)
end

local dice = "Interface\\Buttons\\UI-GroupLoot-Dice-Up"
local icon = options:CreateTexture(nil, "ARTWORK")
icon:SetPoint("TOPLEFT", 16, -13)
icon:SetSize(24, 24)
icon:SetTexture(dice)
label("Group Roll Table Options", "GameFontNormalLarge", 47, 17)
local close = CreateFrame("Button", nil, options, "UIPanelCloseButton")
close:SetPoint("TOPRIGHT", -4, -4)
close:SetScript("OnClick", function() options:Hide() end)

local checks = {}
local function checkbox(key, title, y, default)
    local check = CreateFrame("CheckButton", nil, options, "UICheckButtonTemplate")
    check:SetSize(24, 24)
    check:SetPoint("TOPLEFT", 17, -y)
    check.Text:SetText(title)
    check:SetHitRectInsets(0, -check.Text:GetStringWidth() - 4, 0, 0)
    check.default = default
    check:SetScript("OnClick", function(self)
        addon.Settings()[key] = self:GetChecked() == true
        addon.OptionsChanged(key)
    end)
    checks[key] = check
end

label("Roll history", "GameFontNormal", 18, 54)
checkbox("latestOnly", "Show only the latest item", 72, false)
label("The next roll replaces the item in both views.", "GameFontHighlightSmall", 45, 99)
checkbox("autoClearOnDungeonEntry", "Clear finished rolls on dungeon entry", 122, false)
label("Window", "GameFontNormal", 18, 209)
checkbox("autoOpen", "Open the table when a loot roll starts", 228, true)
checkbox("restoreOnNewRoll", "Restore minimized table on new rolls", 256, true)
checkbox("showMinimapButton", "Show minimap button", 284, true)
label("Open these options anytime with /rt options.", "GameFontDisableSmall", 19, 368)

local function stepper(key, title, y, low, high, step, default, render)
    label(title, "GameFontHighlight", 20, y + 5)
    local value = options:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    value:SetPoint("TOPLEFT", 203, -y - 5)
    value:SetWidth(108)
    local function arrow(x, caption, delta)
        local button = CreateFrame("Button", nil, options, "UIPanelButtonTemplate")
        button:SetSize(24, 22)
        button:SetPoint("TOPLEFT", x, -y)
        button:SetText(caption)
        button:SetScript("OnClick", function()
            local db = addon.Settings()
            db[key] = math.max(low, math.min(high, (db[key] or default) + delta))
            addon.OptionsChanged(key)
        end)
        return button
    end
    local less = arrow(178, "−", -step)
    local more = arrow(312, "+", step)
    return function(db)
        local current = db[key] or default
        render(value, current)
        less:SetEnabled(current > low)
        more:SetEnabled(current < high)
    end
end

local rarityLabels = { [0]="All rarities", "Common", "Uncommon", "Rare", "Epic", "Legendary" }
local updateRarity = stepper("minimumQuality", "Minimum item rarity", 159, 0, 5, 1, 0,
    function(label, quality)
        label:SetText(rarityLabels[quality])
        if quality == 0 then
            label:SetTextColor(HIGHLIGHT_FONT_COLOR:GetRGB())
        else
            local r, g, b = C_Item.GetItemQualityColor(quality)
            label:SetTextColor(r, g, b)
        end
    end)
local updateScale = stepper("scalePercent", "Roll table scale", 321, 70, 150, 5, 100,
    function(label, percent) label:SetText(percent .. "%") end)

function addon.RefreshOptions()
    local db = addon.Settings()
    for key, check in pairs(checks) do
        local value = db[key]
        if value == nil then value = check.default end
        check:SetChecked(value == true)
    end
    updateRarity(db)
    updateScale(db)
end
options:SetScript("OnShow", addon.RefreshOptions)

function addon.ToggleOptions()
    options:SetShown(not options:IsShown())
end

local launcher
function addon.RefreshMinimap()
    if not Minimap then return end
    if not launcher then
        launcher = CreateFrame("Button", "GroupRollTableMinimapButton", Minimap)
        launcher:SetSize(32, 32)
        launcher:SetFrameLevel(Minimap:GetFrameLevel() + 8)
        local face = launcher:CreateTexture(nil, "ARTWORK")
        face:SetSize(23, 23)
        face:SetPoint("CENTER")
        face:SetTexture(dice)
        local rim = launcher:CreateTexture(nil, "OVERLAY")
        rim:SetSize(54, 54)
        rim:SetPoint("TOPLEFT")
        rim:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
        launcher:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight", "ADD")

        local function place()
            local angle = addon.Settings().minimapAngle
            if type(angle) ~= "number" then angle = math.rad(210) end
            launcher:ClearAllPoints()
            launcher:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * Minimap:GetWidth() / 2,
                math.sin(angle) * Minimap:GetHeight() / 2)
        end
        local function followCursor()
            local cx, cy = Minimap:GetCenter()
            local w, h = Minimap:GetWidth(), Minimap:GetHeight()
            if not cx or not cy or w <= 0 or h <= 0 then return end
            local x, y = GetCursorPosition()
            local scale = Minimap:GetEffectiveScale()
            local dx, dy = (x / scale - cx) / w, (y / scale - cy) / h
            if dx == 0 and dy == 0 then return end
            addon.Settings().minimapAngle = math.atan2(dy, dx)
            place()
        end
        local dragged
        launcher:RegisterForDrag("LeftButton")
        launcher:SetScript("OnMouseDown", function() dragged = false end)
        launcher:SetScript("OnDragStart", function(self)
            dragged = true
            GameTooltip:Hide()
            self:SetScript("OnUpdate", followCursor)
        end)
        launcher:SetScript("OnDragStop", function(self)
            self:SetScript("OnUpdate", nil)
            followCursor()
        end)
        launcher:SetScript("OnClick", function() if not dragged then addon.ToggleOptions() end end)
        launcher:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_LEFT")
            GameTooltip:SetText("Group Roll Table")
            GameTooltip:AddLine("Click for options. Drag to move.", 1, 1, 1)
            GameTooltip:Show()
        end)
        local function hideTip(self)
            if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
        end
        launcher:SetScript("OnLeave", hideTip)
        launcher:SetScript("OnHide", function(self)
            self:SetScript("OnUpdate", nil)
            hideTip(self)
        end)
        Minimap:HookScript("OnSizeChanged", place)
        place()
    end
    launcher:SetShown(addon.Settings().showMinimapButton ~= false)
end
