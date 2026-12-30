-- Rankings reflect saved career totals among players in this server.
-- No OrderedDataStore writes on the gameplay path.
local live=not game:GetService("RunService"):IsStudio()
local analytics=game:GetService("AnalyticsService")
local records=setmetatable({},{__mode="k"})
local labels={"Trail loaded","Registered","Waterfall note","First stamp","Bheembali","Rambara","Linchauli","Base Camp","Kedarnath","Darshan","Kedar Dome"}
local function step(s)
    if s.summits>0 then return 11 end
    if s.finished or s.trips>0 then return 10 end
    if not s.registered then return 1 end
    if s.k>=2 then return 2+s.k end
    return s.visited and 3 or 2
end
local function counter(parent,name)
    local n=Instance.new("IntValue")
    n.Name=name
    n.Parent=parent
    return n
end
local function log(p,index)
    local ok,reason=pcall(function()
        analytics:LogOnboardingFunnelStepEvent(p,index,labels[index])
    end)
    if not ok then warn("[Yatra] Analytics unavailable",reason) end
end
return function(p,s,today)
    if s.preview then return end
    local r=records[p]
    if not r then
        local board=p:FindFirstChild("leaderstats") or Instance.new("Folder")
        board.Name="leaderstats"
        r={summits=counter(board,"Summits"),level=counter(board,"Level"),trips=counter(board,"Treks"),
            logged=0,new=s.album==0 and s.trips==0 and s.summits==0}
        records[p]=r
        board.Parent=p
    end
    local level=p:GetAttribute("Level") or 1
    if r.level.Value~=level then r.level.Value=level end
    if r.summits.Value~=s.summits then r.summits.Value=s.summits end
    if r.trips.Value~=s.trips then r.trips.Value=s.trips end
    local claimed=s.teamDay==today
    if p:GetAttribute("TeamBonus")==nil or p:GetAttribute("TeamBonus")~=claimed then
        p:SetAttribute("TeamBonus",claimed)
    end
    if live and r.new and not workspace:GetAttribute("YatraAnalyticsOff") then
        local nextStep=step(s)
        if nextStep>r.logged then
            r.logged=nextStep
            task.defer(log,p,nextStep)
        end
    end
end
