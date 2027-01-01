local Players=game:GetService("Players")
local Store=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
-- Never run alongside the main game or the earlier lab.
if script.Parent:FindFirstChild("Trail") or script.Parent:FindFirstChild("WallLab") then
    warn("[SoloWall] Wrong place. Use an empty baseplate.")
    return
end
local R=require(Store:WaitForChild("SoloWallRules"))
local re=Instance.new("RemoteEvent")
re.Name="SoloWallInput"
local spawn=Instance.new("SpawnLocation")
spawn.Name="SoloWallSpawn"
spawn.Size=Vector3.new(22,1,10)
spawn.Position=Vector3.new(0,3,3)
spawn.Anchored=true
spawn.Neutral=true
spawn.Duration=0
spawn.Color=Color3.fromRGB(137,140,144)
spawn.Parent=workspace
local p,s,root,travel,lastPacket,joined=nil,nil,nil,nil,0,0
local function time() return workspace:GetServerTimeNow() end
local function log(event,extra)
    print(string.format("[SoloWall] run=%d seed=%d event=%s row=%d grip=%d elapsed=%.2f %s",
        s.run,s.seed,event,s.row,s.grip,time()-(s.started or joined),extra or ""))
end
local function pose(row,lane)
    return CFrame.new((lane-2)*4.5,7+row*4.6,3)
end
local function publish(kind,detail)
    if not p or not s then return end
    re:FireClient(p,{seed=s.seed,row=s.row,lane=s.lane,grip=s.grip,ready=s.ready,
        run=s.run,rev=s.rev,done=s.done,finishing=s.finishing==true,
        restGain=s.restGain or 0,kind=kind,detail=detail,fallen=s.falls,
        started=s.started, moves=s.moves})
end
local function newRun()
    local seed=math.random(1,1000000)
    local number=s and s.run+1 or 1
    if s and seed==s.seed then seed=seed+1 end
    s=R.new(seed,time(),number)
    travel=nil
    if root and root.Parent then root.CFrame=pose(0,2) end
    log("new")
    publish("new")
end
local function character(c)
    local r=c:WaitForChild("HumanoidRootPart",10)
    local h=c:WaitForChild("Humanoid",10)
    if not r or not h or not p or p.Character~=c then return end
    root=r
    r.Anchored=true
    h.AutoRotate=false
    h.WalkSpeed=0
    h.JumpPower=0
    h.JumpHeight=0
    h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
    travel=nil
    root.CFrame=pose(s.row,s.lane)
    publish("sync")
end
local function enter(who)
    if p==who then return end
    if p then who:Kick("This is a one-player wall test. Join a fresh server.") return end
    p=who
    who.RespawnLocation=spawn
    joined=time()
    lastPacket=0
    newRun()
    who.CharacterAdded:Connect(character)
    if who.Character then task.spawn(character,who.Character) end
end
re.Parent=Store
Players.PlayerAdded:Connect(enter)
for _,who in ipairs(Players:GetPlayers()) do enter(who) end
Players.PlayerRemoving:Connect(function(who)
    if who~=p then return end
    if s then log(s.done and "leave_after_finish" or "abandon") end
    p,s,root,travel=nil,nil,nil,nil
end)
re.OnServerEvent:Connect(function(who,key,run,rev)
    if who~=p or not s then return end
    local t=time()
    if t-lastPacket<.08 then return end
    lastPacket=t
    if key=="hello" then publish("sync") return end
    if run~=s.run or rev~=s.rev then publish("stale") return end
    if not root or not root.Parent then publish("sync") return end
    if key=="restart" and s.done then newRun() return end
    if key~="rest" and key~=1 and key~=2 and key~=3 then publish("sync") return end
    local prior=s.started
    local from=root.CFrame
    local kind,cost=R.advance(s,t,key)
    if not kind then publish("busy") return end
    if not prior and s.started then
        log(s.run==2 and "second_run" or "first_move","join_seconds="..string.format("%.2f",t-joined))
    end
    if kind=="move" or kind=="fall" then
        travel={from=from,to=pose(s.row,s.lane),start=t,
            finish=s.ready,fall=kind=="fall"}
    end
    log(kind,cost and "cost="..cost or nil)
    publish(kind,cost)
end)
Run.Heartbeat:Connect(function()
    if not s or not root or not root.Parent then return end
    local t=time()
    if travel then
        local u=math.clamp((t-travel.start)/(travel.finish-travel.start),0,1)
        if travel.fall then
            local f=math.min(1,u*u*2)
            root.CFrame=travel.from:Lerp(travel.to,f)*CFrame.new(0,0,math.sin(math.pi*u)*3)
                *CFrame.Angles(0,0,math.sin(u*math.pi*2)*.9)
        else
            local f=u*u*(3-2*u)
            root.CFrame=travel.from:Lerp(travel.to,f)*CFrame.new(0,0,math.sin(math.pi*u)*.65)
        end
        if u>=1 then root.CFrame=travel.to travel=nil end
    end
    local result=R.tick(s,t)
    if result then
        log(result,"moves="..s.moves.." falls="..s.falls.." rests="..s.rests)
        publish(result)
    end
end)
