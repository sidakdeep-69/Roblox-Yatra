local bake=workspace:GetAttribute("YatraBaked")
if workspace:GetAttribute("YatraManualTerrain") or (bake and bake~="Cota-2" and bake~="Cota-3") then
    warn("[Yatra Cota-3] Older terrain bake detected. Use the unbaked backup for Cota-3.")
    return
end
-- Yatra | short fictional test route. Generated once per server.
local Climb=require(script.Parent:WaitForChild("Climb"))
local Field=require(script.Parent:WaitForChild("Field"))
local Climate=require(script.Parent:WaitForChild("Climate"))
local Dome=require(script.Parent:WaitForChild("Dome"))
local Progress=require(script.Parent:WaitForChild("Progress"))
local Sessions=require(script.Parent:WaitForChild("Sessions"))
local Routes=require(script.Parent:WaitForChild("Routes"))
local remote = Instance.new("RemoteEvent")
remote.Name = "ToggleSprint"
remote.Parent = game:GetService("ReplicatedStorage")
local Trek=require(script.Parent:WaitForChild("Trek"))
local outfit=require(script.Parent:WaitForChild("Outfit"))
local V, C, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local map = Instance.new("Folder", workspace)
map.Name = "Yatra"
local wood, stone, gold = rgb(111,70,45), rgb(112,121,124), rgb(255,171,55)
local function block(name,size,cf,color,material)
    local p = Instance.new("Part")
    p.Name, p.Anchored, p.Size, p.CFrame = name,true,size,cf
    p.Color, p.Material = color, material or Enum.Material.Slate
    p.Parent = map
    return p
end
local function beam(a,b,width,height,color,material)
    return block("Span",V(width,height,(b-a).Magnitude+.4),CFrame.lookAt((a+b)/2,b),color,material)
end
local stops={0,24,48,72,96,120,144}
local names={"Gaurikund","Jungle Chatti","Bheembali","Rambara","Linchauli","Base Camp","Kedarnath"}
local N=144
local studio=game:GetService("RunService"):IsStudio()
local random=Random.new()
local points = {}
local rng = Random.new(42)
local terrain=workspace.Terrain
local light=game:GetService("Lighting")
light.ClockTime=7.4
light.Brightness=2.3
light.OutdoorAmbient=rgb(133,151,164)
local mist=light:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
mist.Density=.12
mist.Haze=.25
mist.Color=rgb(204,221,232)
mist.Decay=rgb(114,136,164)
mist.Parent=light
light.GlobalShadows=true
local function house(pos,side,tint,i)
    local high=i>=119
    local mat=Enum.Material
    -- The food stalls occupy the outer edge of the lane on the right.
    local recessed=side==1 and (i==48 or i==120)
    if recessed then pos=pos+V(5.5,0,0) end
    if high then tint=side==1 and rgb(66,84,105) or rgb(153,79,43) end
    local function part(n,x,y,z,w,h,d,color,mat)
        return block(n,V(w,h,d),C(pos+V(x*side,y,z)),color,mat)
    end
    local function trim(...)
        local p=part(...)
        p.CanCollide,p.CanTouch,p.CanQuery=false,false,false
        return p
    end
    part("Stone footings",0,-6,0,18,12,23,stone)
    part("Porch foundation",recessed and -11.9 or -11,-3.35,0,recessed and 9 or 6,6,21,stone,mat.Cobblestone)
    require(script.Parent:WaitForChild("TrailVillages")).gable(map,C(pos+V(0,12,0)),16,21,3.81,wood)
    trim("Attic surround",-8.11,13.45,0,.26,1.94,4.51,tint,mat.Wood)
    trim("Attic light",-8.29,13.45,0,.14,1.46,3.92,rgb(91,118,131),mat.Glass)
    trim("Attic mullion",-8.41,13.45,0,.15,1.52,.23,wood,mat.Wood)
    trim("Timber belt",0,11.68,0,16.5,.63,21.55,wood,mat.Wood)
    trim("Back shutters",8.12,6,-2,.35,4.1,6.7,tint,mat.WoodPlanks)
    trim("Shutter strap",8.34,5.12,-2,.14,.29,6.9,wood,mat.Metal)
    trim("Painted door crown",-8.66,8.67,0,.52,.51,5.1,tint,mat.Wood)
    part("Masonry",0,1.4,0,16.4,2.8,21.4,stone,Enum.Material.Cobblestone)
    local finish=high and rgb(165,157,144) or (i==47 and rgb(228,207,171) or rgb(198,175,143))
    part("Plaster",0,6,0,16,12,21,finish,high and mat.Cobblestone or mat.Plaster)
    part("Door",-8.22,4,0,.4,8,4,wood)
    part("Threshold",-9.02,.3,0,2.2,.56,5.4,stone,Enum.Material.Cobblestone)
    part("Lintel",-8.7,8.15,0,.68,.52,5.6,wood)
    part("Veranda",-9.99,9.12,0,4.42,.29,20.8,tint,Enum.Material.Metal)
    part("Veranda fascia",-12.21,8.88,0,.17,.48,20.9,wood)
    part("Brass pull",-8.48,3.8,1.42,.16,.92,.17,gold,Enum.Material.Metal)
    part("Ridge flashing",0,16,0,20.4,.32,.69,tint,Enum.Material.Metal)
    part("Chimney",3,15.1,4,1.55,6,1.55,stone,Enum.Material.Brick)
    game:GetService("CollectionService"):AddTag(part("Chimney cap",3,18.16,4,2,.24,2,stone),"YatraFlue")
    for x=-8,8,4 do trim("Exposed rafter",x,12,0,.28,.33,24.2,wood,mat.Wood) end
    for _,j in ipairs({-1,1}) do
        local roof=part("Tin roof",0,14,6*j,20,.65,13,tint,Enum.Material.Metal)
        roof.CFrame=roof.CFrame*CFrame.Angles(j*.31,0,0)
        trim("Timber corner",-8.07,6,j*10.37,.36,12,.42,wood,mat.Wood)
        trim("Side shutters",1,6.8,j*10.57,5.8,4.79,.31,tint,mat.WoodPlanks)
        trim("Side window",1,6.8,j*10.79,3.84,4.03,.14,rgb(91,116,121),mat.Glass)
        trim("Side muntin",1,6.8,j*10.91,.21,4.07,.15,wood,mat.Wood)
        if high then
            trim("Snow guard",0,13.31,j*9.53,19.91,.34,.33,rgb(163,165,161),mat.Metal)
        else
            trim("Porch trim",-12.32,8.91,j*6,.16,.21,7.82,gold,mat.Wood)
        end
        part("Porch post",-11.4,4.42,j*8.9,.44,8.9,.44,wood)
        part("Carved foot",-11.4,.8,j*8.9,.76,2.32,.76,stone)
        part("Sill",-8.52,3.67,j*6,.81,.27,5.4,wood)
        part("Transom",-8.6,6,j*6,.2,.22,4,wood)
        part("Shutters",-8,6,j*6,.5,5,5,tint)
        game:GetService("CollectionService"):AddTag(part("Light",-8.3,6,j*6,.3,3.8,3.8,rgb(90,124,134),Enum.Material.Glass),"YatraWindow")
        part("Frame",-8.6,6,j*6,.2,4,.3,wood)
    end
end
local M=Enum.Material
local rot=CFrame.Angles
local rand=function(a,b) return rng:NextNumber(a,b) end
local function oval(name,cf,x,y,z,col,mat)
    local p=block(name,V(x,y,z),cf,col,mat)
    p.Shape=Enum.PartType.Ball
    p.CanCollide=false
    return p
end
local Summit=require(script.Parent:WaitForChild("Summit"))
local opening,surface,valley,status,rises,bends=require(script.Parent:WaitForChild("Relief"))(map,terrain,N,points,bake=="Cota-2")
local summitY,summitNorth=Dome.sample(Dome.camps[8])
local crownX,crownZ=Dome.offset(Dome.camps[8],summitNorth)
workspace:SetAttribute("DomeCrown",points[N]+V(crownX,summitY,crownZ))
workspace:SetAttribute("TempleCourt",points[N])
local function cedar(pos,scale)
    local f=C(pos)*rot(0,rand(0,6),rand(-.055,.055))
    local trunk=block("Deodar",V(24,1.35,1.35)*scale,f*C(0,11*scale,0)*rot(0,0,math.pi/2),rgb(79,57,43),M.Wood)
    trunk.Shape=Enum.PartType.Cylinder
    local carrier=block("Cedar canopy",V(.2,.2,.2),f,rgb(55,90,58))
    carrier.Transparency=1
    carrier.CanCollide=false
    carrier.CanTouch=false
    carrier.CanQuery=false
    carrier:SetAttribute("PineScale",scale*.81)
    local tint=rand(-9,10)
    local spread=rand(.64,1.21)
    carrier:SetAttribute("Spread",spread)
    carrier:SetAttribute("Needles",rgb(218+tint*3,235+tint,223-tint*2))
    for level=0,5,2 do
        local length=(9-level*1.32)*scale
        local count=3
        for j=1,count do
            local r=length*spread*rand(.72,1.13)
            local branch=Instance.new("WedgePart")
            branch.Name="Fir spray"
            branch.Anchored=true
            branch.CanCollide=false
            branch.CanQuery=false
            branch.CanTouch=false
            branch.Material=M.Grass
            branch.Color=rgb(23+level*3+tint,60+level*6+tint,46+level*5+tint)
            branch.Size=V(r*.8,scale*7.3,r)
            branch.CFrame=f*rot(0,j*6.283/count+level*1.7+rand(-.12,.12),0)
                *C(0,(6+level*3.4+rand(-.52,.52))*scale,-r*.42)*rot(-.22,0,rand(-.16,.16))
            branch.Parent=carrier
        end
    end
    game:GetService("CollectionService"):AddTag(carrier,"YatraCedar")
