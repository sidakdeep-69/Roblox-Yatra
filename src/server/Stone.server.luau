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
    service:SetBaseMaterialOverride(mat,variant.Name)
    terrain:SetMaterialColor(mat,tint)
    return 1
end
local m,rgb=Enum.Material,Color3.fromRGB
local count=install(m.Rock,"YatraRock",rgb(110,109,108),rgb(232,236,242))
    +install(m.Pebble,"YatraPebble",rgb(144,136,124),rgb(233,226,215))
    +install(m.Snow,"YatraSnow",rgb(222,231,241),rgb(246,250,255))
print("[YatraStone] "..count.."/3 overrides")
