local ADDON, ns = ...
local L = ns.L

local category

-- Builds the CandidShots page in Options > AddOns, with the game's own
-- Settings API. The page reads and writes the same CandidShotsDB as the
-- /candid commands.
function ns.RegisterOptions(db)
    if not (Settings and Settings.RegisterVerticalLayoutCategory) then
        return
    end
    category = Settings.RegisterVerticalLayoutCategory("CandidShots")

    local enabled = Settings.RegisterAddOnSetting(category, "CandidShots_enabled", "enabled",
        db, "boolean", L.OPT_ENABLED, true)
    Settings.CreateCheckbox(category, enabled, L.OPT_ENABLED_TIP)

    local window = Settings.RegisterAddOnSetting(category, "CandidShots_windowHours", "windowHours",
        db, "number", L.OPT_WINDOW, 3)
    local options = Settings.CreateSliderOptions(0.5, 24, 0.5)
    options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, function(value)
        return L.OPT_HOURS:format((("%.1f"):format(value):gsub("%.0$", "")))
    end)
    Settings.CreateSlider(category, window, options, L.OPT_WINDOW_TIP)
    window:SetValueChangedCallback(function()
        if ns.NewWindow then
            ns.NewWindow()
        end
    end)

    local hideUI = Settings.RegisterAddOnSetting(category, "CandidShots_hideUI", "hideUI",
        db, "boolean", L.OPT_HIDEUI, false)
    Settings.CreateCheckbox(category, hideUI, L.OPT_HIDEUI_TIP)

    local double = Settings.RegisterAddOnSetting(category, "CandidShots_doubleShot", "doubleShot",
        db, "boolean", L.OPT_DOUBLE, false)
    Settings.CreateCheckbox(category, double, L.OPT_DOUBLE_TIP)

    local skipAFK = Settings.RegisterAddOnSetting(category, "CandidShots_skipAFK", "skipAFK",
        db, "boolean", L.OPT_SKIPAFK, false)
    Settings.CreateCheckbox(category, skipAFK, L.OPT_SKIPAFK_TIP)

    local icon = Settings.RegisterProxySetting(category, "CandidShots_minimapIcon",
        Settings.VarType.Boolean, L.OPT_ICON, true,
        function()
            return not db.minimap.hide
        end,
        function(value)
            if ns.SetMinimapIcon then
                ns.SetMinimapIcon(value)
            end
        end)
    Settings.CreateCheckbox(category, icon, L.OPT_ICON_TIP)

    Settings.RegisterAddOnCategory(category)
end

function ns.OpenOptions()
    if category and Settings and Settings.OpenToCategory then
        Settings.OpenToCategory(category:GetID())
    end
end
