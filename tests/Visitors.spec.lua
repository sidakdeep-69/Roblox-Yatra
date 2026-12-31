game={GetService=function() return {GetPlayers=function() return {} end} end}
local vec={}
local function v(x,y,z) return setmetatable({X=x,Y=y,Z=z},{__index=vec,__mul=function(a) return a end}) end
function vec:Lerp(b,t) return v(self.X,self.Y,self.Z+(b.Z-self.Z)*t) end
local points={}
for i=0,144 do points[i]=v(0,1,-i*36) end
Vector3={new=v,zero=v(0,0,0)}
Color3={fromRGB=v}
CFrame={new=v,lookAt=v,Angles=v}
Enum={Material={},PartType={}}
Random={new=function() return {NextInteger=function(_,a,b) assert(a<=b) return a end} end}
local map={Parent=true}
local prompts={}
Instance={new=function(kind)
    local o={Destroy=function(self) self.Parent=nil end}
    if kind=="ProximityPrompt" then
        o.Triggered={Connect=function(_,fn) prompts[#prompts+1]=fn end}
    end
    return o
end}
local roles={}
local function visit(_,key,anchor,radius)
    assert(anchor.Parent.Parent==map and radius==9)
    roles[key]=(roles[key] or 0)+1
end
local waits=0
task={wait=function(t)
    assert(t==35)
    waits=waits+1
    if waits==1 then
        for i=1,4 do prompts[i]() end
        assert(roles.Shop==2 and roles.TrailTea==1 and roles.TrailGuide==1)
    elseif waits==5 then
        assert(#prompts==8)
        for i=1,4 do prompts[i]() end
        assert(roles.Shop==2 and roles.TrailTea==1 and roles.TrailGuide==1)
        map.Parent=nil
    end
end}
dofile("src/server/Visitors.luau")(map,points,dofile("src/server/Figures.luau"),visit)
assert(waits==5)
print("Four visitor slots, rotation, vendor assembly and stale prompt rejection passed")
