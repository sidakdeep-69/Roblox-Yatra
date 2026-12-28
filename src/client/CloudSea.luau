-- Local scenery anchored to the mountain, independent of streamed terrain.
-- An opaque underside hides the map edge even with particles turned down.
local V,C=Vector3.new,CFrame.new
local rgb=Color3.fromRGB
return function(player)
    local run=game:GetService("RunService")
    local mobile=game:GetService("UserInputService").TouchEnabled
    local model,origin
    local layers={}
    local function part(name,cf,size,tint)
        local p=Instance.new("Part")
        p.Name=name
        p.Anchored=true
        p.CanCollide=false
        p.CanTouch=false
        p.CanQuery=false
        p.CastShadow=false
        p.CFrame=cf
        p.Size=size
        p.Material=Enum.Material.SmoothPlastic
        p.Color=tint
        p.Parent=model
        return p
    end
    local function bank(x,y,z,w,h,d,tint,alpha,drift)
        local pos=origin+V(x,y,z)
        local p=part("Cloud bank",C(pos),V(1,1,1),tint)
        local mesh=Instance.new("SpecialMesh",p)
        mesh.MeshType=Enum.MeshType.Sphere
        mesh.Scale=V(w,h,d)
        p.Transparency=alpha
        if drift then
            layers[#layers+1]={p,pos,drift}
        end
    end
    -- A distant folded skyline, built from shared vertices rather than
    -- independent peaks. Every ridge ends below the opaque cloud layer.
    local function face(a,b,c,tint)
        local ab,ac,bc=b-a,c-a,c-b
        if ab.Magnitude>ac.Magnitude and ab.Magnitude>bc.Magnitude then c,a=a,c
        elseif ac.Magnitude>bc.Magnitude then a,b=b,a end
        ab,ac,bc=b-a,c-a,c-b
        local normal=ac:Cross(ab).Unit
        local back=bc.Unit
        local up=bc:Cross(normal).Unit
        local height=math.abs(ab:Dot(up))
        local function wedge(pos,x,y,z,width)
            if width<.02 or height<.02 then return end
            local p=Instance.new("WedgePart")
            p.Name="Far snowfield"
            p.Anchored=true
            p.CanTouch=false
            p.CanCollide=false
            p.CanQuery=false
            p.CastShadow=false
            p.Size=V(.16,height,width+.25)
            p.CFrame=CFrame.fromMatrix(pos,x,y,z)
            p.Material=Enum.Material.SmoothPlastic
            p.Color=tint
            p.Parent=model
        end
        wedge((a+b)*.5,normal,up,back,math.abs(ab:Dot(back)))
        wedge((a+c)*.5,-normal,up,-back,math.abs(ac:Dot(back)))
    end
    local function horizon()
        local count=mobile and 72 or 112
        local a,b
        for i=0,count do
            local t=i*math.pi*2/count
            local x,z=math.cos(t),math.sin(t)
            local mass=math.noise(2*x,2*z,.75)
            local ridge=math.noise(6*x,6*z,1.3)
            local radius=1190+120*mass+65*ridge
            local h=101+231*mass+96*ridge+32*math.noise(13*x,13*z,2.1)
            local crown=origin+V(x*radius,h,z*radius)
            local foot=origin+V(x*(radius-286)-z*85,-340,z*(radius-286)+x*85)
            if a then
                local sun=math.clamp(.52+(crown.Y-a.Y)/122+.18*x,0,1)
                face(a,b,crown,rgb(158,184,212):Lerp(rgb(231,241,250),sun))
                face(crown,b,foot,rgb(137,163,193):Lerp(rgb(198,218,238),sun))
            end
            a,b=crown,foot
        end
    end
    local function build()
        model=Instance.new("Model")
        model.Name="Kedar Dome • cloud inversion"
        horizon()
        local rng=Random.new(2077)
        bank(0,-307,0,2048,154,2048,rgb(195,214,232),0)
        for j=1,3 do
            local count=(mobile and 9 or 14)*j
            for i=1,count do
                local t=i*math.pi*2/count+j
                local r=287*j+rng:NextNumber(-55,55)
                local x,z=r*math.cos(t),r*math.sin(t)
                local h=-215+31*math.noise(x/332,z/332,.4)+rng:NextNumber(-11,12)
                local w=rng:NextNumber(345,536)
                local tint=rgb(203,222,238):Lerp(rgb(243,247,252),rng:NextNumber())
                bank(x,h,z,w,rng:NextNumber(54,100),w*.81,tint,.06)
                if i%2==0 then
                    bank(x,h+26,z,w*.85,75,w*.52,rgb(239,246,251),.44,t)
                end
            end
        end
        -- Billboards soften the top of each bank without a particle burst.
        for i=1,(mobile and 22 or 44) do
            local theta=i*2.39996
            local r=rng:NextNumber(254,823)
            local p=part("Spindrift",C(origin+V(math.cos(theta)*r,-162,math.sin(theta)*r)),V(1,1,1),rgb(255,255,255))
            p.Transparency=1
            local gui=Instance.new("BillboardGui",p)
            gui.Size=UDim2.fromScale(270,130)
            gui.LightInfluence=.42
            local image=Instance.new("ImageLabel",gui)
            image.Size=UDim2.fromScale(1,1)
            image.BackgroundTransparency=1
            image.Image="rbxasset://textures/particles/smoke_main.dds"
            image.ImageTransparency=.34
        end
    end
    local elapsed=0
    run.Heartbeat:Connect(function(dt)
        elapsed=elapsed+dt
        if elapsed<.15 then return end
        elapsed=0
        origin=origin or workspace:GetAttribute("DomeCrown")
        local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        local above=origin and root and player:GetAttribute("lake")==1 and root.Position.Y>origin.Y-126
        if not above then
            if model then model.Parent=nil end
            return
        end
        if not model then build() end
        if not model.Parent then model.Parent=workspace end
        local now=os.clock()*.054
        for _,row in ipairs(layers) do
            row[1].CFrame=C(row[2]+V(23*math.sin(now+row[3]),3*math.sin(now*.7+row[3]),9*math.cos(now)))
        end
    end)
end
