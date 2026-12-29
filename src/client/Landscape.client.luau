-- Ground detail lives only near the trekker. Each patch has a fixed world
-- seed and uses the actual streamed terrain, including in baked places.
local store=game:GetService("ReplicatedStorage")
local player=game:GetService("Players").LocalPlayer
local mobile=game:GetService("UserInputService").TouchEnabled
local spine=store:WaitForChild("YatraSpine")
local V,C,R,rgb=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
local M=Enum.Material
local world=Instance.new("Folder")
world.Name="YatraLandscape"
world.Parent=workspace
local filter=RaycastParams.new()
filter.FilterType=Enum.RaycastFilterType.Include
filter.FilterDescendantsInstances={workspace.Terrain}
filter.IgnoreWater=false

local function part(parent,name,size,frame,tint,material,kind)
    local p=Instance.new(kind or "Part")
    p.Name=name
    p.Anchored=true
    p.CanCollide=false
    p.CanTouch=false
    p.CanQuery=false
    p.CastShadow=false
    p.Material=material
    p.Color=tint
    p.Size=size
    p.CFrame=frame
    p.Parent=parent
    return p
end

local function foliage(group,f,rng,reed,high)
    local hue=rng:NextInteger(-11,10)
    local green=high and rgb(131+hue,133+hue,71) or rgb(70+hue,106+hue,51)
    local scale=rng:NextNumber(.65,1.3)*(reed and 1.55 or high and .64 or 1)
    for j=1,5 do
        local height=scale*rng:NextNumber(1,1.8)
        local lean=reed and .25 or rng:NextNumber(.49,1.05)
        local stalk=f*R(0,j*2.4,0)*R(lean,0,0)*C(0,height*.42,0)
        part(group,"Tuft",V(scale*(reed and .14 or .36),height,.13),stalk,
            green:Lerp(rgb(181,172,88),j*.06),M.Grass,"WedgePart")
    end
    if reed or rng:NextNumber()>.42 then return end
    local petal=high and rgb(245,219,143) or rgb(192,52,66)
    for i=1,3 do
        local h=scale*rng:NextNumber(1.2,1.63)
        local stem=f*R(0,2.1*i,0)*R(.32,0,0)
        part(group,"Stem",V(.075,h,.075),stem*C(0,h*.47,0),green,M.Grass)
        local head=part(group,"Wildflower",V(.46,.34,.44)*scale,stem*C(0,h,0),
            petal:Lerp(rgb(255,209,164),i*.09),M.SmoothPlastic)
        head.Shape=Enum.PartType.Ball
    end
end

local function outcrop(group,f,rng,bank,snow)
    local scale=rng:NextNumber(.6,1.24)*(bank and .68 or snow and 1.65 or 1)
    local shade=rng:NextInteger(72,111)
    local stone=rgb(shade-5,shade,shade+6)
    local dip=rng:NextNumber(-.36,.36)
    for i=0,2 do
        local size=scale*(1-i*.23)
        local frame=f*C(i*.93*scale,-.09*size,i*.45*scale)*R(.08,i*.24,dip)
        local rock=part(group,"Schist",V(3.3,1.55,2.26)*size,frame,
            stone:Lerp(rgb(150,146,132),i*.16),M.Slate)
        if bank or i==2 then rock.Shape=Enum.PartType.Ball end
        if i==0 and snow then
            part(group,"Snow lip",V(3.12,.42,2.24)*size,frame*C(0,.76*size,0),
                rgb(212,224,236),M.Snow)
        elseif i==0 and not bank then
            part(group,"Stratum",V(3.02,.34,2.01)*size,frame*C(-.17*size,.79*size,0),
                rgb(shade+18,shade+19,shade+17),M.Rock)
        end
    end
end

-- A section is 36 studs in the valley and 50 on the climb. Only survey
-- positions are interpolated. A missed cast means terrain may still be loading.
local function sample(prefix,i,t)
    local a,b=spine:GetAttribute(prefix..i),spine:GetAttribute(prefix..(i+1))
    if a and b then return a:Lerp(b,t) end
