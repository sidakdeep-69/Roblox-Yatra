local Players=game:GetService("Players")
local Store=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local analytics=game:GetService("AnalyticsService")
local scripts=game:GetService("ServerScriptService")
if scripts:FindFirstChild("Trail") or scripts:FindFirstChild("SoloWallLab") or Store:FindFirstChild("YatraBag") then
    warn("Wall lab requires an empty test experience")
    return
end
local R=require(Store:WaitForChild("WallRules"))
local remote=Instance.new("RemoteEvent")
remote.Name="WallInput"
local states={}
local function now() return workspace:GetServerTimeNow() end

local function log(s,event,value)
    local size=s.startSize or #s.team
    if Run:IsStudio() then
        print("[Wall]",s.p.Name,event,value or 1,"Team"..size)
        return
    end
    local ok,err=pcall(function()
        analytics:LogCustomEvent(s.p,"Wall_"..event,value or 1,{
            [Enum.AnalyticsCustomFieldKeys.CustomField01.Name]="Team"..size})
    end)
    if not ok then warn(err) end
end

local function note(s,msg)
    remote:FireClient(s.p,msg)
end

local function publish(s)
    local p=s.p
    p:SetAttribute("LabSeed",s.seed)
    p:SetAttribute("LabStarted",s.started~=nil)
    p:SetAttribute("LabDone",s.done==true)
    p:SetAttribute("LabFinishing",s.finishing==true)
    p:SetAttribute("LabRow",s.row)
    p:SetAttribute("LabLane",s.lane)
    p:SetAttribute("LabGrip",math.floor(s.grip))
    p:SetAttribute("LabReady",math.max(s.ready,s.untilFall))
    p:SetAttribute("LabFall",s.fall or 0)
    p:SetAttribute("LabBrace",s.brace)
    p:SetAttribute("LabRider",s.carrier~=nil)
    p:SetAttribute("LabPack",s.passenger~=nil)
    p:SetAttribute("LabAsk",s.ask or 0)
    p:SetAttribute("LabRev",s.rev)
end

