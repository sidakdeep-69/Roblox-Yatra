-- Local rendering only. Climate, movement and health decisions stay on the server.
local palette={
    Clear={.23,1.2,2.5},Fog={.53,5.3,1.7},Rain={.34,2.2,1.7},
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
    local function refresh()
        local sky=player:GetAttribute("Weather") or "Clear"
        local night=player:GetAttribute("Night")==true
        local row=palette[sky] or palette.Clear
        local mist=lighting:FindFirstChildOfClass("Atmosphere")
        if mist then
            tween:Create(mist,TweenInfo.new(2.7),{Density=row[1],Haze=row[2],
                Color=night and rgb(156,181,222) or rgb(204,221,232)}):Play()
        end
        lighting.ClockTime=night and 21.3 or 7.4
        tween:Create(lighting,TweenInfo.new(1.4),{Brightness=night and .9 or row[3],
            Ambient=night and rgb(53,62,90) or rgb(98,101,118),
            OutdoorAmbient=night and rgb(66,79,110) or rgb(133,151,164)}):Play()
        snow=sky=="Snow" or sky=="Blizzard"
        active=snow or sky=="Rain" or sky=="Thunderstorm"
        wind=sky=="Blizzard" and .81 or (snow and .26 or .12)
        if sky=="Thunderstorm" and last~=sky then thunder:Play() end
        last=sky
        for _,d in ipairs(drops) do
            local p=d[1]
            p.Size=snow and Vector3.new(.14,.14,.14)*d[5] or Vector3.new(.045,1.45,.045)
            p.Transparency=snow and .14 or .46
            p.Color=snow and rgb(248,252,255) or rgb(186,213,243)
            p.Shape=snow and Enum.PartType.Ball or Enum.PartType.Block
            p.Parent=active and workspace or nil
        end
    end
    player:GetAttributeChangedSignal("Weather"):Connect(refresh)
    player:GetAttributeChangedSignal("Night"):Connect(refresh)
    refresh()
    local elapsed=0
    run.RenderStepped:Connect(function(dt)
        if not active or not workspace.CurrentCamera then return end
        elapsed=elapsed+dt
        local pos=workspace.CurrentCamera.CFrame.Position
        for _,d in ipairs(drops) do
            d[3]=(d[3]-dt*(snow and 12 or 61)*d[5])%38
            local x=d[2]-wind*(d[3]-19)+(snow and math.sin(elapsed+d[4]) or 0)
            d[1].CFrame=CFrame.new(pos+Vector3.new(x,d[3]-19,d[4]))*CFrame.Angles(0,0,wind)
        end
    end)
end
