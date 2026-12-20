local ADDON, ns = ...
local L = ns.L

-- How often the addon checks the clock, in seconds.
local TICK = 10
-- Two shots are never planned closer than this, in seconds, even with a
-- minimum gap of 0.
local MIN_DELAY = 120

local DEFAULTS = {
    enabled = true,
    -- Longest and shortest play time between two shots, in hours.
    windowHours = 3,
    minHours = 1,
    hideUI = false,
    -- Two shots in a row: one with the interface, one without.
    doubleShot = false,
    -- When true, time spent AFK does not count and no shot is taken while AFK.
    -- Off by default: the shot can happen while AFK.
    skipAFK = false,
    -- Play time counted since the last shot, in seconds (account-wide).
    elapsed = 0,
    -- How much play time must pass before the next shot, in seconds.
    target = nil,
}

local db
local loading = true
local shooting = false
local uiWasHidden = false
local lastTick

-- Windows that cover the screen. Names that do not exist in this version of
-- the game are simply ignored.
local FULLSCREEN_FRAMES = {
    "GameMenuFrame",
    "SettingsPanel",
    "EditModeManagerFrame",
    "CinematicFrame",
    "MovieFrame",
    "StoreFrame",
    "CatalogShopFrame",
    "SplashFrame",
}

local function Print(msg)
    print("|cff66ccffCandidShots|r" .. L.COLON .. msg)
end

local function FormatDuration(seconds)
    local minutes = math.floor(seconds / 60 + 0.5)
    if minutes < 60 then
        return L.MINUTES:format(minutes)
    end
    local h, m = math.floor(minutes / 60), minutes % 60
    if m == 0 then
        return L.HOURS:format(h)
    end
    return L.HOURS_MIN:format(h, m)
end

local function WindowSeconds()
    return db.windowHours * 3600
end

-- The minimum gap really used: never above the maximum, never below MIN_DELAY.
local function MinSeconds()
    return math.max(MIN_DELAY, math.min(db.minHours * 3600, WindowSeconds()))
end

-- Draws the moment of the next shot, between the minimum and the maximum gap.
-- The play time already counted since the last shot is kept.
local function PlanShot()
    local last = math.floor(WindowSeconds()) - 1
    local first = math.max(math.floor(MinSeconds()), math.floor(db.elapsed))
    db.target = math.random(math.min(first, last), last)
end

-- Debug mode: says in the chat what the addon normally keeps secret. Not
-- saved, so it ends with a /reload or a logout.
local debugMode = false
-- Why the shot that is due was last held back, to say it only once.
local lastDelay

local function Debug(msg)
    if debugMode then
        Print("|cffff9900[debug]|r " .. msg)
    end
end

local function FormatClock(seconds)
    seconds = math.max(0, math.ceil(seconds))
    return ("%d:%02d:%02d"):format(math.floor(seconds / 3600), math.floor(seconds / 60) % 60, seconds % 60)
end

local function DebugNext()
    Debug(L.DEBUG_NEXT:format(FormatClock(db.elapsed), FormatClock(db.target),
        FormatClock(db.target - db.elapsed)))
    Debug(L.DEBUG_HOW_OFF)
end

-- Play time left before the next shot, or "waiting" once it is due but held
-- back. nil when debug mode is off.
function ns.DebugTimeLeft()
    if not debugMode then
        return nil
    end
    if db.elapsed >= db.target and lastDelay then
        return L.DEBUG_WAITING
    end
    return "-" .. FormatClock(db.target - db.elapsed)
end

-- Called once a shot is complete, so that no message is in the picture.
local function AnnounceShot()
    Print(L.SHOT_TAKEN)
    DebugNext()
end

-- UnitIsAFK("player") gave false positives in game, so the AFK state is
-- followed from the game's own "You are now AFK" / "You are no longer AFK"
-- system messages instead.
local afk = false

local function FormatToPattern(text)
    text = text:gsub("[%(%)%.%+%-%*%?%[%]%^%$]", "%%%0")
    return "^" .. text:gsub("%%s", ".*") .. "$"
end

local AFK_ON, AFK_OFF = {}, {}
for _, key in ipairs({ "MARKED_AFK", "MARKED_AFK_MESSAGE" }) do
    if type(_G[key]) == "string" then
        table.insert(AFK_ON, FormatToPattern(_G[key]))
    end
end
if type(CLEARED_AFK) == "string" then
    table.insert(AFK_OFF, FormatToPattern(CLEARED_AFK))
end