end
local function path()
    for i=1,N do
        local a,b=points[i-1],points[i]
        local axis=V(b.X-a.X,0,b.Z-a.Z)
        local len=axis.Magnitude
        local yaw=CFrame.lookAt(Vector3.zero,axis)
        if i<=24 then
            opening.trail(i,a,b,rises[i])
        elseif i<=30 then
            for j=1,15 do
                local p=a:Lerp(b,(j-.5)/15)
                block("Bridge plank",V(12,.7,2.36),C(p-V(0,.35,0)),rgb(122+j%4*7,86,54),M.WoodPlanks)
            end
            for _,s in ipairs({-1,1}) do
                for h=1,4,3 do
                    local d=V(s*5.3,h,0)
                    beam(a+d,b+d,.36,.36,wood,M.Wood)
                end
            end
        else
            local steps=math.max(6,math.ceil(rises[i]/.65))
            -- A continuous subgrade supports the edges between the steps
            -- and the lower terrain even on steep traverses.
            local grade=CFrame.lookAt((a+b)/2,b)
            block("Trail bed",V(17.5,7.6,(b-a).Magnitude+.5),grade*C(0,-4.24,0),stone,M.Cobblestone)
            local high=i>=106
            local scenic=(i>=53 and i<=59) or (i>=84 and i<=89) or (i>=111 and i<=116)
            -- Sheltered rest ledges on the inside of three river overlooks.
            if i==55 or i==86 or i==113 then
                local frame=C(a:Lerp(b,.5))*yaw*C(-5.1,0,0)
                local seat=Instance.new("Seat")
                seat.Anchored=true
                seat.Name="Valley rest"
                seat.Material=M.WoodPlanks
                seat.Color=wood
                seat.Size=V(4.5,.48,2)
                seat.CFrame=frame*C(0,1.55,0)*rot(0,-math.pi/2,0)
                seat.Parent=map
                for _,side in ipairs({-1,1}) do
                    block("Bench leg",V(1.6,3,.37),frame*C(0,-.17,side*1.68),stone,M.Slate)
                    block("Awning post",V(.28,10,.28),frame*C(-1.42,3.55,side*2.32),wood,M.Wood)
                end
                block("Timber backrest",V(.24,1.6,4.7),frame*C(-1.18,2.41,0),wood,M.WoodPlanks)
                block("Canvas shade",V(5.2,.22,6.4),frame*C(0,8.32,0)*rot(0,0,-.14),rgb(156,75,48),M.Fabric).CanCollide=false
            end
            if scenic then
                local edge=V(36,0,b.X-a.X).Unit*(-7.6)
                local start,finish=a+edge,b+edge
                for k=0,3 do
                    local q=start:Lerp(finish,k/4)
                    block("Lookout post",V(.42,5.3,.42),C(q+V(0,1.19,0)),wood,M.Wood)
                end
                for _,h in ipairs({1.4,3.37}) do
                    local lift=V(0,h,0)
                    beam(start+lift,finish+lift,.19,.21,stone,M.Metal)
                end
            end
            for j=1,steps do
                local p=a:Lerp(b,(j-.5)/steps)
                local f=C(p)*yaw
                local tone=rng:NextInteger(115,147)
                local width=rand(13,15)
                local depth=len/steps+((j==1 or j==steps) and 2.3 or 0)
                if rises[i]==0 then depth=len/steps end
                if i==N then
                    local trim=math.clamp(points[N].Z+14-p.Z+depth*.5,0,depth)
                    depth=depth-trim
                    f=f*C(0,0,trim*.5)
                end
                local snow=high and i%24>2 and i%24<22 and (i+j)%7~=0
                if depth>0 then block("Flagstone",V(width,7,depth),f*C(0,-3.5+(i%2)*.075,0),
                    snow and rgb(tone+71,tone+79,tone+84) or rgb(tone+9,tone+4,tone-4),snow and M.Snow or M.Slate) end
                if not scenic and i<=N-3 and i%12~=0 and i%12~=1 then
                    local wall=i%7<4 and i<110
                    local s=wall and 1 or -1
                    local h=wall and rand(3.8,5.4) or rand(.5,1.1)
                    block("Dry stone",V(1.8,h+4,depth),f*C(s*8,h*.5-2,0),rgb(tone-28,tone-26,tone-21),M.Cobblestone)
                    if wall then
                        block("Cap",V(2.1,.5,depth),f*C(s*8,h,0),stone,M.Slate)
                    end
                end
            end
            if i<140 and i%24>2 and i%24<22 then
                for _,s in ipairs({-1,1}) do
                    local q=a:Lerp(b,rand(.12,.88))
                    local x,z=q.X+s*rand(29,65),q.Z
                    local ground,_,water=surface(x,z)
                    -- Moist hollows hold families of mixed-age trees separated by open scree.
                    local density=.53+.64*math.noise(x/180,z/265,4.19)-.25*math.clamp((ground-370)/230,0,1)
                    if i<101 and rand(0,1)<density*math.clamp((101-i)/27,0,1) then
                        local aspect=rand(.7,1.32)
                        for j=0,rng:NextInteger(2,5) do
                            local angle=2.4*j+i
                            local tx=x+s*(12+math.cos(angle)*j*6)
                            local tz=z+math.sin(angle)*j*6
                            local h,m,w=surface(tx,tz)
                            local k=math.clamp(math.floor(-tz/36+.5),0,N)
                            if not w and m~=M.Snow and math.abs(tx-points[k].X)>25
                                and math.abs(surface(tx+4,tz)-h)<5 then
                                cedar(V(tx,h-1.5,tz),aspect*(j==0 and 1.38 or rand(.44,1.08)))
                            end
                        end
                    end
                    -- Fractured ledges are confined to steep, dry strata.
                    local grade=(surface(x+6,z)-surface(x-6,z))/12
                    if not water and math.abs(grade)>.75 then
                        local r=rand(3,8)
                        local f=C(x,ground-r*.29,z)*rot(.12,.14,math.atan(grade)*.67)
                        local slab=block("Striated slab",V(r*1.92,r*.78,r*1.21),f,stone,M.Slate)
                        slab.CanCollide=false
                        slab.CanTouch=false
                        slab.CanQuery=false
                    end
                end
            end
        end
    end
end
path()
for _,i in ipairs({47,48,119,120}) do
    block("Village terrace",V(33,8,35.98),C(points[i]-V(0,4.34,0)),stone,M.Cobblestone)
    for _,s in ipairs({-1,1}) do
        house(points[i]+V(s*24,0,0),s,s==1 and rgb(37,91,95) or rgb(142,57,41),i)
    end
end
-- Cables hang between two pairs of pylons.
for _,side in ipairs({-1,1}) do
    local prev
    for j=0,24 do
        local t=j/4
        local n=math.min(29,24+math.floor(t))
        local foot=points[n]:Lerp(points[n+1],24+t-n)+V(side*5.3,0,0)
        local top=foot+V(0,7+16*((t-3)/3)^2,0)
        local w=(j==0 or j==24) and 1.2 or .17
        beam(foot,top,w,w,stone,Enum.Material.Metal)
        if prev then beam(prev,top,.45,.45,wood) end
        prev=top
    end
end
-- Stone abutments support the two deck ends. Sloped braces, iron caps
-- and retaining courses stay outside the clear width between the rails.
for _,i in ipairs({24,30}) do
    local a=points[i]
    local toward=i==24 and 1 or -1
    block("Bridge sill",V(13.4,8,3.4),C(a-V(0,4.44,0)),stone,M.Cobblestone)
    for _,s in ipairs({-1,1}) do
        local pier=a+V(6.8*s,0,0)
        for j=0,3 do
            block("Schist pier",V(2.6+j*.67,3.3,5.6+j*1.9),C(pier-V(0,1.9+3.22*j,0)),rgb(95+j*4,102+j*4,103+j*4),M.Slate)
        end
        beam(pier+V(0,-6,0),pier+V(0,-.84,-toward*10),.68,.88,wood)
        beam(pier+V(-s*1.5,21,0),pier+V(s*4,1,toward*14),.29,.29,stone,M.Metal)
        for _,h in ipairs({4,17,22}) do
            block("Pylon collar",V(1.45,.52,1.45),C(a+V(5.3*s,h,0)),rgb(69,76,73),M.Metal)
        end
    end
end
local figures=require(game:GetService("ReplicatedStorage"):WaitForChild("Figures"))
for _,i in ipairs({0,24,48,72,96,120}) do
    local ground=i==0 and 0 or (i==24 and -.14 or -.18)
    figures.mule(map,points[i]+V(-11,ground,7),1.08,rgb(119,85,63),rgb(170,48,36))
    figures.mule(map,points[i]+V(11,ground,8),-.8,rgb(147,136,120),rgb(26,105,113))
end
-- Send just the route spine. Travelers use the same clock on all clients.
local spine=Instance.new("Folder")
spine.Name="YatraSpine"
for i=0,N do
    spine:SetAttribute("P"..i,points[i])
    local x,y,w=opening.river(i)
    spine:SetAttribute("R"..i,V(x,y,w))
end
-- Sparse survey for grounded off-trail detail, including the upper pitches.
for i=0,99 do
    local d=41+50*i
    local h,n=Dome.sample(d)
    local x,z=Dome.offset(d,n)
    spine:SetAttribute("A"..i,points[N]+V(x,h,z))
end
spine.Parent=game:GetService("ReplicatedStorage")
local forecast=Climate.new(os.clock(),random)
workspace:SetAttribute("Sky","Clear")
for k=1,#stops-1 do
    local i=stops[k]
    local a=points[i]
    if i>0 then block("Stop",V(30,7,22),C(a-V(0,3.68,0)),stone) end
    for _,x in ipairs({-9,9}) do
        block("Marker",V(1,13,1),C(a+V(x,6,-8)),wood)
    end
    local sign=block("Sign",V(20,3,1),C(a+V(0,12,-8)),rgb(21,55,58))
    local gui=Instance.new("SurfaceGui",sign)
    gui.Face=Enum.NormalId.Back
    local title=Instance.new("TextLabel",gui)
    title.Size=UDim2.fromScale(1,1)
    title.BackgroundTransparency=1
    title.TextColor3=gold
    gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize
    gui.CanvasSize=Vector2.new(800,120)
    title.TextScaled=true
    title.Font=Enum.Font.GothamBold
    title.Text=names[k]
end
local shops={}
for k,item in ipairs({"Chai","Paratha","Water","Maggi","Hot soup","Biscuits"}) do
    local pos=points[stops[k]]+V(13,0,k==1 and 10 or 0)
    local counter
    if k<=2 then
        counter=opening.stall(pos,item,true)
    else
        counter=block(item,V(4,3,12),C(pos+V(0,1.5,0)),wood,M.WoodPlanks)
        for _,z in ipairs({-5,5}) do
            block("Post",V(.6,9,.6),C(pos+V(1,4,z)),wood)
        end
        for j=-3,3 do
            block("Canvas",V(9,.45,2),C(pos+V(0,8,j*2))*rot(0,0,.12),j%2==0 and rgb(192,71,38) or rgb(242,218,163),M.Fabric)
        end
    end
    local prompt=Instance.new("ProximityPrompt",counter)
    prompt.ObjectText=item.." stall"
    prompt.ActionText="Free "..item.."  •  Restore stamina"
    prompt.RequiresLineOfSight=false
    shops[prompt]=counter
end
-- The extra stands sit on level benches outside the main pedestrian lane.
for _,stop in ipairs({{0,26,31,"Gola"},{0,26,89,"Chai"},{48,12,-15,"Chai"},
    {72,12,-15,"Gola"},{96,12,-15,"Chai"},{120,12,-15,"Chai"},{144,19,16,"Chai"}}) do
    local q=points[stop[1]]+V(stop[2],0,stop[3])
    block("Dry stone footing",V(7,6,12),C(q-V(0,3.1,0)),stone,M.Cobblestone)
    local counter=opening.stall(q,stop[4],true)
    local prompt=Instance.new("ProximityPrompt",counter)
    prompt.ObjectText=stop[4]=="Chai" and "गरम चाय • Chai" or "बर्फ़ गोला • Gola"
    prompt.ActionText="Take a free break"
    prompt.RequiresLineOfSight=false
    prompt.MaxActivationDistance=8
    shops[prompt]=counter
