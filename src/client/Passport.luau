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
    local page=widget(parent,"Frame","Passport",0,0,504,378,teal)
    page.AnchorPoint=Vector2.new(.5,.5)
    page.Position=UDim2.fromScale(.5,.5)
    page.BackgroundTransparency=0
    page.Visible=false
    local scale=Instance.new("UIScale",page)
    local function size()
        scale.Scale=math.min(1.15,(parent.AbsoluteSize.X-12)/504,(parent.AbsoluteSize.Y-10)/378)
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
    local tween=game:GetService("TweenService")
    local gold=rgb(255,200,62)
    local function card(host,x,y,w,h,c)
        local o=widget(host,"Frame","Paper",x,y,w,h,c)
        o.BackgroundTransparency=0
        return o
    end
    local function edge(o,c,w)
        local line=Instance.new("UIStroke",o)
        line.Color,line.Thickness,line.ApplyStrokeMode=c,w,Enum.ApplyStrokeMode.Border
    end
    local function title(o)
        o.Font=Enum.Font.GothamBlack
        o:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize=21
        return o
    end
    edge(page,ink,3)
    card(page,8,7,488,42,gold)
    title(words(14,9,266,37,"YATRA  •  PASSPORT"))
    button(page,288,10,122,35,"★  Daily gifts",function() page:SetAttribute("Gifts",true) end)
    button(page,416,10,75,35,"Close",function() close(false) end)
    card(page,9,55,241,268,paper)
    card(page,254,55,241,268,rgb(255,245,219))
    local photos={}
    pages[10]={"Jhula","Cross the suspension bridge on the way to Bheembali.","The planks swayed under my boots. I heard the river between every step."}
    pages[11]={"Mirror Lake","Find the glacier lake tripod.","The mountains doubled in the blue water."}
    pages[12]={"Kedar Dome","Stamp the summit at 6,831 m.","I turned back toward Kedarnath. Clouds filled the valley."}
    local n=1
    local function has(i)
        if i==10 then return earned(3) end
        if i>10 then return (attr(i==11 and "mirror" or "summits") or 0)>0 end
        return earned(i)
    end
    local name=title(words(18,60,223,32,""))
    local seal=words(60,103,139,65,"")
    seal.Rotation=-8
    edge(seal,teal,2)
    local story=words(23,178,213,66,"")
    local summary=words(17,243,225,32,"")
    local badgeButton
    local award=1
    badgeButton=button(page,21,278,217,36,"",function()
        award=award%4+1
        badgeButton.Text=(badge(award) and "★ " or "")..awards[award][1].."  ›"
        story.Text=awards[award][2]
    end)
    local frame=card(page,268,69,213,159,rgb(255,254,248))
    edge(frame,rgb(206,183,144),1)
    local image=widget(frame,"ImageLabel","Snapshot",6,6,201,125)
    image.ScaleType=Enum.ScaleType.Crop
    local empty=card(frame,6,6,201,125,teal)
    empty.ClipsDescendants=true
    local drawn
    local function postcard()
        if drawn==n then return end
        drawn=n
        empty:ClearAllChildren()
        empty.BackgroundColor3=({rgb(249,170,116),rgb(113,191,211),rgb(162,159,202)})[1+n%3]
        local function patch(x,y,w,h,c)
            local p=Instance.new("Frame",empty)
            p.BorderSizePixel=0
            p.Position=UDim2.fromOffset(math.floor(x),math.floor(y))
            p.Size=UDim2.fromOffset(math.ceil(w),h)
            p.BackgroundColor3=c
            return p
        end
        Instance.new("UICorner",patch(15+n*37%149,9,26,26,rgb(255,234,163))).CornerRadius=UDim.new(1,0)
        for j=1,4 do
            local x=j*55-30
            local top=13+(j*23+n*7)%33
            for i=0,27 do
                local w=3+i*(j%2==0 and 6 or 8)
                patch(x-w/2,top+i*3,w,3,i<4 and paper or j%2==1 and rgb(79,105,135) or rgb(53,85,99))
            end
        end
        patch(0,94,201,31,n==12 and paper or rgb(65,141,157))
        if n==10 or n==3 then
            for _,x in ipairs({14,181}) do patch(x,52,5,64,ink) end
            for i=0,21 do
                local y=65+17*math.sin(i/21*math.pi)
                patch(15+i*8,y,9,2,gold)
                patch(15+i*8,y+2,1,13,ink)
                patch(15+i*8,y+15,9,4,rust)
            end
        elseif n>=6 and n<=9 then
            patch(82,60,38,52,paper)
            patch(75,55,52,7,ink)
            patch(98,29,3,26,gold)
            patch(101,29,17,9,rust)
            for i=1,7 do patch(97-i*3,35+i*3,7+i*6,3,teal) end
            patch(93,84,16,28,rust)
        elseif n==12 or n==11 then
            patch(110,53,3,58,ink)
            patch(113,54,29,14,rust)
        else
            for i=0,5 do
                local x=i*33+13
                local y=51+(n+i*13)%26
                patch(x,y,4,109-y,rust)
                for k=1,6 do patch(x-2*k,y+5*k,4*k+4,6,teal) end
            end
        end
    end
    local caption=label(frame,4,132,205,24,"")
    caption.TextColor3=ink
    local info=words(260,277,230,39,"")
    local function show()
        local got=has(n)
        name.Text=pages[n][1]
        seal.Text=(got and "★  YATRA  ★\n" or "UNSTAMPED\n")..string.upper(name.Text)
        seal.TextColor3=got and teal or rust
        seal.UIStroke.Color=seal.TextColor3
        story.Text=pages[n][got and 3 or 2]
        summary.Text=(attr("StampCount") or 0).."/7 this trek  •  "..count().."/7 best  •  "..(attr("summits") or 0).." peaks"
        badgeButton.Text=(badge(award) and "★ " or "")..awards[award][1].."  ›"
        image.Image=photos[n] or ""
        empty.Visible=not photos[n]
        if empty.Visible then postcard() end
        caption.Text=photos[n] and "Tap to enlarge  •  "..pages[n][1] or player.DisplayName.."   /   "..n.." of 12"
        info.Text="Session photos  •  "..(attr("trips") or 0).." trips\n"..(attr("SaveStatus") or "Loading…")
    end
    local turning=false
    local function turn(step)
        if turning then return end
        turning=true
        local leaf=card(page,252,55,241,268,rgb(231,210,167))
        leaf.ZIndex=5
        leaf.AnchorPoint=Vector2.new(step==1 and 0 or 1,0)
        local function fold(w)
            local anim=tween:Create(leaf,TweenInfo.new(.14),{Size=UDim2.fromOffset(w,268)})
            anim:Play()
            anim.Completed:Wait()
        end
        fold(1)
        n=(n-1+step)%#pages+1
        show()
        leaf.AnchorPoint=Vector2.new(step==1 and 1 or 0,0)
        fold(241)
        leaf:Destroy()
        turning=false
    end
    -- Browse only captured pages without changing the open stamp page.
    local album=widget(parent,"Frame","Trail album",0,0,1,1,ink)
    album.Size=UDim2.fromScale(1,1)
    album.Visible=false
    album.Active=true
    album.ZIndex=40
    local printView=widget(album,"ImageLabel","Full photo",0,0,1,1)
    printView.Size=UDim2.new(1,0,1,-60)
    printView.ScaleType=Enum.ScaleType.Fit
    local strip=widget(album,"Frame","Photo controls",0,0,304,50,ink)
    strip.AnchorPoint=Vector2.new(.5,1)
    strip.Position=UDim2.fromScale(.5,1)
    local location=label(strip,47,3,134,41,"")
    local focus=1
    local function browse(step)
        for _=1,#pages do
            focus=(focus+step-1)%#pages+1
            if photos[focus] then
                printView.Image=photos[focus]
                location.Text=pages[focus][1]
                album.Visible=true
                return
            end
        end
    end
    button(strip,2,3,42,41,"‹",function() browse(-1) end)
    button(strip,184,3,42,41,"›",function() browse(1) end)
    button(strip,230,3,72,41,"Done",function() album.Visible=false end)
    local expand=button(frame,6,6,201,149,"",function()
        if photos[n] and not turning then focus=n browse(0) end
    end)
    expand.BackgroundTransparency=1
    expand:FindFirstChildOfClass("UIStroke").Enabled=false
    button(page,269,234,211,40,"Take photo for this page",function()
        local slot=n
        local token={}
        photos.pending=token
        local function finish(id)
            if photos.pending~=token then return end
            photos.pending=nil
            parent.Enabled=true
            if id then photos[slot]=id show() else info.Text="Camera unavailable • Try again" end
        end
        parent.Enabled=false
        task.delay(5,finish)
        task.wait(.12)
        if not pcall(function() game:GetService("CaptureService"):CaptureScreenshot(finish) end) then finish() end
    end)
    button(page,9,330,84,40,"‹ Back",function() turn(-1) end)
    button(page,98,330,79,40,"Bag",function() close(true) end)
    button(page,182,330,222,40,"Free return to checkpoint",function() remote:FireServer("ReturnToGate") close(false) end)
    button(page,409,330,86,40,"Next ›",function() turn(1) end)
    local gifts=card(page,0,0,504,378,rgb(46,42,90))
    gifts.ZIndex=8
    gifts.Visible=false
    card(gifts,7,7,490,46,gold)
    title(label(gifts,15,8,370,44,"★  DAILY TRAIL TREASURE  ★")).TextColor3=ink
    button(gifts,392,12,98,35,"Passport",function() page:SetAttribute("Gifts",false) end)
    local tiles={}
    for i,value in ipairs({50,75,100,125,150,200,350}) do
        local last=i==7
        local tile=card(gifts,15+119*((i-1)%4),65+88*math.floor((i-1)/4),last and 231 or 111,78,rgb(103,80,178))
        edge(tile,ink,2)
        label(tile,4,3,last and 223 or 103,23,last and "DAY 7   •   JACKPOT" or "DAY "..i)
        local prize=title(label(tile,4,26,last and 223 or 103,46,"🪙 +"..value))
        prize.Rotation=i%2==0 and 4 or -4
        tiles[i]=tile
    end
    local quest=label(gifts,10,235,484,55,"")
    local wheel=card(gifts,0,0,504,378,rgb(46,42,90))
    wheel.ZIndex=10
    wheel.Visible=false
    wheel.Active=true
    card(wheel,7,7,490,46,gold)
    title(label(wheel,10,9,335,42,"★  DAILY TRAIL SPIN  ★")).TextColor3=ink
    button(wheel,350,12,138,35,"‹ Daily gifts",function() wheel.Visible=false end)
    local disc=card(wheel,138,74,228,228,rgb(31,26,74))
    disc.UICorner.CornerRadius=UDim.new(.5,0)
    edge(disc,gold,4)
    local chips={}
    local prizes={25,50,35,75,25,50,35,100}
    for i,v in ipairs(prizes) do
        local a=math.rad(45*(i-1))
        local chip=card(disc,89+83*math.sin(a),94-83*math.cos(a),50,40,
            i==8 and gold or i%2==0 and rgb(80,226,194) or rgb(192,172,255))
        chips[i]=chip
        title(label(chip,2,1,46,38,"+"..v)).TextColor3=ink
    end
    disc:GetPropertyChangedSignal("Rotation"):Connect(function()
        for _,chip in ipairs(chips) do chip.Rotation=-disc.Rotation end
    end)
    local pointer=title(label(wheel,226,51,52,31,"▼"))
    pointer.TextColor3=gold
    pointer.ZIndex=3
    local result=title(label(wheel,195,157,114,62,"COINS"))
    result.TextColor3=gold
    local pending,rolling=false,false
    local previousSpin
    local openSpin=title(button(gifts,304,301,184,60,"Free spin",function() wheel.Visible=true end))
    openSpin.BackgroundColor3=rgb(77,230,194)
    openSpin.TextColor3=ink
    local spin=title(button(wheel,47,316,410,48,"Spin",function()
        if pending or rolling or not attr("SpinReady") then return end
        previousSpin=attr("SpinResult") or 0
        pending=true
        result.Text="Rolling…"
        remote:FireServer("Spin")
        task.delay(4,function()
            if pending then pending=false result.Text="Try again" end
        end)
    end))
    spin.BackgroundColor3=gold
    spin.TextColor3=ink
    local function spinState()
        local ready=attr("SpinReady")
        openSpin.Text=ready and "★ Free spin" or "View spin"
        spin.Text=ready and "SPIN FREE  •  Once a day" or "Next spin at 00:00 UTC"
        if rolling then return end
        local slot=(attr("SpinResult") or 0)%10
        if ready then
            if not pending then result.Text="COINS" end
        elseif prizes[slot] then
            local target=(360-45*(slot-1))%360
            local function finish()
                rolling=false
                disc.Rotation=target
                result.Text="+"..prizes[slot].." coins"
            end
            if pending then
                pending=false
                rolling=true
                local turnWheel=tween:Create(disc,TweenInfo.new(2.8,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Rotation=1440+target})
                turnWheel.Completed:Once(finish)
                turnWheel:Play()
            else finish() end
        end
    end
    local function syncSpin()
        if pending and (attr("SpinReady") or attr("SpinResult")==previousSpin) then return end
        spinState()
    end
    player:GetAttributeChangedSignal("SpinReady"):Connect(syncSpin)
    player:GetAttributeChangedSignal("SpinResult"):Connect(syncSpin)
    spinState()
    local claim=title(button(gifts,16,301,276,60,"Claim",function()
        if attr("DailyReady") then remote:FireServer("Daily") end
    end))
    edge(claim,ink,3)
    local function refresh()
        local ready=attr("DailyReady")
        local index=attr("GiftIndex") or 0
        if ready and index==7 then index=0 end
        for i,tile in ipairs(tiles) do
            tile.BackgroundColor3=i<=index and teal or ready and i==index+1 and rgb(214,86,49) or rgb(94,74,157)
            tile.UIStroke.Color=ready and i==index+1 and gold or ink
        end
        local bonus=attr("GiftBonus") or 0
        local base=({50,75,100,125,150,200,350})[index+1] or 50
        claim.Text=ready and ("Claim +"..math.floor(base*(100+bonus)/100).." coins  •  Streak +"..bonus.."%") or "Collected!   •   Resets 00:00 UTC"
        claim.BackgroundColor3=ready and gold or teal
        claim.TextColor3=ready and ink or paper
        quest.Text=(attr("QuestDone") and "✓ Checkpoint bonus collected" or "Claim today’s gift, then pass a new registered gate for +100").."\nWeekly • "..(attr("WeekCount") or 0).."/3 challenge days for +250  |  "..(attr("coins") or 0).." coins"
        show()
    end
    page:GetAttributeChangedSignal("Gifts"):Connect(function() gifts.Visible=page:GetAttribute("Gifts")==true wheel.Visible=false refresh() end)
    page:GetPropertyChangedSignal("Visible"):Connect(function()
        if page.Visible then refresh() else album.Visible=false page:SetAttribute("Gifts",false) end
    end)
    for _,key in ipairs({"GiftBonus","DailyReady","WeekCount","QuestDone","GiftIndex","coins","StampCount","summits","mirror","album","SaveStatus","ridge","stone"}) do
        player:GetAttributeChangedSignal(key):Connect(refresh)
    end
    refresh()
    return page
end

