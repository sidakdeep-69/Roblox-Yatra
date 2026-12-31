local Players=game:GetService("Players")
local Store=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local analytics=game:GetService("AnalyticsService")
if game:GetService("ServerScriptService"):FindFirstChild("Trail") or Store:FindFirstChild("YatraBag") then
    warn("Wall lab requires an empty test experience")
    return
end
local R=require(Store:WaitForChild("WallRules"))
local remote=Instance.new("RemoteEvent")
remote.Name="WallInput"
local states,joined,runs,limits={},{},{},{}
local function now() return workspace:GetServerTimeNow() end
local function log(s,event,value)
    if Run:IsStudio() then print("[Wall]",s.p.Name,event,value or 1) return end
    local size=#s.team
    local ok,err=pcall(function()
        analytics:LogCustomEvent(s.p,"Wall_"..event,value or 1,{
            [Enum.AnalyticsCustomFieldKeys.CustomField01]="Team"..size})
    end)
    if not ok then warn(err) end
end
local function note(s,msg) remote:FireClient(s.p,msg) end
local function unlink(s)
    s.open,s.ask=nil,nil
    s.p:SetAttribute("LabAsk",0)
    s.p:SetAttribute("LabOpen",false)
    if s.carrier then R.release(s.carrier) end
    R.release(s)
    local i=table.find(s.team,s)
    if i then table.remove(s.team,i) end
    s.team={s}
end
local function begin(p)
    local old=states[p]
    if old then unlink(old) end
    local s=R.new(math.random(1,99999))
    if old and s.seed==old.seed then s.seed=s.seed+1 end
    s.p=p
    s.team={s}
    states[p]=s
    p:SetAttribute("LabSeed",s.seed)
    p:SetAttribute("LabDone",false)
    p:SetAttribute("LabStarted",false)
    p:SetAttribute("LabAsk",0)
end
local function enter(p)
    if states[p] then return end
    joined[p],runs[p]=now(),0
    begin(p)
    log(states[p],"Join")
    p.CharacterAdded:Connect(function() if states[p] then states[p].root=nil end end)
end
Players.PlayerAdded:Connect(enter)
for _,p in ipairs(Players:GetPlayers()) do enter(p) end
Players.PlayerRemoving:Connect(function(p)
    local s=states[p]
    if s then
        if s.started and not s.done then log(s,"Abandoned",now()-s.started)
        elseif not s.started and runs[p]==0 then log(s,"LeftBeforeClimb") end
        unlink(s)
    end
    states[p],joined[p],runs[p],limits[p]=nil,nil,nil,nil
end)
local function start(s,t)
    if s.started then return end
    s.started=t
    s.p:SetAttribute("LabStarted",true)
    runs[s.p]=runs[s.p]+1
    if runs[s.p]==1 then log(s,"FirstClimbSeconds",t-joined[s.p])
    elseif runs[s.p]==2 then log(s,"SecondRun") end
    log(s,"Start")
end
local function finish(s,t)
    s.done=true
    s.p:SetAttribute("LabDone",true)
    log(s,"Finished",t-s.started)
end
local function slip(s)
    log(s,"Fall")
    for _,b in ipairs(s.team) do
        note(b,b==s and "Slipping!" or s.p.DisplayName.." slipped • Brace!")
    end
