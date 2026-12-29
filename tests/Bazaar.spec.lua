-- Scale-independent kiosk assembly and missing-piece fallback.
local function vector(x,y,z) return {X=x,Y=y,Z=z} end
local copies={}
local frame={__mul=function(_,v) return v end}
Vector3={new=vector}
CFrame={new=vector}
Color3={fromRGB=vector}
Enum={Material={}}
local missing
local pack={FindFirstChild=function(_,name)
    assert(name:match("^Shop%d%d$"))
    if name==missing then return end
    return {IsA=function(_,class)return class=="MeshPart" end,
        Clone=function() local p={} copies[#copies+1]=p return p end}
end}
local storage={FindFirstChild=function(_,name) assert(name=="YatraBazaar") return pack end}
game={GetService=function()return storage end}
local M=dofile("src/server/Market.luau")
local parent={}
local f=setmetatable({},frame)
missing="Shop06"
assert(not M.install(f,"Gola",parent) and #copies==0)
missing=nil
assert(M.install(f,"Chai",parent) and #copies==1)
assert(M.install(f,"Gola",parent) and #copies==11)
for _,p in ipairs(copies) do
    assert(p.Anchored and not p.CanCollide and not p.CanTouch and not p.CanQuery)
    assert(p.Parent==parent and p.CFrame.Y-p.Size.Y/2>=-.001)
    assert(math.abs(p.CFrame.X)+p.Size.X/2<4 and math.abs(p.CFrame.Z)+p.Size.Z/2<3)
end
print("Verified both imported stalls and partial-pack fallback")
