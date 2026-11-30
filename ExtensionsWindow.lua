-- DragonUI_Extensions: standalone settings window, opened with /duiext.
--
-- Same layout as DragonUI Options: a category list on the left (Frames, Bars) and the selected
-- page on the right. Built with DragonUI's ForeverUI helpers and DragonUI_Options' controls.
-- Nothing is copied from DragonUI: all textures and fonts are read from DragonUI at runtime.

local DUI = _G.DragonUI
local EXT = _G.DragonUIExtensions
if not (DUI and EXT and DUI.ForeverUI) then return end

local FUI = DUI.ForeverUI

-- Layout constants copied from DragonUI_Options (panel/panel.lua) so the window lines up with it.
local WINDOW_WIDTH, WINDOW_HEIGHT = 720, 560
local LIST_WIDTH = 197
local LIST_GAP = 16
local LIST_MARGIN_TOP = 12
local LIST_HEADER_H = 30
local ROW_X = 7
local ROW_WIDTH = 183
local ROW_HEIGHT = 20
local ROW_LABEL_INSET = 13
local GROUP_GAP = 12
local INSET_SIDE = 17
local CONTAINER_RIGHT = 5
local HEADER_HEIGHT = 50
local SCROLL_MARGIN = 6
local SCROLL_CONTENT_OFFSET = 32
local CLOSE_BUTTON_W = 96

local CONTENT_WIDTH = WINDOW_WIDTH - (INSET_SIDE + 1 + LIST_WIDTH + LIST_GAP + CONTAINER_RIGHT)

-- Each page's items use the DragonUI settings prefix that TargetVisibility.lua reads.
local PAGES = {
    units = {
        title = "Unit Frames",
        items = {
            { label = "Player Frame", prefix = "unitframe.player." },
            { label = "Target Frame", prefix = "unitframe.target." },
            { label = "Focus Frame",  prefix = "unitframe.focus." },
            { label = "Pet Frame",    prefix = "unitframe.pet." },
            { label = "Boss Frames",  prefix = "unitframe.boss." },
        },
    },
    bars = {
        title = "Action Bars",
        items = {
            { label = "Main Action Bar",  prefix = "actionbars.main_" },
            { label = "Right Bar",        prefix = "actionbars.right_" },
            { label = "Left Bar",         prefix = "actionbars.left_" },
            { label = "Bottom Left Bar",  prefix = "actionbars.bottom_left_" },
            { label = "Bottom Right Bar", prefix = "actionbars.bottom_right_" },
        },
    },
}

PAGES.additional = {
    title = "Additional Bars",
    items = {
        { label = "Stance Bar",   prefix = "additional.stance." },
        { label = "Pet Bar",      prefix = "additional.pet." },
        { label = "Totem Bar",    prefix = "additional.totem." },
        { label = "Extra Bar 1",  prefix = "additional.extrabar1." },
    },
}

PAGES.xprep = {
    title = "XP & Rep Bars",
    items = {
        { label = "XP & Rep Bars", prefix = "xprepbar." },
    },
}

-- Name: the name font size, down to 0.5 (DragonUI_Options stops at 1).
PAGES.name = {
    title = "Name",
    build = function(container)
        local C = DUI.PanelControls
        C:AddDescription(container, "Font size of the nameplate name. Goes down to -3, below the 1 that DragonUI_Options allows.")
        C:AddSpacer(container)

        local section = C:AddSection(container, "Name Text")
        local limits = EXT.NAME_SIZE_LIMITS
        C:AddSlider(section, {
            label = "Font Size",
            desc = "Font size of the name (-3 to 10 in steps of 0.5, default 2). The name is drawn at 9 + this value.",
            min = limits.min, max = limits.max, step = limits.step,
            width = 200,
            getFunc = function() return EXT.GetNameSize() end,
            setFunc = function(value) EXT.SetNameSize(value) end,
        })
        C:AddDropdown(section, {
            label = "Style",
            desc = "Outline and shadow of the name text. Retail uses a shadow with no outline.",
            values = {
                none    = "None",
                outline = "Outline",
                shadow  = "Shadow",
                both    = "Outline & Shadow",
            },
            width = 260,
            getFunc = function() return EXT.GetNameStyle() end,
            setFunc = function(value) EXT.SetNameStyle(value) end,
        })
        local offsetLimits = EXT.NAME_OFFSET_Y_LIMITS
        C:AddSlider(section, {
            label = "Vertical Offset",
            desc = "Moves the name row (name, level and health text beside it) up or down while the name is above the bar, as in the Modern frame. A name inside the bar uses DragonUI's own Vertical Offset.",
            min = offsetLimits.min, max = offsetLimits.max, step = offsetLimits.step,
            width = 200,
            getFunc = function() return EXT.GetNameOffsetY() end,
            setFunc = function(value) EXT.SetNameOffsetY(value) end,
        })
        C:AddToggle(section, {
            label = "Ignore Nameplate Width",
            getFunc = function() return EXT.IsNameCropDisabled() end,
            setFunc = function(value) EXT.SetNameCropDisabled(value) end,
        })
    end,
}

