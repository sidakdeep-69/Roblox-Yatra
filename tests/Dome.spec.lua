-- Portable trek simulation with a minimal transform stub for clipped movement.
math.clamp=math.clamp or function(x,a,b) return math.min(b,math.max(a,x)) end
math.noise=math.noise or function(x,y,z) return .4*math.sin(.7*x+.2*y+.9*z) end
local D=dofile("src/server/Dome.luau")
local P=dofile("src/server/Progress.luau")
local T=dofile("src/server/Trek.luau")
local C=dofile("src/server/Climate.luau")
local function add(a,b) return setmetatable({X=a.X+b.X,Y=a.Y+b.Y,Z=a.Z+b.Z},getmetatable(a)) end
local function vec(x,y,z) return setmetatable({X=x,Y=y,Z=z},{__add=add}) end
local env=setmetatable({
    require=function(id) assert(id=="Dome") return D end,
    script={Parent={WaitForChild=function(_,id) return id end}},
    Vector3={new=vec,zero=vec(0,0,0)},CFrame={lookAt=function(x) return x end}
},{__index=_G})
local A=assert(loadfile("src/server/Climb.luau","t",env))()
local function fresh() return P.init(T.new()) end
local function save(s)
    local d=P.encode(s)
    assert(P.valid(d))
    return P.restore(fresh(),d)
end
local v2=P.encode(fresh())
for _,k in ipairs({"suit","ownsRed","ownsBlack","down","summits","returns","mirror"}) do v2[k]=nil end
v2.version,v2.lakeStage,v2.k,v2.coins,v2.photoVasuki=2,3,7,719,1
for id=1,2 do
    v2.lake=id
    local migrated=P.restore(fresh(),v2)
    assert(migrated.lake==0 and migrated.lakeStage==0 and migrated.k==7 and migrated.coins==719 and migrated.photoVasuki==1)
end
local s=fresh()
s.coins=1100
assert(not select(2,D.equip(s,7)))
assert(not select(2,D.equip(s,3)) and s.coins==1100)
s.ownsBlack=1
D.equip(s,3)
assert(s.suit==3 and s.coins==1100 and s.charge==150)
s.snacks=6
s=save(s)
assert(not select(2,D.equip(s,1)))
s.snacks=0
D.equip(s,1)
D.equip(s,3)
assert(s.ownsBlack==1 and s.suit==3 and s.coins==1100)
D.equip(s,2)
assert(s.suit==3)
s.coins=550
s.ownsRed=1
D.equip(s,2)
assert(s.suit==2 and s.coins==550 and s.charge==150)
local invalid=P.encode(s)
invalid.ownsRed=0
assert(not P.valid(invalid))
for difficulty=0,2 do
    s.mode=difficulty
    s.energy=12
    s.registered=true
    for i=1,40 do
        T.tick(s,.1,true,true,true,false,false)
        C.apply(s,.1,"Blizzard",true,true,false,false)
    end
    assert(s.energy>12)
end
assert(D.altitude(2190)==6831 and D.altitude(832)==5000)
local bed,w=D.surface(2270,-995,0)
assert(w and w-bed>30)
local last=0
local steep=0
for d=55,4980 do
    local y,n=D.sample(d)
    local h,w=D.surface(d,n,0)
    assert(not w,"flooded route "..d)
    local bridge=d>=1515 and d<=1557
    local rope=(d>=3478 and d<=3515) or (d>=4088 and d<=4125)
    if not bridge and not rope and d>56 then
        assert(math.abs(h-y)<6,"blocked trail "..d.." "..h.." "..y)
        steep=math.max(steep,math.abs(h-last))
    end
    last=h
