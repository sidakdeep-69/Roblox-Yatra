-- Execute client placement and streaming with synthetic flat terrain.
-- This exercises lifecycle and budgets, not Roblox rendering or transforms.
local f=assert(io.open("src/client/Landscape.client.luau"))
local source=f:read("*a")
f:close()
local mock=[==[
local obj={}
local mt={__index=obj}
local function v(x,y,z)
    if type(x)=="table" then return x end
    x,y,z=x or 0,y or 0,z or 0
    return setmetatable({X=x,Y=y,Z=z,Magnitude=math.sqrt(x*x+y*y+z*z)},mt)
end
function mt.__add(a,b)return v(a.X+b.X,a.Y+b.Y,a.Z+b.Z)end
function mt.__sub(a,b)return v(a.X-b.X,a.Y-b.Y,a.Z-b.Z)end
function mt.__mul(a,b)
    if type(b)=="number" then return v(a.X*b,a.Y*b,a.Z*b) end
    return a+b
end
function obj:Lerp(b,t)return self+(b-self)*t end
function obj:Cross()return {Unit=v(1,0,0)} end
local rings={}
function obj:GetTagged(tag)
    assert(tag=="YatraBell")
    return rings
end
local weather,night,gust="Clear",false,0
function obj:GetAttribute(key)
    if key=="GustDirection" then return gust end
    if key=="Night" then return night end
    if key=="Weather" then return weather end
    local i=tonumber(key:sub(2))
    if key:sub(1,1)=="P" then return v(0,80,-36*i) end
    if key:sub(1,1)=="R" then return v(90,50,18) end
    if key:sub(1,1)=="A" then return v(-900,1000,-5184-50*i) end
end
obj.LocalPlayer=obj
obj.WaitForChild=function()return obj end
obj.GetService=obj.WaitForChild
game=obj
Vector3={new=v}
Vector2,NumberSequence,NumberSequenceKeypoint,NumberRange,ColorSequence=Vector3,Vector3,Vector3,Vector3,Vector3
CFrame={new=v,Angles=v,lookAt=v,fromMatrix=v}
Color3={fromRGB=v}
Enum=setmetatable({},{__index=function(_,k)return setmetatable({},{__index=function(_,s)return s end})end})
RaycastParams={new=function()return {}end}
Random={new=function(seed)
    local function nextValue(_,a,b)
        seed=seed*16807%2147483647
        a,b=a or 0,b or 1
        return a+(b-a)*seed/2147483647
    end
    return {NextNumber=nextValue,NextInteger=function(self,a,b)return math.floor(nextValue(self,a,b+1))end}
end}
local folders,parts={},{}
Instance={new=function(class)
    local p={Destroy=function(self)self.dead=true self.Parent=nil end}
    if class=="Folder" then table.insert(folders,p) elseif class~="ParticleEmitter" then table.insert(parts,p) end
    return p
end}
local casts,mode=0,"Missing"
workspace={Terrain={},Raycast=function(_,start,dir,params)
    casts=casts+1
    assert(params.FilterDescendantsInstances[1]==workspace.Terrain)
    if mode=="Missing" then return nil end
    return {Material=mode,Position=start+v(0,-165,0),Normal=v(0,1,0)}
end}
]==]
local checks=[==[
local function cycle(pos,detail,start)
    for j=1,30 do
        casts=0
        refresh(pos,detail,start+j*.16)
        assert(casts<=4,"cast budget")
    end
    local n,live=0,0
    for _,slot in pairs(active) do
        n=n+1
        if slot.group then live=live+1 end
    end
    assert(n<=({21,45,77})[detail])
    local count=0
    for _,folder in ipairs(folders) do if folder.Parent==world then count=count+1 end end
    assert(count==live,"leaked folder")
    return live
end
local pos=v(0,80,-55*36)
assert(cycle(pos,3,0)==0)
mode="Grass"
assert(cycle(pos,3,5)>40)
local sedge,fern=false,false
for _,leaf in ipairs(parts) do
    if leaf.Name=="Sedge" then sedge=true end
    if leaf.Name=="Fern frond" then fern=true end
end
assert(sedge and fern,"understory missing")
meadow(pos,1,5)
assert(not colony)
meadow(pos,3,5)
assert(colony and not colony.night and #colony==3)
flutter(6)
local daytime=colony.group
night=true
meadow(pos,2,7)
assert(daytime.dead and colony.night and #colony==6)
flutter(8)
local nocturnal=colony.group
weather="Rain"
meadow(pos,2,9)
assert(nocturnal.dead and not colony)
night,weather=false,"Clear"
assert(cycle(pos,1,10)<=21)
assert(cycle(nil,1,15)==0)
mode="Water"
assert(cycle(pos,2,20)==0)
mode="Snow"
assert(cycle(v(-900,1000,-7684),2,25)>30)
local function hasDetail(name)
    for _,p in ipairs(parts) do
        if p.Name==name and p.Parent.Parent==world then return true end
    end
    return false
end
assert(hasDetail("Wind crust"))
mode="Glacier"
assert(cycle(v(-900,1000,-6584),2,30)>30)
assert(hasDetail("Glacial fin") and not hasDetail("Wind crust"))
mode="Snow"
local ridge=v(500,2800,-9884)
for step,value in ipairs({1,-1,0}) do
    gust=value
    cycle(ridge,2,30+step*5)
    local emitters=0
    for _,slot in pairs(active) do
        if slot.dust then
            emitters=emitters+1
            assert(slot.dust.Enabled==(value~=0))
            assert(slot.dust.EmissionDirection==(value>0 and "Right" or "Left"))
        end
    end
    assert(emitters>=5 and emitters<=9)
end
assert(cycle(nil,2,51)==0)
for _,i in ipairs({0,12,17,25,30,144}) do assert(patch(i,2,false)==false) end
for _,i in ipairs({68,80,98}) do assert(patch(i,1,true)==false) end
for _,stop in ipairs({0,24,48,72,96,120,144}) do
    local ring={Name="Ghanta",Position=pos,loaded=true,GetAttribute=function()return stop end,
        IsDescendantOf=function(self)return self.loaded end}
    rings={ring,{Name="Ridge bell"}}
    bells(pos)
    local group=garlands[ring]
    assert(group and group.Parent==world and not garlands[rings[2]])
    bells(pos)
    assert(group==garlands[ring])
    ring.loaded=false
    bells(pos)
    assert(not next(garlands) and group.dead)
end
fly(pos,2,0)
assert(#birds==2 and birds[2].group.Parent==world)
fly(pos,1,1)
assert(birds[1].group.Parent and not birds[2].group.Parent)
night=true
fly(pos,2,2)
assert(not birds[1].group.Parent)
night=false
weather="Thunderstorm"
fly(pos,2,3)
assert(not birds[1].group.Parent)
for _,p in ipairs(parts) do
    assert(p.Anchored and p.CanTouch==false and p.CanCollide==false and p.CanQuery==false and p.CastShadow==false)
end
print("Landscape retry, budgets, teleports, route exclusions, weather, meadow, garlands, glacier and cleanup passed")
]==]
assert(load(source))
local before=assert(source:match("^(.-)local nextPatch=0"))
assert(load(mock..before..checks,"landscape"))()
