local events={}
local function node()
    local n={Value=0}
    function n:FindFirstChild(k) return self[k] end
    function n:SetAttribute(k,v) self[k]=v end
    function n:GetAttribute(k) return self[k] end
    return setmetatable(n,{__newindex=function(self,k,v)
        if k=="Parent" then v[self.Name]=self end
        rawset(self,k,v)
    end})
end
workspace=node()
Instance={new=node}
task={defer=function(fn,...)fn(...)end}
local services={RunService={IsStudio=function()return false end},
    AnalyticsService={LogOnboardingFunnelStepEvent=function(_,_,step,name)
        assert(type(name)=="string")
        table.insert(events,step)
    end}}
game={GetService=function(_,key)return services[key]end}
local update=dofile("src/server/TrailStats.luau")
local p,s=node(),{album=0,trips=0,summits=0,k=1}
p.Level=1
update(p,s,50)
s.registered=true
update(p,s,50)
s.visited=true
update(p,s,50)
for i=2,7 do
    s.k=i
    update(p,s,50)
    update(p,s,50)
end
s.finished,s.trips=true,1
update(p,s,50)
s.preview,s.summits=true,12
update(p,s,50)
assert(p.leaderstats.Summits.Value==0)
s.preview,s.summits,s.teamDay=false,1,50
p.Level=6
update(p,s,50)
assert(p.TeamBonus and p.leaderstats.Level.Value==6 and p.leaderstats.Summits.Value==1)
update(p,s,51)
assert(not p.TeamBonus)
update(node(),s,51)
assert(#events==11)
for i,n in ipairs(events) do assert(n==i) end
print("First trek funnel, preview exclusion, leaderboard and team reset passed")
