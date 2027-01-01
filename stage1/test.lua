local R=dofile("Rules.luau")
local function safe(s)
    for lane=1,3 do
        local k=R.option(s,lane)
        if k=="rock" or k=="ledge" then return lane end
    end
    error("no safe hold")
end
local function policy(seed,fast)
    local s=R.new(seed,0,1)
    local t=0
    while not s.done do
        assert(s.moves<=R.rows)
        local pick=safe(s)
        if fast then
            local best=math.huge
            for lane=1,3 do
                local _,c,d=R.option(s,lane)
                if c<=s.grip and d<best then best,pick=d,lane end
            end
        end
        local _,c=R.option(s,pick)
        while s.grip<c do
            assert(R.advance(s,t,"rest")=="rest")
            t=s.ready
            assert(R.tick(s,t)=="rested")
        end
        local result=R.advance(s,t,pick)
        assert(result=="move" and s.grip>=0)
        assert(not R.advance(s,t+.01,1))
        t=s.ready
        if s.finishing then assert(R.tick(s,t)=="finish") end
    end
    assert(s.row==R.rows and s.moves==R.rows and s.falls==0)
    assert(not R.advance(s,t+1,1))
    return t
end
local min,max,fastMin,fastMax=1000,0,1000,0
local layouts={}
for seed=1,5000 do
    local pattern={}
    for row=1,R.rows do
        local counts={}
        for lane=1,3 do
            local k=R.hold(seed,row,lane)
            counts[k]=(counts[k] or 0)+1
            pattern[#pattern+1]=k
        end
        if row%R.pitch==0 or row==R.rows then assert(counts.ledge==3)
        else assert(counts.rock==1 and counts.ice==1 and counts.edge==1) end
    end
    layouts[table.concat(pattern,",")]=true
    local t=policy(seed,false)
    assert(t>=60 and t<=90, "safe time "..t)
    min,max=math.min(min,t),math.max(max,t)
    local f=policy(seed,true)
    fastMin,fastMax=math.min(fastMin,f),math.max(fastMax,f)
end
local unique=0
for _ in pairs(layouts) do unique=unique+1 end
assert(unique>4900)
for row=1,R.rows-1 do
    if row%R.pitch~=0 then
        local s=R.new(11,0,1)
        s.row,s.grip=row,0
        assert(R.advance(s,0,2)=="fall")
        assert(s.grip==100 and s.row==row-row%R.pitch and s.ready<=5)
        assert(not R.advance(s,s.ready-.01,2))
        assert(R.advance(s,s.ready,2)=="move")
    end
end
local s=R.new(1,0,1)
s.grip=30
assert(R.advance(s,0,"rest")=="rest")
assert(not R.advance(s,1.8,1))
assert(R.tick(s,1.8)=="rested" and s.grip==73)
assert(not R.advance(s,1.8,"bogus"))
assert(not R.advance(s,1.8,0))
print(string.format("PASS 5000 seeds, %d unique layouts, safe %.2f–%.2fs, fast %.2f–%.2fs; recovery, rest, invalid inputs, completion",unique,min,max,fastMin,fastMax))