-- Health: its own settings, not the Show on Target toggles. Built by its own function.
PAGES.health = {
    title = "Health",
    build = function(container)
        local C = DUI.PanelControls
        C:AddDescription(container, "Health bar and health text of nameplates.")
        C:AddSpacer(container)

        if EXT.SetHealthFillCut then
            local barSection = C:AddSection(container, "Health Bar")
            C:AddToggle(barSection, {
                label = "Cut Texture on Health Loss",
                desc = "Cuts the health bar texture as health drops instead of shrinking it. Affects the Modern and WoW Forever styles; Heritage already cuts it.",
                getFunc = function() return EXT.IsHealthFillCut() end,
                setFunc = function(value) EXT.SetHealthFillCut(value) end,
            })
        end

        local section = C:AddSection(container, "Health Text")
        C:AddSlider(section, {
            label = "Font Size",
            desc = "Font size of the health text (-3 to 10, default 2). The text is drawn at 7 + this value.",
            min = -3, max = 10, step = 1,
            width = 200,
            getFunc = function() return EXT.GetHealthTextSize() end,
            setFunc = function(value) EXT.SetHealthTextSize(value) end,
        })
        C:AddDropdown(section, {
            label = "Style",
            desc = "Outline and shadow of the health text. Retail uses a shadow with no outline.",
            values = {
                none    = "None",
                outline = "Outline",
                shadow  = "Shadow",
                both    = "Outline & Shadow",
            },
            width = 260,
            getFunc = function() return EXT.GetHealthStyle() end,
            setFunc = function(value) EXT.SetHealthStyle(value) end,
        })
    end,
}

-- Level: where the level number is drawn. Same control style as Health Text > Position.
PAGES.level = {
    title = "Level",
    build = function(container)
        local C = DUI.PanelControls
        C:AddDescription(container, "Where the level number is drawn. Before the Name is the layout DragonUI uses by default.")
        C:AddSpacer(container)

        local section = C:AddSection(container, "Level")
        C:AddDropdown(section, {
            label = "Position",
            desc = "Before the Name keeps the level inside the name. The outside options draw it beside the health bar.",
            values = {
                beforeName   = "Before the Name",
                outsideLeft  = "Outside the Bar, Left",
                outsideRight = "Outside the Bar, Right",
            },
            width = 260,
            getFunc = function() return EXT.GetLevelPlacement() end,
            setFunc = function(value) EXT.SetLevelPlacement(value) end,
        })
        local offsetLimits = EXT.LEVEL_OFFSET_X_LIMITS
        C:AddSlider(section, {
            label = "Horizontal Offset",
            desc = "Moves the level left (negative) or right (positive). Applies when the level is drawn outside the bar.",
            min = offsetLimits.min, max = offsetLimits.max, step = offsetLimits.step,
            width = 200,
            getFunc = function() return EXT.GetLevelOffsetX() end,
            setFunc = function(value) EXT.SetLevelOffsetX(value) end,
        })
        C:AddDropdown(section, {
            label = "Style",
            desc = "Outline and shadow of the level text. Applies when the level is drawn outside the bar; inside the name it shares the name's style.",
            values = {
                none    = "None",
                outline = "Outline",
                shadow  = "Shadow",
                both    = "Outline & Shadow",
            },
            width = 260,
            getFunc = function() return EXT.GetLevelStyle() end,
            setFunc = function(value) EXT.SetLevelStyle(value) end,
        })
        C:AddSlider(section, {
            label = "Font Size",
            desc = "Font size of the level text drawn outside the bar (-3 to 10, default 2). The text is drawn at 4 + this value.",
            min = -3, max = 10, step = 1,
            width = 200,
            getFunc = function() return EXT.GetLevelFontSize() end,
            setFunc = function(value) EXT.SetLevelFontSize(value) end,
        })
        for _, entry in ipairs({
            { "friendlyPlayer", "Use Difficulty Color for Friendly Players" },
            { "friendlyNPC",    "Use Difficulty Color for Friendly NPC" },
            { "enemyPlayer",    "Use Difficulty Color for Enemy Players" },
            { "enemyNPC",       "Use Difficulty Color for Enemy NPC" },
        }) do
            local kind = entry[1]
            C:AddToggle(section, {
                label = entry[2],
                getFunc = function() return EXT.GetLevelDifficultyColor(kind) end,
                setFunc = function(value) EXT.SetLevelDifficultyColor(kind, value) end,
            })
        end
        C:AddToggle(section, {
            label = "Show Frame Under",
            getFunc = function() return EXT.IsLevelFrameShown() end,
            setFunc = function(value) EXT.SetLevelFrameShown(value) end,
        })
    end,
}

