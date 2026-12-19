-- SPDX-License-Identifier: GPL-2.0-only
-- Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

local button = require("../lib/menu-button")

function render(ctx: Context)
    local app = ctx.data.menuApp
    if app == nil or not ctx.data.bar.style.hidesMenuBar then
        return ui.box{ w = 0, h = 0 }
    end
    -- Stock draws the active app's icon here, which looks blurry at this size; a vector symbol stays sharp.
    return button.render(ctx, { symbol = "filemenu.and.selection", action = "menu app", help = app.name })
end
