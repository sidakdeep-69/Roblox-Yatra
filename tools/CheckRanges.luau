-- Edit mode. Validate the Studio imports without moving or modifying them.
local storage=game:GetService("ReplicatedStorage")
for _,spec in ipairs({{"YatraValley","Cota",39},{"YatraBazaar","Shop",12}}) do
    local name,prefix,count=table.unpack(spec)
    local pack=storage:FindFirstChild(name) or workspace:FindFirstChild(name)
    if not pack then
        warn("Missing "..name.." • place this model directly in ReplicatedStorage")
    else
        local found={}
        for _,p in ipairs(pack:GetDescendants()) do
            if p:IsA("BasePart") then
                local id=tonumber(p.Name:match("^"..prefix.."(%d%d)$"))
                assert(p:IsA("MeshPart") and id and id>=1 and id<=count and not found[id],
                    "Check "..p:GetFullName().." and import with Merge Meshes off")
                found[id]=true
            end
        end
        for i=1,count do assert(found[i],string.format("Missing %s%02d",prefix,i)) end
        print("[Yatra] "..name.." ready",count)
    end
end
