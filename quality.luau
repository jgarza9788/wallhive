--!strict
-- Decides how much to draw from how long frames take. Pure, so tests can run it directly.
--
-- Levels: 0 everything; 1 no shadow or cross-fade, less baking, blur paused if allowed;
-- 2 also no backdrop or ripple; 3 also no movement. While the picker is open it only goes up.

local quality = {}

export type Saved = { level: number, refresh: number?, output: string, at: number }
export type State = Saved & { gaps: { number }, skip: number }

quality.WINDOW = 20 -- frames judged together
quality.SETTLE = 8 -- frames ignored after a change, which causes a hitch of its own
quality.RETRY_MS = 600000 -- an opening this long after the last change tries one level better

-- The shell does not tell plugins the refresh rate, so it is learned from the fastest frames.
-- Until something faster is seen, a steady 30 fps passes: the screen may be a 30 Hz one.
local SLOWEST_SCREEN = 1000 / 30

function quality.resume(saved: any, output: string, now: number): State
    local q: State = { level = 0, refresh = nil, output = output, at = now, gaps = {}, skip = quality.SETTLE }
    if type(saved) == "table" and saved.output == output then
        q.level, q.refresh, q.at = saved.level or 0, saved.refresh, saved.at or now
        if q.level > 0 and now - q.at >= quality.RETRY_MS then
            q.level -= 1
            q.at = now
        end
    end
    return q
end

function quality.save(q: State): Saved
    return { level = q.level, refresh = q.refresh, output = q.output, at = q.at }
end

-- Takes the time since the previous frame. Leave out the first frame after a rest.
-- Returns whether the level changed.
function quality.frame(q: State, gap: number, now: number): boolean
    if q.skip > 0 then
        q.skip -= 1
        return false
    end
    table.insert(q.gaps, gap)
    if #q.gaps < quality.WINDOW then
        return false
    end
    local gaps = q.gaps
    q.gaps = {}
    table.sort(gaps)
    -- A quarter of the frames must be this fast, so a stray short gap does not count.
    local refresh = math.min(q.refresh or SLOWEST_SCREEN, math.max(4, gaps[quality.WINDOW // 4]))
    q.refresh = refresh
    local median = gaps[quality.WINDOW // 2]
    local limit = q.level < 2 and math.max(25, refresh * 1.5) or math.max(50, refresh * 2.25)
    if q.level >= 3 or median <= limit then
        return false
    end
    q.level += 1
    q.at = now
    q.skip = quality.SETTLE
    return true
end

return quality