end
shops[opening.teaPrompt]=opening.teaCounter
local gola=opening.stall(points[0]+V(13,0,-17),"Gola",true)
local golaPrompt=Instance.new("ProximityPrompt",gola)
golaPrompt.ObjectText="Gaurikund • Ice gola"
golaPrompt.ActionText="Free gola"
golaPrompt.RequiresLineOfSight=false
golaPrompt.MaxActivationDistance=7
shops[golaPrompt]=gola
local finish=Summit.build(map,points[N],surface)
-- Timber desk and a pinned letter at the two story interactions.
block("Stamp desk",V(3.4,2.96,1.8),C(points[24]+V(-7,1.5,-3)),wood,M.WoodPlanks)
block("Passport",V(1.2,.16,.92),C(points[24]+V(-7,3.05,-3)),gold,M.Fabric)
block("Dadaji's note",V(.1,1.54,1.27),C(points[12]+V(21.81,3,6.5)),rgb(244,211,146),M.Sandstone)
local spawnPad=Instance.new("SpawnLocation")
spawnPad.Size=V(10,1,10)
spawnPad.Anchored=true
spawnPad.Position=points[0]+V(0,0,124)
spawnPad.Neutral=true
spawnPad.Parent=map
spawnPad.Transparency=1
spawnPad.CanCollide=false
spawnPad.Duration=0
local again=Instance.new("ProximityPrompt",finish)
again.ActionText="Trek again"
again.HoldDuration=1
if not bake then
    task.spawn(function()
        local ok,reason=pcall(valley)
        if not ok then
            status.failed=true
            warn("[Yatra Cota-3] Terrain generation failed",reason)
        end
    end)
else
    status.refreshCrown()
    status.built=6000
    status.summitReady=true
    for i=1,8 do status.landings[i]=true end
    print("[Yatra "..bake.."] Prebuilt terrain. Summit tiles refreshed.")
end
task.defer(opening.scenery,surface)
local kit=Instance.new("RemoteEvent")
kit.Name="YatraBag"
kit.Parent=game:GetService("ReplicatedStorage")
local commerce=require(script.Parent:WaitForChild("Commerce")).new(kit)
local states={}
print("[Yatra F] Trail traffic, bells and expedition systems ready")
local function reset(p,char)
    if not char then return end
    local root=char:WaitForChild("HumanoidRootPart",10)
    local s=states[p]
    if root and s and char==p.Character then
        if s.fall then Trek.rescue(s) end -- manual character reset during descent
        s.fall,s.footing=nil,nil
        p:SetAttribute("FallUntil",nil)
        p:SetAttribute("RecoveryState",nil)
        s.support=nil
        s.tether=nil
        s.windReady,s.ridgeEntry,s.clipPoint=nil,nil,nil
        s.page=nil
        if s.loadingDome then s.loadingDome=nil root.Anchored=false p:SetAttribute("MountainLoading",false) end
        Climb.release(s,root)
        if s.desk then s.desk=nil kit:FireClient(p,"KitResult","",true) end
        local spawn=points[stops[s.k]]
        if s.k==1 and (not s.registered or s.preview) then spawn=spawn+V(0,0,124) end
        if s.lake>0 then
            local a,b,c=Dome.spawn(s)
            local dx,dz=Dome.offset(-a,-c)
            spawn=points[N]+V(dx,b,dz)
            s.nextMark,s.passed=nil,nil
            Dome.refill(s)
        elseif s.branch>0 then
            spawn=points[N]+V(Routes.spawn(s.branch))
            s.ridgeStep=nil
        end
        s.leg=nil
        s.gap=0
        s.bridgeAt,s.bridgeSlip=nil,nil
        if s.lake>0 then
            local stage=s.lakeStage
            local required=Dome.camps[stage]+40
            local function ready() return status.built>=required or status.landings[stage] end
            if not ready() or workspace.StreamingEnabled then
                local pending={}
                s.loadingDome=pending
                root.Anchored=true
                p:SetAttribute("MountainLoading",true)
                local function current()
                    return s.loadingDome==pending and p.Parent and p.Character==char and states[p]==s
                end
                task.spawn(function()
                    while current() and not ready() and not status.failed do task.wait(.1) end
                    if current() and not ready() then
                        s.loadingDome=nil
                        root.Anchored=false
                        p:SetAttribute("MountainLoading",false)
                        Dome.clear(s)
                        reset(p,char)
                        p:SetAttribute("Notice","Terrain unavailable • Returned to the trail")
                        return
                    end
                    if not current() then return end
                    if workspace.StreamingEnabled then
                        pcall(function() p:RequestStreamAroundAsync(spawn,3) end)
                    end
                    if not current() then return end
                    s.loadingDome=nil
                    p:SetAttribute("MountainLoading",false)
                    if not root.Parent then return end
                    char:PivotTo(C(spawn+V(0,5,0)))
                    root.AssemblyLinearVelocity=V(0,0,0)
                    root.Anchored=false
                    s.run=false
                    s.energy=100
                    outfit(char,s)
                end)
                if s.shop then kit:FireClient(p,"Closed") end
                s.shop,s.peak=nil,nil
                return
            end
        end
        char:PivotTo(C(spawn+V(0,5,0)))
        root.AssemblyLinearVelocity=V(0,0,0)
        s.run=false
        if s.shop then kit:FireClient(p,"Closed") end
        s.shop=nil
        s.peak=nil
        s.energy=100
        outfit(char,s)
    end
end
local sessions=Sessions.start(states,reset)
again.Triggered:Connect(function(p)
    local s=states[p]
    local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    if root and s and not s.fall and s.k==#stops and (root.Position-finish.Position).Magnitude<12 then
        sessions.restart(p)
        p:SetAttribute("Notice","")
        reset(p,p.Character)
    end
end)
remote.OnServerEvent:Connect(function(p)
    local s=states[p]
    if s and not s.fall and os.clock()-s.last>.15 then
        s.last=os.clock()
        if s.rope then
            if s.rope.axe then Climb.plant(s) return end
            if s.rope.paused and s.energy<12 then return end
            s.rope.paused=not s.rope.paused
        else s.run=not s.run and s.energy>=10 end
    end
end)
local function notice(p,msg)
    p:SetAttribute("Notice",msg)
    task.delay(4,function()
        if p.Parent and p:GetAttribute("Notice")==msg then p:SetAttribute("Notice","") end
    end)
end
-- Bind server actions to world positions. No client can request a stamp, a
-- repair or new inventory through the equipment remote.
local function commit(p,s)
    local old=s.album
    Progress.record(s)
    if s.gear and p.Character and ((old<3 and s.album>=3) or (old<7 and s.album>=7)) then
        outfit(p.Character,s)
    end
    sessions.changed(p)
end
local party=require(script.Parent:WaitForChild("Party")).start(states,commit)
local function rescue(p,s,char)
    if s.shop then kit:FireClient(p,"Closed") end
    s.quest=nil
    s.due=os.clock()+40
    s.crossing=nil
    Trek.rescue(s)
    reset(p,char)
    notice(p,"You collapsed and were rescued • Free return to "..(s.lake>0 and "Kedar Dome" or s.branch>0 and "Bhairavnath trail" or names[s.k]))
end
-- Keep only grounded route samples. Never take a position or stage from the client.
local function remember(s,root,hum,relative,u,foot,clock)
    if not s.registered or s.rope or s.hp<15 or hum.FloorMaterial==M.Air
        or hum.FloorMaterial==M.Water or math.abs(root.AssemblyLinearVelocity.Y)>6
        or clock<(s.sampleAfter or 0) then return end
    s.sampleAfter=clock+.45
    local pos=root.Position
    if s.lake>0 then
        local d=-relative.X
        local h,n=Dome.sample(d)
        if math.abs(relative.Y-h)>7 or math.abs(relative.Z+n)>6 or Dome.ice(d)
            or math.abs(d-1536)<36 or math.abs(d-3496)<24 or math.abs(d-4106)<24 then return end
    elseif s.branch>0 then
        local h,z=Routes.sample(relative.X)
        if math.abs(relative.Y-h)>7 or math.abs(relative.Z-z)>6 then return end
    elseif math.abs(pos.X-foot.X)>6 or math.abs(pos.Y-foot.Y)>7
        or u<(s.k-1)*24 or u>s.k*24 or (u>15 and u<19) or (u>24 and u<30) then return end
    s.footing={pos=pos,k=s.k,stage=s.lakeStage,branch=s.branch,down=s.down,time=clock}
end
local function supportAt(char,pos,depth)
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances={char}
    params.RespectCanCollide=true
    return workspace:Raycast(pos+V(0,1,0),V(0,-(depth or 14),0),params)
end
local function collapse(p,s,char,root,crevasse)
    if s.fall then return end
    local f=s.footing
    if f and (f.k~=s.k or f.stage~=s.lakeStage or f.branch~=s.branch or f.down~=s.down
        or os.clock()-f.time>35 or (root.Position-f.pos).Magnitude>120) then f=nil end
    local humanoid=char:FindFirstChildOfClass("Humanoid")
    if humanoid then humanoid.Sit=false end
    local hit=f and supportAt(char,f.pos)
    local safe=hit and hit.Normal.Y>.64 and hit.Material~=M.Water and hit.Position+V(0,4,0)
    if safe and not studio and (safe-root.Position).Magnitude<5 then safe=nil end
    -- Freeze game health immediately. The avatar remains intact until the
    -- player picks a spawn, so Roblox cannot auto-respawn mid-descent.
    s.hp,s.peak=0,nil
    p:SetAttribute("Health",0)
    p:SetAttribute("GustDirection",0)
    p:SetAttribute("RidgeStorm",nil)
    local fall={safe=safe,char=char,token=game:GetService("HttpService"):GenerateGUID(false)}
    s.fall,s.footing,s.run,s.tether=fall,nil,false,nil
    Climb.release(s,root)
    root.Anchored=true
    root.AssemblyLinearVelocity=V(0,0,0)
    root.AssemblyAngularVelocity=V(0,0,0)
    -- Trace to the real bed or waterline. Never animate below the engine's
    -- destroy plane, even on an unloaded edge with no terrain beneath it.
    local depth=math.clamp(root.Position.Y-workspace.FallenPartsDestroyHeight-12,0,512)
    local ground=depth>0 and supportAt(char,root.Position,depth) or nil
    local wet=ground and ground.Material==M.Water
    local drop=ground and ground.Distance-(wet and 1.25 or 2.5) or 80
    drop=math.clamp(drop,0,depth)
    local duration=math.clamp(.82+math.sqrt(drop/52),.82,3.8)
    p:SetAttribute("FallDuration",duration)
    p:SetAttribute("FallSurface",wet and "Water" or crevasse and "Ice" or "Ground")
    p:SetAttribute("FallUntil",workspace:GetServerTimeNow()+duration)
    local target=(root.CFrame-V(0,drop,0))*rot(-1.36,.24,.38)
    local motion=TweenInfo.new(duration,Enum.EasingStyle.Quad,Enum.EasingDirection.In)
    game:GetService("TweenService"):Create(root,motion,{CFrame=target}):Play()
    task.delay(duration+.46,function()
        if states[p]~=s or s.fall~=fall or p.Character~=char then return end
        fall.ready=true
        p:SetAttribute("RecoveryState",safe and "Choice" or "Camp")
    end)
