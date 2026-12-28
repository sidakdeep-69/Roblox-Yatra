-- Summit-only local scenery. Terrain remains playable without dynamic mesh access.
local V,C,rgb=Vector3.new,CFrame.new,Color3.fromRGB
local function scenery(p)
    p.Anchored=true
    p.CanCollide=false
    p.CanTouch=false
    p.CanQuery=false
    p.CastShadow=false
    return p
end

-- Each distant massif has two slopes, a wandering crest and tapered ends.
-- Local coordinates keep individual bounding boxes below 2048 studs.
local function ridge(mesh,seed,count,height)
    local previous
    local snow=mesh:AddColor(rgb(231,240,248),1)
    local blue=mesh:AddColor(rgb(156,181,205),1)
    local rock=mesh:AddColor(rgb(100,126,153),1)
    local function face(a,b,c)
        local normal=(b.p-a.p):Cross(c.p-a.p).Unit
        local color=normal.Y>.68 and snow or (normal.Y>.43 and blue or rock)
        local id=mesh:AddTriangle(a.id,b.id,c.id)
        mesh:SetFaceColors(id,{color,color,color})
    end
    for i=0,count do
        local u=i/count*2-1
        local row={}
        local crest=120*math.noise(u*2,seed,.41)
        local peak=height*(1-u*u)^1.6*(.83+.44*math.noise(u*4,seed,.21)
            -.26*math.abs(math.noise(u*9,.23,seed)))
        for j=-6,6 do
            local t=j/6
            local r=u+.11*t*math.sin(seed+u*6)
            local gully=math.abs(math.noise(r*15,t*1.6,seed))
            local h=-375+peak*(1-math.abs(t)^1.23)-92*gully+28*math.noise(r*33,t*5,seed)
            local p=V(795*u,h,crest+t*403)
            row[j]={p=p,id=mesh:AddVertex(p)}
            if previous and j> -6 then
                face(previous[j-1],previous[j],row[j])
                face(previous[j-1],row[j],row[j-1])
            end
        end
        previous=row
    end
end

return function(player)
    local run=game:GetService("RunService")
    local mobile=game:GetService("UserInputService").TouchEnabled
    local model,origin
    local layers,meshes={},{}
    local function ranges()
        local service=game:GetService("AssetService")
        for i,data in ipairs({{.26,1240,725},{2.65,1490,780},{4.45,1320,680},
            {1.39,1600,605},{5.57,1780,865},{3.53,1870,650}}) do
            if mobile and i>4 then break end
            local mesh
            local ok=pcall(function()
                mesh=service:CreateEditableMesh()
                if not mesh then return end
                ridge(mesh,i+.37,mobile and 32 or 60,data[3])
                local offset=mesh:GetCenter()
                for _,id in ipairs(mesh:GetVertices()) do
                    mesh:SetPosition(id,mesh:GetPosition(id)-offset)
                end
                local part=scenery(service:CreateMeshPartAsync(Content.fromObject(mesh),
                    {CollisionFidelity=Enum.CollisionFidelity.Box}))
                part.Name="Distant snow ridge"
                part.Color=rgb(255,255,255)
                part.CFrame=C(origin)*CFrame.Angles(0,data[1],0)*C(offset+V(0,0,-data[2]))
                part.Parent=model
                meshes[i]=mesh
            end)
            if not ok or not mesh then
                if mesh and not meshes[i] then mesh:Destroy() end
                break
            end
            task.wait()
        end
    end
    local function build()
        model=Instance.new("Model")
        model.Name="Kedar inversion"
        local total=mobile and 38 or 68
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
        task.spawn(ranges)
    end
    local elapsed=0
    run.Heartbeat:Connect(function(dt)
        elapsed=elapsed+dt
        if elapsed<.16 then return end
        elapsed=0
        origin=origin or workspace:GetAttribute("DomeCrown")
        local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not (origin and root and player:GetAttribute("lake")==1 and root.Position.Y>origin.Y-160) then
            if model then model.Parent=nil end
            return
        end
        if not model then build() end
        if not model.Parent then model.Parent=workspace end
        for _,row in ipairs(layers) do
            local t=os.clock()*.063+row[3]
            row[1].CFrame=C(row[2]+V(37*math.sin(t),4*math.cos(t),13*math.sin(t)))
        end
    end)
end
