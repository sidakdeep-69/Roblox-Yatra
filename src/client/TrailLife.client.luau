-- Shared route clock, local visuals. No NPC physics or remote movement packets.
local store=game:GetService("ReplicatedStorage")
local run=game:GetService("RunService")
local tags=game:GetService("CollectionService")
local player=game:GetService("Players").LocalPlayer
local V,C,R,rgb=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
local rng=Random.new()
local spine=store:WaitForChild("YatraSpine")
local figures=require(store:WaitForChild("Figures"))
local sounds={
    MuleBell=17609377078,Hoof=9120906684,
    Danda=9120906684,Axe=9114858178,Wind=5113213873,Crowd=9114012248
}
-- The one uploaded reel uses isolated playback regions in seconds.
local regions={MuleCall={0,2.65},
    MuleBell={14,15.32},Danda={15.5,15.87},Hoof={16.5,16.92},Axe={17.5,18.55}}
local reel=Instance.new("Sound")
local function loadReel()
    local configured=workspace:GetAttribute("YatraFoley")
    local id=configured==nil and 78571645220388 or tonumber(configured)
    if id and id>0 then
        reel.SoundId="rbxassetid://"..string.format("%.0f",id)
        task.spawn(function()
            game:GetService("ContentProvider"):PreloadAsync({reel})
            if not reel.IsLoaded then warn("[Yatra F] Check YatraFoley permissions") end
        end)
    else reel.SoundId="" end
end
workspace:GetAttributeChangedSignal("YatraFoley"):Connect(loadReel)
loadReel()
local effects=game:GetService("SoundService"):WaitForChild("YatraEffects",8)
local function play(parent,name,level,range,pitch,duration,loop)
    local custom=store:FindFirstChild("YatraAudio")
    local src=custom and custom:FindFirstChild(name)
    local sound=Instance.new("Sound")
    sound.SoundGroup=effects
    sound.Name=name
    if src and src:IsA("Sound") and src.SoundId~="" then
        sound.SoundId=src.SoundId
        pitch=1
    elseif regions[name] and reel.IsLoaded then
        local span=regions[name]
        sound.SoundId=reel.SoundId
        sound.PlaybackRegionsEnabled=true
        sound.PlaybackRegion=NumberRange.new(span[1],span[2])
        sound.TimePosition=span[1]
        pitch=name=="Danda" and pitch or 1
        duration=(span[2]-span[1])/pitch+.25
    elseif sounds[name] then sound.SoundId="rbxassetid://"..sounds[name]
    else sound:Destroy() return end
    sound.RollOffMode=Enum.RollOffMode.InverseTapered
    sound.RollOffMinDistance=math.min(10,range*.15)
    sound.RollOffMaxDistance=range
    sound.PlaybackSpeed=pitch*rng:NextNumber(.96,1.04)
    sound.Volume=level
    sound.Looped=loop or false
    sound.Parent=parent
    sound:Play()
    if not loop then game:GetService("Debris"):AddItem(sound,duration) end
    return sound
end
-- Reuse one local Hindi voice. Authored recordings take priority if installed.
local voice,voiceOrigin
local function speak(emitter)
    local ok,reason=pcall(function()
        if not voice then
            local speech=Instance.new("AudioTextToSpeech")
            speech.VoiceId="601"
            speech.Text="हर हर महादेव!"
            speech.Parent=script
            local output=Instance.new("AudioDeviceOutput",script)
            output.Player=player
            local wire=Instance.new("Wire",speech)
            wire.SourceInstance=speech
            wire.TargetInstance=output
            voice=speech
        end
        voiceOrigin=emitter
        voice.Volume=.52*(player:GetAttribute("EffectsVolume") or 1)
        voice:Play()
    end)
    if not ok then warn("[Yatra] Hindi call unavailable",reason) end