local window, scroll, currentPage
local RenderPage

-- Style: the WoW Forever nameplate skin (NameplateForever.lua).
PAGES.style = {
    title = "Style",
    build = function(container)
        local C = DUI.PanelControls
        if not EXT.SetForeverStyle then
            C:AddDescription(container, "The WoW Forever style does not work with this version of DragonUI.")
            return
        end
        C:AddDescription(container, "WoW Forever nameplate art: the original borders, cast bar and level badge. Sizes, fonts, text placement and icons stay as you have set them. The badge is used when Level > Position is outside the bar.")
        C:AddSpacer(container)

        local section = C:AddSection(container, "Nameplate Art")
        C:AddToggle(section, {
            label = "WoW Forever (Thin)",
            desc = "Runs on top of DragonUI's Modern style. Picking Heritage in DragonUI Options turns it off.",
            getFunc = function() return EXT.IsForeverStyle() end,
            setFunc = function(value) EXT.SetForeverStyle(value) end,
        })
    end,
}

-- Nameplates: one sidebar entry under Frames, with Style / Name / Health / Level as sub-tabs, like
-- DragonUI_Options. Each sub-tab is built by the matching PAGES entry above.
local NAMEPLATE_SUBTABS = {
    { key = "style",  label = "Style" },
    { key = "name",   label = "Name" },
    { key = "health", label = "Health" },
    { key = "level",  label = "Level" },
    { key = "target", label = "Target" },
    { key = "icons",  label = "Icons" },
}
local activeNameplateSubTab = "style"

PAGES.nameplates = {
    title = "Nameplates",
    build = function(container)
        local C = DUI.PanelControls
        C:AddSubTabs(container, NAMEPLATE_SUBTABS, activeNameplateSubTab, function(key)
            activeNameplateSubTab = key
            RenderPage("nameplates")
        end)
        local sub = PAGES[activeNameplateSubTab]
        if sub and sub.build then sub.build(container) end
    end,
}

-- Target: how much bigger the current target's nameplate gets.
PAGES.target = {
    title = "Target",
    build = function(container)
        local C = DUI.PanelControls
        C:AddDescription(container, "How much bigger the nameplate of your current target gets. 100% keeps it the same size.")
        C:AddSpacer(container)

        local section = C:AddSection(container, "Target Plate")
        local limits = EXT.TARGET_SCALE_LIMITS
        C:AddSlider(section, {
            label = "Scale",
            desc = "Scales everything on the target's nameplate (name, level, health, bars, frames): 100% = x1, 150% = x1.5.",
            min = limits.min, max = limits.max, step = limits.step,
            isPercent = true,
            width = 200,
            getFunc = function() return EXT.GetTargetScale() end,
            setFunc = function(value) EXT.SetTargetScale(value) end,
        })

        local highlight = C:AddSection(container, "Target Highlight")
        C:AddColorPicker(highlight, {
            label = "Highlight Color",
            desc = "Color of the glow on your current target's nameplate (Show Target Highlight in DragonUI Options). White is the default.",
            getFunc = function() return EXT.GetTargetHighlightColor() end,
            setFunc = function(r, g, b) EXT.SetTargetHighlightColor(r, g, b) end,
        })
    end,
}

