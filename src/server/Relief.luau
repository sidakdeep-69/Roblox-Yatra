-- One physical terrain field for baking, live tiles, NPCs and trail dressing.
local Dome=require(script.Parent:WaitForChild("Dome"))
local Routes=require(script.Parent:WaitForChild("Routes"))
local hydro=require(script.Parent:WaitForChild("Drainage"))
local V,M=Vector3.new,Enum.Material
local function smooth(t)
    t=math.clamp(t,0,1)
    return t*t*(3-2*t)
end
local function river(u,legacy)
    u=math.clamp(u,-16,185)
    local j=math.floor(u)
    local a,b=hydro[j],hydro[j+1]
    local x=a[1]+(b[1]-a[1])*(u-j)
    local y=a[2]+(b[2]-a[2])*(u-j)
    -- A braided edge at the outwash plain and a bend below the market.
    -- Leave bridge piers and the cascade outlet on their surveyed axis.
    x=x-49*smooth((-u-1)/5)*smooth((u+9)/2.8)+smooth((u-32)/6)*smooth((140-u)/6)
        *(4*math.sin(u*1.61)+3*math.noise(u*.61,4,9))
    local width=18+4*math.sin(u*.42)+3*math.noise(.12*u,1,5)+8*smooth((u-94)/35)
    -- Vary the wetted width between the confined reaches and debris fans.
    -- Keep the original deep channel continuous, including the bridge.
    if not legacy and u>32 and u<140 then
        local mask=smooth((u-32)/5)*smooth((140-u)/6)
        width=width+mask*(4.2*math.noise(u*.39,7.7,2)+6*math.max(0,math.sin(u*.28))^3)
    end
    return x,y,width
end
-- Surveyed benches, recorded as chainage, easting, grade. Exact station
-- indices keep existing saves valid. The river crosses under spans 25–30.
local traverse={
 {0,0,80},{3,0,80},{5,19,96},{7,32,107},{10,-20,118},{11,-6,125},{13,-6,125},
 {15,23,139},{17,-21,147},{19,18,150},{21,-12,164},{22,0,170},{30,0,170},
 {33,-33,194},{36,-10,207},{39,58,222},{42,29,244},{45,71,264},{46,68,270},{50,68,270},
 {53,16,289},{56,62,305},{60,-19,328},{63,-46,345},{66,13,361},{69,-1,389},
 {70,24,396},{74,24,396},{77,91,419},{80,36,438},{83,12,460},{85,12,460},
 {88,-29,481},{91,34,501},{94,45,520},{98,45,520},{100,89,537},{103,37,558},
 {106,8,579},{109,8,588},{112,-13,608},{115,53,633},{118,44,656},{122,44,656},
 {125,2,680},{128,29,698},{131,-26,723},{134,-36,748},{137,-12,766},
 {140,11,786},{142,-8,800},{144,-8,800}
}
return function(map,terrain,N,points,legacy)
local function channelAt(u) return river(u,legacy) end
local rises,bends={},{}
for j=2,#traverse do
    local a,b=traverse[j-1],traverse[j]
    for i=a[1],b[1] do
        local t=(i-a[1])/(b[1]-a[1])
        local x=a[2]+(b[2]-a[2])*t
        local y=math.floor(a[3]+(b[3]-a[3])*t+.5)
        points[i]=V(x,y,-36*i)
        bends[i+1]=x
        if i>0 then rises[i]=y-points[i-1].Y end
    end
