-- A compact field book, built entirely from UI primitives.
local rgb=Color3.fromRGB
local cards={
    {"PhotoFalls","Mandakini","Tripod at the falls • 25","Dadaji wrote that the spray reached all the way across the path.",rgb(146,198,187),rgb(41,98,79)},
    {"PhotoPeak","Base Camp","Tripod by the gate • 35","The first light found the summit while our camp was still blue.",rgb(255,183,126),rgb(91,84,112)},
    {"PhotoLake","Mirror Lake","Glacial lake tripod • 70","A strip of blue between the moraine and an empty sky.",rgb(133,202,227),rgb(44,99,122)},
    {"PhotoDome","Kedar Dome","Stamp the summit • 150","The valley looked small from here. We still had the descent ahead.",rgb(193,184,226),rgb(59,72,109)}
}
local function count(bits)
    return bits%2+math.floor(bits/2)%2+math.floor(bits/4)%2
end
return function(parent,player,widget,button,label)
    local ink,paper,teal,muted=rgb(31,56,57),rgb(249,239,213),rgb(24,97,94),rgb(216,208,186)
    local page=widget(parent,"Frame","Field journal",0,0,396,375,paper)
    page.BackgroundTransparency=0
    page.AnchorPoint=Vector2.new(.5,.5)
    page.Position=UDim2.fromScale(.5,.5)
    page.Visible=false
    local scale=Instance.new("UIScale",page)
    local function size()
        scale.Scale=math.max(.1,math.min(1.17,(parent.AbsoluteSize.X-12)/396,(parent.AbsoluteSize.Y-10)/375))
    end
    size()
    parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(size)
    local function caption(x,y,w,h)
        local txt=label(page,x,y,w,h,"")
        txt.TextColor3=ink
        txt.TextXAlignment=Enum.TextXAlignment.Left
        return txt
    end
    widget(page,"Frame","Field notes",6,4,384,38,rgb(255,200,62))
    local heading=caption(15,6,243,36)
    button(page,325,6,61,38,"Close",function() page.Visible=false end)
    -- Players choose their own framing. Capture is opt-in and independent
    -- of coin awards and saved postcard IDs. Never read the gallery.
    local pending=false
    local shutter
    local token=0
    local overlay=Instance.new("ScreenGui")
    overlay.Name="YatraCamera"
    overlay.ResetOnSpawn=false
    overlay.DisplayOrder=30
    overlay.Parent=parent.Parent
    local restore
    local prompts=game:GetService("ProximityPromptService")
    local cameraBar=widget(overlay,"Frame","Camera controls",0,0,275,54,ink)
    cameraBar.AnchorPoint=Vector2.new(.5,1)
    cameraBar.Position=UDim2.new(.5,0,1,-10)
    cameraBar.Visible=false
    local function exitPhoto()
        token=token+1
        pending=false
        cameraBar.Visible=false
        if restore then
            parent.Enabled=restore.hud
            prompts.Enabled=restore.prompts
            if restore.party and restore.party.Parent then restore.party.Enabled=restore.enabled end
            restore=nil
        end
    end
    player.CharacterRemoving:Connect(exitPhoto)
    player:GetAttributeChangedSignal("FallUntil"):Connect(exitPhoto)
    player:GetAttributeChangedSignal("RidgeStorm"):Connect(function()
        local storm=player:GetAttribute("RidgeStorm")
        if storm=="warn" or storm=="gust" then exitPhoto() end
    end)
    parent:GetAttributeChangedSignal("ExitPhoto"):Connect(exitPhoto)
    local function startPhoto()
        local storm=player:GetAttribute("RidgeStorm")
        if restore or player:GetAttribute("FallUntil") or storm=="warn" or storm=="gust" then return end
        page.Visible=false
        local party=parent.Parent:FindFirstChild("YatraParty")
        restore={hud=parent.Enabled,prompts=prompts.Enabled,party=party,enabled=party and party.Enabled}
        if party then party.Enabled=false end
        prompts.Enabled=false
        parent.Enabled=false
        shutter.Text="Take photo"
        cameraBar.Visible=true
    end
    button(page,263,6,57,38,"Photo",startPhoto)
    parent:GetAttributeChangedSignal("StartPhoto"):Connect(startPhoto)
    button(cameraBar,178,5,92,44,"Cancel",exitPhoto)
    local function take()
        if pending or not restore or shutter.Text~="Take photo" then return end
        pending=true
        token=token+1
        local current=token
        cameraBar.Visible=false
        shutter.Text="Taking photo…"
        local function finish(msg)
            if token~=current then return end
            if not pending then return end
            pending=false
            cameraBar.Visible=true
            shutter.Text=msg
            task.delay(2,function()
                if token==current then
                    shutter.Text="Take photo"
                    exitPhoto()
                end
            end)
        end
        task.delay(15,function()
            if token==current and pending then finish("Capture timed out") end
        end)
        local ok=pcall(function()
            game:GetService("RunService").RenderStepped:Wait()
            if token~=current then return end
            local service=game:GetService("CaptureService")
            service:TakeScreenshotCaptureAsync(function(result,shot)
                if token~=current or not pending then return end
                if result~=Enum.ScreenshotCaptureResult.Success or not shot then
                    finish("Photo unavailable")
                    return
                end
                local offered=pcall(function()
                    service:PromptSaveCapturesToGallery({shot},function(results)
                        for _,saved in pairs(results) do
                            if saved then finish("Photo saved") return end
                        end
                        finish("Not saved")
                    end)
                end)
                if not offered then finish("Gallery unavailable") end
            end)
        end)
        if not ok then finish("Photo unavailable") end
    end
    shutter=button(cameraBar,5,5,167,44,"Take photo",take)
    page:GetPropertyChangedSignal("Visible"):Connect(function()
        if page.Visible then exitPhoto() end
    end)
    local pic=widget(page,"Frame","Postcard",12,50,372,106,muted)
    pic.ClipsDescendants=true
    local function patch(x,y,w,h,col,angle)
        local p=Instance.new("Frame",pic)
        p.BorderSizePixel=0
        p.Position=UDim2.fromOffset(x,y)
        p.Size=UDim2.fromOffset(w,h)
        p.Rotation=angle or 0
        p.BackgroundColor3=col
        return p
    end
    local sun=patch(280,10,32,32,rgb(255,237,179))
    Instance.new("UICorner",sun).CornerRadius=UDim.new(1,0)
    local ridges={}
    for j,row in ipairs({{55,24},{225,37},{147,10},{321,60}}) do
        -- Triangles built from horizontal bands stay clipped on small screens.
        for h=0,14 do
            local wid=6+h*17
            local block=patch(row[1]-wid/2,row[2]+h*5,wid,5,paper)
            if h>2 then table.insert(ridges,block) end
        end
    end
    local water=patch(0,84,372,22,rgb(73,150,163))
    for j=0,5 do patch(18+51*j,89+j%3*5,29,2,rgb(207,227,214)) end
    local text=widget(pic,"TextLabel","Postmark",8,65,148,32,ink,"")
    local captionLine=caption(14,158,368,38)
    local quest=caption(15,249,365,38)
    local trek=caption(15,290,365,36)
    local weather=caption(15,330,365,35)
    local tabs={}
    local selected=1
    local function get(k) return player:GetAttribute(k) end
    local function refresh()
        local total=0
        for i,row in ipairs(cards) do
            local got=(get(({PhotoLake="mirror",PhotoDome="summits"})[row[1]] or ("p"..string.sub(row[1],2))) or 0)>0
            if got then total=total+1 end
            tabs[i].BackgroundColor3=i==selected and teal or muted
            tabs[i].TextColor3=i==selected and paper or ink
            tabs[i].Text=(got and "✓ " or "")..row[2]
        end
        local row=cards[selected]
        local got=(get(({PhotoLake="mirror",PhotoDome="summits"})[row[1]] or ("p"..string.sub(row[1],2))) or 0)>0
        pic.BackgroundColor3=got and row[5] or muted
        for _,block in ipairs(ridges) do block.BackgroundColor3=got and row[6] or rgb(154,154,146) end
        water.BackgroundColor3=got and rgb(73,150,163) or rgb(129,138,134)
        sun.Position=UDim2.fromOffset(280-(selected-1)*68,9+selected*4)
        text.Text=got and row[2] or "Find this view"
        captionLine.Text=got and row[4] or row[3].." coins"
        heading.Text="FIELD JOURNAL    /    "..total.." of 4 postcards"
        local asha=({"Meet Asha at Rambara","Ring the orange bell at 9.9 km","Find Tara at Linchauli","Asha is home ✓"})[(get("guide") or 0)+1]
        quest.Text=asha.."   •   Litter "..count(get("cleanup") or 0).."/3\n"..(get("spring")==1 and "Spring visited ✓" or "Hot spring • Behind the Gaurikund gate")
        local name=({"Standard","Night","Hardcore"})[(get("mode") or 0)+1]
        trek.Text=name.."   /   Night wins "..(get("nightWins") or 0).."   •   Hardcore wins "..(get("hardWins") or 0).."\n"..(get("registered") and "Mode locked until Trek Again" or "Change mode by the Gaurikund sign before registering")
        weather.Text=(get("Weather") or "Clear").."  →  "..(get("Front") or "…").." in "..(get("FrontIn") or 0).."s    /    Torch "..(get("Charge") or 0).."/"..(75*((get("suit") or 1)+1)).."\nSwitch off at a gate to recharge, or visit a fire."
    end
    for i=1,4 do
        tabs[i]=button(page,12+(i-1)*94,198,90,45,"",function() selected=i refresh() end)
    end
    for _,key in ipairs({"photoFalls","photoPeak","mirror","summits","suit","spring","guide","cleanup","Weather","Front","FrontIn","Charge","mode","registered","hardWins","nightWins"}) do
        player:GetAttributeChangedSignal(key):Connect(function() if page.Visible then refresh() end end)
    end
    local function show(id)
        for i,row in ipairs(cards) do if row[1]==id then selected=i end end
        page.Visible=true
        refresh()
    end
    local tags=game:GetService("CollectionService")
    local function hide(piece)
        local bit=piece:GetAttribute("Bit")
        if not bit then return end
        local done=math.floor((get("cleanup") or 0)/bit)%2==1
        if piece:IsA("ProximityPrompt") then piece.Enabled=not done
        else piece.LocalTransparencyModifier=done and 1 or 0 end
    end
    tags:GetInstanceAddedSignal("YatraLitter"):Connect(hide)
    local function litter()
        for _,p in ipairs(tags:GetTagged("YatraLitter")) do hide(p) end
    end
    player:GetAttributeChangedSignal("cleanup"):Connect(litter)
    litter()
    return page,show
end

