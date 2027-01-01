-- Shared deterministic layout and authoritative game rules. Pure Lua, no engine dependencies.
local R = {rows = 30, pitch = 6, maxGrip = 100, recovery = 1.7, restTime = 1.8}
local function hash(seed, row)
    local n=seed
    for i=1,row+1 do n=(n*48271)%2147483647 end
    return n
end
function R.hold(seed,row,lane)
    if row % R.pitch == 0 or row == R.rows then return "ledge" end
    local n = hash(seed,row)
    local safest = n % 3 + 1
    local risky = (safest - 1 + 1 + math.floor(n / 3) % 2) % 3 + 1
    if lane == safest then return "rock" end
    if lane == risky then return "edge" end
    return "ice"
end
function R.new(seed,t,run)
    return {seed=seed, row=0, lane=2, grip=100, ready=t, rev=0, run=run,
        started=nil, joined=t, falls=0, rests=0, moves=0, done=false}
end
function R.option(s,lane)
    local kind=R.hold(s.seed,s.row+1,lane)
    local shift=math.abs(s.lane-lane)
    local cost=({rock=11,ice=19,edge=29,ledge=6})[kind]+shift*4
    local duration=({rock=2.65,ice=1.65,edge=1.05,ledge=1.8})[kind]+shift*.12
    return kind,cost,duration
end
function R.advance(s,t,key)
    if s.done or s.finishing or s.restGain or t<s.ready then return nil end
    if key=="rest" then
        if s.grip==100 then return nil end
        s.rests=s.rests+1
        s.ready=t+R.restTime
        s.restGain=43
        s.rev=s.rev+1
        return "rest"
    end
    if key~=1 and key~=2 and key~=3 then return nil end
    local kind,cost,duration=R.option(s,key)
    s.started=s.started or t
    s.rev=s.rev+1
    if s.grip<cost then
        s.falls=s.falls+1
        s.row=s.row-s.row%R.pitch
        s.lane=2
        s.grip=100
        s.ready=t+R.recovery
        return "fall",cost
    end
    s.row=s.row+1
    s.lane=key
    s.grip=s.grip-cost
    s.ready=t+duration
    s.moves=s.moves+1
    if s.row%R.pitch==0 then s.grip=100 end
    if s.row==R.rows then s.finishing=true end
    return "move",cost
end
function R.tick(s,t)
    if t<s.ready then return nil end
    if s.restGain then
        s.grip=math.min(100,s.grip+s.restGain)
        s.restGain=nil
        s.rev=s.rev+1
        return "rested"
    end
    if s.finishing then
        s.finishing=nil
        s.done=true
        s.rev=s.rev+1
        return "finish"
    end
end
return R