end
-- Grounded sources keep the blowing powder on the ridge when zooming.
-- Only the existing server gust can activate them.
local function drift(group,at)
    local p=part(group,"Ridge wind",V(.4,.4,2.5),C(at),rgb(255,255,255),M.Snow)
    p.Transparency=1
    local dust=Instance.new("ParticleEmitter")
    dust.Name="Powder"
    dust.Enabled=false
    dust.Texture="rbxasset://textures/particles/smoke_main.dds"
    dust.Color=ColorSequence.new(rgb(220,231,245))
    dust.Transparency=NumberSequence.new({
        NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.22,.69),
        NumberSequenceKeypoint.new(1,1)})
    dust.Size=NumberSequence.new(1.4,5.6)
    dust.Speed=NumberRange.new(18,26)
    dust.Lifetime=NumberRange.new(.6,1.1)
    dust.Acceleration=V(0,3.4,0)
    dust.SpreadAngle=Vector2.new(6,12)
    dust.Rate=9
    dust.Parent=p
    return dust
end

local function patch(i,j,alpine)
    local rng=Random.new((alpine and 393001 or 7613)+i*103+j)
    local t=rng:NextNumber(.04,.96)
    local u=i+t
    local bank=not alpine and j%3==0
    if alpine then
        if i<6 or i>=98 or (i>=67 and i<=70) or (i>=79 and i<=82) then return false end
    elseif i<4 or i>=140 or (i>=11 and i<=18) or (i>=21 and i<=31)
        or (not bank and math.abs(u-24*math.floor(u/24+.5))<2.8) then
        return false
    end
    local a=sample(alpine and "A" or "P",i,t)
    if not a then return nil end
    local side=rng:NextInteger(0,1)*2-1
    local x,y=a.X+side*(alpine and rng:NextNumber(55,92) or rng:NextNumber(21,58)),a.Y
    local ridge=alpine and i>=89 and j==2
    if ridge then x=a.X+side*17 end
    if bank then
        local r=sample("R",i,t)
        if not r then return nil end
        x,y=r.X+side*(r.Z+rng:NextNumber(3,13)),r.Y
        if math.abs(x-a.X)<24 then return false end
    end
    local hit=workspace:Raycast(V(x,y+165,a.Z),V(0,-370,0),filter)
    if not hit then return nil end
    local m=hit.Material
    if m==M.Water or m==M.Ice or hit.Normal.Y<.66
        or (bank and math.abs(hit.Position.Y-y)>10) then return false end
    local group=Instance.new("Folder")
    if ridge then
        if m~=M.Snow then group:Destroy() return false end
        group.Name="Spindrift"
        local dust=drift(group,hit.Position+V(0,.45,0))
        group.Parent=world
        return group,dust
    end
    group.Name=bank and "Shore" or alpine and "Moraine" or "Verge"
    local up=hit.Normal
    local right=up:Cross(V(0,0,1)).Unit
    local frame=CFrame.fromMatrix(hit.Position-up*.08,right,up)*R(0,rng:NextNumber(0,6.28),0)
    local grass=m==M.LeafyGrass or m==M.Grass or m==M.Ground
    if not alpine and hit.Normal.Y>.79 and ((grass and u<126) or (bank and u<70 and rng:NextNumber()<.35)) then
        foliage(group,frame,rng,bank,u>84)
    else
        outcrop(group,frame,rng,bank,m==M.Snow)
    end
    group.Parent=world
    return group
end

