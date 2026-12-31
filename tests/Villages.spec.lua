-- Exercise actual shop and house constructors. The mock keeps yaw for
-- street setbacks. Pitch and roll do not affect the measured wall footprints.
local mt={}
local function vec(x,y,z,yaw)
    if type(x)=="table" then return vec(x.X,x.Y,x.Z) end
    return setmetatable({X=x or 0,Y=y or 0,Z=z or 0,yaw=yaw or 0,Magnitude=40},mt)
end
function mt.__add(a,b)return vec(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
function mt.__sub(a,b)return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
function mt.__div(a,b)return vec(a.X/b,a.Y/b,a.Z/b) end
function mt.__mul(a,b)
    local c,s=math.cos(a.yaw),math.sin(a.yaw)
    return vec(a.X+c*b.X+s*b.Z,a.Y+b.Y,a.Z-s*b.X+c*b.Z,a.yaw+b.yaw)
end
local parts,folder={},{}
local function instance(kind)
    local p={SetAttribute=function()end}
    if kind=="WedgePart" then parts[#parts+1]=p end
    return p
end
local function part(name,size,cf,col,mat,solid)
    assert(size.X>0 and size.Y>0 and size.Z>0,name)
    local p={Name=name,Size=size,CFrame=cf,CanCollide=solid}
    parts[#parts+1]=p
    return p
end
local function noop()end
local env=setmetatable({
    game={GetService=function()return {AddTag=noop}end},
    script={Parent={WaitForChild=function(_,name)return name end}},
    Enum=setmetatable({},{__index=function()return {}end}),
    Vector3={new=vec},Color3={fromRGB=vec},Instance={new=instance},
    NumberSequence={new=vec},NumberRange={new=vec},
    CFrame={new=vec,Angles=function(_,a)return vec(0,0,0,a)end,lookAt=vec}
},{__index=_G})
local market=assert(loadfile("src/server/Market.luau","t",env))()
env.require=function(key)assert(key=="Market")return market end
local village=assert(loadfile("src/server/TrailVillages.luau","t",env))()
local points={}
for i=0,144 do points[i]=vec(0,0,-36*i)end
village.build({points=points,folder=folder,part=part,sign=noop})
-- Also build the independent row of huts in Trail without starting gameplay.
local stream=assert(io.open("src/server/Trail.server.luau"))
local body=assert(stream:read("*a"):match("(local function house%(.-\nend)\nlocal M="))
stream:close()
env.C,env.V,env.rgb,env.block,env.map=vec,vec,vec,part,folder
env.require=function(key)assert(key=="TrailVillages")return village end
local house=assert(load(body.."\nreturn house","huts","t",env))()
for _,i in ipairs({47,48,119,120}) do
    for _,side in ipairs({-1,1}) do house(points[i]+vec(24*side,0,0),side,vec(),i) end
end
local n,sites={},{}
for _,p in ipairs(parts) do
    local name,f,size=p.Name,p.CFrame,p.Size
    n[name]=(n[name] or 0)+1
    if name=="Gable infill" then
        assert(p.Parent==folder and p.Anchored and not p.CanCollide and not p.CanTouch and not p.CanQuery)
    elseif name=="Plaster" or name=="Stone bunkhouse" or name=="Limewashed home" or name=="Terraced foundation" then
        local w,d=size.X/2,size.Z/2
        if math.abs(math.sin(f.yaw))>.5 then w,d=d,w end
        assert(math.abs(f.X)-w>=15,name.." intrudes into the street")
        for _,q in ipairs(sites) do
            assert(math.abs(q.x-f.X)>=q.w+w or math.abs(q.z-f.Z)>=q.d+d,"overlapping houses")
        end
        sites[#sites+1]={x=f.X,z=f.Z,w=w,d=d}
    elseif name=="Porch post" and f.X>0 then
        for _,i in ipairs({48,120}) do
            assert(math.abs(f.Z-points[i].Z)>11 or f.X-size.X/2>17.5,"stall overlap")
        end
    end
end
assert(n["Stone bunkhouse"]==5 and n["Limewashed home"]==7 and n["Terraced foundation"]==8 and n.Plaster==8)
assert(n["Gable infill"]==2*#sites and n["Snow guard"]==8 and n["Brass lamp"]==8)
print("Village layout passed",#sites,"buildings",#parts,"parts (excludes signs and seats)")
