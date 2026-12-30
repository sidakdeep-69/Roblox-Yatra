-- Runtime only. A Studio import supplies IDs owned by the experience creator.
local service=game:GetService("MaterialService")
local storage=game:GetService("ServerStorage")
local terrain=workspace.Terrain
local pack=storage:FindFirstChild("YatraStone") or workspace:FindFirstChild("YatraStone")
if pack and pack:IsA("Model") then pack.Parent=storage end
if workspace:GetAttribute("YatraStoneOff") or workspace:GetAttribute("YatraManualTerrain") then return end
local function install(mat,key,native,tint)
    local old=service:GetBaseMaterialOverride(mat)
    if old and old~="" then
        warn("[YatraStone] Preserving existing override "..old)
        return 0
    end
    local variant=service:FindFirstChild(key.."Surface")
    if not variant or not variant:IsA("MaterialVariant") or variant.BaseMaterial~=mat then
        terrain:SetMaterialColor(mat,native)
        return 0
    end
    -- Keep smaller surface detail at walking distance, larger strata on walls.
    variant.StudsPerTile=({YatraRock=26,YatraPebble=8,YatraSnow=17})[key]
    if key=="YatraRock" then
        local side=variant:FindFirstChildOfClass("TerrainDetail")
        if side and side.Face==Enum.TerrainFace.Side then side.StudsPerTile=43 end
    end
    service:SetBaseMaterialOverride(mat,variant.Name)
    terrain:SetMaterialColor(mat,tint)
    return 1
end
local m,rgb=Enum.Material,Color3.fromRGB
-- Native slate seams stay visible beside both custom and built-in stone.
if (service:GetBaseMaterialOverride(m.Slate) or "")=="" then
    terrain:SetMaterialColor(m.Slate,rgb(100,106,116))
end
local count=install(m.Rock,"YatraRock",rgb(110,109,108),rgb(232,236,242))
    +install(m.Pebble,"YatraPebble",rgb(144,136,124),rgb(233,226,215))
    +install(m.Snow,"YatraSnow",rgb(222,231,241),rgb(246,250,255))
print("[YatraStone] "..count.."/3 overrides")