end
print("Profile migration, kit ownership, walking recovery, basin and trail OK. Max rise per stud",steep)
local base=vec(0,0,0)
local function roundtrip(tier)
    local state=fresh()
    state.k,state.stamped,state.visited,state.registered=7,true,true,true
    state.coins=1200
    assert(select(2,D.equip(state,tier,true)))
    local t,d,dir=0,50,1
    local root={Anchored=false}
    local pauses,clips=0,0
    local lastStage=0
    while t<3700 do
        local y,n=D.sample(d)
        if state.rope then
            if state.rope.paused and state.energy>85 then
                pauses=pauses+1
                state.rope.paused=false
            end
            y=A.step(state,root,base,.1)
            d=D.project(root.CFrame.X,root.CFrame.Z)
        else
            local _,lost=D.update(state,d,y+3,n,t)
            assert(not lost,"unexpected recovery at "..d.." stage "..state.lakeStage.." dir "..dir)
            if lastStage~=state.lakeStage then
                lastStage=state.lakeStage
                D.refill(state)
                local check=save(state)
                local x,h,z=D.spawn(check)
                assert(not select(2,D.update(check,-x,h+3,-z,t)))
            end
            if dir==1 and d>=4979 then
                assert(state.lakeStage==8)
                A.action(state,"DomeTop",root)
                A.action(state,"DomeTop",root)
                assert(state.summits==1 and state.down==1)
                dir=-1
            elseif dir==-1 and d<=90 then
                assert(state.lakeStage==1)
                assert(not select(2,A.action(state,"DomeLeave",root)))
                D.update(state,44,3,37,t+.1)
                break
            end
            if math.abs(d-2260)<1 then A.action(state,"Mirror",root) end
            for i,row in ipairs(D.walls) do
                local edge=dir==1 and row[1]-5 or row[2]+5
                if math.abs(d-edge)<.5 then
                    A.clip(state,root,i,dir==-1)
                    assert(root.Anchored and state.rope,"clip "..i.." at "..d)
                    clips=clips+1
                end
            end
            if not state.rope then
                T.tick(state,.1,true,true,false,false,false)
                d=d+dir*.8
            end
        end
        D.expose(state,.1,D.altitude(y),"Clear",false)
        assert(state.hp>0,"collapsed at "..d)
        t=t+.1
    end
    assert(state.returns==1 and state.lake==0 and state.mirror==1 and clips==4 and not root.Anchored)
    assert(save(state).summits==1)
    print("Round trip passed",tier,"pauses",pauses,"model seconds",math.floor(t))
    return t,pauses,state.oxygen,state.warmth
end
local t,pauses,oxygen,warmth=roundtrip(1)
local F=dofile("src/server/Field.luau")
for id,tier in ipairs(D.tiers) do
    assert(tier.cold==1 and tier.air==1 and tier.speed==1 and tier.charge==150 and tier.capacity==4)
    if id>1 then
        local tt,n,o,w=roundtrip(id)
        assert(tt==t and n==pauses and o==oxygen and w==warmth)
    end
    local x=fresh()
    x.registered=true
    assert(select(2,D.equip(x,id,true)) and T.capacity(x)==4)
    x.charge=1
    C.apply(x,20,"Clear",false,false,true,false)
    assert(x.charge==150)
    x.charge=1
    F.act(x,"LakeFire")
    assert(x.charge==150 and P.restart(x,fresh()).charge==150)
    x.snacks=4
    assert(T.buy(x,1):find("Bag full") and T.act(x,"PackFood"):find("Bag full"))
    x.snacks,x.bottles=0,3
    assert(T.buy(x,3):find("Bag full") and T.act(x,"PackWater"):find("Bag full"))
    if tier.grade==3 or tier.grade==2 or id==2 or id==3 then
        -- Verify the old 5/6 slot format for both coin and pass owners.
        local grade=tier.grade or id
        for _,pass in ipairs({false,true}) do
            local old=fresh()
            old.registered=true
            if not pass then old["owns"..tier.name]=1 end
            assert(select(2,D.equip(old,id,pass)))
            old.receipts.keep=100
            local raw=P.encode(old)
            raw.snacks,raw.charge=3+grade,75*(grade+1)
            old=P.restore(fresh(),raw)
            assert(old.charge==150 and old.snacks==raw.snacks and T.capacity(old)==4)
            if pass then
                assert(D.syncPass(old,true) and old.charge==150)
                assert(D.syncPass(old,false) and old.charge==150)
            end
            local copy=P.encode(old)
            assert(P.valid(copy) and copy.charge==raw.charge and copy.receipts.keep==100)
            assert(copy.snacks==raw.snacks and copy.style==raw.style and copy.passStyle==raw.passStyle)
            old.charge=60
            old=save(old)
            assert(old.charge==60,"Rejoining must not recharge a legacy torch")
            assert(not select(2,D.equip(old,1)) and T.buy(old,2):find("Bag full"))
            for i=5,raw.snacks do T.act(old,"Eat") end
            assert(select(2,D.equip(old,1)) and save(old).snacks==4)
            raw.charge=raw.charge+1
            assert(not P.valid(raw))
        end
    end
