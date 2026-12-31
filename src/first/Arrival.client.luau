-- ReplicatedFirst: draw the dawn scene without waiting on streamed or uploaded art.
local player=game:GetService("Players").LocalPlayer
if not player then return end
local parent=player:WaitForChild("PlayerGui",10)
if not parent then return end
local storage=game:GetService("ReplicatedStorage")
local tweens=game:GetService("TweenService")
local rgb,scale,offset=Color3.fromRGB,UDim2.fromScale,UDim2.fromOffset
local center=Vector2.new(.5,.5)
local gold,cream,ink=rgb(255,194,90),rgb(255,245,220),rgb(12,28,43)
local gui=Instance.new("ScreenGui")
gui.Name="YatraArrival"
gui.ResetOnSpawn=false
gui.IgnoreGuiInset=true
gui.DisplayOrder=70
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
local function rect(container,name,x,y,w,h,color)
    local f=Instance.new("Frame")
    f.Name=name
    f.AnchorPoint=center
    f.Position=scale(x,y)
    f.Size=scale(w,h)
    f.BorderSizePixel=0
    f.BackgroundColor3=color
    f.Parent=container
    return f
end
local function gradient(node,colors,angle)
    local g=Instance.new("UIGradient")
    g.Color=ColorSequence.new(colors)
    g.Rotation=angle
    g.Parent=node
end
local function text(node,name,y,width,height,size,color,font,content)
    local t=Instance.new("TextLabel")
    t.Name=name
    t.AnchorPoint=center
    t.Position=scale(.5,y)
    t.Size=scale(width,height)
    t.BackgroundTransparency=1
    t.TextColor3=color
    t.Font=font
    t.Text=content
    t.TextScaled=true
    t.TextWrapped=true
    Instance.new("UITextSizeConstraint",t).MaxTextSize=size
    t.Parent=node
    return t
end
local function move(object,duration,props)
    tweens:Create(object,TweenInfo.new(duration,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),props):Play()
end
local function check()
    if not game:IsLoaded() then return 0 end
    local spine=storage:FindFirstChild("YatraSpine")
    if not spine or not spine:GetAttribute("P144") then return 1 end
    local char=player.Character
    local root=char and char:FindFirstChild("HumanoidRootPart")
    if not root then return 2 end
    if player:GetAttribute("Health")==nil or not parent:FindFirstChild("YatraHUD") then return 3 end
    if root.Anchored or player:GetAttribute("MountainLoading") then return 4 end
    local ray=RaycastParams.new()
    ray.FilterDescendantsInstances={char}
    ray.RespectCanCollide=true
    ray.IgnoreWater=true
    if not workspace:Raycast(root.Position,Vector3.new(0,-15,0),ray) then return 4 end
    return 5
end
local stages={"Joining the expedition","Preparing the valley","Finding your camp","Opening your passport","Checking the trail","Trail ready"}
local tips={
    "Register at the left desk in Gaurikund, then collect your pack.",
    "Walk to conserve stamina. Save your sprint for flat stretches.",
    "Look for striped posts along the trail to earn extra coins.",
    "Open your passport to save a photo on each page for this session.",
    "On the final ridge, clip to a gold anchor before the gust hits."
}
local function flyIn()
    local cam=workspace.CurrentCamera
    local char=player.Character
    local root=char and char:FindFirstChild("HumanoidRootPart")
    if not root or not cam or cam.CameraType==Enum.CameraType.Scriptable or player:GetAttribute("registered") or player:GetAttribute("FallUntil") then return end
    local origin=root.Position
    if (origin-storage.YatraSpine:GetAttribute("P0")).Magnitude>160 then return end
    local original,mode=cam.CFrame,cam.CameraType
    local skip=Instance.new("TextButton")
    skip.Size=offset(122,44)
    skip.AnchorPoint=Vector2.new(1,1)
    skip.Position=scale(.96,.89)
    skip.Text="Skip intro  ›"
    skip.Font=Enum.Font.FredokaOne
    skip.TextSize=18
    skip.TextColor3=ink
    skip.BackgroundColor3=gold
    skip.ZIndex=10
    Instance.new("UICorner",skip)
    skip.Parent=gui
    local cancel=false
    skip.Activated:Connect(function() cancel=true end)
    local params=RaycastParams.new()
    params.FilterDescendantsInstances={char}
    params.RespectCanCollide=true
    local ok,err=pcall(function()
        cam.CameraType=Enum.CameraType.Scriptable
        local start=time()
        while not cancel and cam==workspace.CurrentCamera and cam.CameraType==Enum.CameraType.Scriptable do
            if player.Character~=char or not root.Parent or player:GetAttribute("FallUntil") or (origin-root.Position).Magnitude>2 then break end
            local u=math.min(1,(time()-start)/4.8)
            local t=u*u*(3-2*u)
            local aim=origin+Vector3.new(0,1,-38*(1-t))
            local eye=origin+Vector3.new(-30*(1-t),6+45*(1-t),13+45*(1-t))
            local ray=workspace:Raycast(origin,eye-origin,params)
            if ray then eye=ray.Position+(origin-eye).Unit*1.5 end
            cam.CFrame=CFrame.lookAt(eye,aim):Lerp(original,math.clamp((u-.75)*4,0,1))
            if u==1 then break end
            game:GetService("RunService").RenderStepped:Wait()
        end
    end)
    if cam==workspace.CurrentCamera and cam.CameraType==Enum.CameraType.Scriptable and not player:GetAttribute("FallUntil") then
        cam.CFrame=original
        cam.CameraType=mode
    end
    skip:Destroy()
    if not ok then warn("[Yatra intro]",err) end
