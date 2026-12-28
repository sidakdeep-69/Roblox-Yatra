-- Same surface for runtime generation, Studio baking, and prop placement.
local Dome=require(script.Parent:WaitForChild("Dome"))
local V,M=Vector3.new,Enum.Material
return function(map,terrain,N,points)
-- Uneven cadence with level landings at camps, a traverse and a ravine.
local bends={0,0,0,4,19,46,77,94,89,65,35,15,10,8,-13,-45,-79,-96,-90,-63,-27,4,25,33,33,33,33,33,33,33,33,30,14,-17,-41,-52,-53,-50,-26,6,44,76,83,70,42,11,-6,-8,-8}
local rises={0,0,2,4,8,9,4,0,2,6,8,0,0,4,8,9,5,0,3,7,8,5,0,0,0,0,0,0,0,0,3,7,9,7,2,0,0,5,7,8,4,0,2,7,9,6,0,0}
for i=49,N do
    local t=i-48
    bends[i+1]=-8+math.sin(t*.26)*64*math.sin(t*.11)^2
    rises[i]=(i%24<3 or i%24>21) and 0 or (3+math.floor(5*math.sin(i*.24)^2))
    if i%24<3 or i%24>21 then bends[i+1]=-8 else bends[i+1]=-8+(bends[i+1]+8)*math.min(1,(i%24-2)/5,(22-i%24)/5) end
end
local y=80
for i=0,N do
    y=y+(rises[i] or 0)
    points[i]=V(bends[i+1],y,-36*i)
end

