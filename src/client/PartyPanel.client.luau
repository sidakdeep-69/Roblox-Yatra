local Players=game:GetService("Players")
local me=Players.LocalPlayer
local remote=game:GetService("ReplicatedStorage"):WaitForChild("YatraParty")
local gui=Instance.new("ScreenGui")
gui.Name="YatraParty"
gui.ResetOnSpawn=false
gui.DisplayOrder=6
gui.Parent=me:WaitForChild("PlayerGui")
local rgb=Color3.fromRGB
local dark,teal,gold=rgb(31,34,66),rgb(46,109,151),rgb(255,201,106)
local xy=UDim2.fromOffset
local function make(parent,class,x,y,w,h,color)
    local o=Instance.new(class)
    o.Size=xy(w,h)
    o.Position=xy(x,y)
    o.BackgroundColor3=color or dark
    o.BorderSizePixel=0
    o.Parent=parent
    Instance.new("UICorner",o).CornerRadius=UDim.new(0,13)
    return o
end
local function text(parent,str,x,y,w,h,fn)
    local o=make(parent,fn and "TextButton" or "TextLabel",x,y,w,h,fn and teal or dark)
    o.Text=str
    o.TextColor3=fn and Color3.new(1,1,1) or gold
    o.TextScaled=true
    Instance.new("UITextSizeConstraint",o).MaxTextSize=15
    o.TextWrapped=true
    o.Font=Enum.Font.FredokaOne
    if fn then o.Activated:Connect(fn) end
    return o
end
local panel=make(gui,"Frame",0,0,370,408)
panel.AnchorPoint=Vector2.new(.5,.5)
panel.Position=UDim2.fromScale(.5,.5)
panel.Visible=false
local scale=Instance.new("UIScale",panel)
local group,markers={},{}
local invite,selected,render
local toggle=text(gui,"Party",9,0,76,42,function()
    panel.Visible=not panel.Visible
    if panel.Visible then render() end
end)
local function resize()
    local size=gui.AbsoluteSize
    scale.Scale=math.min(1,(size.X-10)/370,(size.Y-10)/408)
    toggle.Position=xy(8,size.X<590 and 117 or size.X<1140 and 10 or 70)
    toggle.Size=xy(math.clamp(size.X-306,56,76),42)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()
local title=text(panel,"",8,4,279,42)
title.BackgroundColor3,title.TextColor3,title.Font=gold,dark,Enum.Font.GothamBlack
text(panel,"Close",290,5,72,40,function() panel.Visible=false end)
local list=make(panel,"ScrollingFrame",9,52,352,294)
list.ScrollBarThickness=5
local note=text(panel,"",9,350,352,52)
local function send(key,q) remote:FireServer(key,q) end
local function row(str,fn)
    local y=list.CanvasSize.Y.Offset
    local o=text(list,str,0,y,342,45,fn)
    list.CanvasSize=xy(0,y+50)
    return o
end
local lastInvite=-30
local function inviteFriends()
    if os.clock()-lastInvite<5 then return end
    lastInvite=os.clock()
    local ok,opened=pcall(function()
        local social=game:GetService("SocialService")
        if not social:CanSendGameInviteAsync(me) or not panel.Visible then return false end
        social:PromptGameInvite(me)
        return true
    end)
    if not ok or not opened then note.Text="Friend invites unavailable. Invite players here instead." end
