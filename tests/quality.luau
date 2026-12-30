-- Tests for quality.luau. Run like maths.luau.
local quality = require("quality.luau")
local checks = 0
local function ok(cond, message)
    checks += 1
    if not cond then error(message, 2) end
end
local function feed(q, gap, frames, now)
    local changes = 0
    for _ = 1, frames do
        if quality.frame(q, gap, now or 0) then changes += 1 end
    end
    return changes
end
local WINDOW = quality.SETTLE + quality.WINDOW

local q = quality.resume(nil, "A", 0)
ok(feed(q, 16.7, 500) == 0 and q.level == 0, "60 fps keeps everything")
ok(feed(q, 33.3, WINDOW) == 1 and q.level == 1, "30 fps is slow on a screen known to be faster")

q = quality.resume(nil, "A", 0)
ok(feed(q, 33.4, 500) == 0, "30 fps is fine on a 30 Hz screen")

q = quality.resume(nil, "A", 0)
ok(feed(q, 67, WINDOW - 1) == 0 and feed(q, 67, 1) == 1 and q.level == 1, "one level per window")
ok(feed(q, 67, WINDOW) == 1 and q.level == 2, "then the next")
ok(feed(q, 67, 500) == 0 and q.level == 2, "movement stays while a 30 Hz screen gets 15 fps")
ok(feed(q, 100, WINDOW) == 1 and q.level == 3, "movement goes when it is hopeless")
ok(feed(q, 500, 500) == 0 and q.level == 3, "there is no level 4")

q = quality.resume(nil, "A", 0)
for i = 1, 400 do
    ok(not quality.frame(q, i % 20 < 5 and 400 or 16.7, 0), "a few slow frames do nothing")
end

local saved = { level = 2, refresh = 16.7, output = "A", at = 1000 }
ok(quality.resume(saved, "A", 2000).level == 2, "the level is remembered")
ok(quality.resume(saved, "B", 2000).level == 0, "another screen starts afresh")
local later = quality.resume(saved, "A", 1000 + quality.RETRY_MS)
ok(later.level == 1 and later.at == 1000 + quality.RETRY_MS, "one level better after a while")
ok(quality.resume(quality.save(later), "A", later.at + 1).level == 1, "but not two at once")
ok(quality.resume({ level = 0 }, "A", 0).level == 0, "adaptive was off")
print(`{checks} checks passed`)
