--!nonstrict
-- Bar button: left click opens the picker, right click jumps to a random wallpaper.

local shared = require("./shared.luau")

local function draw()
    barWidget.setGlyph(shared.GLYPH)
    barWidget.setTooltip({
        { key = "Wallhive", value = "Pick a wallpaper" },
        { key = "Right click", value = "Random wallpaper" },
    })
end

function update()
    noctalia.setUpdateInterval(3600000)
    draw()
end

function onClick()
    -- togglePanel cannot pass these along, so leave them where the panel looks when it opens.
    local view = noctalia.getConfig("view")
    noctalia.state.set("wh.want", table.find(shared.VIEWS, view) and view or "")
    local order = noctalia.getConfig("sort")
    noctalia.state.set("wh.wantSort", table.find(shared.SORTS, order) and order or "")
    noctalia.state.set("wh.wantTune", { adapt = noctalia.getConfig("adapt"), blur = noctalia.getConfig("blur") })
    noctalia.togglePanel(shared.PANEL)
end

function onRightClick()
    noctalia.runAsync({ "noctalia", "msg", "wallpaper-random" })
end