-- Icons: raid marker position.
PAGES.icons = {
    title = "Icons",
    build = function(container)
        local C = DUI.PanelControls
        C:AddDescription(container, "Move the raid marker on nameplates. Turn on Beside Bar Layout in DragonUI Options > Nameplates > Icons to place it beside the bar.")
        C:AddSpacer(container)

        local section = C:AddSection(container, "Raid Marker")
        local limits = EXT.RAID_MARKER_X_LIMITS
        C:AddDropdown(section, {
            label = "Beside Bar Side",
            desc = "Which edge of the bar the marker sits on when Beside Bar Layout is on.",
            values = { left = "Left", right = "Right" },
            width = 220,
            getFunc = function() return EXT.GetRaidMarkerSide() end,
            setFunc = function(value) EXT.SetRaidMarkerSide(value) end,
        })
        C:AddSlider(section, {
            label = "Horizontal Offset",
            desc = "Moves the raid marker left (negative) or right (positive). Works in every layout.",
            min = limits.min, max = limits.max, step = limits.step,
            width = 200,
            getFunc = function() return EXT.GetRaidMarkerOffsetX() end,
            setFunc = function(value) EXT.SetRaidMarkerOffsetX(value) end,
        })
        local sizeLimits = EXT.RAID_MARKER_SIZE_LIMITS
        C:AddSlider(section, {
            label = "Size",
            desc = "Size of the raid marker in pixels (DragonUI's default is 24).",
            min = sizeLimits.min, max = sizeLimits.max, step = sizeLimits.step,
            width = 200,
            getFunc = function() return EXT.GetRaidMarkerSize() end,
            setFunc = function(value) EXT.SetRaidMarkerSize(value) end,
        })
    end,
}

-- Auras: when the player's buffs, debuffs and weapon enchants are shown (AuraVisibility.lua).
PAGES.auras = {
    title = "Player Auras",
    build = function(container)
        local C = DUI.PanelControls
        if not EXT.SetAuraMode then
            C:AddDescription(container, "Aura visibility does not work with this version of DragonUI.")
            return
        end
        C:AddDescription(container, "When your buffs, debuffs and weapon enchants are shown. Any checked condition shows them. With nothing checked they are always shown.")
        C:AddSpacer(container)

        local section = C:AddSection(container, "Visibility")
        C:AddToggle(section, {
            label = "Show on Hover",
            desc = "Show your auras while the mouse is over them.",
            getFunc = function() return EXT.GetAuraMode("show_on_hover") end,
            setFunc = function(value) EXT.SetAuraMode("show_on_hover", value) end,
        })
        C:AddToggle(section, {
            label = "Show in Combat",
            desc = "Show your auras while you are in combat.",
            getFunc = function() return EXT.GetAuraMode("show_in_combat") end,
            setFunc = function(value) EXT.SetAuraMode("show_in_combat", value) end,
        })
        C:AddToggle(section, {
            label = "Show on Target",
            desc = "Show your auras while a target is selected.",
            getFunc = function() return EXT.GetShowOnTarget(EXT.AURA_PREFIX) end,
            setFunc = function(value) EXT.SetShowOnTarget(EXT.AURA_PREFIX, value) end,
        })
    end,
}

local function AddFadeSlider(container)
    local C = DUI.PanelControls
    local fade = C:AddSection(container, "Fade")
    local limits = EXT.TARGET_FADE_LIMITS
    C:AddSlider(fade, {
        label = "Fade Duration",
        desc = "Seconds the fade in and fade out take (0 to 2 in steps of 0.05, default 0.35, 0 = instant). Shared by every Show on Target frame and bar and by Personal Resources.",
        min = limits.min, max = limits.max, step = limits.step,
        width = 200,
        getFunc = function() return EXT.GetTargetFadeDuration() end,
        setFunc = function(value) EXT.SetTargetFadeDuration(value) end,
    })
end

