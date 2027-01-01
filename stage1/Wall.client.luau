local Players=game:GetService("Players")
local Store=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local Input=game:GetService("UserInputService")
local me=Players.LocalPlayer
local R=require(Store:WaitForChild("SoloWallRules"))
local remote=Store:WaitForChild("SoloWallInput",20)
if not remote then warn("[SoloWall] Server unavailable") return end
local function time() return workspace:GetServerTimeNow() end
local rgb=Color3.fromRGB
local ink,white,red=rgb(31,35,41),rgb(242,243,245),rgb(249,120,106)
local colors={rock=rgb(155,194,168),ice=rgb(144,197,222),edge=rgb(247,193,97),ledge=rgb(204,208,212)}
local V=Vector3.new
local gui=Instance.new("ScreenGui")
gui.Name="SoloWallControls"
gui.ResetOnSpawn=false
gui.Parent=me:WaitForChild("PlayerGui")
local function widget(parent,name,x,y,w,h,button)
    local a=Instance.new(button and "TextButton" or "TextLabel")
    a.Name=name
    a.AnchorPoint=Vector2.new(.5,.5)
    a.Position=UDim2.fromScale(x,y)
    a.Size=UDim2.fromScale(w,h)
    a.BackgroundColor3=ink
    a.BorderSizePixel=0
    a.TextColor3=white
    a.TextScaled=true
    a.Font=Enum.Font.GothamBold
    a.Text=""
    local size=Instance.new("UITextSizeConstraint")
    size.MaxTextSize=19
    size.MinTextSize=10
    size.Parent=a
    local corner=Instance.new("UICorner")
    corner.CornerRadius=UDim.new(0,7)
    corner.Parent=a
    a.Parent=parent
    return a
end
local function panel(anchor,height,maxHeight)
    local a=Instance.new("Frame")
    a.AnchorPoint=Vector2.new(.5,anchor)
    a.Position=UDim2.new(.5,0,anchor,anchor==0 and 5 or -5)
    a.Size=UDim2.new(.96,0,height,0)
    a.BackgroundTransparency=1
    local limit=Instance.new("UISizeConstraint")
    limit.MaxSize=Vector2.new(560,maxHeight)
    limit.Parent=a
    a.Parent=gui
    return a
end
local top=panel(0,.24,100)
local status=widget(top,"Progress",.5,.24,1,.45,false)
local grip=widget(top,"Grip",.5,.73,1,.47,false)
local bottom=panel(1,.35,150)
local notice=widget(bottom,"Notice",.5,.12,1,.23,false)
local btn={}
for i=1,3 do btn[i]=widget(bottom,"Hold"..i,(i-.5)/3,.49,.32,.47,true) end
local rest=widget(bottom,"Rest",.5,.87,1,.25,true)
local st,pending,pendingAt=nil,false,0
local message,untilMessage="",0
local function send(key)
    if not st or pending then return end
    if key=="rest" and st.grip==100 then return end
    if key~="restart" and (st.done or st.finishing or st.restGain>0 or time()<st.ready) then return end
    if key=="restart" and not st.done then return end
    pending,pendingAt=true,time()
    notice.Text=key=="rest" and "Resting..." or "Reaching..."
    remote:FireServer(key,st.run,st.rev)
end
for i,b in ipairs(btn) do
    b.Activated:Connect(function() send(i) end)
end
rest.Activated:Connect(function() send(st and st.done and "restart" or "rest") end)
Input.InputBegan:Connect(function(i,used)
    if used then return end
    local keys={[Enum.KeyCode.A]=1,[Enum.KeyCode.W]=2,[Enum.KeyCode.D]=3,
        [Enum.KeyCode.Space]="rest"}
    if keys[i.KeyCode] then send(keys[i.KeyCode]) end
end)
local model=Instance.new("Folder")
model.Name="SoloWallLocal"
model.Parent=workspace
local function part(size,pos,color)
    local p=Instance.new("Part")
    p.Anchored=true
    p.CanCollide=false
    p.CanTouch=false
    p.CanQuery=false
    p.CastShadow=false
    p.Size=size
    p.Position=pos
    p.Color=color
    p.Material=Enum.Material.SmoothPlastic
    p.Parent=model
    return p
