local player=game:GetService("Players").LocalPlayer
local storage=game:GetService("ReplicatedStorage")
local remote=storage:WaitForChild("ToggleSprint")
local actions=storage:WaitForChild("YatraBag")
local input=game:GetService("UserInputService")
local tween=game:GetService("TweenService")
local run=game:GetService("RunService")

local rgb,xy=Color3.fromRGB,UDim2.fromOffset
local ink,cream,gold=rgb(21,37,54),rgb(252,248,235),rgb(255,200,74)
local gui=Instance.new("ScreenGui")
gui.Name="YatraHUD"
gui.ResetOnSpawn=false
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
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
    if fill then Instance.new("UICorner",p).CornerRadius=UDim.new(0,math.min(13,h/2)) end
    if words then
        p.Text=words
        p.TextScaled=true
        p.TextWrapped=true
        p.TextColor3=cream
        p.Font=Enum.Font.FredokaOne
        Instance.new("UITextSizeConstraint",p).MaxTextSize=14
    end
    p.Parent=parent
    return p
end
local function label(parent,x,y,w,h,words)
    return widget(parent,"TextLabel","Caption",x,y,w,h,nil,words)
end
local function button(parent,x,y,w,h,text,callback)
    local b=widget(parent,"TextButton",text,x,y,w,h,rgb(35,93,117),text)
    local stroke=Instance.new("UIStroke",b)
    stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
    stroke.Color=rgb(14,20,48)
    stroke.Thickness=1.5
    local glaze=Instance.new("UIGradient",b)
    glaze.Rotation=90
    glaze.Color=ColorSequence.new(Color3.new(1,1,1),rgb(239,244,248))
    local pop=Instance.new("UIScale",b)
    b.MouseButton1Down:Connect(function() pop.Scale=.96 end)
    local function release() tween:Create(pop,TweenInfo.new(.15,Enum.EasingStyle.Back),{Scale=1}):Play() end
    b.MouseLeave:Connect(release)
    b.Activated:Connect(release)
    b.MouseButton1Up:Connect(release)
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
local hint=label(guide,8,34,270,29,"")
-- Six equal legs in the 17 km trail. Only count registered gates when
-- choosing a destination, so walking past a missed stamp cannot skip it.
local function journey(km,stamps,goalName,dome,ridge,down,oxygen)
    if dome then
        local returning=down==1
        return "Dome "..(returning and "↓ " or "↑ ")..dome.."%  •  O₂ "..oxygen.."%",
            (returning and 100-dome or dome)/100,"dome"
    end
    if ridge then return "Bhairavnath   /   "..ridge.."%   •   Optional",ridge/100,"ridge" end
    local fraction=math.clamp(km/17,0,1)
    if stamps>0 and km<17 then
        local stops={"Jungle Chatti","Bheembali","Rambara","Linchauli","Base Camp","Kedarnath"}
        local leg=math.min(stamps,#stops)
        local left=math.floor((17*leg/#stops-km)*10+.5)
        local distance=left>0 and string.format("%.1f km",left/10) or (left< -1 and "Check gate" or "At gate")
        return stops[leg].."   •   "..distance.."   /   "..km.." of 17 km",fraction,"valley"
    end
    return goalName.."   /   "..km.." of 17 km",fraction,"valley"
end
local paintJourney
do
    local rail=widget(guide,"Frame","Route",13,27,260,4,rgb(65,91,92))
    local fill=widget(rail,"Frame","Distance",0,0,0,4,gold)
    local dots={}
    for i=0,6 do
        local pin=widget(rail,"Frame","Gate",0,0,7,7,cream)
        pin.AnchorPoint=Vector2.new(.5,.5)
        pin.Position=UDim2.fromScale(i/6,.5)
        dots[i+1]=pin
    end
    local here=widget(rail,"Frame","You",0,0,9,9,cream)
    here.AnchorPoint=Vector2.new(.5,.5)
    here.Rotation=45
    here:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(0,2)
    local previous,route,motion,slide
    paintJourney=function()
        local title,fraction,mode=journey(get("Km") or 0,get("StampCount") or 0,get("Goal") or "Gaurikund",
            get("LakePercent"),get("RidgePercent"),get("down"),get("Oxygen") or 100)
        goal.Text=title
        if previous==fraction and route==mode then return end
        local tint=mode=="dome" and rgb(128,220,255) or mode=="ridge" and rgb(115,223,174) or gold
        fill.BackgroundColor3=tint
        for i,pin in ipairs(dots) do
            pin.Visible=mode=="valley" or i==1 or i==7
            pin.BackgroundColor3=(i-1)/6<=fraction and tint or rgb(111,139,140)
        end
        local size,position=UDim2.fromScale(fraction,1),UDim2.fromScale(fraction,.5)
        if motion then motion:Cancel() slide:Cancel() motion,slide=nil,nil end
        if route==mode and math.abs(previous-fraction)<.1 then
            motion=tween:Create(fill,TweenInfo.new(.18),{Size=size})
            slide=tween:Create(here,TweenInfo.new(.18),{Position=position})
            motion:Play()
            slide:Play()
        else
            fill.Size,here.Position=size,position
        end
        previous,route=fraction,mode
    end
end
local note=widget(gui,"TextLabel","Note",0,0,350,55,ink,"")
corner(note,.5,0,0,82)
local menu=widget(gui,"Frame","Passport & pack",0,0,314,352,ink)
menu.Visible=false
corner(menu,.5,.5,0,0)
local detail=input.TouchEnabled and 1 or 2
local quality
local function setDetail(v)
    detail=v
    player:SetAttribute("YatraDetail",v)
    quality.Text="Scenery  •  "..({"Low","Medium","High"})[v].."   ›"
end
quality=button(menu,10,299,142,44,"Scenery",function() setDetail(detail%3+1) end)
quality.TextColor3=gold
quality.BackgroundColor3=rgb(38,84,87)
setDetail(detail)
local loading=widget(gui,"TextLabel","Acclimating",0,0,275,52,ink,"Preparing the mountain…")
corner(loading,.5,.5,0,0)
loading.ZIndex=30
local function progress() loading.Visible=get("MountainLoading")==true end
player:GetAttributeChangedSignal("MountainLoading"):Connect(progress)
progress()
if run:IsStudio() then
    local clock,frames,worst=0,0,0
    run.RenderStepped:Connect(function(dt)
        clock,frames,worst=clock+dt,frames+1,math.max(dt,worst)
        if clock>=15 then
            local ok,mb=pcall(function() return game:GetService("Stats"):GetTotalMemoryUsageMb() end)
            print("[Yatra Release] FPS / worst frame ms / client MB / detail",
                math.floor(frames/clock),math.floor(worst*1000),ok and math.floor(mb) or "?",detail)
            clock,frames,worst=0,0,0
        end
    end)
end
local passport,kits
local journal,showJournal=require(script.Parent:WaitForChild("Journal"))(gui,player,widget,button,label)
local function openJournal(id)
    kits.Visible=false
    if journal.Visible and not id then journal.Visible=false return end
    menu.Visible=false
    passport.Visible=false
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
    if passport.Visible then
        if passport:GetAttribute("Gifts") then passport:SetAttribute("Gifts",false)
        else closePassport(false) end
        return
    end
    menu.Visible=false
    passport.Visible=true
end
local openGoals
local title=button(menu,9,3,166,37,"Trail goals",function() openGoals() end)
title.TextColor3=ink
title.BackgroundColor3=gold
title.BackgroundTransparency=0

button(menu,261,5,45,41,"Close",toggle)
do
    local panel=widget(menu,"Frame","Settings",0,0,314,352,ink)
    panel.Visible=false
    panel.BackgroundTransparency=0
    panel.ZIndex=14
    panel.Active=true
    local head=widget(panel,"TextLabel","Header",8,8,298,43,gold,"SOUND  +  GRAPHICS")
    head.TextColor3=ink
    for j,option in ipairs({{"MusicVolume","Music"},{"RiverVolume","River",.5},{"AmbientVolume","Wind"},{"EffectsVolume","Bells & steps"}}) do
        local key=option[1]
        local y=51+(j-1)*43
        label(panel,76,y,162,20,option[2])
        local level=label(panel,80,y+19,154,22,"")
        level.TextColor3=gold
        local function change(step)
            local value=math.clamp(math.floor((get(key) or option[3] or 1)*10+.5)+step,0,10)
            player:SetAttribute(key,value/10)
            level.Text=(value==0 and "Muted" or value*10 .. "%")
        end
        change(0)
        button(panel,15,y+2,58,38,"−",function() change(-1) end)
        button(panel,241,y+2,58,38,"+",function() change(1) end)
    end
    local info=label(panel,9,224,296,29,"")
    local function refreshSound()
        info.Text=(get("AudioStatus") or "Checking audio…").."\nLast bell · "..(get("BellStatus") or "waiting")
    end
    refreshSound()
    player:GetAttributeChangedSignal("AudioStatus"):Connect(refreshSound)
    player:GetAttributeChangedSignal("BellStatus"):Connect(refreshSound)
    local graphics=button(panel,11,257,292,38,quality.Text,function() setDetail(detail%3+1) end)
    quality:GetPropertyChangedSignal("Text"):Connect(function() graphics.Text=quality.Text end)
    button(panel,12,301,290,42,"Back to bag",function() panel.Visible=false end)
    button(menu,158,299,146,44,"Settings",function() panel.Visible=true end)
    menu:GetPropertyChangedSignal("Visible"):Connect(function() panel.Visible=false end)
end
require(script.Parent:WaitForChild("TrailHub"))(menu,player,actions,widget,button,label)
-- A single panel inside the scaled bag keeps the trail HUD clear on phones.
do
    local goals=widget(menu,"Frame","Trail goals",0,0,314,352,ink)
    goals.BackgroundTransparency=0
    goals.ZIndex=12
    goals.Visible=false
    goals.Active=true
    local banner=widget(goals,"Frame","Passport strip",0,0,314,47,gold)
    local rank=label(banner,10,4,210,39,"")
    rank.TextColor3=ink
    rank.TextXAlignment=Enum.TextXAlignment.Left
    button(banner,235,4,73,39,"Back",function() goals.Visible=false end)
    local xp=label(goals,10,50,294,22,"")
    local rail=widget(goals,"Frame","Level track",12,76,290,7,rgb(68,95,97))
    local bar=widget(rail,"Frame","Progress",0,0,1,7,gold)
    local rows={}
    for i,heading in ipairs({"TODAY","WEEK","PAGES","JOBS","PARTY"}) do
        local strip=widget(goals,"Frame",heading,8,91+(i-1)*43,298,40,i%2==1 and rgb(29,63,65) or rgb(24,52,56))
        local key=label(strip,4,2,52,36,heading)
        key.TextColor3=gold
        rows[i]=label(strip,62,2,229,36,"")
        rows[i].TextXAlignment=Enum.TextXAlignment.Left
    end
    local status=label(goals,8,308,298,39,"")
    local function update()
        local level=get("Level") or 1
        local progressXP=get("LevelXP") or 0
        local cap=math.max(1,get("NextXP") or 100)
        local save=get("SaveStatus") or "Loading passport…"
        title.Text="Goals  •  Lv "..level.."   ›"
        if save:find("failed") then title.Text="Save failed • Goals" end
        rank.Text="Lv "..level.."   /   "..(get("Title") or "Yatri")
        xp.Text=(get("XP") or 0).." XP   •   "..(cap-progressXP).." XP to level "..(level+1)
        bar.Size=UDim2.fromScale(math.clamp(progressXP/cap,0,1),1)
        rows[1].Text=get("DailyGoal") or "Opening daily goal…"
        rows[2].Text=get("WeeklyGoal") or "Opening weekly goal…"
        rows[3].Text=get("PassportGoal") or "Register at Gaurikund"
        local errand=get("ErrandHint") or ""
        rows[4].Text=(get("ErrandCount") or 0).."/7  "..(errand~="" and errand or "Find striped posts • +25 coins each day per stop")
        rows[5].Text=get("TeamBonus") and "✓ Team bonus collected today" or "Reach a gate together • +40 coins daily"
        status.Text=(get("summits") or 0).." summits  •  "..(get("trips") or 0).." treks  •  "..save
    end
    openGoals=function() goals.Visible=true update() end
    menu:GetPropertyChangedSignal("Visible"):Connect(function() goals.Visible=false end)
    for _,key in ipairs({"Level","Title","XP","LevelXP","NextXP","DailyGoal","WeeklyGoal","PassportGoal","ErrandCount","ErrandHint","TeamBonus","summits","trips","SaveStatus"}) do
        player:GetAttributeChangedSignal(key):Connect(update)
    end
    update()
end
button(menu,124,42,66,37,"Photo",function()
    menu.Visible=false
    gui:SetAttribute("StartPhoto",os.clock())
end)
local stamps=button(menu,10,42,108,37,"Passport",openPassport)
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
local bookButton=button(gui,0,0,90,46,"Passport",openPassport)
bookButton.BackgroundColor3=rgb(34,69,103)
bookButton.TextColor3=rgb(255,223,151)
bookButton:FindFirstChildOfClass("UIStroke").Color=gold
local rewardButton=button(gui,0,0,110,46,"",function()
    if passport.Visible and passport:GetAttribute("Gifts") then closePassport(false) return end
    kits.Visible=false
    journal.Visible=false
    menu.Visible=false
    passport.Visible=true
    passport:SetAttribute("Gifts",true)
end)
rewardButton.BackgroundTransparency=0
rewardButton.BackgroundColor3=rgb(255,204,38)
local rim=rewardButton:FindFirstChildOfClass("UIStroke")
rim.Color=rgb(117,61,17)
rim.Thickness=2
local shine=rewardButton:FindFirstChildOfClass("UIGradient")
shine.Rotation=90
shine.Color=ColorSequence.new(rgb(255,255,245),rgb(255,188,88))
local giftLabel=label(rewardButton,32,4,73,38,"Rewards")
giftLabel.TextColor3=rgb(86,42,15)
giftLabel.Font=Enum.Font.FredokaOne
giftLabel:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize=17
local function ribbon(name,x,y,w,h,color,angle)
    local piece=widget(rewardButton,"Frame",name,x,y,w,h,color)
    piece:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(0,2)
    piece.Rotation=angle or 0
    piece.BackgroundTransparency=0
end
local red=rgb(211,54,59)
ribbon("Bow",10,9,10,6,red,28)
ribbon("Bow",19,9,10,6,red,-28)
ribbon("Box",9,18,21,17,red)
ribbon("Lid",7,15,25,6,rgb(255,91,73))
ribbon("Ribbon",17,15,5,20,cream)
local dot=widget(rewardButton,"Frame","Claim ready",100,-4,14,14,red)
local border=Instance.new("UIStroke",dot)
border.Color=cream
border.Thickness=2
local rewardScale=Instance.new("UIScale")
-- Put layout scaling on a wrapper so the button's press animation remains independent.
local rewardWrap=widget(gui,"Frame","Daily rewards",0,0,110,46)
rewardScale.Parent=rewardWrap
rewardButton.Parent=rewardWrap
local dock=widget(gui,"Frame","Trail shortcuts",0,0,406,46)
local dockScale=Instance.new("UIScale",dock)
rewardWrap.Parent=dock
corner(rewardWrap,0,0,296,0)
for i,row in ipairs({{"Kits",rgb(51,196,224)},{"Danda",rgb(86,211,153)},{"Club",rgb(196,148,255)}}) do
    local b=button(dock,98*(i-1),0,91,46,row[1],function()
        actions:FireServer("Catalogue",row[1])
    end)
    b.TextColor3=ink
    b.BackgroundColor3=row[2]
    b.BackgroundTransparency=0
    b:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize=19
    widget(b,"Frame","Gleam",10,4,70,3,cream).BackgroundTransparency=.52
end
menu.ZIndex=5
local tips={"Food +48","Water +55","Health +45","Rain protection","Cold protection","Eat now"}
kits=widget(gui,"Frame","Field counter",0,0,460,360,ink)
kits.ZIndex=6
kits.BackgroundTransparency=0
local outline=Instance.new("UIStroke",kits)
outline.Color=rgb(17,20,46)
outline.Thickness=2
corner(kits,.5,.5,0,0)
kits.Visible=false
widget(kits,"Frame","Counter banner",0,0,460,41,gold)
local heading=label(kits,14,5,360,32,"")
heading.TextColor3=ink
heading.TextXAlignment=Enum.TextXAlignment.Left
heading.UITextSizeConstraint.MaxTextSize=18
button(kits,382,4,70,36,"Close",function() kits.Visible=false end)
local search=widget(kits,"TextBox","Search",12,42,436,34,rgb(42,68,69),"")
search.PlaceholderText="Search kits or supplies"
search.PlaceholderColor3=cream
search.ClearTextOnFocus=false
local tip=label(kits,14,287,289,62,"")
local preview=widget(kits,"ViewportFrame","Pack preview",9,283,67,72)
preview.Visible=false
local lens=Instance.new("Camera",preview)
lens.CFrame=CFrame.lookAt(Vector3.new(3,2,6),Vector3.zero)
lens.FieldOfView=35
preview.CurrentCamera=lens
local function piece(x,y,z,w,h,d,tint)
    local part=Instance.new("Part")
    part.Anchored=true
    part.Size=Vector3.new(w,h,d)
    part.CFrame=CFrame.new(x,y,z)
    part.Color=tint
    part.Parent=preview
    return part
end
local body=piece(0,0,0,1.9,2.55,1.28,gold)
local pocket=piece(0,-.32,.75,1.48,1.28,.4,gold)
piece(0,1.28,0,2.25,.54,1.41,cream)
for _,side in ipairs({-1,1}) do
    piece(.62*side,0,.96,.13,2.63,.12,ink)
    piece(1.08*side,-.32,0,.31,1.68,.73,cream)
end
local packs=preview:GetChildren()
local copper=rgb(188,103,59)
local toolsPreview={piece(-.55,0,0,.15,3.25,.15,copper),piece(-.55,.9,0,.22,.65,.22,ink),
    piece(.52,-.24,0,.18,2.35,.18,copper),piece(.52,.98,0,1.55,.22,.25,cream)}
local jacketPreview={piece(0,0,0,1.75,2.18,.95,cream),piece(0,1.19,0,1.1,.28,.71,ink),
    piece(0,0,.49,.08,2.16,.07,cream),piece(0,.44,.50,1.78,.11,.06,gold)}
for _,side in ipairs({-1,1}) do
    table.insert(jacketPreview,piece(1.16*side,-.05,0,.52,2,.78,cream))
end
local function showPack(color,id)
    for _,part in ipairs(packs) do
        if part:IsA("Part") then part.Transparency=(id and id>=8) and 1 or 0 end
    end
    for _,part in ipairs(toolsPreview) do part.Transparency=id==8 and 0 or 1 end
    for i,part in ipairs(jacketPreview) do
        part.Transparency=(id==9 or id==10) and 0 or 1
        if i==1 or i>=5 then part.Color=id==10 and rgb(40,36,72) or rgb(43,179,192) end
    end
    preview.Visible=color~=nil
    tip.Position=xy(color and 78 or 14,287)
    tip.Size=xy(color and 222 or 289,62)
    if color then body.Color=color pocket.Color=color end
end
local details=label(kits,30,70,400,186,"")
details.Font=Enum.Font.GothamMedium
details.UITextSizeConstraint.MaxTextSize=18
tip.Font=Enum.Font.GothamMedium
local function priceText(value)
    return (string.gsub(value,"(%d+) Robux",utf8.char(0xE002).." %1"))
end
local Checkout=require(script.Parent:WaitForChild("Checkout"))
local selected,entries,kind,verb
local counter,stock,confirm,tab,paint
confirm=button(kits,308,296,140,51,"Select",function()
    if not selected or not verb then return end
    if verb=="Desk" then tip.Text="Equip at Gaurikund or the Dome tent." return end
    if verb=="TravelPage" then
        local rows={}
        for i,stop in ipairs({"Bheembali","Rambara","Linchauli","Base Camp","Bhairavnath"}) do
            rows[i]={index=11+i,text=stop,action="ClubTravel",cta="Travel",
                info=i==5 and "Unlock after reaching Kedarnath. Travel every 30s." or "Forward shortcut after Jungle Chatti. Skips story stops. 30s cooldown.",color=gold}
        end
        entries=rows
        stock=nil
        kind="Travel"
        heading.Text="CLUB   /   Fast travel"
        tab.Visible=false
        search.Visible=false
        search.Text=""
        paint()
        return
    end
    if verb=="ClubTravel" or verb=="PoleTint" or verb=="Pole" or verb=="ClubRestore" then kits.Visible=false end
    actions:FireServer(verb,selected)
    if verb=="ReviewPass" or verb=="BuyPass" or verb=="BuySupport" then
        verb=nil
        confirm.Visible=false
    end
    if kind=="ConfirmPage" then kits.Visible=false end
end)
confirm.BackgroundColor3=gold
confirm.TextColor3=ink
local names={"Basic","Expedition","Summit","Explorer","Alpine","Glacier"}
local colors={rgb(246,182,49),rgb(214,65,58),rgb(24,28,35),rgb(66,167,116),rgb(65,136,212),rgb(228,235,236)}
local cards={}
tab=button(kits,332,42,116,34,"Styles",function()
    if stock then stock.tab=not stock.tab counter("Kits",stock) end
end)
local armed
local coin
coin=button(kits,165,42,160,34,"Coins",function()
    if not selected or kind~="ChooseSuit" then return end
    if armed==selected then
        armed=nil
        coin.Visible=false
        actions:FireServer("UnlockCoins",selected)
    else
        armed=selected
        coin.Text="Confirm "..coin.Text
    end
end)
coin.BackgroundColor3=rgb(46,98,89)
tab.BackgroundColor3=rgb(56,78,84)
local styles={
    [7]={"Buransh","Rose pack","Rhododendron red pack panels",rgb(195,46,92)},
    [8]={"Tamba","Copper tools","Expedition danda and copper axe grips",rgb(188,103,59)},
    [9]={"Glacier mist","Jacket","Turquoise shell • Visible without a rain layer",rgb(43,179,192)},
    [10]={"Summit Club","VIP","Auto-renews monthly • Travel, gold gear, energy, warmth & O₂ regen • Restore every 90s",rgb(245,192,83)}
}
local function selectRow(row)
    armed=nil
    coin.Visible=kind=="ChooseSuit" and row.cost~=nil and row.action~="ChooseSuit"
    if coin.Visible then coin.Text=row.cost.." coins" end
    if stock and stock.browse then coin.Visible=false end
    selected=row.index
    verb=row.action
    showPack(kind=="ChooseSuit" and row.index<11 and row.color or nil,row.index)
    if stock and stock.poles then
        showPack(row.color,8)
        toolsPreview[1].Color=row.shaft or row.color
        toolsPreview[2].Color=row.color
        for j=3,4 do toolsPreview[j].Transparency=1 end
    else
        toolsPreview[1].Color=copper
        toolsPreview[2].Color=ink
    end
    tip.Text=row.info
    confirm.Text=(row.index>6 and verb=="ChooseSuit" and get("StyleChoice")==row.index) and "Remove" or priceText(row.cta or "")
    if stock and stock.browse then
        if verb=="BuyPass" then verb="ReviewPass"
        elseif verb=="ChooseSuit" then
            if row.index==8 or row.index==10 then
                verb="Pole"
                confirm.Text="Wear in valley"
            else verb="Desk" confirm.Text="Find kit desk" end
        end
    end
    confirm.BackgroundColor3=verb and gold or rgb(161,180,179)
    confirm.Visible=true
end
local function updater(rows)
    return function(row)
        if entries~=rows then return end
        for _,b in ipairs(cards) do
            if b.Visible and b:GetAttribute("Entry")==row.index then
                b.Text=priceText(row.text)
                if selected==row.index then selectRow(row) end
            end
        end
    end
end
paint=function()
    showPack(nil)
    selected=nil
    coin.Visible=false
    confirm.Visible=false
    tip.Text=kind=="Support" and "Choose an amount to review." or "Select an item for details."
    for _,card in ipairs(cards) do card.Visible=false end
    local count=0
    for _,row in ipairs(entries or {}) do
        if string.find(string.lower(row.text),string.lower(search.Text),1,true) then
            count=count+1
            local b=cards[count]
            b.Visible=true
            b.Text=priceText(row.text)
            b:SetAttribute("Entry",row.index)
            b.Stripe.BackgroundColor3=row.color
            b.BackgroundColor3=rgb(40,64,83)
        end
    end
    if count==0 then tip.Text="No matches. Try a shorter search." end
end
for i=1,6 do
    local b=button(kits,12+(i-1)%3*147,84+math.floor((i-1)/3)*101,141,94,"",function()
        for _,row in ipairs(entries) do
            if row.index==cards[i]:GetAttribute("Entry") then
                selectRow(row)
                for j,c in ipairs(cards) do c.BackgroundColor3=j==i and rgb(19,105,99) or rgb(40,64,83) end
                return
            end
        end
    end)
    b.Font=Enum.Font.GothamBold
    b.UITextSizeConstraint.MaxTextSize=15
    b.LineHeight=1.19
    b:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
        local picked=b.BackgroundColor3==rgb(19,105,99)
        b.UIStroke.Color=picked and gold or rgb(63,87,105)
        b.UIStroke.Thickness=picked and 2.5 or 1
    end)
    widget(b,"Frame","Stripe",12,6,117,5,gold)
    cards[i]=b
end
search:GetPropertyChangedSignal("Text"):Connect(function() if search.Visible then paint() end end)
counter=function(event,data)
    stock=event=="Kits" and data or nil
    tab.Visible=stock~=nil and not stock.poles
    tab.Text=stock and stock.tab and "Kits" or "Styles"
    search.Size=xy(stock and not stock.poles and 146 or 436,34)
    menu.Visible=false
    passport.Visible=false
    journal.Visible=false
    entries={}
    search.Visible=event=="Kits" or event=="Shop"
    details.Position=xy(30,70)
    details.Size=xy(400,186)
    details.Visible=event=="Page"
    search.Text=""
    if event=="Page" then
        paint()
        kind="ConfirmPage"
        verb="ConfirmPage"
        confirm.BackgroundColor3=gold
        heading.Text=string.find(data[1],"passport") and "REGISTRATION  •  GAURIKUND" or data[1]
        details.Text=data[2]
        selected=1
        confirm.Text=data[3]
        confirm.Visible=true
        tip.Text=data[3]=="Teleport" and "Close to keep climbing down." or "Stay near the counter to continue."
    else
        local changed=updater(entries)
        if event=="Kits" then
            kind="ChooseSuit"
            heading.Text=(data.tab and "STYLES" or "TREK KITS").."  /  "..(get("coins") or 0).." coins"
            if data.poles then
                heading.Text="DANDA   /   Choose a finish"
                for i,t in ipairs({{"Cedar",rgb(224,166,85),rgb(137,84,46),"Free"},
                    {"Jade",rgb(95,209,162),rgb(65,42,37),"3 stamps"},
                    {"Frost",rgb(151,232,255),rgb(41,53,94),"7 stamps or summit"},
                    {"Aurora",rgb(255,111,207),rgb(62,27,97),"3 summits"}}) do
                    local active=get("ActiveAccent")
                    local worn=active~=8 and active~=10 and (get("PoleFinish") or 0)==i-1 and get("gear")
                    table.insert(entries,{index=i-1,text=t[1].."\n"..(worn and "Equipped" or t[4]),color=t[2],shaft=t[3],
                        action=(i<4 or (get("summits") or 0)>=3) and "PoleTint" or nil,cta=(i==4 and (get("summits") or 0)<3) and "Locked" or "Wear in valley",info=t[4].." • Equip a kit first. Replaces tool or VIP finish."})
                end
                for _,id in ipairs({8,10}) do
                    local item={index=id,title=id==8 and "Copper" or "Royal gold",subtitle=get("ActiveAccent")==id and "Equipped" or "Danda",
                        color=styles[id][4],shaft=rgb(46,41,50),info=styles[id][3]}
                    table.insert(entries,item)
                    Checkout.offer(item,data.offers[id],false,changed)
                end
            elseif data.tab then
                for id=7,10 do
                    local row=styles[id]
                    local offer=data.offers[id]
                    local item={index=id,title=row[1],subtitle=row[2],info=row[3]..(id==10 and "" or " • Cosmetic"),color=row[4],cost=offer.coins}
                    table.insert(entries,item)
                    Checkout.offer(item,offer,false,changed)
                end
                if data.offers[10].owned then
                    table.insert(entries,{index=17,text="Fast travel\n5 stops",action="TravelPage",cta="Choose stop",
                        info="After Jungle Chatti • Bhairavnath opens at Kedarnath",color=rgb(78,225,196)})
                    table.insert(entries,{index=11,text="Full restore\nSummit Club\n90s cooldown",action="ClubRestore",
                        info="Restore vitals, oxygen and torch. Requires a kit.",cta="Restore now",color=gold})
                end
            else
            for _,id in ipairs({1,4,5,2,6,3}) do
                local row=data.tiers[id]
                local item={index=id,cost=id>1 and data.offers[id].coins or nil,color=colors[id],title=names[id].." · "..row.name,subtitle=row.capacity.." slots",
                    info="Pack · danda · torch "..row.charge.."s\nDome harness · axe · crampons\nClimb +"..math.floor((row.speed-1)*100+.5).."% · cold loss −"..math.floor((1-row.cold)*100+.5).."%"}
                table.insert(entries,item)
                Checkout.offer(item,data.offers[id],false,changed)
            end
            end
        elseif event=="Support" then
            kind="Support"
            heading.Text="SUPPORT YATRA    /    Optional"
            details.Visible=true
            details.Position=xy(24,183)
            details.Size=xy(412,93)
            details.Text="Optional support for Yatra development. No gameplay perks. Funds do not go to temples or charities.\nYour count • "..(get("SupportCount") or 0)
            for i,offer in ipairs(data) do
                local item={index=i,color=gold,title="Support Yatra",subtitle="One-time",info="Optional • Game development only. You can buy again."}
                table.insert(entries,item)
                Checkout.offer(item,offer,true,changed)
            end
        else
            kind="Buy"
            heading.Text="TRAIL SUPPLIES   /   "..(get("coins") or 0).." coins"
            for i,row in ipairs(data) do
                table.insert(entries,{index=i,action="Buy",color=colors[i],text=row[1].."\n"..row[2].." coins\n"..tips[i],
                    info=row[1].." · "..tips[i].."\n"..(row[4]>0 and row[4].." kg" or "No pack weight"),cta="Buy · "..row[2].." coins"})
            end
        end
        paint()
        if stock and stock.browse and stock.tab then
            selectRow(entries[4])
            cards[4].BackgroundColor3=rgb(19,105,99)
        end
    end
    kits.Visible=true
end
do
    local rotation=0
    run.RenderStepped:Connect(function(dt)
        if not kits.Visible or not preview.Visible or not gui.Enabled then return end
        rotation=rotation+dt
        lens.CFrame=CFrame.lookAt(Vector3.new(math.sin(rotation)*6.7,1.6,math.cos(rotation)*6.7),Vector3.zero)
    end)
end
local function celebrate()
    for i=1,24 do
        local x=.5+math.random(-30,30)/100
        local star=label(gui,0,0,22,22,"★")
        star.TextColor3=i%2==0 and gold or cream
        star.Position=UDim2.fromScale(.5,.72)
        tween:Create(star,TweenInfo.new(1.6,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),
            {Position=UDim2.fromScale(x,math.random(13,66)/100),Rotation=i*27,TextTransparency=1}):Play()
        game:GetService("Debris"):AddItem(star,1.7)
    end
    local banner=button(gui,0,0,288,58,"KEDAR DOME    /    6,831 m\n+150 coins    •    View postcard   ›",function()
        openJournal("PhotoDome")
    end)
    banner.TextColor3=ink
    banner.BackgroundColor3=gold
    banner.AnchorPoint=Vector2.new(.5,1)
    banner.Position=UDim2.new(.5,0,1,70)
    local lift=gui.AbsoluteSize.X<680 and -115 or -28
    tween:Create(banner,TweenInfo.new(.6,Enum.EasingStyle.Back,Enum.EasingDirection.Out),
        {Position=UDim2.new(.5,0,1,lift)}):Play()
    banner.Activated:Connect(function() banner.Visible=false end)
    task.delay(5,function()
        tween:Create(banner,TweenInfo.new(.35),{Position=UDim2.new(.5,0,1,70)}):Play()
        game:GetService("Debris"):AddItem(banner,.4)
    end)
end
actions.OnClientEvent:Connect(function(event,data,success)
    if event=="ReviewClub" then
        local ok=pcall(function() game:GetService("MarketplaceService"):PromptSubscriptionPurchase(player,data) end)
        tip.Text=ok and "Reopen Club after verification." or "Subscription checkout unavailable."
        return
    elseif event=="SummitNews" then
        if data~=player.UserId and gui.Enabled then
            local toast=widget(gui,"TextLabel","Summit news",0,0,258,36,ink,"★ "..success.." reached Kedar Dome!")
            corner(toast,.5,1,0,-12)
            game:GetService("Debris"):AddItem(toast,4)
        end
        return
    end
    if not gui.Enabled then gui:SetAttribute("ExitPhoto",os.clock()) end
    if event=="Kits" or event=="Support" or event=="Shop" or event=="Page" then counter(event,data)
    elseif event=="CommerceNotice" then
        if kits.Visible then tip.Text=data end
    elseif event=="SupportClosed" and kind=="Support" then kits.Visible=false
    elseif event=="KitResult" and kind=="ChooseSuit" then tip.Text=data kits.Visible=not success
    elseif event=="Postcard" and data=="PhotoDome" then celebrate()
    elseif event=="Postcard" then openJournal(data)
    elseif event=="Result" then tip.Text=data
    elseif event=="Closed" and kind=="Buy" then kits.Visible=false end
end)
player:GetAttributeChangedSignal("SupportCount"):Connect(function()
    if kind=="Support" then
        details.Text=string.gsub(details.Text,"• %d+$","• "..(get("SupportCount") or 0))
    end
end)
for i=2,10 do
    player:GetAttributeChangedSignal("Pass"..i):Connect(function()
        if kind~="ChooseSuit" or not kits.Visible then return end
        if stock and get("Pass"..i)==true then stock.offers[i].owned=true end
        for _,row in ipairs(entries) do
            if not (stock and stock.poles and row.index<4) and row.index==i and get("Pass"..i)==true then
                Checkout.offer(row,{owned=true},false,updater(entries))
                updater(entries)(row)
            end
        end
    end)
end
player:GetAttributeChangedSignal("coins"):Connect(function()
    if kind=="Buy" then heading.Text="TRAIL SUPPLIES   /   "..(get("coins") or 0).." coins" end
end)
menu:GetPropertyChangedSignal("Visible"):Connect(function()
    if menu.Visible then kits.Visible=false end
end)
passport=require(script.Parent:WaitForChild("Passport"))(gui,player,actions,widget,button,label,closePassport)
local scales={}
for _,item in ipairs({guide,stats,menu,note,kits}) do scales[item]=Instance.new("UIScale",item) end
local function layout()
    local small=gui.AbsoluteSize.Y<510 or gui.AbsoluteSize.X<550
    local touch=input.TouchEnabled
    local wide=gui.AbsoluteSize.X>=1140
    local narrow=gui.AbsoluteSize.X<590
    local scale=math.clamp((gui.AbsoluteSize.X-20)/(narrow and 406 or 700),.1,1)
    dockScale.Scale=math.max(.1,wide and 1 or scale)
    corner(dock,0,0,8,wide and 10 or (small and 66 or 78))
    corner(guide,.5,0,0,6)
    scales[stats].Scale=small and .68 or 1
    scales[guide].Scale=small and .82 or 1
    scales[note].Scale=math.min(1,math.max(.68,gui.AbsoluteSize.X/380))
    scales[menu].Scale=math.clamp(math.min((gui.AbsoluteSize.Y-8)/352,(gui.AbsoluteSize.X-10)/322),.6,1)
    scales[kits].Scale=math.max(.1,math.min(1.1,(gui.AbsoluteSize.Y-10)/360,(gui.AbsoluteSize.X-14)/460))
    corner(stats,0,1,8,touch and (small and -128 or -176) or -12)

    local width=math.min(math.floor(90*scale),math.max(44,math.floor((gui.AbsoluteSize.X-108)/3)))
    for i,b in ipairs({sprint,pack,bookButton}) do
        b.Size=xy(width,math.floor(46*scale))
        corner(b,1,0,-8-(i-1)*(width+5),narrow and 117 or wide and 10 or (small and 66 or 78))
    end
    rewardScale.Scale=1
    corner(note,.5,0,0,narrow and 168 or small and 115 or 132)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
layout()
local tags=game:GetService("CollectionService")
local originalTents=setmetatable({},{__mode="k"})
local function tintTent(part)
    originalTents[part]=originalTents[part] or part.Color
    part.Color=get("VIPCamp") and rgb(77,55,124) or originalTents[part]
end
tags:GetInstanceAddedSignal("YatraTent"):Connect(tintTent)
local function tintCamp()
    for _,part in ipairs(tags:GetTagged("YatraTent")) do tintTent(part) end
end
player:GetAttributeChangedSignal("VIPCamp"):Connect(tintCamp)
tintCamp()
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
    marker.Enabled=gui.Enabled and marker.Adornee~=nil and not menu.Visible and not passport.Visible and not journal.Visible and not kits.Visible
end
gui:GetPropertyChangedSignal("Enabled"):Connect(pointToStop)
tags:GetInstanceAddedSignal("YatraStop"):Connect(pointToStop)
tags:GetInstanceRemovedSignal("YatraStop"):Connect(pointToStop)
local function refresh()
    pointToStop()
    header.Text=(get("Altitude") or 1982).." m  •  "..((get("Night") and "☾ " or "")..(get("Weather") or "Dawn")).." • "..(get("coins") or 0).." coins"
    paintJourney()
    local storm=get("RidgeStorm")
    hint.TextColor3=storm=="warn" and rgb(255,199,78) or storm=="gust" and rgb(255,147,122) or rgb(245,241,221)
    hint.Text=get("Hint") or ""
    -- Keep hazard and weather guidance on the second line throughout.
    local km=get("Km") or 0
    if (get("album") or 0)<=1 and not get("stamped") and km<3.1 and not get("LakePercent") then
        if not get("registered") and km<.4 then
            goal.Text="1 / 4   •   Register on the left"
            if km<.1 and (get("FrontIn") or 99)>6 then
                hint.Text=({"Standard","Night","Hardcore"})[(get("mode") or 0)+1].." • Choose mode at sign, then hold Register"
            end
        elseif get("registered") then
            if not get("gear") and km<.4 then goal.Text="2 / 4   •   Hold Browse kits, pick Yellow"
            elseif not get("visited") then goal.Text="3 / 4   •   Read the waterfall note"
            else goal.Text="4 / 4   •   Stamp at Jungle Chatti" end
        end
    end
    if hint.Text=="" then hint.Text="Follow the trail to the next gate" end
    local clip=get("Clip") or ""
    sprint.Text=clip~="" and clip or (get("Running") and "Walk" or "Sprint")
    pack.Text=input.TouchEnabled and "Bag" or "Bag  [B]"
    dot.Visible=get("DailyReady")==true or get("SpinReady")==true
    giftLabel.Text=get("SpinReady") and "Spin!" or get("DailyReady") and "Claim!" or "Daily"
    local f,w=get("snacks") or 0,get("bottles") or 0
    stamps.Text="Passport   "..(get("StampCount") or 0).."/7"..(get("DailyReady") and "   •   Gift" or "")
    story.Text=get("stamped") and "Dadaji shared his last paratha with a traveller here." or
        (get("visited") and "Dadaji stopped by these falls. I heard them too." or "One page left in Dadaji’s old passport.")
    weight.Text=get("gear") and ((f+w+(get("meds") or 0)).."/"..(3+(get("suit") or 1)).." slots  •  "..(get("Weight") or 0).."/"..(3+(get("suit") or 1)).." kg"..(get("repaired") and "  •  Seva ✓" or "")) or "Pick up your kit in Gaurikund"
    buttons.Medicine.Text="Medicine ×"..(get("meds") or 0)
    buttons.Layer.Text="Layer • "..(get("layer") or "none")
    if get("Darshan") then story.Text="Kedarnath • Darshan complete"
    elseif get("delivery")==3 then story.Text="Bheembali • Dadaji brought the first aid kit." end
    local job=get("ErrandHint")
    if job and job~="" then story.Text=job end
    buttons.Eat.Text="Paratha  ×"..f
    buttons.Drink.Text="Water  ×"..w
    buttons.Danda.Text=get("danda") and "Stow danda" or "Use danda"
    buttons.Torch.Text=(get("light") and "Off" or "Torch").." • "..math.ceil(100*(get("Charge") or 0)/(75*((get("suit") or 1)+1))).."%"
    note.Text=get("Notice") or ""
    note.Visible=note.Text~="" and not menu.Visible and not passport.Visible and not journal.Visible and not kits.Visible
end
for _,key in ipairs({"FrontIn","album","ErrandHint","RidgeStorm","Clip","Oxygen","down","suit","mode","Weather","Night","Charge","guide","LakePercent","SaveStatus","StampCount","branch","RidgePercent","DailyReady","SpinReady","Darshan","coins","meds","delivery","layer","Altitude","Goal","Hint","Running","Km","snacks","bottles","visited","gear","danda","stamped","registered","repaired","Weight","light","Notice"}) do
    player:GetAttributeChangedSignal(key):Connect(refresh)
end
menu:GetPropertyChangedSignal("Visible"):Connect(refresh)
journal:GetPropertyChangedSignal("Visible"):Connect(refresh)
kits:GetPropertyChangedSignal("Visible"):Connect(refresh)
passport:GetPropertyChangedSignal("Visible"):Connect(refresh)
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
do
    travel=storage:WaitForChild("StudioTravel",60)
    local admin=widget(gui,"Frame","Tester tools",0,0,404,326,ink)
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
        kits.Visible=false
        admin.Visible=not admin.Visible
    end)
    corner(open,0,0,9,gui.AbsoluteSize.X<590 and 172 or 121)
    local function testerVisibility()
        open.Visible=travel~=nil and (run:IsStudio() or get("YatraTester")==true)
        if not open.Visible then admin.Visible=false end
    end
    player:GetAttributeChangedSignal("YatraTester"):Connect(testerVisibility)
    testerVisibility()
    for i,key in ipairs({"Start","Falls","Next","Back","Top","Rain","Market","Cold","Rescue","Pass","Boards","Ice","Ridge","Dome","Glacier","Lake","Wall","Summit","Asha","Night","Fog","Snow","Clear","Slide","Snowfall","Resume","Refill"}) do
        button(admin,3+(i-1)%4*100,3+math.floor((i-1)/4)*46,97,44,key=="Snowfall" and "Avalanche" or key,function()
            admin.Visible=false
            travel:FireServer(key)
        end)
    end
end
input.InputBegan:Connect(function(key,used)
    if not gui.Enabled then
        if key.KeyCode==Enum.KeyCode.J then gui:SetAttribute("ExitPhoto",os.clock()) end
        return
    end
    if used then return end
    local name=key.KeyCode.Name
    if name=="T" and travel and (run:IsStudio() or get("YatraTester")==true) then travel:FireServer("Top")
    elseif name=="LeftShift" then remote:FireServer()
    elseif name=="J" then openJournal()
    elseif name=="P" then openPassport()
    elseif name=="B" then toggle()
    elseif name=="Q" then actions:FireServer("Danda")
    elseif name=="F" then actions:FireServer("Torch") end
end)
require(script.Parent:WaitForChild("Sky"))(player)

-- The native purchase dialog only opens after an explicit click.
do
    local overlay=Instance.new("ScreenGui")
    overlay.Name="YatraRescue"
    overlay.DisplayOrder=40
    overlay.ResetOnSpawn=false
    overlay.Enabled=false
    overlay.Parent=gui.Parent
    local shade=Instance.new("TextButton",overlay)
    shade.Size=UDim2.fromScale(1,1)
    shade.Text=""
    shade.BackgroundColor3=rgb(10,24,33)
    shade.BackgroundTransparency=.45
    shade.AutoButtonColor=false
    local panel=widget(overlay,"Frame","Mountain rescue",0,0,310,228,ink)
    corner(panel,.5,.5,0,0)
    local caption=label(panel,12,9,286,31,"CHOOSE RESPAWN")
    caption.TextColor3=ink
    caption.BackgroundColor3=gold
    caption.BackgroundTransparency=0
    local explanation=label(panel,14,42,282,48,"")
    local free=button(panel,14,97,282,51,"Last camp  •  FREE",function() actions:FireServer("FreeCamp") end)
    free.BackgroundColor3=rgb(38,112,92)
    local paid
    local price,id,available
    paid=button(panel,14,158,282,51,"",function()
        if available then actions:FireServer("UseRecovery") end
    end)
    paid.BackgroundColor3=rgb(48,72,83)
    local function refreshRescue()
        local state=get("RecoveryState")
        overlay.Enabled=state~=nil
        if not state then return end
        local count=get("RecoveryCredits") or 0
        local preview=run:IsStudio() or get("YatraPreview")==true
        free.Visible=state~="Using"
        available=state=="Choice" and (preview or count>0 or price==16)
        paid.Visible=available
        explanation.Text=state=="Using" and "Checking your recovery credit…"
            or state=="Camp" and "No safe footing nearby. Return to your last camp."
            or available and "Return to camp for free or use a credit for your last safe footing."
            or "Respawn at your last camp for free."
        paid.Text=preview and "Last footing  •  Test preview (free)"
            or count>0 and "Last footing  •  Use 1 credit ("..count.." left)"
            or priceText("Buy 1 recovery credit  •  16 Robux")
        local product=get("RecoveryProduct")
        if not preview and product and id~=product then
            id,price=product,nil
            task.spawn(function()
                local ok,info=pcall(function()
                    return game:GetService("MarketplaceService"):GetProductInfoAsync(product,Enum.InfoType.Product)
                end)
                if id==product and ok and info and info.IsForSale then
                    price=info.PriceInRobux
                    refreshRescue()
                end
            end)
        end
    end
    for _,key in ipairs({"RecoveryState","RecoveryCredits","RecoveryProduct","YatraPreview"}) do
        player:GetAttributeChangedSignal(key):Connect(refreshRescue)
    end
    refreshRescue()
end

