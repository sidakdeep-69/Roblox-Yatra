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
for i=1,220 do T.tick(s,.1,true,true,true,true,false) end
assert(s.energy==0 and not s.run)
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