end
local opening=require(script.Parent:WaitForChild("A1Environment")).new({
    points=points,terrain=terrain,map=map,river=channelAt
})
opening.river=channelAt
local base=points[N]
-- The watercourse depends only on chainage. Neighboring columns share it.
local channels={}
local function surface(x,z)
    local u=-z/36
    local h=Dome.survey(x,-z)
    -- Cut branching gullies into the surveyed valley walls. Taper the cut
    -- beyond the forest anchors and before reaching either technical route.
    local ax=math.abs(x)
    if not legacy and ax>430 and ax<1480 and u> -6 and u<142 then
        local mask=smooth((ax-430)/170)*smooth((1480-ax)/400)*smooth((u+6)/8)*smooth((142-u)/12)
        local drift=math.noise(x/255,z/320,5.6)*85
        local along=z+.38*ax+drift
        local cut=math.max(0,1-math.abs(math.noise(x/421,along/119,1.4))*6)
        local ribs=math.noise(x/132,along/44,8.6)
        h=h+mask*(ribs*14-23*cut*cut)
    end
    local measured=h-base.Y
    local m=M.Grass
    local water
    local d,n=base.X-x,base.Z-z
    -- Outwash deposits and a continuously descending Mandakini. Protect
    -- both banks from the bench pass below, including the gorge crossing.
    if u<144 and math.abs(x)<350 then
        local channel=channels[z]
        if not channel then
            channel={channelAt(u)}
            if z%4==2 then channels[z]=channel end
        end
        local rx,level,width=channel[1],channel[2],channel[3]
        local bank=math.abs(x-rx)-width
        local t=smooth((47-bank)/46)*smooth((144-u)/1.5)
        if t>0 then
            local gravel=math.noise(x/26,z/36,6)*5+math.noise(x/9,z/12,1)*1.7
            local shore=level+math.max(-15,bank*.91-3+gravel*smooth((bank+12)/13))
            if not legacy and u>34 and u<139 then
                local fade=smooth((u-34)/6)*smooth((139-u)/7)
                local lateral=(x-rx)/width
                -- Alternate inside-bank fans, leaving a deeper run on the
                -- far bank. Riffle bars taper at both ends and never dam the river.
                local bend=math.sin(.41*u+.64*math.sin(.77*u))
                local fan=smooth((lateral*bend-.22)/.5)*smooth((21-bank)/21)
                shore=shore+fade*fan*(5.8+gravel*.68)
                if u>88 then
                    local lane=.58+.13*math.sin(.88*u)
                    local spit=smooth(1-math.abs(lateral-lane)/.31)*smooth((math.sin(.62*u)-.18)/.57)
                    shore=shore+fade*spit*(level+2.6+gravel*.23-shore)
                end
            end
            h=h+(shore-h)*t
            if bank<13 then m=M.Pebble end
            if h<level then water=level end
        end
        if math.abs(z+475)<61 and bank> -13 then
            local pool
            h,m,pool=opening.cascade(x,z,h,m)
            water=pool or water
        end
    end
    -- Continue the lower valley behind spawn instead of ending the river
    -- against a square cut. A wooded spur hides the final turn.
    if u< -3.8 and math.abs(x)<345 and not water then
        local ridge=math.abs(x+68+(u+6)*43)
        h=h+smooth((-u-3.8)/2.7)*smooth((345-math.abs(x))/65)
            *smooth((46-x)/89)*smooth((u+8.87)/1.7)*smooth((204-ridge)/176)*(48+18*math.noise(x/81,z/68,4))
    end
    if u>=-5 and u<=146 and math.abs(x)<230 then
        local i=math.clamp(math.floor(u),0,N-1)
        local a=points[i]:Lerp(points[i+1],math.clamp(u-i,0,1))
        local side=math.abs(x-a.X)
        local stop=math.abs(u-24*math.floor(u/24+.5))
        local radius=16+math.max(
            29*smooth((4.2-u)/1.3),
            13*smooth((1.59-math.abs(u-12))/.91),
            22*smooth((2.1-math.abs(u-23))/.91),
            u>32 and 22*smooth((2.67-stop)/1.07) or 0)
        local margin=48
        if not legacy and u>33 and u<139 and stop>3 then
            -- The retaining wall on the uphill side blends into the bank.
            -- Do not perturb the paved corridor or the village foundations.
            local blend=smooth((stop-3)/1.5)*smooth((u-33)/4)*smooth((139-u)/5)
            margin=margin+blend*(13*math.noise(x/54,z/62,2.3)+(x>a.X and -7 or 4))
        end
        local shelf=1-smooth((side-radius)/margin)
        shelf=shelf*smooth((u+5)/1.1)*smooth((146-u)/2)
        if u>24 and u<30 then shelf=shelf*smooth((math.abs(u-27)-1.98)/.93) end
        if shelf>0 then
            local fill=0
            if not legacy and u>33 and u<138 and side>8 and side<38 and stop>3 and not water then
                -- The road is benched into the uphill face. Soften the
                -- exposed subgrade, leaving the central tread untouched.
                -- Project laterally on bends so the shoulder follows the stair.
                local dx=points[i+1].X-points[i].X
                local across=side*36/math.sqrt(36*36+dx*dx)
                local rx,_,width=channelAt(u)
                local inland=smooth((math.abs(x-rx)-width-14)/17)
                local hillside=(x-a.X)*(rx-a.X)<0
                local profile=smooth((across-8)/5)*smooth((38-side)/17)
                local ease=smooth((stop-3)/1.6)*smooth((u-33)/4)*smooth((138-u)/5)
                fill=(hillside and 2.55 or 1.4)*inland*profile*ease
                    *math.clamp(.92+.21*math.noise(x/18,z/24,2.54),.68,1)
            end
            h=h+(a.Y-4.75+fill-h)*shelf
            if shelf>.97 then m=M.Ground end
        end
        if u>=15 and u<=19 then
            local line=points[15]:Lerp(points[19],(u-15)/4)
            local t=1-smooth((math.abs(x-line.X)-9)/14)
            h=h+(math.min(h,line.Y-4)-h)*t
        end
    end
    if n> -88 and n<245 and d<120 and d> -408 then
        local t=1-smooth(math.max(math.abs(d)-64,n-168,-n-21)/56)
        h=h+(base.Y-4-h)*t
        h=base.Y+Routes.carve(-d,-n,h-base.Y)
        if t>.66 then m=M.Ground end
    end
    -- Keep the court and eastern shrine intact at the bend.
    d,n=n+41,115-d
    if d>=55 and (d>286 or x< -62) then
        local y,lake=Dome.surface(d,n,h-base.Y,measured)
        local mask=math.max(smooth((-62-x)/21),smooth((d-286)/55))
        h=h+(base.Y+y-h)*mask
        if lake then water=base.Y+lake end
        local _,axis=Dome.sample(d)
        -- Glacial scoring runs obliquely down the outer snowfields.
        -- Fade away from the lake, camps, pitches and route shoulders.
        local edge=math.abs(n-axis)
        if not legacy and not lake and edge>82 and edge<730 and d>520 and d<5120 then
            local fall=smooth((edge-82)/110)*smooth((730-edge)/200)
                *smooth((d-520)/240)*smooth((5120-d)/210)
            local dry=smooth((math.abs(d-2270)-425)/145)
            local flow=d+19*math.noise(n/174,d/211,6.3)+n*.39
            local flute=1-math.min(1,math.abs(math.noise(flow/92,n/330,3.9))*5)
            local tooth=math.abs(math.noise(flow/26,n/105,4.7))
            h=h-fall*dry*(flute*flute*(14+12*tooth)+tooth*6)
        end
        if d>113 and d<5024 and math.abs(n-axis)<11 then
            m=Dome.ice(d) and M.Ice or (d<630 and M.Pebble or M.Snow)
        end
    end
    -- The suspension deck crosses both banks at constant grade.
    if u>=23.5 and u<=30.5 and math.abs(x)<42 then
        local t=smooth((42-math.abs(x))/25)*smooth((u-23.5)*2)*smooth((30.5-u)*2)
        local clearance=5+18*smooth(math.min(u-24,30-u))
        h=h+math.min(0,points[24].Y-clearance-h)*t
    end
    if water and water<=h then water=nil end
    return h,m,water