-- Personal Resources: when DragonUI's Personal Resource Display is shown
-- (PersonalResourceVisibility.lua).
PAGES.personalresource = {
    title = "Personal Resources",
    build = function(container)
        local C = DUI.PanelControls
        if not EXT.SetPersonalResourceMode then
            C:AddDescription(container, "Personal Resources visibility does not work with this version of DragonUI.")
            return
        end
        C:AddDescription(container, "When your Personal Resource Display is shown. Any checked condition shows it. With nothing checked it is always shown. Changing these sets DragonUI's own Visibility to Always; picking In Combat or Hidden there overrides them.")
        C:AddSpacer(container)

        local section = C:AddSection(container, "Visibility")
        for _, entry in ipairs({
            { "show_on_hover",  "Show on Hover",  "Show it while the mouse is over it." },
            { "show_in_combat", "Show in Combat", "Show it while you are in combat." },
            { "show_on_target", "Show on Target", "Show it while your target is an enemy (anything you can attack, including neutral units)." },
            { "show_while_eating",  "Show while Eating or Drinking", "Show it while you are eating or drinking." },
            { "show_while_casting", "Show while Casting", "Show it while you are casting or channeling." },
            { "show_with_hot",      "Show with Heal over Time", "Show it while a heal over time is on you, from you or anyone else. Bandaging counts." },
            { "show_with_debuff",   "Show with Debuff", "Show it while any debuff is on you, long ones such as Resurrection Sickness included." },
            { "show_when_injured",  "Show when not at Full Health", "Show it while your health is below maximum." },
        }) do
            local mode = entry[1]
            C:AddToggle(section, {
                label = entry[2],
                desc = entry[3],
                getFunc = function() return EXT.GetPersonalResourceMode(mode) end,
                setFunc = function(value) EXT.SetPersonalResourceMode(mode, value) end,
            })
        end

        AddFadeSlider(container)
    end,
}

-- Tooltip: scale of the game tooltip (TooltipScale.lua) and its item ID line (TooltipItemID.lua).
PAGES.tooltip = {
    title = "Tooltip",
    build = function(container)
        local C = DUI.PanelControls
        C:AddDescription(container, "Size and contents of the game tooltip. Scale also applies to the item comparison tooltips beside it; 100% is the normal size.")
        C:AddSpacer(container)

        local section = C:AddSection(container, "Tooltip Frame")
        local limits = EXT.TOOLTIP_SCALE_LIMITS
        C:AddSlider(section, {
            label = "Scale",
            desc = "Scale of the tooltip (50% to 200%, default 100%). The tooltip stays at its position set in the editor.",
            min = limits.min, max = limits.max, step = limits.step,
            isPercent = true,
            width = 200,
            getFunc = function() return EXT.GetTooltipScale() end,
            setFunc = function(value) EXT.SetTooltipScale(value) end,
        })

        local itemSection = C:AddSection(container, "Item Information")
        C:AddToggle(itemSection, {
            label = "Show Item ID",
            desc = "Show the item's ID on the tooltip when you hover over an item.",
            getFunc = function() return EXT.IsItemIDShown() end,
            setFunc = function(value) EXT.SetItemIDShown(value) end,
        })
    end,
}

-- Quest Tracker: puts "[level]" in front of each quest title in DragonUI's tracker. Relies on
-- DragonUI internals: addon.ObjectiveTracker.AddCollector and Refresh, and the "quest" and "timer"
-- blocks the tracker builds. Stored as extensions.questtracker.show_level (off by default).
local OT = DUI.ObjectiveTracker
if OT and OT.AddCollector and OT.Refresh then
    function EXT.GetQuestLevelShown()
        local profile = DUI.db and DUI.db.profile
        local node = profile and profile.extensions and profile.extensions.questtracker
        return (node and node.show_level) == true
    end

    function EXT.SetQuestLevelShown(value)
        local profile = DUI.db and DUI.db.profile
        if not profile then return end
        profile.extensions = profile.extensions or {}
        profile.extensions.questtracker = profile.extensions.questtracker or {}
        profile.extensions.questtracker.show_level = value and true or false
        OT.Refresh()
    end

    -- A collector sees the blocks before they are laid out, so the longer title wraps and sizes correctly.
    OT.AddCollector(function(blocks)
        if not EXT.GetQuestLevelShown() then return end
        for _, block in ipairs(blocks) do
            if (block.kind == "quest" or block.kind == "timer") and block.title then
                local level = block.level
                -- Timed quest rows carry no level of their own.
                if not level and block.questLogIndex then
                    level = select(2, GetQuestLogTitle(block.questLogIndex))
                end
                if level and level > 0 then
                    block.title = "[" .. level .. "] " .. block.title
                end
            end
        end
    end)
