-- Valley and summit local scenery. Terrain remains playable without dynamic mesh access.
local V,C,rgb=Vector3.new,CFrame.new,Color3.fromRGB
local function scenery(p)
    p.Anchored=true
    p.CanCollide=false
    p.CanTouch=false
    p.CanQuery=false
    p.CastShadow=false
    return p
end

-- One shared, two-sided watershed. Ends taper into valley floors.
local function watershed(mesh,steps)
    local heights={0.000,0.594,0.849,0.997,0.897,0.885,0.687,0.624,0.552,0.642,0.745,0.580,0.640,0.708,0.682,0.560,0.000}
    local colors={}
    for j,c in ipairs({{87,107,130},{124,145,165},{177,197,217},{229,239,249}}) do
        colors[j]=mesh:AddColor(rgb(table.unpack(c)),1)
    end
    local function face(a,b,c)
        local id=mesh:AddTriangle(a[1],b[1],c[1])
        mesh:SetFaceNormals(id,{a[2],b[2],c[2]})
        mesh:SetFaceColors(id,{a[3],b[3],c[3]})
    end
    local prev
    for i=0,steps do
        local u=i/steps
        local k=math.min(16,math.floor(u*16)+1)
        local t=u*16-k+1
        local profile=heights[k]+(heights[k+1]-heights[k])*t*t*(3-2*t)
        local row={}
        for j=-5,5 do
            local v=j/5
            local g=math.abs(math.sin(39*u+v*1.4+math.sin(u*22)))
            local flank=math.abs(v)^(v<0 and .82 or 1.21)
            local h=profile*(1-flank)*(1-.14*g+.045*math.sin(94*u+v))
            local p=V(1820*u-910,950*h-440,462*v+64*math.sin(u*11)+30*g)
            local tone=h>.53 and 4 or h>.32 and (g>.74 and 2 or 3) or h>.14 and 2 or 1
            row[j]={mesh:AddVertex(p),mesh:AddNormal(),colors[tone]}
            if prev and j> -5 then
                face(prev[j-1],prev[j],row[j])
                face(prev[j-1],row[j],row[j-1])
            end
        end
        prev=row
    end
end
-- Fixed world bearings. Entries hold x, z, crest Y, yaw, relief scale.
local ranges={
    {1120,-600,488,1.41,.81},{1250,-2050,733,-1.31,.94},
    {1050,-3470,897,1.64,.88},{1370,-4950,1230,-1.72,1.1},
    {2060,-2760,1030,1.8,1.28},{-1020,-1440,662,1.38,.83},
    {-1370,-2860,950,-1.62,1.09},{-895,-3920,1140,1.42,.87},
    {-490,-6330,1410,.16,1.1},{-1880,-6750,1750,3.04,1.27},
    {-3310,-7020,2130,-.09,1.03},{-4750,-6800,2680,3.32,1.38},
    {-6020,-7190,3060,.42,1.13},{-6320,-5580,2790,1.34,1.44},
    {-6880,-4700,3110,-1.79,1.65},{-4850,-4260,2710,-.19,1.17},
    {-3450,-3950,2230,3.01,1.47},{-2110,-4180,1550,.15,.98},
    {-3920,-7800,2850,2.89,1.73},{-5480,-3480,2980,.41,1.6}
}
local function buildRanges(mobile)
    local source=game:GetService("ReplicatedStorage"):FindFirstChild("C7Divides")
    local baked={}
    for i=1,3 do
        local asset=source and source:FindFirstChild("Divide"..i,true)
        if asset and asset:IsA("MeshPart") then baked[i]=asset end
    end
    local mesh
    local ok,template=pcall(function()
        if baked[1] and baked[2] and baked[3] then return end
        local service=game:GetService("AssetService")
        mesh=service:CreateEditableMesh()
        if not mesh then return end
        watershed(mesh,mobile and 32 or 56)
        local offset=mesh:GetCenter()
        for _,id in ipairs(mesh:GetVertices()) do mesh:SetPosition(id,mesh:GetPosition(id)-offset) end
        return scenery(service:CreateMeshPartAsync(Content.fromObject(mesh),
            {CollisionFidelity=Enum.CollisionFidelity.Box}))
    end)
    if not ok or not template then
        if mesh then mesh:Destroy() end
        template=nil
    end
    for i,r in ipairs(ranges) do
        local variant=baked[(i-1)%3+1] or template
        local p=scenery(variant and variant:Clone() or Instance.new("Part"))
        if not variant then p.Shape=Enum.PartType.Ball end
        if variant and variant~=template then
            p.Material=Enum.Material.Snow
            p.Reflectance=0
        end
        p.Name="Garhwal divide "..i
        local height=855*r[5]
        p.Size=V(1790+110*math.sin(i),height,960)
        p.Color=variant and (i>17 and rgb(215,231,247) or rgb(252,252,255)) or rgb(161,184,205)
        p.CFrame=C(r[1],r[3]-height/2,r[2])*CFrame.Angles(0,r[4],variant and 0 or .14*math.sin(i))
        p.Parent=workspace
    end
    if template then template:Destroy() end
end
return function(player)
    local run=game:GetService("RunService")
    local mobile=game:GetService("UserInputService").TouchEnabled
    local model,origin
    local layers={}
    task.spawn(function() buildRanges(mobile) end)
    local function build()
        model=Instance.new("Model")
        model.Name="Kedar inversion"
        local total=({22,36,52})[player:GetAttribute("YatraDetail")] or (mobile and 22 or 36)
        for i=1,total do
            local angle=2.39996*i
            local r=170+1190*math.sqrt((i-.5)/total)
            local pos=origin+V(r*math.cos(angle),-225+31*math.sin(5*i)-.052*r,r*math.sin(angle))
            local anchor=scenery(Instance.new("Part"))
            anchor.Transparency=1
            anchor.Size=V(1,1,1)
            anchor.CFrame=C(pos)
            anchor.Parent=model
            local gui=Instance.new("BillboardGui",anchor)
            local width=(mobile and 870 or 730)+160*math.sin(i)
            gui.Size=UDim2.fromScale(width,285+55*math.cos(i))
            gui.LightInfluence=.58
            local image=Instance.new("ImageLabel",gui)
            image.Size=UDim2.fromScale(1,1)
            image.BackgroundTransparency=1
            image.Image="rbxasset://textures/particles/smoke_main.dds"
            image.ImageColor3=rgb(225,236,247)
            image.ImageTransparency=.23
            if i%3==0 then table.insert(layers,{anchor,pos,angle}) end
        end

    end
    local elapsed=0
    run.Heartbeat:Connect(function(dt)
        elapsed=elapsed+dt
        if elapsed<.16 then return end
        elapsed=0
        origin=origin or workspace:GetAttribute("DomeCrown")
        local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not (origin and root and player:GetAttribute("lake")==1 and root.Position.Y>origin.Y-190) then
            if model then model.Parent=nil end
            return
        end
        local detail=player:GetAttribute("YatraDetail") or (mobile and 1 or 2)
        if model and model:GetAttribute("Detail")~=detail then
            model:Destroy()
            model=nil
            layers={}
        end
        if not model then build() model:SetAttribute("Detail",detail) end
        if not model.Parent then model.Parent=workspace end
        for _,row in ipairs(layers) do
            local t=os.clock()*.063+row[3]
            row[1].CFrame=C(row[2]+V(37*math.sin(t),4*math.cos(t),13*math.sin(t)))
        end
    end)
end