end
remote.OnServerEvent:Connect(function(p,key,id,expected,seed)
    local t=now()
    local s=states[p]
    if not s or t<(limits[p] or 0) then return end
    limits[p]=t+.09
    if key=="again" and s.done then begin(p) return end
    if s.row~=expected or s.seed~=seed then return end
    if key=="detach" then unlink(s) return end
    if s.done or not s.root or not s.root.Parent then return end
    if key=="team" and not s.started and #s.team==1 then
        local candidate
        for _,b in pairs(states) do
            if b~=s and b.open and not b.started and #b.team<4 then
                local idle=true
                for _,v in ipairs(b.team) do if v.started then idle=false end end
                if idle then candidate=b break end
            end
        end
        s.open=true
        p:SetAttribute("LabOpen",true)
        if candidate then
            s.team=candidate.team
            table.insert(s.team,s)
            s.seed=candidate.seed
            p:SetAttribute("LabSeed",s.seed)
            note(s,"Roped up")
        else note(s,"Rope open • Friends can join here") end
        return
    end
    if not R.available(s,t) then return end
    if key=="help" and s.row>0 and #s.team>1 and s.row%6==0 and not s.passenger then
        s.ask=t+12
        p:SetAttribute("LabAsk",s.ask)
        note(s,"Carry requested for this pitch")
        return
    end
    if key=="carry" then
        if s.grip<60 then note(s,"Rest to 60 grip first") return end
        for _,b in ipairs(s.team) do
            if b.p.UserId==id and R.carry(s,b,t) then
                b.p:SetAttribute("LabAsk",0)
                log(s,"Carry")
                return
            end
        end
        return
    end
    if key~="brace" then
        for _,b in ipairs(s.team) do
            if b~=s and not b.carrier and not b.done and s.row-b.row>=4 then
                note(s,"Rope taut • wait or detach")
                return
            end
        end
    end
    local result=R.act(s,t,key)
    if result=="slip" then slip(s)
    elseif result=="move" then
        s.from,s.moved=s.root.CFrame,t
        start(s,t)
        s.ask=nil
        p:SetAttribute("LabAsk",0)
        local b=s.passenger
        if b then
            if b.root then b.from,b.moved=b.root.CFrame,t end
            start(b,t)
            b.row,b.lane=s.row,s.lane
            if s.row%6==0 then R.release(s) end
            if s.done then finish(b,t) end
        end
        if s.done then finish(s,t) end
    end
end)
remote.Parent=Store
local elapsed=0
Run.Heartbeat:Connect(function(dt)
    elapsed=elapsed+dt
    if elapsed<.08 then return end
    local t=now()
    for p,s in pairs(states) do
        local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        if root then
            if s.root~=root then
                root.Anchored=true
                s.root=root
            end
            if R.tick(s,t,math.min(elapsed,.25))=="slip" then slip(s) end
            local result,b,drag=R.resolve(s,s.team,t)
            if result then
                if b then log(b,"Catch") note(b,"Caught them!") end
                if drag then note(drag,"Pulled off your hold") end
                note(s,b and "Caught by "..b.p.DisplayName or "Back on the ledge")
            end
            local order=table.find(s.team,s)
            local nextMate=s.team[order+1]
            local x=(s.lane-2)*5+(order-(#s.team+1)/2)*1.6
            local y=14+s.row*5
            local z=3
            if s.carrier then
                local k=table.find(s.team,s.carrier)
                x=(s.carrier.lane-2)*5+(k-(#s.team+1)/2)*1.6
                y,z=y+1.3,4.6
            end
            local a=s.carrier or s
            if a.fall then
                local u=1-(a.fall-t)/1.65
                y=y-8*math.min(1,u*u*3)
                x=x+3*math.sin(u*5)
                z=z+2
            end
            local target=CFrame.new(x,y,z)*CFrame.Angles(0,0,a.fall and .85*math.sin((a.fall-t)*6) or 0)
            if s.from and t-s.moved<.52 and not a.fall then
                local f=(t-s.moved)/.52
                target=s.from:Lerp(target,f*f*(3-2*f))+Vector3.new(0,0,.6*math.sin(f*math.pi))
            end
            root.CFrame=target
            p:SetAttribute("LabNext",nextMate and nextMate.p.UserId or nil)
            p:SetAttribute("LabTeam",s.team[1].p.UserId)
            p:SetAttribute("LabSize",#s.team)
            p:SetAttribute("LabRow",s.row)
            p:SetAttribute("LabLane",s.lane)
            p:SetAttribute("LabGrip",math.floor(s.grip))
            p:SetAttribute("LabReady",math.max(s.ready,s.untilFall))
            p:SetAttribute("LabFall",s.fall or 0)
            p:SetAttribute("LabBrace",s.brace)
            p:SetAttribute("LabRider",s.carrier~=nil)
            p:SetAttribute("LabPack",s.passenger~=nil)
        end
    end
    elapsed=0
end)
