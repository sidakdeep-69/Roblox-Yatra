local player=game:GetService("Players").LocalPlayer
local storage=game:GetService("ReplicatedStorage")
local remote=storage:WaitForChild("ToggleSprint")
local actions=storage:WaitForChild("YatraBag")
local input=game:GetService("UserInputService")
local tween=game:GetService("TweenService")
local run=game:GetService("RunService")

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
local stats=widget(gui,"Frame","Trail meters",0,0,230,166,ink)
local header=label(stats,10,6,210,20,"GAURIKUND")
header.TextColor3=gold
for i,v in ipairs({{"Energy","Stamina",rgb(116,220,164)},{"Food","Food",gold},{"Water","Water",rgb(109,194,226)},{"Weight","Bag",rgb(210,166,122)},{"Health","Health",rgb(239,125,110)},{"Warmth","Heat",rgb(239,177,103)}}) do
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
        local width=math.clamp(number/(weight and (3+(get("suit") or 1)) or 100),0,1)
        fill.BackgroundColor3=(not weight and number<20) and rgb(234,123,87) or v[3]
        tween:Create(fill,TweenInfo.new(.14),{Size=UDim2.fromScale(width,1)}):Play()
    end
    player:GetAttributeChangedSignal(key):Connect(update)
    if key=="Weight" then player:GetAttributeChangedSignal("suit"):Connect(update) end
    update()
end
local guide=widget(gui,"Frame","Journey",0,0,286,66,ink)
corner(guide,1,0,-9,6)
local goal=label(guide,7,5,272,20,"KEDARNATH YATRA")
goal.TextColor3=gold
local hint=label(guide,8,27,270,33,"")
local note=widget(gui,"TextLabel","Note",0,0,350,55,ink,"")
corner(note,.5,0,0,82)
local menu=widget(gui,"Frame","Passport & pack",0,0,314,302,ink)
menu.Visible=false
corner(menu,.5,.5,0,0)
local passport,shop,kits
local journal,showJournal=require(script.Parent:WaitForChild("Journal"))(gui,player,widget,button,label)
local function openJournal(id)
    kits.Visible=false
    if journal.Visible and not id then journal.Visible=false return end
    menu.Visible=false
    passport.Visible=false
    shop.Visible=false
    showJournal(id)
end
local function closePassport(bag)
    passport.Visible=false
    menu.Visible=bag
end
local function toggle()
    kits.Visible=false
    journal.Visible=false
    if passport.Visible then closePassport(false) return end
    menu.Visible=not menu.Visible
end
local function openPassport()
    kits.Visible=false
    journal.Visible=false
    if passport.Visible then closePassport(false) return end
    menu.Visible=false
    if shop then shop.Visible=false end
    passport.Visible=true
end
local title=label(menu,12,7,234,35,"TREK KIT")
title.TextColor3=gold
button(menu,261,5,45,41,"Close",toggle)
local stamps=button(menu,10,42,180,37,"Passport",openPassport)
stamps.BackgroundColor3=rgb(40,75,76)
stamps.TextColor3=gold
local book=button(menu,196,42,108,37,"Journal [J]",function() openJournal() end)
book.BackgroundColor3=rgb(38,100,93)
book.Text=input.TouchEnabled and "Journal" or "Journal [J]"
local story=label(menu,12,78,290,37,"")
local weight=label(menu,9,117,296,26,"")
weight.TextColor3=gold
local buttons={}
for i,key in ipairs({"Eat","Drink","Danda","Torch","Medicine","Layer"}) do
    local btn=button(menu,10+(i-1)%2*150,148+math.floor((i-1)/2)*50,143,45,key,function()
        actions:FireServer(key)
    end)
    btn.BackgroundColor3=rgb(40,75,76)
    buttons[key]=btn
end
local pack=button(gui,0,0,90,46,"Bag  [B]",toggle)
local sprint=button(gui,0,0,90,46,"Sprint",function() remote:FireServer() end)
shop=widget(gui,"Frame","Supplies",0,0,322,291,ink)
shop.Visible=false
corner(shop,.5,.5,0,0)
local wallet=label(shop,8,7,241,35,"")
wallet.TextColor3=gold
local status=label(shop,10,237,302,46,"")
button(shop,255,5,60,40,"Close",function() shop.Visible=false end)
local offers={}
local tips={"Food +48","Water +55","Health +45","Rain protection","Cold protection","Eat now"}
for i=1,6 do
    local b=button(shop,9+(i-1)%2*155,49+math.floor((i-1)/2)*62,149,56,"Buy",function()
        actions:FireServer("Buy",i)
    end)
    b.BackgroundColor3=rgb(40,75,76)
    offers[i]=b
end
local function balance()
    wallet.Text="TRAIL SUPPLIES   /   "..(get("coins") or 0).." coins"
