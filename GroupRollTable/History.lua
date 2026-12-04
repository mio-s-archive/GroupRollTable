local _, addon = ...

local states = Enum.EncounterLootDropRollState
local isRetail = WOW_PROJECT_MAINLINE and WOW_PROJECT_ID == WOW_PROJECT_MAINLINE
local labels = {
    [states.NeedMainSpec] = isRetail and "Need (main spec)" or "Need",
    [states.NeedOffSpec] = isRetail and "Need (off spec)" or "Need",
    [states.Greed] = "Greed",
    [states.NoRoll] = "No roll",
    [states.Pass] = "Pass",
}

local function value(raw)
    if not issecretvalue(raw) then
        return raw
    end
end

local choiceIcons = {
    [states.NeedMainSpec] = "lootroll-icon-need",
    [states.NeedOffSpec] = "lootroll-icon-need",
    [states.Greed] = "lootroll-icon-greed",
    [states.Pass] = "lootroll-icon-pass",
}

if isRetail and states.Transmog then
    labels[states.Transmog] = "Transmog"
    choiceIcons[states.Transmog] = "lootroll-icon-transmog"
end

local previewLabel = "Preview · Simulated group rolls"
addon.sampleItems = {
    {
        link = "|cff0070dd|Hitem:7230|h[Smite's Mighty Hammer]|h|r",
        encounter = previewLabel,
        fallbackIcon = "Interface\\Icons\\INV_Hammer_09",
        rollInfos = {
            { playerName = "Brannic", playerClass = "WARRIOR", state = states.NeedMainSpec, roll = 83, isWinner = true },
            { playerName = "Tobin", playerClass = "MAGE", state = states.Greed, roll = 98 },
            { playerName = "Mira", playerClass = "ROGUE", state = states.NeedMainSpec, roll = 64 },
        },
    },
    {
        link = "|cff0070dd|Hitem:5191|h[Cruel Barb]|h|r",
        encounter = previewLabel,
        fallbackIcon = "Interface\\Icons\\INV_Sword_24",
        rollInfos = {
            { playerName = "Mira", playerClass = "ROGUE", state = states.NeedMainSpec, roll = 94, isWinner = true },
            { playerName = "Brannic", playerClass = "WARRIOR", state = states.NeedMainSpec, roll = 68 },
            { playerName = "Sylva", playerClass = "HUNTER", state = states.Greed, roll = 73 },
            { playerName = "Tobin", playerClass = "MAGE", state = states.Greed, roll = 57 },
            { playerName = "Nessa", playerClass = "WARLOCK", state = states.Pass },
        },
    },
    {
        link = "|cff0070dd|Hitem:5198|h[Cookie's Stirring Rod]|h|r",
        encounter = previewLabel,
        fallbackIcon = "Interface\\Icons\\INV_Wand_04",
        allPassed = true,
        rollInfos = {
            { playerName = "Nessa", playerClass = "WARLOCK", state = states.Pass },
            { playerName = "Sylva", playerClass = "HUNTER", state = states.Pass },
            { playerName = "Tobin", playerClass = "MAGE", state = states.Pass },
        },
    },
    {
        link = "|cff0070dd|Hitem:5193|h[Cape of the Brotherhood]|h|r",
        encounter = previewLabel,
        fallbackIcon = "Interface\\Icons\\INV_Misc_Cape_08",
        rollInfos = {
            { playerName = "Sylva", playerClass = "HUNTER", state = states.NeedMainSpec, roll = 87, isWinner = true },
            { playerName = "Mira", playerClass = "ROGUE", state = states.NeedMainSpec, roll = 54 },
        },
    },
    {
        link = "|cff1eff00|Hitem:5196|h[Smite's Reaver]|h|r",
        encounter = previewLabel,
        fallbackIcon = "Interface\\Icons\\INV_Axe_22",
        rollInfos = {
            { playerName = "Mira", playerClass = "ROGUE", state = states.Greed, roll = 89, isWinner = true },
            { playerName = "Tobin", playerClass = "MAGE", state = states.Greed, roll = 62 },
            { playerName = "Brannic", playerClass = "WARRIOR", state = states.Pass },
        },
    },
    {
        link = "|cff0070dd|Hitem:5194|h[Taskmaster Axe]|h|r",
        encounter = previewLabel,
        fallbackIcon = "Interface\\Icons\\INV_Axe_06",
        rollInfos = {
            { playerName = "Brannic", playerClass = "WARRIOR", state = states.NeedMainSpec, roll = 42, isWinner = true },
            { playerName = "Sylva", playerClass = "HUNTER", state = states.Greed, roll = 92 },
        },
    },
    {
        link = "|cff1eff00|Hitem:5199|h[Smelting Pants]|h|r",
        encounter = previewLabel,
        fallbackIcon = "Interface\\Icons\\INV_Pants_02",
        rollInfos = {
            { playerName = "Nessa", playerClass = "WARLOCK", state = states.Greed, roll = 76, isWinner = true },
            { playerName = "Mira", playerClass = "ROGUE", state = states.Greed, roll = 31 },
        },
    },
    {
        link = "|cff0070dd|Hitem:5201|h[Emberstone Staff]|h|r",
        encounter = previewLabel,
        fallbackIcon = "Interface\\Icons\\INV_Staff_13",
        rollInfos = {
            { playerName = "Tobin", playerClass = "MAGE", state = states.NeedMainSpec, roll = 96, isWinner = true },
            { playerName = "Nessa", playerClass = "WARLOCK", state = states.NeedMainSpec, roll = 81 },
            { playerName = "Sylva", playerClass = "HUNTER", state = states.Pass },
        },
    },
}