local function roster(team)
    for i,s in ipairs(team) do
        local nextMate=team[i+1]
        s.p:SetAttribute("LabNext",nextMate and nextMate.p.UserId or nil)
        s.p:SetAttribute("LabTeam",team[1].p.UserId)
        s.p:SetAttribute("LabSize",#team)
        s.p:SetAttribute("LabOpen",s.open==true and #team<4)
    end
end

local function animate(s,t,seconds)
    if s.root then
        s.from,s.moved,s.duration=s.root.CFrame,t,seconds
    end
end

local function unlink(s)
    local other=s.carrier or s.passenger
    if other then
        R.release(s.carrier or s)
        publish(other)
    end
    s.open,s.ask=nil,nil
    s.p:SetAttribute("LabCatch",0)
    local team=s.team
    table.remove(team,table.find(team,s))
    roster(team)
    s.team={s}
    s.rev=s.rev+1
    roster(s.team)
    publish(s)
end

local function begin(p)
    local old=states[p]
    if old then unlink(old) end
    local seed=math.random(1,99999)
    if old and seed==old.seed then seed=seed+1 end
    local s=R.new(seed)
    s.p=p
    s.team={s}
    s.joined=old and old.joined or now()
    s.runs=old and old.runs or 0
    states[p]=s
    roster(s.team)
    publish(s)
    return s
end

local function enter(p)
    if states[p] then return end
    log(begin(p),"Join")
end

local function start(s,t)
    if s.started then return end
    s.started=t
    s.startSize=#s.team
    s.runs=s.runs+1
    if s.runs==1 then log(s,"FirstClimbSeconds",t-s.joined)
    elseif s.runs==2 then log(s,"SecondRun") end
    log(s,"Start")
    for _,mate in ipairs(s.team) do mate.open=nil end
    roster(s.team)
end

local function finish(s)
    log(s,"Finished",s.ready-s.started)
    publish(s)
end

local function leave(p)
    local s=states[p]
    if not s then return end
    states[p]=nil
    local t=now()
    if s.finishing and R.tick(s,t,0)=="finish" then
        finish(s)
    elseif s.started and not s.done then
        log(s,"Abandoned",t-s.started)
    elseif not s.started and s.runs==0 then
        log(s,"LeftBeforeClimb")
    end
    unlink(s)
end

local function ropeUp(s)
    if s.started or #s.team>1 or s.open then return end
    s.open=true
    for _,b in pairs(states) do
        if b~=s and b.open and #b.team<4 then
            s.team=b.team
            table.insert(s.team,s)
            s.seed=b.seed
            break
        end
    end
    s.rev=s.rev+1
    roster(s.team)
    publish(s)
    note(s,#s.team>1 and "Roped up" or "Rope open • Wait for friends here")
end

local function slip(s,t)
    log(s,"Fall")
    note(s,s.reason.." • Slipping!")
    publish(s)
    for _,mate in ipairs(s.team) do
        if mate~=s then
            local canCatch=R.catchDeadline(mate,s.team,t)
            if canCatch then
                mate.p:SetAttribute("LabCatch",canCatch)
                note(mate,s.p.DisplayName.." slipped • Brace!")
            elseif mate.carrier==s then
                note(mate,"Your carrier slipped!")
            end
        end
    end
end

remote.OnServerEvent:Connect(function(p,key,id,expected,seed,rev)
    local t=now()
    local s=states[p]
    if not s or t<(s.nextInput or 0) then return end
    s.nextInput=t+.09
    if s.row~=expected or s.seed~=seed or s.rev~=rev then return end
    if key=="again" and s.done then begin(p) return end
    if key=="detach" and (#s.team>1 or s.open) then unlink(s) return end
    if not s.root or not s.root.Parent or not R.available(s,t) then return end
    if key=="team" then ropeUp(s) return end
    if key=="help" then
        if #s.team>1 and R.request(s,t) then
            publish(s)
            note(s,"Lift requested for this pitch")
        end
        return
    end
    if key=="carry" then
        if s.grip<60 then note(s,"Rest to 60 grip first") return end
        for _,b in ipairs(s.team) do
            if b.p.UserId==id and b.root and b.root.Parent and R.carry(s,b,t) then
                publish(s)
                publish(b)
                log(s,"Carry")
                note(s,"Carrying "..b.p.DisplayName.." • +9 grip per move")
                return
            end
        end
        return
    end
    local deadline
    if key=="brace" then
        deadline=R.catchDeadline(s,s.team,t)
    elseif key==1 or key==2 or key==3 then
        for _,b in ipairs(s.team) do
            if b~=s and not b.carrier and not b.done and s.row-b.row>=R.reach then
                note(s,"Rope taut • Wait or detach")
                return
            end
        end
    else
        return
    end
    local rider=s.passenger
    local result=R.act(s,t,key,deadline)
    if result=="slip" then
        slip(s,t)
    elseif result=="move" then
        start(s,t)
        animate(s,t,s.ready-t)
        publish(s)
        if rider then
            animate(rider,t,s.ready-t)
            publish(rider)
        end
    elseif result=="brace" then
        publish(s)
    end
end)
remote.Parent=Store
Players.PlayerAdded:Connect(enter)
for _,p in ipairs(Players:GetPlayers()) do enter(p) end
Players.PlayerRemoving:Connect(leave)
game:BindToClose(function()
    for p in pairs(states) do leave(p) end
end)

local function step(s,t,dt)
    local grip=math.floor(s.grip)
    local action=R.tick(s,t,dt)
    if action=="finish" then finish(s)
    elseif action=="slip" then slip(s,t)
    elseif grip~=math.floor(s.grip) then s.p:SetAttribute("LabGrip",math.floor(s.grip)) end
    local rider=s.passenger
    local result,catch,drag=R.resolve(s,s.team,t)
    if not result then return end
    if catch then
        publish(catch)
        log(catch,"Catch")
        note(catch,"Caught "..s.p.DisplayName.."!")
    end
    if drag then
        animate(drag,t,.6)
        publish(drag)
        note(drag,"Pulled off your hold")
    end
    if rider then
        animate(rider,t,.75)
        publish(rider)
    end
    animate(s,t,.75)
    publish(s)
    note(s,catch and "Caught by "..catch.p.DisplayName or "Back on the ledge")
end

local function pose(s,t)
    local root=s.p.Character and s.p.Character:FindFirstChild("HumanoidRootPart")
    if not root then s.root=nil return end
    if s.root~=root then
        root.Anchored=true
        s.root=root
        s.from=nil
    end
    local a=s.carrier or s
    local order=table.find(s.team,a)
    local x=(a.lane-2)*5+(order-(#s.team+1)/2)*1.6
    local y=14+a.row*5
    local z=3
    if s.carrier then y,z=y+1.3,4.6 end
    if a.fall then
        local u=math.clamp(1-(a.fall-t)/R.swing,0,1)
        y=y-8*math.min(1,u*u*3)
        x=x+3*math.sin(u*5)
        z=z+2
    end
    local target=CFrame.new(x,y,z)*CFrame.Angles(0,0,a.fall and .85*math.sin((a.fall-t)*6) or 0)
    if s.from and t-s.moved<s.duration and not a.fall then
        local f=(t-s.moved)/s.duration
        target=s.from:Lerp(target,f*f*(3-2*f))+Vector3.new(0,0,.6*math.sin(f*math.pi))
    end
    root.CFrame=target
end

local elapsed=0
Run.Heartbeat:Connect(function(dt)
    elapsed=elapsed+dt
    if elapsed<.05 then return end
    local t=now()
    for _,s in pairs(states) do step(s,t,math.min(elapsed,.25)) end
    for _,s in pairs(states) do pose(s,t) end
    elapsed=0
end)