end
print("All colors have identical climb, exposure, inventory and battery limits. Legacy saves load.")
for id=4,6 do
    local x=fresh()
    x.coins=5000
    assert(not select(2,D.equip(x,id)))
    x["owns"..D.tiers[id].name]=1
    assert(select(2,D.equip(x,id)))
    x=save(x)
    assert(x.style==id and x.coins==5000 and x.charge==D.tiers[id].charge)
    assert(select(2,D.equip(x,id)))
    local invalid=P.encode(x)
    invalid["owns"..D.tiers[id].name]=0
    assert(not P.valid(invalid))
end
local legacy=P.encode(s)
legacy.style,legacy.ownsBlue,legacy.ownsWhite,legacy.ownsGreen=nil,nil,nil,nil
assert(P.restore(fresh(),legacy).style==s.suit)
assert(D.ice(1690) and D.ice(3180) and D.ice(4550) and not D.ice(2260))
assert(D.exposure(3200,31)=="warn" and D.exposure(3200,36)=="gust")
for _,camp in ipairs(D.camps) do assert(not D.exposure(camp,37)) end
assert(not D.exposure(3490,38) and not D.exposure(1540,37))
print("C3 kit persistence, forged ownership, legacy profiles, ice and gust windows passed")

for id=2,6 do
    local x=fresh()
    assert(select(2,D.equip(x,id,true)))
    x.snacks=D.tiers[id].capacity
    x=save(x)
    assert(x.passStyle==id and x.style==1 and not D.syncPass(x,false))
    assert(D.syncPass(x,true) and x.style==id and x.charge==D.tiers[id].charge)
    assert(D.syncPass(x,false) and x.style==1 and x.charge==150)
    assert(save(x).snacks==D.tiers[id].capacity)
    assert(not select(2,D.equip(x,id)))
end
-- The survey continues past the former backdrop limits. Check both
-- slopes, the crest and the reverse face, including the old clipped edge.
for n=-118,2000,8 do
    local prev
    for d=4890,5620,4 do
        local h=D.surface(d,n,0)
        assert(h<2430 and h>0, "summit outlier "..d..","..n)
        if prev then assert(math.abs(h-prev)<42,"skyline discontinuity "..d..","..n) end
        prev=h
    end
end
for d=4520,5620,8 do
    for _,n in ipairs({-122,1086,2040}) do
        assert(math.abs(D.surface(d,n,0)-D.surface(d,n+4,0))<40)
    end
end
local summit,axis=D.sample(4980)
for _,side in ipairs({-1,1}) do
    assert(D.surface(4980,axis+side*170,0)<summit-52)
end
print("C4 verified equips, stale passes, retained supplies and summit regression passed")

