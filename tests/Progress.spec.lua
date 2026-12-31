-- Run in the repository root with Lua 5.4 or texlua. No Roblox data access.
math.clamp=math.clamp or function(x,a,b) return math.min(b,math.max(a,x)) end
local P=dofile("src/server/Progress.luau")
local R=dofile("src/server/Routes.luau")
local T=dofile("src/server/Trek.luau")
local Store=dofile("src/server/ProfileStore.luau")
local function fresh() return P.init(T.new()) end
local s=fresh()
assert(P.valid(P.encode(s)))
assert(P.daily(s,86401) and not P.daily(s,172799) and P.daily(s,172800))
assert(not P.daily(s,86400) and s.coins==382)
assert(not P.finish(s) and s.trips==0)
T.act(s,"Register")
T.act(s,"Gear")
T.buy(s,4)
T.buy(s,2)
T.act(s,"Lookout")
T.act(s,"Repair")
P.record(s)
assert(P.current(s)==1 and P.badges(s).FirstSteps)
local function roundtrip(state)
    local copy=P.encode(state)
    assert(P.valid(copy))
    return P.restore(fresh(),copy)
end
s=roundtrip(s)
assert(s.gear and s.coat and s.layer=="coat" and s.bottles==1 and s.coins==282)
assert(not P.daily(s,172800))
for k=1,6 do
    local u=(k-1)*24
    P.observe(s,u+23,0,0,1)
    assert(not P.ready(s,1))
    P.observe(s,u+6,64,0,6)
    P.observe(s,u+6,0,23,6)
    assert(s.sections==0)
    for i=1,3 do P.observe(s,u+i*6,i==3 and 45 or 0,3,5+i*5) end
    assert(not P.ready(s,20) and P.ready(s,24))
    if k==1 then
        T.act(s,"Stamp")
        for _,id in ipairs({"Dispatch","Worker","Medic"}) do T.act(s,id) end
    else s.k=s.k+1 end
    P.record(s)
    s=roundtrip(s)
    assert(P.current(s)==math.min(k+1,6))
end
assert(P.finish(s) and not P.finish(s))
assert(s.trips==1 and s.album==7 and P.badges(s).Homecoming and P.badges(s).Seva)
s.stone=true
assert(R.update(s,50,3,-37,0)==0)
local _,fell=R.update(s,60,-55,-37,1)
assert(fell and s.branch==1)
R.update(s,340,75,-116,3)
assert(s.branch==1)
assert(R.percent(43)==0 and R.percent(354)==100)
for x=56,354 do
    assert(R.percent(x)>=R.percent(x-1))
    local y,z=R.sample(x)
    local height,lost=R.update(s,x,y+3,z,x/14)
    assert(not lost and height==y)
    if x>=59 then assert(R.carve(x,z,400)<y-3) end
    if x==177 or x==330 then
        s=roundtrip(s)
        local px,py,pz=R.spawn(s.branch)
        assert(px==x)
        assert(not select(2,R.update(s,px,py+5,pz,x/14)))
    end
end
assert(s.branch==3)
s.ridge=true
assert(P.badges(s).Explorer)
for x=354,44,-1 do
    local y,z=R.sample(x)
    R.update(s,x,y+3,z,50)
end
assert(s.branch==0)
s.receipts.test=123
local again=P.restart(s,fresh())
assert(again.k==1 and again.coins==s.coins and again.album==7 and again.trips==1)
assert(again.bottles==1 and again.gear and again.receipts.test==123 and not again.registered)
assert(again.delivery==0 and P.badges(again).Seva and P.badges(again).Explorer)
assert(not P.daily(again,172801))
local bad=P.encode(again)
bad.coins=-1
assert(not P.valid(bad))
bad=P.encode(again)
bad.version=999
assert(not P.valid(bad))
bad=P.encode(again)
bad.bottles=4
assert(not P.valid(bad))
print("Progress: gifts, 7 stamps, replay, equipment, branch save/return, achievements passed")
local time=10000
local db={calls=0,failures=2}
function db:UpdateAsync(key,callback)
    self.calls=self.calls+1
    if self.failures>0 then self.failures=self.failures-1 error("outage") end
    local result,users=callback(self[key])
    if result then
        assert(users[1]==101)
        self[key]=result
    end
    return result
end
local function open(id)
    return Store.open(db,"player",id,P.encode(fresh()),P.valid,function() return time end,function(dt) time=time+dt end,101)
end
local a=assert(open("A"))
assert(db.calls==3)
assert(a:write(P.encode(s),false))
local b,why=open("B")
assert(not b and why=="busy" and db.player.owner=="A")
time=time+151
b=assert(open("B"))
assert(b.data.receipts.test==123)
local ok,err=a:write(P.encode(fresh()),true)
assert(not ok and err=="lost" and db.player.owner=="B")
db.failures=4
assert(not b:write(P.encode(again),false))
assert(db.player.data.k==7)
assert(b:write(P.encode(again),true))
assert(db.player.owner=="")
local c=assert(open("C"))
assert(c.data.coins==again.coins and c.data.k==1 and c.data.trips==1)
assert(c:write(c.data,true))
db.player.data.version=99
local wrong,reason=open("D")
assert(not wrong and reason=="invalid" and db.player.data.version==99)
print("Store: retry, active/expired leases, stale release, outage, leave/rejoin, invalid data passed")
local gift={coins=0,day=0}
for i=1,8 do
    assert(P.daily(gift,i*86400))
    assert(not P.daily(gift,i*86400))
    assert(P.quest(gift,i*86400)>=100 and P.quest(gift,i*86400)==0)
end
assert(gift.giftIndex==1 and gift.coins==2864)