end
part(V(20,R.rows*4.6+12,3),V(0,(R.rows*4.6+12)/2,-1.5),rgb(107,111,116))
local holds={}
for row=1,R.rows do
    holds[row]={}
    for lane=1,3 do
        holds[row][lane]=part(V(2.6,.7,1.5),V((lane-2)*4.5,4.5+row*4.6,.75),colors.ledge)
    end
end
local function draw()
    for row,lanes in ipairs(holds) do
        for i,p in ipairs(lanes) do
            local kind=R.hold(st.seed,row,i)
            local nextHold=row==st.row+1
            p.Color=nextHold and colors[kind] or rgb(151,154,159)
            p.Size=kind=="ledge" and V(4.4,.8,3) or V(kind=="edge" and 1.5 or 2.6,.75,1.5)
            -- Keep the course visible; only the next row carries decision colors.
            p.Transparency=0
        end
    end
end
remote.OnClientEvent:Connect(function(data)
    st=data
    pending=false
    if data.kind=="fall" then
        message="SLIP • needed "..data.detail.." grip"
        untilMessage=time()+R.recovery
    elseif data.kind=="rest" then
        message="Resting..."
        untilMessage=time()+R.restTime
    elseif data.kind=="new" then
        message=""
        untilMessage=0
    end
    draw()
    print("[SoloWall Client]",data.kind,data.run,data.row,data.grip)
end)
local cameraY,nextUI=7,0
Run:BindToRenderStep("SoloWallCam",Enum.RenderPriority.Camera.Value+1,function(dt)
    local t=time()
    local cam=workspace.CurrentCamera
    local root=me.Character and me.Character:FindFirstChild("HumanoidRootPart")
    if cam and root then
        local goal=root.Position.Y+2
        cameraY=math.abs(cameraY-goal)>32 and goal or cameraY+(goal-cameraY)*(1-math.exp(-12*dt))
        cam.CameraType=Enum.CameraType.Scriptable
        cam.FieldOfView=54
        local distance=math.max(25,16*cam.ViewportSize.Y/math.max(1,cam.ViewportSize.X))
        cam.CFrame=CFrame.new(0,cameraY,distance+3)
        cam.Focus=CFrame.new(0,cameraY,0)
    end
    if t<nextUI then return end
    nextUI=t+.08
    if not st then
        status.Text="Connecting"
        if t-pendingAt>1 then pendingAt=t remote:FireServer("hello") end
        return
    end
    if pending and t-pendingAt>1.5 then
        pendingAt=t
        remote:FireServer("hello")
    end
    local wait=math.max(0,st.ready-t)
    local busy=pending or wait>0 or st.restGain>0 or st.finishing
    local elapsed=st.started and math.max(0,t-st.started) or 0
    if st.done then
        status.Text="Finished • "..string.format("%.1fs",st.ready-st.started)
    else
        status.Text=string.format("%02d / %02d    •    %.0fs",st.row,R.rows,elapsed)
    end
    grip.Text="GRIP "..st.grip.." / 100"
    grip.BackgroundColor3=st.grip<30 and rgb(118,49,44) or ink
    for i,b in ipairs(btn) do
        local kind,cost,duration=R.option(st,i)
        b.Visible=not st.done
        b.Text=string.format("%s\n-%d grip • %.1fs",string.upper(kind),cost,duration)
        b.BackgroundColor3=cost>st.grip and red or colors[kind]
        b.TextColor3=ink
        b.AutoButtonColor=not busy
        b.BackgroundTransparency=busy and .4 or 0
    end
    rest.Text=st.done and "Restart" or "Rest  +43 grip (1.8s)"
    rest.AutoButtonColor=not busy
    if st.done then notice.Text="Run complete"
    elseif t<untilMessage then notice.Text=message
    elseif pending then notice.Text="Reaching..."
    elseif busy then notice.Text="Moving  "..string.format("%.1fs",wait)
    else notice.Text=st.row==0 and "Choose a hold by grip cost and speed" or "Red = too little grip • rest first" end
end)
remote:FireServer("hello")
