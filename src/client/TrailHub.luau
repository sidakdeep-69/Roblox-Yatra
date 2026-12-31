-- Lives inside the scaled bag. Only update a visible tab.
return function(menu,player,actions,widget,button,label)
    local players=game:GetService("Players")
    local storage=game:GetService("ReplicatedStorage")
    local rgb=Color3.fromRGB
    local ink,gold,green=rgb(17,39,43),rgb(255,192,75),rgb(137,229,187)
    local panel=widget(menu,"Frame","Trail hub",0,0,314,352,ink)
    panel.ZIndex=15
    panel.Visible=false
    panel.Active=true
    panel.BackgroundTransparency=0
    local tabs,pages,render={},{},{}
    local selected=1
    local function get(key) return player:GetAttribute(key) or 0 end
    local function refresh()
        if not panel.Visible then return end
        for i,tab in ipairs(tabs) do
            tab.BackgroundColor3=i==selected and gold or rgb(34,80,81)
            tab.TextColor3=i==selected and ink or Color3.new(1,1,1)
            pages[i].Visible=i==selected
        end
        render[selected]()
    end
    for i,name in ipairs({"Gear","Summits","Week"}) do
        pages[i]=widget(panel,"Frame",name,8,52,298,242)
        tabs[i]=button(panel,8+101*(i-1),7,96,40,name,function() selected=i refresh() end)
    end
    local gear,peaks,week=table.unpack(pages)
    local tips=label(gear,3,1,292,31,"")
    tips.TextColor3=gold
    local picks={}
    for i,row in ipairs({{"PackTint","PackFinish","Pack",{"Amber","Forest","Icefall"}},
        {"PoleTint","PoleFinish","Danda",{"Cedar","Jade","Frost"}}}) do
        local y=32+(i-1)*69
        label(gear,0,y,298,21,row[3])
        for col,name in ipairs(row[4]) do
            local id=col-1
            local item={attr=row[2],id=id,name=name}
            item.ui=button(gear,101*id,y+22,95,43,name,function()
                if item.locked then
                    tips.Text=id==1 and "Collect 3 passport stamps" or "Collect 7 stamps or stamp Kedar Dome"
                    return
                end
                actions:FireServer(row[1],id)
                menu.Visible=false
            end)
            picks[#picks+1]=item
        end
    end
    label(gear,0,171,298,22,"Pass finishes   /   Kit desk")
    for i,row in ipairs({{8,"Copper danda"},{10,"Royal VIP"}}) do
        button(gear,151*(i-1),195,146,42,row[2],function()
            actions:FireServer("Pole",row[1])
            menu.Visible=false
        end)
    end
    render[1]=function()
        tips.Text="Valley kit  •  Tap a locked style for details"
        local choice=get("ActiveAccent")
        for _,item in ipairs(picks) do
            local overridden=choice==10 or (item.attr=="PackFinish" and choice==7) or (item.attr=="PoleFinish" and choice==8)
            local active=get(item.attr)==item.id and not overridden
            item.locked=(item.id==1 and get("album")<3) or (item.id==2 and get("album")<7 and get("summits")==0)
            item.ui.Text=(item.locked and "Locked • " or active and "✓ " or "")..item.name
            item.ui.TextColor3=item.locked and rgb(192,208,202) or active and gold or green
        end
    end
    local header=label(peaks,0,0,298,32,"")
    header.TextColor3=gold
    local ranks={}
    for i=1,5 do
        ranks[i]=widget(peaks,"TextLabel","Place"..i,0,35+33*(i-1),298,30,rgb(32,66,69),"")
    end
    local score=label(peaks,0,203,298,36,"")
    local function ranking()
        local board=storage:FindFirstChild("YatraLeaders")
        local global=board and board:GetAttribute("Ready")
        local rows={}
        if global then
            for i=1,5 do rows[i]=board:GetAttribute("Row"..i) end
        else
            local list=players:GetPlayers()
            local function value(q) return q:GetAttribute("SavedSummits") or q:GetAttribute("summits") or 0 end
            table.sort(list,function(a,b) return value(a)>value(b) end)
            for i=1,math.min(5,#list) do
                local q=list[i]
                rows[i]="@"..q.Name.."   •   "..value(q)
            end
        end
        header.Text=global and "KEDAR DOME   /   WORLD TOP 5" or "KEDAR DOME   /   THIS SERVER"
        for i,line in ipairs(ranks) do
            line.Text=rows[i] and ("#"..i.."    "..rows[i]) or (i==1 and "No recorded summits yet" or "—")
        end
        score.Text="Your summits   •   "..get("summits")
    end
    render[2]=ranking
    local title=label(week,0,0,298,33,"THE ASCENT   /   +250 COINS")
    title.TextColor3=gold
    local checks={}
    local milestones={"Reach Mirror Lake","Reach the upper pitch","Stamp Kedar Dome"}
    for i,name in ipairs(milestones) do
        checks[i]=widget(week,"TextLabel","Milestone",0,36+(i-1)*40,298,36,rgb(32,66,69),name)
    end
    local status=label(week,3,157,292,40,"")
    local other=label(week,3,200,292,41,"")
    render[3]=function()
        local mask=get("ExpeditionMask")
        for i,line in ipairs(checks) do
            local done=math.floor(mask/2^(i-1))%2==1
            line.TextColor3=done and green or rgb(247,240,220)
            line.Text=(done and "✓  " or "○  ")..milestones[i]
        end
        status.Text=mask==7 and "✓  250 coins awarded this week" or "Register and ascend by Monday 00:00 UTC"
        other.Text=player:GetAttribute("WeeklyGoal") or ""
    end
    button(panel,10,299,294,44,"Back to bag",function() panel.Visible=false end)
    button(menu,184,6,68,36,"Hub",function() panel.Visible=true refresh() end)
    menu:GetPropertyChangedSignal("Visible"):Connect(function() panel.Visible=false end)
    for _,key in ipairs({"album","summits","ActiveAccent","PackFinish","PoleFinish","ExpeditionMask","WeeklyGoal"}) do
        player:GetAttributeChangedSignal(key):Connect(refresh)
    end
    local serial=0
    panel:GetPropertyChangedSignal("Visible"):Connect(function()
        serial=serial+1
        local ticket=serial
        while panel.Visible and ticket==serial do
            if selected==2 then ranking() end
            task.wait(3)
        end
    end)
end
