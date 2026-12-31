-- A zoomed-out camera can be hundreds of studs away from the pilgrim.
-- Mix bells by avatar distance and use a local, non-spatial playback bus.
local service=game:GetService("SoundService")
local player=game:GetService("Players").LocalPlayer
local tags=game:GetService("CollectionService")
local store=game:GetService("ReplicatedStorage")
local effects=service:WaitForChild("YatraEffects",8)
local function volume(d,temple)
    local near,far=temple and 46 or 20,temple and 165 or 85
    return (temple and .86 or .60)*math.clamp((far-d)/(far-near),0,1)
end
local function sources(temple)
    local name=temple and "Temple" or "Stop"
    local ids={}
    local single=tonumber(workspace:GetAttribute(temple and "YatraTempleBell" or "YatraWaysideBell")) or (temple and 102369572547257 or 139990549180311)
    if single and single>0 then
        table.insert(ids,{"rbxassetid://"..string.format("%.0f",single)})
    end
    local audio=store:FindFirstChild("YatraAudio")
    local custom=audio and audio:FindFirstChild(name)
    if custom and custom:IsA("Sound") and custom.SoundId~="" then
        table.insert(ids,{custom.SoundId})
    end
    local id=tonumber(workspace:GetAttribute("YatraFoley")) or 73671700080998
    if id>0 then
        table.insert(ids,{"rbxassetid://"..string.format("%.0f",id),temple and 3 or 10,temple and 9.85 or 13.82})
    end
    table.insert(ids,{"rbxassetid://9126005605"})
    return ids
end
local bells={}
local warned={}
local function add(p)
    if bells[p] then return end
    local b={next=0}
    bells[p]=b
    local prompt=Instance.new("ProximityPrompt")
    prompt.ObjectText=p:GetAttribute("Stop")==144 and "Temple bell" or "Wayside bell"
    prompt.ActionText="Ring bell"
    prompt.RequiresLineOfSight=false
    prompt.MaxActivationDistance=7
    prompt.HoldDuration=.35
    prompt.Triggered:Connect(function()
        if os.clock()>=(b.manual or 0) then
            b.manual=os.clock()+3
            b.next=0
        end
    end)
    prompt.Parent=p
    b.prompt=prompt
end
local function remove(p)
    local b=bells[p]
    bells[p]=nil
    if b then
        b.prompt:Destroy()
        if b.sound then b.sound:Destroy() end
    end
end
tags:GetInstanceAddedSignal("YatraBell"):Connect(add)
tags:GetInstanceRemovedSignal("YatraBell"):Connect(remove)
for _,p in ipairs(tags:GetTagged("YatraBell")) do add(p) end
local function strike(b,temple)
    if b.sound then b.sound:Destroy() end
    for _,clip in ipairs(sources(temple)) do
        if (b.prompt and not b.prompt.Parent) or b.level<=0 then return end
        local sound=Instance.new("Sound")
        sound.Name=temple and "Temple bell" or "Wayside bell"
        sound.SoundGroup=effects
        sound.SoundId=clip[1]
        sound.Volume=b.level
        sound.Parent=service
        b.sound=sound
        local untilTime=os.clock()+4
        repeat task.wait(.08) until sound.IsLoaded or os.clock()>=untilTime or not sound.Parent
        if not sound.Parent or b.level<=0 then sound:Destroy() return end
        if sound.IsLoaded and (not clip[3] or sound.TimeLength>=clip[3]) then
            if clip[2] then
                sound.PlaybackRegionsEnabled=true
                sound.PlaybackRegion=NumberRange.new(clip[2],clip[3])
                sound.TimePosition=clip[2]
            end
            sound:Play()
            player:SetAttribute("BellStatus","playing")
            if not b.logged then
                print("[Yatra G] Bell playback",sound.Name,clip[1],sound.TimePosition)
                b.logged=true
            end
            return
        end
        if not warned[clip[1]] then
            warned[clip[1]]=true
            warn("[Yatra G] Bell unavailable. Check asset permission and length",clip[1])
        end
        sound:Destroy()
        b.sound=nil
    end
    player:SetAttribute("BellStatus","unavailable")
end
local function request(temple)
    for p,b in pairs(bells) do
        if (p:GetAttribute("Stop")==144)==temple then b.next=0 end
    end
end
player:GetAttributeChangedSignal("BellStrike"):Connect(function() request(true) end)
player:GetAttributeChangedSignal("BeaconStrike"):Connect(function()
    local b={level=.7}
    strike(b,false)
    if b.sound then game:GetService("Debris"):AddItem(b.sound,10) end
end)
workspace:GetAttributeChangedSignal("YatraTempleBell"):Connect(function() request(true) end)
workspace:GetAttributeChangedSignal("YatraWaysideBell"):Connect(function() request(false) end)
workspace:GetAttributeChangedSignal("YatraFoley"):Connect(function() request(true) request(false) end)
while task.wait(.18) do
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    local now=os.clock()
    for p,b in pairs(bells) do
        local temple=p:GetAttribute("Stop")==144
        local distance=root and p:IsDescendantOf(workspace) and (p.Position-root.Position).Magnitude or math.huge
        local level=volume(distance,temple)
        local near=temple and 46 or 20
        if distance>near+12 then b.inside=false end
        if distance<=near and not b.inside then
            b.inside=true
            if not b.last or now-b.last>=3 then b.next=0 end
        end
        if level==0 then b.next=0 end
        b.level=level
        if b.sound and b.sound.Parent then b.sound.Volume=level end
        if level>.06 and now>=b.next and not b.busy and not player:GetAttribute("YatraArriving") then
            b.last=now
            b.next=now+math.random(temple and 11 or 14,temple and 16 or 21)
            b.busy=true
            task.spawn(function()
                local ok,why=pcall(strike,b,temple)
                b.busy=false
                if not ok then warn("[Yatra G] Bell playback failed",why) end
            end)
        end
    end
end
