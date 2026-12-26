-- DragonUI_Extensions: DragonUI's look for the windows of the RetailPvP addon (mod-retail-pvp).
--
-- The upgrade window gets the bronze window, rock ground, red button and close button of DragonUI's
-- own windows, and its arena panel DragonUI's buttons and check box. The confirmation popups are the game's shared StaticPopup frames, which DragonUI skins
-- itself; RetailPvP's plain background is only taken off them so that skin shows.
-- Both follow DragonUI's "Stock Windows" module. With it off, RetailPvP keeps its own look.
--
-- Relies on DragonUI internals: DragonUI_NineSlice, SkinRedButton, CharacterPanel.ModernizeCloseButton,
-- CharacterPanel.SkinCheckbox, CharacterPanel.DialogGrounds and the _duiStockSkinned mark on skinned popups.

local DUI = _G.DragonUI
if not DUI then return end

local TITLE_BAND = 21
local POPUPS = { RETAILPVP_CHANGE_ITEM = true, RETAILPVP_NEW_SEASON = true }

local function HidePlainBackground(frame)
    if frame.retailPvPSolid then frame.retailPvPSolid:Hide() end
end

local function SkinWindow(window)
    local slicer = _G.DragonUI_NineSlice
    local layout = slicer and slicer.GetLayout("NoPortraitFrameTemplate")
    if not layout then return end

    window:SetBackdrop(nil)
    HidePlainBackground(window)

    local ground = window:CreateTexture(nil, "BACKGROUND")
    ground:SetTexture(DUI._dir .. "UI\\ui-background-rock", "REPEAT", "REPEAT")
    ground:SetHorizTile(true)
    ground:SetVertTile(true)
    ground:SetPoint("TOPLEFT", window, "TOPLEFT", 2, -TITLE_BAND)
    ground:SetPoint("BOTTOMRIGHT", window, "BOTTOMRIGHT", -2, 2)
    slicer.ApplyLayout(window, layout)

    local title = window.titleText
    if title then
        title:ClearAllPoints()
        title:SetPoint("TOPLEFT", window, "TOPLEFT", 24, -5)
        title:SetPoint("TOPRIGHT", window, "TOPRIGHT", -24, -5)
        title:SetHeight(16)
        title:SetJustifyH("CENTER")
        title:SetDrawLayer("OVERLAY")
    end

    if DUI.SkinRedButton then
        DUI.SkinRedButton(_G.RetailPvPUpgradeButton)
    end

    local CP = DUI.CharacterPanel
    if CP then
        if CP.ModernizeCloseButton and window.closeButton then
            CP.ModernizeCloseButton(window.closeButton, window)
        end
        -- Shaded with DragonUI's popups by its dark background setting.
        if CP.ApplyBodyBackground then
            CP.DialogGrounds = CP.DialogGrounds or {}
            table.insert(CP.DialogGrounds, ground)
            CP.ApplyBodyBackground()
        end
    end
end

-- The arena part of the PvP window lies on an inset DragonUI made there, with a marble ground.
local function SkinArenas(panel)
    if panel.ground then panel.ground:Hide() end
    if DUI.SkinRedButton then
        DUI.SkinRedButton(_G.RetailPvPArenaJoinAlone)
        DUI.SkinRedButton(_G.RetailPvPArenaJoinGroup)
        DUI.SkinRedButton(_G.RetailPvPArenaLeave)
    end
    local CP = DUI.CharacterPanel
    if CP and CP.SkinCheckbox then
        CP.SkinCheckbox(_G.RetailPvPArenaSkirmish)
    end
end

-- After each show, because RetailPvP puts its background back every time.
local function UncoverPopups()
    for i = 1, STATICPOPUP_NUMDIALOGS or 4 do
        local popup = _G["StaticPopup" .. i]
        if popup and popup:IsShown() and popup._duiStockSkinned and POPUPS[popup.which] then
            HidePlainBackground(popup)
        end
    end
end

-- At login, when DragonUI's settings are loaded.
local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function()
    if not _G.RetailPvP or not DUI:IsModuleEnabled("stockpanels") then return end
    if _G.RetailPvPUpgradeFrame then
        SkinWindow(_G.RetailPvPUpgradeFrame)
    end
    if _G.RetailPvPArenaFrame then
        SkinArenas(_G.RetailPvPArenaFrame)
    end
    hooksecurefunc("StaticPopup_Show", UncoverPopups)
end)
