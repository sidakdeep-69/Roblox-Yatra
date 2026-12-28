-- One physical terrain field for baking, live tiles, NPCs and trail dressing.
local Dome=require(script.Parent:WaitForChild("Dome"))
local Routes=require(script.Parent:WaitForChild("Routes"))
local hydro=require(script.Parent:WaitForChild("Drainage"))
local V,M=Vector3.new,Enum.Material
local function smooth(t)
    t=math.clamp(t,0,1)
    return t*t*(3-2*t)
end
local function river(u)
    u=math.clamp(u,-16,185)
    local j=math.floor(u)
    local a,b=hydro[j],hydro[j+1]
    local x=a[1]+(b[1]-a[1])*(u-j)
    local y=a[2]+(b[2]-a[2])*(u-j)
    local width=18+4*math.sin(u*.42)+3*math.noise(.12*u,1,5)+8*smooth((u-94)/35)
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
return function(map,terrain,N,points)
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
    points=points,terrain=terrain,map=map,river=river
})
opening.river=river
local base=points[N]
local function surface(x,z)
    local u=-z/36
    local h=Dome.survey(x,-z)
    local m=M.Grass
    local water
    local d,n=base.X-x,base.Z-z
    -- Outwash deposits and a continuously descending Mandakini. Protect
    -- both banks from the bench pass below, including the gorge crossing.
    if u<144 and math.abs(x)<350 then
        local rx,level,width=river(u)
        local bank=math.abs(x-rx)-width
        local t=smooth((47-bank)/46)*smooth((144-u)/1.5)
        if t>0 then
            local shore=level+math.max(-15,bank*.91-3)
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
        local shelf=1-smooth((side-radius)/48)
        shelf=shelf*smooth((u+5)/1.1)*smooth((146-u)/2)
        if u>24 and u<30 then shelf=shelf*smooth((math.abs(u-27)-1.98)/.93) end
        if shelf>0 then
            h=h+(a.Y-4.75-h)*shelf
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
    if d>=55 and -z>=4480 and (d>282 or n> -42) then
        local y,lake=Dome.surface(d,n,h-base.Y)
        local mask=math.max(smooth((n+42)/40),smooth((d-282)/56))
        h=h+(base.Y+y-h)*mask
        if lake then water=base.Y+lake end
        local _,axis=Dome.sample(d)
        if d>113 and math.abs(n-axis)<11 then
            m=Dome.ice(d) and M.Ice or (d<630 and M.Pebble or M.Snow)
        end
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
            local h,m,w=surface(x0+i*4-2,z0+k*4-2)
            heights[i][k],skin[i][k],water[i][k]=h,m,w
            lo,hi=math.min(lo,h),math.max(hi,w or h)
        end
    end
    do
        local function height(i,k)
            if heights[i] and heights[i][k] then return heights[i][k] end
            local h=surface(x0+i*4-2,z0+k*4-2)
            return h
        end
        for i=1,16 do
            local d=points[N].X-(x0+i*4-2)
            local y,axis=Dome.sample(d)
            for k=1,16 do
                local n=points[N].Z-(z0+k*4-2)
                local east=(height(i+1,k)-height(i-1,k))*.125
                local north=(height(i,k-1)-height(i,k+1))*.125
                local h=heights[i][k]
                local m=skin[i][k]
                local slope=math.sqrt(east*east+north*north)
                if d>460 and z0<=-4480 then
                    m=Dome.cover(d,n,axis,h-base.Y,east,north,m,water[i][k])
                elseif m==M.Grass and not water[i][k] then
                    local snow=990+math.clamp(220*slope+109*east-68*north,-90,490)
                    if h>snow and slope<1.18 then m=M.Snow
                    elseif slope>1.13 then m=M.Rock
                    elseif slope>.91 or h>885 then m=M.Slate
                    elseif h>660 then m=M.Ground
                    elseif h<472 and slope<.82 then m=M.LeafyGrass end
                end
                skin[i][k]=m
            end
        end
    end
    -- Adjacent solids must overlap vertically even across the two deep
    -- ladder lips. The rest of the watershed uses a shallow shell.
    local below=(x0>=-1600 and x0<=-1472 and z0<=-5504 and z0>=-5888) and 112 or 36
    lo=math.floor(lo/4)*4-below
    hi=math.ceil(hi/4)*4+4
    local mat,occ=materials,occupancy
    for i=1,16 do
        mat[i],occ[i]=mat[i] or {},occ[i] or {}
        local size=(hi-lo)/4
        for j=#mat[i],size+1,-1 do mat[i][j],occ[i][j]=nil,nil end
        for j=1,size do
            local mm,oo=mat[i][j] or {},occ[i][j] or {}
            mat[i][j],occ[i][j]=mm,oo
            for k=1,16 do
                local depth=heights[i][k]-lo-(j-1)*4
                local level=water[i][k]
                oo[k]=math.clamp(depth*.25,0,1)
                mm[k]=depth<=0 and M.Air or (depth>24 and skin[i][k]~=M.Snow and M.Rock or skin[i][k])
                if level and depth<=0 and level>lo+(j-1)*4 then
                    mm[k]=M.Water
                    oo[k]=math.clamp((level-lo-(j-1)*4)/4,0,1)
                end
            end
        end
    end
    terrain:WriteVoxels(Region3.new(V(x0,lo,z0),V(x0+64,hi,z0+64)),4,mat,occ)
end
local status={built=0,landings={}}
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
        local x,z=math.floor((base.X-d)/64),math.floor((base.Z-n)/64)
        for i=x-2,x+2 do for j=z-2,z+2 do write(i,j) end end
        status.landings[stage]=true
        if stage==8 then
            status.summitReady=true
            print("[Yatra Mandakini-1] Summit landing ready (s)",os.clock()-startTime)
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
        local x,z=math.floor((base.X-d)/64),math.floor((base.Z-n)/64)
        for col=x-1,x+1 do
            for row=z-1,z+1 do write(col,row) end
        end
    end
    status.built=5056
    print("[Yatra Mandakini-1] Route tiles ready (s)",os.clock()-startTime)
    for ring=0,5 do
        for z=4,-91,-1 do
            write(-1-ring,z)
            write(ring,z)
        end
    end
    for x=-7,-88,-1 do
        local first=x>=-52 and -76 or -79
        local last=x>=-52 and -99 or -113
        for z=first,last,-1 do write(x,z) end
        status.built=math.max(status.built,-64*x-16)
    end
    materials,occupancy={},{}
    print("[Yatra Mandakini-1] Kedar Dome ready",count,"seconds",os.clock()-startTime)
end
return opening,surface,valley,status,rises,bends
end
