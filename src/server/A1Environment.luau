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
    -- The valley is an asymmetric cross-section. Carve the river into the
    -- lower right bank, leaving a shallow trail bench on the opposite bank.
    function first.surface(x,z,a,u,oldH,oldM)
        if z>110 or u>27 then return oldH,oldM,nil end
        local dx=x-a.X
        local d=math.abs(dx)
        local river=105+11*math.sin(-z/105)+7*n(x/190,z/180,1)
        local channel=math.abs(dx-river)
        local water=38+(points[24].Y-89-38)*math.min(u/25,1)
        -- Join the waterfall valley to the existing bridge pool along its east bank.
        if u>=22 and channel<42 then
            local edge=math.clamp((42-channel)/16,0,1)
            local bed=math.min(oldH,water-9)
            local h=oldH+(bed-oldH)*edge
            if u>=24 then
                return h,M.Rock,channel<33 and h<water and water or nil
            end
        end
        local rough=n(x/47,z/73,.71)*11+n(x/14,z/17,2.3)*4.5
        local h=a.Y-2.8
        if dx < -12 then
            local run=-dx-12
            h=h+math.min(run,110)*(.67+.21*n(x/65,z/150,1.8))
        elseif dx>12 then
            local run=dx-12
            h=h-math.min(run,83)*.57
            if dx>river+25 then
                h=water+math.min(dx-river-25,120)*.86
            end
        end
        h=h+rough*math.clamp((d-14)/34,0,1)
        if channel<26 then
            h=water-5-7*(1-channel/26)+rough*.17
        elseif channel<38 then
            local t=(channel-26)/12
            h=(water-5)*(1-t)+h*t
        end
        if u>24 then return oldH,oldM,nil end
        local outer=math.max(0,d-138)
        local ridge=1-math.abs(n(x/148,z/194,6.1)*1.8)
        local rib=1-math.abs(n(x/54,z/83,5.2)*1.8)
        h=h+outer*(.48+.67*ridge+.23*rib)
        -- Separate taller, snow-covered mountain crests behind the banks.
        local crest=math.max(0,1-math.abs(d-385)/160)
        h=h+crest*crest*(135+65*n(z/190,x/270,3))
        local mat=M.Grass
        if channel<36 then mat=M.Rock
        elseif d<11 then mat=M.Ground
        elseif d>125 or math.abs(n(x/31,z/43,.1))>.36 then mat=M.Rock end
        if h-a.Y>132+31*n(x/112,z/91,2.1) then mat=M.Snow end
        if z>15 and d<30 then h=oldH;mat=oldM end
        local fade=math.clamp((24-u)/2.2,0,1)*math.clamp((110-z)/72,0,1)
        h=oldH*(1-fade)+h*fade
        if fade<.5 then mat=oldM end
        if u>=22 and channel<42 then
            local edge=math.clamp((42-channel)/16,0,1)
            h=h+(math.min(h,water-9)-h)*edge
            mat=M.Rock
        end
        -- Flatten the two market terraces to keep shop entrances clear.
        if (u<2.5 or math.abs(u-23)<.52) and d<42 then
            local t=math.clamp((42-d)/7,0,1)
            h=h*(1-t)+(a.Y-2.6)*t
        end
        return h,mat,(fade>.85 or u>=22) and channel<34 and h<water and water or nil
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
            local depth=length/steps+.35
            local overlap=(j==1 or j==steps) and 3 or 0
            part("Trail foundation",V(15.4,3.3,depth+overlap),f*C(0,-1.79,0),stone,M.Cobblestone,true)
            local cut=rand(-1.6,1.6)
            for k=1,2 do
                local left=k==1
                local w=left and 7.6+cut or 7.6-cut
                local x=left and (-7.62+w/2) or (7.62-w/2)
                local tone=rng:NextInteger(102,139)
                part("Split slate paver",V(w-.10,.28,depth-.07),
                    f*C(x,-.09,0),rgb(tone+8,tone+5,tone),M.Slate,true)
            end
            if i>2 and i<23 and i~=12 and i~=13 then
                part("Uphill dry stone base",V(1.5,2.3,depth+.2),f*C(-7.8,-.10,0),rgb(102,108,105),M.Cobblestone,true)
                part("Wall cap",V(1.73,.35,depth+.23),f*C(-7.8,1.19,0),rgb(139,140,133),M.Slate,true)
                part("River-side curb",V(1.0,.55,depth+.2),f*C(8.05,.15,0),rgb(107,111,105),M.Cobblestone,true)
            end
        end
        if i>2 and i<23 and i~=12 and i~=13 then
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
        gui.CanvasSize=Vector2.new(560,120)
        local text=Instance.new("TextLabel",gui)
        text.Size=UDim2.fromScale(1,1)
        text.BackgroundTransparency=1
        text.Text=words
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
        sign(f*C(0,6.6,-3.5),name:upper().."  •  PAHADI TEA",10.4,1.35)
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
                    if i>3 and i~=12 and i~=13 and not water and m~=M.Snow and not (i>=12 and i<=15 and side==1) then
                        pine(V(x,h-.6,z),rand(.77,1.48),j==1)
                    end
                end
                local x=a.X+side*rand(17,24)
                local z=a.Z-rand(7,25)
                x=x+a:Lerp(points[i],(a.Z-z)/36).X-a.X
                local h=surface(x,z)
                if i>3 and i~=12 and i~=13 then rock("Weathered boulder",V(x,h-.65,z),V(rand(3,7),rand(2,4),rand(4,8)),rgb(112,117,111),M.Rock) end
            end
        end
        -- Waterfall spills from the right-hand bedrock wall into the river.
        local z=-504
        local a=points[14]
        local rx=a.X+105+11*math.sin(-z/105)
        local lowH,_,water=surface(rx,z)
        local low=V(rx,water or lowH+6,z)
        local highX=rx+56
        local highH=surface(highX,z)
        local high=V(highX,math.max(low.Y+39,highH+4),z)
        for j=0,5 do
            local t=j/5
            local p=low:Lerp(high,t)
            rock("Waterfall crag",p+V(4,0,0),V(14+3*math.sin(t*math.pi),17,26),rgb(97,105,104),M.Rock)
        end
        -- Five thin falling sheets and pale turbulent foam.
        for j=1,5 do
            local offset=V(-8,0,(j-3)*1.45)
            local p=bar("Cascade",high+offset,low+offset,1.8,.75,
                j%2==0 and rgb(203,230,233) or rgb(155,208,214),M.Glass,false)
            p.Transparency=.16+j%2*.13
            p.CastShadow=false
        end
        for j=1,13 do
            local foam=rock("River foam",low+V(rand(-7,6),.35,rand(-8,8)),V(rand(1.2,3.7),.35,rand(1.8,5.3)),rgb(233,242,238),M.SmoothPlastic)
            foam.Transparency=.19
            foam.CastShadow=false
        end
        local lip=part("Cascade lip",V(1,1,8),C(high+V(-8,0,0)),rgb(220,241,245),M.SmoothPlastic,false)
        lip.Transparency=1
        local drops=Instance.new("ParticleEmitter",lip)
        drops.Texture="rbxasset://textures/particles/smoke_main.dds"
        drops.Rate=32
        drops.Speed=NumberRange.new(0)
        drops.Lifetime=NumberRange.new(.94,1)
        drops.Acceleration=(low-high)*2
        drops.Size=NumberSequence.new(1.3,3)
        drops.Color=ColorSequence.new(rgb(236,249,255))
        drops.Transparency=NumberSequence.new(.33,.68)
        local emitterPart=part("Waterfall mist origin",V(3,1,7),C(low+V(0,1,0)),rgb(255,255,255),M.SmoothPlastic,false)
        emitterPart.Transparency=1
        local spray=Instance.new("ParticleEmitter",emitterPart)
        spray.Texture="rbxasset://textures/particles/smoke_main.dds"
        spray.Rate=15
        spray.Lifetime=NumberRange.new(.7,1.4)
        spray.Speed=NumberRange.new(4,8)
        spray.SpreadAngle=Vector2.new(36,36)
        spray.Color=ColorSequence.new(rgb(225,240,239))
        spray.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.8),NumberSequenceKeypoint.new(1,4)})
        spray.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.45),NumberSequenceKeypoint.new(1,1)})
        soundAt(emitterPart,9116496231,.32,165)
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
        print("[Yatra A1] Scenery ready: stone trail, pines, Mandakini, waterfall, stalls")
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
    first.teaPrompt.RequiresLineOfSight=false
    return first
end

return A1
