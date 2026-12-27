-- Fictional routes on the west side of the courtyard. Each knot is
-- westward distance, height and northward offset from the main gate.
local Lakes={}
Lakes.trails={
    {name="Chorabari Tal",goal="Chora",finish=304,water={356,46,51,40},nodes={
        {43,0,37},{67,0,37},{97,6,57},{126,15,44},{151,18,65},
        {183,22,79},{203,22,79},{231,30,46},{261,28,37},{285,34,58},{307,34,58}}},
    {name="Vasuki Tal",goal="Vasuki",finish=338,water={389,334,44,60},nodes={
        {43,0,117},{67,0,117},{91,8,146},{119,18,192},{148,32,205},
        {165,41,240},{183,47,263},{203,47,263},{225,58,221},{246,67,207},
        {267,77,241},{287,85,294},{313,88,332},{342,88,332}}}
}
for _,r in ipairs(Lakes.trails) do
    local length=0
    r.nodes[1][4]=0
    for i=2,#r.nodes do
        local a,b=r.nodes[i-1],r.nodes[i]
        length=length+math.sqrt((a[1]-b[1])^2+(a[2]-b[2])^2+(a[3]-b[3])^2)
        b[4]=length
    end
    r.length=length
end
function Lakes.sample(id,d)
    local r=Lakes.trails[id]
    for i=2,#r.nodes do
        local a,b=r.nodes[i-1],r.nodes[i]
        if d<=b[1] then
            local t=math.clamp((d-a[1])/(b[1]-a[1]),0,1)
            return a[2]+t*(b[2]-a[2]),a[3]+t*(b[3]-a[3]),(a[4]+t*(b[4]-a[4]))/r.length
        end
    end
    local b=r.nodes[#r.nodes]
    return b[2],b[3],1
end
-- Carve just the route corridor. Water has a separate surface so it
-- fills the irregular basin below the lookout without flooding steps.
function Lakes.surface(d,n,ground)
    if d<55 or n<0 then return ground end
    local best=0
    local target=ground
    for id,r in ipairs(Lakes.trails) do
        local h,z=Lakes.sample(id,d)
        local w=r.water
        local radius=math.sqrt(((d-w[1])/w[3])^2+((n-w[2])/w[4])^2)
            +.039*math.sin(n*.23)+.042*math.cos(d*.14+n*.09)
        local level=r.nodes[#r.nodes][2]-10
        if radius<1.04 and d>r.finish+6 then
            return level-5-14*(1-radius),level
        end
        local edge=math.abs(z-n)
        local half=(d>166 and d<217) and 24 or ((id==2 and d>75) and 25 or 18)
        local gap=math.max(0,edge-half,d-r.finish-8)
        local t=math.clamp(1-gap/36,0,1)
        local bed=h-5
        if d>r.finish+4 then bed=bed-math.min(8,d-r.finish-4) end
        if id==2 and d>228 and d<257 then
            bed=bed-23*math.sin((d-228)*math.pi/29)
        end
        if radius<1.52 and d>r.finish+6 then
            local shore=math.clamp((radius-1.04)/.48,0,1)
            bed=level+1+shore*13
            t=math.max(t,1-shore)
        end
        if t>best then target,best=bed,t end
    end
    return ground+(target-ground)*best*best*(3-2*best)
end
function Lakes.spawn(s)
    local d=({58,193,Lakes.trails[s.lake].finish-6})[s.lakeStage]
    local h,z=Lakes.sample(s.lake,d)
    return -d,h,-z
end
function Lakes.clear(s)
    s.lake,s.lakeStage,s.traverse,s.lakeAt=0,0,nil,nil
end
function Lakes.update(s,d,h,n,now)
    if s.lake==0 then
        if s.k~=7 or s.branch~=0 or d<48 or d>65 or math.abs(h)>11 then return end
        for id,r in ipairs(Lakes.trails) do
            if math.abs(n-r.nodes[1][3])<10 then
                s.lake,s.lakeStage=id,1
                s.traverse,s.lakeAt=0,now
                break
            end
        end
        if s.lake==0 then return end
    end
    local route=Lakes.trails[s.lake]
    local y,z,fraction=Lakes.sample(s.lake,d)
    if d<46 and math.abs(z-n)<12 and math.abs(h)<11 then Lakes.clear(s) return end
    local width=(d>=169 and d<=215 or d>=route.finish-22) and 21 or 18
    if d<40 or d>route.finish+10 or math.abs(z-n)>width or h<y-11 or h>y+19 then return y,true end
    if not s.traverse then
        s.traverse=({0,2,4})[s.lakeStage]
        s.lakeAt=now
    end
    local mark=({108,192,249,route.finish-10})[s.traverse+1]
    if mark and math.abs(d-mark)<13 and now-s.lakeAt>=1 then
        s.traverse=s.traverse+1
        s.lakeAt=now
        if s.traverse==2 then s.lakeStage=2 end
        if s.traverse==4 then s.lakeStage=3 end
    end
    return y,false,math.floor(fraction*100)
end
return Lakes
