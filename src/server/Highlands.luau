-- Permanent scenery and prompt anchors. All claims go through Trail.act.
local Lakes=require(script.Parent:WaitForChild("Lakes"))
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
    local home=points[0]
    sign(home+V(-7,0,-8),"TREK MODE  •  यात्रा",.27)
    station(home+V(-7,2,-8),"Mode","Before registration","Change trek mode",6)
    -- Quiet wayside shrine and spring behind the market entrance.
    local spring=home+V(6,0,15)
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
        part("Rest landing",base+V(-8,-3,0),V(15,6,13),slate,M.Cobblestone,true)
        brazier(base+V(-11,0,3),"Charge")
        if i==84 then
            local bell=base+V(-7,0,-3)
            sign(bell,"RESCUE  •  घंटी")
            part("Rescue bell",bell+V(0,3.1,.7),V(1.35,1.5,1.35),amber,M.Metal).Shape=Enum.PartType.Ball
            station(bell+V(0,3,0),"Signal","Asha • Orange beacon","Ring the bell",7)
        end
    end
    local base=points[144]
    for id,r in ipairs(Lakes.trails) do
        local nodes=r.nodes
        local function at(d)
            local h,z=Lakes.sample(id,d)
            return base+V(-d,h,-z)
        end
        sign(at(43)+V(0,0,7),"←  "..string.upper(r.name),-.94)
        for i=2,#nodes do
            local a,b=at(nodes[i-1][1]),at(nodes[i][1])
            local axis=V(b.X-a.X,0,b.Z-a.Z)
            local turn=CFrame.lookAt(Vector3.zero,axis)
            local count=math.max(math.ceil(axis.Magnitude/4.6),math.ceil(math.abs(b.Y-a.Y)/.5))
            local edge=V(axis.Z,0,-axis.X).Unit
            for j=1,count do
                local q=a:Lerp(b,(j-.5)/count)
                local d=base.X-q.X
                local bridge=id==2 and d>228 and d<257
                local depth=bridge and .85 or 8
                local w=bridge and 8.3 or 11.8
                local len=axis.Magnitude/count+((j==1 or j==count) and 5.9 or .32)
                part(bridge and "Glacier bridge" or "Glacial moraine",q-V(0,depth*.5,0),
                    V(w,depth,len),bridge and rgb(148,206,228) or (j%4==0 and snow or slate),
                    bridge and M.Ice or (j%4==0 and M.Snow or M.Slate),true,turn)
                if j%5==1 and d>64 and math.abs(d-193)>20 and d<r.finish-19 then
                    local peg=q+edge*(w*.5-.38)
                    part("Trail wand",peg+V(0,1,0),V(.24,4.5,.24),iron,M.Metal)
                    part("Reflector",peg+V(0,3.06,0),V(.36,.7,.36),id==1 and amber or rgb(97,212,255),M.Neon)
                end
            end
        end
        local camp=at(193)
        part("Bothy foundation",camp+V(0,-4,2),V(23,8,25),slate,M.Cobblestone,true)
        for _,side in ipairs({-1,1}) do
            part("Shelter side",camp+V(8*side,3,9),V(.5,6.2,9),oak,M.WoodPlanks,true)
            part("Shelter roof",camp+V(4.5*side,7.6,9),V(10,.4,12),id==1 and rust or teal,M.Metal,true,R(0,0,-side*.29))
        end
        part("Windbreak",camp+V(0,3,13.4),V(16,6,.65),oak,M.WoodPlanks,true)
        part("Tea bench",camp+V(0,1,12),V(10,2,2),oak,M.Wood,true)
        brazier(camp+V(0,0,7),"LakeFire")
        lamp(camp+V(8,0,3))
        sign(camp+V(-7,0,-6),id==1 and "MORAINE  •  REST" or "ICE AHEAD  •  WALK",1.15)
        if id==2 then station(camp+V(-7,3,-6),"LakeGuide","Nima • Trail note","Read advice",6) end
        local endPos=at(r.finish)
        part("Overlook",endPos+V(5,-6,0),V(24,12,31),slate,M.Cobblestone,true)
        sign(endPos+V(6,0,12),"RETURN  •  KEDARNATH",1.2)
        station(endPos+V(6,3,11),"LakeBack",r.name,"Return free",7)
        camera(endPos+V(0,0,-4),"Photo"..r.goal,r.name)
        for j=-2,2 do
            local q=endPos+V(-6,0,j*7)
            part("Safety post",q+V(0,1.25,0),V(.45,3.1,.45),oak,M.Wood,true)
            if j<2 then part("Handrail",q+V(0,2.5,3.5),V(.36,.36,7),oak,M.Wood,true) end
        end
        for j=1,16 do
            local angle=j*2.4
            local w=r.water
            local q=base+V(-w[1]+math.cos(angle)*w[3]*.8,nodes[#nodes][2]-10,-w[2]+math.sin(angle)*w[4]*.8)
            part("Blue ice",q,V(3+j%6,1+j%4,4+j%5),j%3==0 and snow or rgb(175,217,237),M.Ice,false,R(.28,angle,.12)).Shape=Enum.PartType.Ball
        end
    end
end
