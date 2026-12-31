-- Local rendering only. Climate, movement and health decisions stay on the server.
local palette={
    Clear={.12,.25,2.5},Fog={.53,5.3,1.7},Rain={.34,2.2,1.7},
    Thunderstorm={.39,2.9,1.25},Snow={.32,2.8,2.1},Blizzard={.48,4.4,1.55}
}
return function(player)
    local run=game:GetService("RunService")
    local lighting=game:GetService("Lighting")
    local tween=game:GetService("TweenService")
    local rgb=Color3.fromRGB
    local thunder=Instance.new("Sound",game:GetService("SoundService"))
    thunder.SoundId="rbxassetid://9120017499"
    thunder.Volume=.23
    local drops={}
    local rng=Random.new()
    local count=game:GetService("UserInputService").TouchEnabled and 48 or 86
    for j=1,count do
        local p=Instance.new("Part")
        p.Name="Local precipitation"
        p.Anchored=true
        p.CanCollide=false
        p.CanQuery=false
        p.CanTouch=false
        p.CastShadow=false
        drops[j]={p,rng:NextNumber(-23,23),rng:NextNumber(0,38),rng:NextNumber(-23,23),rng:NextNumber(.7,1.25)}
    end
    local snow,active,wind,last
    local limit,high=0,false
    local atmosphere
    local function refresh()
        high=(player:GetAttribute("Altitude") or 0)>=5050
        local sky=player:GetAttribute("Weather") or "Clear"
        local night=player:GetAttribute("Night")==true
        local row=palette[sky] or palette.Clear
        atmosphere=atmosphere or lighting:FindFirstChildOfClass("Atmosphere")
        local mist=atmosphere
        local ridge=player:GetAttribute("RidgeStorm")
        local exposed=ridge and ridge~="entry"
        local density=exposed and (ridge=="gust" and .69 or ridge=="warn" and .57 or .45) or row[1]-(high and .054 or 0)
        local haze=exposed and (ridge=="gust" and 8 or 5) or row[2]*(high and .77 or 1)
        if mist then
            tween:Create(mist,TweenInfo.new(exposed and 2.2 or 4,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{
                Density=density,Haze=haze,Color=night and rgb(156,181,222) or (high and rgb(178,205,230) or rgb(204,221,232))}):Play()
        end
        tween:Create(lighting,TweenInfo.new(5),{Brightness=night and .9 or row[3],
            Ambient=night and rgb(53,62,90) or rgb(98,101,118),
            OutdoorAmbient=night and rgb(66,79,110) or rgb(148,161,171)}):Play()
        snow=sky=="Snow" or sky=="Blizzard"
        active=snow or sky=="Rain" or sky=="Thunderstorm"
        wind=sky=="Blizzard" and .81 or (snow and .26 or .12)
        if sky=="Thunderstorm" and last~=sky then
            thunder.Volume=.23*(player:GetAttribute("EffectsVolume") or 1)
            thunder:Play()
        end
        last=sky
        limit=math.min(count,({23,45,86})[player:GetAttribute("YatraDetail")] or 45)
        for i,d in ipairs(drops) do
            local p=d[1]
            p.Size=snow and Vector3.new(.14,.14,.14)*d[5] or Vector3.new(.045,1.45,.045)
            p.Transparency=snow and .14 or .46
            p.Color=snow and rgb(248,252,255) or rgb(186,213,243)
            p.Shape=snow and Enum.PartType.Ball or Enum.PartType.Block
            p.Parent=active and i<=limit and workspace or nil
        end
    end
    player:GetAttributeChangedSignal("RidgeStorm"):Connect(refresh)
    player:GetAttributeChangedSignal("Weather"):Connect(refresh)
    player:GetAttributeChangedSignal("Night"):Connect(refresh)
    player:GetAttributeChangedSignal("YatraDetail"):Connect(refresh)
    player:GetAttributeChangedSignal("Altitude"):Connect(function()
        if high~=((player:GetAttribute("Altitude") or 0)>=5050) then refresh() end
    end)
    local tint=Instance.new("ColorCorrectionEffect",lighting)
    tint.Name="Yatra twilight"
    local hour=workspace:GetAttribute("YatraHour") or lighting.ClockTime
    run.Heartbeat:Connect(function(dt)
        local target=workspace:GetAttribute("YatraHour") or hour
        hour=(hour+((target-hour+12)%24-12)*(1-math.exp(-dt*2)))%24
        lighting.ClockTime=hour
        local gold=math.max(0,1-math.min(math.abs(hour-6.25),math.abs(hour-17.8))/1.65)
        tint.TintColor=rgb(255,255,255):Lerp(rgb(255,221,195),gold)
    end)
    refresh()
    -- A short visual lanyard follows the nearest streamed guide line.
    local tether,hook,belt
    local function clearLine()
        if tether then tether:Destroy() hook:Destroy() belt:Destroy() tether=nil end
    end
    local function drawLine()
        local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not root or not player:GetAttribute("Tethered") or player:GetAttribute("Clip")~="" then
            clearLine()
            return
        end
        local nearest,dist
        for _,post in ipairs(game:GetService("CollectionService"):GetTagged("DomePost")) do
            local length=(post.Position-root.Position).Magnitude
            if length<(dist or 52) then nearest,dist=post,length end
        end
        if not nearest then clearLine() return end
        if tether and (belt.Parent~=root or hook.Parent~=nearest) then clearLine() end
        if not tether then
            hook=Instance.new("Attachment",nearest)
            belt=Instance.new("Attachment",root)
            tether=Instance.new("Beam",root)
            tether.Attachment0=belt
            tether.Attachment1=hook
            tether.Width0=.11
            tether.Width1=.11
            tether.FaceCamera=true
            tether.Color=ColorSequence.new(rgb(246,172,50))
        end
        local tight=player:GetAttribute("RidgeStorm")=="gust"
        tether.Width0=tight and .22 or .11
        tether.Width1=tether.Width0
        tether.CurveSize0=tight and 0 or .62
    end
    local elapsed,check=0,0
    run:BindToRenderStep("YatraCrosswind",Enum.RenderPriority.Camera.Value+1,function()
        local cam=workspace.CurrentCamera
        local dir=player:GetAttribute("GustDirection") or 0
        if dir==0 or not cam or cam.CameraType~=Enum.CameraType.Custom then return end
        local force=player:GetAttribute("Tethered") and .2 or 1
        cam.CFrame=cam.CFrame*CFrame.Angles(.004*math.noise(time()*9,2)*force,0,dir*force*(.024+.016*math.noise(time()*7,1)))
    end)
    run.RenderStepped:Connect(function(dt)
        check=check+dt
        if check>.2 then check=0 drawLine() end
        if not active or not workspace.CurrentCamera then return end
        elapsed=elapsed+dt
        local pos=workspace.CurrentCamera.CFrame.Position
        local gust=player:GetAttribute("GustDirection") or 0
        for i=1,limit do
            local d=drops[i]
            d[3]=(d[3]-dt*(snow and 12 or 61)*d[5])%38
            local x=(d[2]+gust*elapsed*45+23)%46-23-wind*(d[3]-19)+(snow and math.sin(elapsed+d[4]) or 0)
            d[1].CFrame=CFrame.new(pos+Vector3.new(x,d[3]-19,d[4]))*CFrame.Angles(0,0,wind)
        end
    end)
end