end

-- Quests: the tracker's levels above, and the quest log and world map ones (QuestLevels.lua).
PAGES.quests = {
    title = "Quests",
    build = function(container)
        local C = DUI.PanelControls
        C:AddDescription(container, "Show a quest's level to the left of its title, as in [80] Quest Name.")
        C:AddSpacer(container)

        local section = C:AddSection(container, "Quest Levels")
        C:AddToggle(section, {
            label = "Show in Quest Log",
            desc = "In the quest log and in the quest list on DragonUI's world map.",
            getFunc = function() return EXT.IsQuestLogLevelShown() end,
            setFunc = function(value) EXT.SetQuestLogLevelShown(value) end,
        })
        C:AddToggle(section, {
            label = "Show on World Map Tooltips",
            desc = "On the tooltip of a quest objective you hover over on the world map.",
            getFunc = function() return EXT.IsQuestMapLevelShown() end,
            setFunc = function(value) EXT.SetQuestMapLevelShown(value) end,
        })
        if EXT.SetQuestLevelShown then
            C:AddToggle(section, {
                label = "Show in Quest Tracker",
                desc = "In DragonUI's quest tracker. No effect while the Quest Tracker module is turned off in DragonUI Options.",
                getFunc = function() return EXT.GetQuestLevelShown() end,
                setFunc = function(value) EXT.SetQuestLevelShown(value) end,
            })
        end
    end,
}

-- Sidebar categories, in order. Each tab key is a PAGES key.
local CATEGORIES = {
    { label = "Frames", tabs = { "units", "auras", "personalresource", "nameplates", "tooltip", "quests" } },
    { label = "Bars",   tabs = { "bars", "additional", "xprep" } },
}

local tabButtons = {}

-- ============================================================================
-- CONTENT
-- ============================================================================

local function BuildPage(container, page)
    if page.build then
        return page.build(container)
    end
    local C = DUI.PanelControls
    C:AddDescription(container, "Show a frame while you have a target selected. It combines with Show on Hover Only and Show in Combat Only from DragonUI Options: any one of them shows the frame. Turning it on turns off Hide in Combat.")
    C:AddSpacer(container)

    local section = C:AddSection(container, "Show on Target")
    for _, item in ipairs(page.items) do
        local prefix = item.prefix
        C:AddToggle(section, {
            label = item.label,
            desc = "Show this while a target is selected.",
            getFunc = function() return EXT.GetShowOnTarget(prefix) end,
            setFunc = function(value) EXT.SetShowOnTarget(prefix, value) end,
        })
    end

    AddFadeSlider(container)
end

local function ReleaseScroll()
    if scroll then
        scroll:ReleaseChildren()
        LibStub("AceGUI-3.0"):Release(scroll)
        scroll = nil
    end
end

function RenderPage(key)
    local page = PAGES[key]
    if not page then return end
    currentPage = key

    ReleaseScroll()
    local AceGUI = LibStub("AceGUI-3.0")
    scroll = AceGUI:Create("ScrollFrame")
    scroll:SetLayout("Flow")

    local sf = scroll.frame
    sf:SetParent(window.content)
    sf:ClearAllPoints()
    sf:SetPoint("TOPLEFT", window.content, "TOPLEFT", SCROLL_MARGIN, -(HEADER_HEIGHT + SCROLL_MARGIN))
    sf:SetPoint("BOTTOMRIGHT", window.content, "BOTTOMRIGHT", -SCROLL_MARGIN, 4)
    sf:SetFrameStrata("DIALOG")
    sf:Show()
    FUI.SkinScrollBar(scroll)

    scroll.content:SetWidth(CONTENT_WIDTH - SCROLL_CONTENT_OFFSET)
    window.headerTitle:SetText(page.title)
    BuildPage(scroll, page)
    scroll:DoLayout()
    DUI.PanelControls:ReskinAll(scroll)

    for tabKey, btn in pairs(tabButtons) do
        btn:SetSelected(tabKey == key)
    end
