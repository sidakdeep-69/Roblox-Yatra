-- Paste in Studio Command Bar while stopped. Save the place after installation.
local service=game:GetService("MaterialService")
local storage=game:GetService("ServerStorage")
assert(not game:GetService("RunService"):IsRunning(),"Stop Play first")
local pack=storage:FindFirstChild("YatraStone") or workspace:FindFirstChild("YatraStone")
local tiles={}
local sizes={YatraRock=37,YatraCliff=56,YatraSnow=24,YatraPebble=11}
if pack and (pack:IsA("Model") or pack:IsA("Folder")) then
    for _,part in ipairs(pack:GetDescendants()) do
        if part:IsA("MeshPart") and sizes[part.Name] then
            local skin=part:FindFirstChildOfClass("SurfaceAppearance")
            if skin and skin.ColorMap~="" and skin.NormalMap~="" and skin.RoughnessMap~="" then
                tiles[part.Name]=skin
            else
                warn("[YatraStone] Missing PBR maps on "..part.Name)
            end
        end
    end

end
local function paint(obj,key)
    local skin=tiles[key]
    obj.ColorMap=skin.ColorMap
    obj.NormalMap=skin.NormalMap
    obj.RoughnessMap=skin.RoughnessMap
    obj.StudsPerTile=sizes[key]
    obj.MaterialPattern=Enum.MaterialPattern.Organic
end
for key in pairs(sizes) do
    assert(tiles[key],"Missing "..key.." or its uploaded maps. Check YatraStone import.")
    assert(not service:FindFirstChild(key.."Surface"),"Already installed or name in use: "..key)
end
local function prepare(mat,key)
    local variant=Instance.new("MaterialVariant")
    variant.Name=key.."Surface"
    variant.BaseMaterial=mat
    paint(variant,key)
    if key=="YatraRock" and tiles.YatraCliff then
        local wall=Instance.new("TerrainDetail")
        wall.Face=Enum.TerrainFace.Side
        paint(wall,"YatraCliff")
        wall.Parent=variant
    end
    variant.Parent=service
end
prepare(Enum.Material.Rock,"YatraRock")
prepare(Enum.Material.Pebble,"YatraPebble")
prepare(Enum.Material.Snow,"YatraSnow")
pack.Parent=storage
print("[YatraStone] Installed. Save the place and press F5.")
