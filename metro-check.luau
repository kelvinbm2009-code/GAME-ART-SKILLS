--!strict
-- GAME-ART-SKILLS / Local arithmetic checks. No Studio or network access.
local function close(a: number, b: number)
    assert(math.abs(a - b) < 1e-6, "Unexpected result")
end

local function route(distance: number, offset: number, speed: number): (number, number)
    assert(distance > 0 and offset >= 0 and speed > 0)
    local length = distance + 2 * offset
    return length, length / speed
end

local function canCoverBoth(separation: number, radius: number): boolean
    assert(separation >= 0 and radius >= 0)
    -- Two parallel centerlines on the same plane. Ignore avatar width and shared ends.
    return separation <= 2 * radius
end

local function ready(now: number, last: number?, duration: number): boolean
    assert(duration >= 0)
    return last == nil or now - last >= duration
end

for _, row in {{0, 36, 2.25}, {6, 48, 3}, {18, 72, 4.5}} do
    local length, seconds = route(36, row[1], 16)
    close(length, row[2])
    close(seconds, row[3])
    print("offset", row[1], "studs", length, "seconds", seconds, "R8", canCoverBoth(row[1], 8))
end

assert(canCoverBoth(6, 8) and canCoverBoth(16, 8) and not canCoverBoth(18, 8))
assert(not pcall(route, 36, 6, 0))
local flights, steps, tread, landing = 2, 8, 1.5, 4
close(12 / (flights * steps), 0.75)
close(flights * (steps - 1) * tread + landing, 25)
assert(ready(0, nil, 4) and not ready(3.99, 0, 4))
assert(ready(4, 0, 4) and ready(4.01, 0, 4))
print("OK: routes / stairs / cooldown")