local opening=require(script.Parent:WaitForChild("A1Environment")).new({
    points=points, terrain=terrain, map=map
})
local Summit=require(script.Parent:WaitForChild("Summit"))
local function surface(x,z)
    if z>12 and z<169 and math.abs(x)<76 then
        local t=math.clamp(math.max((math.abs(x)-48)/28,(z-138)/31),0,1)
        return points[0].Y-4+t*18,M.Ground
    end
    if x< -448 and z< -5040 then return Summit.surface(points[N],x,z) end
    local u=math.clamp(-z/36,0,N)
    local i=math.min(N-1,math.floor(u))
    local a=points[i]:Lerp(points[i+1],u-i)
    local dx=x-a.X
    local d=math.max(math.abs(dx),-z-N*36,z)
    local n=math.noise
    local rough=n(x/55,z/55,.76)*18+n(x/18,z/18,1.7)*6
    if u>=N-.55 then return Summit.surface(points[N],x,z) end
    local slope=math.max(0,d-24)
    local cut=math.clamp((3-math.abs(u-27))*.8,0,1)
    local base=a.Y-1.8+math.clamp(slope/34,0,1)*rough
    base=base+math.min(slope,94)*(dx<0 and .71 or -.67)
    base=base-cut*118*math.clamp((185-d)/115,0,1)
    local t=math.max(0,d-90)
    -- Broad rock ribs stay in world space. The old relief multiplied
    -- short-wave noise by distance, growing into spikes at the map edge.
    local flank=math.abs(x-12)-92
    local warp=n(x/205,z/227,.52)
    local ledge=math.abs(n((x+z*.38)/114,z/230,2.67))
    local rise=math.max(0,flank+58*warp)
    local lift=math.min(1,t/84)*(rise*.97+62*warp-53*ledge+rough)
    local vista=math.max(0,1-math.abs(u-56)/17,1-math.abs(u-88)/16,1-math.abs(u-116)/11)
    local pass=math.max(0,1-math.abs(u-69)/12,1-math.abs(u-103)/15)
    local openingFactor=math.clamp((d-50)/95,0,1)*(dx>0 and vista or math.max(.28*vista,.83*pass))
    local h=base+lift*(1-.94*openingFactor)-openingFactor*(42+rough)
    local shelf=math.clamp((d-178)/205,0,1)*math.clamp((u-28)/10,0,1)
    local divide=64*math.sin(z/348)+37*math.sin(z/169+.72)
    h=h+shelf*(divide+34*warp-28*ledge)
    local folds=math.abs(n((x+z*.35)/68,z/146,3.5))
    h=h+math.clamp((d-130)/145,0,1)*(47*n(x/120,z/218,3.69)-31*folds)
    local outside=math.clamp((d-98)/206,0,1)*math.clamp((u-32)/9,0,1)
    if outside>0 then h=h+outside*outside*(3-2*outside)*Dome.survey(-z,x+412)*1.48 end
    local water
    -- The high river crosses broad windows in the east wall. Keep its banks
    -- well away from camping shelves and switchbacks. Both ends taper to rock.
    if u>35 and u<121 and dx>53 then
        local endFade=math.clamp(math.min((u-35)/5,(121-u)/6),0,1)
        local center=148+22*math.sin(u*.32)+17*n(1,z/168,1.64)
        local dist=math.abs(x-center)
        local width=(13+4*math.sin(u*.71)+7*vista)*endFade
        local level=points[35].Y-80+(points[121].Y-points[35].Y-23)*(u-35)/86
        local weight=math.clamp((width+66-dist)/63,0,1)*endFade*math.clamp((dx-53)/31,0,1)
        weight=weight*weight*(3-2*weight)
        local gravel=level+math.max(-12,(dist-width)*.84)+rough*.19
        h=h+(gravel-h)*weight
        if h<level and dist<width+6 then water=level end
    end
    local line=98+34*n(x/80,z/70,.8)+rough
    local m=M.Grass
    if d<14 then m=M.Ground elseif d>87 or cut>.2 then m=M.Rock end
    if water then m=M.Pebble
    elseif h-a.Y>line-math.max(0,u-92)*2.25 or (u>113 and d>18 and h-a.Y>10+rough-(u-113)*2) then m=M.Snow
    elseif u>83 and d>28 and n(x/63,z/104,.68)>.18 then m=M.Slate end
    if u>N-3 then
        local top,topMat=Summit.surface(points[N],x,z)
        local blend=math.clamp((u-N+3)/2.45,0,1)
        h=h+(top-h)*blend
        if blend>.4 then m=topMat end
    end
    if u<=33 then return opening.surface(x,z,a,u,h,m) end
    -- Leave room for the voxel surface between grid samples and support
    -- the full flagstone width, including the outside of bends.
    local clearance=1-math.clamp((d-13)/9,0,1)
    h=math.min(h,a.Y-1.8-2.8*clearance+math.max(0,d-22))
    if math.abs(u-47.5)<1.25 or math.abs(u-119.5)<1.25 then
        local center=points[u<80 and 48 or 120]
        local margin=math.max(math.abs(x-center.X)-35,math.abs(z-center.Z-18)-32)
        h=h+(math.min(h,center.Y-4)-h)*(1-math.clamp(margin/11,0,1))
    end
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
    if x0<=-448 and z0<=-5056 then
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
                skin[i][k]=Dome.cover(d,n,axis,heights[i][k]-points[N].Y,east,north,skin[i][k],water[i][k])
            end
        end
    end
    lo=math.floor(lo/4)*4-32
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
    -- Spawn corridor first, then the crown and its descent, before distant flanks.
    for ring=0,6 do
        for z=ring,-82-ring,-1 do
            for x=-ring-1,ring do
                if x==-ring-1 or x==ring or z==-82-ring or z==ring then write(x,z) end
            end
        end
        if ring==0 then
            for x=-74,-82,-1 do
                for z=-92,-86 do write(x,z) end
            end
            status.summitReady=true
            status.landings[8]=true
            print("[Yatra C7] Summit landing ready (s)",os.clock()-startTime)
            for stage=1,7 do
                local d=Dome.camps[stage]
                local _,n=Dome.sample(d)
                local x,z=math.floor((points[N].X-d)/64),math.floor((points[N].Z-n)/64)
                for i=x-2,x+2 do
                    for j=z-2,z+2 do write(i,j) end
                end
                status.landings[stage]=true
            end
        end
    end
    print("[Yatra] Snow basin complete (s)",os.clock()-startTime)
    status.built=430
    for x=-8,-88,-1 do
        for z=-98,-80 do
            write(x,z)
        end
        status.built=-64*x-16
    end
    materials,occupancy={},{}
    print("[Yatra C7] Kedar Dome ready",count,"seconds",os.clock()-startTime)
end
return opening,surface,valley,status,rises,bends
end
