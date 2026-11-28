-- DragonUI_Extensions: scale of the game tooltip.
--
-- Scales GameTooltip and the item comparison tooltips beside it. The corner position set in DragonUI's
-- editor (or Blizzard's default corner) stays where it is at any scale. Nothing in DragonUI is edited.
--
-- Relies on DragonUI internals: the editor anchor frame DragonUI_TooltipWidget and the tooltip
-- module's anchor_cursor setting. Stored as modules.tooltip.extScale (1 = no change).

local DUI = _G.DragonUI
if not DUI then return end

local EXT = _G.DragonUIExtensions or {}
_G.DragonUIExtensions = EXT

local MIN_SCALE, MAX_SCALE, STEP = 0.5, 2, 0.01
local TOOLTIPS = { "GameTooltip", "ShoppingTooltip1", "ShoppingTooltip2", "ShoppingTooltip3" }

local function ClampScale(value)
    value = tonumber(value) or 1
    value = math.floor(value * 100 + 0.5) / 100
    if value < MIN_SCALE then return MIN_SCALE end
    if value > MAX_SCALE then return MAX_SCALE end
    return value
end

local function TooltipProfile()
    return DUI.db and DUI.db.profile and DUI.db.profile.modules and DUI.db.profile.modules.tooltip
end

function EXT.GetTooltipScale()
    local node = TooltipProfile()
    return ClampScale(node and node.extScale)
end

-- Tooltips we have scaled. At 100% the others are left alone, so another addon's scale survives.
local scaled = {}

local function ApplyScale(tooltip)
    local scale = EXT.GetTooltipScale()
    if scale == 1 and not scaled[tooltip] then return end
    scaled[tooltip] = scale ~= 1 or nil
    tooltip:SetScale(scale)
end

function EXT.SetTooltipScale(value)
    local profile = DUI.db and DUI.db.profile
    if not profile then return end
    profile.modules = profile.modules or {}
    profile.modules.tooltip = profile.modules.tooltip or {}
    profile.modules.tooltip.extScale = ClampScale(value)
    for _, name in ipairs(TOOLTIPS) do
        if _G[name] then ApplyScale(_G[name]) end
    end
end

EXT.TOOLTIP_SCALE_LIMITS = { min = MIN_SCALE, max = MAX_SCALE, step = STEP }

local function IsCursorAnchored()
    local node = TooltipProfile()
    return node and node.anchor_cursor and DUI:IsModuleEnabled("tooltip")
end

-- SetPoint offsets are in the tooltip's own scale, so a scaled tooltip would drift from its corner.
local function KeepCornerPosition(tooltip)
    if tooltip ~= GameTooltip then return end
    ApplyScale(tooltip)
    local scale = EXT.GetTooltipScale()
    -- The cursor follow already converts to the tooltip's scale.
    if scale == 1 or IsCursorAnchored() or tooltip:GetNumPoints() ~= 1 then return end
    local point, relativeTo, relativePoint, x, y = tooltip:GetPoint(1)
    if relativeTo and relativeTo ~= UIParent then return end
    tooltip:SetPoint(point, UIParent, relativePoint, x / scale, y / scale)
end

-- DragonUI sizes its editor box from the tooltip's unscaled size; resize it to what is on screen.
local function MatchEditorBox(anchorFrame)
    hooksecurefunc(anchorFrame, "SetSize", function(self, width, height)
        local scale = EXT.GetTooltipScale()
        if scale == 1 or not GameTooltip:IsOwned(self) or width ~= GameTooltip:GetWidth() then return end
        self:SetWidth(width * scale)
        self:SetHeight(height * scale)
    end)
end

-- At login, so this runs after DragonUI has hooked the default anchor and built its editor box.
local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function()
    for _, name in ipairs(TOOLTIPS) do
        local tooltip = _G[name]
        if tooltip then
            tooltip:HookScript("OnShow", ApplyScale)
            ApplyScale(tooltip)
        end
    end
    hooksecurefunc("GameTooltip_SetDefaultAnchor", KeepCornerPosition)
    if _G.DragonUI_TooltipWidget then
        MatchEditorBox(_G.DragonUI_TooltipWidget)
    end
end)
