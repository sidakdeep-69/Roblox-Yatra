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

-- A closed annulus around the camera, behind the playable ridges. Two
-- independent profiles share one small vertex buffer and one draw object.
-- Bearings start east (the open Mandakini valley), increasing towards +Z.
local near={118,145,194,208,186,110,64,35,60,81,63,41,30,51,114,139,
    128,103,64,55,81,107,174,192,157,134,77,51,67,88,122,136,
    147,135,91,60,40,54,74,109,113,101,88,52,49,54,77,101}
local far={251,277,280,238,186,160,190,243,230,179,162,125,
    146,153,180,218,228,190,161,133,155,190,240,220,
    161,158,184,194,172,148,133,156,243,260,233,186,
    169,151,191,238,256,254,204,184,171,195,188,223}
local function crest(profile,t)
    local f=t*#profile
    local i=math.floor(f)
    local function at(j) return profile[(i+j)%#profile+1] end
    local a,b,c,d=at(-1),at(0),at(1),at(2)
    local u=f-i
    return b+.5*u*((c-a)+u*((2*a-5*b+4*c-d)+u*(3*(b-c)+d-a)))
end
local function panorama(mesh,steps)
    local function face(a,b,c)
        local id=mesh:AddTriangle(a[1],b[1],c[1])
        mesh:SetFaceNormals(id,{a[2],b[2],c[2]})
        mesh:SetFaceColors(id,{a[3],b[3],c[3]})
    end
    for band,profile in ipairs({near,far}) do
        local back=band==2
        local colors=back and {{166,192,213},{170,197,217},{196,217,233},{231,241,249}}
            or {{119,150,176},{91,116,144},{136,162,188},{220,232,245}}
        local shades={}
        for k,col in ipairs(colors) do shades[k]=mesh:AddColor(rgb(table.unpack(col)),1) end
        local first,prev
        for i=0,steps do
            local row={}
            if i==steps then row=first else
                local u=i/steps
                local a=u*math.pi*2
                local flute=math.sin(29*a+band+2*math.cos(a*5))
                local h=crest(profile,u)+7*flute+4*math.sin(47*a)
                local r=(back and 935 or 728)+23*math.sin(5*a+band)+14*flute
                local shoulder=h*(.52+.15*flute)
                local heights={-475,-18+18*flute,shoulder,h}
                local inset=back and {92,68,31,0} or {179,109,48,0}
                for j=1,4 do
                    local angle=a+(4-j)*.009*math.sin(a*6)
                    local radius=r-inset[j]
                    local pos=V(radius*math.cos(angle),heights[j],radius*math.sin(angle))
                    local shade=j==3 and flute<-.28 and 2 or j
                    row[j]={mesh:AddVertex(pos),mesh:AddNormal(),shades[shade]}
                end
            end
            if prev then
                for j=1,3 do
                    face(prev[j],row[j],row[j+1])
                    face(prev[j],row[j+1],prev[j+1])
                end
            else first=row end
            prev=row
        end
    end
end
local function horizon(mobile)
    local mesh
    local ok,result,center=pcall(function()
        local service=game:GetService("AssetService")
        mesh=service:CreateEditableMesh()
        if not mesh then return end
        panorama(mesh,mobile and 96 or 160)
        local offset=mesh:GetCenter()
        for _,id in ipairs(mesh:GetVertices()) do mesh:SetPosition(id,mesh:GetPosition(id)-offset) end
        local part=scenery(service:CreateMeshPartAsync(Content.fromObject(mesh),
            {CollisionFidelity=Enum.CollisionFidelity.Box}))
        part.Color=rgb(255,255,255)
        return part,offset
    end)
    if ok and result then
        result.Name="Garhwal • two divides"
        return result,center,mesh
    end
    if mesh then mesh:Destroy() end
    -- No retries or holes on mesh-restricted devices. Overlap broad tilted
    -- shoulders with their bases hidden below the valley horizon.
    local group=Instance.new("Model")
    group.Name="Garhwal • low memory"
    for i=0,23 do
        local a=i*math.pi/12
        local h=crest(far,i/24)
        local p=scenery(Instance.new("Part"))
        p.Shape=Enum.PartType.Ball
        p.Color=rgb(153+18*math.sin(i),181,204)
        p.Size=V(420,850,586)
        p.CFrame=CFrame.Angles(0,-a,0)*C(875,h-440,0)*CFrame.Angles(.32*math.sin(i*4),0,0)
        p.Parent=group
    end
    return group,group:GetPivot().Position
end

return function(player)
    local run=game:GetService("RunService")
    local mobile=game:GetService("UserInputService").TouchEnabled
    local model,origin
    local layers={}
    local skyline,offset,buffer
    task.spawn(function()
        skyline,offset,buffer=horizon(mobile)
    end)
    run.RenderStepped:Connect(function()
        local camera=workspace.CurrentCamera
        if not camera or not skyline then return end
        local p=camera.CFrame.Position
        local high=origin and math.clamp((p.Y-origin.Y+590)/490,0,1) or 0
        local pos=p+V(0,-24-81*high,0)+offset
        if buffer then skyline.CFrame=C(pos) else skyline:PivotTo(C(pos)) end
        if not skyline.Parent then skyline.Parent=workspace end
    end)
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