-- C5.1. Test both rows of tents and the walking exits independently.
for i,d in ipairs(D.camps) do
    if i<8 then
        local y,n=D.sample(d)
        for x=-11,11 do
            for _,side in ipairs({-1,1}) do
                for z=5,15 do
                    local h,w=D.surface(d+x,n+side*z,0)
                    assert(not w and h<=y-2,"tent clearance "..i)
                end
                local edge=D.surface(d+side*15,n,0)
                if i==1 and side==-1 then
                    assert(edge<=y-2,"west approach foundation")
                else
                    assert(math.abs(edge-y)<1.1,"camp exit "..i)
                end
            end
        end
    end
end
print("C5.1 camp footprints and route exits passed")
Enum={Material={Snow="snow",Slate="slate",Rock="rock",Glacier="glacier",Pebble="pebble"}}
assert(D.cover(1340,540,425,550,.52,0,"ice")=="glacier")
assert(D.cover(1340,430,425,550,2,0,"ice")=="ice")
assert(D.cover(4300,610,425,1940,2,0,"snow")=="rock")
assert(D.cover(4300,610,425,1940,.15,.24,"rock")=="snow")
assert(D.cover(2260,455,225,812,1.6,0,"lake",819)=="lake")
local function load(stage,running)
    local s=fresh()
    s.lake,s.lakeStage,s.gear,s.registered,s.run=1,stage,true,true,running
    s.energy=80
    T.tick(s,1,true,true,false,false,false)
    return s.energy
end
assert(load(5,true)<load(2,true) and load(5,false)>80)
print("C5.5 slope, protected trail, ice, lake, pack and walking checks passed")

-- Snow all the way across the old unpainted shoulder, even at the crown.
Enum={Material={Grass="Grass",Snow="Snow",Ice="Ice",Slate="Slate",Rock="Rock"}}
for d=4200,5020,4 do
    local y,n=D.sample(d)
    for offset=-16,16 do
        local cover=D.cover(d,n+offset,n,y,0,0,"Grass",nil)
        assert(cover=="Snow","green streak "..d.."/"..offset)
        if math.abs(offset)<11 then
            assert(D.cover(d,n+offset,n,y,0,0,"Ice",nil)=="Ice")
        end
    end
end
print("Glacier shoulders and painted ice passed")

for _,wall in ipairs({1,2}) do
    local state={lake=1,lakeStage=wall+5,down=0,gear=false,energy=100,suit=1}
    local root={}
    A.action(state,"Axe"..wall,root)
    assert(not state.rope)
    state.gear=true
    A.action(state,"Axe"..wall,root)
    assert(state.rope.axe and root.Anchored)
    A.plant(state)
    A.plant(state)
    assert(state.energy==93)
    for tick=1,1000 do
        if not state.rope then break end
        A.plant(state)
        A.step(state,root,vec(0,0,0),.05)
    end
    assert(not state.rope and not root.Anchored and state.passed==state.lakeStage)
end
for i=0,5 do
    assert(D.ridge(4500,28*i+9)=="lull")
    local w,n=D.ridge(4500,28*i+10)
    assert(w=="warn" and n==6)
    assert(D.exposure(4750,28*i+16)=="gust")
    assert(not D.exposure(4660,28*i+16))
end
assert(not D.ridge(4489,21) and not D.ridge(4980,21))
print("Both manual axe climbs and summit forecast cycles passed")

for i=0,3 do
    for t=16,27 do assert(D.ridge(4500,i*28+t)=="gust") end
    assert(D.ridge(4500,i*28+28)=="lull")
end
assert(D.ridge(4500,21,6)=="lull" and D.ridge(4500,44,6)=="gust")
assert(D.ridge(4500,21,5)=="gust")
for d=4975,5020 do
    local floor,n=D.sample(d)
    for side=-31,31 do
        if ((d-4991)*1.08)^2+side^2<=32^2 then
            local h=D.surface(d,n+side,0)
            assert(math.abs(h-floor)<2)
            local s={lake=1,lakeStage=8,down=0}
            assert(not select(2,D.update(s,d,h+3,n+side,0)))
        end
    end
end
print("Summit panorama walk, full wind duration and late arrivals passed")
