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
    -- Fern fronds radiate from the same sampled root. Keep mobile at the
    -- original blade count and vary height without adding more terrain casts.
    if not mobile and not high and not reed and hue<4 then
        for j=0,4 do
            local leaf=f*R(0,j*2.4+hue,0)*R(.48+.11*(j%3),0,0)
            local size=scale*(1.6+.29*(j%3))
            part(group,"Fern frond",V(.43*size,.19*size,size),leaf*C(0,.12,-size*.44),
                green:Lerp(rgb(39,85,53),.25+.13*j),M.Grass,"WedgePart")
        end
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

-- The tagged bottom ring is the only anchor for these decorations. Ignore
-- the small ridge bell, which has no lintel. Stream out with the rig.
local tags=game:GetService("CollectionService")
local garlands={}
local function dressBell(p,stop)
    local group=Instance.new("Folder")
    group.Name="Bell garland"
    local saffron,ochre,red=rgb(235,128,32),rgb(255,198,60),rgb(162,43,31)
    local frame=C(p.Position+V(0,2.15,0))
    local rich=stop==144 or stop==0
    local count=rich and 8 or 6
    for j=-count,count do
        local t=j/count
        local x=t*1.82
        local sag=(rich and .72 or .42)*(1-t*t)
        local color=(j+stop/24)%5<2 and ochre or saffron
        local size=rich and .33 or .42
        part(group,"Marigold",V(size,size,.34),frame*C(x,-sag,.27),
            color,M.Fabric).Shape=Enum.PartType.Ball
    end
    for s=-1,1,2 do
        local post=frame*C(1.55*s,0,0)
        local length=rich and 1.9 or .83+(stop/24+s)%3*.22
        part(group,"Woven band",V(.4,.48,.54),post*C(0,-.54,0),red,M.Fabric)
        for j=-1,1,2 do
            part(group,"Golden thread",V(.42,.052,.56),post*C(0,-.54+.15*j,0),ochre,M.Fabric)
        end
        local tail=post*C(.18*s,-.6,.21)*R(-.12,0,.13*s)
        part(group,"Saffron tie",V(.31,length,.072),tail*C(0,-length*.5,0),
            stop%48==0 and saffron or red,M.Fabric)
        part(group,"Woven hem",V(.32,.1,.082),tail*C(0,-length+.09,0),ochre,M.Fabric)
    end
    group.Parent=world
    return group
end
local function bells(pos)
    for p,group in pairs(garlands) do
        if not pos or not p:IsDescendantOf(workspace) or (p.Position-pos).Magnitude>126 then
            group:Destroy()
            garlands[p]=nil
        end
    end
    if not pos then return end
    for _,p in ipairs(tags:GetTagged("YatraBell")) do
        if not garlands[p] and p.Name=="Ghanta" and p:IsDescendantOf(workspace)
            and (p.Position-pos).Magnitude<105 then
            local stop=p:GetAttribute("Stop")
            if stop then garlands[p]=dressBell(p,stop) end
        end
    end
end

