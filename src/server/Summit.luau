-- Original stylised interpretation. Local -Z runs uphill from the arrival point.
local Summit={}
local V,C,R,rgb=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
local M=Enum.Material
function Summit.build(map,base,surface)
    local site=Instance.new("Folder",map)
    site.Name="Kedarnath Court"
    local slate,ash,trim=rgb(80,87,96),rgb(135,135,131),rgb(184,175,154)
    local blue,ochre,gold=rgb(29,79,134),rgb(229,121,32),rgb(237,180,61)
    local timber=rgb(83,48,32)
    local function p(name,x,y,z,w,h,d,col,mat,solid,angle)
        local a=Instance.new("Part")
        a.Name=name
        a.Size=V(w,h,d)
        a.CFrame=C(base+V(x,y,z))*(angle or C())
        a.Material=mat or M.Slate
        a.Color=col
        a.Anchored=true
        a.CanCollide=solid==true
        a.CanTouch=false
        a.Parent=site
        return a
    end
    local function plaque(words,x,y,z,w,h)
        local sign=p("Inscription",x,y,z,w,h,.34,blue,M.Wood)
        local gui=Instance.new("SurfaceGui",sign)
        gui.Face=Enum.NormalId.Back
        gui.CanvasSize=Vector2.new(900,math.floor(900*h/w))
        local label=Instance.new("TextLabel",gui)
        label.Size=UDim2.fromScale(1,1)
        label.BackgroundTransparency=1
        label.TextColor3=rgb(255,229,154)
        label.TextScaled=true
        label.Font=Enum.Font.GothamBold
        label.Text=words
        return sign
    end
    local function lamp(x,y,z)
        p("Lamp base",x,y+.56,z,1.2,1.12,1.2,slate)
        p("Brass bowl",x,y+1.2,z,1.64,.28,1.64,gold,M.Metal)
        local flame=p("Diya",x,y+1.65,z,.46,.83,.46,rgb(255,171,60),M.Neon)
        flame.Shape=Enum.PartType.Ball
        local glow=Instance.new("PointLight",flame)
        glow.Color=rgb(255,172,86)
        glow.Range=12
        glow.Brightness=1.65
    end
    require(game:GetService("ReplicatedStorage"):WaitForChild("Figures")).nandi(site,base)
    p("Paved court",0,-4,-69,108,8,166,ash,M.Cobblestone,true)
    for j=0,9 do
        for k=-1,1 do
            p("Approach slab",k*5,.045,-2-j*4.4,4.92,.12,4.32,(j+k)%3==0 and trim or ash)
        end
    end
    for i=1,6 do
        p("Sanctuary step",0,i*.25,-44-i*1.65,28,i*.5,1.69,trim,M.Slate,true)
    end
    p("Plinth",0,1.5,-87,45,3,65,ash,M.Cobblestone,true)
    p("Hall floor",0,3.06,-84,39,.12,55,slate,M.Marble,true)
    for _,side in ipairs({-1,1}) do
        for j=1,9 do
            local shade=j%2==1 and ash or rgb(122,125,125)
            p("Grey masonry",side*16,2+j*2,-80,2.4,1.99,40,shade,M.Cobblestone,true)
            p("Portal wing",side*11,2+j*2,-60,12,1.99,2,shade,M.Cobblestone,true)
        end
        for j=0,4 do
            local z=-61-j*9
            p("Wall pier",side*17.46,11.9,z,1.15,17.8,2.2,trim)
            p("Stone capital",side*17.5,19.5,z,1.78,1.23,3,ash)
            if j%2==0 then lamp(side*12,3.12,z-3) end
        end
        p("Painted jamb",side*5.64,10,-58.7,1.65,14,1.12,blue,M.Wood)
        p("Ochre reveal",side*4.92,10,-58.02,.39,14,.38,gold,M.Metal)
        p("Open timber door",side*5.25,9.3,-63,.48,12.4,4.2,timber,M.Wood,true)
        for j=1,21 do
            p("Marigold",side*6.74,3+j*.68,-57.96,.76,.81,.76,j%3==0 and gold or ochre,M.Fabric).Shape=Enum.PartType.Ball
        end
        local pitch=R(0,0,-side*math.atan(11/19))
        p("Slate roof",side*9.5,26.5,-79,22.26,1.22,46,slate,M.Slate,true,pitch)
        for j=0,12 do
            p("Roof seam",side*9.5,27.13,-56.6-j*3.68,22.21,.16,.22,ash,M.Metal,false,pitch)
        end
        p("Painted bargeboard",side*9.5,26.5,-55.82,22.41,1.55,.62,blue,M.Wood,false,pitch)
        p("Gilt edge",side*9.5,26.9,-55.41,22.46,.28,.32,gold,M.Metal,false,pitch)
        for j=0,4 do lamp(side*10,0,-6-j*8.4) end
        for j=0,7 do
            if j~=2 then
            p("Boundary stones",side*53,1.29,3-j*20,2,2.58,19.96,ash,M.Cobblestone,true)
            p("Snow cap",side*53,2.68,3-j*20,2.2,.34,20,rgb(225,235,245),M.Snow)
            end
        end
    end
    p("Portal head",0,18.46,-60,11,5.1,2,ash,M.Cobblestone,true)
    plaque("श्री केदारनाथ   •   KEDARNATH",0,18.85,-58.28,24,3.05)
    for j=0,10 do
        p("Gable course",0,21.44+j,-59,35.5-j*3.45,1,2.3,ash,M.Cobblestone,true)
    end
    for j=-12,12 do
        p("Flower festoon",j*.95,22.6+2.8*(j/12)^2,-57.51,1.12,1.1,1.12,j%2==0 and ochre or gold,M.Fabric).Shape=Enum.PartType.Ball
    end
    p("Ridge",0,32.47,-79,1.53,1.3,46,trim)
    p("Inner threshold",0,12,-97,31,18,2,ash,M.Cobblestone,true)
    p("Inner doors",0,9.7,-95.74,10,13,.68,timber,M.Wood,true)
    for j=-2,2 do p("Bronze band",0,10+j*2.35,-95.31,10,.33,.25,gold,M.Metal) end
    for _,side in ipairs({-1,1}) do lamp(side*5.7,3.12,-93) end
    -- Rear tower, recessed stone panels, cornices and brass finial.
    p("Tower base",0,13,-107,25,20,23,ash,M.Cobblestone,true)
    for j=0,17 do
        local w=26-j*.75
        local y=24+j*2
        p("Tower course",0,y,-107,w,2.02,w,ash,M.Cobblestone)
        for _,s in ipairs({-1,1}) do
            p("Tower rib",s*w*.49,y,-107,1.48,2.03,w*.44,trim)
            p("Tower rib",0,y,-107+s*w*.49,w*.44,2.03,1.48,trim)
        end
        if j%5==0 then p("Cornice",0,y+.85,-107,w+2,.48,w+2,slate) end
    end
    for j=0,4 do
        p("Crown",0,59.5+j,-107,1.16,17-j*2.5,17-j*2.5,j==0 and slate or gold,M.Metal,false,R(0,0,math.pi/2)).Shape=Enum.PartType.Cylinder
    end
    p("Finial",0,64.8,-107,3.4,4,3.4,gold,M.Metal).Shape=Enum.PartType.Ball
    p("Staff",0,69,-107,.3,10,.3,gold,M.Metal)
    for j=1,9 do p("Saffron pennant",j*.88,72-.23*math.sin(j),-107+.44*math.sin(j*.8),1,4-j*.39,.24,ochre,M.Fabric) end
    -- A separate rear path leads to the boulder, clear of the rescue boundary.
    for j=0,4 do
        p("Bhim Shila",j*3-6,3.6,-135+math.sin(j)*2,10,13+5*math.sin(j*.8),12,slate,M.Rock,true,R(.2,j,.21*j)).Shape=Enum.PartType.Ball
    end
    plaque("भीम शिला   •   BHIM SHILA",17,3,-131,11,2.5)
    p("Stone marker",17,1.2,-131,4,2.4,2,ash)
    p("Return pedestal",30,1.35,-12,5,2.7,3,ash,M.Cobblestone,true)
    -- The approach stays clear along ±6.5 studs. The east tea counter at
    -- z=16, the side gates at z=-37 and the rear shrine keep their own bays.
    local tags=game:GetService("CollectionService")
    local gable=require(script.Parent:WaitForChild("TrailVillages")).gable
    local function lodge(side,x,z,span,floors,roof,plaster)
        local half=span/2
        if z>0 then
            if not surface then return end
            local bottom=-6
            for _,dx in ipairs({7,x-6,x,x+7}) do
                for _,dz in ipairs({-half-1,0,half+1}) do
                    local h,_,water=surface(base.X+side*dx,base.Z+z+dz)
                    if water or h>base.Y+.25 or h<base.Y-18 then return end
                    bottom=math.min(bottom,h-base.Y-3)
                end
            end
            -- Key the plinth into the lowest sampled corner. Tuck its front
            -- under the edge of the flagstones so there are no curb gaps.
            p("Lodge terrace",side*(x+13)/2,(bottom-.14)/2,z,x+1,-bottom-.14,span+2,slate,M.Cobblestone,true)
        end
        local function part(name,u,y,t,w,h,d,color,mat,angle)
            local block=p(name,side*(x+u),y,z+t,w,h,d,color,mat,false,angle)
            block.CanQuery=false
            return block
        end
        local height=8*floors
        p("Pilgrim lodge",side*x,(height-.2)/2,z,12,height+.2,span,plaster,M.Plaster,true)
        part("Stone skirt",0,1,0,12.22,2.32,span+.23,ash,M.Cobblestone)
        part("Cedar lintel",-6.21,3.32,0,.45,6.75,4.28,timber,M.Wood)
        part("Painted door",-6.49,3.03,0,.16,6.21,3.48,roof,M.WoodPlanks)
        part("Brass ring",-6.61,3,1.13,.18,.47,.37,gold,M.Metal)
        part("Doorstep",-6.88,.06,0,1.93,.46,4.77,trim,M.Slate)
        for _,s in ipairs({-1,1}) do
            local pitch=R(0,0,-side*s*math.atan(2.4/7.5))
            part("Tin roof",s*3.75,height+.89,0,7.95,.46,span+2,roof,M.Metal,pitch)
            if z<0 or s==1 then
                part("Snow drift",s*3.61,height+1.28,-.3,7.21,.32,span+.98,rgb(223,231,236),M.Snow,pitch)
            end
            part("Cedar corner",-6.11,height/2,s*(half-.25),.45,height,.49,timber,M.Wood)
            -- Recessed end casements are visible when walking up the lane.
            part("End frame",0,4,s*(half+.14),4.25,3.66,.34,roof,M.Wood)
            tags:AddTag(part("End glass",0,4,s*(half+.36),3.49,2.96,.16,slate,M.Glass),"YatraWindow")
            part("End divider",0,4,s*(half+.47),.22,3.02,.16,timber,M.Wood)
            for level=1,floors do
                local t=s*(half-3.35)
                local y=level*8-3.69
                part("Cedar frame",-6.18,y,t,.4,3.49,4.13,timber,M.Wood)
                tags:AddTag(part("Casement",-6.4,y,t,.16,2.86,3.45,slate,M.Glass),"YatraWindow")
                part("Mullion",-6.54,y,t,.21,2.91,.17,trim,M.Wood)
            end
        end
        gable(site,C(base+V(side*x,height,z))*R(0,math.pi/2,0),span,12,1.98,timber)
        part("Ridge flashing",0,height+2.22,0,.69,.6,span+2.12,roof,M.Metal)
        part("Stovepipe",3,height+2.04,half-3,.77,4.55,.77,slate,M.Metal)
        tags:AddTag(part("Chimney hood",3,height+4.36,half-3,1.26,.25,1.26,timber,M.Metal),"YatraFlue")
        if floors==2 then
            part("Veranda",-7.33,7.81,0,3,.45,span+.43,timber,M.WoodPlanks)
            part("Balcony rail",-8.67,10.23,0,.32,.31,span+.43,roof,M.Wood)
            for j=-2,2 do
                part("Baluster",-8.67,9.03,j*(half-.19)/2,.23,2.48,.23,timber,M.Wood)
            end
        else
            part("Woven valance",-7.13,7.32,0,.19,.62,span+.98,ochre,M.Fabric)
        end
    end
    local brick,pine=rgb(142,62,49),rgb(39,99,95)
    local lime,clay=rgb(222,212,181),rgb(206,165,124)
    lodge(-1,23,24,16,1,pine,lime)
    lodge(-1,22,44,16,2,brick,clay)
    lodge(-1,24,62,13,1,blue,trim)
    lodge(1,24,38,17,1,brick,trim)
    lodge(1,22,60,18,2,pine,lime)
    lodge(-1,43,-81,20,1,blue,trim)
    lodge(1,43,-102,16,1,brick,lime)
    return plaque("TREK AGAIN",30,3.8,-12,9,2.45)
end
return Summit
