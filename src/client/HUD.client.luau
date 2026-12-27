local player=game:GetService("Players").LocalPlayer
local storage=game:GetService("ReplicatedStorage")
local remote=storage:WaitForChild("ToggleSprint")
local actions=storage:WaitForChild("YatraBag")
local input=game:GetService("UserInputService")
local run=game:GetService("RunService")
local tween=game:GetService("TweenService")
local rgb,xy=Color3.fromRGB,UDim2.fromOffset
local ink,cream,gold=rgb(17,39,43),rgb(245,237,210),rgb(249,179,73)
local gui=Instance.new("ScreenGui")
gui.Name="YatraHUD"
gui.ResetOnSpawn=false
gui.Parent=player:WaitForChild("PlayerGui")
local function get(k) return player:GetAttribute(k) end
local function widget(parent,kind,name,x,y,w,h,fill,words)
    local p=Instance.new(kind)
    p.Name=name
    p.Size=xy(w,h)
    p.Position=xy(x,y)
    p.BorderSizePixel=0
    p.BackgroundColor3=fill or ink
    p.BackgroundTransparency=fill and .06 or 1
    if fill then Instance.new("UICorner",p).CornerRadius=UDim.new(0,math.min(9,h/2)) end
    if words then
        p.Text=words
        p.TextScaled=true
        p.TextWrapped=true
        p.TextColor3=cream
        p.Font=Enum.Font.GothamBold
        Instance.new("UITextSizeConstraint",p).MaxTextSize=14
    end
    p.Parent=parent
    return p
end
local function label(parent,x,y,w,h,words)
    return widget(parent,"TextLabel","Caption",x,y,w,h,nil,words)
end
local function button(parent,x,y,w,h,text,callback)
    local b=widget(parent,"TextButton",text,x,y,w,h,ink,text)
    b.Activated:Connect(callback)
    return b
end
local function corner(p,x,y,dx,dy)
    p.AnchorPoint=Vector2.new(x,y)
    p.Position=UDim2.new(x,dx,y,dy)
end
local stats=widget(gui,"Frame","Trail meters",0,0,230,122,ink)
local header=label(stats,10,6,210,20,"GAURIKUND")
header.TextColor3=gold
for i,v in ipairs({{"Energy","Stamina",rgb(116,220,164)},{"Food","Food",gold},{"Water","Water",rgb(109,194,226)},{"Weight","Bag",rgb(210,166,122)}}) do
    local y=29+(i-1)*22
    local key=v[1]
    label(stats,5,y,65,18,v[2])
    local track=widget(stats,"Frame",key,74,y+6,90,7,rgb(55,78,80))
    local fill=widget(track,"Frame","Value",0,0,90,7,v[3])
    local value=label(stats,165,y,62,18,"")
    local function update()
        local number=get(key) or 0
        local weight=key=="Weight"
        value.Text=weight and (number.." kg") or (number.."%")
        local width=math.clamp(number/(weight and 4 or 100),0,1)
        fill.BackgroundColor3=(not weight and number<20) and rgb(234,123,87) or v[3]
        tween:Create(fill,TweenInfo.new(.14),{Size=UDim2.fromScale(width,1)}):Play()
    end
    player:GetAttributeChangedSignal(key):Connect(update)
    update()
end
local guide=widget(gui,"Frame","Journey",0,0,286,66,ink)
corner(guide,1,0,-9,6)
local goal=label(guide,7,5,272,20,"KEDARNATH YATRA")
goal.TextColor3=gold
local hint=label(guide,8,27,270,33,"")
local note=widget(gui,"TextLabel","Note",0,0,350,55,ink,"")
corner(note,.5,0,0,82)
local menu=widget(gui,"Frame","Passport & pack",0,0,314,252,ink)
menu.Visible=false
corner(menu,.5,.5,0,0)
local function toggle() menu.Visible=not menu.Visible end
local title=label(menu,12,7,234,35,"DADAJI’S PASSPORT")
title.TextColor3=gold
button(menu,261,5,45,41,"Close",toggle)
local stamps=label(menu,10,47,294,29,"")
local story=label(menu,12,78,290,37,"")
local weight=label(menu,9,117,296,26,"")
weight.TextColor3=gold
local buttons={}
for i,key in ipairs({"Eat","Drink","Danda","Torch"}) do
    local btn=button(menu,10+(i-1)%2*150,148+math.floor((i-1)/2)*50,143,45,key,function()
        actions:FireServer(key)
    end)
    btn.BackgroundColor3=rgb(40,75,76)
    buttons[key]=btn
end
local pack=button(gui,0,0,90,46,"Bag  [B]",toggle)
local sprint=button(gui,0,0,90,46,"Sprint",function() remote:FireServer() end)
local scales={}
for _,item in ipairs({guide,stats,menu,note}) do scales[item]=Instance.new("UIScale",item) end
local function layout()
    local small=gui.AbsoluteSize.Y<510 or gui.AbsoluteSize.X<550
    local touch=input.TouchEnabled
    scales[stats].Scale=small and .74 or 1
    scales[guide].Scale=small and .82 or 1
    scales[note].Scale=math.min(1,math.max(.68,gui.AbsoluteSize.X/380))
    scales[menu].Scale=math.clamp((gui.AbsoluteSize.Y-8)/252,.65,1)
    corner(stats,0,1,8,touch and (small and -128 or -176) or -12)
    corner(sprint,1,0,-9,small and 66 or 78)
    corner(pack,1,0,-104,small and 66 or 78)
    corner(note,.5,0,0,small and 115 or 132)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
