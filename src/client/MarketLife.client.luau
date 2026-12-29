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

-- Asha retraces the local player's actual footsteps. No pathfinding requests,
-- network ownership or replicated per-frame model movement are needed.
local escort,travelLimbs
local trail={}
local stepTime=0
local function atCounter(piece)
    piece.LocalTransparencyModifier=(player:GetAttribute("guide") or 0)>0 and 1 or 0
end
tags:GetInstanceAddedSignal("AshaAtCounter"):Connect(atCounter)
local function updateCounter()
    for _,piece in ipairs(tags:GetTagged("AshaAtCounter")) do atCounter(piece) end
end
player:GetAttributeChangedSignal("guide"):Connect(updateCounter)
updateCounter()
local function makeEscort()
    local template=game:GetService("ReplicatedStorage"):FindFirstChild("YatraAsha")
    if not template then return end
    escort=template:Clone()
    travelLimbs={}
    for _,piece in ipairs(escort:GetChildren()) do
        local leg=piece.Name=="Boot" or piece.Name=="Trouser"
        if leg or piece.Name=="Sleeve" or piece.Name=="Hand" then
            local hip=CFrame.new(0,leg and 2.27 or 3.85,0)
            table.insert(travelLimbs,{piece,hip,hip:ToObjectSpace(piece.CFrame),math.sign(piece.CFrame.X)*(leg and 1 or -1)})
        end
    end
    escort.Name="Asha"
    escort.Parent=workspace
