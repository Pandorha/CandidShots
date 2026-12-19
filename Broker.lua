local ADDON, ns = ...
local L = ns.L

local ICON = "Interface\\Icons\\INV_Misc_Spyglass_03"

local db
local dataObject
local dbIcon

local function BrokerText()
    if not db.enabled then
        return L.BROKER_OFF
    end
    local left = ns.DebugTimeLeft()
    if left then
        return "-" .. left
    end
    return ns.FormatDuration(db.elapsed) .. " / " .. ns.FormatDuration(ns.WindowSeconds())
end

function ns.UpdateBroker()
    if dataObject then
        dataObject.text = BrokerText()
    end
end

function ns.SetMinimapIcon(show)
    db.minimap.hide = not show
    if dbIcon then
        if show then
            dbIcon:Show(ADDON)
        else
            dbIcon:Hide(ADDON)
        end
    end
end

-- A LibDataBroker object, shown by display bars (Bazooka, Titan Panel,
-- ChocolateBar...) and, through LibDBIcon, as a minimap icon.
function ns.RegisterBroker(savedDB)
    db = savedDB
    local ldb = LibStub and LibStub("LibDataBroker-1.1", true)
    if not ldb then
        return
    end
    dataObject = ldb:NewDataObject(ADDON, {
        type = "data source",
        label = "CandidShots",
        icon = ICON,
        text = BrokerText(),
        OnClick = function(_, button)
            if button == "RightButton" then
                ns.RunTest()
            elseif ns.OpenOptions then
                ns.OpenOptions()
            end
        end,
        OnTooltipShow = function(tooltip)
            tooltip:AddLine("CandidShots")
            if db.enabled then
                tooltip:AddDoubleLine(L.TIP_PROGRESS,
                    ns.FormatDuration(db.elapsed) .. " / " .. ns.FormatDuration(ns.WindowSeconds()), 1, 1, 1, 1, 1, 1)
                local left = ns.DebugTimeLeft()
                if left then
                    tooltip:AddDoubleLine(L.TIP_LEFT_DEBUG, left, 1, 0.6, 0, 1, 0.6, 0)
                end
            else
                tooltip:AddLine(L.STATUS_OFF, 1, 1, 1, true)
            end
            tooltip:AddLine(" ")
            tooltip:AddLine(L.TIP_LEFT)
            tooltip:AddLine(L.TIP_RIGHT)
        end,
    })
    dbIcon = LibStub("LibDBIcon-1.0", true)
    if dbIcon and dataObject then
        dbIcon:Register(ADDON, dataObject, db.minimap)
    end
end
