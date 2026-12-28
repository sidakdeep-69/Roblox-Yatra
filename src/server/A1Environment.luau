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
    -- A continuous watercourse. The channel crosses the trail under the
    -- suspension bridge before disappearing into a narrowing rock cleft.
    local function stream(u)
        if u<24 then return 105+11*math.sin(u*36/105) end
        return (105+11*math.sin(864/105))*(1-2*smooth((u-24)/6))
    end
    local function waterline(u)
        return 38+(points[24].Y-127)*math.min(u/24,1)
    end
    local fallZ=-475
    local fallY=waterline(-fallZ/36)
    -- A stepped tributary bed shared by the terrain and the falling water.
    local bed={{96,-7},{118,-6},{124,5},{127,24},{138,25},{142,56},
        {153,57},{159,96},{170,99},{181,108},{199,120}}
    local function channelFloor(x)
        for i=2,#bed do
            local p,q=bed[i-1],bed[i]
            if x<=q[1] then
                return fallY+p[2]+(q[2]-p[2])*smooth((x-p[1])/(q[1]-p[1]))
            end
        end
        return fallY+120
    end
    function first.surface(x,z,a,u,oldH,oldM)
        if z>140 or u>=33 then return oldH,oldM,nil end
        local dx=x-a.X
        local d=math.abs(dx)
        local river=stream(u)
        local width=24+4*math.sin(u*1.37)+3*n(x/36,z/46,.26)
        if u>24 then
            width=width+15*math.sin(math.pi*math.min(1,(u-24)/6))^2
        end
        local water=waterline(u)
        local bank=math.abs(dx-river)-width+65*smooth((u-30)/2)+64*smooth((z-35)/90)
        local rough=n(x/47,z/73,.71)*14+n(x/14,z/17,2.3)*4.5
        local bench=a.Y-4.6
        local descend=math.max(0,(dx-15)/math.max(1,river-38))
        local h
        if u<24 then
            if dx<0 then
                h=bench+math.max(0,-dx-15)*(.56+.29*n(x/65,z/150,1.8))
            elseif dx<river then
                h=bench+(water+4-bench)*math.min(1,descend)^1.12
            else
                h=water+5+math.max(0,bank)*.92
            end
        else
            -- The two abutments stay high and dry. Cut a V, not a box.
            h=water+math.max(0,bank)*1.12
            h=math.min(h,bench+math.max(0,d-23)*.52)
            local landing=smooth((math.abs(u-27)-1.65)/1.35)
            if d<43 then h=h+(bench-h)*landing*smooth((43-d)/18) end
        end
        h=h+rough*smooth((d-16)/24)
        -- Anchor distant skyline to world space so it does not trace trail bends.
        local far=math.abs(x-15)
        local ridge=1-math.abs(n(x/184,z/209,6.1)*1.55)
        local rib=1-math.abs(n(x/75,z/114,5.2)*1.45)
        local spine=348+51*n(z/170,1.5,x/460)
        local crest=math.max(0,1-math.abs(far-spine)/176)
        local high=116+math.max(0,far-130)*(.53+.52*ridge+.24*rib)
            +crest^2*(145+79*n(z/163,x/290,3))+rough*.55
        local blend=smooth((d-140)/155)
        h=h+(high-h)*blend
        h=h+(water+math.max(bank,0)*.88-10*smooth((5-bank)/10)-2-h)*smooth((25-bank)/24)
        if bank<=1 then h=water-6-8*smooth(-bank/18)+rough*.13 end
        local mat=M.Grass
        if bank<12 or d>118 or math.abs(n(x/31,z/43,.1))>.385 then mat=M.Rock end
        -- Cliff shelves behind the cascade, with a broken gorge along both sides.
        local gully=math.abs(z-fallZ-3*math.sin((x-96)/19))
        if x>103 and x<244 and gully<53 then
            local t=smooth((x-103)/15)*smooth((244-x)/45)*smooth((53-gully)/30)
            local target=channelFloor(x)+math.max(0,gully-14)*1.45+rough*smooth((gully-11)/10)
            h=h+(target-h)*t
            if t>.12 then mat=M.Rock end
        end
        if h>236+24*n(x/139,z/112,2.1) and d>155 then mat=M.Snow end
        local fade=smooth((33-u)/2)*smooth((140-z)/107)
        h=oldH+(h-oldH)*fade
        if fade<.5 then mat=oldM end
        -- Keep the whole projected width of the stairway below paving,
        -- including diagonal segments and space for voxel interpolation.
        if z<24 and (u<=24 or u>=30) then
            local radius=(u<2.45 or math.abs(u-23)<.54) and 39 or (math.abs(u-12)<.42 and 25 or 17)
            h=h+(bench-h)*smooth((radius+8-d)/8)
            if d<radius then mat=M.Ground end
        end
        if u>=24 and u<=30 and d<15 and math.abs(u-27)>2.15 then
            h=math.min(h,bench)
        end
        if u>=15 and u<=19 then
            local line=points[15]:Lerp(points[19],(u-15)/4)
            if math.abs(x-line.X)<10 then h=math.min(h,line.Y-4) end
        end
        return h,mat,bank<6 and h<water and water or nil
    end

    -- Individual stone slabs with an overlapping load-bearing foundation.
    -- A continuous handrail follows the drop-off, except at rest landings.
    function first.trail(i,a,b,rise)
        local axis=V(b.X-a.X,0,b.Z-a.Z)
        local length=axis.Magnitude
        local yaw=CFrame.lookAt(Vector3.zero,axis)
        local steps=math.max(6,math.ceil(rise/.55))
        local stone=rgb(101,103,100)
        local iron=rgb(61,70,74)
        for j=1,steps do
            local p=a:Lerp(b,(j-.5)/steps)
            local f=C(p)*yaw
            local depth=length/steps+(i<=2 and 0 or .35)
            local overlap=i<=2 and 0 or ((j==1 or j==steps) and 5 or 0)
            part("Trail foundation",V(15.4,6.1,depth+overlap),f*C(0,-3.19,0),stone,M.Cobblestone,true)
            local cut=rand(-1.6,1.6)
            for k=1,2 do
                local left=k==1
                local w=left and 7.6+cut or 7.6-cut
                local x=left and (-7.62+w/2) or (7.62-w/2)
                local tone=rng:NextInteger(102,139)
                part("Split slate paver",V(w-.10,.28,depth-.07+overlap*.55),
                    f*C(x,-.09,0),rgb(tone+8,tone+5,tone),M.Slate,true)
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
                for j=0,3 do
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
        local function at(x,y,z) return (f*C(x*s,y*s,z*s)).Position end
        trunk(at(0,-1,0),at(.14,14,0),1.20*s,bark)
        trunk(at(.14,14,0),at(.10,28,0),.62*s,bark)
        local hue=rand(-7,8)
        for level=0,6 do
            local reach=(8.7-level*1.13)*s
            local count=detail and (level<4 and 5 or 3) or 3
            local y=(6.8+level*3.05)*s
            for j=1,count do
                local phi=j*6.283/count+level*2.399+rand(-.22,.22)
                local a=f*rot(0,phi,0)
                local branchLen=reach*rand(.8,1.12)
                local root=(a*C(0,y,0)).Position
                local tip=(a*C(0,y-.65*s,-branchLen*.86)).Position
                if detail and level<4 then trunk(root,tip,.21*s,bark) end
                local needle=Instance.new("WedgePart")
                needle.Name="Deodar needle spray"
                needle.Anchored=true
                needle.CanCollide=false
                needle.CanTouch=false
                needle.CanQuery=false
                needle.Material=M.Grass
                needle.Color=rgb(32+level*3+hue,63+level*4+hue,48+level*3+hue)
                needle.Size=V(branchLen*.82, (2.8-level*.12)*s,branchLen)
                needle.CFrame=a*C(0,y+.25*s,-branchLen*.47)*rot(-.12,0,rand(-.17,.17))
                needle.Parent=folder
                if detail and level<3 then
                    local tuft=part("Needle cluster",V(branchLen*.47,1.5*s,branchLen*.53),a*C(0,y-.48*s,-branchLen*.67),rgb(27+hue,57+hue,42+hue),M.Grass,false)
                    tuft.Shape=Enum.PartType.Ball
                end
            end
        end
        local crown=part("Leader",V(2.9*s,5.8*s,2.9*s),f*C(0,27.2*s,0),rgb(54+hue,93+hue,65+hue),M.Grass,false)
        crown.Shape=Enum.PartType.Ball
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
    function first.stall(pos,name)
        local f=C(pos)*rot(0,math.pi/2,0)
        local function b(n,x,y,z,w,h,d,col,m,solid)
            return part(n,V(w,h,d),f*C(x,y,z),col,m,solid)
        end
        local teak=rgb(110,75,49)
        b("Stall stone plinth",0,-.56,0,12,1.15,7,rgb(118,122,116),M.Cobblestone,true)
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
        sound.SoundId="rbxassetid://"..id
        sound.Volume=volume
        sound.Looped=true
        sound.RollOffMinDistance=12
        sound.RollOffMaxDistance=range
        sound:Play()
    end
    function first.scenery(surface)
        if workspace:GetAttribute("YatraManualTerrain")~=true then
        terrain.WaterColor=rgb(77,142,145)
        terrain.WaterTransparency=.29
        terrain.WaterReflectance=.12
        terrain.WaterWaveSize=.21
        terrain.WaterWaveSpeed=15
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
                                local tip=p+V(rand(-1,1),12*scale,rand(-1,1))
                                trunk(p-V(0,1,0),tip,.83*scale,rgb(76,64,43))
                                for l=1,6 do
                                    local hue=rand(-10,11)
                                    local angle=l*2.4
                                    local spread=(6-l)*.8*scale
                                    rock("Himalayan oak",tip+V(math.sin(angle)*spread,(l-3)*1.45*scale,math.cos(angle)*spread),
                                        V(6,7,6)*scale,rgb(55+hue,88+hue,49+hue),M.Grass)
                                end
                            else
                                for l=-1,1 do
                                    rock("Fern bank",p+V(l*1.7,1,l*.55),V(3,rand(1.8,3.5),3.2)*scale,
                                        rgb(57+l*9,92+l*11,45+l*6),M.Grass)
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
        -- Anchor every ribbon to one assembly so a streamed cascade stays intact.
        local pivot=part("Mandakini tributary",V(1,1,1),C(125,fallY,fallZ),rgb(255,255,255),M.Rock)
        pivot.Transparency=1
        local function pin(p,axis)
            local a=Instance.new("Attachment")
            a.Position=p-pivot.Position
            a.Axis=axis
            a.Parent=pivot
            return a
        end
        local function ribbon(a,b,width,tip,alpha,tone,bend)
            local sheet=Instance.new("Beam")
            sheet.Attachment0=pin(a,V(-1,0,0))
            sheet.Attachment1=pin(b,bend>0 and V(0,-1,0) or V(-1,0,0))
            sheet.CurveSize0=bend
            sheet.CurveSize1=bend*1.6
            sheet.Segments=12
            sheet.Width0=width
            sheet.Width1=tip
            sheet.FaceCamera=true
            sheet.Color=ColorSequence.new(tone,rgb(232,248,247))
            sheet.Transparency=NumberSequence.new(alpha,alpha+.12)
            sheet.LightInfluence=.58
            sheet.Parent=pivot
        end
        local function plume(p,w,speed,rate,life,acc)
            local anchor=part("Glacial spray",V(2,1,w),C(p),rgb(255,255,255),M.Rock)
            anchor.Transparency=1
            local spray=Instance.new("ParticleEmitter",anchor)
            spray.Texture="rbxasset://textures/particles/smoke_main.dds"
            spray.Rate=rate
            spray.Speed=NumberRange.new(speed*.62,speed)
            spray.Lifetime=NumberRange.new(life*.81,life)
            spray.Acceleration=acc
            spray.SpreadAngle=Vector2.new(23,36)
            spray.Color=ColorSequence.new(rgb(214,239,245))
            spray.Size=NumberSequence.new(1.4,w*.4)
            spray.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.42),NumberSequenceKeypoint.new(.56,.59),NumberSequenceKeypoint.new(1,1)})
            return anchor
        end
        local function point(x,y,z) return V(x,fallY+y,fallZ+z) end
        local tiers={
            {point(159,99,-3),point(147,59,1),13},
            {point(139,59,1),point(131,27,3),18},
            {point(124,27,3),point(112,1,0),21}
        }
        local prior=point(183,114,-3)
        for i,tier in ipairs(tiers) do
            local lip,pool,w=table.unpack(tier)
            ribbon(prior,lip,w*.8,w,.20,rgb(108,170,183),0)
            for lane=-3,3 do
                local offset=lane*w/7
                local line=lip+V(rand(-1.3,.5),rand(-.2,.4),offset)
                local endP=pool+V(rand(-2,1),0,offset*1.32+rand(-1,1))
                ribbon(line,endP,w*rand(.15,.22),w*rand(.21,.33),rand(.14,.38),
                    lane%2==0 and rgb(152,204,215) or rgb(200,227,235),rand(4.6,7.3))
            end
            plume(lip,w*.85,1.2,21,1,V(-19,-2*(lip.Y-pool.Y),0))
            local spray=plume(pool,w,9,16,1.5,V(-4,-6,0))
            if i==3 then soundAt(spray,9116496231,.41,195) end
            for _,side in ipairs({-1,1}) do
                for j=1,5 do
                    local p=pool:Lerp(lip,j/6)+V(6,0,side*(w*.83+rand(3,8)))
                    rock("Wet basalt buttress",p,V(rand(10,18),rand(11,19),rand(7,12)),rgb(74,88,89),M.Slate)
                end
            end
            prior=pool
        end
        for j=1,8 do
            local a=point(112,.85,rand(-11,10))
            ribbon(a,a+V(-rand(8,19),-.1,rand(-5,11)),rand(1,4),.3,.42,rgb(213,239,238),0)
        end
        for i=2,20,6 do
            local a=points[i]
            local x,z=a.X+104,a.Z
            local h,_,w=surface(x,z)
            local emitter=part("Mandakini sound",V(1,1,1),C(x,w or h,z),rgb(255,255,255),M.SmoothPlastic,false)
            emitter.Transparency=1
            soundAt(emitter,9116496231,.15,175)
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
        part("Shelter roof",V(17,.55,15),f*C(0,7.3,0)*rot(0,0,.08),rgb(60,100,101),M.Metal,true)
        Villages.build({points=points,part=part,sign=sign,folder=folder})
        for i=3,23,2 do
            local a=points[i]
            local x=a.X+105+11*math.sin(-a.Z/105)
            local _,_,w=surface(x,a.Z)
            if w then
                rock("River boulder",V(x,w,a.Z),V(8,5,7),rgb(79,89,93),M.Rock)
                for j=-1,1 do
                    local foam=rock("Downstream wake",V(x+j*3,w+.2,a.Z+5),V(2,.36,8),rgb(219,237,230),M.SmoothPlastic)
                    foam.Transparency=.27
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
