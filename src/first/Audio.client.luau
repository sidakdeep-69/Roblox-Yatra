-- One local mixer for the loading scene and the trek.
local service=game:GetService("SoundService")
local player=game:GetService("Players").LocalPlayer
local storage=game:GetService("ReplicatedStorage")
local function bus(name)
    local group=Instance.new("SoundGroup")
    group.Name=name
    group.Parent=service
    return group
end
local effects=bus("YatraEffects")
local ambient=bus("YatraAmbience")
-- Set gain before binding existing emitters, including water streamed in later.
local waterBus=bus("YatraRiver")
if player:GetAttribute("RiverVolume")==nil then player:SetAttribute("RiverVolume",.5) end
local function setRiverVolume()
    waterBus.Volume=math.clamp(player:GetAttribute("RiverVolume") or .5,0,1)
end
setRiverVolume()
player:GetAttributeChangedSignal("RiverVolume"):Connect(setRiverVolume)
local tags=game:GetService("CollectionService")
local function water(sound)
    if sound:IsA("Sound") then sound.SoundGroup=waterBus end
end
tags:GetInstanceAddedSignal("YatraWater"):Connect(water)
for _,sound in ipairs(tags:GetTagged("YatraWater")) do water(sound) end
local function loop(name,group,key,default,backup)
    local sound=Instance.new("Sound")
    sound.Name=name
    sound.Looped=true
    sound.Volume=0
    sound.SoundGroup=group
    sound.Parent=service
    local generation=0
    local function reload()
        generation=generation+1
        local ticket=generation
        sound:Stop()
        local id=tonumber(workspace:GetAttribute(key)) or default
        if id<=0 then sound.SoundId="" return end
        task.spawn(function()
            local ids={id}
            if backup and backup~=id then table.insert(ids,backup) end
            for attempt=1,3 do
                if attempt>1 then task.wait(5*attempt) end
                for _,asset in ipairs(ids) do
                    if ticket~=generation then return end
                    sound.SoundId="rbxassetid://"..string.format("%.0f",asset)
                    sound:Play()
                    local deadline=time()+10
                    repeat task.wait(.2) until sound.IsLoaded or ticket~=generation or time()>deadline
                    if ticket~=generation then return end
                    if sound.IsLoaded then
                        if not sound.IsPlaying then sound:Play() end
                        print("[Yatra audio]",key,sound.SoundId,"loaded")
                        return
                    end
                    sound:Stop()
                    warn("[Yatra audio]",key,sound.SoundId,"failed to load. Check moderation and experience permissions.")
                end
            end
        end)
    end
    workspace:GetAttributeChangedSignal(key):Connect(reload)
    reload()
    return sound
end
local music=loop("Yatra Dawn",nil,"YatraMusic",110397662610483,78240435346238)
local wind=loop("Valley wind",ambient,"YatraWind",5113213873)
local river=loop("Mandakini",waterBus,"YatraRiver",9116496231)
local function level(key) return math.clamp(player:GetAttribute(key) or 1,0,1) end
local function fade(sound,value) sound.Volume=sound.Volume+(value-sound.Volume)*.16 end
local function state(sound)
    if sound.SoundId=="" then return "off" end
    return sound.IsLoaded and sound.IsPlaying and "playing" or "unavailable"
end
local previous
while music.Parent do
    effects.Volume=level("EffectsVolume")
    ambient.Volume=level("AmbientVolume")
    local sky=player:GetAttribute("Weather")
    local storm=sky=="Blizzard" or sky=="Thunderstorm"
    local ridge=player:GetAttribute("RidgeStorm")
    local quiet=ridge=="gust" or ridge=="warn" or player:GetAttribute("FallUntil") or storm
    if music.IsLoaded and not music.IsPlaying and music.SoundId~="" then music:Play() end
    fade(music,level("MusicVolume")*(quiet and .21 or player:GetAttribute("Night") and .42 or .56))
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    local spine=storage:FindFirstChild("YatraSpine")
    local high=player:GetAttribute("lake")==1
    local flow=0
    if root and spine and not high then
        local p=root.Position
        local index=math.clamp(math.floor(-p.Z/36+.5),0,144)
        local channel=spine:GetAttribute("R"..index)
        if channel then
            local d=(p-Vector3.new(channel.X,channel.Y,-36*index)).Magnitude
            flow=.34*math.clamp(1-d/220,0,1)
        end
    end
    fade(river,flow)
    fade(wind,root and (ridge and 0 or storm and .35 or high and .23 or .12) or 0)
    local status="Music "..state(music).."  •  Wind "..state(wind).."  •  River "..state(river)
    if status~=previous then player:SetAttribute("AudioStatus",status) previous=status end
    task.wait(.12)
end
