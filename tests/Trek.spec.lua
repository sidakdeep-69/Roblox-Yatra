-- Run from the repository root with Lua 5.4. This file is outside Rojo.
math.clamp=math.clamp or function(v,low,high) return math.min(high,math.max(low,v)) end
local T=dofile("src/server/Trek.luau")
local s,other=T.new(),T.new()
T.act(s,"Gear")
assert(not s.gear)
T.act(s,"Register")
T.act(s,"Gear")
assert(s.danda and not other.registered and T.weight(s)==1)
T.act(s,"Stamp")
assert(not s.stamped and s.k==1)
for i=1,5 do T.act(s,"PackWater") end
assert(s.bottles==3 and T.weight(s)==4)
T.act(s,"Drink")
for i=1,3 do T.act(s,"PackFood") end
assert(s.bottles==2 and s.snacks==2 and T.weight(s)==4)
local light=T.new()
T.act(light,"Register")
T.act(light,"Gear")
s.energy=30
for i=1,25 do T.tick(s,.1,true,true,true,false,false) end
assert(s.energy>30)
s.energy=100
s.run,light.run=true,true
for i=1,25 do
    T.tick(s,.1,true,true,false,false,false)
    T.tick(light,.1,true,true,false,false,false)
end
assert(s.energy<light.energy and s.food<100 and s.water<100)
local before=s.energy
T.act(s,"Eat")
assert(s.energy>before and s.snacks==1)
local speed=T.tick(s,.1,true,true,true,true,false)
T.act(s,"Danda")
assert(T.tick(s,.1,true,true,true,true,false)<speed)
s.run=true
for i=1,220 do T.tick(s,.1,true,true,true,true,false) if not s.run then break end end
assert(s.energy<1 and not s.run)
s.energy=0
T.tick(s,1,false,false,false,false,true)
assert(s.energy==17)
T.act(s,"Repair")
assert(s.repaired and s.energy==100 and not other.repaired)
s.energy=5
T.act(s,"Repair")
assert(s.energy==5)
T.act(s,"Lookout")
T.act(s,"Stamp")
assert(s.k==2 and s.stamped and not other.stamped)
s.k=3
T.act(s,"Stamp")
assert(s.k==3)
print("Trek tests passed")
local x=T.new()
T.buy(x,1)
assert(x.coins==250 and x.snacks==0)
T.act(x,"Register")
T.act(x,"Gear")
T.buy(x,4)
T.buy(x,4)
T.buy(x,5)
assert(x.coins==130 and x.coat and not x.jacket)
T.buy(x,3)
T.act(x,"Medicine")
assert(x.meds==1)
x.hp=21
T.act(x,"Medicine")
assert(x.hp==66 and x.meds==0)
for i=1,4 do T.buy(x,2) end
assert(x.coins==45 and x.bottles==3)
T.buy(x,1)
assert(x.coins==45)
T.survive(x,10,true,24,true,false)
assert(x.warmth>95)
T.act(x,"Layer")
T.survive(x,40,true,24,true,false)
assert(x.warmth==0 and x.hp==0)
local TrekTestCoins=x.coins
T.rescue(x)
assert(x.coins==TrekTestCoins and x.hp==100 and x.warmth==90)
T.act(x,"Dispatch")
assert(x.delivery==0)
T.act(x,"Lookout")
T.act(x,"Stamp")
for _,key in ipairs({"Medic","Dispatch","Dispatch","Worker","Worker","Medic","Medic"}) do T.act(x,key) end
assert(x.delivery==3 and x.coins==185)
print("Economy, rescue, clothing and delivery passed")
local h=T.new()
assert(not T.strike(h,1,5,3,3,0))
h.registered=true
assert(not T.strike(h,1,4.9,3,3,0))
assert(not T.strike(h,1,5,-2,3,0))
assert(T.strike(h,1,5,3,3,0))
assert(not T.strike(h,1,6,3,3,0))
assert(not T.strike(h,2,7,3,3,0))
assert(h.hp==78)
print("Rockfall warning, safe lane and damage cap passed")
for _,id in ipairs({"Ice","Boards"}) do
    local state=T.new()
    state.registered=true
    state.run=true
    local x=id=="Ice" and -3 or 3
    assert(T.crossing(state,id,x,42,0,true))
    T.crossing(state,id,x,0,1,true)
    T.crossing(state,id,-x,0,2,true)
    assert(state.energy==100)
    T.crossing(state,id,x,0,3,true)
    assert(state.energy==82 and not state.run)
    state.run=true
    T.crossing(state,id,x,0,4,true)
    assert(state.energy==82)
    T.crossing(state,id,x,-70,5,true)
    state.danda=true
    T.crossing(state,id,x,38,6,true)
    T.crossing(state,id,x,0,8,true)
    assert(state.energy==76)
end
print("Both crossing lanes, warning grace, repeat cap and danda passed")
