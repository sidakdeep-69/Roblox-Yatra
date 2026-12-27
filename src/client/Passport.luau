-- The client only displays replicated progress and requests a daily claim.
local pages={
    {"Gaurikund","Register at the desk on the left.","Dadaji tucked a bus ticket here. On the back he wrote, ‘Start slow, beta.’"},
    {"Jungle Chatti","Read the waterfall note. Visit the stamp desk before the bridge.","He shared his last paratha here. Meena remembered his laugh."},
    {"Bheembali","Cross the bridge and pass under the Bheembali arch.","In the clinic ledger I found his name beside a delivery of bandages."},
    {"Rambara","Follow the marked trail through Rambara.","He drew a little bell beside the path. A mule had followed him to lunch."},
    {"Linchauli","Reach the Linchauli gate.","He waited out the cold with three strangers. By morning they were friends."},
    {"Base Camp","Check in under the Base Camp arch.","A thumbprint of soot marks the page. His last cup of chai before dawn."},
    {"Kedarnath","Finish the six earlier stops and take darshan inside the hall.","Dadaji left this page for me. I carried his passport all the way."},
    {"Bhim Shila","Walk behind the main hall and visit the stone.","His pencil sketch finally makes sense. I stood where he stood."},
    {"Bhairavnath","Leave by the right wall. Follow the ridge past the tea shelter.","From the ridge the temple lamps looked like a handful of stars."}
}
local awards={
    {"First Steps","Register at Gaurikund."},
    {"Seva","Mend the rope and deliver the medical parcel."},
    {"Homecoming","Finish a registered trek with darshan."},
    {"Explorer","Visit both optional landmarks."}
}
return function(parent,player,remote,widget,button,label,close)
    local rgb=Color3.fromRGB
    local paper,ink,teal,rust=rgb(246,233,204),rgb(37,58,55),rgb(32,93,87),rgb(149,63,38)
    local page=widget(parent,"Frame","Passport",0,0,388,391,paper)
    page.AnchorPoint=Vector2.new(.5,.5)
    page.Position=UDim2.fromScale(.5,.5)
    page.BackgroundTransparency=0
    page.Visible=false
    local scale=Instance.new("UIScale",page)
    local function size()
        scale.Scale=math.min(1.15,(parent.AbsoluteSize.X-12)/388,(parent.AbsoluteSize.Y-10)/391)
    end
    size()
    parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(size)
    local function words(x,y,w,h,str)
        local t=label(page,x,y,w,h,str)
        t.TextColor3=ink
        return t
    end
    local function attr(k) return player:GetAttribute(k) end
    local function count() return attr("album") or 0 end
    local function earned(i)
        if i<=7 then return count()>=i end
        if i==8 then return attr("stone") end
        return attr("ridge")
    end
    local function badge(i)
        if i==1 then return count()>0 end
        if i==2 then return attr("everRepaired") and attr("everDelivered") end
        if i==3 then return (attr("trips") or 0)>0 end
        return earned(8) and earned(9)
    end
    local selection=1
    local summary=words(8,7,249,37,"")
    button(page,259,5,57,40,"Bag",function() close(true) end)
    button(page,320,5,61,40,"Close",function() close(false) end)
    local stamps,ribbons={},{}
    local memory=words(12,201,364,44,"")
    memory.TextColor3=rust
    local save=words(8,351,372,30,"")
    button(page,239,301,139,46,"Back to checkpoint\nFree",function()
        remote:FireServer("ReturnToGate")
        close(false)
    end)
    local gift=button(page,10,301,224,46,"Daily gift",function()
        if attr("DailyReady") then remote:FireServer("Daily") end
    end)
    local function update()
        summary.Text="YATRA   /   "..(attr("StampCount") or 0).." of 7 this trek\nBest "..count().."/7  •  Completed "..(attr("trips") or 0)
        if (attr("summits") or 0)>0 then
            summary.Text=summary.Text.."\nKedar Dome  ★  "..attr("summits").." summits   •   "..(attr("returns") or 0).." returns"
        end
        for i,b in ipairs(stamps) do
            b.BackgroundColor3=earned(i) and teal or rgb(221,208,180)
            b.TextColor3=earned(i) and paper or ink
            b.Text=(earned(i) and "✓ " or "")..pages[i][1]..(i>7 and "\nOptional" or "")
            b.BorderSizePixel=0
        end
        for i,b in ipairs(ribbons) do
            b.BackgroundColor3=badge(i) and rust or rgb(221,208,180)
            b.TextColor3=badge(i) and paper or ink
            b.Text=(badge(i) and "★ " or "")..awards[i][1]
        end
        if selection<=9 then
            local row=pages[selection]
            memory.Text=row[1].."  •  "..row[earned(selection) and 3 or 2]
        else
            local a=awards[selection-9]
            memory.Text=a[1].."  •  "..a[2]
        end
        local ready=attr("DailyReady")
        gift.Text=ready and "Daily gift  •  +50 coins" or "Gift claimed\nResets at 00:00 UTC"
        gift.BackgroundColor3=ready and teal or ink
        save.Text=(attr("SaveStatus") or "Loading…").."   /   "..(attr("coins") or 0).." coins"
    end
    for i=1,9 do
        stamps[i]=button(page,10+124*((i-1)%3),49+50*math.floor((i-1)/3),120,46,"Stamp",function()
            selection=i
            update()
        end)
    end
    for i=1,4 do
        ribbons[i]=button(page,10+93*(i-1),250,89,42,"Badge",function()
            selection=i+9
            update()
        end)
    end
    for _,key in ipairs({"summits","returns","album","StampCount","trips","stone","ridge","everRepaired","everDelivered","DailyReady","SaveStatus","coins"}) do
        player:GetAttributeChangedSignal(key):Connect(update)
    end
    page:GetPropertyChangedSignal("Visible"):Connect(function()
        if page.Visible then
            selection=math.max(1,attr("StampCount") or 0)
            update()
        end
    end)
    update()
    return page
end
