-- Pure rules, no Roblox services. Run with texlua or Lua 5.4 from repo root.
math.clamp=math.clamp or function(x,a,b) return math.min(b,math.max(a,x)) end
local function module(id) return dofile("src/server/"..id..".luau") end
local P,T,F,L,C=module("Progress"),module("Trek"),module("Field"),module("Lakes"),module("Climate")
local function new() return P.init(T.new()) end
local function restore(s) return P.restore(new(),P.encode(s)) end
-- Fixed v1 fixture from B, deliberately independent of the v2 encoder.
local old={version=1,registered=true,gear=true,danda=true,repaired=true,stamped=true,
    visited=true,light=false,jacket=true,coat=false,darshan=true,finished=true,stone=true,
    ridge=false,everRepaired=true,everDelivered=false,coins=491,meds=1,bottles=1,snacks=2,
    k=7,delivery=2,album=7,trips=1,day=20750,branch=2,layer="jacket",receipts={test=456}}
local s=P.restore(new(),old)
assert(s.coins==491 and s.album==7 and s.branch==2 and s.receipts.test==456)
assert(s.charge==150 and s.mode==0 and s.lake==0 and P.encode(s).version==2)
assert(restore(s).layer=="jacket")
for k,v in pairs(old) do if k~="version" and k~="receipts" then assert(P.encode(s)[k]==v,k) end end
local bad=P.encode(s)
bad.lake,bad.lakeStage=1,1
assert(not P.valid(bad))
bad.branch=0
assert(P.valid(bad))
bad.charge=0/0
assert(not P.valid(bad))
bad=P.encode(s)
bad.mode=nil
assert(not P.valid(bad))
s=new()
assert(F.act(s,"Unknown")==nil)
F.act(s,"Mode")
assert(s.mode==1 and C.night(s,1))
F.act(s,"Mode")
assert(s.mode==2)
T.act(s,"Register")
F.act(s,"Mode")
assert(s.mode==2)
T.act(s,"Gear")
s.light=true
s.charge=1
local speed,expired=C.apply(s,1,"Blizzard",true,true,false,false)
assert(expired and not s.light and s.charge==0 and speed<1 and s.energy<100 and s.warmth<100)
F.act(s,"Charge")
assert(s.charge==150 and s.warmth==100)
F.act(s,"Spring")
assert(restore(s).spring==1)
s.k=4
s.stamped,s.visited=true,true
F.act(s,"Reunite")
F.act(s,"Signal")
assert(s.coins==250 and s.guide==0)
F.act(s,"Meet")
s.run=true
for i=1,40 do F.pace(s,true,.1) end
F.act(s,"Signal")
assert(s.guide==1 and s.gap>5)
for i=1,30 do F.pace(s,false,.1) end
assert(s.gap==0)
s=restore(s)
F.act(s,"Signal")
F.act(s,"Reunite")
assert(s.coins==250 and s.guide==2)
s.k=5
F.act(s,"Reunite")
F.act(s,"Reunite")
assert(s.coins==370 and restore(s).guide==3)
for _,key in ipairs({"Clean2","Clean2","Clean1","Clean3","Clean3"}) do
    F.act(s,key)
    s=restore(s)
end
assert(s.coins==460 and s.cleanup==7)
s.k=7
assert(P.finish(s) and not P.finish(s) and s.hardWins==1)
for _,key in ipairs({"PhotoFalls","PhotoPeak","PhotoFalls","PhotoChora","PhotoVasuki"}) do F.act(s,key) end
assert(s.coins==520)
for id,r in ipairs(L.trails) do
    local function tick(d)
        local y,z=L.sample(id,d)
        return L.update(s,d,y+3,z,d/21)
    end
    tick(50)
    tick(r.finish)
    assert(s.lake==id and s.lakeStage==1)
    local y,n=L.sample(id,58)
    assert(select(2,L.update(s,58,y-14,n,3)))
    for d=56,r.finish do
        local h,lost,percent=tick(d)
        assert(h and not lost and percent>=0 and percent<=100)
        if d==193 or d==r.finish-6 then
            s=restore(s)
            local x,sy,z=L.spawn(s)
            assert(x==-d and sy==h and z==-select(2,L.sample(id,d)))
            assert(not select(2,L.update(s,-x,sy+4,-z,d/21)))
        end
    end
    assert(s.lakeStage==3)
    F.act(s,"Photo"..r.goal)
    F.act(s,"Photo"..r.goal)
    assert(s.coins==(id==1 and 590 or 690))
    if id==1 then
        for d=r.finish,45,-1 do tick(d) end
    else
        assert(select(3,F.act(s,"LakeBack"))=="return")
        L.clear(s)
    end
    assert(s.lake==0 and s.lakeStage==0)
end
local fresh=P.restart(s,new())
assert(fresh.guide==0 and fresh.cleanup==7 and fresh.photoVasuki==1 and fresh.mode==0)
assert(fresh.hardWins==1 and fresh.coins==690)
assert(C.night(fresh,96) and not C.night(fresh,116))
print("Field: v1 migration, modes, quest order, recharge, replay and both lake routes passed")
local c=C.new(0,{NextInteger=function(_,a,b) return b end})
assert(C.tick(c,54)=="Clear" and C.tick(c,55)=="Fog" and C.tick(c,85)=="Clear")
assert(C.localSky("Snow",44)=="Fog" and C.localSky("Thunderstorm",103)=="Blizzard")
C.force(c,"Rain",99)
assert(C.tick(c,105)=="Rain" and C.tick(c,129)=="Clear")
for _,id in ipairs({"Landslide","Avalanche"}) do
    s.hp=100
    assert(C.hit(s,id,10,11,true,2,0)=="warning")
    assert(C.hit(s,id,10,16,false,2,0)=="active" and s.hp==100)
    assert(C.hit(s,id,10,16.2,true,2,0)=="hit")
    local hp=s.hp
    assert(hp==(id=="Avalanche" and 76 or 83))
    assert(C.hit(s,id,10,17,true,2,0)=="active" and s.hp==hp)
    assert(C.hit(s,id,10,19,true,2,0)=="clear")
    assert(C.hit(s,id,30,36,true,2,0)=="active" and s.hp==hp)
    s.registered=false
    C.hit(s,id,40,41,true,2,0)
    C.hit(s,id,40,46,true,2,0)
    assert(s.hp==hp)
    s.registered=true
end
print("Climate: regional fronts, warning time, safe lanes, one hit, late arrivals and visitors passed")
