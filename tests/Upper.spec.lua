-- Check the actual authored footprints. The alpine frame is deliberately
-- identity here so that clearances are measured in camp coordinates.
local V={}
local mt={__index=V}
function V.new(x,y,z) return setmetatable({X=x,Y=y,Z=z,Magnitude=1},mt) end
function mt.__add(a,b) return V.new(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
function mt.__sub(a,b) return V.new(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
function mt.__div(a,k) return V.new(a.X/k,a.Y/k,a.Z/k) end
function mt.__mul(a,b) if type(a)=="number" then return V.new(a*b.X,a*b.Y,a*b.Z) end return a end
function V:Lerp(b,t) return V.new(self.X+(b.X-self.X)*t,self.Y+(b.Y-self.Y)*t,self.Z+(b.Z-self.Z)*t) end
V.UpVector=V.new(0,1,0)
V.Unit=V.UpVector
V.SetAttribute=function()end
V.AddTag=function()end
V.GetService=function()return V end
V.WaitForChild=function(_,k)return k end
V.Parent=V
local dummy=setmetatable({},{__index=function(_,k)return k end})
local parts={}
local function capture(class)
    local a=V.new(0,0,0)
    if class=="Part" then parts[#parts+1]=a end
    return a
end
local modules={Figures={nandi=function()end}}
local env=setmetatable({
    Instance={new=capture},Vector3=V,Vector2=V,Color3={fromRGB=V.new},game=V,script=V,
    CFrame={new=function(v) return type(v)=="table" and v or V.new(0,0,0) end,
        Angles=V.new,lookAt=V.new},
    UDim2={fromScale=V.new},Random={new=function()return {NextNumber=function(_,a,b)return (a+b)/2 end,
        NextInteger=function(_,a)return a end}end},
    NumberSequence=V,NumberRange=V,Enum=setmetatable({},{__index=function()return dummy end}),
    math=setmetatable({noise=function()return 0 end,clamp=function(v,a,b)return math.min(b,math.max(a,v))end},{__index=math})
},{__index=_G})
env.require=function(k)
    if modules[k]==nil then modules[k]=assert(loadfile("src/server/"..k..".luau","t",env))() end
    return modules[k]
end
local points={}
local _,surface=env.require("Relief")(V,V,144,points,false)
local base=points[144]
local court=env.require("Summit")
court.build(V,base,surface)
local lodges,terraces={},0
for _,a in ipairs(parts) do
    if a.Name=="Pilgrim lodge" then
        local q=a.CFrame-base
        assert(a.CanCollide and math.abs(q.X)>19 and math.abs(q.Z+37)>26)
        for _,other in ipairs(lodges) do
            local gap=a.CFrame-other.CFrame
            assert(math.abs(gap.X)>14 or math.abs(gap.Z)>(a.Size.Z+other.Size.Z)/2+2)
        end
        lodges[#lodges+1]=a
    elseif a.Name=="Lodge terrace" then
        local q=a.CFrame-base
        terraces=terraces+1
        assert(math.abs(q.X)-a.Size.X/2>=6 and q.Y+a.Size.Y/2<0)
    end
end
assert(#lodges==7 and terraces==5)
parts={}
court.build(V,base,function()return base.Y-4,nil,base.Y-1 end)
for _,a in ipairs(parts) do assert(a.Name~="Lodge terrace","water under a building") end
parts={}
local dome=env.require("Dome")
-- Strip the global gate transform only, preserving each local position.
local origin=V.new(0,0,0)
env.CFrame.new=function(v)
    if type(v)=="table" and v.X==-115 and v.Z==41 then
        local identity=setmetatable({},{__mul=function(_,p)return p end})
        local rotated=setmetatable({},{__mul=function()return identity end})
        return setmetatable({},{__mul=function()return rotated end})
    end
    return type(v)=="table" and v or origin
end
env.require("Alpine")(V,origin,function()end)
local count=0
for _,a in ipairs(parts) do
    if a.Name=="Storm hut" then
        count=count+1
        local d=dome.camps[4+count]
        local y,n=dome.sample(d)
        local q=a.CFrame-V.new(-d,y,-n)
        assert(math.abs(q.X)+a.Size.X/2<15.5 and math.abs(q.Z)+a.Size.Z/2<16)
        assert(q.Z+a.Size.Z/2<=-5 and math.abs(q.Y-a.Size.Y/2)<.1)
    end
end
assert(count==3)
print("7 Kedarnath lodges, wet-plot guard, 3 off-route expedition huts passed")