-- Low, elongated snow ribs run with the crosswind. Blue ice blades stay
-- on surveyed glacier patches. Both replace an outcrop at the same cost.
local function alpinePatch(group,ground,rng,ice)
    local base=ground*R(0,rng:NextNumber(-.18,.18),0)
    local scale=rng:NextNumber(.79,1.22)
    for i=0,2 do
        local f=base*C(i*.41*scale,0,(i-1)*1.12*scale)
        if ice then
            local height=scale*rng:NextNumber(1.4,3.3)
            part(group,"Glacial fin",V(1.3*scale,height,2.5*scale),
                f*R(-.21,.11*i,.31)*C(0,height*.23,0),
                rgb(139+13*i,182+8*i,201+6*i),M.Glacier,"WedgePart")
        else
            local length=scale*rng:NextNumber(4,8)
            part(group,"Wind crust",V(length,.63*scale,1.72*scale),
                f*R(0,.045*i,.03),rgb(209+4*i,223+3*i,236+2*i),M.Snow).Shape=Enum.PartType.Ball
        end
    end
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
    local ground=CFrame.fromMatrix(hit.Position-up*.08,right,up)
    local frame=ground*R(0,rng:NextNumber(0,6.28),0)
    local meadowAt
    local grass=m==M.LeafyGrass or m==M.Grass or m==M.Ground
    if not alpine and hit.Normal.Y>.79 and ((grass and u<126) or (bank and u<70 and rng:NextNumber()<.35)) then
        foliage(group,frame,rng,bank,u>84)
        if not bank and u<112 and up.Y>.93 and j%2==0 then
            -- Near-flat patches get a second offset rosette. A short
            -- footprint limits floating leaves at the edge of steep banks.
            local leaf=frame*C(1.15,0,-.75)
            for blade=1,4 do
                local h=rng:NextNumber(.85,1.66)
                part(group,"Sedge",V(.33,h,.14),leaf*R(0,2.4*blade,0)*R(.72,0,0)*C(0,h*.4,0),
                    u<84 and rgb(59+blade*8,100+blade*6,49) or rgb(161,149,78),M.Grass,"WedgePart")
            end
        end
        if u<72 and grass and up.Y>.92 and i%3==1 then meadowAt=hit.Position end
    elseif alpine and (m==M.Glacier or (m==M.Snow and up.Y>.88 and rng:NextNumber()<.56)) then
        alpinePatch(group,ground,rng,m==M.Glacier)
    else
        outcrop(group,frame,rng,bank,m==M.Snow)
    end
    group.Parent=world
    return group,nil,meadowAt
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
-- At most one small colony per client. Select a live, terrain-backed
-- meadow near the player. The encounter ends as soon as the patch unloads.
local colony
local function meadow(pos,detail,now)
    local night=player:GetAttribute("Night")==true
    local clear=(player:GetAttribute("Weather") or "Clear")=="Clear"
    local show=pos and detail>=2 and clear
    if colony and (not show or night~=colony.night or active[colony.key]~=colony.slot
        or (pos-colony.origin).Magnitude>72) then
        colony.group:Destroy()
        colony=nil
    end
    if not show or colony then return end
    local nearest,choice=59
    for key,slot in pairs(active) do
        if slot.meadow then
            local dist=(pos-slot.meadow).Magnitude
            if dist<nearest then nearest,choice=dist,key end
        end
    end
    if not choice then return end
    local target=active[choice]
    local group=Instance.new("Folder")
    group.Name=night and "Fireflies" or "Butterflies"
    colony={group=group,origin=target.meadow,slot=target,key=choice,night=night,start=now}
    local anchor=C(target.meadow)
    for i=1,(night and 6 or 3) do
        if night then
            local glow=part(group,"Glow",V(.12,.12,.12),anchor,rgb(226,249,113),M.Neon)
            glow.Shape=Enum.PartType.Ball
            colony[i]=glow
        else
            local tint=i==1 and rgb(247,172,52) or rgb(240,228,184)
            local wings={}
            for s=-1,1,2 do
                wings[s]=part(group,"Wing",V(.43,.06,.54),anchor,tint,M.Fabric,"WedgePart")
            end
            colony[i]=wings
        end
    end
    group.Parent=world
end
local function flutter(now)
    if not colony then return end
    local fade=math.min(1,(now-colony.start)*2)
    for i,bug in ipairs(colony) do
        local t=now*(.72+i*.08)+colony.key+i*2.1
        local at=colony.origin+V(2.2*math.sin(t),3.8+.85*math.sin(t*2.7),1.73*math.cos(t))
        if colony.night then
            bug.CFrame=C(at)
            bug.Transparency=1-fade*(.5+.5*math.sin(t*3.5))^2
        else
            local forward=V(2.2*math.cos(t),.48*math.cos(t*2.7),-1.73*math.sin(t))
            local frame=CFrame.lookAt(at,at+forward)
            local beat=.56+.59*math.sin(now*23+i*3)
            for s=-1,1,2 do
                bug[s].CFrame=frame*R(0,0,s*beat)*C(s*.21,0,0)
                bug[s].Transparency=1-fade
            end
        end
    end
end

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
                    local group,dust,meadowAt=patch(i,j,alpine)
                    active[key]={group=group,dust=dust,meadow=meadowAt,retry=group==nil and now+2 or nil}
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
        bells(pos)
        meadow(pos,detail,now)
        nextPatch=now+.15
    end
    fly(pos,detail,now)
    flutter(now)
    task.wait((colony or (birds[1] and birds[1].group.Parent)) and .04 or .15)
end
for _,b in ipairs(birds) do b.group:Destroy() end
world:Destroy()
