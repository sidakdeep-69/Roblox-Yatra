local function pack(name,prefix,n)
    local meshes={}
    for i=1,n do
        meshes[i]={Name=string.format("%s%02d",prefix,i),IsA=function() return true end}
    end
    return {Name=name,IsA=function()return true end,GetDescendants=function()return meshes end}
end
local bazaar=pack("YatraBazaar","Shop",12)
local valley=pack("YatraValley","Cota",39)
local rim=pack("MandakiniRim","Rim",44)
local old=pack("MandakiniRanges","Garhwal",25)
local incomplete=pack("MandakiniRim","Rim",43)
local duplicate=pack("MandakiniRim","Rim",44)
duplicate:GetDescendants()[2].Name="Rim01"
local other=pack("Other","Rim",44)
workspace={GetChildren=function()return {bazaar,valley,rim,old,incomplete,duplicate,other} end}
local storage={FindFirstChild=function(_,name)return name=="MandakiniRanges" end}
local spare={}
game={GetService=function(_,name)return name=="ReplicatedStorage" and storage or spare end}
function warn() end
dofile("src/server/RangeImport.server.luau")
assert(bazaar.Parent==storage and valley.Parent==storage and rim.Parent==storage and old.Parent==spare)
assert(not incomplete.Parent and not duplicate.Parent and not other.Parent)
print("Workspace import, storage priority and malformed pack checks passed")
