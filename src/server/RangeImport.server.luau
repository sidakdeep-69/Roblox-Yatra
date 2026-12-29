-- At server start, move only recognized Studio imports out of the physical
-- world. Changes last for the session and leave the Edit-mode backup intact.
local storage=game:GetService("ReplicatedStorage")
for _,spec in ipairs({{"YatraBazaar","Shop",12},{"YatraValley","Cota",39},{"MandakiniRim","Rim",44},{"MandakiniRanges","Garhwal",25}}) do
    local name,prefix,count=table.unpack(spec)
    for _,pack in ipairs(workspace:GetChildren()) do
        if pack.Name==name and (pack:IsA("Model") or pack:IsA("Folder")) then
            local seen={}
            local total,valid=0,true
            for _,p in ipairs(pack:GetDescendants()) do
                if p:IsA("BasePart") then
                    local id=tonumber(p.Name:match("^"..prefix.."(%d%d)$"))
                    if not p:IsA("MeshPart") or not id or id<1 or id>count or seen[id] then
                        valid=false
                    else
                        seen[id]=true
                        total=total+1
                    end
                end
            end
            if valid and total==count then
                if storage:FindFirstChild(name) then
                    pack.Parent=game:GetService("ServerStorage")
                    warn("[Yatra] Duplicate "..name.." in Workspace. Using ReplicatedStorage copy.")
                else
                    pack.Parent=storage
                    print("[Yatra] Loaded "..name.." from Workspace")
                end
            else
                warn("[Yatra] Check "..name.." import. Expected "..count.." separate named MeshParts.")
            end
        end
    end
end
