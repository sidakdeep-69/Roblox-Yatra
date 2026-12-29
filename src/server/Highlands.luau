-- Permanent scenery and prompt anchors. All claims go through Trail.act.

local V,C,R,rgb=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
local M=Enum.Material
local tags=game:GetService("CollectionService")
local slate,snow,oak,iron=rgb(101,109,117),rgb(227,236,244),rgb(96,58,38),rgb(49,65,69)
local amber,teal,rust=rgb(255,181,65),rgb(24,84,88),rgb(175,67,39)
return function(map,points,station)
    local folder=Instance.new("Folder",map)
    folder.Name="High trails"
    local function part(name,pos,size,tint,mat,solid,rotation)
        local p=Instance.new("Part")
        p.Name=name
        p.Anchored=true
        p.Size=size
        p.CFrame=C(pos)*(rotation or C())
        p.Material=mat or M.Slate
        p.Color=tint
        p.CanCollide=solid==true
        p.CanTouch=false
        p.CanQuery=solid==true
        p.Parent=folder
        return p
    end
    local function sign(pos,words,side)
        part("Cedar post",pos+V(0,2,0),V(.37,6,.37),oak,M.Wood)
        local board=part("Trail sign",pos+V(0,5,0),V(11,2,.3),teal,M.Wood,false,R(0,side or 0,0))
        for _,face in ipairs({Enum.NormalId.Front,Enum.NormalId.Back}) do
            local gui=Instance.new("SurfaceGui",board)
            gui.Face=face
            gui.CanvasSize=Vector2.new(550,100)
            local title=Instance.new("TextLabel",gui)
            title.Size=UDim2.fromScale(1,1)
            title.BackgroundTransparency=1
            title.TextColor3=rgb(255,232,175)
            title.Font=Enum.Font.GothamBold
            title.TextScaled=true
            title.Text=words
        end
    end
    local function lamp(p)
        part("Lamp base",p+V(0,.97,0),V(.37,2.3,.37),iron,M.Metal)
        local light=part("Amber glass",p+V(0,2.5,0),V(.7,1,.7),amber,M.Neon)
        part("Lamp cap",p+V(0,3.1,0),V(.98,.2,.98),iron,M.Metal)
        local pt=Instance.new("PointLight",light)
        pt.Range=15
        pt.Brightness=1.2
        pt.Color=rgb(255,190,103)
    end
    local function brazier(pos,key)
        part("Stone hearth",pos+V(0,.43,0),V(3.1,1,3.1),slate,M.Cobblestone)
        for j=-1,1 do
            part("Logs",pos+V(0,1,j*.5),V(2.8,.43,.45),oak,M.Wood,false,R(.1,j*.7,j*.29))
        end
        local coal=part("Embers",pos+V(0,1,0),V(1.7,.3,1.7),rust,M.Neon)
        local fire=Instance.new("Fire",coal)
        fire.Heat=3
        fire.Size=3.7
        local glow=Instance.new("PointLight",coal)
        glow.Color=amber
        glow.Range=14
        glow.Brightness=2
        station(pos+V(0,2,0),key,"Campfire • Free","Warm up + recharge",7)
    end
    local function camera(pos,key,title)
        for j=-1,1 do
            part("Tripod",pos+V(j*.46,1.6,0),V(.13,3.4,.13),iron,M.Metal,false,R(j==0 and .38 or 0,0,j*.29))
        end
        part("Camera",pos+V(0,3.45,0),V(1.8,1,.8),teal,M.Metal)
        part("Lens",pos+V(0,3.45,.55),V(.68,.68,.8),iron,M.Metal).Shape=Enum.PartType.Ball
        part("Shutter",pos+V(.53,4,0),V(.37,.19,.32),amber,M.Metal)
        station(pos+V(0,3.5,0),key,title,"Frame a postcard",7)
    end
    -- Every stop has a suspended brass bell. Audio follows its world position.
    for _,k in ipairs({0,24,48,72,96,120,144}) do
        local q=points[k]+(k==144 and V(-12,0,-62) or V(-7,0,k==0 and 49 or 0))
        for _,s in ipairs({-1,1}) do
            part("Bell post",q+V(s*1.55,3.4,0),V(.31,7,.31),oak,M.Wood)
        end
        part("Bell lintel",q+V(0,7,0),V(4.4,.38,.44),rust,M.Wood)
        part("Chain",q+V(0,6.38,0),V(.12,1.1,.12),iron,M.Metal)
        for i=1,5 do
            local w=(.51+i*i*.048)*(k==144 and 1.4 or 1)
            local ring=part("Ghanta",q+V(0,6-i*.23,0),V(.25,w,w),amber,M.Metal,false,R(0,0,math.pi/2))
            ring.Shape=Enum.PartType.Cylinder
            if i==5 then
                ring:SetAttribute("Stop",k)
                tags:AddTag(ring,"YatraBell")
            end
        end
        part("Clapper",q+V(0,4.64,0),V(.37,.48,.37),oak,M.Metal).Shape=Enum.PartType.Ball
    end
    local bell=part("Ridge bell",points[144]+V(349,78,-116),V(.8,1,1),amber,M.Metal)
    bell:SetAttribute("Stop",144)
    tags:AddTag(bell,"YatraBell")
    local home=points[0]
    sign(home+V(-8,0,109),"TREK MODE  •  यात्रा",.27)
    station(home+V(-8,2,109),"Mode","Before registration","Change trek mode",6)
    -- Quiet wayside shrine and spring behind the market entrance.
    local spring=home+V(31,0,67)
    part("Spring coping",spring,V(11,1.1,6),slate,M.Cobblestone,true)
    part("Spring water",spring+V(-1.8,.61,0),V(6,.15,4.8),rgb(70,167,166),M.Glass)
    local plinth=spring+V(3.2,1,0)
    part("Wayside shrine",plinth+V(0,1.7,0),V(3.7,4.3,4.4),snow,M.Sandstone)
    part("Timber arch",plinth+V(0,1.26,-2.22),V(2.2,3.2,.16),oak,M.Wood)
    for i=1,6 do
        local w=5.7-i*.68
        part("Tiered cornice",plinth+V(0,3.65+i*.55,0),V(w,.65,w),i==1 and rust or slate)
    end
    part("Spire",plinth+V(0,7.82,0),V(.34,1.65,.34),amber,M.Metal)
    sign(spring+V(-6,0,0),"गौरी कुंड  •  SPRING")
    station(spring+V(-2,2,-2),"Spring","Gaurikund • Shrine","Rest by the spring",7)
    camera(points[12]+V(6.2,0,6),"PhotoFalls","Mandakini falls")
    camera(points[120]+V(5,0,6),"PhotoPeak","Base Camp vista")
    for i,k in ipairs({48,72,96}) do
        local pos=points[k]+V(5,.2,6)
        for j=-1,1 do
            local wrap=part("Trail litter",pos+V(j*.65,0,j*.18),V(.78,.23,1.2),j==0 and amber or rust,M.Fabric,false,R(.21,.6*j,.1))
            wrap:SetAttribute("Bit",2^(i-1))
            tags:AddTag(wrap,"YatraLitter")
        end
        station(pos+V(0,1,0),"Clean"..i,"Clean trail • "..i.."/3","Pick up litter",5)
    end
    for _,k in ipairs({72,96,120}) do
        brazier(points[k]+V(-12,0,-6),"Charge")
    end
    for i=95,118,2 do lamp(points[i]+V(5.7,0,0)) end
    for _,i in ipairs({84,108}) do
        local base=points[i]
        part("Rest landing",base+V(-8,-3.21,0),V(15,6,13),slate,M.Cobblestone,true)
        brazier(base+V(-11,0,3),"Charge")
        if i==84 then
            local bell=base+V(-7,0,-3)
            sign(bell,"RESCUE  •  घंटी")
            part("Rescue bell",bell+V(0,3.1,.7),V(1.35,1.5,1.35),amber,M.Metal).Shape=Enum.PartType.Ball
            station(bell+V(0,3,0),"Signal","Asha • Orange beacon","Ring the bell",7)
        end
    end
    -- Broad paved approach. Preserve the old road and the shops beyond the gate.
    part("Arrival court",home+V(0,-4,74),V(93,7.86,118),slate,M.Cobblestone,true)
    for side=-1,1,2 do
        for j=0,5 do
            local q=home+V(side*43,0,27+j*19)
            part("Stone parapet",q,V(2,4,19),slate,M.Rock,true)
            lamp(q+V(-side*2,0,0))
        end
        for j=1,6 do
            part("Hewn curb",home+V(side*10,.02,22+j*16),V(1,.15,15.85),iron,M.Slate)
        end
    end
    for i,z in ipairs({45,76,100,108}) do
        local q=home+V(i==4 and 26 or -26,0,z)
        local tint=i%2==0 and teal or rust
        part("Timber frontage",q+V(0,4,0),V(21,8,10),oak,M.WoodPlanks,true)
        part("Shaded interior",q+V(0,4,5),V(18,6,.25),iron,M.Wood)
        part("Tin roof",q+V(0,8,2),V(23,.45,16),tint,M.Metal,true,R(.1,0,0))
        part("Counter",q+V(0,1.6,7),V(17,3.2,1.6),oak,M.Wood,true)
        -- Dry stone footings, fluted roof seams and stacked fuel at the high bazaar.
        for side=-1,1,2 do
            part("Corner quoin",q+V(side*10,.86,5),V(1.4,2.8,1),slate,M.Cobblestone)
            for tier=1,3 do
                part("Split cedar",q+V(side*9,.38+tier*.61,6.3),V(2.55,.59,.68),oak,M.Wood,false,R(0,.1*tier,0)).Shape=Enum.PartType.Cylinder
            end
        end
        for seam=-3,3 do
            part("Standing seam",q+V(seam*3,8.25,2),V(.1,.17,16.1),iron,M.Metal,false,R(.1,0,0))
        end
        for j=-5,5 do
            part("Scalloped valance",q+V(2*j,6.85,10),V(2,1.2,.28),j%2==0 and tint or snow,M.Fabric)
            if math.abs(j)>1 then
                local color=({rust,teal,amber,snow})[(j%4)+1]
                part("Stock",q+V(j*1.3,3.7,7),V(1,1,1),color,M.Fabric)
            end
        end
        for side=-1,1,2 do
            part("Awning support",q+V(side*9,3.5,9),V(.44,7,.44),oak,M.Wood,true)
        end
        part("Vendor",q+V(0,3.1,5.9),V(2.2,2.7,1),tint,M.Fabric)
        part("Face",q+V(0,4.95,5.9),V(1.52,1.5,1.38),rgb(173,113,75),M.SmoothPlastic)
        part("Knit cap",q+V(0,5.65,5.9),V(1.65,.45,1.52),amber,M.Fabric)
        for side=-1,1,2 do
            part("Eye",q+V(side*.3,5,6.61),V(.12,.14,.07),iron,M.SmoothPlastic)
        end
        local title=({"ढाबा  •  FOOD","PACKS  •  KIT","पंजीकरण  •  REGISTER","SUPPLIES"})[i]
        sign(q+V(0,3.4,10.55),title)
        station(q+V(0,3,8),({"Dhaba","Gear","Register","Shop"})[i],title,
            ({"Eat free","Collect kit","Register","Shop with coins"})[i],9)
    end
    for j=0,2 do
        local q=home+V(25+j*5,0,37)
        local bench=Instance.new("Seat")
        bench.Size=V(4,.6,2.6)
        bench.Material=M.Wood
        bench.Color=oak
        bench.Anchored=true
        bench.CFrame=C(q+V(0,1.4,0))*R(0,math.pi,0)
        bench.Parent=folder
        part("Bench",q+V(0,.62,0),V(3.6,1.35,2),oak,M.Wood,true)
    end
end