-- Fixed thermals above selected bends. The birds bank into the turn,
-- alternating short powered climbs with longer glides.
local thermals={7,31,55,79,103,127}
local birds={}
local function bird(index)
    if birds[index] then return birds[index] end
    local group=Instance.new("Folder")
    group.Name="Valley kite"
    local function feather(size,tint)
        return part(group,"Flight",size,C(),tint,M.SmoothPlastic)
    end
    local body=feather(V(.64,.6,2.43),rgb(62,50,44))
    body.Shape=Enum.PartType.Ball
    local b={group=group,body=body,tail=feather(V(1.1,.13,1.18),rgb(50,45,43))}
    for s=-1,1,2 do
        b[s]={feather(V(2.4,.16,1.05),rgb(67,55,48)),feather(V(1.94,.12,.73),rgb(43,39,38))}
    end
    birds[index]=b
    return b
end
local function fly(pos,detail,now)
    local origin,station
    if pos and not player:GetAttribute("Night") and (player:GetAttribute("Weather") or "Clear")=="Clear" then
        for _,i in ipairs(thermals) do
            local p=spine:GetAttribute("P"..i)
            if p and (pos-p).Magnitude<384 then
                origin,station=p,i
                break
            end
        end
    end
    local count=origin and math.min(detail,2) or 0
    for k=count+1,#birds do birds[k].group.Parent=nil end
    for k=1,count do
        local b=bird(k)
        local phase=now*.28+station+1.48*k
        local radius=33+9*k
        local centre=origin+V(0,117+17*k,0)
        local at=centre+V(math.cos(phase)*radius,6*math.sin(phase*2),math.sin(phase)*radius*1.26)
        local forward=V(-math.sin(phase),12*math.cos(phase*2)/radius,1.26*math.cos(phase))
        local frame=CFrame.lookAt(at,at+forward)*R(0,0,.28+.16*math.sin(phase))
        b.body.CFrame=frame
        b.tail.CFrame=frame*C(0,0,1.42)
        local flap=.59*math.sin(now*13+k)*math.max(0,math.sin(phase*2))^4
        for side=-1,1,2 do
            local shoulder=frame*R(0,0,side*(.12+flap))
            b[side][1].CFrame=shoulder*C(1.2*side,0,0)
            b[side][2].CFrame=shoulder*C(2.36*side,0,0)*R(0,-side*.24,-side*(.22+.35*flap))*C(.95*side,0,0)
        end
        b.group.Parent=world
    end
end

local active={}
local function refresh(pos,detail,now)
    local alpine=pos and pos.Z< -5184
    local index=pos and math.floor((-pos.Z-(alpine and 5184 or 0))/(alpine and 50 or 36)) or -100
    local radius=({3,4,5})[detail]
    local density=({3,5,7})[detail]
    local budget=4
    local wanted={}
    for step=0,2*radius do
        local i=index+math.floor(step%2==0 and step/2 or -(step+1)/2)
        if i>=0 and i<(alpine and 99 or 144) then
            for j=1,density do
                local key=(alpine and 5000 or 0)+10*i+j
                wanted[key]=true
                local slot=active[key]
                if budget>0 and (not slot or (slot.retry and slot.retry<=now)) then
                    local group,dust=patch(i,j,alpine)
                    active[key]={group=group,dust=dust,retry=group==nil and now+2 or nil}
                    budget=budget-1
                end
            end
        end
    end
    local gust=player:GetAttribute("GustDirection") or 0
    for key,slot in pairs(active) do
        if not wanted[key] then
            if slot.group then slot.group:Destroy() end
            active[key]=nil
        elseif slot.dust then
            slot.dust.EmissionDirection=gust>0 and Enum.NormalId.Right or Enum.NormalId.Left
            slot.dust.Enabled=gust~=0
        end
    end
end

local nextPatch=0
while player.Parent do
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    local pos=root and root.Position
    local detail=math.clamp(player:GetAttribute("YatraDetail") or (mobile and 1 or 2),1,3)
    local now=workspace:GetServerTimeNow()
    if now>=nextPatch then
        refresh(pos,detail,now)
        nextPatch=now+.15
    end
    fly(pos,detail,now)
    task.wait(birds[1] and birds[1].group.Parent and .04 or .15)
end
for _,b in ipairs(birds) do b.group:Destroy() end
world:Destroy()