end
local function recover(p,s,key)
    local f=s.fall
    local function valid() return states[p]==s and s.fall==f and f.char==p.Character and p.Parent end
    if not f.ready or f.busy or not valid() then return end
    local char=f.char
    local root=char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    if key=="FreeCamp" then
        s.fall=nil
        root.Anchored=false
        p:SetAttribute("FallUntil",nil)
        p:SetAttribute("RecoveryState",nil)
        rescue(p,s,char)
    elseif key=="UseRecovery" and f.safe and os.clock()>=(f.after or 0) then
        f.after=os.clock()+2
        local test=studio or (s.preview and Sessions.canTest(p))
        local balance=test and 1 or p:GetAttribute("RecoveryCredits")
        if not balance then return end
        if balance==0 then
            if not studio and not s.preview then commerce.promptRecovery(p,valid) end
            return
        end
        if s.preview and not test then return end
        f.busy=true
        p:SetAttribute("RecoveryState","Using")
        local ok=test or commerce.spendRecovery(p,f.token)
        if not valid() or not root.Parent then
            if ok and not test then commerce.restoreRecovery(p.UserId,f.token) end
            return
        end
        if not ok then
            f.busy=false
            p:SetAttribute("RecoveryState","Choice")
            notice(p,"Recovery unavailable. Try again or return free.")
            return
        end
        s.fall=nil
        Trek.rescue(s)
        if s.lake>0 then Dome.refill(s) end
        char:PivotTo(C(f.safe))
        root.AssemblyLinearVelocity=V(0,0,0)
        root.AssemblyAngularVelocity=V(0,0,0)
        root.Anchored=false
        p:SetAttribute("FallUntil",nil)
        p:SetAttribute("RecoveryState",nil)
        notice(p,"Back on safe ground")
    end
