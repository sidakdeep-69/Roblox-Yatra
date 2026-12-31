-- A1.2. Generated in Play only. Local -Z is the open street frontage.
local Market=require(script.Parent:WaitForChild("Market"))
local Village={tea=Market.tea,install=Market.install}
local V,C,R,rgb=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
local M=Enum.Material
local timber=rgb(91,61,41)
local slate=rgb(104,109,108)
local brass=rgb(214,160,71)
local cream=rgb(236,213,167)
local roofs={rgb(50,97,101),rgb(155,73,51),rgb(68,85,108)}
local walls={rgb(214,190,143),rgb(186,202,184),rgb(216,167,124)}

-- Two solid triangular ends share the same ridge as the roof. Each half has
-- its tall (+Z) edge at the centre. No colliders or runtime mesh allocation.
function Village.gable(parent,f,width,depth,rise,colour)
    for _,side in ipairs({-1,1}) do
        local p=Instance.new("WedgePart")
        p.Name="Gable infill"
        p.Size=V(width,rise,depth/2)
        p.CFrame=f*C(0,rise/2,side*depth/4)*R(0,side==1 and math.pi or 0,0)
        p.Color=colour
        p.Material=M.WoodPlanks
        p.Anchored=true
        p.CanCollide,p.CanTouch,p.CanQuery=false,false,false
        p.Parent=parent
    end
end