local function OnSystemMessage(msg)
    if type(msg) ~= "string" or (issecretvalue and issecretvalue(msg)) then
        return
    end
    for _, pattern in ipairs(AFK_ON) do
        if msg:match(pattern) then
            afk = true
            return
        end
    end
    for _, pattern in ipairs(AFK_OFF) do
        if msg:match(pattern) then
            afk = false
            return
        end
    end
end

local function IsAFK()
    return afk
end

-- True when being AFK should pause the addon (the "pause while AFK" option).
local function AFKPauses()
    return db.skipAFK and IsAFK()
end

-- True when a frame is shown and covers at least half of the screen.
local function CoversScreen(frame)
    local ok, result = pcall(function()
        if not frame:IsVisible() then
            return false
        end
        local w, h = frame:GetWidth(), frame:GetHeight()
        local fs, us = frame:GetEffectiveScale(), UIParent:GetEffectiveScale()
        local screen = UIParent:GetWidth() * UIParent:GetHeight() * us * us
        return screen > 0 and (w * h * fs * fs) / screen >= 0.5
    end)
    return ok and result
end

-- Some of the game's windows (the shop, for example) are "forbidden": an addon
-- may not ask them anything except whether they are forbidden. When the
-- question cannot be asked, the frame is ignored.
local function IsFrameShown(frame)
    if type(frame) ~= "table" or not frame.IsShown then
        return false
    end
    if frame.IsForbidden and frame:IsForbidden() then
        return false
    end
    local ok, shown = pcall(function()
        return frame:IsShown() == true
    end)
    return ok and shown
end

local function IsMenuOpen()
    for _, name in ipairs(FULLSCREEN_FRAMES) do
        if IsFrameShown(_G[name]) then
            return true
        end
    end
    local map = WorldMapFrame
    if IsFrameShown(map) and map.IsMaximized and map:IsMaximized() then
        return true
    end
    -- Large windows that close with Escape (bags, journals, other addons...).
    for _, name in ipairs(UISpecialFrames or {}) do
        local frame = _G[name]
        if IsFrameShown(frame) and CoversScreen(frame) then
            return true
        end
    end
    return false
end

-- Last Lua error met by a check, shown by /candid test.
local lastError
local reported = {}

