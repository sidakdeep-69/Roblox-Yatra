-- Run the actual lab server with a controlled clock and player connections.
local R=dofile("prototype/Rules.luau")
math.randomseed(471,91)
local function signal()
    return {Connect=function(self,handler) self.fire=handler end}
end
local clock,shutdown=100
local input={OnServerEvent=signal()}
local players={PlayerAdded=signal(),PlayerRemoving=signal(),GetPlayers=function() return {} end}
local events={}
local services={
    ServerScriptService={FindFirstChild=function() end},
    ReplicatedStorage={WaitForChild=function(_,key) return key end,FindFirstChild=function() end},
    Players=players,
    RunService={Heartbeat=signal(),IsStudio=function() return false end},
    AnalyticsService={LogCustomEvent=function(_,p,event,value,fields)
        assert(type(fields.CustomField01)=="string","Roblox only accepts the field name")
        table.insert(events,{p=p,key=event,value=value,team=fields.CustomField01})
    end}
}
local function count(p,key)
    local n,found=0
    for _,e in ipairs(events) do
        if e.p==p and e.key=="Wall_"..key then n=n+1 found=e end
    end
    return n,found
end
local transform={}
function transform:Lerp() return self end
local function frame() return setmetatable({},{__index=transform,__add=frame,__mul=frame}) end
local env=setmetatable({
    game={GetService=function(_,name) return assert(services[name],name) end,
        BindToClose=function(_,fn) shutdown=fn end},
    workspace={GetServerTimeNow=function() return clock end},
    Instance={new=function(name) assert(name=="RemoteEvent") return input end},
    Enum={AnalyticsCustomFieldKeys={CustomField01={Name="CustomField01"}}},
    require=function(key) assert(key=="WallRules") return R end,
    Vector3={new=frame},CFrame={new=frame,Angles=frame},
    table=setmetatable({find=function(t,v) for i,x in ipairs(t) do if v==x then return i end end end},{__index=table}),
    math=setmetatable({clamp=function(x,a,b) return math.max(a,math.min(x,b)) end},{__index=math}),
},{__index=_G})
function input:FireClient(p,msg) p.note=msg end
assert(loadfile("prototype/Wall.server.luau","t",env))()

local function tick(seconds)
    local target=clock+seconds
    repeat
        local delta=math.min(.06,target-clock)
        clock=clock+delta
        services.RunService.Heartbeat.fire(delta)
    until clock>=target
end
local function player(id)
    local p={UserId=id,Name="P"..id,DisplayName="P"..id}
    function p:SetAttribute(k,v) self[k]=v end
    p.root={CFrame=frame(),Parent=true}
    p.Character={FindFirstChild=function(_,key) assert(key=="HumanoidRootPart") return p.root end}
    players.PlayerAdded.fire(p)
    return p
end
local function send(p,key,id,rev)
    input.OnServerEvent.fire(p,key,id,p.LabRow,p.LabSeed,rev or p.LabRev)
end
local function ready(p)
    tick(math.max(.13,p.LabReady-clock+.13))
end
local function move(p)
    ready(p)
    local row=p.LabRow
    local lane=p.LabLane
    for i=1,3 do
        if R.hold(p.LabSeed,row+1,i)=="rock" then lane=i end
    end
    if p.LabGrip<38 and row%R.pitch~=0 then
        send(p,"brace")
        tick(2.9)
    end
    send(p,lane)
    assert(p.LabRow==row+1,p.Name.." blocked at "..row..", grip "..p.LabGrip..", last note "..tostring(p.note))
end

local a,b,c,d,e=player(1),player(2),player(3),player(4),player(5)
tick(.2)
for _,p in ipairs({a,b,c,d,e}) do
    assert(p.root.Anchored and p.LabRow==0 and p.LabSize==1)
    send(p,"team")