layout()
local tags=game:GetService("CollectionService")
local marker=Instance.new("BillboardGui")
marker.Name="Next story stop"
marker.Size=xy(127,24)
marker.StudsOffset=Vector3.new(0,3.25,0)
marker.AlwaysOnTop=true
marker.MaxDistance=86
marker.Parent=player:WaitForChild("PlayerGui")
local tag=widget(marker,"TextLabel","Next stop",0,0,127,24,ink,"")
tag.TextColor3=gold
local function pointToStop()
    local key
    if not get("registered") then key="Register"
    elseif not get("gear") and (get("Km") or 0)<.4 then key="Gear"
    elseif not get("visited") then key="Lookout"
    elseif not get("stamped") then key="Stamp" end
    marker.Adornee=nil
    for _,anchor in ipairs(tags:GetTagged("YatraStop")) do
        if key and anchor:GetAttribute("Destination")==key then
            marker.Adornee=anchor
            tag.Text=({Register="01  •  Register",Gear="02  •  Trek kit",Lookout="Read the note",Stamp="Stamp desk"})[key]
            break
        end
    end
    marker.Enabled=marker.Adornee~=nil and not menu.Visible
end
tags:GetInstanceAddedSignal("YatraStop"):Connect(pointToStop)
tags:GetInstanceRemovedSignal("YatraStop"):Connect(pointToStop)
local function refresh()
    pointToStop()
    header.Text=(get("Altitude") or 1982).." m  •  "..(workspace:GetAttribute("Sky") or "Dawn")
    goal.Text=(get("Goal") or "Jungle Chatti").."   /   "..(get("Km") or 0).." of 17 km"
    hint.Text=get("Hint") or ""
    if hint.Text=="" then hint.Text="Follow the trail to the next gate" end
    sprint.Text=get("Running") and "Walk" or "Sprint"
    pack.Text=input.TouchEnabled and "Bag • Pass" or "Bag  [B]"
    local f,w=get("snacks") or 0,get("bottles") or 0
    stamps.Text=(get("registered") and "✓ Gaurikund" or "○ Gaurikund").."     "..(get("stamped") and "✓ Jungle Chatti" or "○ Jungle Chatti")
    story.Text=get("stamped") and "Dadaji shared his last paratha with a traveller here." or
        (get("visited") and "Dadaji stopped by these falls. I heard them too." or "One page left in Dadaji’s old passport.")
    weight.Text=get("gear") and ((f+w).."/4 slots  •  "..(get("Weight") or 0).."/4 kg"..(get("repaired") and "  •  Seva ✓" or "")) or "Pick up your kit in Gaurikund"
    buttons.Eat.Text="Paratha  ×"..f
    buttons.Drink.Text="Water  ×"..w
    buttons.Danda.Text=get("danda") and "Stow danda" or "Use danda"
    buttons.Torch.Text=get("light") and "Torch off" or "Torch on"
    note.Text=get("Notice") or ""
    note.Visible=note.Text~="" and not menu.Visible
end
for _,key in ipairs({"Altitude","Goal","Hint","Running","Km","snacks","bottles","visited","gear","danda","stamped","registered","repaired","Weight","light","Notice"}) do
    player:GetAttributeChangedSignal(key):Connect(refresh)
end
menu:GetPropertyChangedSignal("Visible"):Connect(refresh)
local feedback=label(menu,12,78,290,37,"")
feedback.TextColor3=gold
local function updateFeedback()
    feedback.Text=get("Notice") or ""
    feedback.Visible=feedback.Text~=""
    story.Visible=not feedback.Visible
end
player:GetAttributeChangedSignal("Notice"):Connect(updateFeedback)
updateFeedback()
workspace:GetAttributeChangedSignal("Sky"):Connect(refresh)
refresh()
local travel
if run:IsStudio() then
    travel=storage:WaitForChild("StudioTravel")
    local admin=widget(gui,"Frame","Studio only",0,0,304,96,ink)
    admin.Visible=false
    corner(admin,1,0,-8,126)
    local open=button(gui,0,0,67,46,"Admin",function() admin.Visible=not admin.Visible end)
    corner(open,1,0,-199,66)
    for i,key in ipairs({"Start","Falls","Next","Back","Top","Rain"}) do
        button(admin,3+(i-1)%3*100,3+math.floor((i-1)/3)*46,97,44,key,function()
            admin.Visible=false
            travel:FireServer(key)
        end)
    end
end
input.InputBegan:Connect(function(key,used)
    if used then return end
    local name=key.KeyCode.Name
    if name=="T" and travel then travel:FireServer("Top")
    elseif name=="LeftShift" then remote:FireServer()
    elseif name=="B" then toggle()
    elseif name=="Q" then actions:FireServer("Danda")
    elseif name=="F" then actions:FireServer("Torch") end
end)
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