-- Sends an error caught by the addon to the game's error handler, so that
-- BugSack/BugGrabber (or the game's error window) record it, with its line,
-- ready to copy. Each different error is sent once per session.
local function ReportError(err)
    lastError = err
    local text = tostring(err)
    if reported[text] then
        return
    end
    reported[text] = true
    local handler = geterrorhandler and geterrorhandler()
    if handler then
        pcall(handler, "CandidShots: " .. text)
    end
end

-- Runs a check and returns true only if it plainly says yes. An error (for
-- example a protected frame or a "secret" value) counts as no.
local function Check(fn)
    local ok, result = pcall(function()
        return fn() and true or false
    end)
    if not ok then
        ReportError(result)
        return false
    end
    return result
end

local function InCinematicNow()
    return (InCinematic and InCinematic()) or (IsInCinematicScene and IsInCinematicScene())
end

local function WillHideUI()
    return (db.hideUI or db.doubleShot) and UIParent:IsShown()
end

local function CannotHideUI()
    return WillHideUI() and InCombatLockdown()
end

-- Hiding the interface really closes these windows: the game ends the trade,
-- leaves the merchant, empties the letter being written... Other windows (bags,
-- character, most addons) simply come back with the interface.
local CLOSING_FRAMES = {
    "TradeFrame", "MerchantFrame", "MailFrame", "BankFrame", "GuildBankFrame",
    "AuctionHouseFrame", "GossipFrame", "QuestFrame", "LootFrame", "ProfessionsFrame",
}
-- The same, for addons that replace the game's windows (bank, merchant...).
local CLOSING_INTERACTIONS = {
    "TradePartner", "Gossip", "QuestGiver", "Merchant", "Trainer", "Banker",
    "CharacterBanker", "AccountBanker", "GuildBanker", "MailInfo", "Auctioneer",
    "BlackMarketAuctioneer", "StableMaster", "Transmogrifier", "ItemInteraction",
    "ItemUpgrade", "ScrappingMachine", "ProfessionsCraftingOrder",
    "ProfessionsCustomerOrder",
}

-- Name of the window found by the last check, for debug mode.
local closingWindow

local function WouldCloseWindow()
    closingWindow = nil
    for _, name in ipairs(CLOSING_FRAMES) do
        if IsFrameShown(_G[name]) then
            closingWindow = name
            return true
        end
    end
    local types = Enum and Enum.PlayerInteractionType
    local isInteracting = C_PlayerInteractionManager and C_PlayerInteractionManager.IsInteractingWithNpcOfType
    if types and isInteracting then
        for _, name in ipairs(CLOSING_INTERACTIONS) do
            if types[name] and isInteracting(types[name]) then
                closingWindow = name
                return true
            end
        end
    end
    return false
end

-- Hiding the interface also interrupts a message being typed.
local function IsTyping()
    return GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus() ~= nil
end

-- Returns nil when a screenshot can be taken now, or the reason why not.
-- "manual" is for /candid test: the chat box is still open while it runs.
local function BlockReason(manual)
    if shooting then
        return L.REASON_BUSY
    end
    if loading then
        return L.REASON_LOADING
    end
    if AFKPauses() then
        return L.REASON_AFK
    end
    if Check(InCinematicNow) then
        return L.REASON_CINEMATIC
    end
    if Check(IsMenuOpen) then
        return L.REASON_MENU
    end
    if Check(CannotHideUI) then
        return L.REASON_COMBAT
    end
    if Check(WillHideUI) then
        if Check(WouldCloseWindow) then
            return L.REASON_WINDOW
        end
        if not manual and Check(IsTyping) then
            return L.REASON_TYPING
        end
    end
    return nil
end

local function RestoreUI()
    if not shooting then
        return
    end
    shooting = false
    -- In combat the interface cannot be shown again: PLAYER_REGEN_ENABLED does it.
    if uiWasHidden and not InCombatLockdown() then
        UIParent:Show()
        uiWasHidden = false
    end
end

-- Double shot: a second screenshot, without the interface, still to take.
local secondPending = false
-- Each screenshot gets a number, so an old safety timer never ends a newer one.
local shotId = 0

local function Snap(hide)
    shotId = shotId + 1
    local id = shotId
    if hide and UIParent:IsShown() and not InCombatLockdown() then
        UIParent:Hide()
        uiWasHidden = true
    end
    -- Wait a moment so the game draws a frame without the interface.
    C_Timer.After(0.2, function()
        -- The game's "Screen captured" message stays on screen even without
        -- the interface: hide it, or it would be in the second shot.
        if ActionStatus and ActionStatus.Hide then
            pcall(ActionStatus.Hide, ActionStatus)
        end
        Screenshot()
        -- Safety net, in case the game never reports the result.
        C_Timer.After(3, function()
            if id == shotId and shooting then
                secondPending = false
                RestoreUI()
                Debug(L.DEBUG_NO_ANSWER)
            end
        end)
    end)
end

local function TakeShot()
    shooting = true
    uiWasHidden = false
    -- Double shot: first with the interface, then (after the game reports the
    -- first one) without it. Pointless if the interface is already hidden.
    secondPending = db.doubleShot and UIParent:IsShown() or false
    Snap(db.hideUI and not secondPending)
end

-- Called when the game reports a screenshot. Returns true when the addon's
-- shot is complete.
local function OnShotDone(succeeded)
    if succeeded and secondPending then
        secondPending = false
        if not InCombatLockdown() then
            -- The game names screenshots after the time to the second
            -- (WoWScrnShot_YYYYMMDD_HHMMSS): a second shot within the same
            -- second overwrites the first one. Wait a bit more than a second.
            shotId = shotId + 1
            local id = shotId
            C_Timer.After(1.2, function()
                if id ~= shotId then
                    return
                end
                -- Too late to hide the interface: keep the first shot only.
                if InCombatLockdown() or Check(WouldCloseWindow) or Check(IsTyping) then
                    RestoreUI()
                    AnnounceShot()
                else
                    Snap(true)
                end
            end)
            return false
        end
    end
    secondPending = false
    RestoreUI()
    return true
end

local function Tick()
    local now = GetTime()
    local dt = now - (lastTick or now)
    lastTick = now
    if not db.enabled or loading then
        return
    end
    -- With the "pause while AFK" option, time spent AFK does not count.
    if not AFKPauses() and dt > 0 and dt < TICK * 3 then
        db.elapsed = db.elapsed + dt
    end
    if db.elapsed >= db.target then
        local reason = BlockReason()
        if not reason then
            lastDelay = nil
            db.elapsed = 0
            PlanShot()
            TakeShot()
        elseif reason ~= lastDelay then
            lastDelay = reason
            if reason == L.REASON_WINDOW and closingWindow then
                reason = reason .. " [" .. closingWindow .. "]"
            end
            Debug(L.DEBUG_DELAYED:format(reason))
        end
    end
    if ns.UpdateBroker then
        ns.UpdateBroker()
    end
end

-- /candid test, also used by a right click on the minimap icon.
local function RunTest()
    local reason = BlockReason(true)
    if reason then
        Print(L.TEST_BLOCKED:format(reason))
    else
        TakeShot()
    end
end

-- Prints a text with the minimum, maximum and average gap between two shots.
local function PrintGaps(text)
    local min, max = MinSeconds(), WindowSeconds()
    Print(text:format(FormatDuration(min), FormatDuration(max), FormatDuration((min + max) / 2)))
end

local function ShowStatus()
    if db.enabled then
        PrintGaps(L.STATUS_ON)
        Print(L.STATUS_PROGRESS:format(FormatDuration(db.elapsed)))
    else
        Print(L.STATUS_OFF)
    end
    if db.doubleShot then
        Print(L.STATUS_DOUBLE)
    else
        Print(db.hideUI and L.STATUS_HIDEUI_ON or L.STATUS_HIDEUI_OFF)
    end
    Print(db.skipAFK and L.STATUS_AFK_SKIP or L.STATUS_AFK_ALLOW)
    DebugNext()
end

-- /candid debug [on|off|next]. "next" moves the next shot to one minute of
-- play from now: the rest (wait, shot, new draw) happens as usual.
local function SetDebug(arg)
    local soon = L.WORD_NEXT[arg]
    if soon or L.WORD_ON[arg] then
        debugMode = true
    elseif L.WORD_OFF[arg] then
        debugMode = false
    elseif arg == "" then
        debugMode = not debugMode
    else
        -- A mistyped "next" must not look as if it had worked.
        Print(L.UNKNOWN)
        print("  " .. L.HELP_DEBUG)
        return
    end
    lastDelay = nil
    Print(debugMode and L.DEBUG_ON or L.DEBUG_OFF)
    if soon then
        db.target = db.elapsed + 60
        Print(L.DEBUG_SOON)
    end
    DebugNext()
    if debugMode and not db.enabled then
        Print(L.STATUS_OFF)
    end
    if ns.UpdateBroker then
        ns.UpdateBroker()
    end
end

local function ShowHelp()
    Print(L.HELP)
    print("  " .. L.HELP_STATUS)
    print("  " .. L.HELP_WINDOW)
    print("  " .. L.HELP_MIN)
    print("  " .. L.HELP_UI)
    print("  " .. L.HELP_DOUBLE)
    print("  " .. L.HELP_AFK)
    print("  " .. L.HELP_TOGGLE)
    print("  " .. L.HELP_TEST)
    print("  " .. L.HELP_OPTIONS)
    print("  " .. L.HELP_ICON)
    print("  " .. L.HELP_DEBUG)
end

local function OnSlash(input)
    local cmd, arg = strtrim(input or ""):lower():match("^(%S*)%s*(.-)$")
    if cmd == "" then
        ShowStatus()
        print(" ")
        ShowHelp()
    elseif cmd == "help" or cmd == "aide" or cmd == "?" then
        ShowHelp()
    elseif cmd == "options" or cmd == "config" or cmd == "menu" then
        if ns.OpenOptions then
            ns.OpenOptions()
        end
    elseif L.CMD_WINDOW[cmd] then
        local hours = tonumber((arg:gsub(",", ".")))
        if not hours or hours < 0.5 or hours > 24 then
            Print(L.WINDOW_BAD)
            return
        end
        db.windowHours = hours
        PlanShot()
        PrintGaps(L.GAPS_SET)
        DebugNext()
    elseif cmd == "min" or cmd == "minimum" then
        local hours = tonumber((arg:gsub(",", ".")))
        if not hours or hours < 0 or hours > db.windowHours then
            Print(L.MIN_BAD:format(FormatDuration(WindowSeconds())))
            return
        end
        db.minHours = hours
        PlanShot()
        PrintGaps(L.GAPS_SET)
        DebugNext()
    elseif L.CMD_UI[cmd] then
        if L.WORD_ON[arg] then
            db.hideUI = true
        elseif L.WORD_OFF[arg] then
            db.hideUI = false
        else
            db.hideUI = not db.hideUI
        end
        Print(db.hideUI and L.HIDEUI_ON or L.HIDEUI_OFF)
    elseif cmd == "double" then
        if L.WORD_ON[arg] then
            db.doubleShot = true
        elseif L.WORD_OFF[arg] then
            db.doubleShot = false
        else
            db.doubleShot = not db.doubleShot
        end
        Print(db.doubleShot and L.DOUBLE_ON or L.DOUBLE_OFF)
    elseif cmd == "afk" then
        -- "/candid afk on" means: shots allowed while AFK.
        if L.WORD_ON[arg] then
            db.skipAFK = false
        elseif L.WORD_OFF[arg] then
            db.skipAFK = true
        else
            db.skipAFK = not db.skipAFK
        end
        Print(db.skipAFK and L.AFK_SKIP or L.AFK_ALLOW)
    elseif L.WORD_ON[cmd] then
        db.enabled = true
        Print(L.ENABLED)
    elseif L.WORD_OFF[cmd] then
        db.enabled = false
        Print(L.DISABLED)
    elseif cmd == "test" then
        RunTest()
    elseif cmd == "debug" then
        SetDebug(arg)
    elseif L.CMD_ICON[cmd] then
        local show
        if L.WORD_ON[arg] then
            show = true
        elseif L.WORD_OFF[arg] then
            show = false
        else
            show = db.minimap.hide == true
        end
        if ns.SetMinimapIcon then
            ns.SetMinimapIcon(show)
        end
        Print(show and L.ICON_ON or L.ICON_OFF)
    else
        Print(L.UNKNOWN)
        ShowHelp()
    end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("LOADING_SCREEN_ENABLED")
frame:RegisterEvent("LOADING_SCREEN_DISABLED")
frame:RegisterEvent("SCREENSHOT_SUCCEEDED")
frame:RegisterEvent("SCREENSHOT_FAILED")
frame:RegisterEvent("PLAYER_REGEN_ENABLED")
frame:RegisterEvent("PLAYER_REGEN_DISABLED")
frame:RegisterEvent("CHAT_MSG_SYSTEM")

frame:SetScript("OnEvent", function(_, event, arg1, arg2)
    if event == "ADDON_LOADED" and arg1 == ADDON then
        CandidShotsDB = CandidShotsDB or {}
        db = CandidShotsDB
        for key, value in pairs(DEFAULTS) do
            if db[key] == nil then
                db[key] = value
            end
        end
        if not db.target or db.target >= WindowSeconds() then
            PlanShot()
        elseif db.taken then
            -- Up to 1.4.2 a window ran to its end after its shot. Keep the
            -- play time counted since that shot, and plan the next one.
            db.elapsed = math.max(0, db.elapsed - db.target)
            PlanShot()
        end
        db.taken = nil
        if type(db.minimap) ~= "table" then
            db.minimap = {}
        end
        ns.PlanShot = PlanShot
        ns.RunTest = RunTest
        ns.Print = Print
        ns.FormatDuration = FormatDuration
        ns.WindowSeconds = WindowSeconds
        if ns.RegisterBroker then
            local ok, err = pcall(ns.RegisterBroker, db)
            if not ok then
                ReportError(err)
            end
        end
        if ns.RegisterOptions then
            local ok, err = pcall(ns.RegisterOptions, db)
            if not ok then
                ReportError(err)
            end
        end
        C_Timer.NewTicker(TICK, function()
            local ok, err = pcall(Tick)
            if not ok then
                ReportError(err)
            end
        end)
        frame:UnregisterEvent("ADDON_LOADED")
    elseif event == "LOADING_SCREEN_ENABLED" then
        loading = true
    elseif event == "LOADING_SCREEN_DISABLED" or event == "PLAYER_ENTERING_WORLD" then
        loading = false
        lastTick = GetTime()
        if event == "PLAYER_ENTERING_WORLD" and (arg1 or arg2) then
            Print(L.LOADED)
        end
    elseif event == "SCREENSHOT_SUCCEEDED" or event == "SCREENSHOT_FAILED" then
        -- Announce after the shot, so the message is not in the picture.
        if shooting then
            local succeeded = event == "SCREENSHOT_SUCCEEDED"
            if OnShotDone(succeeded) and succeeded then
                AnnounceShot()
            elseif not succeeded then
                Debug(L.DEBUG_FAILED)
            end
        end
    elseif event == "PLAYER_REGEN_ENABLED" then
        -- If combat started right during a shot, bring the interface back now.
        if uiWasHidden and not UIParent:IsShown() then
            UIParent:Show()
            uiWasHidden = false
        end
    elseif event == "PLAYER_REGEN_DISABLED" then
        -- Entering combat always ends AFK.
        afk = false
    elseif event == "CHAT_MSG_SYSTEM" then
        pcall(OnSystemMessage, arg1)
    end
end)

SLASH_CANDIDSHOTS1 = "/candid"
SLASH_CANDIDSHOTS2 = "/candidshots"
-- An error inside a slash command keeps the chat box from sending, so the
-- command never lets one escape: it prints it instead.
SlashCmdList.CANDIDSHOTS = function(input)
    lastError = nil
    local ok, err = pcall(OnSlash, input)
    if not ok then
        ReportError(err)
    end
    if lastError then
        Print("|cffff6060" .. L.ERROR .. "|r " .. tostring(lastError))
    end
end