end
assert(a.LabSize==4 and d.LabSize==4 and a.LabSeed==d.LabSeed and e.LabSize==1)
assert(a.LabNext==b.UserId and b.LabNext==c.UserId and c.LabNext==d.UserId)
players.PlayerRemoving.fire(e)
assert(count(e,"LeftBeforeClimb")==1 and count(e,"Abandoned")==0)
tick(.2)
input.OnServerEvent.fire(a,2,0,0,a.LabSeed+1,a.LabRev)
tick(.2)
input.OnServerEvent.fire(a,2,0,5,a.LabSeed,a.LabRev)
tick(.2)
send(a,2,0,a.LabRev+1)
tick(.2)
send(a,1.5)
tick(.2)
send(a,0/0)
tick(.2)
send(a,{key=2})
assert(a.LabRow==0 and count(a,"Start")==0)
for i=1,4 do move(a) end
ready(a)
send(a,2)
assert(a.LabRow==4 and a.note:find("taut"))
for _,p in ipairs({d,c}) do
    send(p,"detach")
    players.PlayerRemoving.fire(p)
end
assert(a.LabSize==2 and b.LabNext==nil)
-- An out-of-grip move on one end can be caught by the other end.
move(b)
local function forceSlip(p)
    ready(p)
    while p.LabFall==0 do
        tick(.15)
        assert(clock<250,"no idle fall")
    end
end
forceSlip(a)
assert(b.LabCatch>clock)
send(b,"brace")
tick(R.swing+.12)
assert(count(b,"Catch")==1 and a.LabRow==3)
assert(count(a,"Fall")==1)
-- Climb to a shared ledge, request a lift, then leave while carrying.
while a.LabRow<6 or b.LabRow<6 do
    move(a.LabRow<b.LabRow and a or b)
end
ready(a)
ready(b)
send(a,"carry",b.UserId)
assert(not a.LabPack and not b.LabRider)
send(b,"help")
tick(.2)
send(a,"carry",e.UserId)
assert(not a.LabPack and not b.LabRider)
tick(.2)
send(a,"carry",b.UserId)
assert(a.LabPack and b.LabRider and count(a,"Carry")==1)
send(b,3)
assert(b.LabRow==6)
move(a)
assert(b.LabRow==a.LabRow and a.LabGrip<=63)
players.PlayerRemoving.fire(a)
assert(not b.LabRider and b.LabSize==1)
assert(count(a,"Abandoned")==1 and count(a,"Finished")==0)
move(b)
while b.LabRow<R.top do move(b) end
assert(b.LabFinishing and not b.LabDone and count(b,"Finished")==0)
local seed=b.LabSeed
tick(.12)
send(b,"again")
assert(b.LabRow==R.top)
ready(b)
assert(b.LabDone and count(b,"Finished")==1)
send(b,"again")
assert(b.LabSeed~=seed and b.LabRow==0 and count(b,"SecondRun")==0)
tick(.2)
send(b,1)
send(b,1)
assert(b.LabRow==1 and count(b,"Start")==2 and count(b,"SecondRun")==1)
local first,event=count(b,"FirstClimbSeconds")
assert(first==1 and event.value>0 and event.value<60 and event.team=="Team2")
-- Two late joiners form a different team. They cannot attach to a run in progress.
local f,g=player(6),player(7)
tick(.2)
send(b,"team")
send(f,"team")
send(g,"team")
assert(f.LabSize==2 and b.LabSize==1 and g.LabTeam==f.UserId)
move(f)
local before=f.LabRev
tick(.15)
send(f,2)
assert(f.LabRev==before and f.LabRow==1)
-- A new character resumes at the server's existing row.
f.root={CFrame=frame(),Parent=true}
tick(.15)
assert(f.root.Anchored and f.LabRow==1)
players.PlayerRemoving.fire(g)
assert(f.LabSize==1 and count(g,"LeftBeforeClimb")==1)
players.PlayerRemoving.fire(f)
assert(count(f,"Abandoned")==1)
shutdown()
players.PlayerRemoving.fire(b)
assert(count(b,"Abandoned")==1 and count(b,"Finished")==1)
print("One Rope server passed: team cap, stale inputs, tension, catch, lift, disconnect, landing, replay and analytics")
