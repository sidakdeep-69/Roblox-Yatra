-- Edit mode, Studio Command Bar. No writes. Check the exact model Rojo keeps.
local pack=assert(game.ReplicatedStorage:FindFirstChild("MandakiniRanges"),"Move MandakiniRanges to ReplicatedStorage first")
local found={}
for _,p in ipairs(pack:GetDescendants()) do
    if p:IsA("MeshPart") then
        assert(not found[p.Name],"Duplicate mesh "..p.Name)
        found[p.Name]=true
        assert(math.abs(p.Size.X-p.Size.Z)<.01*p.Size.X,"Check import axes on "..p.Name)
    end
end
for i=1,25 do
    local name=string.format("Garhwal%02d",i)
    assert(found[name],"Missing "..name.." • turn off Merge Meshes")
end
print("MandakiniRanges has all 25 uniquely named mountain tiles.")
