hl.config({
    general = {
        layout = "dwindle",
    },
    dwindle = {
        preserve_split = true,
    },
    master = {
        new_status = "master",
    },
    scrolling = {
        fullscreen_on_one_column = true,
        column_width             = 0.75,
        direction                = "down",
    },
})

-- Custom 1: Equal vertical columns ("lua:columns")
hl.layout.register("columns", {
    recalculate = function(ctx)
        local n = #ctx.targets
        if n == 0 then return end
        for i, target in ipairs(ctx.targets) do
            target:place(ctx:column(i, n))
        end
    end,
})

-- Custom 2: Auto-balanced grid ("lua:grid")
hl.layout.register("grid", {
    recalculate = function(ctx)
        local n = #ctx.targets
        if n == 0 then return end
        local cols = math.ceil(math.sqrt(n))
        local rows = math.ceil(n / cols)
        for i, target in ipairs(ctx.targets) do
            local r = math.floor((i - 1) / cols) + 1
            local c = ((i - 1) % cols) + 1
            target:place(ctx:grid_cell(c, r, cols, rows))
        end
    end,
})