end
-- Build a surface shell in aligned 64-stud tiles. No external assets.
-- WriteVoxels consumes the arrays synchronously. Reuse rows across the
-- next tile instead of allocating two new arrays per x/y slice.
local materials,occupancy={},{}
local function tile(x0,z0)
    local heights,skin,water={},{},{}
    local lo,hi=1e5,-1e5
    for i=1,16 do
        heights[i],skin[i],water[i]={},{},{}
        for k=1,16 do
            local x,z=x0+i*4-2,z0+k*4-2
            local h,m,w=surface(x,z)
            heights[i][k],skin[i][k],water[i][k]=h,m,w
            lo,hi=math.min(lo,h),math.max(hi,w or h)
        end
    end
    local edge=lo
    do
        local function height(i,k)
            if heights[i] and heights[i][k] then return heights[i][k] end
            local h=surface(x0+i*4-2,z0+k*4-2)
            edge=math.min(edge,h)
            return h
        end
        for i=1,16 do
            local n=x0+i*4-2-points[N].X+115
            for k=1,16 do
                local d=points[N].Z-(z0+k*4-2)+41
                local east=(height(i+1,k)-height(i-1,k))*.125
                local north=(height(i,k-1)-height(i,k+1))*.125
                local h=heights[i][k]
                local m=skin[i][k]
                local slope=math.sqrt(east*east+north*north)
                if d>460 then
                    local _,axis=Dome.sample(d)
                    m=Dome.cover(d,n,axis,h-base.Y,east,north,m,water[i][k])
                elseif m==M.Grass and not water[i][k] then
                    local exposure=0
                    if not legacy and math.abs(n)<1340 and d> -5520 then
                        -- Break up contour bands using aspect and drainage.
                        exposure=math.noise(n/107,d/134,4.8)*85+math.noise(n/29,d/48,3.2)*25
                            +math.clamp(north*30-east*16,-28,28)
                    end
                    local heightBand=h+exposure
                    local snow=990+math.clamp(220*slope+109*east-68*north,-90,490)
                    if heightBand>snow and slope<1.18 then m=M.Snow
                    elseif slope>1.13 then m=M.Rock
                    elseif slope>.91 or heightBand>885 then m=M.Slate
                    elseif heightBand>660 then
                        m=not legacy and slope>.54 and M.Pebble or M.Ground
                    elseif heightBand<472 and slope<.82 then m=M.LeafyGrass end
                end
                -- Fracture bands follow the same tilted beds across tile edges.
                -- Only repaint dry exposed rock. Keep all trail ice and snow.
                if not legacy and m==M.Rock and slope>1.13 and not water[i][k] then
                    local bed=h+.21*n-.13*d+33*math.noise(n/160,d/190,2.6)
                    local vein=math.noise(n/87,d/112,bed/23)
                    if vein>.26 then m=M.Slate end
                end
                skin[i][k]=m
            end
        end
    end
    -- Adjacent solids must overlap vertically even across the deep
    -- ladder lips. The rest of the watershed uses a shallow shell.
    local below=(x0>=-1344 and x0<=-960 and z0<=-6592 and z0>=-6784) and 112 or 36
    -- At a fault, a neighboring tile can be much lower. Extend only the
    -- affected shell to overlap that neighbor, including both ladder rims.
    below=math.max(below,lo-edge+8)
    lo=math.floor((lo-below)/4)*4
    hi=math.ceil(hi/4)*4+4
    local mat,occ=materials,occupancy
    for i=1,16 do
        mat[i],occ[i]=mat[i] or {},occ[i] or {}
        local size=(hi-lo)/4
        local mats,occs=mat[i],occ[i]
        for j=#mats,size+1,-1 do mats[j],occs[j]=nil,nil end
        for j=#mats+1,size do mats[j],occs[j]={},{} end
        -- Material changes only in the last six cells beneath the surface.
        -- Work bottom-up once per column and avoid clamping millions of
        -- already solid or completely empty samples.
        for k=1,16 do
            local top=(heights[i][k]-lo)*.25
            local last=math.ceil(top)
            local coat=skin[i][k]
            local bed=coat==M.Snow and M.Snow or M.Rock
            local deep=math.max(0,last-6)
            for j=1,deep do mats[j][k],occs[j][k]=bed,1 end
            for j=deep+1,last-1 do mats[j][k],occs[j][k]=coat,1 end
            mats[last][k],occs[last][k]=coat,top-(last-1)
            local level=water[i][k]
            if level then
                local waterTop=(level-lo)*.25
                local endWater=math.ceil(waterTop)
                for j=last+1,endWater do
                    mats[j][k],occs[j][k]=M.Water,math.min(1,waterTop-j+1)
                end
                last=endWater
            end
            for j=last+1,size do mats[j][k],occs[j][k]=M.Air,0 end
        end
    end
    terrain:WriteVoxels(Region3.new(V(x0,lo,z0),V(x0+64,hi,z0+64)),4,mat,occ)
