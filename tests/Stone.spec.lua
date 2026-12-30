local overrides,colors,variants={},{},{}
local service={
    FindFirstChild=function(_,key) return variants[key] end,
    GetBaseMaterialOverride=function(_,m) return overrides[m] or "" end,
    SetBaseMaterialOverride=function(_,m,v) overrides[m]=v end,
}
local off=false
local parts={}
local pack={IsA=function()return true end,GetDescendants=function()return parts end}
for i,name in ipairs({"YatraRock","YatraCliff","YatraSnow","YatraPebble"}) do
    parts[i]={Name=name,IsA=pack.IsA,FindFirstChildOfClass=function()return {ColorMap=name,NormalMap="n",RoughnessMap="r"} end}
end
local services={MaterialService=service,RunService={IsRunning=function()return false end},ServerStorage={FindFirstChild=function()return pack end}}
local env=setmetatable({
    workspace={Terrain={SetMaterialColor=function(_,m,c)colors[m]=c end},GetAttribute=function()return off end},
    game={GetService=function(_,k)return services[k] end},warn=print,
    Color3={fromRGB=function(r)return r end},
    Enum={Material={Slate="L",Rock="R",Pebble="P",Snow="S"},TerrainFace={Side=1},MaterialPattern={Organic=1}},
    Instance={new=function(class)
        return setmetatable({FindFirstChildOfClass=function(t)return t.wall end,IsA=function(_,k)return k==class end},{__newindex=function(t,k,v)
            if k=="Parent" then
                if v==service then variants[t.Name]=t else v.wall=t end
            end
            rawset(t,k,v)
        end})
    end}
},{__index=_G})
local start=assert(loadfile("src/server/Stone.server.luau","t",env))
local prepare=assert(loadfile("tools/InstallStone.luau","t",env))
start()
assert(colors.R==110 and not next(overrides))
local snow=table.remove(parts,3)
assert(not pcall(prepare) and not next(variants))
table.insert(parts,snow)
prepare()
assert(variants.YatraRockSurface.wall.ColorMap=="YatraCliff")
off=true
start()
assert(not next(overrides))
off=false
overrides.S="Custom"
start()
assert(overrides.R=="YatraRockSurface" and overrides.P=="YatraPebbleSurface" and overrides.S=="Custom")
print("Stone fallback, preflight, side map, opt-out and conflict checks passed")

assert(variants.YatraRockSurface.wall.StudsPerTile==43 and variants.YatraRockSurface.StudsPerTile==26 and colors.L==100)
