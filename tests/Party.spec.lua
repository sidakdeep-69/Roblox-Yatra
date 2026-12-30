math.clamp=function(v,a,b) return math.max(a,math.min(v,b)) end
local Party=dofile("src/server/Party.luau")
local D=dofile("src/server/Dome.luau")
local Trek=dofile("src/server/Trek.luau")
local Field=dofile("src/server/Field.luau")
local positions={__sub=function(a,b) return {Magnitude=math.abs(a.x-b.x)} end}
local states,rosters,users={},{},{}
for i=1,5 do
    local c={Position=setmetatable({x=i},positions),Health=100}
    function c:FindFirstChild() return self end
    function c:FindFirstChildOfClass() return self end
    local p={Character=c,Name=tostring(i)}
    users[i]=p
    states[p]=Trek.new()
    local s=states[p]
    s.registered,s.stamped,s.guide,s.k,s.gap=true,true,0,5,0
end
local team=Party.new(states,function(p,key,v)
    if key=="Roster" then rosters[p]={table.unpack(v)} end
end,function()end)
local a,b,c,d,e=table.unpack(users)
local request=team.request
request(b,"Accept",a,1)
assert(not team.warm(a))
request(a,"Invite",b,2)
request(b,"Accept",a,33)
assert(not team.warm(a))
for i,q in ipairs({b,c,d,e}) do
    request(a,"Invite",q,40+i)
    request(q,"Accept",a,40+i)
end
assert(#rosters[a]==4 and team.warm(b) and not team.warm(e))
local s,t=states[a],states[b]
s.meds,t.hp=2,20
request(a,"Medicine",b,50)
assert(s.meds==1 and t.hp==65)
request(a,"Medicine",b,50)
assert(s.meds==1)
t.fall={}
request(a,"Medicine",b,51)
assert(s.meds==1)
t.fall=nil
b.Character.Position.x=22
request(a,"Medicine",b,52)
assert(s.meds==1 and not team.warm(b))
b.Character.Position.x=1
s.lake,t.lake,s.oxygen,t.oxygen=1,1,25,80
request(a,"Oxygen",b,53)
assert(s.oxygen==20 and t.oxygen==85)
s.lake,t.lake=0,0
for _,item in ipairs({{"delivery",Trek.contract,"Dispatch","Worker","Medic"},{"guide",Field.act,"Meet","Signal","Reunite"}}) do
    for i=3,5 do
        local key=item[i]
        local function apply(x) item[2](x,key) end
        apply(s)
        team.mission(a,item[1],i-3,apply)
        assert(t[item[1]]==i-2)
    end
end
assert(s.coins==570 and t.coins==570 and states[e].coins==250)
team.mission(a,"guide",3,function() error("duplicate") end)
assert(t.coins==570)
team.remove(a)
assert(rosters[b][1]==b and #rosters[b]==3)
request(b,"Remove",c,70)
request(d,"Leave",nil,71)
assert(#rosters[b]==0 and not team.warm(b))
for _,x in ipairs({1220,1370,1536,1762,3270,4660}) do
    local y=D.sample(x)
    assert(D.fatalGap(x,y-20) and not D.fatalGap(x,y+3))
end
assert(not D.fatalGap(2260,0))
print("Party size, invites, warmth, transfers, mission rewards, succession and fatal gaps passed")
request(a,"Invite",b,80)
request(b,"Accept",a,81)
t.food,t.warmth=60,85
local before=s.coins
request(a,"Meal",b,82)
assert(s.coins==before-35 and t.food==100 and t.warmth==100)
request(a,"Meal",b,84)
assert(s.coins==before-35)
local test=Party.new(states,function(p,k,v) if k=="Roster" then rosters[p]=v end end,function()end)
test.request(a,"Invite",b,200)
test.request(b,"Accept",a,201)
test.request(b,"Disband",nil,202)
assert(#rosters[b]==2)
test.request(a,"Disband",nil,203)
assert(#rosters[a]==0 and #rosters[b]==0)
s.branch,t.branch=0,0
local beforeA,beforeB=s.coins,t.coins
team.gate(a,101)
team.gate(b,101)
assert(s.coins==beforeA+40 and t.coins==beforeB+40)
t.k=4
team.gate(a,102)
assert(s.coins==beforeA+40 and t.coins==beforeB+40)
t.k=5
team.gate(b,102)
assert(s.teamDay==102 and t.teamDay==102 and s.coins==beforeA+80)
