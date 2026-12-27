-- Client-only scenery. No humanoid AI or server frame loop.
local tags=game:GetService("CollectionService")
local walkers={}
local function add(model)
    if walkers[model] or not model:IsA("Model") then return end
    local lane=model:GetAttribute("Lane")
    if not lane then return end
    local base=CFrame.new(model:GetAttribute("Origin"))
    model.WorldPivot=base
    local limbs={}
    for _,piece in ipairs(model:GetChildren()) do
        local leg=piece.Name=="Trouser" or piece.Name=="Boot"
        if leg or piece.Name=="Sleeve" or piece.Name=="Hand" then
            local cf=base:ToObjectSpace(piece.CFrame)
            local hip=CFrame.new(0,leg and 2.28 or 3.88,0)
            table.insert(limbs,{piece,hip,hip:ToObjectSpace(cf),math.sign(cf.X)*(leg and 1 or -1)})
        end
    end
    walkers[model]={lane=lane,base=base,limbs=limbs}
end
tags:GetInstanceAddedSignal("YatraWalker"):Connect(add)
tags:GetInstanceRemovedSignal("YatraWalker"):Connect(function(model) walkers[model]=nil end)
for _,m in ipairs(tags:GetTagged("YatraWalker")) do add(m) end
local elapsed=0
game:GetService("RunService").Heartbeat:Connect(function(dt)
    elapsed=elapsed+dt
    if elapsed<.05 or not workspace.CurrentCamera then return end
    elapsed=0
    local t=time()
    for model,data in pairs(walkers) do
        if model:IsDescendantOf(workspace) and (data.base.Position-workspace.CurrentCamera.CFrame.Position).Magnitude<140 then
            local cycle=(t+({0,.48,11,15})[data.lane])%24
            local back=cycle>=12
            local u=cycle%12
            local progress=math.min(1,u/10)
            local turn=math.clamp((u-10.9)/1.1,0,1)
            local stride=math.sin(u*7.54)*math.clamp((10-u)*3,0,1)
            local cf=CFrame.new(data.base.X,data.base.Y+math.abs(stride)*.1,-17-49*(back and 1-progress or progress))
                *CFrame.Angles(0,math.pi*((back and 1 or 0)+turn),0)
            model:PivotTo(cf)
            for _,limb in ipairs(data.limbs) do
                limb[1].CFrame=cf*limb[2]*CFrame.Angles(.36*stride*limb[4],0,0)*limb[3]
            end
        end
    end
end)

-- Each yatri sees their own repair even after a stream-out and return.
local player=game:GetService("Players").LocalPlayer
local function show(rope) rope.Transparency=player:GetAttribute("repaired") and 0 or 1 end
tags:GetInstanceAddedSignal("YatraMended"):Connect(show)
local function refresh()
    for _,rope in ipairs(tags:GetTagged("YatraMended")) do show(rope) end
end
player:GetAttributeChangedSignal("repaired"):Connect(refresh)
refresh()