end
local stats,bars={},{}
render=function()
    list:ClearAllChildren()
    stats,bars={},{}
    list.CanvasSize=xy(0,0)
    list.CanvasPosition=Vector2.zero
    title.Text="YATRA   /   Party   "..math.max(1,#group).." of 4"
    if invite and #group==0 then
        local q=invite
        row("Join @"..q.Name,function() invite=nil send("Accept",q) render() end)
        row("Decline",function() invite=nil send("Decline") render() end)
    end
    if selected and table.find(group,selected) then
        local q=selected
        row("‹  Back    /    @"..q.Name,function() selected=nil render() end)
        row("Use one supply on a nearby teammate")
        for _,key in ipairs({"Food","Water","Medicine","Oxygen"}) do
            row(key=="Oxygen" and "Share up to 15% oxygen" or "Give "..key,function() send(key,q) end)
        end
        row("Gift hot meal • 35 coins",function() send("Meal",q) end)
        if group[1]==me then row("Remove from party",function() send("Remove",q) end) end
        return
    end
    if #group>0 then
        for _,q in ipairs(group) do
            if q~=me then
                stats[q]=row("@"..q.Name,function() selected=q render() end)
                local track=make(stats[q],"Frame",10,37,322,4,dark)
                bars[q]=make(track,"Frame",0,0,322,4,rgb(107,222,172))
            end
        end
        if group[1]==me then row("Disband party",function() send("Disband") end) end
        row("Leave party",function() send("Leave") end)
    end
    row("Cross a gate together for +40 coins daily. Share warmth and earn +30 on team missions.")
    if #group<4 and (#group==0 or group[1]==me) then
        row("Invite Roblox friends",inviteFriends)
        local found=false
        for _,q in ipairs(Players:GetPlayers()) do
            if q~=me and not table.find(group,q) then
                found=true
                row("Invite  @"..q.Name,function() send("Invite",q) end)
            end
        end
        if not found and #group==0 then row("No other players in this server yet.") end
    end
end
remote.OnClientEvent:Connect(function(key,data)
    if key=="Note" then
        note.Text=data
        if not panel.Visible then
            local toast=text(gui,data,0,0,264,44)
            toast.AnchorPoint=Vector2.new(.5,1)
            toast.Position=UDim2.fromScale(.5,.92)
            game:GetService("Debris"):AddItem(toast,3)
        end
        return
    end
    if key=="Roster" then
        group=data
        selected=nil
        if #group>0 then invite=nil end
        for _,m in pairs(markers) do m:Destroy() end
        markers={}
        for _,q in ipairs(group) do
            if q~=me then
                local tag=Instance.new("BillboardGui")
                tag.Size=xy(176,32)
                tag.StudsOffset=Vector3.new(0,4,0)
                tag.MaxDistance=260
                tag.AlwaysOnTop=true
                tag.Enabled=false
                tag.Parent=gui
                text(tag,"@"..q.Name,0,0,176,32)
                markers[q]=tag
            end
        end
    elseif key=="Invite" and data then
        invite=data
        task.delay(30,function() if invite==data then invite=nil render() end end)
    end
    render()
end)
Players.PlayerAdded:Connect(function() if panel.Visible then render() end end)
Players.PlayerRemoving:Connect(function(q) if invite==q then invite=nil end end)
local titles={}
Players.PlayerRemoving:Connect(function(q)
    if titles[q] then titles[q].tag:Destroy() titles[q]=nil end
end)
local function nearbyTitles()
    local root=me.Character and me.Character:FindFirstChild("HumanoidRootPart")
    for _,q in ipairs(Players:GetPlayers()) do
        local head=q~=me and q.Character and q.Character:FindFirstChild("Head")
        local item=titles[q]
        local title=q:GetAttribute("Title")
        if gui.Enabled and head and root and title and (head.Position-root.Position).Magnitude<48 then
            if not item then
                local tag=Instance.new("BillboardGui")
                tag.Name="Trail title"
                tag.Size=xy(150,21)
                tag.MaxDistance=54
                tag.Parent=gui
                item={tag=tag,label=text(tag,"",0,0,150,21)}
                titles[q]=item
            end
            item.tag.Adornee=head
            item.tag.StudsOffset=Vector3.new(0,markers[q] and 5.6 or 3.5,0)
            item.label.Text="Lv "..(q:GetAttribute("Level") or 1).."  •  "..title
            item.tag.Enabled=true
        elseif item then item.tag.Enabled=false end
    end
end
send("Sync")
while gui.Parent do
    nearbyTitles()
    local warm=me:GetAttribute("SharedWarmth")
    local label=invite and "Invite!" or warm and "Party +" or "Party"
    if toggle.Text~=label then toggle.Text=label end
    for q,tag in pairs(markers) do
        local head=q.Character and q.Character:FindFirstChild("Head")
        tag.Adornee=head
        tag.Enabled=gui.Enabled and head~=nil
        if stats[q] and panel.Visible then
            local hp=q:GetAttribute("Health") or 0
            local where=q:GetAttribute("lake")==1 and ("Dome "..(q:GetAttribute("LakePercent") or 0).."%") or ((q:GetAttribute("Km") or 0).." km")
            bars[q].Size=UDim2.fromScale(math.clamp(hp/100,0,1),1)
            bars[q].BackgroundColor3=hp<30 and rgb(255,135,90) or rgb(107,222,172)
            stats[q].Text=(group[1]==q and "Lead • " or "").."@"..q.Name.."   "..where.." • "..(q:GetAttribute("Altitude") or 0).." m   HP "..hp.."%"
        end
    end
    task.wait(.5)
end