end

-- ============================================================================
-- SIDEBAR
-- ============================================================================

local function BuildSidebar(inset)
    local list = CreateFrame("Frame", nil, inset)
    list:SetPoint("TOPLEFT", inset, "TOPLEFT", 1, -LIST_MARGIN_TOP)
    list:SetPoint("BOTTOMLEFT", inset, "BOTTOMLEFT", 1, LIST_MARGIN_TOP)
    list:SetWidth(LIST_WIDTH)

    local y = 0
    for index, category in ipairs(CATEGORIES) do
        local header = FUI.CreateCategoryHeader(list)
        header:SetPoint("TOPLEFT", list, "TOPLEFT", 0, y)
        header:SetIndex(index)
        header:SetLabel(category.label)
        header:Show()
        y = y - (LIST_HEADER_H + 4)

        for _, key in ipairs(category.tabs) do
            local btn = FUI.CreateCategoryButton(list)
            btn:SetSize(ROW_WIDTH, ROW_HEIGHT)
            btn:SetPoint("TOPLEFT", list, "TOPLEFT", ROW_X, y)
            btn:SetLabelLeft(ROW_LABEL_INSET)
            btn:SetText(PAGES[key].title)
            btn:SetScript("OnClick", function() RenderPage(key) end)
            tabButtons[key] = btn
            y = y - ROW_HEIGHT
        end
        y = y - GROUP_GAP
    end
end

-- ============================================================================
-- WINDOW
-- ============================================================================

local function CreateWindow()
    local f = FUI.CreateWindow("DragonUIExtensionsWindow", UIParent, {
        width = WINDOW_WIDTH,
        height = WINDOW_HEIGHT,
        title = "DragonUI |cffffffffExtensions|r",
        inset = true,
        strata = "DIALOG",
        movable = true,
        escClose = true,
        onClose = function() window:Hide() end,
    })
    f:SetPoint("CENTER")

    local inset = f.Inset
    BuildSidebar(inset)

    local content = CreateFrame("Frame", nil, inset)
    content:SetPoint("TOPLEFT", inset, "TOPLEFT", LIST_WIDTH + LIST_GAP + 1, -LIST_MARGIN_TOP)
    content:SetPoint("BOTTOMRIGHT", inset, "BOTTOMRIGHT", -CONTAINER_RIGHT, LIST_MARGIN_TOP)
    f.content = content

    local headerTitle = content:CreateFontString(nil, "ARTWORK")
    headerTitle:SetFontObject(FUI.Fonts.HighlightHuge)
    headerTitle:SetJustifyH("LEFT")
    headerTitle:SetPoint("TOPLEFT", content, "TOPLEFT", 7, -22)
    headerTitle:SetPoint("TOPRIGHT", content, "TOPRIGHT", -7, -22)
    f.headerTitle = headerTitle

    local divider = FUI.CreateDivider(content)
    divider:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -HEADER_HEIGHT)
    divider:SetPoint("TOPRIGHT", content, "TOPRIGHT", 0, -HEADER_HEIGHT)
    divider:SetHeight(1)

    local close = FUI.CreateButton(f, "Close", CLOSE_BUTTON_W, 22)
    close:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -16, 16)
    close:SetScript("OnClick", function() f:Hide() end)

    window = f
    return f
end

-- DragonUI_Options is a dependency, but it is load-on-demand, so make sure its controls exist.
local function OptionsReady()
    if DUI.PanelControls then return true end
    if not IsAddOnLoaded("DragonUI_Options") then
        LoadAddOn("DragonUI_Options")
    end
    return DUI.PanelControls ~= nil
end

local function Open()
    if InCombatLockdown() then
        print("|cff1784d1DragonUI Extensions|r: cannot open settings during combat.")
        return
    end
    if not OptionsReady() then
        print("|cff1784d1DragonUI Extensions|r: DragonUI_Options is not available.")
        return
    end
    if not window then CreateWindow() end
    RenderPage(currentPage or "units")
    window:Show()
end

local function Toggle()
    if window and window:IsShown() then
        window:Hide()
        ReleaseScroll()
    else
        Open()
    end
end

SLASH_DUIEXT1 = "/duiext"
SlashCmdList["DUIEXT"] = Toggle