function Village.build(ctx)
    local part,sign,points=ctx.part,ctx.sign,ctx.points
    local function box(f,name,x,y,z,w,h,d,col,mat,solid)
        return part(name,V(w,h,d),f*C(x,y,z),col,mat,solid)
    end
    local function seat(f)
        local s=Instance.new("Seat")
        s.Name="Rest seat"
        s.Anchored=true
        s.Material=M.WoodPlanks
        s.Color=timber
        s.Size=V(3.4,.45,2)
        s.CFrame=f*C(0,1.42,0)
        s.Parent=ctx.folder
        for _,x in ipairs({-1.3,1.3}) do
            box(f,"Bench legs",x,.6,0,.35,1.25,1.6,timber,M.Wood)
        end
        box(f,"Bench back",0,2.38,1,3.5,1.4,.24,timber,M.Wood)
    end
    local function lantern(f)
        local lamp=box(f,"Brass lamp",0,0,0,.62,1,.62,rgb(255,197,113),M.Neon)
        box(f,"Shade",0,.62,0,1,.22,1,timber,M.Metal)
        local glow=Instance.new("PointLight",lamp)
        glow.Range=10
        glow.Brightness=.65
        glow.Color=rgb(255,185,101)
    end
    -- Hand-built figures avoid avatar downloads or external character scripts.
    local function person(f,coat,cap,group)
        local function body(name,x,y,z,w,h,d,col)
            local p=box(f,name,x,y,z,w,h,d,col,M.SmoothPlastic)
            if group then p.Parent=group end
            return p
        end
        for _,s in ipairs({-1,1}) do
            body("Boot",s*.44,.27,-.12,.74,.53,1.23,timber)
            body("Trouser",s*.44,1.35,0,.72,1.95,.83,roofs[3])
            body("Sleeve",s*1.08,3.12,0,.54,1.74,.85,coat)
            body("Hand",s*1.08,2.21,-.08,.48,.48,.58,rgb(172,119,81))
        end
        body("Wool coat",0,3.08,0,1.85,2.04,1.12,coat)
        body("Zipper",0,3,-.576,.065,1.77,.045,timber)
        body("Scarf tail",-.49,3.63,-.63,.32,.85,.12,cream)
        body("Chest pocket",.47,3.34,-.58,.5,.42,.09,coat)
        body("Pocket flap",.47,3.51,-.64,.53,.11,.05,cap)
        body("Scarf",0,4,-.03,1.72,.35,1.29,cream)
        body("Face",0,4.76,0,1.44,1.36,1.34,rgb(179,126,88))
        for _,s in ipairs({-1,1}) do
            body("Ear",s*.73,4.65,0,.19,.34,.22,rgb(169,111,76)).Shape=Enum.PartType.Ball
            body("Brow",s*.29,4.97,-.68,.24,.05,.05,timber)
            body("Eye",s*.29,4.79,-.68,.1,.14,.04,rgb(41,32,28))
        end
        body("Mouth",0,4.42,-.68,.35,.045,.04,timber)
        body("Wool cap",0,5.39,0,1.75,.88,1.66,cap).Shape=Enum.PartType.Ball
        body("Cap stitch",0,5.35,-.78,.29,.22,.07,cream)
        body("Cap band",0,5.25,0,1.66,.15,1.55,brass)
    end
    -- Reuse the market figure rig for each player's travelling companion.
    local companion=Instance.new("Model")
    companion.Name="YatraAsha"
    person(C(0,0,0),rgb(175,67,39),brass,companion)
    companion.WorldPivot=C(0,0,0)
    companion.Parent=game:GetService("ReplicatedStorage")
    local function lodge(f,label,floors,k,kind)
        Market.dress(f,kind,k,part,sign)
        local forest=floors==1
        local tint,roof=forest and rgb(148,101,68) or walls[k],roofs[k]
        local siding=forest and M.WoodPlanks or M.Plaster
        local top=9*floors
        local function b(...) return box(f,...) end
        b("Terraced foundation",0,-5.28,0,26,10,18,slate,M.Cobblestone,true)
        b("Plank floor",0,.05,0,26,.18,18,timber,M.WoodPlanks,true)
        Village.gable(ctx.folder,f*C(0,top,0),forest and 25.9 or 25,forest and 17.6 or 16,2.34,timber)
        b("Folded ridge",0,top+2.55,0,28.25,.4,.76,roof,M.Metal)
        b("Rear lattice",0,top-3.6,forest and 8.99 or 8.1,7.24,3.97,.32,roof,M.WoodPlanks)
        b("Rear window sill",0,top-5.59,forest and 9.1 or 8.21,7.68,.39,.72,timber,M.Wood)
        b("Stone wainscot",0,1.03,8.7,26.2,2.06,.73,slate,M.Cobblestone)
        b("Chimney",7,9*floors+2,4,2,7,2,slate,M.Brick)
        game:GetService("CollectionService"):AddTag(b("Flue cap",7,9*floors+5.6,4,2.55,.38,2.55,timber,M.Metal),"YatraFlue")
        for j=-2,2 do
            b("Roof rib",j*5,9*floors+2.9,0,.19,.34,1.55,timber,M.Wood)
            b("Rafter end",j*5,9*floors-.64,-10,.36,.42,2.5,timber,M.Wood)
        end
        b("Rear wall",0,4.5,8.6,26,9,.65,tint,siding,true)
        for _,s in ipairs({-1,1}) do
            b("Side wall",s*12.6,4.5,0,.7,9,17,tint,siding,true)
            b("Side wainscot",s*12.68,1.03,0,.78,2.06,17.2,slate,M.Cobblestone)
            b("Barge trim",s*(forest and 13 or 12.55),top,0,.28,.48,18,roof,M.Wood)
            b("Side casement",s*13,4.95,1,.26,4.15,5.35,roof,M.Wood)
            b("Side glazing",s*13.15,4.95,1,.09,3.48,4.66,rgb(93,117,123),M.Glass)
            b("Side mullion",s*13.22,4.95,1,.13,3.52,.24,timber,M.Wood)
            b("Post",s*11.3,4.5,-8,.62,9,.62,timber,M.Wood,true)
            local brace=b("Canopy brace",s*10.36,6.3,-8.17,.38,2.83,.38,timber,M.Wood)
            brace.CFrame=brace.CFrame*R(0,0,s*.77)
        end
        b("Lintel",0,8,-8.5,26,1.9,.45,timber,M.Wood,true)
        sign(f*C(0,8.51,-14.48),label,20,1.67)
        lantern(f*C(9,6.45,-8.2))
        for level=1,floors-1 do
            local y=level*9
            b("Limewash",0,y+4.5,0,25,9,16,tint,M.Plaster,true)
            b("Storey band",0,y,0,26.18,.49,17.98,timber,M.Wood)
            b("Gallery door",0,y+3.39,-8.11,3.17,6.75,.25,roof,M.WoodPlanks)
            for _,s in ipairs({-1,1}) do
                b("Loft shutter",s*12.57,y+4.4,0,.26,4.35,5.85,roof,M.WoodPlanks)
                b("Shutter strap",s*12.72,y+3.1,0,.12,.34,6,timber,M.Metal)
            end
            b("Balcony",0,y,-9,26,.48,4,timber,M.WoodPlanks,true)
            b("Wooden balustrade",0,y+2.6,-10.75,26,.27,.27,timber,M.Wood)
            for x=-12,12,3 do b("Baluster",x,y+1.3,-10.75,.2,2.6,.2,timber,M.Wood) end
            if (level+k)%2==0 then
                for j=-1,1 do
                    local x=6*j+.7*k
                    local drop=1.1+.35*((j+k)%3)
                    b("Woven balcony blanket",x,y+2.6-drop/2,-10.95,3.8,drop,.09,roofs[(k+j)%3+1],M.Fabric)
                    b("Woven border",x,y+2.79-drop,-11.015,3.82,.13,.06,cream,M.Fabric)
                end
            else
                for x=-9,9,18 do
                    b("Clay pot",x,y+.71,-10,1.15,.94,1.12,roofs[2],M.Brick)
                    b("Marigold leaves",x,y+1.46,-10,1.44,1.1,1.15,rgb(72,105,45),M.Grass).Shape=Enum.PartType.Ball
                    for j=-1,1 do
                        b("Marigold",x+j*.37,y+1.94-.16*j*j,-10.26,.4,.39,.43,rgb(245,157+28*j,32),M.Fabric).Shape=Enum.PartType.Ball
                    end
                end
            end
            for _,x in ipairs({-9.8,-4.18,4.18,9.8}) do
                b("Window frame",x,y+4.5,-8.15,4.15,4.9,.4,roof,M.Wood)
                game:GetService("CollectionService"):AddTag(b("Window",x,y+4.5,-8.42,3.45,4.2,.1,cream,M.Glass),"YatraWindow")
                b("Mullion",x,y+4.5,-8.55,.18,4.25,.17,timber,M.Wood)
            end
        end
        for _,s in ipairs({-1,1}) do
            local sheet=b("Metal eaves",0,9*floors+1.2,s*5.3,28,.52,11.8,roof,M.Metal,true)
            sheet.CFrame=sheet.CFrame*R(.23*s,0,0)
        end
        if kind=="rest" then
            for x=-8,8,8 do seat(f*C(x,.12,3)) end
            b("Table",0,1.3,-1,7,2.5,2.5,timber,M.WoodPlanks,true)
        else
            b("Service counter",0,1.65,1,14,3,2,timber,M.WoodPlanks,true)
            b("Worktop",0,3.22,1,14.3,.22,2.2,cream,M.Wood,true)
            person(f*C(0,.14,3),roof,roofs[k%3+1])
            for x=-5,5,2 do
                if kind=="gear" then
                    b("Walking staff",x+4,3,-.68,.23,6,.23,timber,M.Wood)
                    b("Grip",x+4,5.5,-.68,.28,1,.28,brass,M.Fabric)
                elseif kind=="aid" or (kind=="store" and x<0) then
                    b("Supply tin",x,3.75,1,.71,.94,.71,roof,M.Metal)
                    b("Lid",x,4.23,1,.75,.1,.75,brass,M.Metal)
                end
            end
            seat(f*C(-9,.12,4))
        end
        for j=0,1 do
            b("Packing crate",9,1.4+j*2.5,4,3,2.5,3,timber,M.WoodPlanks,true)
            b("Crate strap",9,1.4+j*2.5,4,.32,2.58,3.04,brass,M.Metal)
        end
    end
    -- Cover the seams between shop aprons, including the back of spawn.
    box(C(points[0]),"Bazaar paving",0,-3,-36,71,6,102,slate,M.Cobblestone,true)
    box(C(points[23]),"Forest plaza",0,-3.05,-15,68,5.82,62,slate,M.Cobblestone,true)
    for _,side in ipairs({-1,1}) do
        for k=0,8 do
            box(C(points[0]),"Stone drain",side*8.4,.045,10-k*10,1.26,.14,9.84,roofs[3],M.Slate)
        end
    end
    local shops={
        {"पंजीकरण   •   REGISTER",3,1,"desk"},{"पहाड़ी ढाबा   •   DHABA",2,2,"food"},
        {"डंडा   •   PACKS & GEAR",2,3,"gear"},{"गौरी लॉज   •   GAURI LODGE",3,1,"rest"},
        {"प्राथमिक उपचार   •   FIRST AID",2,2,"aid"},{"राशन   •   TRAIL SUPPLIES",2,3,"store"}
    }
    for j,row in ipairs(shops) do
        local side=j%2==0 and 1 or -1
        local a=points[math.floor((j-1)/2)]
        local f=C(a+V(side*26,0,0))*R(0,side*math.pi/2,0)
        lodge(f,table.unpack(row))
        -- One continuous market floor. Only the recessed doorway has a sill.
        box(f,"Door sill",0,.085,-9.38,5.6,.17,.72,timber,M.WoodPlanks,true)
    end
    -- Wires between real fascia anchors and a string of warm bulbs.
    for row=0,2 do
        local start=points[row]
        for cable=0,1 do
            local last
            for j=0,12 do
                local t=j/12
                local p=start+V(-17+34*t,12+cable*2-(2+cable)*math.sin(t*math.pi),-6+cable*2)
                if last then
                    part("Power line",V(.064,.064,(p-last).Magnitude+.04),CFrame.lookAt((p+last)/2,p),rgb(42,43,43),M.Metal,false)
                end
                if cable==0 and j%2==1 then
                    box(C(p),"Fairy light",0,-.18,0,.24,.36,.24,rgb(255,207,113),M.Neon).Shape=Enum.PartType.Ball
                end
                last=p
            end
        end
    end
    local start=points[0]
    -- Each walker is one streamed unit. The client moves only nearby figures.
    for i,x in ipairs({-3.8,-1.7,3.5,1.45}) do
        local pos=start+V(x,.18,-18-i*7)
        local group=Instance.new("Model")
        group.Name="Market walker"
        group.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
        group:SetAttribute("Lane",i)
        group:SetAttribute("Origin",pos)
        person(C(pos),({roofs[2],roofs[1],brass,roofs[3]})[i],roofs[i%3+1],group)
        group.WorldPivot=C(pos)
        group.Parent=ctx.folder
        game:GetService("CollectionService"):AddTag(group,"YatraWalker")
    end
    -- A pair of pilgrims sitting on the steps outside the lodge.
    for j=0,1 do
        local f=C(start+V(13,0,-30+j*3))*R(0,1.37+j*.34,0)
        box(f,"Resting block",0,.78,0,2.92,1.56,2.2,slate,M.Slate,true)
        local coat=roofs[j+1]
        box(f,"Shawl",0,2.81,0,2,2.05,1.12,coat,M.Fabric)
        box(f,"Face",0,4.44,-.06,1.43,1.34,1.33,rgb(172,116,84),M.SmoothPlastic)
        box(f,"Wool hat",0,5.07,-.06,1.59,.52,1.53,brass,M.Fabric)
        box(f,"Scarf",0,3.83,-.03,1.85,.33,1.35,cream,M.Fabric)
        for _,side in ipairs({-1,1}) do
            box(f,"Eye",side*.31,4.49,-.74,.12,.14,.04,timber,M.SmoothPlastic)
            box(f,"Knee",side*.5,1.87,-.84,.81,.72,1.92,roofs[3],M.Fabric)
            box(f,"Boot",side*.5,.86,-1.64,.78,1.68,.82,timber,M.Fabric)
            box(f,"Sleeve",side*1.07,2.84,-.38,.54,1.48,.78,coat,M.Fabric)
        end
        box(f,"Chai cup",0,2.56,-1.09,.54,.69,.53,cream,M.Glass)
    end
    person(C(start+V(-11,0,8))*R(0,-1.3,0),roofs[1],brass)
    person(C(start+V(11,0,-41))*R(0,1.56,0),roofs[3],roofs[2])
    person(C(start+V(12,0,-44))*R(0,.52,0),roofs[2],brass)
    person(C(points[23]+V(-8,0,-6))*R(0,-1.1,0),roofs[1],roofs[3])
    for _,a in ipairs({points[0]+V(13,0,10),points[12]+V(15,0,0),points[24]+V(13,0,0)}) do
        person(C(a+V(1,0,0))*R(0,math.pi/2,0),roofs[2],brass)
    end
    -- Orchard crates, baskets, shawls and traders on the arrival lane.
    for i,z in ipairs({30,60,91}) do
        local f=C(points[0]+V(-14,0,z))*R(0,-math.pi/2,0)
        person(f*C(0,0,1.45),roofs[i],brass)
        for j=-1,1 do
            local g=f*C(j*2.6,0,-.75)
            box(g,"Fruit crate",0,.68,0,2.43,1.36,1.9,timber,M.WoodPlanks)
            for a=-1,1 do for b=-1,1,2 do
                box(g,"Orchard fruit",a*.69,1.56,b*.39,.65,.59,.66,
                    ({rgb(173,53,39),rgb(227,142,35),rgb(147,161,56)})[j+2],M.SmoothPlastic).Shape=Enum.PartType.Ball
            end end
            box(g,"Canvas",0,6.8,0,2.6,.18,5,j==0 and cream or roofs[i],M.Fabric)
            if j~=0 then box(g,"Pole",j,3.37,1,.18,6.8,.18,timber,M.Wood) end
        end
    end
    for i,k in ipairs({48,72,96,120,144}) do
        local f=C(points[k]+V(k==144 and 22 or 16,0,k==144 and 16 or 0))*R(0,math.pi/2,0)
        person(f,roofs[i%3+1],brass)
        for j=1,3 do
            box(f,"Rolled blankets",1.5,.42+(j-1)*.77,1.6,2.85,.79,.79,roofs[j],M.Fabric).Shape=Enum.PartType.Cylinder
        end
    end
    -- Shelter and tea house occupy the level approach before the bridge.
    lodge(C(points[23]+V(-24,0,0))*R(0,-math.pi/2,0),"FOREST REST",1,1,"rest")
    lodge(C(points[23]+V(25,0,0))*R(0,math.pi/2,0),"JUNGLE CHATTI  •  CHAI",1,2,"food")
    for _,s in ipairs({-1,1}) do
        box(C(points[23]),"Landing",s*11,-1,0,10,2,22,slate,M.Slate,true)
    end
    -- Infill only on the surveyed level benches. Keep the first 15 studs
    -- clear for pack animals, gate posts, refreshment stalls and job prompts.
    local tags=game:GetService("CollectionService")
    local function home(i,side,k,levels,width)
        local f=C(points[i]+V(side*27,0,0))*R(0,side*math.pi/2,0)
        local function b(...)return box(f,...)end
        local upper=i>=95
        local riverside=i>=71 and i<=73
        local roof=upper and ({rgb(52,93,97),rgb(152,67,43),rgb(74,81,94)})[k] or roofs[k]
        local top=levels*8
        b("Masonry plinth",0,-3.54,0,width+1,7,17,slate,M.Cobblestone,true)
        b("Slate courtyard",0,-3.26,-14,width,5.85,12,slate,M.Slate,true)
        if upper then
            b("Stone bunkhouse",0,top/2,0,width,top,15,rgb(153,146,133),M.Cobblestone,true)
        else
            b("Limewashed home",0,top/2,0,width,top,15,walls[k],M.Plaster,true)
        end
        Village.gable(ctx.folder,f*C(0,top,0),width,15,1.91,timber)
        b("Wall plate",0,top-.22,0,width+.35,.54,15.43,timber,M.Wood)
        b("Entry step",0,-.18,-8.93,5.75,.49,2.93,slate,M.Slate)
        b("Rear shutter",0,top-3.62,7.6,4.58,3.69,.32,roof,M.WoodPlanks)
        b("Rear shutter strap",0,top-4.53,7.81,4.89,.25,.15,timber,M.Metal)
        b("Stone skirting",0,.92,0,width+.24,1.84,15.24,slate,M.Cobblestone)
        b("Door frame",0,3.29,-7.72,4.23,6.58,.37,timber,M.Wood)
        b("Paneled door",0,3.01,-7.94,3.58,6.02,.2,roof,M.WoodPlanks)
        b("Latch",1.34,3,-8.13,.16,.84,.22,brass,M.Metal)
        for _,s in ipairs({-1,1}) do
            local p=b("Standing seam roof",0,top+1,s*4.35,width+2,.42,9.15,roof,M.Metal,true)
            p.CFrame=p.CFrame*R(.215*s,0,0)
            b("Corner post",s*(width/2-.21),top/2,-7.57,.43,top,.39,timber,M.Wood)
            if upper then
                b("Stone buttress",s*(width/2-.54),2.1,-7.84,1.41,4.2,1.24,slate,M.Slate)
            elseif riverside then
                b("Painted eave",0,top-.08,s*8.73,width+2.12,.43,.26,cream,M.Wood)
            end
            for j=0,levels-1 do
                local h,x=j*8+4.45,s*width*.31
                b("Painted frame",x,h,-7.67,4.6,4.22,.4,roof,M.Wood)
                tags:AddTag(b("Lodge window",x,h,-7.91,3.78,3.48,.14,rgb(85,112,117),M.Glass),"YatraWindow")
                b("Sash",x,h,-8,.17,3.51,.12,timber,M.Wood)
                b("Sill",x,h-2.1,-8.03,4.93,.22,.85,timber,M.Wood)
            end
            b("Side shutter",s*(width/2+.11),top-3.6,.5,.26,3.82,4.27,roof,M.WoodPlanks)
        end
        b("Ridge cap",0,top+2.04,0,width+2.16,.33,.55,timber,M.Metal)
        b("Chimney",4,top+1.91,4,1.53,4.85,1.53,slate,M.Brick)
        tags:AddTag(b("Smoke outlet",4,top+4.4,4,1.98,.22,1.98,timber,M.Metal),"YatraFlue")
        if levels>1 then
            b("Upper door",0,11.29,-7.64,3.57,6.57,.33,roof,M.WoodPlanks)
            b("Binding course",0,8,0,width+.38,.44,15.46,timber,M.Wood)
            b("Overhanging gallery",0,8,-8.88,width,.33,3.5,timber,M.WoodPlanks)
            b("Balcony rail",0,10.42,-10.42,width,.25,.26,timber,M.Wood)
            for j=-3,3 do b("Spindle",j*(width-1)/6,9.16,-10.42,.18,2.5,.18,timber,M.Wood) end
            for j=0,1 do
                local x=(j-.55)*5.72
                b("Drying rug",x,9.47,-10.64,4.44,2.17,.13,roofs[(k+j)%3+1],M.Fabric)
                b("Woven hem",x,8.64,-10.73,4.45,.18,.07,cream,M.Fabric)
            end
        else
            local awning=b("Projecting canopy",0,6.98,-9.3,8,.25,3.86,roof,M.Metal)
            awning.CFrame=awning.CFrame*R(-.12,0,0)
            b("Veranda header",0,6.61,-10.82,8,.38,.44,timber,M.Wood)
            for _,x in ipairs({-3.68,3.68})do b("Veranda post",x,3.38,-10.82,.37,7.13,.41,timber,M.Wood)end
        end
        if upper then
            -- Short stacks of split timber sit on the courtyard, off the path.
            local x=side*(width/2-2.5)
            for j=0,2 do
                b("Fuelwood",x,.03+.72*j,-9.79,3.68,.74,.74,rgb(133+12*j,83+7*j,48),M.Wood).Shape=Enum.PartType.Cylinder
            end
            b("Woodpile cover",x,1.91,-9.79,4.02,.19,1.41,roof,M.Metal)
        elseif riverside and levels==1 then
            local x=width/2-2.75
            b("Wool rack",x,1.19,-9.45,4.51,2.98,1.69,timber,M.WoodPlanks)
            for j=0,2 do b("Woven roll",x,3.11+j*.74,-9.45,4.11,.8,.8,roofs[(k+j)%3+1],M.Fabric).Shape=Enum.PartType.Cylinder end
        end
    end
    home(49,-1,3,2,24)
    home(49,1,1,1,22)
    home(71,-1,2,1,26)
    home(71,1,3,2,22)
    home(72,-1,1,2,25)
    home(73,-1,3,1,20)
    home(73,1,2,2,27)
    -- Linchauli's stone bunkhouses flank the inn. Leave the eastern centre
    -- open for the rescue tent, tea stand and existing supply vendor.
    home(95,-1,3,2,24)
    home(95,1,2,1,24)
    home(96,-1,1,1,22)
    home(97,1,3,1,22)
    home(97,-1,2,1,22)
    -- A lookout on the flat bend in front of the cascade.
    local f=C(points[12])
    seat(f*C(-20,0,0)*R(0,-math.pi/2,0))
    seat(f*C(-20,0,4)*R(0,-math.pi/2,0))
    for _,i in ipairs({4,9,16,20}) do
        local a=points[i]+V(-11,0,0)
        box(C(a),"Trail marker",0,1,0,.45,7,.45,timber,M.Wood)
        sign(C(a+V(0,4,.3))*R(0,math.pi,0),"JUNGLE CHATTI  ↑",7,1.45)
    end
    print("[Yatra A1.2] Market and forest rest ready")
end
return Village