end
player:GetAttributeChangedSignal("coins"):Connect(balance)
kits=widget(gui,"Frame","Kedar Dome outfitter",0,0,362,318,ink)
corner(kits,.5,.5,0,0)
kits.Visible=false
local heading=label(kits,12,5,259,39,"")
heading.TextColor3=gold
button(kits,286,5,69,39,"Close",function() kits.Visible=false end)
local kitRows={}
local colors={rgb(243,185,55),rgb(175,57,43),rgb(32,34,43)}
local kitTip=label(kits,10,261,342,47,"")
for i=1,3 do
    local b=button(kits,10,49+(i-1)*70,342,63,"",function()
        actions:FireServer("ChooseSuit",i)
    end)
    b.BackgroundColor3=colors[i]
    b.TextColor3=i==1 and ink or cream
    kitRows[i]=b
end
actions.OnClientEvent:Connect(function(event,data,success)
    if event=="Kits" then
        menu.Visible=false
        passport.Visible=false
        journal.Visible=false
        shop.Visible=false
        heading.Text="KEDAR DOME   •   "..(get("coins") or 0).." coins"
        for i,row in ipairs(data) do
            local owned=i==1 or get("owns"..row.name)==1
            local action=owned and "Equip free" or ("Unlock • "..row.cost.." coins")
            local extra=i==1 and "Standard" or ("+"..((i-1)*10).."% climbing")
            kitRows[i].Text=row.name.."   /   "..action.."\n"..extra.."   •   "..row.charge.."s light   •   "..row.capacity.." slots"
        end
        kitTip.Text="Coin unlocks are permanent. Robux sales are off.\nPlanned prices • Red 80 R$   /   Black 149 R$"
        kits.Visible=true
        return
    elseif event=="KitResult" then
        kitTip.Text=data
        kits.Visible=not success
        return
    end
    if event=="Postcard" then openJournal(data) return end
    if event=="Shop" then
        kits.Visible=false
        journal.Visible=false
        menu.Visible=false
        passport.Visible=false
        balance()
        for i,row in ipairs(data) do
            offers[i].Text=row[1].." • "..row[2].." coins\n"..tips[i]..(row[4]>0 and " · "..row[4].." kg" or "")
        end
        status.Text="Tap to buy with earned coins. Clothing equips automatically."
        shop.Visible=true
    elseif event=="Result" then status.Text=data
    elseif event=="Closed" then shop.Visible=false end
end)
menu:GetPropertyChangedSignal("Visible"):Connect(function()
    if menu.Visible then shop.Visible=false end
end)
passport=require(script.Parent:WaitForChild("Passport"))(gui,player,actions,widget,button,label,closePassport)
local scales={}
for _,item in ipairs({guide,stats,menu,note,shop,kits}) do scales[item]=Instance.new("UIScale",item) end
local function layout()
    local small=gui.AbsoluteSize.Y<510 or gui.AbsoluteSize.X<550
    local touch=input.TouchEnabled
    scales[stats].Scale=small and .68 or 1
    scales[guide].Scale=small and .82 or 1
    scales[note].Scale=math.min(1,math.max(.68,gui.AbsoluteSize.X/380))
    scales[menu].Scale=math.clamp(math.min((gui.AbsoluteSize.Y-8)/302,(gui.AbsoluteSize.X-10)/322),.6,1)
    scales[shop].Scale=scales[menu].Scale
    scales[kits].Scale=math.max(.1,math.min(1.1,(gui.AbsoluteSize.Y-10)/318,(gui.AbsoluteSize.X-14)/362))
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
    if (get("branch") or 0)>0 then key="RidgeStamp"
    elseif not get("registered") then key="Register"
    elseif not get("gear") and (get("Km") or 0)<.4 then key="Gear"
    elseif not get("visited") then key="Lookout"
    elseif not get("stamped") then key="Stamp"
    elseif get("guide")==1 then key="Signal"
    elseif get("guide")==2 then key="Reunite"
    elseif get("guide")==0 and (get("Km") or 0)>7.7 then key="Meet"
    elseif get("delivery")==0 then key="Dispatch"
    elseif get("delivery")==1 then key="Worker"
    elseif get("delivery")==2 then key="Medic" end
    marker.Adornee=nil
    for _,anchor in ipairs(tags:GetTagged("YatraStop")) do
        if key and anchor:GetAttribute("Destination")==key then
            marker.Adornee=anchor
            tag.Text=({Meet="Asha • Help",Signal="Ring beacon bell",Reunite="Tara • Reunite",RidgeStamp="Bhairavnath",Dispatch="Meena • Parcel",Worker="Hari • Deliver",Medic="Dr Tara",Register="01  •  Register",Gear="02  •  Trek kit",Lookout="Read the note",Stamp="Stamp desk"})[key]
            break
        end
    end
    marker.Enabled=marker.Adornee~=nil and not menu.Visible and not passport.Visible and not shop.Visible and not journal.Visible and not kits.Visible