local function readable(raw)
    return not issecretvalue(raw) and type(raw) == "table" and canaccesstable(raw)
end

function addon.IsFinished(drop)
    if value(drop.allPassed) == true or readable(drop.winner) then return true end
    if readable(drop.rollInfos) then
        for _, roll in ipairs(drop.rollInfos) do
            if readable(roll) and value(roll.isWinner) == true then return true end
        end
    end
    return false
end

function addon.GetItems(clearFinished)
    local items = {}
    local encounters = C_LootHistory.GetAllEncounterInfos()
    if not readable(encounters) then return items end
    local cleared = type(GroupRollTableCleared) == "table" and GroupRollTableCleared or {}

    for _, encounter in ipairs(encounters) do
        if readable(encounter) and value(encounter.encounterID) then
            local drops = C_LootHistory.GetSortedDropsForEncounter(encounter.encounterID)
            if readable(drops) then
                for _, drop in ipairs(drops) do
                    if readable(drop) and value(drop.lootListKey) then
                        local item = {
                            encounterID = encounter.encounterID,
                            encounter = value(encounter.encounterName) or "Group loot",
                            key = drop.lootListKey,
                            time = value(drop.startTime),
                            link = value(drop.itemHyperlink),
                            allPassed = value(drop.allPassed),
                            finished = addon.IsFinished(drop),
                        }
                        -- A later drop can reuse both the hyperlink and a history slot.
                        local key = item.encounterID .. ":" .. item.key
                        if clearFinished and item.finished and item.time then
                            cleared[key] = item.time
                        end
                        if not (item.finished and item.time and cleared[key] == item.time) then
                            items[#items + 1] = item
                        end
                    end
                end
            end
        end
    end
    if clearFinished then GroupRollTableCleared = cleared end
    table.sort(items, function(a, b)
        if (a.time or 0) ~= (b.time or 0) then return (a.time or 0) > (b.time or 0) end
        if a.encounterID ~= b.encounterID then return a.encounterID > b.encounterID end
        return a.key < b.key
    end)
    return items
end

function addon.GetPlayers(item)
    local players = {}
    local drop = item
    if not item.rollInfos then
        drop = C_LootHistory.GetSortedInfoForDrop(item.encounterID, item.key)
    end
    if not readable(drop) or not readable(drop.rollInfos) then return players end
    for _, roll in ipairs(drop.rollInfos) do
        if readable(roll) then
            local state = value(roll.state)
            local number = value(roll.roll)
            players[#players + 1] = {
                name = value(roll.playerName) or "Unknown player",
                class = value(roll.playerClass),
                choice = labels[state] or "Unknown",
                icon = choiceIcons[state],
                number = number and tostring(number) or "—",
                won = value(roll.isWinner),
            }
        end
    end
    return players
end