end
local function show()
    local sky=rect(gui,"First light",.5,.5,1,1,Color3.new(1,1,1))
    local key=ColorSequenceKeypoint.new
    gradient(sky,{key(0,rgb(13,34,58)),key(.25,rgb(51,85,111)),key(.44,rgb(231,143,106)),
        key(.57,rgb(255,213,137)),key(.82,ink),key(1,ink)},90)
    local sun=rect(sky,"Dawn",.69,.46,1,.145,cream)
    local aspect=Instance.new("UIAspectRatioConstraint",sun)
    aspect.DominantAxis=Enum.DominantAxis.Height
    Instance.new("UICorner",sun).CornerRadius=UDim.new(1,0)
    for i=1,3 do
        local halo=rect(sun,"Glow",.5,.5,1+i*.32,1+i*.32,gold)
        halo.BackgroundTransparency=.89+i*.023
        Instance.new("UICorner",halo).CornerRadius=UDim.new(1,0)
    end
    move(sun,11,{Position=scale(.69,.395)})
    local cloud=rect(sky,"Mist",.45,.5,1,1,cream)
    cloud.BackgroundTransparency=1
    for i=1,7 do
        local w=.055+(i%4)*.042
        local c=rect(cloud,"Cirrus",i*.157,.324+(i*13%9)*.017,w,.003+i%3*.002,cream)
        c.BackgroundTransparency=.72
        Instance.new("UICorner",c).CornerRadius=UDim.new(1,0)
    end
    move(cloud,18,{Position=scale(.56,.5)})
    -- Square tiles are scaled isotropically so the ridge profiles survive rotation.
    local mountains=rect(sky,"Mandakini",.5,.5,0,0,ink)
    mountains.BackgroundTransparency=1
    local camera=Instance.new("UIScale",mountains)
    local function resize()
        local size=sky.AbsoluteSize
        camera.Scale=math.max(1/720,size.Y/720,size.X/2180)
    end
    sky:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
    resize()
    local function peak(layer,x,y,r,lit,dark)
        local f=rect(layer,"Ridge",0,0,0,0,Color3.new(1,1,1))
        f.Position=offset(x,y+r)
        f.Size=offset(r*math.sqrt(2),r*math.sqrt(2))
        f.Rotation=45
        gradient(f,{key(0,lit),key(.498,lit),key(.502,dark),key(1,dark)},315)
    end
    for row=1,3 do
        local layer=rect(mountains,"Range",0,0,0,0,ink)
        layer.BackgroundTransparency=1
        local light=({rgb(241,181,144),rgb(73,99,130),rgb(27,52,74)})[row]
        local shade=({rgb(147,130,143),rgb(44,68,98),rgb(17,39,61)})[row]
        for i=-6,6 do
            local x=i*198+math.sin(i*17+row*4)*43
            local y=-105+row*58+math.cos(i*7.83+row*3)*36
            if row==2 and i==0 then x,y=-69,-86 end
            if row<3 then
                peak(layer,x,y,135,cream,rgb(169,198,215))
                peak(layer,x-13,y+42,74,light,shade)
            end
            peak(layer,x,y+(row==3 and 0 or 55),322,light,shade)
        end
        move(layer,16,{Position=offset(-row*17,0)})
    end
    local foot=rect(sky,"Valley",.5,.82,1,.36,ink)
    local veil=Instance.new("UIGradient",foot)
    veil.Rotation=90
    veil.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.38,0),NumberSequenceKeypoint.new(1,0)})
    text(sky,"Title",.166,.81,.125,100,cream,Enum.Font.GothamBlack,"Y A T R A")
    text(sky,"Destination",.261,.81,.044,23,gold,Enum.Font.GothamBold,"KEDARNATH EXPEDITION")
    local status=text(sky,"Status",.762,.84,.055,22,cream,Enum.Font.GothamBold,stages[1])
    local bar=rect(sky,"Readiness",.5,.823,.74,.008,rgb(58,81,91))
    Instance.new("UISizeConstraint",bar).MaxSize=Vector2.new(580,7)
    local fill=rect(bar,"Completed",0,.5,0,1,gold)
    fill.AnchorPoint=Vector2.new(0,.5)
    local tip=text(sky,"Guide",.9,.86,.092,17,rgb(203,220,228),Enum.Font.GothamMedium,tips[1])
    gui.Parent=parent
    game:GetService("ReplicatedFirst"):RemoveDefaultLoadingScreen()
    local start=time()
    local previous=-1
    local stable
    repeat
        local elapsed=time()-start
        local stage=check()
        if stage==5 then stable=stable or elapsed else stable=nil end
        if previous~=stage then
            previous=stage
            status.Text=stages[stage+1]
            move(fill,.23,{Size=scale(stage/5,1)})
        end
        tip.Text=tips[math.floor(elapsed/5)%#tips+1]
        if stable and elapsed-stable>.25 then break end
        if elapsed>30 then
            warn("[Yatra] Join still pending at "..stages[stage+1])
            status.Text="Still connecting"
            tip.Text="If the trail stays empty, leave and rejoin."
            task.wait(2)
            break
        end
        task.wait(.12)
    until not gui.Parent
    local curtain=rect(gui,"Fade",.5,.5,1,1,ink)
    curtain.BackgroundTransparency=1
    curtain.ZIndex=5
    move(curtain,.25,{BackgroundTransparency=0})
    task.wait(.27)
    sky:Destroy()
    move(curtain,.42,{BackgroundTransparency=1})
    if stable and check()==5 then flyIn() end
    task.wait(.45)
end
player:SetAttribute("YatraArriving",true)
local ok,reason=pcall(show)
gui:Destroy()
player:SetAttribute("YatraArriving",false)
if not ok then warn("[Yatra] Loading screen closed",reason) end

