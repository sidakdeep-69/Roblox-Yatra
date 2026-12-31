-- Fictional side trail, in studs relative to the Kedarnath gate.
-- Eastward X is strictly increasing, so terrain, recovery and progress
-- share the same interpolation on every turn.
local Routes={}
Routes.registry={
    main={name="Kedarnath",gates=7},
    stone={name="Bhim Shila",parent="main",landmark=true},
    ridge={name="Bhairavnath",parent="main",nodes={
        {43,0,-37},{65,0,-37},{100,9,-58},{132,16,-106},
        {168,27,-129},{196,34,-121},{225,44,-75},{258,53,-49},
        {291,62,-72},{321,72,-116},{354,72,-116}
    }}
}
local nodes=Routes.registry.ridge.nodes
-- Measure the polyline, rather than treating the whole switchback as a
-- straight line. The final landing starts just beyond the last trail check.
local distances={0}
for i=2,#nodes do
    local a,b=nodes[i-1],nodes[i]
    distances[i]=distances[i-1]+math.sqrt((b[1]-a[1])^2+(b[2]-a[2])^2+(b[3]-a[3])^2)
end
function Routes.percent(x)
    for i=2,#nodes do
        local a,b=nodes[i-1],nodes[i]
        if x<=b[1] then
            local t=math.clamp((x-a[1])/(b[1]-a[1]),0,1)
            local d=distances[i-1]+t*(distances[i]-distances[i-1])
            return math.floor(100*d/distances[#nodes])
        end
    end
    return 100
end
function Routes.sample(x)
    for i=2,#nodes do
        local a,b=nodes[i-1],nodes[i]
        if x<=b[1] then
            local t=math.clamp((x-a[1])/(b[1]-a[1]),0,1)
            return a[2]+(b[2]-a[2])*t,a[3]+(b[3]-a[3])*t
        end
    end
    return 72,-116
end
function Routes.carve(x,z,height)
    if x<59 or x>405 or z>0 or z< -210 then return height end
    local y,center=Routes.sample(x)
    local half=x>302 and 29 or (x>151 and x<207 and 24 or 18)
    local dist=math.max(math.abs(z-center)-half,x-370,0)
    local t=math.clamp(1-dist/32,0,1)
    return height+(y-6-height)*t*t*(3-2*t)
end
function Routes.spawn(branch)
    if branch==3 then return 330,72,-116 end
    if branch==2 then return 177,Routes.sample(177) end
    return 56,0,-37
end
function Routes.update(s,x,y,z,now)
    if s.branch==0 then
        if s.k~=7 or x<48 or x>64 or math.abs(z+37)>9 or math.abs(y)>11 then return end
        s.branch=1
        s.ridgeStep=0
        s.ridgeTime=now
        s.quest=nil
    elseif x<46 and math.abs(z+37)<12 and math.abs(y)<11 then
        s.branch=0
        return
    end
    local floor,center=Routes.sample(x)
    local half=x>=310 and 23 or (x>=150 and x<=210 and 21 or 16)
    if x<41 or x>366 or math.abs(z-center)>half or y<floor-13 or y>floor+22 then
        return floor,true
    end
    if not s.ridgeStep then
        s.ridgeStep=s.branch==1 and 0 or (s.branch==2 and 2 or 4)
        s.ridgeTime=now
    end
    local mark=({106,176,248,324})[s.ridgeStep+1]
    if mark and math.abs(x-mark)<12 and now-s.ridgeTime>=1 then
        s.ridgeStep=s.ridgeStep+1
        s.ridgeTime=now
        if s.ridgeStep==2 then s.branch=2 end
        if s.ridgeStep==4 then s.branch=3 end
    end
    return floor,false
end
function Routes.build(map,base,station)
    local V,C,R,rgb=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
    local m=Enum.Material
    local stone,wood,trim=rgb(104,109,114),rgb(98,67,45),rgb(214,152,72)
    local red,blue=rgb(156,56,38),rgb(29,80,95)
    local folder=Instance.new("Folder",map)
    folder.Name="Bhairavnath Ridge"
    local function p(name,pos,size,color,mat,solid,angle)
        local part=Instance.new("Part")
        part.Name=name
        part.Size=size
        part.CFrame=C(base+pos)*(angle or C())
        part.Anchored=true
        part.CanCollide=solid==true
        part.CanTouch=false
        part.Color=color
        part.Material=mat or m.Slate
        part.Parent=folder
        return part
    end
    local function sign(x,y,z,words)
        p("Waypost",V(x,y+2,z),V(.42,6,.42),wood,m.Wood)
        local panel=p("Route marker",V(x,y+5.6,z),V(13,2.4,.4),blue,m.Wood,false,R(0,-1.18,0))
        for _,face in ipairs({Enum.NormalId.Back,Enum.NormalId.Front}) do
            local gui=Instance.new("SurfaceGui",panel)
            gui.Face=face
            gui.CanvasSize=Vector2.new(650,120)
            local label=Instance.new("TextLabel",gui)
            label.Size=UDim2.fromScale(1,1)
            label.TextScaled=true
            label.Font=Enum.Font.GothamBold
            label.BackgroundTransparency=1
            label.TextColor3=rgb(255,225,161)
            label.Text=words
        end
    end
    local function span(a,b,color)
        p("Guide rope",(a+b)/2,V(.16,.16,(b-a).Magnitude+.08),color,m.Fabric,true,CFrame.lookAt(Vector3.zero,b-a))
    end
    local prev
    for i=2,#nodes do
        local a,b=V(table.unpack(nodes[i-1])),V(table.unpack(nodes[i]))
        local axis=V(b.X-a.X,0,b.Z-a.Z)
        local turn=CFrame.lookAt(Vector3.zero,axis)
        local steps=math.max(math.ceil(axis.Magnitude/4.5),math.ceil((b.Y-a.Y)/.48))
        for j=1,steps do
            local q=a:Lerp(b,(j-.5)/steps)
            local overlap=(j==1 or j==steps) and 5.6 or .34
            p("Ridge steps",q-V(0,4.02,0),V(11.8,8,axis.Magnitude/steps+overlap),j%3==0 and stone or rgb(135,132,126),m.Slate,true,turn)
        end
        local count=math.ceil(axis.Magnitude/10)
        for j=0,count-1 do
            local q=a:Lerp(b,j/count)
            if q.X>=60 and q.X<315 and (q.X<156 or q.X>203) then
                local edge=q+V(-axis.Z,0,axis.X).Unit*5.3
                p("Oak rail post",edge+V(0,1,0),V(.34,4.1,.34),wood,m.Wood,true)
                if prev then
                    for h=1,3,2 do span(prev+V(0,h,0),edge+V(0,h,0),trim) end
                end
                prev=edge
            else prev=nil end
        end
    end
    -- Two optional timber balconies within the carved ridge corridor.
    -- Both ends rejoin before the next checkpoint. Never change gate credit.
    for _,fork in ipairs({{65,100,"CEDAR WALK"},{258,291,"GLACIER VIEW"}}) do
        local first,last=fork[1],fork[2]
        local y,z=Routes.sample(first)
        sign(first,y,z-8,fork[3].."  /  OPTIONAL")
        local previous
        for j=0,26 do
            local t=j/26
            local x=first+(last-first)*t
            local h,center=Routes.sample(x)
            local bow=math.sin(math.pi*t)
            local q=V(x,h+1.1*bow,center-11.7*bow)
            if previous then
                local delta=q-previous
                local flat=V(delta.X,0,delta.Z)
                local turn=CFrame.lookAt(Vector3.zero,flat)
                local mid=(q+previous)/2
                p("Balcony plank",mid-V(0,.32,0),V(5.7,.56,flat.Magnitude+1.15),
                    j%2==0 and wood or rgb(140,96,62),m.WoodPlanks,true,turn)
            end
            if j%3==1 and j>=4 and j<=22 then
                p("Balcony support",q-V(0,4.9,0),V(.84,9,.84),wood,m.Wood,true)
                p("Amber edge",q+V(0,.06,-2.35),V(.38,.11,.38),trim,m.Metal)
            end
            previous=q
        end
    end
    sign(46,0,-44,"भैरवनाथ • RIDGE TRAIL")
    sign(169,27,-137,"HALFWAY • विश्राम")
    sign(319,72,-130,"RETURN  •  KEDARNATH")
    sign(326,72,-103,"भैरवनाथ  •  BHAIRAVNATH")
    for _,x in ipairs({105,128,211,252,295}) do
        local y,z=Routes.sample(x)
        p("Trail flagstaff",V(x,y-1,z-7),V(.26,16,.26),wood,m.Wood)
        p("Trail pennant",V(x+1.25,y+6,z-7),V(2.6,1.2,.1),trim,m.Fabric)
    end
    local function foundation(x,y,z,w,d)
        p("Masonry",V(x,y-5,z),V(w,10,d),stone,m.Cobblestone,true)
    end
    foundation(181,29,-134,25,16)
    -- Flat landing connected to ascending slabs by a short set of steps.
    for j=1,4 do
        p("Shelter step",V(167+j*.9,26.8+j*.54,-130),V(1.15,1,9),stone,m.Slate,true)
    end
    for _,dx in ipairs({-8,8}) do
        for _,dz in ipairs({-5,5}) do
            p("Shelter beam",V(181+dx,33,-134+dz),V(.45,8,.45),wood,m.Wood,true)
        end
    end
    -- Shelter the tea bench from the uphill wind. Keep the downhill face
    -- and both ends open so the steps and checkpoint stay accessible.
    p("Shelter back",V(181,30.55,-140.6),V(18,3.1,.76),stone,m.Cobblestone,true)
    for _,side in ipairs({-1,1}) do
        p("Timber rail",V(181,36.82,-134+side*5),V(20,.58,.64),wood,m.Wood)
        p("Shelter roof",V(181,38.06,-134+side*3.75),V(21,.43,8.06),blue,m.Metal,true,R(side*.292,0,0))
        p("Wind screen",V(181+side*6.24,34.53,-140.6),V(5.47,4.86,.32),wood,m.WoodPlanks)
        for j=0,2 do
            p("Cedar brace",V(181+side*(2.6+j*2.71),34.42,-140.29),V(.26,5,.39),wood,m.Wood)
        end
        p("Painted beam",V(181+side*8,37.43,-134),V(.48,.51,12),red,m.Wood)
        p("Capital",V(181+side*8,36.34,-129),V(1.2,.6,1.2),trim,m.Wood)
    end
    p("Ridge cap",V(181,39.28,-134),V(21.3,.42,.6),wood,m.Metal)
    p("Lamp hook",V(181,37.43,-137.7),V(.09,2.86,.09),wood,m.Metal)
    p("Tea lamp",V(181,35.76,-137.7),V(.65,.91,.65),trim,m.Neon)
    p("Lamp shade",V(181,36.22,-137.7),V(1.3,.21,1.3),red,m.Metal)
    p("Tea bench",V(181,30,-139),V(11,2,2),wood,m.WoodPlanks,true)
    station(base+V(181,32,-137),"RidgeRest","Halfway shelter","Warm up • Free",9)
    foundation(342,72,-116,46,40)
    for _,s in ipairs({-1,1}) do
        p("Stone wall",V(349,76,-116+s*8),V(15,8,1),stone,m.Cobblestone,true)
        p("Painted pillar",V(341,76,-116+s*5),V(1,8,1),red,m.Wood,true)
        p("Lamp",V(338,73.8,-116+s*5),V(.82,1.3,.82),trim,m.Neon)
        p("Temple eaves",V(348,82,-116+s*5),V(21,.68,11.6),blue,m.Slate,true,R(s*.4,0,0))
        for j=0,5 do
            p("Saffron flags",V(329+j*5,75,-116+17*s),V(.15,6,.15),wood,m.Wood)
            p("Pennant",V(330.4+j*5,77.3,-116+17*s),V(2.72,1.2,.08),j%2==0 and trim or red,m.Fabric)
        end
    end
    p("Rear stone",V(356,76,-116),V(1,8,16),stone,m.Cobblestone,true)
    p("Carved threshold",V(354,76,-116),V(2,8,7),wood,m.WoodPlanks,true)
    p("Lintel",V(341,79.8,-116),V(1,1.1,12),trim,m.Wood)
    local lip
    for i=1,5 do
        local w=.61+.043*i*i
        lip=p("Ridge bell",V(341,79.22-i*.26,-116),V(.29,w,w),trim,m.Metal,false,R(0,0,math.pi/2))
        lip.Shape=Enum.PartType.Cylinder
    end
    p("Striker",V(341,77.7,-116),V(.38,.59,.38),wood,m.Metal).Shape=Enum.PartType.Ball
    lip:SetAttribute("Stop",144)
    game:GetService("CollectionService"):AddTag(lip,"YatraBell")
    p("Finial",V(348,85,-116),V(.55,3,.55),trim,m.Metal)
    station(base+V(349,75,-116),"RidgeStamp","Bhairavnath • optional","Visit and stamp",9)
    station(base+V(322,75,-130),"RidgeReturn","Kedarnath courtyard","Return free",8)
end
return Routes
