local Dome=require(script.Parent:WaitForChild("Dome"))
local Routes=require(script.Parent:WaitForChild("Routes"))
-- Original stylised interpretation. Local -Z runs uphill from the arrival point.
local Summit={}
local V,C,R,rgb=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
local M=Enum.Material
local function ease(x)
    x=math.clamp(x,0,1)
    return x*x*(3-2*x)
end

function Summit.surface(base,x,z)
    local side=math.abs(x-base.X)
    local back=base.Z-z
    -- Beyond the temple transition the survey completely owns the surface.
    -- Relief applies the final material with a tile halo after sampling.
    local distance=base.X-x
    if distance>=440 then
        local h,water=Dome.surface(distance,back,0)
        local _,axis=Dome.sample(distance)
        local m=Dome.ice(distance) and math.abs(axis-back)<8 and M.Ice or M.Snow
        return base.Y+h,m,water and base.Y+water
    end
    local edge=math.max(side-65,back-169)
    local ridge=math.max(0,edge)
    local n=math.noise
    local height=base.Y-4+ease(ridge/60)*(ridge*.65+22*n(x/52,z/75,1.2))
    -- Interlocking saddles on the north face behind the mandir.
    local dx=x-base.X
    local tooth=math.max(0,1-((back-351-51*math.sin(dx/148))/236)^2)
    local rise=131+48*math.sin(dx/87)+61*n(x/175,z/208,.61)
    height=height+ease(ridge/103)*(tooth*rise+19*n(x/61,z/80,2)+5*n(x/26,z/42,.38))
    local exposed=ridge>24 and ridge<135 and n(x/43,z/50,1.7)>.12
    height=base.Y+Routes.carve(x-base.X,z-base.Z,height-base.Y)
    local h,water=Dome.surface(base.X-x,back,height-base.Y)
    if base.X-x>420 then
        local y,north=Dome.sample(base.X-x)
        local flank=math.abs(north-back)
        local d=base.X-x
        local belt=n(x/90,z/76,1.92)+.22*n(x/27,z/36,4.91)
        local seam=n((x+.39*z)/173,(z-.26*x)/38,8.08)
        local high=ease((d-2860)/1450)
        -- Above the glacier, dark stone is confined to recessed ribs. No
        -- repeating height bands where the route turns back on itself.
        exposed=flank>18 and (belt+.46*seam)>.08+high*.47 and h<2190+33*seam
        if Dome.ice(base.X-x) and flank<8 then return base.Y+h,M.Ice end
        if water then exposed=true end
    end
    return base.Y+h,exposed and M.Rock or M.Snow,water and base.Y+water
end

function Summit.build(map,base)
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
    return plaque("TREK AGAIN",30,3.8,-12,9,2.45)
end
return Summit
