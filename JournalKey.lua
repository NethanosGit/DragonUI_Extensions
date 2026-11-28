-- DragonUI_Extensions: the J key opens the Journal addon (the same window as /dj).
--
-- An override binding sits on top of the saved key bindings without changing them: whatever J was
-- bound to comes back if this file or the Journal addon is removed.

if not IsAddOnLoaded("Journal") then return end

local frame = CreateFrame("Frame")

local function Bind()
    -- Bindings cannot be changed during combat (a /reload mid-fight): wait for it to end.
    if InCombatLockdown() then
        frame:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end
    frame:UnregisterEvent("PLAYER_REGEN_ENABLED")
    SetOverrideBinding(frame, false, "J", "JOURNAL_TOGGLE")
end

frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", Bind)
