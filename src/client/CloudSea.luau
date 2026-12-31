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
return function(player)
    local run=game:GetService("RunService")
    local mobile=game:GetService("UserInputService").TouchEnabled
    local model,origin
    local layers={}
    -- Face the temple after the stamp, keeping first-person zoom intact.
    player:GetAttributeChangedSignal("SummitView"):Connect(function()
        local temple=workspace:GetAttribute("TempleCourt")
        local camera=workspace.CurrentCamera
        local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not temple or not root or not camera or camera.CameraType==Enum.CameraType.Scriptable then return end
        local eye=root.Position+V(0,2,0)
        local direction=(temple-eye).Unit
        local distance=math.clamp((camera.Focus.Position-camera.CFrame.Position).Magnitude,0,28)
        camera.CFrame=CFrame.lookAt(eye-direction*distance,temple)
        if distance<2 or camera.CameraType~=Enum.CameraType.Custom then return end
        -- A brief dolly toward the valley. The regular camera continues
        -- underneath, so a fall or a respawn never inherits Scriptable mode.
        local started=os.clock()
        local home=root.Position
        local id="YatraSummitReveal"
        local input=game:GetService("UserInputService")
        local interrupted=false
        local connection=input.InputBegan:Connect(function() interrupted=true end)
        local motion=input.InputChanged:Connect(function(change)
            if change.UserInputType==Enum.UserInputType.MouseWheel
                or change.UserInputType==Enum.UserInputType.Touch then interrupted=true end
        end)
        run:UnbindFromRenderStep(id)
        run:BindToRenderStep(id,Enum.RenderPriority.Camera.Value+1,function()
            local t=(os.clock()-started)/3
            if interrupted or t>=1 or not root.Parent or workspace.CurrentCamera~=camera
                or camera.CameraType~=Enum.CameraType.Custom or player:GetAttribute("FallUntil")
                or (root.Position-home).Magnitude>1.8 then
                connection:Disconnect()
                motion:Disconnect()
                run:UnbindFromRenderStep(id)
                return
            end
            local pulse=math.sin(math.pi*t)^2
            local pos=eye-direction*(distance+5*pulse)+V(0,3*pulse,0)
            camera.CFrame=camera.CFrame:Lerp(CFrame.lookAt(pos,temple),pulse)
        end)
    end)
    local function build()
        model=Instance.new("Model")
        model.Name="Kedar inversion"
        local total=({22,36,52})[player:GetAttribute("YatraDetail")] or (mobile and 22 or 36)
        local temple=workspace:GetAttribute("TempleCourt")
        local bank=temple and (mobile and 10 or 18) or 0
        for i=1,total+bank do
            local angle=2.39996*i
            -- Two uneven banks of mist leave the upper ridge clear for photos.
            local r=320+1380*math.sqrt((i-.5)/total)
            local pos=origin+V(r*math.cos(angle),-246+39*math.sin(5*i)-.073*r,r*math.sin(angle))
            local low=i>total
            if low then
                -- A low inversion across the temple bowl. Leave the flanking
                -- ridges and the foreground approach visible above the clouds.
                local t=.72+.26*((i-total)/bank)
                pos=origin:Lerp(temple,t)+V(460*math.cos(angle),32*math.sin(angle),185*math.sin(angle))
            end
            local anchor=scenery(Instance.new("Part"))
            anchor.Transparency=1
            anchor.Size=V(1,1,1)
            anchor.CFrame=C(pos)
            anchor.Parent=model
            local gui=Instance.new("BillboardGui",anchor)
            local width=(mobile and 870 or 730)+160*math.sin(i)
            gui.Size=UDim2.fromScale(low and 1450 or width,low and 560 or 285+55*math.cos(i))
            gui.LightInfluence=.58
            local image=Instance.new("ImageLabel",gui)
            image.Size=UDim2.fromScale(1,1)
            image.BackgroundTransparency=1
            image.Image="rbxasset://textures/particles/smoke_main.dds"
            image.ImageColor3=rgb(225,236,247)
            image.ImageTransparency=low and .08 or .26+.13*math.sin(i*1.6)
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
