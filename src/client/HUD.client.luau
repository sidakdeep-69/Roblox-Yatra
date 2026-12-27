local player=game:GetService("Players").LocalPlayer
local remote=game:GetService("ReplicatedStorage"):WaitForChild("ToggleSprint")
local gui=Instance.new("ScreenGui")
gui.Name="YatraHUD"
gui.ResetOnSpawn=false
gui.Parent=player:WaitForChild("PlayerGui")
local function panel(kind,width,x)
    local item=Instance.new(kind)
    item.Size=UDim2.new(0,width,0,46)
    item.Position=UDim2.new(1,x,0,8)
    item.BackgroundColor3=Color3.fromRGB(20,33,39)
    item.BackgroundTransparency=.17
    item.TextColor3=Color3.fromRGB(255,218,159)
    item.TextScaled=true
    item.Font=Enum.Font.GothamBold
    item.Parent=gui
    Instance.new("UICorner",item)
    Instance.new("UITextSizeConstraint",item).MaxTextSize=14
    return item
end
local info=panel("TextLabel",212,-222)
local sprint=panel("TextButton",88,-98)
sprint.Position=UDim2.new(1,-98,0,60)
local bar=Instance.new("Frame",info)
bar.BorderSizePixel=0
bar.BackgroundColor3=Color3.fromRGB(251,173,64)
bar.Position=UDim2.new(0,0,1,-3)
local function refresh()
    local energy=player:GetAttribute("Energy") or 100
    bar.Size=UDim2.new(energy/100,0,0,3)
    local d=player:GetAttribute("Km") or 0
    info.Text=(player:GetAttribute("Goal") or "YATRA").."  •  "..d.."/17 km".."\n"..(workspace:GetAttribute("Sky") or "Dawn").."   /   Stamina  "..(player:GetAttribute("Energy") or 100).."%"
    sprint.Text=player:GetAttribute("Running") and "Walk" or "Sprint"
end
for _,key in ipairs({"Goal","Energy","Running","Km"}) do
    player:GetAttributeChangedSignal(key):Connect(refresh)
end
workspace:GetAttributeChangedSignal("Sky"):Connect(refresh)
refresh()
sprint.Activated:Connect(function() remote:FireServer() end)
game:GetService("UserInputService").InputBegan:Connect(function(input,used)
    if not used and input.KeyCode==Enum.KeyCode.LeftShift then remote:FireServer() end
end)
local note=panel("TextLabel",258,-268)
note.Position=UDim2.new(1,-268,0,112)
local function notice()
    note.Text=player:GetAttribute("Notice") or ""
    note.Visible=note.Text~=""
end
player:GetAttributeChangedSignal("Notice"):Connect(notice)
notice()
local run=game:GetService("RunService")
if run:IsStudio() then
    local travel=game:GetService("ReplicatedStorage"):WaitForChild("StudioTravel")
    local buttons={}
    local toggle=panel("TextButton",82,-186)
    toggle.Text="Admin"
    toggle.Position=UDim2.new(1,-186,0,60)
    for i,key in ipairs({"Start","Back","Next","Top","Rain"}) do
        local button=panel("TextButton",58,-62*i)
        button.Position=UDim2.new(1,-62*i,0,164)
        button.Text=key
        button.Visible=false
        button.Activated:Connect(function() travel:FireServer(key) end)
        table.insert(buttons,button)
    end
    toggle.Activated:Connect(function()
        for _,button in ipairs(buttons) do button.Visible=not button.Visible end
    end)
    game:GetService("UserInputService").InputBegan:Connect(function(input,used)
        if not used and input.KeyCode==Enum.KeyCode.T then travel:FireServer("Top") end
    end)
end
local thunder=Instance.new("Sound",game:GetService("SoundService"))
thunder.SoundId="rbxassetid://9120017499"
thunder.Volume=.23
local drops={}
local rng=Random.new()
for j=1,82 do
    local p=Instance.new("Part")
    p.Anchored=true
    p.CanCollide=false
    p.CanQuery=false
    p.CanTouch=false
    p.CastShadow=false
    p.Size=Vector3.new(.045,1.45,.045)
    p.Transparency=.46
    p.Color=Color3.fromRGB(186,213,243)
    drops[j]={p,rng:NextNumber(-24,24),rng:NextNumber(0,38),rng:NextNumber(-24,24)}
end
local raining=false
local function sky()
    raining=workspace:GetAttribute("Sky")=="Thunderstorm"
    for _,d in ipairs(drops) do d[1].Parent=raining and workspace or nil end
    if raining then thunder:Play() end
end
workspace:GetAttributeChangedSignal("Sky"):Connect(sky)
sky()
run.RenderStepped:Connect(function(dt)
    if not raining or not workspace.CurrentCamera then return end
    local pos=workspace.CurrentCamera.CFrame.Position
    for _,d in ipairs(drops) do
        d[3]=(d[3]-dt*61)%38
        d[1].CFrame=CFrame.new(pos+Vector3.new(d[2]-.12*d[3],d[3]-19,d[4]))*CFrame.Angles(0,0,.12)
    end
end)
