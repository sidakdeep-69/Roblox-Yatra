-- The server owns descent and landing. Only the falling player's view is
-- framed here. Motor poses work with stock R6 and R15 avatars without asset IDs.
local player=game:GetService("Players").LocalPlayer
local run=game:GetService("RunService")
local V,angle=Vector3.new,CFrame.Angles
local stop
local function finish()
    if stop then stop() stop=nil end
end
local function splash(pos)
    local origin=Instance.new("Attachment")
    origin.Parent=workspace.Terrain
    origin.WorldPosition=pos
    local drops=Instance.new("ParticleEmitter")
    drops.Rate=0
    drops.Texture="rbxasset://textures/particles/sparkles_main.dds"
    drops.Color=ColorSequence.new(Color3.fromRGB(150,218,240),Color3.fromRGB(250,255,255))
    drops.SpreadAngle=Vector2.new(62,62)
    drops.Lifetime=NumberRange.new(.32,.68)
    drops.Speed=NumberRange.new(8,19)
    drops.Acceleration=V(0,-45,0)
    drops.Size=NumberSequence.new(.5,.08)
    drops.Parent=origin
    drops:Emit(38)
    game:GetService("Debris"):AddItem(origin,1)
end
local function frameFall()
    finish()
    local deadline=player:GetAttribute("FallUntil")
    if not deadline then return end
    local char=player.Character
    local root=char and char:FindFirstChild("HumanoidRootPart")
    local cam=workspace.CurrentCamera
    if not root or not cam or deadline<workspace:GetServerTimeNow() then return end
    local duration=player:GetAttribute("FallDuration") or 1.5
    local joints={}
    for _,joint in ipairs(char:GetDescendants()) do
        if joint:IsA("Motor6D") then
            local name=joint.Name:gsub(" ","")
            if name=="LeftShoulder" or name=="RightShoulder" or name=="LeftHip" or name=="RightHip" then
                joints[name]=joint
            end
        end
    end
    local previous=cam.CameraType
    local control=previous==Enum.CameraType.Custom
    local start=cam.CFrame.Position-root.Position
    local horizontal=start*V(1,0,1)
    local back=horizontal.Magnitude>.1 and horizontal.Unit or V(0,0,1)
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances={char}
    params.RespectCanCollide=true
    params.IgnoreWater=true
    if control then cam.CameraType=Enum.CameraType.Scriptable end
    local impact=false
    local pose=run.PreSimulation:Connect(function()
        local t=math.clamp(1-(deadline-workspace:GetServerTimeNow())/duration,0,1)
        local reach=math.min(1,t*6)*(1-t^5)
        for name,joint in pairs(joints) do
            local sign=name:sub(1,1)=="L" and -1 or 1
            local swing=math.sin(t*14)*sign
            if name:find("Shoulder") then
                joint.Transform=angle(.4*swing*reach,0,sign*(1.83+.35*swing)*reach)
            else
                joint.Transform=angle(.65*swing*reach,0,sign*.2*reach)
            end
        end
    end)
    local view
    stop=function()
        view:Disconnect()
        pose:Disconnect()
        for _,joint in pairs(joints) do
            if joint.Parent then joint.Transform=CFrame.identity end
        end
        if control and cam.CameraType==Enum.CameraType.Scriptable then cam.CameraType=previous end
    end
    view=run.RenderStepped:Connect(function()
        local remaining=deadline-workspace:GetServerTimeNow()
        if not root.Parent or workspace.CurrentCamera~=cam or remaining<-.32 then finish() return end
        local pos=root.Position
        if remaining<=0 and not impact then
            impact=true
            if player:GetAttribute("FallSurface")=="Water" then splash(pos) end
        end
        if not control or cam.CameraType~=Enum.CameraType.Scriptable then return end
        local t=math.clamp(1-remaining/duration,0,1)
        local offset=start:Lerp(back*11+V(0,8,0),math.min(t*4,1))
        local hit=workspace:Raycast(pos,offset,params)
        if hit then offset=offset.Unit*math.max(.4,hit.Distance-.5) end
        if offset.Magnitude>.05 then
            cam.CFrame=CFrame.lookAt(pos+offset,pos)
            cam.Focus=CFrame.new(pos)
        end
    end)
end
player.CharacterRemoving:Connect(finish)
player:GetAttributeChangedSignal("FallUntil"):Connect(frameFall)
frameFall()
