-- One persistent player from arrival through gameplay. Music is optional.
local service=game:GetService("SoundService")
local player=game:GetService("Players").LocalPlayer
local music=Instance.new("Sound")
music.Name="Yatra Dawn"
music.Looped=true
music.Volume=0
music.Parent=service
local function soundtrack()
    local id=tonumber(workspace:GetAttribute("YatraMusic"))
    music:Stop()
    if id and id>0 then
        music.SoundId="rbxassetid://"..string.format("%.0f",id)
        music:Play()
        task.delay(12,function()
            if music.Playing and not music.IsLoaded then warn("[Yatra] Check YatraMusic access for this experience") end
        end)
    end
end
workspace:GetAttributeChangedSignal("YatraMusic"):Connect(soundtrack)
soundtrack()
local effects=Instance.new("SoundGroup")
effects.Name="YatraEffects"
effects.Parent=service
local function mix()
    effects.Volume=math.clamp(player:GetAttribute("EffectsVolume") or 1,0,1)
end
player:GetAttributeChangedSignal("EffectsVolume"):Connect(mix)
mix()
local tags=game:GetService("CollectionService")
local function loop(sound)
    if sound:IsA("Sound") then sound.SoundGroup=effects end
end
tags:GetInstanceAddedSignal("YatraWater"):Connect(loop)
for _,sound in ipairs(tags:GetTagged("YatraWater")) do loop(sound) end
while music.Parent do
    local sky=player:GetAttribute("Weather")
    local quiet=player:GetAttribute("RidgeStorm") or player:GetAttribute("FallUntil")
        or sky=="Blizzard" or sky=="Thunderstorm"
    local level=player:GetAttribute("YatraArriving") and .32 or quiet and .025
        or player:GetAttribute("Night") and .09 or .15
    local target=level*math.clamp(player:GetAttribute("MusicVolume") or 1,0,1)
    music.Volume=music.Volume+(target-music.Volume)*.18
    task.wait(.1)
end
