-- DragonUI_Extensions: item ID on the game tooltip.
--
-- Adds an "Item ID" line to GameTooltip when it shows an item. Stored in DragonUI's profile as
-- modules.tooltip.extShowItemID (off by default).

local DUI = _G.DragonUI
if not DUI then return end

local EXT = _G.DragonUIExtensions or {}
_G.DragonUIExtensions = EXT

function EXT.IsItemIDShown()
    local profile = DUI.db and DUI.db.profile
    local node = profile and profile.modules and profile.modules.tooltip
    return (node and node.extShowItemID) == true
end

function EXT.SetItemIDShown(value)
    local profile = DUI.db and DUI.db.profile
    if not profile then return end
    profile.modules = profile.modules or {}
    profile.modules.tooltip = profile.modules.tooltip or {}
    profile.modules.tooltip.extShowItemID = value and true or false
end

-- A recipe tooltip runs OnTooltipSetItem twice; the line is added only once.
local added = false

GameTooltip:HookScript("OnTooltipCleared", function()
    added = false
end)

GameTooltip:HookScript("OnTooltipSetItem", function(self)
    if added or not EXT.IsItemIDShown() then return end
    local _, link = self:GetItem()
    local itemID = link and link:match("item:(%d+)")
    -- Some tooltips give an empty link, which reads as no ID or 0.
    if not itemID or itemID == "0" then return end
    self:AddDoubleLine("Item ID", itemID, nil, nil, nil, 1, 1, 1)
    added = true
end)
