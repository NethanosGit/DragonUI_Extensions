-- DragonUI_Extensions: quest levels, as in [80] Quest Name, in the quest logs and on the world
-- map's quest objective tooltips. (The quest tracker's levels are in ExtensionsWindow.lua.)
--
-- Stored in DragonUI's profile as extensions.questlevels.log and .map (both on by default).
-- Relies on DragonUI internals for its world map quest log: addon.WorldMap.BuildQuestLog and
-- RefreshQuestLog, the DragonUIWorldMapQuestList scroll frame, and the .title and ._index of its rows.

local DUI = _G.DragonUI
if not DUI then return end

local EXT = _G.DragonUIExtensions or {}
_G.DragonUIExtensions = EXT

local function isShown(key)
    local profile = DUI.db and DUI.db.profile
    local node = profile and profile.extensions and profile.extensions.questlevels
    return not node or node[key] ~= false
end

local function setShown(key, value)
    local profile = DUI.db and DUI.db.profile
    if not profile then return end
    profile.extensions = profile.extensions or {}
    profile.extensions.questlevels = profile.extensions.questlevels or {}
    profile.extensions.questlevels[key] = value and true or false
end

-- The level of a quest in the log, or nil for a header.
local function levelOf(index)
    if not index or index <= 0 then return end
    local title, level = GetQuestLogTitle(index)
    -- Headers have level 0.
    if title and level and level > 0 then return level end
end

-- Puts the level after any leading spaces, which keep room for the icons left of a title.
local function withLevel(text, level)
    if text:find("^%s*%[%d+%]") then return text end
    return (text:gsub("^(%s*)", "%1[" .. level .. "] ", 1))
end

-- Blizzard's quest log ------------------------------------------------------------------------

local function decorateQuestLog()
    if not isShown("log") then return end
    local buttons = QuestLogScrollFrame and QuestLogScrollFrame.buttons
    if not buttons then return end
    for _, button in ipairs(buttons) do
        local text = button:IsShown() and not button.isHeader and button:GetText()
        local level = text and levelOf(button:GetID())
        if level then
            button:SetText(withLevel(text, level))
            QuestLogTitleButton_Resize(button)
        end
    end
end

if QuestLog_Update and QuestLogScrollFrame then
    hooksecurefunc("QuestLog_Update", decorateQuestLog)
    -- Scrolling calls the function the scroll frame kept from before the hook.
    if QuestLogScrollFrame.update then
        hooksecurefunc(QuestLogScrollFrame, "update", decorateQuestLog)
    end
end

-- DragonUI's world map quest log --------------------------------------------------------------

local WM = DUI.WorldMap
local wrapped = {}

-- The level goes in as the title is set, so that DragonUI measures the row with it.
local function wrapRow(row)
    local setText = row.title.SetText
    row.title.SetText = function(self, text)
        local level = text and isShown("log") and levelOf(row._index)
        setText(self, level and withLevel(text, level) or text)
    end
    wrapped[row] = true
end

local function wrapRows(...)
    local found = false
    for i = 1, select("#", ...) do
        local row = select(i, ...)
        if row.title and not wrapped[row] then
            wrapRow(row)
            found = true
        end
    end
    return found
end

local attached = false

local function attachMapLog()
    local list = _G.DragonUIWorldMapQuestList
    local child = list and list:GetScrollChild()
    if attached or not child then return end
    attached = true
    -- DragonUI sizes the list after filling it. Rows made in that pass get one more.
    hooksecurefunc(child, "SetHeight", function(self)
        if wrapRows(self:GetChildren()) then WM.RefreshQuestLog() end
    end)
    WM.RefreshQuestLog()
end

if WM and WM.BuildQuestLog then
    hooksecurefunc(WM, "BuildQuestLog", attachMapLog)
    attachMapLog()
end

-- World map tooltips --------------------------------------------------------------------------

-- Whether the tooltip lists one of this quest's objectives, to tell same-named quests apart.
local function listsObjective(tooltip, index)
    for objective = 1, GetNumQuestLeaderBoards(index) do
        local text = GetQuestLogLeaderBoard(objective, index)
        for i = 2, text and tooltip:NumLines() or 0 do
            local line = _G[tooltip:GetName() .. "TextLeft" .. i]
            local shown = line and line:GetText()
            if shown and shown:find(text, 1, true) then return true end
        end
    end
    return false
end

-- The quest objective tooltips (Blizzard's pins and areas, and DragonUI's pins) start with the
-- quest's title and belong to WorldMapFrame.
local function decorateTooltip(self)
    if self:GetOwner() ~= WorldMapFrame or not isShown("map") then return end
    local line = _G[self:GetName() .. "TextLeft1"]
    local title = line and line:GetText()
    if not title then return end
    local found
    for index = 1, GetNumQuestLogEntries() do
        local level = GetQuestLogTitle(index) == title and levelOf(index)
        if level then
            found = found or level
            if listsObjective(self, index) then
                found = level
                break
            end
        end
    end
    if found then
        line:SetText(withLevel(title, found))
        self:Show() -- resizes; the title no longer matches a quest, so this ends here
    end
end

hooksecurefunc(WorldMapTooltip, "Show", decorateTooltip)

-- Settings ------------------------------------------------------------------------------------

function EXT.IsQuestLogLevelShown()
    return isShown("log")
end

function EXT.SetQuestLogLevelShown(value)
    setShown("log", value)
    if QuestLogFrame and QuestLogFrame:IsShown() then QuestLog_Update() end
    if attached then WM.RefreshQuestLog() end
end

function EXT.IsQuestMapLevelShown()
    return isShown("map")
end

function EXT.SetQuestMapLevelShown(value)
    setShown("map", value)
end