end
local status={built=0,landings={}}
-- Refresh only the changed summit tiles in a prebuilt Cota place.
function status.refreshCrown()
    local d=Dome.camps[8]
    local _,axis=Dome.sample(d)
    local dx,dz=Dome.offset(d,axis)
    local x,z=base.X+dx,base.Z+dz
    for a=math.floor((x-62)/64),math.floor((x+62)/64) do
        for b=math.floor((z-68)/64),math.floor((z+34)/64) do
            tile(a*64,b*64)
        end
    end
    materials,occupancy={},{}
end
local function valley()
    local startTime=os.clock()
    local count,deadline=0,os.clock()+.008
    local written={}
    local function write(x,z)
        local key=x*256+z
        if written[key] then return end
        written[key]=true
        tile(x*64,z*64)
        count=count+1
        if os.clock()>=deadline then
            task.wait()
            deadline=os.clock()+.008
        end
    end
    -- Spawn and all eight remote landings precede bulk terrain.
    for x=-2,1 do for z=-3,3 do write(x,z) end end
    for stage=8,1,-1 do
        local d=Dome.camps[stage]
        local _,n=Dome.sample(d)
        local dx,dz=Dome.offset(d,n)
        local x,z=math.floor((base.X+dx)/64),math.floor((base.Z+dz)/64)
        for i=x-2,x+2 do for j=z-2,z+2 do write(i,j) end end
        status.landings[stage]=true
        if stage==8 then
            status.summitReady=true
            print("[Yatra Cota-3] Summit landing ready (s)",os.clock()-startTime)
        end
    end
    -- Touch every technically reachable tile before spending time on flanks.
    for i=0,N do
        local p=points[i]
        local x,z=math.floor(p.X/64),math.floor(p.Z/64)
        for col=x-1,x+1 do
            for row=z-1,z+1 do write(col,row) end
        end
    end
    for col=0,5 do for row=-85,-80 do write(col,row) end end
    for d=0,5056,32 do
        local _,n=Dome.sample(d)
        local dx,dz=Dome.offset(d,n)
        local x,z=math.floor((base.X+dx)/64),math.floor((base.Z+dz)/64)
        for col=x-1,x+1 do
            for row=z-1,z+1 do write(col,row) end
        end
    end
    status.built=5056
    print("[Yatra Cota-3] Route tiles ready (s)",os.clock()-startTime)
    -- Prioritize the accessible slopes, then expand to every survey edge.
    for _,r in ipairs({{-6,5,-81,4},{-32,7,-140,-82},{-32,19,-170,-141}}) do
        for z=r[4],r[3],-1 do
            for x=r[1],r[2] do write(x,z) end
        end
    end
    for radius=0,111 do
        for _,z in ipairs({-97-radius,-96+radius}) do
            for x=-64,63 do write(x,z) end
        end
    end
    status.built=5600
    materials,occupancy={},{}
    print("[Yatra Cota-3] Kedar Dome ready",count,"seconds",os.clock()-startTime)
end
return opening,surface,valley,status,rises,bends
end
