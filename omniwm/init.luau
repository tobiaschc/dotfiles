--!strict
-- Cmd+Shift+B: new browser window in the current workspace (Super+Shift+B in
-- Omarchy). Chrome by default; a machine can override it with an untracked file
-- holding the app's name:  echo "Brave Browser" > ~/.config/omniwm/browser.local
-- Apps go through `open -n` (LaunchServices): a binary exec'd directly inherits
-- OmniWM's sandbox and, when the app isn't running yet, can't create its
-- profile lock and quits (Chrome exits 21).
local BROWSER = [[
app=$(cat "$HOME/.config/omniwm/browser.local" 2>/dev/null)
app=${app:-Google Chrome}
exec /usr/bin/open -na "$app" --args --new-window
]]
omniwm.keymap.set("Command+Shift+B", omniwm.act.launch({ "/bin/sh", "-c", BROWSER }), { label = "New browser window" })

-- Cmd+Enter: new WezTerm window in the current workspace (Super+Enter in Omarchy)
local TERMINAL = [[exec /usr/bin/open -na WezTerm --args start --cwd "$HOME"]]
omniwm.keymap.set("Command+Return", omniwm.act.launch({ "/bin/sh", "-c", TERMINAL }), { label = "New terminal" })

-- Option+Tab / Option+Shift+Tab: next / previous window of the current
-- workspace, with no panel. Wraps around thanks to niri.infiniteLoop in
-- settings.luau. Not on Cmd+Tab: macOS reserves it for its own app switcher.
omniwm.keymap.set("Option+Tab", omniwm.cmd.focus("right"), { label = "Next window" })
omniwm.keymap.set("Option+Shift+Tab", omniwm.cmd.focus("left"), { label = "Previous window" })

-- Option+S / Option+H pair the focused window with the last one used in the
-- same workspace, wherever it is: its column is moved next to the focused one.
local PAIR_READS: { ConfigRead } = { "workspaceWindows", "columns", "frames", "monitors", "details" }

local function focusedAndLast(context: ConfigContext): (ConfigWindowRow?, ConfigWindowRow?, boolean)
    local focused: ConfigWindowRow? = nil
    for _, window in context.workspaceWindows or {} do
        if window.id == context.windowId and not window.floating and window.column then
            focused = window
        end
    end
    if not focused then
        return nil, nil, false
    end
    local last: ConfigWindowRow? = nil
    local stacked = false
    for _, window in context.workspaceWindows or {} do
        if window.id ~= focused.id and not window.floating and not window.minimized and window.column then
            if window.column == focused.column then
                stacked = true
            elseif not last or (window.focusRank or math.huge) < (last.focusRank or math.huge) then
                last = window
            end
        end
    end
    return focused, last, stacked
end

-- Returns true when the partner ends up on the right of the focused window.
local function bringNextTo(focused: ConfigWindowRow, partner: ConfigWindowRow): boolean
    local from, to = partner.column or 0, focused.column or 0
    local onRight = from > to
    local target = if onRight then to + 1 else to - 1
    if from ~= target then
        omniwm.dispatch("window", "move-column-to-index", partner.id, target)
    end
    return onRight
end

-- Option+S: side by side, 50/50. Again: full width.
local function toggleSplit(context: ConfigContext)
    local focused, partner = focusedAndLast(context)
    if not focused then
        return
    end
    local screenWidth = 0
    for _, monitor in context.monitors or {} do
        if monitor.id == focused.monitor or #(context.monitors or {}) == 1 then
            screenWidth = if monitor.visibleFrame then monitor.visibleFrame.width else 0
        end
    end
    if focused.fullscreen == "omniwm" then
        -- OmniWM fullscreen ignores column widths, so leave it first.
        omniwm.dispatch(omniwm.cmd.toggleFullscreen())
    elseif focused.frame and focused.frame.width < screenWidth * 0.9 then
        omniwm.dispatch(omniwm.cmd.balanceSizes())
        return
    end
    if not partner then
        return
    end
    bringNextTo(focused, partner)
    omniwm.dispatch("window", "set-container-primary-span", focused.id, "50%")
    omniwm.dispatch("window", "set-container-primary-span", partner.id, "50%")
end

-- Option+H: one above the other. Again: one full-size window each.
local function toggleStack(context: ConfigContext)
    local focused, partner, stacked = focusedAndLast(context)
    if not focused then
        return
    end
    if focused.fullscreen == "omniwm" then
        omniwm.dispatch(omniwm.cmd.toggleFullscreen())
    end
    if stacked then
        omniwm.dispatch(omniwm.cmd.expelWindowFromColumn())
    elseif partner then
        if bringNextTo(focused, partner) then
            omniwm.dispatch(omniwm.cmd.consumeWindowIntoColumn())
        else
            omniwm.dispatch(omniwm.cmd.consumeOrExpelWindowLeft())
        end
    end
end

omniwm.keymap.set("Option+S", toggleSplit, { label = "Split with last window", reads = PAIR_READS })
omniwm.keymap.set("Option+H", toggleStack, { label = "Stack with last window", reads = PAIR_READS })