end
tags:GetInstanceAddedSignal("YatraStop"):Connect(pointToStop)
tags:GetInstanceRemovedSignal("YatraStop"):Connect(pointToStop)
local function refresh()
    pointToStop()
    header.Text=(get("Altitude") or 1982).." m  •  "..((get("Night") and "☾ " or "")..(get("Weather") or "Dawn")).." • "..(get("coins") or 0).." coins"
    goal.Text=(get("Goal") or "Jungle Chatti").."   /   "..(get("Km") or 0).." of 17 km"
    if get("LakePercent") then goal.Text="Dome "..(get("down")==1 and "↓ " or "↑ ")..get("LakePercent").."%  •  O₂ "..(get("Oxygen") or 100).."%" end
    if get("RidgePercent") then goal.Text="Bhairavnath   /   "..get("RidgePercent").."%   •   Optional" end
    hint.Text=get("Hint") or ""
    if not get("registered") and (get("Km") or 0)<.1 then
        hint.Text=({"Standard","Night","Hardcore"})[(get("mode") or 0)+1].." • Change mode at sign or register at the left desk"
    end
    if hint.Text=="" then hint.Text="Follow the trail to the next gate" end
    local clip=get("Clip") or ""
    sprint.Text=clip~="" and clip or (get("Running") and "Walk" or "Sprint")
    pack.Text=input.TouchEnabled and "Bag • Pass" or "Bag  [B]"
    local f,w=get("snacks") or 0,get("bottles") or 0
    stamps.Text="Passport   "..(get("StampCount") or 0).."/7"..(get("DailyReady") and "   •   Gift" or "")
    title.Text=get("SaveStatus") or "Loading passport…"
    story.Text=get("stamped") and "Dadaji shared his last paratha with a traveller here." or
        (get("visited") and "Dadaji stopped by these falls. I heard them too." or "One page left in Dadaji’s old passport.")
    weight.Text=get("gear") and ((f+w+(get("meds") or 0)).."/"..(3+(get("suit") or 1)).." slots  •  "..(get("Weight") or 0).."/"..(3+(get("suit") or 1)).." kg"..(get("repaired") and "  •  Seva ✓" or "")) or "Pick up your kit in Gaurikund"
    buttons.Medicine.Text="Medicine ×"..(get("meds") or 0)
    buttons.Layer.Text="Layer • "..(get("layer") or "none")
    if get("Darshan") then story.Text="Kedarnath • Darshan complete"
    elseif get("delivery")==3 then story.Text="Bheembali • Dadaji brought the first aid kit." end
    buttons.Eat.Text="Paratha  ×"..f
    buttons.Drink.Text="Water  ×"..w
    buttons.Danda.Text=get("danda") and "Stow danda" or "Use danda"
    buttons.Torch.Text=(get("light") and "Off" or "Torch").." • "..math.ceil(100*(get("Charge") or 0)/(75*((get("suit") or 1)+1))).."%"
    note.Text=get("Notice") or ""
    note.Visible=note.Text~="" and not menu.Visible and not passport.Visible and not shop.Visible and not journal.Visible and not kits.Visible
end
for _,key in ipairs({"Clip","Oxygen","down","suit","mode","Weather","Night","Charge","guide","LakePercent","SaveStatus","StampCount","branch","RidgePercent","DailyReady","Darshan","coins","meds","delivery","layer","Altitude","Goal","Hint","Running","Km","snacks","bottles","visited","gear","danda","stamped","registered","repaired","Weight","light","Notice"}) do
    player:GetAttributeChangedSignal(key):Connect(refresh)
end
menu:GetPropertyChangedSignal("Visible"):Connect(refresh)
journal:GetPropertyChangedSignal("Visible"):Connect(refresh)
kits:GetPropertyChangedSignal("Visible"):Connect(refresh)
passport:GetPropertyChangedSignal("Visible"):Connect(refresh)
shop:GetPropertyChangedSignal("Visible"):Connect(refresh)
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
    local admin=widget(gui,"Frame","Studio only",0,0,404,326,ink)
    admin.Visible=false
    corner(admin,1,.5,-8,0)
    local adminScale=Instance.new("UIScale",admin)
    local function resizeAdmin()
        adminScale.Scale=math.max(.15,math.min(1,(gui.AbsoluteSize.X-16)/404,(gui.AbsoluteSize.Y-8)/326))
    end
    gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resizeAdmin)
    resizeAdmin()
    local open=button(gui,0,0,67,46,"Admin",function()
        journal.Visible=false
        passport.Visible=false
        menu.Visible=false
        shop.Visible=false
        kits.Visible=false
        admin.Visible=not admin.Visible
    end)
    corner(open,1,0,-199,66)
    for i,key in ipairs({"Start","Falls","Next","Back","Top","Rain","Market","Cold","Rescue","Pass","Boards","Ice","Ridge","Dome","Glacier","Lake","Wall","Summit","Asha","Night","Fog","Snow","Clear","Slide","Snowfall","Resume"}) do
        button(admin,3+(i-1)%4*100,3+math.floor((i-1)/4)*46,97,44,key=="Snowfall" and "Avalanche" or key,function()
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
    elseif name=="J" then openJournal()
    elseif name=="P" then openPassport()
    elseif name=="B" then toggle()
    elseif name=="Q" then actions:FireServer("Danda")
    elseif name=="F" then actions:FireServer("Torch") end
end)
require(script.Parent:WaitForChild("Sky"))(player)