end
local function act(p,key,anchor,radius,choice)
    local s=states[p]
    local char=p.Character
    local root=char and char:FindFirstChild("HumanoidRootPart")
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    local now=os.clock()
    if not s or s.fall or s.loadingDome or not root or not hum or hum.Health<=0 or (s.nextAction or 0)>now then return end
    if anchor and not ((root.Position-anchor.Position).Magnitude<=radius) then return end
    s.nextAction=now+.36
    if s.rope and key~="ReturnToGate" then return end
    if s.preview and (key=="BuySupport" or key=="BuyPass" or key=="ReviewPass") then
        notice(p,"Purchases disabled in test preview. Resume to purchase.") return
    end
    if key=="Catalogue" then
        kit:FireClient(p,"Kits",{tiers=Dome.tiers,offers=commerce.kits(p,s),browse=true,
            poles=choice=="Danda",tab=choice=="Club",club=choice=="Club"})
        return
    end
    if key=="ClubTravel" then
        if not commerce.owns(p,s,10) or s.preview or s.lake~=0 or s.hp<=0 then return end
        if not s.registered or not s.gear or not s.stamped then notice(p,"Register, equip a kit and stamp Jungle Chatti first.") return end
        if now<(s.travelAt or 0) then notice(p,"Travel ready in "..math.ceil(s.travelAt-now).."s") return end
        if choice==16 then
            if s.k~=7 then notice(p,"Reach Kedarnath first to unlock Bhairavnath.") return end
            s.branch=3
        elseif choice==12 or choice==13 or choice==14 or choice==15 then
            local gate=choice-9
            if gate<s.k then notice(p,"Travel only moves forward on the trail.") return end
            s.k=gate
        else return end
        s.travelAt=now+30
        s.quest,s.crossing=nil,nil
        reset(p,char)
        commit(p,s)
        notice(p,"Club travel • "..(choice==16 and "Bhairavnath" or names[s.k]))
        return
    end
    if key=="ClubRestore" then
        if not commerce.owns(p,s,10) or not s.gear or s.hp<=0 then return end
        if now<(s.restoreAt or 0) then
            notice(p,"Full restore in "..math.ceil(s.restoreAt-now).."s")
            return
        end
        s.restoreAt=now+90
        Dome.refill(s)
        notice(p,"Summit Club • Vitals and torch restored")
        return
    end
    if key=="ReviewPass" then
        if type(choice)~="number" or choice%1~=0 or choice<2 or choice>10 then return end
        kit:FireClient(p,"CommerceNotice",commerce.promptKit(p,s,choice,function()
            return states[p]==s and p.Character==char and hum.Health>0 and not s.fall and not s.rope
        end))
        return
    end
    if key=="BuySupport" then
        local desk=s.support
        local function nearby()
            return desk and states[p]==s and s.support==desk and p.Character==char and hum.Health>0
                and desk.anchor.Parent and os.clock()<desk.expires and (root.Position-desk.anchor.Position).Magnitude<=7
        end
        if not nearby() or type(choice)~="number" or choice%1~=0 or choice<1 or choice>3 then return end
        kit:FireClient(p,"CommerceNotice",commerce.promptSupport(p,choice,nearby))
        return
    end
    if key=="PackTint" or key=="PoleTint" then
        if not Progress.finishStyle(s,key,choice) then
            notice(p,"Equip a trek kit in the valley and collect the required stamps.")
            return
        end
        outfit(char,s)
        commit(p,s)
        notice(p,"Trail finish equipped")
        return
    end
    if key=="TrailTea" or key=="TrailGuide" then
        if not anchor or not anchor.Parent or s.lake~=0 or s.branch~=0 then return end
        if (s.visitorUntil or 0)>now then notice(p,"Safe travels! Come back in a minute.") return end
        s.visitorUntil=now+60
        if key=="TrailTea" then
            s.warmth=math.min(100,s.warmth+18)
            notice(p,"Meera • Hot ginger tea for the climb. +18 warmth")
        else
            s.energy=math.min(100,s.energy+20)
            notice(p,"Dev • Walk to save stamina. Rest by the fire. +20 stamina")
        end
        return
    end
    if key=="Pole" then
        if not s.gear or s.lake~=0 then notice(p,"Use your trek kit on the valley trail.") return end
        if choice~=0 and choice~=8 and choice~=10 then return end
        if choice~=0 and not commerce.owns(p,s,choice) then notice(p,"Unlock this style at the kit desk.") return end
        s.lookChoice,s.look,s.danda=choice,choice,true
        outfit(char,s)
        commit(p,s)
        return
    end
    if key=="ChooseSuit" or key=="BuyPass" or key=="UnlockCoins" then
        local desk=s.desk
        if not desk or not desk.anchor.Parent or now>desk.expires or (not desk.home and s.lake~=1)
            or not ((root.Position-desk.anchor.Position).Magnitude<=10) then kit:FireClient(p,"KitResult","Return to the counter.",true) return end
        if type(choice)~="number" or not (choice>=1 and choice<=10 and choice%1==0) then return end
        local function nearby()
            return states[p]==s and s.desk==desk and p.Character==char and hum.Health>0 and not s.rope
                and desk.anchor.Parent and os.clock()<desk.expires and (root.Position-desk.anchor.Position).Magnitude<=10
        end
        if key=="BuyPass" then
            if choice>1 then kit:FireClient(p,"CommerceNotice",commerce.promptKit(p,s,choice,nearby)) end
            return
        end
        local verified=commerce.verify(p,s,choice)
        if not nearby() then return end
        if key=="UnlockCoins" then
            if verified~=false or commerce.owns(p,s,choice) or s.passStyle==choice then
                kit:FireClient(p,"CommerceNotice","Check ownership before spending coins.")
                return
            end
            local msg,ok=commerce.unlock(s,choice)
            if ok then
                commit(p,s)
                kit:FireClient(p,"Kits",{tiers=Dome.tiers,offers=commerce.kits(p,s),tab=choice>6})
            end
            kit:FireClient(p,"CommerceNotice",msg)
            return
        end
        if choice>6 then
            if not verified or not s.gear then
                kit:FireClient(p,"CommerceNotice",verified and "Equip the free Basic kit first." or "Ownership not verified.")
                return
            end
            s.lookChoice=s.lookChoice==choice and 0 or choice
            s.look=s.lookChoice
            if s.look==8 or s.look==10 then s.danda=true end
            p:SetAttribute("VIPCamp",s.look==10)
            outfit(char,s)
            commit(p,s)
            s.desk=nil
            kit:FireClient(p,"KitResult","Style updated",true)
            return
        end
        local message,ok=Dome.equip(s,choice,verified)
        if ok then
            -- Every successful kit selection readies the pole, even after stowing it.
            -- Outfit keeps the ice axe in hand during the Dome expedition.
            s.danda=true
            if s.lake==0 then message=Dome.tiers[choice].name.." kit equipped • Danda in hand" end
            s.desk=nil
            commit(p,s)
            outfit(char,s)
        end
        kit:FireClient(p,"KitResult",message,ok)
        notice(p,message)
        return
    end
    if anchor then
        if key=="Support" then
            s.desk,s.shop=nil,nil
            s.support={anchor=anchor,expires=now+45}
            kit:FireClient(p,"Support",commerce.support())
            return
        end
        if key=="Tether" then
            if s.lake~=1 then return end
            s.tether=not s.tether
            s.clipPoint=s.tether and anchor.Position or nil
            notice(p,s.tether and "Safety line clipped • Protected from gusts" or "Line released")
            return
        end
        if key=="Outfitters" or key=="Gear" then
            if key=="Gear" and not s.registered then notice(p,"Register first at the passport desk.") return end
            if key=="Outfitters" and s.lake==0 then return end
            s.shop=nil
            s.desk={home=key=="Gear",anchor=anchor,expires=45+now}
            s.support=nil
            kit:FireClient(p,"Kits",{tiers=Dome.tiers,offers=commerce.kits(p,s)})
            return
        end
        local oldGuide=s.guide
        local msg,dirty,event=Climb.action(s,key,root)
        if not msg then msg,dirty,event=Field.act(s,key) end
        if msg then
            if s.guide~=oldGuide then
                if key=="Signal" then p:SetAttribute("BeaconStrike",os.clock()) end
                party.mission(p,"guide",oldGuide,function(b) Field.act(b,key) end)
            end
            if event=="return" then
                Dome.clear(s)
                reset(p,char)
            elseif event then
                if event=="PhotoDome" then
                    if Progress.expedition(s,4,os.time()) then msg="Weekly ascent complete • +250 bonus coins • Descend on the line" end
                    if dirty then outfit(char,s) end
                    local pos=root.Position
                    root.CFrame=CFrame.lookAt(pos,V(points[N].X,pos.Y,points[N].Z))
                    p:SetAttribute("SummitView",os.clock())
                    kit:FireAllClients("SummitNews",p.UserId,p.DisplayName)
                end
                kit:FireClient(p,"Postcard",event)
            end
            if dirty or key=="Charge" or key=="LakeFire" then commit(p,s) end
            notice(p,msg)
            return
        end
    end
    if key=="Torch" and not s.light and s.charge<=0 then
        notice(p,"Torch empty • Rest at a gate or use a campfire")
        return
    end
    if key=="ReturnToGate" then
        if now<(s.nextReturn or 0) then return end
        s.nextReturn=now+8
        s.quest=nil
        s.crossing=nil
        reset(p,char)
        notice(p,"Back at your last checkpoint • Free")
        return
    elseif key=="Spin" then
        local won,payout=Progress.spin(s,os.time())
        if won then
            p:SetAttribute("SpinReady",false)
            p:SetAttribute("SpinResult",s.spinDay*10+s.spinSlot)
            commit(p,s)
            notice(p,"Trail spin • +"..payout.." coins")
        end
        return
    elseif key=="Daily" then
        local hadPin=s.winterPin==1
        local received,amount=Progress.daily(s,os.time())
        if received then
            commit(p,s)
            if not hadPin and s.winterPin==1 then
                outfit(char,s)
                notice(p,"Winter star pin unlocked • +"..amount.." coins")
            else notice(p,"Daily gift • +"..amount.." coins") end
        else notice(p,"Today’s gift is already in your wallet.") end
        return
    elseif key=="Darshan" then
        p:SetAttribute("BellStrike",os.clock())
        local completed=Progress.finish(s)
        if completed then outfit(char,s) end
        s.hp,s.warmth,s.energy=100,100,100
        commit(p,s)
        notice(p,completed and "7 / 7 • Dadaji, I brought your passport home." or "Darshan • Take a quiet moment here.")
        return
    elseif key=="Boulder" then
        if s.k==7 then s.stone=true commit(p,s) end
        notice(p,"Bhim Shila • Dadaji sketched this boulder on a loose page.")
        return
    elseif key=="RidgeStamp" then
        if s.branch==3 then
            p:SetAttribute("BellStrike",os.clock())
            s.ridge=true
            commit(p,s)
            notice(p,"Bhairavnath • From here I can see the whole courtyard.")
        else notice(p,"Follow the ridge from its sign through the halfway shelter.") end
        return
    elseif key=="RidgeRest" then
        s.energy,s.warmth,s.water=100,100,100
        notice(p,"Garam chai • Rest and refill")
        return
    elseif key=="RidgeReturn" and s.branch>0 then
        s.branch=0
        s.ridgeStep=nil
        commit(p,s)
        reset(p,char)
        return
    end
    if key=="Stamp" and not s.stamped and s.registered and not s.preview and not Progress.ready(s,now) then
        notice(p,"Missed a trail section • Return to the last gate and follow the trail.")
        return
    end
    if key=="Meal" and anchor then
        s.energy,s.warmth=100,100
        s.water=math.min(100,s.water+45)
        s.food=math.min(100,s.food+45)
        notice(p,"Restored • Full stamina")
        return
    end
    if key=="Dhaba" then
        s.food=100
        s.energy=100
        notice(p,"Free paratha • Eat here or buy packed food at Supplies")
        return
    end
    if key=="Shop" then
        s.desk=nil
        if not s.registered then notice(p,"Register in Gaurikund first.") return end
        s.shop={anchor=anchor,expires=now+45}
        kit:FireClient(p,"Shop",Trek.catalog)
        return
    elseif key=="Buy" then
        local shop=s.shop
        if not shop or not shop.anchor.Parent or now>shop.expires or not ((root.Position-shop.anchor.Position).Magnitude<=9) then
            kit:FireClient(p,"Closed")
            notice(p,"Return to the shop to buy supplies.")
            return
        end
        if type(choice)~="number" or not (choice>=1 and choice<=#Trek.catalog and choice%1==0) then return end
        local before=s.coins
        local message=Trek.buy(s,choice)
        if s.coins~=before then commit(p,s) end
        kit:FireClient(p,"Result",message)
        if choice==4 or choice==5 then outfit(char,s) end
        return
    end
    local previous,wasStamped=s.delivery,s.stamped
    local message=Trek.act(s,key)
    if key=="Stamp" and not wasStamped and s.stamped then
        party.gate(p,math.floor(os.time()/86400))
    end
    if anchor and s.delivery~=previous then
        party.mission(p,"delivery",previous,function(b) Trek.contract(b,key) end)
    end
    if message then commit(p,s) notice(p,message) end
    if key=="Layer" or key=="Gear" or key=="Danda" or key=="Torch" then outfit(char,s) end
end
local actions={ClubTravel=true,Catalogue=true,ReviewPass=true,ClubRestore=true,PackTint=true,PoleTint=true,Pole=true,UnlockCoins=true,BuySupport=true,BuyPass=true,ChooseSuit=true,ReturnToGate=true,Spin=true,Daily=true,Medicine=true,Layer=true,Buy=true,Eat=true,Drink=true,Danda=true,Torch=true}
kit.OnServerEvent:Connect(function(p,key,choice)
    local current=states[p]
    if current and current.fall then recover(p,current,key) return end
    if key=="ConfirmPage" then
        local s=states[p]
        local page=s and s.page
        if page and page.anchor.Parent and os.clock()<page.untilTime then
            s.page=nil
            act(p,page.key,page.anchor,page.radius)
        end
        return
    end
    if type(key)=="string" and actions[key] then act(p,key,nil,nil,choice) end
end)
local pages={
    DomeLeave="Teleport to Kedarnath courtyard? You’ll skip the descent and miss the round-trip credit. Close to stay on the summit.",
    Register="Carry Dadaji’s passport to Kedarnath. Start here, then collect a pack.",
    Dhaba="A hot paratha restores food and stamina. Free at this counter.",
    Dispatch="Carry Meena’s parcel to Hari, then earn 65 coins, then visit Dr Tara for 75 more.",
    Worker="Hand over the parcel to Hari and follow the trail to the clinic.",
    Medic="Get free treatment and finish the delivery with Dr Tara.",
    Meet="Help Asha find Tara. Look for the orange beacon along the trail.",
    Signal="Ring the bell to guide Asha through the mist.",Reunite="Bring Asha back to Tara.",
    Rest="Sit down and recover before leaving the bazaar.",Aid="Get help at the first aid post.",
    DomeRest="Restore oxygen, warmth, supplies and torch charge for free.",
    Handler="Speak with the mule handler about the trail ahead.",
    Stamp="Check your route and collect the Jungle Chatti stamp.",
    Lookout="Read Dadaji’s note by the falls.",PackWater="Refill your bottle for free."
}
local function station(pos,key,title,action,radius)
    local anchor=block(key,V(.3,.3,.3),C(pos),stone)
    anchor.Transparency=1
    anchor.CanCollide=false
    anchor.CanQuery=false
    anchor.CanTouch=false
    if key=="Signal" or key=="Meet" or key=="Reunite" or key=="RidgeStamp" or key=="Dispatch" or key=="Worker" or key=="Medic" or key=="Register" or key=="Gear" or key=="Lookout" or key=="Stamp" then
        anchor:SetAttribute("Destination",key)
        game:GetService("CollectionService"):AddTag(anchor,"YatraStop")
    end
    local prompt=Instance.new("ProximityPrompt")
    if key=="Axe1" or key=="Axe2" or key=="DomeLeave" then
        prompt.KeyboardKeyCode=Enum.KeyCode.G
        prompt.GamepadKeyCode=Enum.KeyCode.ButtonY
        prompt.UIOffset=Vector2.new(0,80)
    end
    prompt.ObjectText=title
    prompt.ActionText=action
    prompt.MaxActivationDistance=radius
    local page=pages[key]
    prompt.HoldDuration=key=="DomeLeave" and 5 or (page or key=="Support" or key=="Gear" or key=="Outfitters" or key=="Shop") and 2 or key=="Repair" and 1.8 or .34
    prompt.RequiresLineOfSight=false
    prompt.Parent=anchor
    local bit=({Clean1=1,Clean2=2,Clean3=4})[key]
    if bit then
        prompt:SetAttribute("Bit",bit)
        game:GetService("CollectionService"):AddTag(prompt,"YatraLitter")
    end
    local holds={}
    if key=="Repair" or key=="DomeLeave" then
        holds=setmetatable({},{__mode="k"})
        prompt.PromptButtonHoldBegan:Connect(function(p)
            local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if root and (root.Position-pos).Magnitude<radius+1 then holds[p]=os.clock() end
        end)
        prompt.PromptButtonHoldEnded:Connect(function(p)
            local when=holds[p]
            task.delay(.35,function() if holds[p]==when then holds[p]=nil end end)
        end)
    end
    prompt.Triggered:Connect(function(p)
        if key=="Repair" and (not holds[p] or os.clock()-holds[p]<1.55) then return end
        if key=="DomeLeave" then
            local elapsed=holds[p] and os.clock()-holds[p] or 0
            if elapsed<4.85 or elapsed>8 then return end
            if not states[p] or states[p].down~=1 then notice(p,"Stamp the summit first.") return end
        end
        holds[p]=nil
        if page then
            local s=states[p]
            if not s or s.rope then return end
            s.page={key=key,anchor=anchor,radius=radius+1,untilTime=os.clock()+40}
            kit:FireClient(p,"Page",{title,page,action})
        else act(p,key,anchor,radius+1) end
    end)
end
-- A small attended counter with a bilingual canopy. Keep the centre lane clear.
local function booth(index,side,key,title,action,tint)
    local base=points[index]+V(side*5,0,0)
    local function prop(name,x,y,z,w,h,d,col,solid)
        local p=block(name,V(w,h,d),C(base+V(x,y,z)),col,M.SmoothPlastic)
        p.CanCollide=solid==true
        if key=="Meet" and name~="Field counter" and name~="Post" and name~="Canvas" and name~="Counter sign" then
            game:GetService("CollectionService"):AddTag(p,"AshaAtCounter")
        end
        return p
    end
    prop("Field counter",0,1.4,1,3.5,2.8,1.25,wood,true)
    prop("Canvas",0,7,0,4.6,.22,5,tint)
    for _,x in ipairs({-1.8,1.8}) do
        prop("Post",x,3.5,-1.7,.16,7,.16,wood)
    end
    figures.vendor(prop,key,tint)
    local fascia=prop("Counter sign",0,6.39,2.38,5.7,1.29,.18,tint)
    local g=Instance.new("SurfaceGui",fascia)
    g.Face=Enum.NormalId.Back
    g.CanvasSize=Vector2.new(440,96)
    local text=Instance.new("TextLabel",g)
    text.Size=UDim2.fromScale(1,1)
    text.BackgroundTransparency=1
    text.TextScaled=true
    text.Font=Enum.Font.GothamBold
    text.TextColor3=rgb(255,241,193)
    text.Text=title
    station(base+V(0,3,1.8),key,title,action,6)
end
local green,red=rgb(34,94,89),rgb(161,65,42)
booth(23,-1,"Dispatch","MEENA • SEVA","Take parcel",green)
booth(23,1,"Shop","सामान • SUPPLIES","Shop with coins",red)
booth(32,-1,"Worker","HARI • TRAIL CREW","Deliver parcel",green)
booth(47,-1,"Medic","TARA • CLINIC","Report / heal",red)
booth(47,1,"Shop","सामान • SUPPLIES","Shop with coins",green)
booth(72,1,"Meet","ASHA • HELP","Offer to guide",red)
booth(96,1,"Reunite","TARA • RESCUE","Reunite group",green)
booth(119,-1,"Shop","TREK KIT","Shop with coins",red)
task.spawn(function()
    require(script.Parent:WaitForChild("Visitors"))(map,points,figures,act)
end)
local updateErrands=require(script.Parent:WaitForChild("Encounters"))(map,points,states,commit,notice)
local updateStats=require(script.Parent:WaitForChild("TrailStats"))
print("[Yatra H] Trail hub, summit and shared weather ready")
require(script.Parent:WaitForChild("Highlands"))(map,points,station)
local testShelf=require(script.Parent:WaitForChild("Alpine"))(map,points[N],station)
Routes.build(map,points[N],station)
require(script.Parent:WaitForChild("SupportBoxes"))(map,points[N],station)
station(points[N]+V(0,6,-89),"Darshan","Kedarnath Temple","Darshan",10)
station(points[N]+V(17,3,-129),"Boulder","Bhim Shila","Pause here",9)
station(points[0]+V(-24,3,0),"Register","Gaurikund • Dadaji’s passport","Register",9)
station(points[0]+V(-11,3,8),"Handler","Mule handler","Talk",6)
station(points[0]+V(24,3,0),"Dhaba","Pahadi Dhaba","Eat free paratha",8)
station(points[1]+V(-24,3,0),"Gear","Trek supplies","Browse kits",9)
station(points[1]+V(23,3,0),"Rest","Gauri Lodge","Rest",8)
station(points[2]+V(-24,3,0),"Aid","First aid","Take a break",9)
station(points[2]+V(24,3,0),"Shop","Trail supplies","Shop with coins",8)
station(points[2]+V(14,3,8),"PackWater","Free water","Fill bottle",5)
station(points[12]+V(15,3,-7.1),"PackWater","Drinking water","Refill bottle",5)
station(points[12]+V(21,3,6.5),"Lookout","Waterfall lookout","Read the note",5)
do
    local a,b=points[15],points[19]
    local delta=b-a
    local across=V(-delta.Z,0,delta.X).Unit
    local edge=a:Lerp(b,.45)+across*3.21
    station(edge+V(0,2,0),"Repair","Trail seva","Tie the rope",7)
    -- Stand on a small maintenance platform outside the rail, clear of the crossing.
    local seat=a:Lerp(b,.37)+across*4.4
    local frame=CFrame.lookAt(seat,seat+across)
    local function prop(name,x,y,z,w,h,d,col)
        local part=block(name,V(w,h,d),frame*C(x,y,z),col,M.Wood)
        part.CanCollide,part.CanTouch,part.CanQuery=false,false,false
        return part
    end
    local platform=prop("Maintenance platform",0,-.26,0,3.9,.52,3.2,wood)
    platform.CanCollide=true
    platform.CanQuery=true
    figures.vendor(prop,"Worker",rgb(43,106,93))
    for i=1,4 do
        local coil=prop("Coir rope",1.36,.09+i*.13,.45,.14,.88,.88,rgb(213,163,93))
        coil.Shape=Enum.PartType.Cylinder
        coil.CFrame=coil.CFrame*rot(0,0,math.pi/2)
    end
end
station(points[24]+V(-7,3,-3),"Stamp","Jungle Chatti","Stamp passport",8)
for prompt,counter in pairs(shops) do
    prompt.HoldDuration=2
    prompt.Triggered:Connect(function(p)
        local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        local s=states[p]
        if root and s and not s.rope and (root.Position-counter.Position).Magnitude<12 then
            s.page={key="Meal",anchor=counter,radius=12,untilTime=os.clock()+40}
            kit:FireClient(p,"Page",{prompt.ObjectText,"Free trail meal • Full warmth and stamina, +45 food and water.","Eat here"})
        end
    end)
end
-- The approach from Bheembali is level. A shared warning precedes each
-- short fall. Server-side damage is limited to one hit per player per wave.
local pass=points[50]
local cycleStart=nil
local stones={}
local slides=require(script.Parent:WaitForChild("Slides"))(points,oval)
for i=1,7 do
    local b=oval("Loose scree",C(pass+V(10,14,0)),2.1,1.8,2.3,stone,M.Rock)
    b.Transparency=1
    stones[i]=b
end
local crossings={Boards=points[27],Ice=points[121]}
for name,pos in pairs(crossings) do
    local ice=name=="Ice"
    for _,patch in ipairs(Trek.patches[name]) do
        local q=pos+V(patch[1],.04,patch[2])
        local stain=oval(ice and "Ice glaze" or "Weathered timber",C(q),patch[3]*2,.17,patch[4]*2,
            ice and rgb(150,194,214) or rgb(72,49,33),ice and M.Ice or M.Wood)
        stain.Transparency=ice and .24 or .18
        if ice then
            for j=-1,1 do
                oval("Frost",C(q+V(j*.75,.045,j*1.2))*rot(0,j*.42,0),.55,.1,2.42,rgb(220,232,238),M.Snow)
            end
        end
    end
end
local function hazard(s,pos,now)
    local offset=pos-pass
    if math.abs(offset.Z)>64 or math.abs(offset.X)>24 then return end
    if not cycleStart or now-cycleStart>=20 then cycleStart=now end
    local age=now-cycleStart
    if s.wave~=cycleStart then s.wave=cycleStart s.entered=now end
    if age<5 then return "Stones shifting • Wait for the dust to settle" end
    if age<7 then
        if now-s.entered>=1.5 and Trek.strike(s,cycleStart,age,offset.X,offset.Y,offset.Z) then
            return "Loose rock • −22 health. Move left!"
        end
        return "Rockfall • Keep clear"
    end
    return "Pass clear • Cross now"
end
local function animatePass(now)
    if not cycleStart then return end
    local age=now-cycleStart
    for j,b in ipairs(stones) do
        local t=math.clamp((age-5-(j-1)*.16)/.96,0,1)
        if t>0 and t<1 then
            b.Transparency=0
            b.CFrame=C(pass+V(10-t*9,1+13*(1-t*t),j*3-12))*rot(t*6,j,t*4)
        elseif b.Transparency~=1 then b.Transparency=1 end
    end
end
do
    local jump=Instance.new("RemoteEvent")
    jump.Name="StudioTravel"
    jump.Parent=game:GetService("ReplicatedStorage")
    jump.OnServerEvent:Connect(function(p,key)
        if not Sessions.canTest(p) then return end
        local s=states[p]
        if not s or not p.Character or type(key)~="string" then return end
        local root=p.Character:FindFirstChild("HumanoidRootPart")
        if not root then return end
        if s.loadingDome or s.fall then return end
        if not ({Resume=true,Start=true,Falls=true,Next=true,Back=true,Top=true,Rain=true,Market=true,Cold=true,Rescue=true,Pass=true,Boards=true,Ice=true,Ridge=true,Dome=true,Glacier=true,Lake=true,Wall=true,Summit=true,Asha=true,Night=true,Fog=true,Snow=true,Clear=true,Slide=true,Snowfall=true,Refill=true})[key] then return end
        if (s.nextAdmin or 0)>os.clock() then return end
        s.nextAdmin=os.clock()+.5
        if key=="Resume" then
            Climb.release(s,root)
            sessions.resume(p)
            return
        end
        if key=="Night" then Climate.force(forecast,"Night",os.clock()) return end
        local override=({Rain="Thunderstorm",Fog="Fog",Snow="Snow",Clear="Clear"})[key]
        if override then Climate.force(forecast,override,os.clock()) return end
        if key=="Rescue" or key=="Cold" or key=="Refill" then
            s=sessions.preview(p)
            if not s then return end
            if key=="Refill" then Dome.refill(s) return end
        else
            if s.shop then
                s.shop=nil
                kit:FireClient(p,"Closed")
            end
            Climb.release(s,root)
            s=sessions.preview(p)
            if not s then return end
            Dome.clear(s)
            s.preview=true
            s.branch=0
            s.ridgeStep=nil
        end
        local camp=({Dome=1,Glacier=3,Lake=4,Wall=6,Summit=8})[key]
        if camp then
            s.k,s.registered,s.stamped,s.visited,s.gear=7,true,true,true,true
            s.lake,s.lakeStage=1,camp
            s.coins=2000
            reset(p,p.Character)
            return
        end
        if key=="Start" then
            s.k,s.registered,s.visited,s.stamped,s.finished=1,false,false,false,false
            reset(p,p.Character)
            return
        end
        if key=="Asha" or key=="Slide" or key=="Snowfall" then
            local site=({Asha=4,Slide=3,Snowfall=5})[key]
            s.k,s.registered,s.stamped,s.visited,s.gear=site,true,true,true,true
            s.charge=150
            if key=="Asha" then s.guide=0 end
            reset(p,p.Character)
            local pos=slides.test(({Slide="Landslide",Snowfall="Avalanche"})[key],os.clock())
            if pos then p.Character:PivotTo(C(pos)) end
            return
        end
        if key=="Ridge" then
            s.k=7
            reset(p,p.Character)
            p.Character:PivotTo(C(points[N]+V(41,5,-37)))
            return
        end
        if key=="Boards" or key=="Ice" then
            s.k=key=="Ice" and 6 or 2
            s.quest=nil
            s.crossing=nil
            reset(p,p.Character)
            p.Character:PivotTo(C(crossings[key]+V(0,5,34)))
            return
        end
        if key=="Pass" then
            s.k=3
            reset(p,p.Character)
            cycleStart=os.clock()
            p.Character:PivotTo(C(pass+V(0,5,32)))
            return
        end
        if key=="Rescue" then collapse(p,s,p.Character,root) return end
        if key=="Cold" then s.hp=55 s.warmth=5 return end
        if key=="Market" then
            s.k,s.registered,s.visited,s.stamped,s.finished=1,false,false,false,false
            s.quest,s.crossing,s.guide,s.gap=nil,nil,0,0
            reset(p,p.Character)
            p.Character:PivotTo(C(points[2]+V(19,4,0)))
            s.peak=nil
            return
        end
        if key=="Falls" then
            s.quest=nil
            s.k=1
            reset(p,p.Character)
            p.Character:PivotTo(C(points[12]+V(0,5,0)))
            return
        end
        local target=({Top=#stops,Start=1,Next=math.min(#stops,s.k+1),Back=math.max(1,s.k-1)})[key]
        if not target then return end
        s.k=target
        s.quest=nil
        s.due=os.clock()+26
        p:SetAttribute("Notice","")
        reset(p,p.Character)
    end)
end
game:GetService("RunService").Heartbeat:Connect(function(delta)
    for player,state in pairs(states) do
        if state.rope then
            local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            if root then Climb.step(state,root,points[N],math.min(delta,.08)) end
        end
    end
end)
while true do
    local dt=math.min(task.wait(.1),.3)
    local clock=os.clock()
    local mode,coming,seconds=Climate.tick(forecast,clock)
    workspace:SetAttribute("YatraHour",math.floor(forecast.hour*60)/60)
    if workspace:GetAttribute("Sky")~=mode then workspace:SetAttribute("Sky",mode) end
    slides.draw(clock)
    animatePass(clock)
    for p,s in pairs(states) do
        local char=p.Character
        local root=char and char:FindFirstChild("HumanoidRootPart")
        local hum=char and char:FindFirstChildOfClass("Humanoid")
        if root and hum and hum.Health>0 and not s.loadingDome and not s.fall then

            local preferred=s.lookChoice or 0
            if p:GetAttribute("StyleChoice")~=preferred then p:SetAttribute("StyleChoice",preferred) end
            local look=preferred>=7 and commerce.owns(p,s,preferred) and preferred or 0
            if p:GetAttribute("ActiveAccent")~=look then p:SetAttribute("ActiveAccent",look) end
            if (s.look or 0)~=look or (p:GetAttribute("VIPCamp")==true)~=(look==10) then
                s.look=look
                p:SetAttribute("VIPCamp",look==10)
                outfit(char,s)
            end
            if s.passStyle and Dome.syncPass(s,commerce.owns(p,s,s.passStyle)) then
                outfit(char,s)
            end
            if s.support and (clock>s.support.expires or (root.Position-s.support.anchor.Position).Magnitude>7) then
                s.support=nil
                kit:FireClient(p,"SupportClosed")
            end
            if s.desk and (clock>s.desk.expires or (root.Position-s.desk.anchor.Position).Magnitude>10) then
                s.desk=nil
                kit:FireClient(p,"KitResult","Come back to the counter.",true)
            end
            if s.shop and (not s.shop.anchor.Parent or os.clock()>s.shop.expires or (root.Position-s.shop.anchor.Position).Magnitude>9) then
                s.shop=nil
                kit:FireClient(p,"Closed")
            end
            local index=math.clamp(math.floor(-root.Position.Z/36+.5),0,N)
            local nextIndex=stops[s.k+1]
            if s.registered and s.k==1 and not s.stamped and index>25 then
                char:PivotTo(C(points[24]+V(0,5,1)))
                root.AssemblyLinearVelocity=V(0,0,0)
                notice(p,"Collect your stamp at the left gatepost before crossing.")
                index=24
            end
            local relative=root.Position-points[N]
            local d,n=Dome.project(relative.X,relative.Z)
            local old=s.branch
            local oldLake,oldStage=s.lake,s.lakeStage
            local lakeY,lost,lakePct
            if s.rope then
                lakeY=relative.Y-3.3
                lakePct=math.floor(math.clamp((d-78)/4902,0,1)*100)
            else
                lakeY,lost,lakePct=Dome.update(s,d,relative.Y,n,clock)
            end
            if s.lake>0 then relative=V(-d,relative.Y,-n) end
            if oldLake~=s.lake or oldStage~=s.lakeStage then
                local bit=({[4]=1,[7]=2})[s.lakeStage]
                local bonus=bit and Progress.expedition(s,bit,os.time())
                if oldLake~=s.lake or ((oldStage or 0)>=4)~=((s.lakeStage or 0)>=4) then
                    if s.lake>0 and not s.gear then s.gear,s.danda=true,true end
                    outfit(char,s)
                end
                commit(p,s)
                if s.lake>0 then
                    if s.roundTrip then
                        s.roundTrip=nil
                        notice(p,"Round trip complete • Return by the west gate")
                    elseif bonus then notice(p,"Weekly ascent complete • +250 bonus coins")
                    else notice(p,Dome.names[s.lakeStage].." • Checkpoint") end
                end
            end
            local ridgeY,fell
            if s.lake==0 then ridgeY,fell=Routes.update(s,relative.X,relative.Y,relative.Z,clock) end
            if old~=s.branch then
                commit(p,s)
                if s.branch==2 then notice(p,"Halfway shelter • Checkpoint reached") end
            end
            local offTrail=root.Position.Y<points[index].Y-19 or math.abs(root.Position.X-points[index].X)>66
                or root.Position.Z>136 or root.Position.Z< -N*36-161
            local u=math.clamp(-root.Position.Z/36,0,N)
            local step=math.min(N-1,math.floor(u))
            local foot=points[step]:Lerp(points[step+1],u-step)
            if fell or lost or (s.branch==0 and s.lake==0 and offTrail) then
                local crevasse=lost and s.lake==1 and Dome.fatalGap(-relative.X,relative.Y)
                collapse(p,s,char,root,crevasse)
                if crevasse then notice(p,"Crevasse fall") end
                index=stops[s.k]
                u=index
            elseif s.branch==0 and s.lake==0 then
                Progress.observe(s,u,root.Position.X-foot.X,root.Position.Y-foot.Y,os.clock())
                if nextIndex and (root.Position-points[nextIndex]).Magnitude<16 and
                    (s.k>1 or not s.registered or s.stamped) and (s.preview or Progress.ready(s,os.clock())) then
                    s.k=s.k+1
                    commit(p,s)
                    if s.registered then
                        party.gate(p,math.floor(os.time()/86400))
                        local reward=Progress.quest(s,os.time())
                        if reward>0 then commit(p,s) end
                        notice(p,reward>0 and ("Checkpoint challenge • +"..reward.." coins") or s.k==7 and "Kedarnath • Enter for your final stamp" or (names[s.k].." • Passport stamped"))
                    end
                elseif s.registered and not s.preview and nextIndex and s.k>=2 and u>nextIndex+1 then
                    reset(p,char)
                    notice(p,"Missed a gate • Follow the marked trail through the arch.")
                end
            end
            local moving=(root.AssemblyLinearVelocity*V(1,0,1)).Magnitude>2
            Field.pace(s,moving,dt)
            p:SetAttribute("GuideGap",math.floor(s.gap))
            if not s.fall and hum.Health>0 then
            if clock>=(s.nextWarmCheck or 0) then
                s.nextWarmCheck=clock+.5
                s.partyWarm=party.warm(p)
                p:SetAttribute("SharedWarmth",s.partyWarm)
            end
            if s.gear and commerce.owns(p,s,10) then
                s.energy=math.min(100,s.energy+dt*3)
                s.warmth=math.min(100,s.warmth+dt*.35)
                if s.lake==1 then s.oxygen=math.min(100,(s.oxygen or 100)+dt*.1) end
            end
            if s.partyWarm then s.warmth=math.min(100,s.warmth+dt*.32) end
            local sky=Climate.localSky(mode,index)
            local ridge,beat
            if s.lake==1 then ridge,beat=Dome.ridge(-relative.X,clock) end
            if not ridge then s.ridgeEntry=nil
            else
                s.ridgeEntry=s.ridgeEntry or clock
                -- Skip an in-progress burst for late arrivals until a full warning.
                if clock-s.ridgeEntry<5 then
                    ridge,beat="entry",math.ceil(5-clock+s.ridgeEntry)
                else
                    ridge,beat=Dome.ridge(-relative.X,clock,s.ridgeEntry)
                    sky=ridge=="gust" and "Blizzard" or "Snow"
                end
            end
            p:SetAttribute("RidgeStorm",ridge)
            p:SetAttribute("GustDirection",ridge=="gust" and -beat or 0)
            local night=Climate.night(forecast)
            local rain=sky=="Rain" or sky=="Thunderstorm"
            p:SetAttribute("Weather",sky)
            p:SetAttribute("Night",night)
            p:SetAttribute("Front",Climate.localSky(coming,index))
            p:SetAttribute("FrontIn",seconds)
            local timber=u>15.25 and u<18.75 and math.abs(root.Position.X-points[15]:Lerp(points[19],(u-15)/4).X)<5
            local slope=(rises[math.ceil(u)] or 0)>1 and root.AssemblyLinearVelocity.Z< -1
            local pace=14
            if s.lake>0 then
                if s.rope then pace=0
                else
                    pace=Trek.tick(s,dt,moving,root.AssemblyLinearVelocity.Z< -1,rain,false,hum.Sit)
                    pace=math.min(pace,s.run and 14 or 8.5)
                end
            elseif s.branch>0 then
                slope=root.AssemblyLinearVelocity.X>1
                pace=Trek.tick(s,dt,moving,slope,rain,false,hum.Sit)
            elseif index==N then
                s.run=false
                s.energy=100
            else
                pace=Trek.tick(s,dt,moving,slope,rain,timber,hum.Sit)
            end
            local caution
            for id,origin in pairs(crossings) do
                local offset=root.Position-origin
                local message,limit=Trek.crossing(s,id,offset.X,offset.Z,os.clock(),moving)
                if message then caution=message end
                if limit then pace=math.min(pace,limit) end
            end
            local nearCamp=math.abs(index-stops[math.clamp(math.floor(index/24+.5)+1,1,#stops)])<=1
            local sheltered=hum.Sit or (nearCamp and not moving) or (index==12 and not moving)
            local summit=index==N and s.branch==0 and s.lake==0
            if s.branch>0 then
                sheltered=not moving and (math.abs(relative.X-181)<11 or relative.X>319)
            end
            if s.lake>0 then
                local d=-relative.X
                sheltered=not moving and not s.rope and math.abs(d-Dome.camps[s.lakeStage])<17
                local _,axis=Dome.sample(d)
                local side=relative.Z+axis
                if math.abs(side)>15 or (d>=4490 and s.tether and
                    (not s.clipPoint or (root.Position-s.clipPoint).Magnitude>13)) then s.tether=nil end
                local wind,amount=Dome.exposure(d,clock)
                if ridge=="entry" or ridge=="lull" then wind=nil end
                local velocity=root.AssemblyLinearVelocity
                if not s.rope and Dome.ice(d) and math.abs(side)<8 then
                    local brake=hum.MoveDirection.Magnitude<.1
                    caution=brake and "Axe planted • Move carefully" or "Blue ice • Stop moving to plant axe"
                    pace=math.min(pace,6)
                    if hum.FloorMaterial~=M.Air then
                        if brake then root.AssemblyLinearVelocity=velocity*V(.35,1,.35)
                        elseif not s.tether then root.AssemblyLinearVelocity=velocity+V(0,0,18*dt) end
                    end
                end
                if not wind then s.windReady=nil end
                if wind=="warn" then s.windReady=s.windReady or clock end
                if wind=="gust" and (not s.windReady or clock-s.windReady<2) then
                    caution="Gust nearby • Wait in shelter"
                elseif not s.rope and wind then
                    if s.tether then caution="Clipped • Hold the safety line"
                    elseif wind=="warn" then caution="Crosswind in "..amount.."s • Clip at a gold anchor"
                    else
                        caution="Gust • Move against the wind"
                        local power=ridge and 190 or 76
                        root.AssemblyLinearVelocity=V(math.clamp(velocity.X-amount*dt*power,-22,22),velocity.Y,velocity.Z)
                    end
                end
                if ridge=="gust" and wind=="gust" then pace=math.min(pace,s.tether and 0 or 4) end
                local tip,cap=Dome.warning(d,side)
                if tip then
                    local cracking=testShelf(d,side)
                    caution=cracking or tip
                    if not cracking then pace=math.min(pace,cap) end
                end
                if d>=1480 and d<=1592 then
                    caution="Crevasse • Line up with the ladder"
                    pace=math.min(pace,6)
                end
            end
            if index==84 or index==108 then
                sheltered=not moving and (root.Position-points[index]-V(-11,0,3)).Magnitude<10
            end
            local warningText,hit=slides.check(s,root,clock)
            if hit then notice(p,warningText) end
            local alert=warningText or caution or hazard(s,root.Position,clock)
            local factor,expired=Climate.apply(s,dt,sky,night,moving,sheltered,summit,s.lake>0)
            if s.lake>0 then
                factor=Dome.expose(s,dt,Dome.altitude(lakeY or 0),sky,sheltered)
            end
            if expired then
                outfit(char,s)
                commit(p,s)
                notice(p,"Torch empty • Rest at a gate or campfire")
            end
            hum.WalkSpeed=pace*factor
            if not summit and s.lake==0 then Trek.survive(s,dt,rain,index,moving,sheltered) end
            if s.registered or s.lake>0 then
                local jumping=hum:GetState()==Enum.HumanoidStateType.Jumping
                if jumping and not s.jumping and not s.rope then s.energy=math.max(0,s.energy-3) end
                s.jumping=jumping
                local height=root.Position.Y
                if height<points[index].Y-9 and not s.warned then
                    notice(p,"Steep drop! Turn back toward the stone path.")
                    s.warned=true
                elseif height>=points[index].Y-5 then s.warned=false end
                if s.rope then
                    s.peak=nil
                elseif hum.FloorMaterial==M.Air then
                    s.peak=math.max(s.peak or height,height)
                elseif s.peak then
                    local drop=s.peak-height
                    s.peak=nil
                    if drop>11 then
                        s.hp=math.max(0,s.hp-(drop-11)*4)
                        notice(p,"Hard landing • Rest at camp or use medicine")
                    end
                end
                if s.hp<=0 then collapse(p,s,char,root) end
                if not s.fall then remember(s,root,hum,relative,u,foot,clock) end
            end
            p:SetAttribute("Health",math.ceil(s.hp))
            p:SetAttribute("Warmth",math.floor(s.warmth))
            for _,key in ipairs({"coins","meds","layer","delivery","coat","jacket"}) do
                p:SetAttribute(key,s[key])
            end
            local hint=alert or Trek.hint(s,index,timber)
            if s.lake>0 then
                local nextCamp=s.lakeStage+(s.down==1 and -1 or 1)
                hint=caution or (s.tether and "Clipped • " or "")..(s.down==1 and "Descend • " or "Follow the red line • ")..
                    (Dome.names[nextCamp] or (s.down==1 and "Return to courtyard" or "Stamp the summit"))
                if s.lakeStage==1 and s.down==0 and -relative.X<105 then hint="Kit equipped • Browse the tent or follow the red rope" end
                if s.lakeStage==7 and math.abs(relative.X+4400)<64 then hint="Windbreak • Free refill beside the yellow flag" end
                if s.ill and s.ill>4 then hint="Altitude sickness • Refill oxygen at camp" end
                if s.oxygen<20 and (s.ill or 0)<=4 then hint="Low oxygen • Rest at camp or use the passport return" end
                if s.warmth<20 then hint="Cold • Refill at camp" end
                if s.rope then hint=s.rope.paused and "Resting on harness • Resume when ready" or "On rope • Pause before exhaustion" end
            elseif s.branch>0 then
                hint=s.branch==1 and "Climb to the tea shelter • Rest for warmth" or
                    (s.branch==2 and "Follow the flags to Bhairavnath" or
                    (s.ridge and "Return at the sign or walk back down" or "Visit the shrine for your side stamp"))
                if s.registered and s.warmth<20 then hint="Cold • Warm up at the shelter or shrine" end
            elseif summit then
                hint=s.darshan and "Left • Kedar Dome    Right • Bhairavnath    Behind • Bhim Shila" or "Enter the hall for free darshan • Return sign to the right"
            elseif index>=140 then hint="Kedarnath ahead • Follow the lamps" end
            p:SetAttribute("Darshan",s.darshan==true)
            p:SetAttribute("StampCount",Progress.current(s))
            local utc=os.time()
            local today=math.floor(utc/86400)
            updateErrands(p,s,today)
            Progress.publish(p,s,utc)
            updateStats(p,s,today)
            p:SetAttribute("GiftBonus",Progress.giftBonus(s,today))
            p:SetAttribute("GiftIndex",s.giftIndex or 0)
            p:SetAttribute("QuestDone",s.questDay==today)
            p:SetAttribute("WeekCount",s.weekStart==math.floor((today+3)/7) and s.weekCount or 0)
            p:SetAttribute("DailyReady",s.day<today)
            p:SetAttribute("SpinReady",(s.spinDay or 0)<today)
            p:SetAttribute("SpinResult",(s.spinDay or 0)*10+(s.spinSlot or 0))
            for _,key in ipairs({"album","trips","branch","stone","ridge","everRepaired","everDelivered"}) do
                p:SetAttribute(key,s[key])
            end

            if not alert and not summit and s.lake==0 and s.branch==0 then
                if s.gap>5 then hint="Asha is behind • Walk or pause for "..math.ceil(s.gap/9).."s"
                elseif s.guide==1 and index>=72 then hint="Asha • Ring the orange beacon bell at 9.9 km"
                elseif s.guide==2 and index<=99 then hint="Asha • Check in with Tara at Linchauli"
                elseif index>=70 and index<=73 and s.guide==0 then hint="Rambara • Meet Asha at the help booth"
                elseif night and not s.light and s.gear then hint="Night • Torch [F] or Bag • Rest to charge" end
            end
            if not ridge and seconds<=6 and coming~="Clear" and not alert and not summit and not s.rope then
                hint=Climate.localSky(coming,index).." in "..seconds.."s • Check your layer"
            end
            if s.rope and s.rope.axe then
                hint=s.energy<7 and "Rest on crampons • Recover stamina" or "Tap Plant / Shift • Axe and crampons"
            elseif ridge=="entry" then hint="Summit snow and fog in "..beat.."s • Find gold anchors"
            elseif ridge=="warn" then
                hint="Gust + whiteout in "..beat.."s • "..(s.tether and "Clipped • Hold still" or "Clip to gold now")
            elseif ridge=="gust" then
                hint=s.tether and "Anchored • Wait for the wind to ease" or "Whiteout • Stay on the red line"
            elseif ridge=="lull" and not caution and not s.tether then hint="Move now • Next gust in "..(beat+6).."s" end
            p:SetAttribute("Hint",hint)
            for _,key in ipairs({"mode","guide","cleanup","spring","photoFalls","photoPeak","photoChora","photoVasuki","lake","lakeStage","hardWins","nightWins"}) do
                p:SetAttribute(key,s[key])
            end
            for _,key in ipairs({"suit","style","ownsGreen","ownsBlue","ownsWhite","ownsRed","ownsBlack","summits","returns","mirror","down"}) do
                p:SetAttribute(key,s[key])
            end
            p:SetAttribute("Oxygen",math.ceil(s.oxygen or 100))
            p:SetAttribute("Tethered",s.lake==1 and s.tether==true)
            p:SetAttribute("AxePhase",s.rope and s.rope.axe and math.floor((1-s.rope.stroke/.85)*100) or nil)
            p:SetAttribute("AxePull",s.rope~=nil and s.rope.axe==true and s.rope.stroke>0)
            p:SetAttribute("Clip",s.rope and s.rope.axe and "Plant" or s.rope and (s.rope.paused and "Resume" or "Pause") or "")
            p:SetAttribute("Charge",math.ceil(s.charge))
            p:SetAttribute("LakePercent",s.lake>0 and (lakePct or 0) or nil)
            local baseIndex=math.min(N-1,math.floor(u))
            local elevation=points[baseIndex]:Lerp(points[baseIndex+1],u-baseIndex).Y
            if s.lake>0 then elevation=points[N].Y+(lakeY or 0) end
            if s.branch>0 then elevation=points[N].Y+(ridgeY or 0) end
            p:SetAttribute("Altitude",s.lake>0 and Dome.altitude(lakeY or 0) or math.floor(1982+(elevation-80)*1601/(points[N].Y-80)+.5))
            p:SetAttribute("Food",math.floor(s.food))
            p:SetAttribute("Water",math.floor(s.water))
            p:SetAttribute("Weight",Trek.weight(s))
            for _,k in ipairs({"gear","danda","snacks","bottles","registered","visited","stamped","light","repaired"}) do
                p:SetAttribute(k,s[k])
            end
            local now=os.clock()
            if s.k==#stops then
                s.quest=nil
            elseif s.quest then
                local q=s.quest
                if now>q.deadline then
                    s.quest=nil
                    p:SetAttribute("Notice","")
                else
                    local success=false
                    if q.walk then
                        if moving and not s.run then q.time=q.time+dt end
                        success=q.time>=6
                    else
                        success=root.Position.Z<=q.z-80
                    end
                    if success then
                        s.energy=100
                        s.quest=nil
                        notice(p,"Trail bonus  •  Full stamina")
                    end
                end
            elseif not alert and s.k>3 and now>=(s.due or math.huge) and moving and not rain then
                s.due=now+random:NextInteger(75,110)
                local walk=random:NextInteger(1,2)==1
                s.quest={walk=walk,time=0,z=root.Position.Z,deadline=now+22}
                p:SetAttribute("Notice",walk and "Optional • Walk 6s without sprinting" or "Optional • Advance 80 studs in 22s")
            end
            p:SetAttribute("Energy",math.floor(s.energy))
            p:SetAttribute("Running",s.run)
            local fraction=math.clamp(-root.Position.Z/(N*36),0,1)
            local arrived=s.k==#stops and index>=N-1
            p:SetAttribute("Km",arrived and 17 or math.floor(170*fraction)/10)
            p:SetAttribute("RidgePercent",s.branch>0 and (s.ridge and 100 or math.min(99,Routes.percent(relative.X))) or nil)
            p:SetAttribute("Goal",s.lake>0 and "Kedar Dome" or s.branch>0 and "Bhairavnath" or arrived and "Kedarnath • Arrived" or (index<4 and "Gaurikund" or names[math.min(#names,math.floor(index/24)+2)]))
            end
        end
    end
end

