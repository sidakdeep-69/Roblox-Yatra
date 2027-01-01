-- Simulated decisions only. This comparison does not measure player skill or enjoyment.
-- Allow 300 ms to choose each hold, then tick idle grip in 50 ms steps.
local R=dofile("prototype/Rules.luau")
local function choose(s,t,policy)
    if policy=="blind" then return 2 end
    local safe,fast,shortest=nil,nil,math.huge
    if (s.row+1)%R.pitch==0 then return s.lane end
    -- Reserve 19 grip per hold left after this one, plus a small margin.
    local left=R.pitch-2-s.row%R.pitch
    for i=1,3 do
        local kind,cost,sec,danger=R.option(s,i,t)
        if not danger then
            if kind=="rock" then safe=i end
            if s.grip-cost>=left*19+3 and sec<shortest then
                shortest,fast=sec,i
            end
        end
    end
    return (policy=="pace" and fast) or safe or "brace"
end
local function run(seed,policy)
    local s,t=R.new(seed),0
    local falls,rests,moves=0,0,0
    local maxgap=0
    while not s.done and t<900 do
        local key=choose(s,t,policy)
        local action=R.act(s,t,key)
        if action=="move" then
            moves=moves+1
            t=s.ready
            R.tick(s,t,.05)
            if not s.done then
                for j=1,6 do t=t+.05 R.tick(s,t,.05) end
            end
        elseif action=="slip" then
            falls=falls+1
            local slipped=t
            R.resolve(s,{s},s.fall)
            t=s.untilFall+.3
            maxgap=math.max(maxgap,t-slipped)
        elseif action=="brace" then
            rests=rests+1
            for j=1,58 do t=t+.05 R.tick(s,t,.05) end
        else error("unhandled decision "..t.." "..key.." "..s.row) end
    end
    return s.done,s.row,falls,rests,t,maxgap
end
local medians={}
for _,policy in ipairs({"pace","rock","blind"}) do
    local times={}
    local totals={0,0,0}
    for seed=1,500 do
        local finished,row,falls,rests,t,delay=run(seed,policy)
        totals[1]=totals[1]+row
        totals[2]=totals[2]+falls
        totals[3]=totals[3]+rests
        if finished then times[#times+1]=t end
        assert(delay<5)
    end
    table.sort(times)
    if policy=="blind" then
        assert(#times<250 and totals[2]>0,"Check mindless middle tapping")
    else
        assert(#times==500,"No safe path through some routes")
        medians[policy]=(times[250]+times[251])/2
    end
    local median=medians[policy] and string.format("%.1fs",medians[policy]) or "n/a"
    print(string.format("%s %d/500 by 900s, median %s, mean row %.2f, falls %.2f, rests %.2f",
        policy,#times,median,totals[1]/500,totals[2]/500,totals[3]/500))
end
assert(medians.pace<medians.rock,"Faster choices should save time over rock on every row")
