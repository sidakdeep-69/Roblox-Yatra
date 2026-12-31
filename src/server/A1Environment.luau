-- Gaurikund to Jungle Chatti only. Deterministic, original procedural environment.
local A1={}
local Villages=require(script.Parent:WaitForChild("TrailVillages"))
local V,C,rgb=Vector3.new,CFrame.new,Color3.fromRGB
local M=Enum.Material
local rot=CFrame.Angles
local n=math.noise

function A1.new(ctx)
    local first={}
    local terrain,points=ctx.terrain,ctx.points
    local folder=Instance.new("Folder",ctx.map)
    folder.Name="A1_Gaurikund_JungleChatti"
    local rng=Random.new(519)
    local function rand(a,b) return rng:NextNumber(a,b) end
    local function part(name,size,cf,color,mat,collide)
        local p=Instance.new("Part")
        p.Name=name
        p.Size=size
        p.CFrame=cf
        p.Color=color
        p.Material=mat or M.Rock
        p.Anchored=true
        p.CanCollide=collide==true
        p.CanTouch=false
        p.CanQuery=collide==true
        p.Parent=folder
        return p
    end
    local function bar(name,a,b,w,h,col,mat,collide)
        return part(name,V(w,h,(a-b).Magnitude+.15),CFrame.lookAt((a+b)*.5,b),col,mat,collide)
    end
    local function rock(name,p,s,col,mat)
        local r=part(name,s,C(p)*rot(rand(-.42,.42),rand(0,6.28),rand(-.5,.5)),col,mat,false)
        r.Shape=Enum.PartType.Ball
        return r
    end
    local function trunk(a,b,r,col)
        local p=part("Bark",V((a-b).Magnitude,r,r),CFrame.lookAt((a+b)*.5,b)*rot(0,math.pi*.5,0),col,M.Wood,false)
        p.Shape=Enum.PartType.Cylinder
        return p
    end
    local function smooth(t)
        t=math.clamp(t,0,1)
        return t*t*(3-2*t)
    end
    local function stream(u)
        local i=math.floor(u)
        local x=ctx.river(u)
        return x-points[i]:Lerp(points[i+1],u-i).X
    end
    local function waterline(u)
        local _,y=ctx.river(u)
        return y
    end
    local fallZ=-475
    local fallY=waterline(-fallZ/36)
    -- Follow the same wandering thalweg for the rock channel, lips and pools.
    -- The two intermediate basins have real voxel water under the whitewater.
    local function spineZ(x)
        return fallZ+4.8*math.sin((x-111)/12)-1.7*math.sin((x-110)/6)
    end
    local bed={{96,-12},{115,-10},{122,22},{126,14},{134,14},{142,54},
        {146,46},{154,46},{162,96},{166,90},{176,93},{188,100},{201,109},{213,113}}
    local function widthAt(x,z,u)
        local _,_,width=ctx.river(u)
        return width
    end
    local function channelFloor(x)
        for i=2,#bed do
            local p,q=bed[i-1],bed[i]
            if x<=q[1] then
                return fallY+p[2]+(q[2]-p[2])*smooth((x-p[1])/(q[1]-p[1]))
            end
        end
        return fallY+113
    end
    function first.cascade(x,z,h,mat)
        local rough=n(x/47,z/73,.71)*9
        local basin
        if x>103 and x<263 then
            local gully=math.abs(z-spineZ(x))
            if gully<61 then
                local t=smooth((x-103)/15)*smooth((263-x)/50)*smooth((61-gully)/36)
                local target=channelFloor(x)+math.max(0,gully-10)*1.66+rough*smooth((gully-8)/13)
                h=h+(target-h)*t
                if t>.12 then mat=M.Rock end
                if gully<18 and x>=124 and x<=181 then
                    local level=fallY+(x<144 and 22 or (x<164 and 54 or 96))
                    if h<level then basin=level end
                end
            end
        end
        return h,mat,basin
    end

    -- Individual stone slabs with an overlapping load-bearing foundation.
    -- A continuous handrail follows the drop-off, except at rest landings.
    function first.trail(i,a,b,rise)
        if i<=2 then return end -- The bazaar owns the first 72 studs.
        local axis=V(b.X-a.X,0,b.Z-a.Z)
        local length=axis.Magnitude
        local yaw=CFrame.lookAt(Vector3.zero,axis)
        local steps=math.max(6,math.ceil(rise/.55))
        local stone=rgb(101,103,100)
        local iron=rgb(61,70,74)
        for j=1,steps do
            local p=a:Lerp(b,(j-.5)/steps)
            local f=C(p)*yaw
            local depth=length/steps
            local overlap=(i<=2 or rise==0) and 0 or ((j==1 or j==steps) and 5 or 0)
            part("Trail foundation",V(15.4,6.1,depth+overlap),f*C(0,-3.19,0),stone,M.Cobblestone,true)
            local cut=rand(-1.6,1.6)
            for k=1,2 do
                local left=k==1
                local w=left and 7.6+cut or 7.6-cut
                local x=left and (-7.62+w/2) or (7.62-w/2)
                local tone=rng:NextInteger(102,139)
                part("Split slate paver",V(w-.10,.28,depth-.08),
                    f*C(x,-.08+.065*(i%2),0),rgb(tone+8,tone+5,tone),M.Slate,true)
            end
            if i>2 and i<23 and i~=12 and i~=13 then
                part("Uphill dry stone base",V(1.5,2.3,depth+.2),f*C(-7.8,-.10,0),rgb(102,108,105),M.Cobblestone,true)
                part("Wall cap",V(1.73,.35,depth+.23),f*C(-7.8,1.19,0),rgb(139,140,133),M.Slate,true)
                part("River-side curb",V(1.0,.55,depth+.2),f*C(8.05,.15,0),rgb(107,111,105),M.Cobblestone,true)
            end
        end
        if i>2 and i<23 and i~=12 and i~=13 and i~=16 and i~=19 then
            do
                local function edge(p,y)
                    assert(p, "Missing railing endpoint")
                    local index=p==a and i-1 or i
                    if p==a or p==b then
                        local delta=points[index+1]-points[index-1]
                        local frame=CFrame.lookAt(Vector3.zero,V(delta.X,0,delta.Z))
                        return (C(p)*frame*C(8.1,y,0)).Position
                    end
                    return (C(p)*yaw*C(8.1,y,0)).Position
                end
                for j=0,2 do
                    local f=C(edge(a,1.83):Lerp(edge(b,1.83),j/3))
                    part("Rail post",V(.32,3.2,.32),f,iron,M.Metal,true)
                    part("Rail footing",V(.70,.35,.70),C(edge(a,.50):Lerp(edge(b,.50),j/3)),stone,M.Cobblestone,true)
                end
                for _,h in ipairs({1.65,3.43}) do
                    bar("Galvanized trail railing",edge(a,h),edge(b,h),.26,.26,iron,M.Metal,true)
                end
            end
        end
    end
    local function pine(p,s,detail)
        local f=C(p)*rot(0,rand(0,6.28),rand(-.038,.038))
        local bark=rgb(87,66,47)
        local carrier=part("Deodar canopy",V(.2,.2,.2),f,bark,M.Wood,false)
        carrier.Transparency=1
        carrier:SetAttribute("PineScale",s)
        local function at(x,y,z) return (f*C(x*s,y*s,z*s)).Position end
        trunk(at(0,-1,0),at(.14,14,0),1.20*s,bark)
        trunk(at(.14,14,0),at(.10,28,0),.62*s,bark)
        local hue=rand(-7,8)
        carrier:SetAttribute("Spread",.91+.19*math.sin(p.Z*.41))
        carrier:SetAttribute("Needles",rgb(229+hue*3,243+hue,222-hue*2))
        for level=0,6 do
            local reach=(8.7-level*1.13)*s
            local count=detail and (level<4 and 4 or 3) or (level<4 and 3 or 2)
            local y=(6.6+level*3.05+rand(-.52,.52))*s
            for j=1,count do
                local phi=j*6.283/count+level*2.399+rand(-.22,.22)
                local a=f*rot(0,phi,0)
                local branchLen=reach*rand(.72,1.17)
                local root=(a*C(0,y,0)).Position
                local tip=(a*C(0,y-.65*s,-branchLen*.86)).Position
                if detail and level<3 and j%2==1 then trunk(root,tip,.21*s,bark) end
                local needle=Instance.new("WedgePart")
                needle.Name="Deodar needle spray"
                needle.Anchored=true
                needle.CanCollide=false
                needle.CanTouch=false
                needle.CanQuery=false
                needle.Material=M.Grass
                needle.Color=rgb(32+level*3+hue,63+level*4+hue,48+level*3+hue)
                needle.Size=V(branchLen*rand(.7,.99), (3.5-level*.14)*s,branchLen)
                needle.CFrame=a*C(0,y+.4*s,-branchLen*.47)*rot(rand(-.21,.02),0,rand(-.23,.23))
                needle.Parent=carrier
                if detail and level<4 and j%2==0 then
                    local tuft=part("Needle cluster",V(branchLen*.47,1.5*s,branchLen*.53),a*C(0,y-.48*s,-branchLen*.67)*rot(-.32,.36,.23),rgb(27+hue,57+hue,42+hue),M.Grass,false)
                    tuft.Shape=Enum.PartType.Ball
                    tuft.Parent=carrier
                end
            end
        end
        local crown=part("Leader",V(2.9*s,5.8*s,2.9*s),f*C(0,27.2*s,0),rgb(54+hue,93+hue,65+hue),M.Grass,false)
        crown.Shape=Enum.PartType.Ball
        crown.Parent=carrier
        game:GetService("CollectionService"):AddTag(carrier,"YatraCedar")
    end
    local function sign(cf,words,w,h)
        local panel=part("Painted timber sign",V(w,h,.26),cf,rgb(46,81,77),M.Wood,false)
        local gui=Instance.new("SurfaceGui",panel)
        gui.Face=Enum.NormalId.Front
        gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize
        local text=Instance.new("TextLabel",gui)
        text.Size=UDim2.fromScale(1,1)
        text.BackgroundTransparency=1
        text.Text=words
        gui.CanvasSize=Vector2.new(math.floor(94*w/h),94)
        text.TextScaled=true
        text.Font=Enum.Font.GothamBold
        text.TextColor3=rgb(245,228,186)
    end
    function first.stall(pos,name,bazaar)
        local f=C(pos)*rot(0,math.pi/2,0)
        local function b(n,x,y,z,w,h,d,col,m,solid)
            return part(n,V(w,h,d),f*C(x,y,z),col,m,solid)
        end
        local teak=rgb(110,75,49)
        b("Stall stone plinth",0,-.56,0,12,1.15,7,rgb(118,122,116),M.Cobblestone,true)
        if bazaar and Villages.install(f*C(0,.02,0),name,folder) then
            -- One invisible solid and one prompt per stand, regardless of mesh count.
            local proxy=b(name,0,1.58,0,6.95,3.16,4.28,teak,M.Wood,true)
            proxy.Transparency=1
            return proxy
        end
        if name=="Gola" then
            local cart=b("Gola",0,2,0,7.5,2.45,4,rgb(184,47,34),M.Wood,true)
            for _,x in ipairs({-3,3}) do
                b("Canopy upright",x,4.75,1.6,.18,5,.18,teak,M.Metal)
                local wheel=b("Cart wheel",x,1,-1.98,.26,2,2,teak,M.Metal)
                wheel.Shape=Enum.PartType.Cylinder
                wheel.CFrame=f*C(x,1,-1.98)*rot(0,math.pi/2,0)
            end
            b("Red canopy",0,7,0,8.2,.34,4.8,rgb(194,51,38),M.Fabric)
            sign(f*C(0,6.6,-2.45),"बर्फ़ गोला   •   GOLA",8.2,1.15)
            for j=-4,4 do
                local tone=({rgb(186,45,28),rgb(72,131,58),rgb(228,146,29)})[j%3+1]
                local bottle=b("Syrup",j*.7,3.88,0,1.3,.44,.44,tone,M.Glass)
                bottle.Shape=Enum.PartType.Cylinder
                bottle.CFrame=bottle.CFrame*rot(0,0,math.pi/2)
            end
            return cart
        end
        b("Rear boards",0,3.9,3.1,11.6,7.6,.45,teak,M.WoodPlanks,true)
        for _,x in ipairs({-5.5,5.5}) do
            for _,z in ipairs({-3,3}) do
                b("Timber column",x,4,z,.48,8.1,.48,teak,M.Wood,true)
            end
        end
        for j=-5,5 do
            local roof=b("Corrugated awning",j*1.06,8.4,0,1.2,.46,8.5,
                j%2==0 and rgb(163,62,39) or rgb(188,82,49),M.Metal,false)
            roof.CFrame=roof.CFrame*rot(.10,0,0)
        end
        local counter=b(name,0,1.62,-2.2,10.6,3.24,1.9,teak,M.WoodPlanks,true)
        b("Counter top",0,3.32,-2.2,10.9,.18,2.3,rgb(183,147,105),M.Wood,true)
        sign(f*C(0,6.6,-3.5),name=="Chai" and "चाय   •   PAHADI CHAI" or "पराठा   •   PARATHA",10.4,1.35)
        for j=1,5 do
            b("Tea glass",-4.2+j*.75,3.64,-2.16,.40,.46,.40,rgb(180,152,115),M.Glass,false)
        end
        local kettle=b("Kettle",2.7,3.86,-2.30,1.05,.9,1.05,rgb(127,133,132),M.Metal,false)
        kettle.Shape=Enum.PartType.Ball
        local steam=Instance.new("ParticleEmitter",kettle)
        steam.Texture="rbxasset://textures/particles/smoke_main.dds"
        steam.Rate=4
        steam.Speed=NumberRange.new(.8,1.4)
        steam.Lifetime=NumberRange.new(1,1.5)
        steam.Size=NumberSequence.new(.28,1)
        steam.Transparency=NumberSequence.new(.6,1)
        b("Bench",0,1.1,-5.0,5.5,.35,1.3,teak,M.WoodPlanks,true)
        for _,x in ipairs({-2,2}) do
            b("Bench support",x,.5,-5.0,.35,1,.85,teak,M.Wood,true)
        end
        Villages.tea(f,part)
        return counter
    end
    local function soundAt(parent,id,volume,range)
        local sound=Instance.new("Sound",parent)
        sound.Name="Environment loop"
        game:GetService("CollectionService"):AddTag(sound,"YatraWater")
        sound.SoundId="rbxassetid://"..id
        sound.Volume=volume
        sound.Looped=true
        sound.RollOffMinDistance=range*.17
        sound.RollOffMaxDistance=range
        sound:Play()
    end
    function first.scenery(surface)
        if workspace:GetAttribute("YatraManualTerrain")~=true then
        terrain.WaterColor=rgb(43,107,119)
        terrain.WaterTransparency=.33
        terrain.WaterReflectance=.12
        terrain.WaterWaveSize=.17
        terrain.WaterWaveSpeed=12
        end
        -- Clustered pines and exposed boulders, with a clear walking corridor.
        for i=1,22 do
            local a=points[i-1]
            for side=-1,1,2 do
                for j=1,(i%3==0 and 2 or 1) do
                    local x=a.X+side*rand(j==1 and 30 or 56,j==1 and 56 or 89)
                    local z=a.Z-rand(5,29)
                    local center=a:Lerp(points[i],(a.Z-z)/36)
                    x=x+center.X-a.X
                    local h,m,water=surface(x,z)
                    if i>3 and i~=12 and i~=13 and not water and m~=M.Snow and not (i>=12 and i<=19 and side==1) then
                        pine(V(x,h-.6,z),rand(.77,1.48),j==1)
                    end
                end
                local x=a.X+side*rand(17,24)
                local z=a.Z-rand(7,25)
                x=x+a:Lerp(points[i],(a.Z-z)/36).X-a.X
                local h=surface(x,z)
                if i>3 and i~=12 and i~=13 and not (side==1 and i>=15 and i<=19) then rock("Weathered boulder",V(x,h-.65,z),V(rand(3,7),rand(2,4),rand(4,8)),rgb(112,117,111),M.Rock) end
            end
        end
        -- Secondary canopy and low plants grow in irregular groups. Leave
        -- the overlook, shortcut and inside of tight curves clear.
        for i=3,21 do
            for _,side in ipairs({-1,1}) do
                local lookout=side==1 and i>=11 and i<=19
                if not lookout and i~=12 then
                    local seed=points[i]:Lerp(points[i+1],rand(.24,.76))
                    for j=1,4 do
                        local x=seed.X+side*rand(22,49)
                        local z=seed.Z+rand(-9,9)
                        local h,_,w=surface(x,z)
                        if not w then
                            local scale=rand(.52,1.55)
                            local p=V(x,h-.46,z)
                            if j==1 or (j==3 and side<0) then
                                pine(p,scale*.71,false)
                            else
                                for l=1,5 do
                                    local frond=Instance.new("WedgePart")
                                    frond.Name="Bracken"
                                    frond.Anchored=true
                                    frond.CanCollide=false
                                    frond.CanTouch=false
                                    frond.CanQuery=false
                                    frond.Size=V(.8,.55,3.4)*scale
                                    frond.Color=rgb(49+l*4,79+l*6,48)
                                    frond.Material=M.Grass
                                    frond.CFrame=C(p)*rot(0,l*2.4,0)*rot(.56+l*.08,0,0)*C(0,0,-1.48*scale)
                                    frond.Parent=folder
                                end
                            end
                        end
                    end
                    if side<0 then
                        local x=seed.X-rand(76,123)
                        local h=surface(x,seed.Z)
                        pine(V(x,h-1,seed.Z),rand(.78,1.63),false)
                    end
                end
            end
        end
        -- Irregular sapling pockets on stable banks, outside the bridge footprint.
        for _,i in ipairs({5,8,11,15,19,21}) do
            local q=points[i]
            for j=1,4 do
                local x=q.X-58-16*math.cos(i+j*2.36)
                local z=q.Z+22*math.sin(j*2.36)
                local h,m,w=surface(x,z)
                if not w and m~=M.Snow and math.abs(surface(x+5,z)-h)<5 then
                    pine(V(x,h-.75,z),.34+j*.115,false)
                end
            end
        end
        -- Small flowering understory only near the trail, far from timber
        -- junctions. Reuse the carved bank height to avoid floating shrubs.
        for _,index in ipairs({3,4,6,7,9,10,14,16,18,20,21}) do
            local center=points[index]:Lerp(points[index+1],rand(.23,.72))
            for j=1,2 do
                local x,z=center.X-rand(14,20),center.Z+rand(-5,5)
                local ground,_,water=surface(x,z)
                if not water then
                    local base=V(x,ground+.2,z)
                    local size=rand(.82,1.43)
                    for k=0,2 do
                        local theta=k*2.094
                        local q=base+V(math.sin(theta)*1.29,1.24,math.cos(theta)*1.29)*size
                        trunk(base-V(0,.5,0),q,.23*size,rgb(87,66,47))
                        for j=1,4 do
                            local leaf=Instance.new("WedgePart")
                            leaf.Name="Buras leaves"
                            leaf.Size=V(1.6,.82,2.5)*size
                            leaf.Material=M.Grass
                            leaf.Color=rgb(48+3*k,82+5*k,51+2*k)
                            leaf.Anchored=true
                            leaf.CanCollide=false
                            leaf.CanTouch=false
                            leaf.CanQuery=false
                            leaf.CFrame=C(q)*rot(0,theta+j*1.57,0)*rot(.56,0,0)*C(0,0,-.75*size)
                            leaf.Parent=folder
                        end
                        if k<2 then
                            rock("Buras blossom",q+V(.82,1.24,0)*size,V(1.1,.82,1)*size,
                                k==0 and rgb(163,51,54) or rgb(202,87,99),M.SmoothPlastic)
                        end
                    end
                end
            end
        end
        -- A narrow timber traverse cuts across the elbow of the stone road.
        -- Both ends are flush with the pavers. Everyone can take the stairs.
        for _,pair in ipairs({{15,16},{19,18}}) do
            local stop=points[pair[2]]
            local near=points[pair[1]]:Lerp(stop,.46)
            local delta=points[pair[2]+1]-points[pair[2]-1]
            local edge=V(-delta.Z,0,delta.X).Unit*8.1
            local front=near+V(9,0,0)
            local rear=stop+edge
            part("Trail fork post",V(.37,3.64,.37),C(front+V(0,1.7,0)),rgb(61,70,74),M.Metal,true)
            for _,y in ipairs({1.65,3.43}) do
                local up=V(0,y,0)
                bar("Trail fork rail",front+up,rear+up,.26,.26,rgb(61,70,74),M.Metal,true)
            end
        end
        local from,to=points[15],points[19]
        local delta=to-from
        local across=V(-delta.Z,0,delta.X).Unit
        local function deck(t) return from:Lerp(to,t) end
        -- Only the central timber span closes. Never materialize rocks inside a traveler.
        task.spawn(function()
            local players=game:GetService("Players")
            local random=Random.new()
            local rocks={}
            local mid=deck(.5)
            local function occupied()
                for _,who in ipairs(players:GetPlayers()) do
                    local root=who.Character and who.Character:FindFirstChild("HumanoidRootPart")
                    if root and (root.Position-mid).Magnitude<24 then return true end
                end
                return false
            end
            local function signal(words)
                for _,who in ipairs(players:GetPlayers()) do
                    local root=who.Character and who.Character:FindFirstChild("HumanoidRootPart")
                    if root and (root.Position-mid).Magnitude<170 then
                        who:SetAttribute("Notice",words)
                        task.delay(5,function()
                            if who.Parent and who:GetAttribute("Notice")==words then who:SetAttribute("Notice","") end
                        end)
                    end
                end
            end
            for i=1,7 do
                local p=rock("Timber walk rockfall",mid,V(4,4,5),rgb(103,89,76),M.Slate)
                p.Transparency=1
                rocks[i]={p=p,at=C(mid+across*((i-1)%3-1)*2.2+V(0,i==7 and 5.2 or 1.5,i==7 and 0 or i<=3 and -2 or 2))*rot(i*.57,i,.22)}
            end
            while folder.Parent do
                task.wait(random:NextInteger(55,115))
                if not folder.Parent then return end
                signal("Rockfall in 7s • Leave the timber walk or take the stairs")
                task.wait(7)
                if not occupied() then
                    for frame=1,15 do
                        local t=frame/15
                        for i,r in ipairs(rocks) do
                            r.p.Transparency=0
                            r.p.CFrame=r.at+V(-9*(1-t),(11+i)*(1-t*t),0)
                        end
                        task.wait(.055)
                    end
                    if not occupied() then
                        for _,r in ipairs(rocks) do r.p.CanQuery=true r.p.CanCollide=true end
                        signal("Timber walk blocked • Stone stairs open")
                        task.wait(random:NextInteger(19,32))
                    end
                    for _,r in ipairs(rocks) do r.p.CanCollide=false r.p.CanQuery=false r.p.Transparency=1 end
                end
                signal("Timber walk clear")
            end
        end)
        for j=1,58 do
            local a,b=deck((j-1)/58),deck(j/58)
            local tone=104+j%5*6
            bar("Gorge footboard",a-V(0,.26,0),b-V(0,.26,0),6.6,.54,rgb(tone,tone-30,tone-55),M.WoodPlanks,true)
        end
        for _,side in ipairs({-1,1}) do
            local offset=across*(3.21*side)
            bar("Timber stringer",from+offset-V(0,.75,0),to+offset-V(0,.75,0),.51,.92,rgb(73,52,41),M.Wood,true)
            local prev
            for j=1,9 do
                local p=deck(j/10)+offset
                local ground=surface(p.X,p.Z)
                local bottom=math.min(ground-2,p.Y-1)
                part("Trestle",V(.4,p.Y+3-bottom,.4),C(p.X,(bottom+p.Y+3)/2,p.Z),rgb(91,61,48),M.Wood,true)
                if prev then
                    for _,y in ipairs({1.2,2.8}) do
                        if not (side==1 and y>2 and j==5) then
                            local up=V(0,y,0)
                            bar("Guide rope",prev+up,p+up,.17,.17,rgb(204,174,112),M.Fabric,true)
                        else
                            local up=V(0,y,0)
                            local rope=bar("Mended rope",prev+up,p+up,.2,.2,rgb(238,181,88),M.Fabric,false)
                            rope.Transparency=1
                            game:GetService("CollectionService"):AddTag(rope,"YatraMended")
                            for _,post in ipairs({prev,p}) do
                                bar("Loose rope end",post+up,post+V(.18,.91,.4),.17,.17,rgb(221,149,63),M.Fabric,false)
                            end
                        end
                    end
                end
                prev=p
            end
        end
        sign(C(from+V(-2,5,-9))*rot(0,math.pi,0),"STAIRS  ↖   |   ↗  TIMBER WALK",13,1.6)
        part("Fork marker",V(.38,6,.38),C(from+V(-2,2,-9)),rgb(97,72,46),M.Wood,false)
        sign(C(points[12]+V(18,5.6,8.9))*rot(0,math.pi,0),"LOOKOUT  •  DADAJI’S NOTE",8,1.13)
        part("Lookout post",V(.24,5.9,.24),C(points[12]+V(21,2.93,8.9)),rgb(99,70,46),M.Wood,false)
        local tap=points[12]+V(15,0,-7.1)
        part("Refill stand",V(2.7,2.8,1.55),C(tap+V(0,1.4,0)),rgb(66,121,122),M.Metal,true)
        local tank=part("Drinking water",V(2.6,2.15,2.15),C(tap+V(0,4,0))*rot(0,0,math.pi/2),rgb(127,172,189),M.Glass,false)
        tank.Shape=Enum.PartType.Cylinder
        sign(C(tap+V(-1.47,2,0))*rot(0,math.pi/2,0),"WATER",2,.87)
        -- Curved spouts and moving streaks. An opaque-enough blue core stays
        -- visible even when the graphics tier limits spray particles.
        local function origin(name,p)
            local anchor=part(name,V(.2,.2,.2),C(p),rgb(255,255,255),M.SmoothPlastic,false)
            anchor.Transparency=1
            anchor.CastShadow=false
            return anchor
        end
        local pivot=origin("Mandakini tributary",V(137,fallY+46,fallZ))
        local function pin(parent,p,axis)
            local a=Instance.new("Attachment")
            -- Keep the downstream point in world space on tilted boulders.
            a.Position=parent.CFrame:PointToObjectSpace(p)
            a.Axis=parent.CFrame:VectorToObjectSpace(axis)
            a.Parent=parent
            return a
        end
        local function ribbon(parent,a,b,width,tip,alpha,tone,bend,rate)
            local sheet=Instance.new("Beam")
            sheet.Attachment0=pin(parent,a,V(-1,0,0))
            sheet.Attachment1=pin(parent,b,bend>0 and V(0,-1,0) or V(-1,0,0))
            sheet.CurveSize0=bend
            sheet.CurveSize1=bend*1.88
            sheet.Segments=bend>0 and 10 or 4
            sheet.Width0=width
            sheet.Width1=tip
            sheet.FaceCamera=true
            sheet.Color=ColorSequence.new(tone,rgb(226,243,239))
            sheet.Transparency=NumberSequence.new({
                NumberSequenceKeypoint.new(0,rate and 1 or .62),
                NumberSequenceKeypoint.new(.16,alpha),
                NumberSequenceKeypoint.new(.82,math.min(.92,alpha+.09)),
                NumberSequenceKeypoint.new(1,rate and 1 or .78)})
            sheet.LightInfluence=.5
            if rate then
                sheet.Texture="rbxasset://textures/particles/smoke_main.dds"
                sheet.TextureLength=math.min(12,(a-b).Magnitude*.68)
                sheet.TextureSpeed=rate
            end
            sheet.Parent=parent
        end
        local function plume(p,w,speed,rate,life,acc)
            local anchor=origin("Glacial spray",p)
            anchor.Size=V(2,1,w)
            local spray=Instance.new("ParticleEmitter",anchor)
            spray.Texture="rbxasset://textures/particles/smoke_main.dds"
            spray.Rate=rate
            spray.Speed=NumberRange.new(speed*.62,speed)
            spray.Lifetime=NumberRange.new(life*.81,life)
            spray.Acceleration=acc
            spray.SpreadAngle=Vector2.new(23,36)
            spray.Color=ColorSequence.new(rgb(214,239,245))
            spray.Size=NumberSequence.new(1.4,w*.47)
            spray.Rotation=NumberRange.new(-145,145)
            spray.RotSpeed=NumberRange.new(-28,28)
            spray.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.38),NumberSequenceKeypoint.new(.56,.55),NumberSequenceKeypoint.new(1,1)})
            return anchor
        end
        local function point(x,y,z) return V(x,fallY+y,spineZ(x)+z) end
        local tiers={
            {point(163,98,0),point(142,53,1),11},
            {point(143,56,1),point(122,21,-1),15},
            {point(123,24,-1),point(105,-.65,0),18}
        }
        local prior=point(183,99,1)
        for i,tier in ipairs(tiers) do
            local lip,pool,w=table.unpack(tier)
            if i==1 then
            ribbon(pivot,prior,lip,w*.85,w,.18,rgb(94,157,162),0)
            ribbon(pivot,prior+V(0,.34,0),lip+V(0,.34,0),w*.98,w,.12,rgb(188,221,220),0,1.25)
            end
            -- Foam overlaps the next lip, avoiding daylight between tiers.
            ribbon(pivot,lip+V(.6,.6,0),pool-V(.4,0,0),w*.84,w*1.32,.38,rgb(155,208,215),7,1.7)
            plume(pool+V(-1,2,0),w*1.3,5,12,1.8,V(-7,-6,0))
            -- Off-centre divides change the width, throw and landing of each jet.
            for lane=-2,2 do
                local offset=(lane+rand(-.14,.14))*w/5
                local split=(i==2 and lane>0) and 2.5 or 0
                local line=lip+V(rand(-.7,.3),rand(-.2,.4),offset)
                local endP=pool+V(rand(-1.1,1),0,offset*1.22+split+rand(-1,1))
                local arc=rand(7.5,11.5)
                local width=w*rand(.2,.28)
                ribbon(pivot,line,endP,width,width*1.44,rand(.4,.58),
                    lane%2==0 and rgb(121,180,185) or rgb(167,209,215),arc)
                local shift=V(-.5,.2,rand(-1,1))
                ribbon(pivot,line+shift,endP+shift,width*.86,width*1.86,.09,
                    rgb(227,239,235),arc+.25,rand(1.65,2.75))
            end
            plume(lip,w*.82,1.3,12,1,V(-28,-2*(lip.Y-pool.Y),0))
            local spray=plume(pool,w,8.8,18,1.6,V(-4,-6,0))
            if i==3 then soundAt(spray,9116496231,.32,210) end
            for _,side in ipairs({-1,1}) do
                for j=1,5 do
                    local p=pool:Lerp(lip,j/6)+V(5,0,side*(w*.74+rand(2,6)))
                    local flake=part("Basalt ledge",V(rand(10,17),rand(5,10),rand(7,12)),
                        C(p)*rot(rand(-.22,.22),rand(-.4,.4),rand(.1,.52)),rgb(69,81,82),M.Slate,false)
                    if j%2==1 then flake.Shape=Enum.PartType.Ball end
                end
            end
        end
        for j=1,8 do
            local a=V(109,fallY+.54,fallZ+rand(-10,9))
            ribbon(pivot,a,a+V(-rand(8,16),-.36,rand(0,12)),rand(2,5),.18,.08,rgb(212,238,236),0,rand(.6,1.3))
        end
        for i=2,23,5 do
            local a=points[i]
            local x,z=a.X+stream(i),a.Z
            local h,_,w=surface(x,z)
            local emitter=part("Mandakini sound",V(1,1,1),C(x,w or h,z),rgb(255,255,255),M.SmoothPlastic,false)
            emitter.Transparency=1
            if w then soundAt(emitter,9116496231,.12,160) end
        end
        -- Rest shelter, decorative seating, route sign and prayer flags.
        local a=points[12]
        local shelter=a+V(-19,0,0)
        local f=C(shelter)
        part("Shelter terrace",V(16,2.4,15),f*C(0,-1.2,0),rgb(109,116,112),M.Cobblestone,true)
        for _,x in ipairs({-6,6}) do
            for _,z in ipairs({-5,5}) do
                part("Shelter pillar",V(.55,7,.55),f*C(x,3.5,z),rgb(105,77,53),M.Wood,true)
            end
        end
        -- The open side (+X) faces the waterfall. Keep a clear view from the benches.
        local cedar=rgb(101,66,45)
        for _,s in ipairs({-1,1}) do
            part("Shelter roof",V(17,.48,8),f*C(0,7.66,s*3.72)*rot(.29*s,0,0),rgb(60,100,101),M.Metal,true)
            part("Shelter beam",V(15,.48,.52),f*C(0,6.89,s*5),cedar,M.Wood,false)
            part("Shelter tie",V(.51,.49,12),f*C(6*s,6.87,0),cedar,M.Wood,false)
            part("King post",V(.51,1.92,.51),f*C(6*s,7.8,0),cedar,M.Wood,false)
            part("Windbreak rail",V(11.9,.28,.39),f*C(0,2.52,s*5),cedar,M.Wood,false)
        end
        part("Shelter ridge",V(17.3,.41,.55),f*C(0,8.82,0),cedar,M.Wood,false)
        part("Cedar windbreak",V(.36,4.58,10),f*C(-6,2.29,0),rgb(134,93,57),M.WoodPlanks,false)
        Villages.build({points=points,part=part,sign=sign,folder=folder})
        -- Follow the channel all the way through the bridge bend. Stream
        -- each wake with its boulder rather than with a distant waterfall.
        local function channel(u,across)
            local j=math.floor(u)
            local a=points[j]:Lerp(points[j+1],u-j)
            local x=a.X+stream(u)
            return x+widthAt(x,a.Z,u)*across,a.Z
        end
        for j=1,32 do
            local u=.47+j*.91+rand(-.24,.24)
            local side=j%2==0 and 1 or -1
            local x,z=channel(u,side*rand(.82,1.03))
            local ground,_,level=surface(x,z)
            local y=level or ground
            if math.abs(z-fallZ)>21 and math.abs(y-waterline(u))<7 then
                local scale=rand(.57,1.42)
                for k=0,2 do
                    local q=V(x+side*k*1.8,y-.7,z+(k-1)*4.3)
                    local shade=rand(80,115)
                    rock("Rounded schist",q,V(rand(3,8),rand(3,6),rand(5,10))*scale,
                        rgb(shade-4,shade+3,shade),M.Rock)
                end
            end
            if j%3~=0 then
                local lane=rand(-.54,.54)
                x,z=channel(u,lane)
                local _,_,w=surface(x,z)
                if w and math.abs(w-waterline(u))<1 then
                    local q=V(x,w,z)
                    local r=rand(1.5,3.64)
                    local anchor=part("River boulder",V(2*r,1.52*r,2.46*r),C(q-V(0,.48,0)),rgb(76,89,89),M.Slate,false)
                    anchor.Shape=Enum.PartType.Ball
                    for _,bank in ipairs({-1,1}) do
                        local tx,tz=channel(u-rand(.23,.39),lane+bank*.18)
                        local start=q+V(bank*r*.75,.55,0)
                        local finish=V(tx,waterline(-tz/36)+.42,tz)
                        ribbon(anchor,start,finish,r*1.48,.6,.08,rgb(205,235,230),0,rand(.78,1.28))
                    end
                end
            end
        end
        -- Rapids below the bends. Group the stones by gravel bar and put
        -- a downstream wake only where both endpoints land in open water.
        local bars=Random.new(837)
        for _,u in ipairs({-5,-2,35,41,52,59,62,70,78,81,92,103,114,123,131,137}) do
            local side=math.sin(u*.56)>0 and 1 or -1
            for j=-2,2 do
                local t=u+j*.19
                local x,level,w=ctx.river(t)
                local lane=side*(.47+.16*math.abs(j)+bars:NextNumber(-.12,.12))
                x=x+w*lane
                local _,_,wet=surface(x,-36*t)
                if wet and math.abs(wet-level)<1 then
                    local r=bars:NextNumber(2,4.2)*(1.15-.18*math.abs(j))
                    local q=V(x,level,-36*t)
                    local stone=part("Glacial erratic",V(2.4*r,1.56*r,2.91*r),
                        C(q-V(0,.45*r,0)),rgb(87,99,102),M.Rock,false)
                    -- The upstream face catches spray, the downstream edge lies low.
                    local tilt=rot(.18+j*.062,t*.93,.21*side)
                    stone.CFrame=stone.CFrame*tilt
                    if j%2==0 then
                        stone.Shape=Enum.PartType.Ball
                        part("Schist seam",V(1.83*r,.73*r,2.01*r),
                            stone.CFrame*C(.15*r,.48*r,0)*rot(.09,.17,0),
                            rgb(96,107,106),M.Slate,false)
                    end
                    if j==0 and u>30 then
                        -- Localized rapids recede as the trail leaves the river.
                        soundAt(stone,9116496231,.105,186)
                    end
                    if j==0 or j==2 then
                        local tx,ty,tw=ctx.river(t-.39)
                        tx=tx+tw*lane*.84
                        local _,_,outlet=surface(tx,-36*(t-.39))
                        if outlet and math.abs(outlet-ty)<1 then
                            ribbon(stone,q+V(0,.52,0),V(tx,ty+.34,-36*(t-.39)),
                                2.1*r,.74,.18,rgb(188,224,222),0,1.3)
                        end
                    end
                end
            end
        end
        -- Local low cloud, above the channel and below the crest line.
        for i=4,20,4 do
            local pos=points[i]+V(71,-14,0)
            local veil=part("Valley fog",V(44,3,75),C(pos),rgb(255,255,255),M.SmoothPlastic,false)
            veil.Transparency=1
            local cloud=Instance.new("ParticleEmitter",veil)
            cloud.Texture="rbxasset://textures/particles/smoke_main.dds"
            cloud.Color=ColorSequence.new(rgb(195,215,221))
            cloud.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.45,.87),NumberSequenceKeypoint.new(1,1)})
            cloud.Size=NumberSequence.new(45,64)
            cloud.Lifetime=NumberRange.new(6,9)
            cloud.Rate=1.4
            cloud.Speed=NumberRange.new(.5,1.5)
            cloud.Acceleration=V(.16,0,-.25)
        end
        local flagColors={rgb(185,74,49),rgb(228,190,77),rgb(67,114,153),rgb(235,232,208),rgb(67,131,106)}
        for j=1,10 do
            local x=-6+j*1.2
            local y=6.5-.6*math.sin(j/11*math.pi)
            part("Prayer flag",V(1.05,.8,.06),f*C(x,y,-5.45),flagColors[(j-1)%5+1],M.Fabric,false)
        end
        sign(f*C(0,5.5,5.7)*rot(0,math.pi,0),"REST SHELTER  •  JUNGLE CHATTI",11,1.2)
        print("[Yatra A1.2] Scenery ready: stone trail, pines, Mandakini, waterfall, stalls")
    end
    local rest=points[12]
    part("Tea terrace",V(46,4,20),C(rest+V(0,-2,0)),rgb(109,117,113),M.Cobblestone,true)
    -- Keep the river edge fenced around the turnout, with a clear path in front.
    for _,side in ipairs({-1,1}) do
        local a=points[12+side]
        local edge=rest+V(22,0,side>0 and -9 or 9)
        local anchor=a+V(8,0,0)
        local neck=rest+V(8,0,side>0 and -10 or 10)
        for _,p in ipairs({edge,neck}) do
            part("Turnout post",V(.38,3.6,.38),C(p+V(0,1.7,0)),rgb(91,65,46),M.Wood,true)
        end
        for _,height in ipairs({1.5,3.3}) do
            local up=V(0,height,0)
            bar("Turnout rail",anchor+up,neck+up,.26,.26,rgb(61,70,74),M.Metal,true)
            bar("Turnout rail",neck+up,edge+up,.26,.26,rgb(61,70,74),M.Metal,true)
        end
    end
    for _,height in ipairs({1.5,3.3}) do
        bar("River rail",rest+V(22,height,-9),rest+V(22,height,9),.26,.26,rgb(61,70,74),M.Metal,true)
    end
    first.teaCounter=first.stall(rest+V(15,0,0),"Chai")
    first.teaPrompt=Instance.new("ProximityPrompt",first.teaCounter)
    first.teaPrompt.ActionText="Free chai"
    first.teaPrompt.ObjectText="Waterfall tea stop"
    first.teaPrompt.MaxActivationDistance=6
    first.teaPrompt.RequiresLineOfSight=false
    return first
end

return A1