end
game:GetService("RunService").Heartbeat:Connect(function(dt)
    stepTime=stepTime+dt
    if stepTime<.05 then return end
    stepTime=0
    local phase=player:GetAttribute("guide")
    local char=player.Character
    local root=char and char:FindFirstChild("HumanoidRootPart")
    if (phase~=1 and phase~=2) or not root then
        if escort then escort:Destroy() escort=nil trail={} end
        return
    end
    if not escort then makeEscort() end
    if not escort then return end
    local here=root.Position
    local last=trail[1]
    if last and (here-last).Magnitude>34 then trail={} end
    if not trail[1] or (trail[1]-here).Magnitude>.58 then
        table.insert(trail,1,here)
        if #trail>62 then table.remove(trail) end
    end
    local gap=5+(player:GetAttribute("GuideGap") or 0)
    local target=trail[#trail]
    for i=2,#trail do
        local d=(trail[i]-trail[i-1]).Magnitude
        if gap<d then target=trail[i-1]:Lerp(trail[i],gap/d) break end
        gap=gap-d
    end
    if (target-here).Magnitude<2 then target=here-root.CFrame.LookVector*3 end
    local offset=Vector3.new(here.X-target.X,0,here.Z-target.Z)
    if offset.Magnitude<.1 then return end
    local foot=target-Vector3.new(0,2.9,0)
    local stride=root.AssemblyLinearVelocity.Magnitude>2 and math.sin(time()*10) or 0
    local cf=CFrame.lookAt(foot,foot+offset)
    escort:PivotTo(cf)
    for _,limb in ipairs(travelLimbs) do
        limb[1].CFrame=cf*limb[2]*CFrame.Angles(.37*stride*limb[4],0,0)*limb[3]
    end
end)

require(script.Parent:WaitForChild("CloudSea"))(game:GetService("Players").LocalPlayer)
require(game:GetService("ReplicatedStorage"):WaitForChild("Figures")).render()

-- One shared canopy per client. Keep the server foliage visible if creation fails.
local V,C=Vector3.new,CFrame.new
-- Baked cedar start
local sprayVertices={
    V(0.0000,0.0000,-0.0000),
    V(0.1700,-0.0405,-0.4500),
    V(0.0000,-0.0900,-1.0000),
    V(-0.1700,-0.0405,-0.4500),
    V(0.0000,0.1595,-0.4500),
    V(0.0000,-0.1445,-0.4500),
    V(0.0000,0.0000,-0.1400),
    V(-0.0823,-0.0810,-0.3737),
    V(-0.3600,-0.1800,-0.4600),
    V(-0.2417,-0.0810,-0.1943),
    V(-0.1620,0.0240,-0.2840),
    V(-0.1620,-0.1356,-0.2840),
    V(0.0000,0.0000,-0.3500),
    V(-0.0492,-0.0652,-0.5765),
    V(-0.3030,-0.1450,-0.6700),
    V(-0.2235,-0.0652,-0.4115),
    V(-0.1363,0.0398,-0.4940),
    V(-0.1363,-0.1198,-0.4940),
    V(0.0000,0.0000,-0.5600),
    V(-0.0156,-0.0495,-0.7771),
    V(-0.2460,-0.1100,-0.8800),
    V(-0.2058,-0.0495,-0.6309),
    V(-0.1107,0.0555,-0.7040),
    V(-0.1107,-0.1041,-0.7040),
    V(0.0000,0.0000,-0.1400),
    V(0.2417,-0.0810,-0.1943),
    V(0.3600,-0.1800,-0.4600),
    V(0.0823,-0.0810,-0.3737),
    V(0.1620,0.0240,-0.2840),
    V(0.1620,-0.1356,-0.2840),
    V(0.0000,0.0000,-0.3500),
    V(0.2235,-0.0652,-0.4115),
    V(0.3030,-0.1450,-0.6700),
    V(0.0492,-0.0652,-0.5765),
    V(0.1363,0.0398,-0.4940),
    V(0.1363,-0.1198,-0.4940),
    V(0.0000,0.0000,-0.5600),
    V(0.2058,-0.0495,-0.6309),
    V(0.2460,-0.1100,-0.8800),
    V(0.0156,-0.0495,-0.7771),
    V(0.1107,0.0555,-0.7040),
    V(0.1107,-0.1041,-0.7040),
}
local sprayFaces={
    {4,1,5},
    {1,4,6},
    {1,2,5},
    {2,1,6},
    {2,3,5},
    {3,2,6},
    {3,4,5},
    {4,3,6},
    {10,7,11},
    {7,10,12},
    {7,8,11},
    {8,7,12},
    {8,9,11},
    {9,8,12},
    {9,10,11},
    {10,9,12},
    {16,13,17},
    {13,16,18},
    {13,14,17},
    {14,13,18},
    {14,15,17},
    {15,14,18},
    {15,16,17},
    {16,15,18},
    {22,19,23},
    {19,22,24},
    {19,20,23},
    {20,19,24},
    {20,21,23},
    {21,20,24},
    {21,22,23},
    {22,21,24},
    {28,25,29},
    {25,28,30},
    {25,26,29},
    {26,25,30},
    {26,27,29},
    {27,26,30},
    {27,28,29},
    {28,27,30},
    {34,31,35},
    {31,34,36},
    {31,32,35},
    {32,31,36},
    {32,33,35},
    {33,32,36},
    {33,34,35},
    {34,33,36},
    {40,37,41},
    {37,40,42},
    {37,38,41},
    {38,37,42},
    {38,39,41},
    {39,38,42},
    {39,40,41},
    {40,39,42},
}
-- Baked cedar end
local function canopy(mesh)
    local id={}
    local mobile=game:GetService("UserInputService").TouchEnabled
    for tier=0,8 do
        local color=mesh:AddColor(Color3.fromRGB(26+tier*3,61+tier*4,48+tier*3),1)
        local count=(mobile and 5 or 7)-math.floor(tier/2)
        for k=1,count do
            local a=tier*2.4+k*6.283/count+.17*math.sin(k*19+tier)
            -- Sweeping lower boughs and upturned leaders share a single template.
            local length=(9.8-tier*.96)*(1+.19*math.sin(a*13))
            local pitch=(tier-4)*.078+.11*math.sin(a*7)
            local frame=C(0,6+tier*2.61+.43*math.sin(k*7),0)*CFrame.Angles(0,a,0)*CFrame.Angles(pitch,0,.18*math.cos(a))
            for i=1,(mobile and 18 or #sprayVertices) do
                local v=sprayVertices[i]
                id[i]=mesh:AddVertex(frame*V(v.X*length*1.13,v.Y*(length+3)+v.Z*v.Z*length*.16,v.Z*length))
            end
            for index=1,(mobile and 24 or #sprayFaces) do
                local face=sprayFaces[index]
                local f=mesh:AddTriangle(id[face[1]],id[face[2]],id[face[3]])
                mesh:SetFaceColors(f,{color,color,color})
            end
        end
    end
    -- The hillside clones have no separate server trunk. Bake a narrow
    -- tapered stem into the shared geometry to tie every crown to the soil.
    local bark=mesh:AddColor(Color3.fromRGB(98,73,52),1)
    local low,high={},{}
    for j=1,6 do
        local angle=j*math.pi/3
        local dx,dz=math.cos(angle),math.sin(angle)
        low[j]=mesh:AddVertex(V(dx*.66,-1,dz*.66))
        high[j]=mesh:AddVertex(V(dx*.14,26,dz*.14))
    end
    for j=1,6 do
        local k=j%6+1
        local a=mesh:AddTriangle(low[j],high[j],low[k])
        local b=mesh:AddTriangle(low[k],high[j],high[k])
        mesh:SetFaceColors(a,{bark,bark,bark})
        mesh:SetFaceColors(b,{bark,bark,bark})
    end
    local center=mesh:GetCenter()
    for _,i in ipairs(mesh:GetVertices()) do mesh:SetPosition(i,mesh:GetPosition(i)-center) end
    local part=game:GetService("AssetService"):CreateMeshPartAsync(Content.fromObject(mesh),
        {CollisionFidelity=Enum.CollisionFidelity.Box})
    part.Anchored=true
    part.CanCollide=false
    part.CanQuery=false
    part.CanTouch=false
    part.Name="Himalayan cedar"
    return part,center
end
-- Hillside forest is streamed by trail band. No replicated tree parts,
-- physics, per-frame movement, or per-tree mesh creation.
local function hillside(tree,offset)
    local sourceRows=require(script.Parent:WaitForChild("Groves"))
    -- Thin duplicate survey samples once. Keep the original elevations
    -- and rank both sides together below, independent of camera direction.
    local groves,seen,order={},{},{}
    for band in pairs(sourceRows) do order[#order+1]=band end
    table.sort(order)
    for _,band in ipairs(order) do
        local rows,unique=sourceRows[band],{}
        for _,row in ipairs(rows) do
            local key=row[1]*65536+row[3]
            if not seen[key] then
                seen[key]=true
                unique[#unique+1]=row
            end
        end
        groves[band]=unique
    end
    local mobile=game:GetService("UserInputService").TouchEnabled
    local player=game:GetService("Players").LocalPlayer
    local pool={}
    local maples={}
    local storage=game:GetService("ReplicatedStorage")
    local function broadleaf(index,row,source)
        local p=maples[index]
        if not p then
            p=source:Clone()
            p.Anchored=true
            p.CanCollide=false
            p.CanTouch=false
            p.CanQuery=false
            p.CastShadow=false
            maples[index]=p
        end
        local scale=row[4]/100
        p.Size=V(18.18,25,16.62)*scale
        p.CFrame=C(row[1],row[2]+12.5*scale,-row[3])*CFrame.Angles(0,row[5]*.017453,0)
        p.Color=Color3.fromRGB(211+row[5]%44,246,201+row[5]%39)
        p.Parent=workspace
    end
    local function place(index,row)
        local slot=pool[index]
        if not slot then
            slot={}
            pool[index]=slot
            if tree then
                local crown=tree:Clone()
                crown.CastShadow=false
                slot.crown=crown
            else
                -- Native tapered sprays for devices without mesh access.
                for j=1,7 do
                    local p=Instance.new(j==1 and "Part" or "WedgePart")
                    p.Material=j==1 and Enum.Material.Wood or Enum.Material.Grass
                    p.Anchored=true
                    p.CanCollide=false
                    p.CanQuery=false
                    p.CanTouch=false
                    p.CastShadow=false
                    slot[j]=p
                end
            end
        end
        if slot.row==row then return end
        slot.row=row
        local scale=row[4]/100
        local frame=C(row[1],row[2],-row[3])*CFrame.Angles(0,row[5]*.017453,0)
        if tree then
            -- Mix tall, narrow firs with shorter, broader crowns. Stable per anchor
            -- so turning around or revisiting a band never changes the tree.
            local seed=(row[1]*13+row[3]*7+row[5])%101
            local width=.76+seed*.006
            local size=V(width,1.18-seed*.0034,width*(.88+.21*(row[5]%17)/16))*scale
            slot.crown.Size=tree.Size*size
            slot.crown.CFrame=frame*C(offset*size)
            slot.crown.Color=Color3.fromRGB(194+row[5]%45,212+row[5]%38,207+row[5]%41)
            slot.crown.Parent=workspace
        else
            for j,p in ipairs(slot) do
                local t=row[5]%16
                local height=(26-t*.45)*scale
                if j==1 then
                    p.Color=Color3.fromRGB(85,66,48)
                    p.Size=V(.95*scale,height*.76,.95*scale)
                    p.CFrame=frame*C(0,height*.34,0)
                else
                    local tier=math.floor((j-2)/2)
                    local radius=(6.6+t*.12-tier*1.45)*scale
                    p.Color=Color3.fromRGB(31+t+4*tier,64+t+7*tier,51+t+4*tier)
                    p.Size=V(radius*1.18,height*.45,radius)
                    p.CFrame=frame*CFrame.Angles(0,math.pi*j+tier*1.31,0)
                        *C(0,height*(.325+tier*.223),-radius*.49)
                end
                p.Parent=workspace
            end
        end
    end
    -- Update only after crossing a 40-stud cell. Distance and a stable
    -- priority distribute the budget across the slope. Retained rows keep
    -- their slots, so no mass relocation when crossing a band boundary.
    -- Trees on changing riverbanks may have a different base from the exported
    -- grid. Cache streamed ground hits by source row, never by pool index.
    local corrected={}
    local filter=RaycastParams.new()
    filter.FilterType=Enum.RaycastFilterType.Include
    filter.FilterDescendantsInstances={workspace.Terrain}
    local retry,probes=false,0
    local function ground(row)
        if corrected[row]~=nil then return corrected[row] end
        local spine=storage:FindFirstChild("YatraSpine")
        local river=spine and spine:GetAttribute("R"..math.max(0,math.floor(row[3]/36+.5)))
        if river and row[3]>=0 and math.abs(row[1]-river.X)>92 then
            corrected[row]=row
            return row
        end
        probes=probes+1
        if probes%16==0 then task.wait() end
        local hit=workspace:Raycast(V(row[1],row[2]+58,-row[3]),V(0,-132,0),filter)
        if not hit then
            retry=true
            return false
        end
        local valid=hit.Material~=Enum.Material.Water and hit.Normal.Y>.48
        corrected[row]=valid and {row[1],hit.Position.Y-2.5,row[3],row[4],row[5]} or false
        return corrected[row]
    end
    local function selectTrees(x,z,level,cap)
        local band=math.floor(z/160)
        local candidates,scores={},{}
        for k=band-3,band+3 do
            for _,row in ipairs(groves[k] or {}) do
                local dx,dz=row[1]-x,row[3]-z
                local distance=dx*dx+dz*dz
                local weight=.65+((row[1]*37+row[3]*11+row[5]*13)%257)/135
                if distance<(310+level*75)^2 then
                    scores[row]=distance*weight
                    candidates[#candidates+1]=row
                end
            end
        end
        table.sort(candidates,function(a,b)
            if scores[a]~=scores[b] then return scores[a]<scores[b] end
            if a[3]~=b[3] then return a[3]<b[3] end
            return a[1]<b[1]
        end)
        local selected={}
        for i=1,math.min(cap,#candidates) do
            local row=ground(candidates[i])
            if row then selected[#selected+1]=row end
        end
        return selected
    end
    local lastX,lastZ,detail,maple
    while player.Parent do
        local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        local x=root and math.floor(root.Position.X/40)*40+20 or 0
        local z=root and math.floor(-root.Position.Z/40)*40+20 or -2000
        local level=player:GetAttribute("YatraDetail") or (mobile and 1 or 2)
        local pack=storage:FindFirstChild("YatraBazaar")
        local source=pack and pack:FindFirstChild("Shop12",true)
        if source and not source:IsA("MeshPart") then source=nil end
        if lastX~=x or lastZ~=z or level~=detail or maple~=source or retry then
            retry,probes=false,0
            if maple~=source then
                for _,p in ipairs(maples) do p:Destroy() end
                maples={}
            end
            maple=source
            lastX,lastZ,detail=x,z,level
            local cap=(tree and ({145,330,530}) or ({83,188,300}))[level] or 145
            local selected=selectTrees(x,z,level,cap)
            local used,needed=0,{}
            for _,row in ipairs(selected) do
                if maple and used<level*5 and row[2]<360 and row[5]%13==0 then
                    used=used+1
                    broadleaf(used,row,maple)
                else
                    needed[row]=true
                end
            end
            for i=used+1,#maples do maples[i].Parent=nil end
            local free={}
            for i,slot in ipairs(pool) do
                if slot.row and needed[slot.row] then
                    needed[slot.row]=nil
                else
                    free[#free+1]=i
                end
            end
            local moved=0
            for _,row in ipairs(selected) do
                if needed[row] then
                    place(table.remove(free) or #pool+1,row)
                    moved=moved+1
                    if moved%28==0 then task.wait() end
                end
            end
            for _,i in ipairs(free) do
                local slot=pool[i]
                if slot.row then
                    slot.row=nil
                    if slot.crown then slot.crown.Parent=nil end
                    for _,p in ipairs(slot) do p.Parent=nil end
                end
            end
        end
        task.wait(.6)
    end
end
local function forest()
    local mesh=game:GetService("AssetService"):CreateEditableMesh()
    if not mesh then return end
    local ok,tree,offset=pcall(canopy,mesh)
    if not ok then mesh:Destroy() return end
    task.spawn(hillside,tree,offset)
    local active={}
    local function hide(anchor)
        if active[anchor] then
            active[anchor]:Destroy()
            active[anchor]=nil
        end
    end
    local function update(anchor)
        if not anchor:IsDescendantOf(workspace) then return end
        local scale=anchor:GetAttribute("PineScale")
        if not scale then return end
        if not active[anchor] then
            local clone=tree:Clone()
            local spread=anchor:GetAttribute("Spread") or 1
            clone.Color=anchor:GetAttribute("Needles") or tree.Color
            clone.Size=tree.Size*scale*V(spread,1,spread)
            clone.CFrame=anchor.CFrame*C(offset*scale*V(spread,1,spread))
            clone.Parent=workspace
            active[anchor]=clone
        end
        for _,piece in ipairs(anchor:GetChildren()) do
            if piece:IsA("BasePart") then piece.LocalTransparencyModifier=1 end
        end
    end
    tags:GetInstanceRemovedSignal("YatraCedar"):Connect(hide)
    tags:GetInstanceAddedSignal("YatraCedar"):Connect(update)
    for _,anchor in ipairs(tags:GetTagged("YatraCedar")) do update(anchor) end
    workspace.DescendantAdded:Connect(function(p)
        if active[p.Parent] and p:IsA("BasePart") then p.LocalTransparencyModifier=1 end
    end)
    return true
end
task.spawn(function()
    local ok,ready=pcall(forest)
    if not ok or not ready then hillside() end
end)

local windTime=0
game:GetService("RunService").Heartbeat:Connect(function(dt)
    windTime=windTime+dt
    if windTime<.09 or not workspace.CurrentCamera then return end
    windTime=0
    for _,p in ipairs(tags:GetTagged("YatraPennant")) do
        if (workspace.CurrentCamera.CFrame.Position-p.Position).Magnitude<130 then
            local base=p:GetAttribute("Pole")
            if base then
                local t=time()*5+base.Z
                p.CFrame=C(base)*CFrame.Angles(0,.23*math.sin(t),-.14+.08*math.cos(2*t))*C(1.31,0,0)
            end
        end
    end
end)

-- A few occupied rooms rather than a uniform luminous facade. No real
-- light sources, shadows or server updates are needed for the panes.
do
    local player=game:GetService("Players").LocalPlayer
    local panes,flues={},{}
    local function seed(p)
        return math.abs(math.floor(p.Position.X*3.51+p.Position.Y*1.19+p.Position.Z*5.17))
    end
    local function window(p)
        if not panes[p] then panes[p]={p.Color,p.Material} end
        local lit=player:GetAttribute("Night") and seed(p)%5<3
        p.Color=lit and Color3.fromRGB(249,175+seed(p)%37,102) or panes[p][1]
        p.Material=lit and Enum.Material.Neon or panes[p][2]
    end
    local function flue(p)
        if flues[p] or seed(p)%3==0 then return end
        local plume=Instance.new("ParticleEmitter")
        plume.Name="Cooking smoke"
        plume.Texture="rbxasset://textures/particles/smoke_main.dds"
        plume.Color=ColorSequence.new(Color3.fromRGB(160,159,152),Color3.fromRGB(201,205,208))
        plume.Transparency=NumberSequence.new({
            NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.18,.76),
            NumberSequenceKeypoint.new(.7,.91),NumberSequenceKeypoint.new(1,1)})
        plume.Size=NumberSequence.new(1.2,7.5)
        plume.Lifetime=NumberRange.new(3.6,5)
        plume.Speed=NumberRange.new(2,3.2)
        plume.RotSpeed=NumberRange.new(-21,18)
        plume.Rate=2+seed(p)%3
        plume.Acceleration=Vector3.new(.83,.23,-.56)
        plume.Enabled=false
        plume.Parent=p
        flues[p]=plume
    end
    tags:GetInstanceAddedSignal("YatraWindow"):Connect(window)
    tags:GetInstanceRemovedSignal("YatraWindow"):Connect(function(p) panes[p]=nil end)
    tags:GetInstanceAddedSignal("YatraFlue"):Connect(flue)
    tags:GetInstanceRemovedSignal("YatraFlue"):Connect(function(p)
        if flues[p] then flues[p]:Destroy() flues[p]=nil end
    end)
    for _,p in ipairs(tags:GetTagged("YatraWindow")) do window(p) end
    for _,p in ipairs(tags:GetTagged("YatraFlue")) do flue(p) end
    player:GetAttributeChangedSignal("Night"):Connect(function()
        for p in pairs(panes) do window(p) end
    end)
    task.spawn(function()
        while player.Parent do
            local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            local detail=player:GetAttribute("YatraDetail") or 1
            local storm=player:GetAttribute("Weather")=="Thunderstorm"
            for p,plume in pairs(flues) do
                plume.Enabled=root~=nil and not storm and (p.Position-root.Position).Magnitude<120+detail*62
            end
            task.wait(1)
        end
    end)
end