end
local function chant(emitter)
    local custom=store:FindFirstChild("YatraAudio")
    local clips={}
    for i=1,3 do
        local src=custom and custom:FindFirstChild("Palki"..i)
        if src and src:IsA("Sound") and src.SoundId~="" then table.insert(clips,src.Name) end
    end
    local id=tonumber(workspace:GetAttribute("YatraPalki"))
    if id and id>0 then
        local sound=Instance.new("Sound")
        sound.SoundGroup=effects
        sound.SoundId="rbxassetid://"..string.format("%.0f",id)
        sound.RollOffMinDistance=16
        sound.RollOffMaxDistance=72
        sound.Volume=.85
        sound.Parent=emitter
        sound:Play()
        game:GetService("Debris"):AddItem(sound,8)
    elseif #clips>0 then
        play(emitter,clips[rng:NextInteger(1,#clips)],.82,74,1,6)
    else
        speak(emitter)
    end
    local tag=Instance.new("BillboardGui")
    tag.Size=UDim2.fromOffset(175,30)
    tag.StudsOffset=V(0,4.65,0)
    tag.MaxDistance=62
    local words=Instance.new("TextLabel",tag)
    words.Size=UDim2.fromScale(1,1)
    words.BackgroundColor3=rgb(47,31,23)
    words.BackgroundTransparency=.22
    words.Font=Enum.Font.GothamBold
    words.TextSize=15
    words.TextColor3=rgb(255,222,145)
    words.Text="Har Har Mahadev!"
    Instance.new("UICorner",words)
    tag.Parent=emitter
    game:GetService("Debris"):AddItem(tag,2.5)
end
local bells={}
local function bell(p) bells[p]={} end
for _,p in ipairs(tags:GetTagged("YatraBell")) do bell(p) end
tags:GetInstanceAddedSignal("YatraBell"):Connect(bell)
tags:GetInstanceRemovedSignal("YatraBell"):Connect(function(p) bells[p]=nil end)
local breeze,lastStep,lastPos,plant
local distance=0
local function ambience(root,t,dt)
    local pos=root.Position
    if voice and voiceOrigin then
        local d=voiceOrigin.Parent and (voiceOrigin.Position-pos).Magnitude or 80
        voice.Volume=.7*(player:GetAttribute("EffectsVolume") or 1)*math.clamp((65-d)/46,0,1)
    end
    for p,b in pairs(bells) do
        local k=p:GetAttribute("Stop")
        local radius=k==144 and 165 or 85
        if p:IsDescendantOf(workspace) and (p.Position-pos).Magnitude<radius then
            if k~=144 and not b.crowd then b.crowd=play(p,"Crowd",k==0 and .22 or .11,76,1,0,true) end
        elseif b.crowd then b.crowd:Destroy() b.crowd=nil end
    end
    local phase=player:GetAttribute("RidgeStorm")
    local volume=({gust=.84,warn=.47,lull=.24,entry=.1})[phase] or 0
    if volume>0 and not breeze then breeze=play(game:GetService("SoundService"),"Wind",0,100,1,0,true) end
    if breeze then
        breeze.SoundGroup=game:GetService("SoundService"):FindFirstChild("YatraAmbience") or effects
        breeze.Volume=breeze.Volume+(volume-breeze.Volume)*math.min(1,dt*3)
        if volume==0 and breeze.Volume<.01 then breeze:Destroy() breeze=nil end
    end
    local hum=root.Parent:FindFirstChildOfClass("Humanoid")
    local delta=lastPos and (pos-lastPos).Magnitude or 0
    lastPos=pos
    if player:GetAttribute("danda") and player:GetAttribute("lake")==0 and hum and
        hum.FloorMaterial~=Enum.Material.Air and hum.MoveDirection.Magnitude>.1 and delta<7 then
        distance=distance+delta
        if distance>=7 and t>(lastStep or 0) then
            distance,lastStep=0,t+.26
            plant=time()
            local pitch=({WoodPlanks=.82,Wood=.85,Ice=1.38,Snow=.73})[hum.FloorMaterial.Name] or 1.06
            play(root,"Danda",hum.FloorMaterial==Enum.Material.Snow and .14 or .31,28,pitch,.55)
        end
    else distance=0 end
end

-- Keep both crampons braced between pulls. Mirror replicated strokes on observers.
local poses={}
local players=game:GetService("Players")
local function releasePose(p)
    local state=poses[p]
    if not state then return end
    for _,joint in pairs(state.joints) do
        if joint.Parent then joint.Transform=C() end
    end
    poses[p]=nil
end
players.PlayerRemoving:Connect(releasePose)
local function climbPose(p,dt)
    local ch=p.Character
    if not ch or p:GetAttribute("Clip")~="Plant" then releasePose(p) return end
    local a=poses[p]
    if not a or a.ch~=ch or time()>a.scan then
        if not a or a.ch~=ch then
            releasePose(p)
            a={ch=ch,joints={},phase=1,side=1}
            poses[p]=a
        end
        a.scan=time()+1
        for _,m in ipairs(ch:GetDescendants()) do
            if m:IsA("Motor6D") then a.joints[string.gsub(m.Name," ","")]=m end
        end
    end
    local target=(p:GetAttribute("AxePhase") or 100)/100
    if target<(a.last or 1) then
        a.side=-a.side
        a.phase=target
        local root=ch:FindFirstChild("HumanoidRootPart")
        if root and p==player then play(root,"Axe",.46,30,1.3,.63) end
    end
    a.last=target
    a.phase=math.min(1,a.phase+(target-a.phase)*math.min(1,dt*18))
    local u=a.phase
    local lift=math.sin(math.pi*u)
    local reach=math.sin(math.pi*math.min(1,u*1.65))
    local function set(name,pose)
        local joint=a.joints[name]
        if joint and joint.Parent then
            local basis=joint.C0.Rotation
            joint.Transform=basis:Inverse()*pose*basis
        end
    end
    set("Waist",R(-.19,-.12*reach,.07*a.side*lift))
    set("RightShoulder",R(1.8+.89*reach,0,.18))
    set("RightElbow",R(.36+.35*lift,0,0))
    set("RightWrist",R(-1.02-.59*reach,0,0))
    set("LeftShoulder",R(2.26-.54*lift,0,-.27))
    set("LeftElbow",R(.32,0,0))
    for _,side in ipairs({-1,1}) do
        local leg=side==1 and "Right" or "Left"
        local step=lift*(side==a.side and .85 or .16)
        set(leg.."Hip",R(.42+step,0,side*.19))
        set(leg.."Knee",R(-.48-step*1.3,0,0))
        set(leg.."Ankle",R(.12+step*.28,0,0))
    end
end
run.PreSimulation:Connect(function(dt)
    for _,p in ipairs(players:GetPlayers()) do climbPose(p,dt) end
    if poses[player] then plant=nil return end
    if plant and player.Character then
        local arm=player.Character:FindFirstChild("RightShoulder",true) or player.Character:FindFirstChild("Right Shoulder",true)
        local u=math.min(1,(time()-plant)/.36)
        if arm and arm:IsA("Motor6D") then arm.Transform=R(.22+.38*math.sin(u*math.pi),0,.13) end
        if u>=1 then plant=nil end
    end
end)

local coat,brass,wood=rgb(151,63,42),rgb(222,160,54),rgb(81,50,34)
local body,mesh
task.spawn(function() body,mesh=figures.caravan() end)
local function create(kind)
    local model=kind=="Mule" and body:Clone() or Instance.new("Model")
    model.Name="Yatra • "..kind
    local limbs={}
    local function box(name,pos,size,col,mat)
        local p=Instance.new("Part")
        p.Name,p.Size,p.CFrame=name,size,C(pos)
        p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery=true,false,false,false
        p.Color,p.Material=col,mat or Enum.Material.Fabric
        p.Parent=model
        return p
    end
    local function walker(pos,color)
        local rig=store.YatraAsha:Clone()
        local accent=kind=="Walker" and rgb(181,77,47) or brass
        for _,s in ipairs({-1,1}) do
            box("Webbing",pos+V(.69*s,3.1,-.59),V(.12,1.67,.09),wood)
            box("Buckle",pos+V(.69*s,3.15,-.65),V(.17,.19,.06),brass,Enum.Material.Metal)
        end
        for _,p in ipairs(rig:GetChildren()) do
            local leg=p.Name=="Boot" or p.Name=="Trouser"
            if p.Name=="Wool coat" or p.Name=="Sleeve" then p.Color=color end
            if p.Name=="Wool cap" or p.Name=="Scarf tail" or p.Name=="Scarf" then p.Color=accent end
            local cf=p.CFrame
            if leg or p.Name=="Sleeve" or p.Name=="Hand" then
                local pivot=C(0,leg and 2.25 or 3.94,0)
                table.insert(limbs,{p,C(pos)*pivot,pivot:ToObjectSpace(cf),math.sign(cf.X)*(leg and 1 or kind=="Palki" and -.14 or -1)})
            end
            p.CFrame=C(pos)*cf
            p.CanCollide=false
            p.Parent=model
        end
        rig:Destroy()
    end
    local emitter
    if kind=="Mule" then
        for _,s in ipairs({-1,1}) do for _,z in ipairs({-1,1}) do
            local pivot=C(s*.61,2.88,z*1.48)
            for j,v in ipairs({{2.32,.68,1.95,rgb(132,90,64)},{1.12,.32,1.55,wood},{.23,.46,.43,rgb(49,42,38)},{.56,.36,.48,rgb(213,189,158)}}) do
                local p=box("Leg",V(s*.61,v[1],z*1.48),V(v[2],v[3],v[2]+.15),v[4])
                if j~=3 then p.Shape=Enum.PartType.Ball end
                table.insert(limbs,{p,pivot,pivot:ToObjectSpace(p.CFrame),s*z,j~=1 and z or nil})
            end
        end end
        emitter=box("Neck bell",V(0,3.1,-2.1),V(.5,.54,.53),brass,Enum.Material.Metal)
    elseif kind=="Palki" then
        for _,s in ipairs({-1,1}) do
            box("Bamboo",V(s*1.4,3.86,0),V(.21,.22,10.6),wood,Enum.Material.Wood)
            for _,z in ipairs({-1,1}) do
                walker(V(s*1.88,0,z*4.2),rgb(45,100,104))
                box("Canopy post",V(s*1.37,5.25,z*1.73),V(.13,3.2,.13),wood)
            end
        end
        emitter=box("Seat",V(0,3.95,0),V(3,.33,3.8),coat)
        box("Seat back",V(0,4.95,1.63),V(3,2,.23),wood)
        local shawl=rgb(65,94,131)
        box("Passenger",V(0,4.86,.54),V(1.57,1.52,1.15),shawl)
        box("Wool wrap",V(0,4.44,-.56),V(1.67,.68,1.42),shawl)
        box("Passenger face",V(0,6.07,.47),V(1.12,1.18,1.1),rgb(167,108,69)).Shape=Enum.PartType.Ball
        box("Knit hat",V(0,6.48,.48),V(1.26,.56,1.2),brass).Shape=Enum.PartType.Ball
        for _,s in ipairs({-1,1}) do
            box("Eye",V(s*.2,6.12,-.05),V(.086,.12,.066),wood)
            box("Folded sleeve",V(.71*s,4.85,-.22),V(.42,.45,1.4),shawl)
            box("Curtain",V(1.36*s,5.62,1.12),V(.15,2.36,1.14),coat)
            box("Tie",V(1.36*s,5.47,1.12),V(.19,.15,1.22),brass)
            box("Palki shade",V(.89*s,7.06,0),V(1.92,.21,4.37),coat).CFrame=C(.89*s,7.06,0)*R(0,0,-s*.24)
            box("Brocade",V(1.78*s,6.78,0),V(.12,.22,4.37),brass)
        end
        for i=-3,3 do box("Fringe",V(i*.53,6.66,-2.12),V(.5,.4,.1),i%2==0 and brass or coat) end
    else
        walker(V(),({rgb(76,97,143),rgb(135,57,49),rgb(43,106,91)})[rng:NextInteger(1,3)])
        box("Rolled mat",V(0,4.03,.97),V(1.91,.59,.59),rgb(150,161,103)).Shape=Enum.PartType.Cylinder
        box("Rucksack",V(0,3,.8),V(1.46,1.86,.89),wood)
    end
    model.WorldPivot=C()
    return {model=model,limbs=limbs,emitter=emitter,hoof=0,bell=0,call=0}
end
local traffic={}
for i,section in ipairs({{0,11},{12,22},{31,46},{49,70},{73,94},{97,118},{121,141}}) do
    for j,kind in ipairs({"Walker","Mule","Mule","Palki","Walker","Mule","Mule","Walker"}) do
        table.insert(traffic,{kind=kind,a=section[1],b=section[2],speed=({4.3,6,6,3.8,4.3,6,6,4.3})[j],
            phase=({31,0,2,74,33,(section[2]-section[1])*6+6,(section[2]-section[1])*6+8,36})[j]+i*43.61})
    end
end
local nextChant=0
local function travel(v,t,eye,range)
    -- All traffic paths use negative 36-stud Z intervals. Skip entire
    -- sections before reading the replicated spine or posing an actor.
    if eye.Z>range-v.a*36 or eye.Z< -range-v.b*36 then
        v.called=false
        if v.actor then v.actor.model:Destroy() v.actor=nil end
        return
    end
    local duration=(v.b-v.a)*36/v.speed
    local cycle=(t+v.phase)%(2*duration+12)
    local back=cycle>=duration+6
    local u=cycle%(duration+6)
    local index=v.a+(v.b-v.a)*(back and 1 or 0)+math.min(u,duration)*v.speed/36*(back and -1 or 1)
    local i=math.floor(index)
    local a,b=spine:GetAttribute("P"..i),spine:GetAttribute("P"..(i+1))
    if not a or not b then return end
    local axis=V(b.X-a.X,0,-36).Unit
    local pos=a:Lerp(b,index-i)+V(0,.12,0)
    local dist=(pos-eye).Magnitude
    if dist>range then
        v.called=false
        if v.actor then v.actor.model:Destroy() v.actor=nil end
        return
    end
    if not v.actor then
        v.actor=create(v.kind)
        v.actor.call=t+rng:NextNumber(5,16)
    end
    local actor=v.actor
    local turn=math.clamp((u-duration-2)/2,0,1)
    local lane=v.kind=="Palki" and 0 or (v.kind=="Walker" and -3.6 or 2.7)
    local stride=u<duration and math.sin(u*v.speed*1.42) or 0
    local cf=CFrame.lookAt(pos,pos+axis)*C(lane,.1*math.abs(stride),0)*R(0,(back and math.pi or 0)+turn*math.pi,0)
    actor.model:PivotTo(cf)
    if not actor.model.Parent then actor.model.Parent=workspace end
    for _,l in ipairs(actor.limbs) do
        local foot=l[5] and math.max(0,math.cos(u*v.speed*1.42)*l[4]) or 0
        if u>=duration then foot=0 end
        local knee=C(0,-1.28,0)*R(-foot*.45,0,0)*C(0,1.28,0)
        l[1].CFrame=cf*l[2]*R(.33*stride*l[4],0,0)*knee*l[3]
    end
    if v.kind=="Palki" then
        if dist>65 then v.called=false end
        if dist<34 and not v.called and t>=nextChant and u<duration then
            v.called=true
            nextChant=t+3
            chant(actor.emitter)
        end
        return
    end
    if actor.emitter and dist<77 and u<duration then
        if t>=actor.hoof then
            play(actor.emitter,"Hoof",.27,47,.74,.25)
            actor.hoof=t+rng:NextNumber(.24,.34)
        end
        if t>=actor.bell then
            play(actor.emitter,"MuleBell",.23,77,1.23,1.3)
            actor.bell=t+rng:NextNumber(.48,1.04)
        end
        if t>=actor.call then
            play(actor.emitter,"MuleCall",.32,62,1,3)
            actor.call=t+rng:NextNumber(18,35)
        end
    end
end
local elapsed=0
run.Heartbeat:Connect(function(dt)
    elapsed=elapsed+dt
    if elapsed<.05 then return end
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local t=workspace:GetServerTimeNow()
    ambience(root,t,elapsed)
    elapsed=0
    if not body or not store:FindFirstChild("YatraAsha") then return end
    local range=player:GetAttribute("YatraDetail")==1 and 125 or 175
    for _,v in ipairs(traffic) do travel(v,t,root.Position,range) end
end)


-- Shared time slots and flight paths. No replicated physics or per-frame remotes.
task.spawn(function()
    local last=-1
    while task.wait(2) do
        local now=workspace:GetServerTimeNow()
        local slot=math.floor(now/88)
        local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if root and last~=slot and now%88<14 and not player:GetAttribute("Night") and
            player:GetAttribute("lake")==0 and not player:GetAttribute("YatraArriving") then
            local k=math.clamp(math.floor(-root.Position.Z/36+.5),0,144)
            local gate=math.floor(k/12)*12+6
            local start=spine:GetAttribute("P"..gate)
            local roll=Random.new(slot*157+gate)
            if start and roll:NextNumber()<.42 and (start-root.Position).Magnitude<205 then
                last=slot
                local eagle=gate<78
                local bird=Instance.new("Model")
                bird.Name=eagle and "Golden eagle" or "Himalayan griffon"
                local brown=eagle and rgb(82,51,31) or rgb(175,150,112)
                local dark=rgb(50,39,36)
                local pieces={}
                local function feather(size,tint,place,side)
                    local p=Instance.new("Part")
                    p.Anchored=true
                    p.CanCollide=false
                    p.CanTouch=false
                    p.CanQuery=false
                    p.Shape=Enum.PartType.Ball
                    p.Size=size
                    p.Material=Enum.Material.SmoothPlastic
                    p.Color=tint
                    p.Parent=bird
                    table.insert(pieces,{p,place,side})
                end
                feather(V(.78,.67,2.9),brown,C())
                feather(V(.58,.59,.85),eagle and rgb(211,149,68) or rgb(235,220,198),C(0,.13,-1.35))
                feather(V(.32,.29,.6),rgb(222,166,65),C(0,.07,-1.81))
                feather(V(1.54,.18,1.8),dark,C(0,0,1.49))
                for _,side in ipairs({-1,1}) do
                    feather(V(4.5,.36,1.89),brown,C(2*side,0,0),side)
                    feather(V(3,.23,1.3),dark,C(3.85*side,0,.17),side)
                    for j=1,5 do
                        feather(V(1.8,.13,.32),dark,C((4.86-.08*j)*side,0,j*.36-.83)*R(0,(3-j)*side*.17,0),side)
                    end
                end
                local function path(u)
                    return start+V(42*math.sin(u),44+7*math.cos(u*2),95*math.cos(u))
                end
                while root.Parent and workspace:GetServerTimeNow()<(slot*88+26) do
                    local age=workspace:GetServerTimeNow()-slot*88
                    local u=age*.29
                    local base=CFrame.lookAt(path(u),path(u+.03))*R(0,0,.24*math.sin(u))
                    local flap=.14+math.max(0,math.sin(age*1.5))*.36*math.sin(age*8)
                    for _,item in ipairs(pieces) do
                        item[1].CFrame=base*R(0,0,(item[3] or 0)*flap)*item[2]
                        item[1].Transparency=1-math.clamp(math.min(age,26-age),0,1)
                    end
                    bird.Parent=workspace
                    task.wait(player:GetAttribute("YatraDetail")==1 and .08 or .04)
                end
                bird:Destroy()
            end
        end
    end
end)
