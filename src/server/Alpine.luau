-- Terrain carries the route. Only the ladder, anchors and tent decks use parts.
local D=require(script.Parent:WaitForChild("Dome"))
local V,C,R,rgb=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
local M=Enum.Material
return function(map,base,register)
    local frame=C(base+V(-115,0,41))*R(0,-math.pi/2,0)*C(V(0,0,0)-base)
    local function station(pos,...) return register(frame*pos,...) end
    local f=Instance.new("Folder",map)
    f.Name="Kedar Dome"
    local gold,red,coal,steel=rgb(248,174,28),rgb(185,48,32),rgb(44,53,62),rgb(156,171,175)
    local function p(name,pos,size,mat,col,solid,rot)
        local b=Instance.new("Part")
        b.Name=name
        b.Size=size
        b.Anchored=true
        b.CFrame=frame*C(pos)*(rot or C())
        b.Material=mat
        b.Color=col
        b.CanCollide=solid==true
        b.CanTouch=false
        b.CanQuery=solid==true
        b.Parent=f
        return b
    end
    local function line(a,b,w,tint,mat,solid)
        return p("Fixed line",(a+b)/2,V(w,w,(b-a).Magnitude+.12),mat or M.Fabric,tint,solid,CFrame.lookAt(Vector3.zero,b-a))
    end
    local function at(d)
        local y,n=D.sample(d)
        return base+V(-d,y,-n)
    end
    local function flag(a,tint)
        p("Bamboo wand",a+V(0,1,0),V(.19,8,.19),M.Wood,coal)
        local flagPart=p("Wind marker",a+V(1.31,4.3,0),V(2.62,1.17,.09),M.Fabric,tint,false,R(0,.18,-.16))
        flagPart:SetAttribute("Pole",frame*(a+V(0,4.3,0)))
        game:GetService("CollectionService"):AddTag(flagPart,"YatraPennant")
    end
    local function tent(a,tint)
        local rise,run=5.5,4.75
        for _,side in ipairs({-1,1}) do
            -- Each panel spans from the ridge to its corresponding ground rail.
            local cloth=p("Flysheet",a+V(0,rise/2,side*run/2),V(12,math.sqrt(rise^2+run^2),.18),
                M.Fabric,tint,false,R(-side*math.atan(run/rise),0,0))
            game:GetService("CollectionService"):AddTag(cloth,"YatraTent")
            line(a+V(0,5.5,0),a+V(0,0,side*5.75),.11,red)
            for _,x in ipairs({-6,6}) do
                line(a+V(x,5.5,0),a+V(x,0,side*4.75),.21,coal)
            end
        end
        for side=-1,1,2 do
            local foot=a+V(0,.14,side*4.75)
            line(foot-V(6,0,0),foot+V(6,0,0),.25,coal)
            for _,x in ipairs({-3.6,3.6}) do
                line(a+V(x,5.55,0),foot+V(x,0,0),.105,steel)
            end
            line(a+V(6,3.15,0),a+V(6,.12,side*1.48),.14,coal)
        end
        p("Inner tent",a+V(0,1.6,0),V(11.8,3.2,3.7),M.Fabric,coal)
        p("Vent",a+V(5.94,1.46,0),V(.12,2.88,2.45),M.Fabric,rgb(255,201,103))
        line(a+V(-6,5.46,0),a+V(6,5.46,0),.21,coal)
    end
    -- Small huts on the solid wind shelves opposite the expedition tents.
    -- The whole hut sits within x -4..12, z -15..-5 in shelf coordinates.
    local function refuge(q,i)
        local tags=game:GetService("CollectionService")
        local paint=({[5]=red,[6]=rgb(44,98,126),[7]=gold})[i]
        local snow=rgb(219,229,235)
        local width=i==5 and 14 or (i==6 and 12 or 10)
        local function panel(name,x,y,z,w,h,d,mat,color,angle)
            return p(name,q+V(x,y,z),V(w,h,d),mat,color,false,angle)
        end
        p("Storm hut",q+V(0,3.34,0),V(width,6.72,7.7),M.Metal,paint,true)
        panel("Sled base",0,.38,0,width+.3,.76,7.93,M.DiamondPlate,coal)
        require(script.Parent:WaitForChild("TrailVillages")).gable(f,frame*C(q+V(0,6.7,0)),width,7.7,1.26,paint)
        panel("Hatch seal",-2,3.01,3.96,3.5,6.02,.27,M.Metal,coal)
        panel("Storm hatch",-2,2.84,4.12,2.91,5.63,.13,M.DiamondPlate,steel)
        panel("Lever",-.94,2.95,4.24,.18,1.11,.24,M.Metal,coal)
        panel("Hatch step",-2,.14,4.39,3.84,.28,1.16,M.Metal,coal)
        panel("Window frame",2.27,3.88,3.99,3.63,2.72,.32,M.Metal,coal)
        tags:AddTag(panel("Bunk window",2.27,3.88,4.19,3.15,2.21,.17,M.Glass,steel),"YatraWindow")
        panel("Glazing bar",2.27,3.88,4.29,.16,2.26,.17,M.Metal,coal)
        for _,s in ipairs({-1,1}) do
            local pitch=R(s*math.atan(1.8/4.66),0,0)
            panel("Weatherproof roof",0,7.17,s*2.33,width+1.19,.4,5.08,M.Metal,coal,pitch)
            panel("Cornice",0,7.51,s*2.24,width+.73,.38,4.84,M.Snow,snow,pitch)
            panel("Reflector",s*(width/2-.44),3.46,3.93,.35,5.71,.12,M.SmoothPlastic,snow)
        end
        if i==5 then
            panel("Solar rack",2.63,7.9,2.54,5.44,.21,3.59,M.Metal,steel,R(.37,0,0))
            panel("Solar cells",2.63,8.03,2.59,5.11,.12,3.28,M.Glass,rgb(42,64,92),R(.37,0,0))
        elseif i==6 then
            panel("Relay mast",3.68,9,-2,.22,6.2,.22,M.Metal,steel)
            for j=1,3 do panel("Aerial",3.68,10+j*.61,-2,3-j*.42,.12,.12,M.Metal,coal) end
        else
            panel("Heater flue",-3.23,8.17,-2,.56,3.7,.56,M.Metal,coal)
            tags:AddTag(panel("Flue cap",-3.23,10.15,-2,.89,.27,.89,M.Metal,steel),"YatraFlue")
        end
    end
    p("West gate link",base+V(-78,-2,-56),V(12,4,16),M.Cobblestone,steel,true)
    for i,d in ipairs(D.camps) do
        local q=at(d)
        if i<8 then
            p("Wind shelf",q-V(0,4,0),V(31,8,32),M.Snow,rgb(222,234,238),true)
        end
        flag(q+V(0,0,6),gold)
        if i<8 then
            tent(q+V(-5,0,10),gold)
            if i>=5 then
                refuge(q+V(4,0,-10),i)
            elseif i~=1 then
                tent(q+V(4,0,-10),red)
            end
            for j=1,3 do
                p("Oxygen",q+V(4,1.58,5+j),V(3.25,.95,.95),M.Metal,j==1 and red or steel,false,R(0,0,1.57)).Shape=Enum.PartType.Cylinder
            end
            if i>=3 then
                local cache=q+V(-10,1.03,-3)
                p("Supply trunk",cache,V(4,2.1,2.5),M.Metal,coal)
                for _,side in ipairs({-1,1}) do
                    p("Webbing",cache+V(side*1.22,0,0),V(.22,2.2,2.62),M.Fabric,gold)
                end
                p("Folded bivvy",cache+V(0,1.65,0),V(3.72,1.14,1.14),M.Fabric,red).Shape=Enum.PartType.Cylinder
            end
            station(q+V(2,3,5),"DomeRest",D.names[i],"Refill • Free",8)
            station(q+V(-6,3,-5),"Outfitters","Expedition supplies","Choose kit",7)
            if i==4 then
                station(q+V(11,3,-12),"Mirror","Mirror Lake • 5,000 m","Frame postcard",7)
                p("Camera",q+V(11,2.9,-12),V(1.6,.92,1),M.Metal,coal)
                for j=-1,1 do line(q+V(11,2.9,-12),q+V(11+j,0,-12+j*j),.13,coal) end
            end
        else
            -- Low survey cairn with a pennant pointing down the return route.
            local top=q+V(2,0,-3)
            for j=0,3 do
                local width=3.4-j*.58
                p("Survey cairn",top+V(0,.27+j*.48,0),V(width,.63,width*.74),
                    M.Slate,rgb(92+j*9,98+j*8,109+j*8),true,R(.06,j*.79,.04))
            end
            local pole=top+V(0,7.3,0)
            line(top,pole,.16,steel,M.Metal)
            for j=1,8 do
                local a=pole+V((j-1)*.51,-.91-.06*(j-1),.24*math.sin(j*.95))
                local b=pole+V(j*.51,-.91-.06*j,.24*math.sin((j+1)*.95))
                p("Summit pennant",(a+b)/2,V(.075,1.9-.14*j,(a-b).Magnitude+.035),M.Fabric,
                    j==2 and gold or red,false,CFrame.lookAt(Vector3.zero,b-a))
            end
            for _,side in ipairs({-1,1}) do
                line(pole-V(0,2,0),top+V(3.5,.12,side*4),.06,steel)
            end
            -- Snow streams off the leeward lip, below group photo height.
            local lip=p("Spindrift",q+V(-4,.5,9),V(15,.3,2),M.Snow,steel)
            lip.Transparency=1
            local spray=Instance.new("ParticleEmitter")
            spray.Texture="rbxasset://textures/particles/smoke_main.dds"
            spray.Rate=7
            spray.Lifetime=NumberRange.new(.9,1.6)
            spray.Speed=NumberRange.new(9,15)
            spray.EmissionDirection=Enum.NormalId.Back
            spray.Acceleration=V(-4,1,10)
            spray.Size=NumberSequence.new(1.6,5)
            spray.Transparency=NumberSequence.new(.74,1)
            spray.Parent=lip
            flag(q+V(-6,0,3),steel)
            station(q+V(-6,3,3),"DomeLeave","Kedarnath courtyard","Teleport",5)
            station(q+V(1,3,-3),"DomeTop","Kedar Dome • 6,831 m","Stamp & descend",10)
        end
    end
    for _,fault in ipairs(D.faults) do
        for _,dir in ipairs({-1,1}) do
            local pos=at(fault[1]+dir*(fault[2]+6))
            for _,side in ipairs({-1,1}) do
                local q=pos+V(0,0,side*4)
                line(q-V(0,2,0),q+V(0,3,0),.21,red)
                line(q+V(0,3,0),q+V(0,3.7,0),.24,gold)
            end
        end
    end
    -- Welded ladder
    local a,b=at(1510),at(1562)
    local axis=b-a
    local edge=V(axis.Z,0,-axis.X).Unit
    p("Ladder footing",(a+b)/2-V(0,.35,0),V(4.3,.5,axis.Magnitude+.6),M.Metal,steel,true,CFrame.lookAt(Vector3.zero,axis)).Transparency=1
    for j=0,28 do
        local q=a:Lerp(b,j/28)
        line(q-edge*2.15,q+edge*2.15,.28,steel,M.Metal)
    end
    for _,side in ipairs({-1,1}) do
        local off=edge*side*2.1
        line(a+off,b+off,.32,coal,M.Metal)
        line(a+off+V(0,2.8,0),b+off+V(0,2.8,0),.13,red)
    end
    -- Raked entrance stakes and double guys mark the two abutments.
    for _,endPoint in ipairs({a,b}) do
        for _,side in ipairs({-1,1}) do
            local foot=endPoint+edge*2.1*side
            line(foot-V(0,1.5,0),foot+V(0,3.6,0),.29,coal,M.Metal)
            line(foot+V(0,2.9,0),foot+V(0,3.6,0),.35,gold,M.Metal)
        end
    end
    for i,row in ipairs(D.walls) do
        local bottom,top=at(row[1]),at(row[2])
        flag(bottom+V(3,0,5),red)
        flag(top+V(-4,0,5),red)
        local start=bottom+V(5,0,0)
        local stop=top+V(-5,0,0)
        line(start,top+V(6,3,0),.24,red)
        line(top+V(6,3,0),stop,.24,red)
        for j=0,8 do
            local q=bottom:Lerp(top,j/8)
            line(q+V(5,1,0),q-V(3,0,0),.24,steel,M.Metal)
            local eye=q+V(5,1,0)
            line(eye-V(0,0,.45),eye+V(0,0,.45),.16,gold,M.Metal)
            line(eye,eye+V(0,.5,-.45),.13,red)
        end
        station(start+V(0,3,0),"Up"..i,"Fixed rope • "..i,"Clip in to ascend",8)
        station(start+V(0,3,-4),"Axe"..i,"Ice axe + crampons","Climb without rope",8)
        station(stop+V(0,3,0),"Down"..i,"Fixed rope • "..i,"Clip in to rappel",8)
    end
    local rng=Random.new(8817)
    local last
    for d=112,4950,19 do
        local h,n=D.sample(d)
        local q=at(d)
        local gap=(d>=1495 and d<=1570) or (d>3452 and d<3550) or (d>4054 and d<4160)
        if gap then last=nil else
            local stake=q+V(0,.45,3.6*math.sin(d/83))
            if d%2==1 or d>=4470 then
                local eye=stake+V(0,2,0)
                line(stake-V(0,1,0),eye,.3,steel,M.Metal)
                local pin=p("Safety clip",eye,V(.75,.75,.75),M.Metal,gold)
                pin.Shape=Enum.PartType.Ball
                game:GetService("CollectionService"):AddTag(pin,"DomePost")
                station(eye,"Tether","Safety line","Clip / release",9)
            end
            if last then line(last,stake,.17,red) end
            last=stake
            if d%5==0 then flag(q+V(0,0,5),d>4160 and red or gold) end
        end
        if d%3==0 and ((d>430 and d<1410) or (d>2720 and d<3360) or (d>3570 and d<4050)) then
            local side=rng:NextInteger(0,1)==0 and 1 or -1
            for j=1,5 do
                local x=d+rng:NextNumber(-8,8)
                local z=n+side*rng:NextNumber(13,64)
                local y,water=D.surface(x,z,h)
                if not water and math.abs(z-select(2,D.sample(x)))>27 and math.abs(D.surface(x,z+6,h)-y)>2 then
                    local size=rng:NextNumber(2.1,8)
                    local pos=base+V(-x,y-size*.15,-z)
                    local turn=R(.3,x,.31)
                    p("Gneiss",pos,V(size*1.6,size*.67,size*1.35),M.Slate,coal,false,turn)
                    if size>6 then
                        p("Snow lip",pos+turn.UpVector*(size*.32),V(size*1.54,size*.15,size*1.29),M.Snow,rgb(232,238,240),false,turn)
                    end
                end
            end
        end
    end
    -- The far lip of the cirque carries a broken icefall. Every rib follows
    -- the sampled slope down to the water instead of a free-standing sheet.
    for j=-5,5 do
        local lastIce
        for n=-694-math.abs(j)*9,-888,-8 do
            local d=2244+j*3.8+9*math.sin(n/49)+rng:NextNumber(-1,1)
            local height,level=D.surface(d,n,0)
            local pos=base+V(-d,(level or height)+1.5,-n)
            if lastIce then
                local span=pos-lastIce
                local tint=j%3==0 and rgb(137,181,204) or rgb(202,224,235)
                p("Icefall rib",(lastIce+pos)/2,V(4.4+rng:NextNumber(0,2),5,span.Magnitude+3),
                    M.Ice,tint,false,CFrame.lookAt(Vector3.zero,span))
                if span.Magnitude>18 then
                    p("Fracture",pos,V(6,9,7),M.Snow,rgb(229,238,245),false,R(.42,j,.31))
                end
            end
            lastIce=pos
            if level then break end
        end
    end
    -- A last windbreak offers a refill on the hardest part of the descent.
    local bivvy=at(4400)
    p("Bivouac",bivvy-V(0,3,0),V(12,6,15),M.Snow,rgb(227,235,243),true)
    flag(bivvy+V(0,0,6),gold)
    for j=1,3 do
        p("Spare cylinder",bivvy+V(j,1.53,4),V(3,.93,.93),M.Metal,steel,false,R(0,0,1.57)).Shape=Enum.PartType.Cylinder
    end
    station(bivvy+V(2,2,4),"DomeRest","Windbreak • Free","Rest and refill",8)
    -- Broken bands of moraine mark the shallow side of the lake.
    for i=1,64 do
        local theta=i*2.4
        local d,n=2270+240*math.cos(theta),-995+158*math.sin(theta)
        local y,water=D.surface(d,n,0)
        if not water and y>818 and y<832 and n> -1138 and math.abs(n-select(2,D.sample(d)))>32 then
            p("Lakeshore shale",base+V(-d,y-.8,-n),V(6+i%9,3+i%4,4+i%7),
                M.Slate,rgb(85,102,118),false,R(.13,theta,.16)).Shape=Enum.PartType.Ball
        end
    end
    for i=1,36 do
        local theta=i*2.4
        local d,n=2270+202*math.cos(theta),-995+126*math.sin(theta)
        local _,w=D.surface(d,n,0)
        if w and n> -940 then
            local loc=base+V(-d,w,-n)
            for j=0,2 do
                local yaw=theta+j*.32
                p("Calved slab",loc+V(j*5,.42*j,j*3),V(9+i%15,1.8+j*.3,6+i%6),M.Glacier,
                    rgb(148+j*22,193+j*16,217+j*11),false,R(.035,yaw,.12-j*.05))
            end
        elseif w and i%3==1 then
            p("Drift ice",base+V(-d,w,-n),V(5+i%13,1+i%2,3+i%9),M.Ice,rgb(174,214,231),false,R(.15,theta,.08)).Shape=Enum.PartType.Ball
        end
    end
    -- Breakable snow shelves span the outside of two crossings. The
    -- central terrain is independent of the shelf and always passable.
    local shelves={}
    for _,d in ipairs({1370,4660}) do
        local a,b=at(d-21)-V(0,0,20),at(d+21)-V(0,0,20)
        local pos=(a+b)/2-V(0,1,0)
        local slab=p("Hollow snow",pos,V(7,2,(b-a).Magnitude),M.Snow,
            rgb(192,222,234),true,CFrame.lookAt(Vector3.zero,b-a))
        shelves[d]={part=slab,home=slab.CFrame}
    end
    return function(d,side)
        for mark,item in pairs(shelves) do
            if math.abs(d-mark)<20 and math.abs(side+20)<5 then
                if not item.breaking then
                    item.breaking=true
                    local slab=item.part
                    slab.Color=rgb(109,157,185)
                    task.spawn(function()
                        for i=1,8 do
                            task.wait(.375)
                            slab.CFrame=item.home*C(0,-.06*i,0)
                        end
                        slab.CanCollide=false
                        for i=1,10 do
                            slab.CFrame=item.home-V(0,i*i*.39,0)
                            slab.Transparency=i/10
                            task.wait(.05)
                        end
                        task.wait(8)
                        slab.CFrame=item.home
                        slab.Color=rgb(192,222,234)
                        slab.Transparency=0
                        slab.CanCollide=true
                        item.breaking=false
                    end)
                end
                return "Cracking snow • Move to the red poles now"
            end
        end
    end
end
