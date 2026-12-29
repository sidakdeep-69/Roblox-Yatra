-- Westward distance, local height, north offset. This is a fictional map.
local survey=script and require(script.Parent:WaitForChild("Garhwal")) or dofile("src/server/Garhwal.luau")
local D={survey=survey}
D.nodes={
 {43,0,37},{110,0,37},{252,55,172},{365,87,175},{524,146,389},
 {730,241,559},{864,327,600},{899,327,600},{1070,398,686},{1170,437,609},
 {1320,497,356},{1430,546,454},{1480,546,454},{1670,626,569},
 {1810,698,431},{1930,761,290},{2150,832,204},{2320,832,204},
 {2470,856,183},{2670,962,296},{2846,1048,346},{2886,1048,346},
 {3100,1132,183},{3280,1228,117},{3442,1291,202},{3480,1291,202},{3512,1427,202},
 {3540,1427,202},{3660,1488,329},{3810,1552,187},{3970,1632,236},
 {4057,1670,354},{4090,1670,354},{4122,1792,354},{4160,1792,354},
 {4270,1868,567},{4388,1909,746},{4412,1909,746},{4560,1940,1054},
 {4710,2017,1255},{4810,2073,1349},{4910,2148,1481},{4960,2190,1500},{5020,2190,1500}}
D.camps={78,881,1455,2260,2865,3460,4075,4980}
D.names={"Outfitter","Base camp","Glacier","Mirror Lake","High camp","Blue wall","Upper pitch","Kedar Dome"}
D.walls={{3480,3512},{4090,4122}}
D.tiers={
 {name="Yellow",cold=1,air=1,speed=1,charge=150,capacity=4},
 {name="Red",cold=.8,air=.9,speed=1.1,charge=225,capacity=5},
 {name="Black",cold=.65,air=.8,speed=1.2,charge=300,capacity=6},
 {name="Green",cold=.94,air=.98,speed=1.04,charge=150,capacity=4,grade=1},
 {name="Blue",cold=.88,air=.95,speed=1.07,charge=225,capacity=5,grade=2},
 {name="White",cold=.73,air=.85,speed=1.15,charge=300,capacity=6,grade=3}
}
local function smooth(v)
    v=math.clamp(v,0,1)
    return v*v*(3-2*v)
end
-- Cached knots for the voxel columns. No per-voxel search over the route.
local segments={}
for i=2,#D.nodes do
    for x=D.nodes[i-1][1],D.nodes[i][1] do segments[x]=i end
end
function D.sample(d)
    local i=segments[math.floor(d)] or (d<43 and 2 or #D.nodes)
    local a,b=D.nodes[i-1],D.nodes[i]
    local t=math.clamp((d-a[1])/(b[1]-a[1]),0,1)
    return a[2]+(b[2]-a[2])*t,a[3]+(b[3]-a[3])*t
end
local elevations={{0,3583},{84,3800},{327,4200},{546,4600},{832,5000},{1048,5400},{1427,5900},{1792,6400},{2190,6831}}
function D.altitude(y)
    for i=2,#elevations do
        local a,b=elevations[i-1],elevations[i]
        if y<=b[1] then return math.floor(a[2]+(b[2]-a[2])*math.max(0,y-a[1])/(b[1]-a[1])+.5) end
    end
    return 6831
end
function D.ice(d)
    return (d>1660 and d<1750) or (d>3090 and d<3220) or (d>4480 and d<4610)
end
function D.exposure(d,clock)
    if d<280 or d>4920 or math.abs(d-1535)<76 or math.abs(d-4400)<25 then return end
    for _,camp in ipairs(D.camps) do if math.abs(d-camp)<34 then return end end
    for _,wall in ipairs(D.walls) do if d>wall[1]-30 and d<wall[2]+30 then return end end
    for _,v in ipairs(D.faults) do if math.abs(d-v[1])<v[2]+36 then return end end
    local t=clock%39
    if t>=30 and t<36 then return "warn",math.ceil(36-t) end
    if t>=36 then return "gust",math.floor(clock/39)%2==0 and 1 or -1 end
end
-- The terrain under the fixed line follows the surveyed route. Away from
-- it, long spurs use world coordinates so switchbacks never fold the skyline.
local function bump(t)
    return math.max(0,1-t*t)^2
end
-- Snow bridges retain firm central lanes. Coordinates are measured along the route.
D.faults={{1220,11,13},{1370,10,10},{1762,13,9},{3270,15,9},{4660,14,8}}
function D.fatalGap(d,h)
    local floor=D.sample(d)
    if d>=1516 and d<=1556 then return h<floor-8 end
    if h>=floor-15 then return false end
    for _,v in ipairs(D.faults) do
        if math.abs(d-v[1])<=v[2]+23 then return true end
    end
    return false
end
function D.warning(d,side)
    for _,v in ipairs(D.faults) do
        if math.abs(d-v[1])<v[2]+32 then
            if math.abs(side)>v[3]-2 then return "Thin lip • Return to the red line",4 end
            if d>4500 then return "Overhanging snow • Stay between the poles",5 end
            if d>3000 then return "Bergschrund • Cross on the snow saddle",5 end
            return "Icefall • Follow the poles through the cracks",6
        end
    end
end
function D.cover(d,n,axis,h,east,north,original,water)
    local m=Enum.Material
    if d<460 or water then return original end
    -- The painted boot track is narrower than the old exclusion strip.
    -- Preserve ice and gravel without letting the valley grass reach the crest.
    if d<5024 and math.abs(n-axis)<16 then
        if original~=m.Grass then return original end
        return d<630 and m.Pebble or m.Snow
    end
    local grade=math.sqrt(east*east+north*north)
    local exposure=math.clamp(-east*.12+north*.07,-.18,.18)
    local line=.81+math.clamp((h-450)/1350,0,1)*.36+exposure
    if grade>line then return grade>1.42 and m.Rock or m.Slate end
    if d>1110 and d<1820 and n>axis+42 and grade>.36 then return m.Glacier end
    if h<386 and grade>.24 then return m.Pebble end
    return m.Snow
end
-- Survey heights are absolute. Expedition game coordinates remain relative to the gate.
-- Cross sections of three connected arêtes. Coordinates are west, north
-- and lift above the existing survey. Interpolate saddles along each spine.
local function spine(knots)
    local rows={}
    for i=2,#knots do
        local a,b=knots[i-1],knots[i]
        for x=a[1],b[1],2 do
            local t=(x-a[1])/(b[1]-a[1])
            rows[x]={a[2]+t*(b[2]-a[2]),a[3]+t*(b[3]-a[3])}
        end
    end
    return rows
end
local south=spine({
    {3730,-4,0},{3980,16,101},{4160,65,68},{4320,171,175},
    {4510,232,242},{4600,295,208},{4790,424,338},{4910,408,244},
    {5050,457,218},{5160,550,296},{5370,487,88},{5590,385,0}})
local north=spine({
    {3360,1430,0},{3600,1420,155},{3760,1510,273},{3980,1550,207},
    {4070,1580,288},{4270,1670,430},{4330,1680,394},{4410,1690,443},
    {4570,1780,277},{4800,1810,110},{5050,1840,0}})
local cirque=spine({
    {560,820,0},{840,928,104},{1070,954,70},{1300,870,173},
    {1440,890,119},{1700,811,194},{1940,908,79},{2160,932,145},
    {2330,960,103},{2590,897,191},{2880,790,0}})
local function rib(row,d,n,width)
    if not row or math.abs(n-row[1])>width+48 then return 0 end
    local across=n-row[1]-32*math.noise(d/116,1,6)
    local r=math.abs(across)/width
    local grain=d+.32*across
    local channel=math.abs(math.noise(grain/69,n/240,8))
    local tooth=math.noise(d/51,n/59,4)*24+math.noise(grain/18,n/65,3)*7
    local shape=math.max(0,1.01119-math.sqrt(r*r+.0225))/.86119
    return shape*shape*(row[2]*(1+.38*r)+(tooth-69*channel*smooth(r*6))*smooth(row[2]/80))
end
function D.surface(d,n,original,measured)
    if d<55 then return original end
    local y,center=D.sample(d)
    local side=n-center
    local edge=math.abs(side)
    local noise=math.noise

    local terrain=measured or (survey(-8-d,5184+n)-800)
    -- Retain the surveyed outer edge, camp platforms and all route hazards.
    if d>=560 and edge>125 and ((d<=2880 and n>600) or d>=3360) then
        local key=math.floor(d*.5+.5)*2
        local uplift
        if d<2900 then
            uplift=rib(cirque[key],d,n,248)*smooth((n-600)/145)*smooth((1152-n)/145)
        elseif d>3350 then
            uplift=(rib(south[key],d,n,468)*.69+rib(north[key],d,n,560)*.58)
                *smooth((n+192)/165)*smooth((2048-n)/210)
        end
        if uplift and uplift~=0 then terrain=terrain+uplift*smooth((edge-125)/170) end
    end
    -- Outside the walkable cut all weights have converged to the measured
    -- surface. Skip route-only noise, camp, fault and pitch work there.
    if edge>=182 and d>=375 and not (d>1110 and d<1850 and side>0 and side<436)
        and not (d>1860 and d<2680 and n>230) then return terrain end
    local rough=noise(d/114,n/78,7)*6+noise(d/32,n/17,3)*2
    local reach=math.max(edge,d-5020)
    local crest=smooth((d-4120)/370)
    local width=13-crest*5
    local shoulder=smooth((reach-width)/(136+crest*14))
    local depth=math.max(0,reach-width)
    -- A wind-scoured crest, a sheltered eastern flank and two short ice pitches.
    local lip=depth*(.026-crest*(side<0 and .74 or .51))
    local angle=math.min(math.abs(d-3496),math.abs(d-4106))
    local pitch=1-smooth((angle-18)/44)
    -- Wind builds a broad lee shoulder. Oblique runnels descend from the
    -- crest, leaving the central lane, technical lines and camps intact.
    local wind=crest*smooth((depth-12)/48)
    if wind>0 then
        local flutes=math.abs(noise((d+.44*side)/52,n/157,12))
        lip=lip+wind*((side<0 and 9 or 18)-28*flutes+noise(d/85,n/87,3)*11)
    end
    local bench=y+lip*(1-pitch)+rough*smooth(depth/38)
    local route=bench+(terrain-bench)*shoulder
    if d>4570 and d<5140 and edge>18 and edge<182 then
        -- Long broken snow ribs descend diagonally from the last saddle.
        local wave=d+.54*side+12*noise(d/61,n/78,4)
        local spur=39*bump((wave-4900)/64)+26*bump((wave-4760)/49)
            -18*bump((wave-4830)/35)+32*bump((wave-5010)/75)
        route=route+spur*smooth((edge-18)/68)*smooth((182-edge)/57)
            *smooth((d-4570)/106)*smooth((5140-d)/135)
    end
    if d>=5020 then
        local tail=smooth((d-5020)/98)
        route=route+(terrain-route)*tail
    end
    if d>1110 and d<1850 then
        local fan=bump((d-1480)/370)*smooth((side-24)/85)*smooth((436-side)/121)
        route=route+fan*(11*math.sin((d+.35*n)/22)+7*math.sin((d+.31*n)/8))
    end
    for _,v in ipairs(D.faults) do
        local offset=d-v[1]
        if math.abs(offset)<130 then
            local bend=math.clamp(side*.23,-62,62)+5*math.sin(side/19)
            local slit=math.abs(offset-bend)
            local lip=smooth((edge-v[3])/9)*smooth((182-edge)/82)
            route=route-lip*(v[1]>3000 and 89 or 61)*smooth((v[2]+9-slit)/12)
        end
    end
    if d<110 then route=route-4*(1-smooth((d-75)/35)) end
    local localWeight=smooth((d-55-math.max(0,edge-36)*.62)/9)
    localWeight=localWeight+(1-localWeight)*smooth((d-240)/135)
    local h=original+(route-original)*localWeight
    -- Keep the tent platforms level and trim the mountain behind the camps.
    for _,mark in ipairs(D.camps) do
        if math.abs(d-mark)<52 then
            local floor,z=D.sample(mark)
            local dist=math.sqrt((d-mark)^2+(n-z)^2)
            if mark==4980 then
                h=h+(floor-h)*(1-smooth((dist-17)/35))
            else
                -- Rejoin the walking surface at either end of the deck.
                local dx,dz=math.abs(d-mark),math.abs(n-z)
                local apron=smooth((dx-10)/5)*(1-smooth((dz-3)/4))
                local depth=3.5-2.95*apron
                if mark==78 and d<mark then depth=4 end
                local blend=1-smooth(math.max(dx-16,dz-18)/12)
                if mark==3460 or mark==4075 then
                    blend=blend*(1-smooth((d-mark-13)/2))
                end
                h=h+(floor-depth-h)*blend
            end
        end
    end
    if d>1860 and d<2680 then
        -- Glacial cirque, an eroded gravel lip and a deep central bowl.
        local east=(d-2270)/241
        local north=(n-409)/158
        local bay=east+.18*math.sin(north*3.7)+.09*noise(n/67,d/71,2)
        local r=math.sqrt(bay^2+(north+.14*east)^2)
            +.21*bump((d-2381)/66)*bump((n-524)/86)
            -.13*bump((d-2144)/77)*bump((n-324)/65)
            +.066*noise(d/41,n/38,.7)+.04*math.sin(d/38+n/59)
        local shelf=smooth((edge-24)/36)*smooth((n-230)/40)*smooth((1.48-r)/.44)
        if shelf>0 then
            local bed=819+math.clamp((r-1)*109,-48,37)+rough*.16
            h=h+(bed-h)*shelf
            if h<819 and r<1.16 and n>243 then return h,819 end
        end
    end
    if d>=1516 and d<=1556 then
        local f=math.min(1,(d-1516)/7,(1556-d)/7)
        h=h-(78+12*math.sin(n/19))*f*smooth((127-edge)/48)
    end
    if d>1170 and d<1810 and edge>24 then
        local cut=math.abs(d-1332-.48*(n-490)+5*math.sin(n/24))
        h=h-39*bump(cut/15)*smooth((edge-24)/26)*bump((n-525)/258)
    end
    return h
end
function D.clear(s)
    s.tether=nil
    s.lake,s.lakeStage,s.down,s.nextMark,s.rope=0,0,0,nil,nil
    s.oxygen=100
    s.ill=0
end
function D.spawn(s)
    local d=D.camps[s.lakeStage]
    local h,z=D.sample(d)
    return -d,h,-z
end
function D.refill(s)
    s.hp,s.warmth,s.energy,s.food,s.water,s.oxygen,s.ill=100,100,100,100,100,100,0
    s.charge=D.tiers[s.style or s.suit].charge
end
-- An equipped pass is only a preference on disk. Failed checks revert to
-- Basic, retaining supplies until consumed or access can be verified again.
function D.syncPass(s,verified)
    if not s.passStyle then return false end
    local id=verified and s.passStyle or 1
    if s.style==id then return false end
    s.style=id
    s.suit=D.tiers[id].grade or id
    if verified then
        s.charge=math.min(D.tiers[id].charge,s.charge+(s.reserveCharge or 0))
        s.reserveCharge=nil
    else
        s.reserveCharge=math.max(0,s.charge-150)
        s.charge=math.min(150,s.charge)
    end
    return true
end
function D.equip(s,id,verified)
    local tier=D.tiers[id]
    if not tier then return "Choose a kit." end
    local key="owns"..tier.name
    if s.meds+s.snacks+s.bottles>tier.capacity or 1+s.meds*.25+s.snacks*.5+s.bottles>tier.capacity then
        return "Use spare provisions before switching to a smaller pack."
    end
    if id>1 and s[key]~=1 and verified~=true then return "This kit requires a verified pass." end
    s.passStyle=(id>1 and s[key]~=1) and id or nil
    s.reserveCharge=nil
    s.style=id
    s.suit=tier.grade or id
    s.gear=true
    D.refill(s)
    return tier.name.." kit equipped • Ice axe, crampons and harness",true
end
-- Check progress in both directions. Every rope is a mandatory route gate.
function D.update(s,d,h,n,now)
    if s.lake==0 then
        if s.k~=7 or s.branch~=0 or d<48 or d>65 or math.abs(n-37)>10 or math.abs(h)>10 then return end
        s.lake,s.lakeStage,s.down=1,1,0
        D.refill(s)
    end
    if d<46 and math.abs(n-37)<12 and math.abs(h)<12 then D.clear(s) return end
    local y,z=D.sample(d)
    local onBridge=d>=1516 and d<=1556
    local width=d>=4200 and 22 or 48
    if math.abs(d-4980)<40 then width=40 end
    if d<39 or d>5022 or math.abs(n-z)>width or h<y-15 or h>y+26 or (onBridge and h<y-8) then
        return y,true
    end
    local dir=s.down==1 and -1 or 1
    local k=s.lakeStage
    local target=D.camps[k+dir]
    local start=D.camps[k]
    if target then
        if not s.nextMark then s.nextMark=start+dir*80 s.markTime=now end
        if (d-s.nextMark)*dir>=-13 and (d-s.nextMark)*dir<32 and now-s.markTime>1 then
            s.nextMark=s.nextMark+dir*80
            s.markTime=now
        end
        local wall=D.walls[dir==1 and k-5 or k-6]
        if wall and (d-wall[dir==1 and 2 or 1])*dir>5 and s.passed~=k then return y,true end
        if (d-s.nextMark)*dir>34 then return y,true end
        if math.abs(d-target)<13 and (s.nextMark-target)*dir>=0 and (not wall or s.passed==k) then
            s.lakeStage=k+dir
            if s.lakeStage==1 and dir==-1 then
                s.down,s.returns,s.roundTrip=0,s.returns+1,true
            end
            s.nextMark,s.passed=nil,nil
        end
    end
    return y,false,math.floor(math.clamp((d-78)/4902,0,1)*100)
end
function D.expose(s,dt,alt,weather,rest)
    local tier=D.tiers[s.style or s.suit]
    local storm=weather=="Blizzard"
    local effort=s.rope and 1.35 or s.run and 1.2 or 1
    s.oxygen=s.oxygen or 100
    if rest then
        s.oxygen=math.min(100,s.oxygen+dt*6)
        s.warmth=math.min(100,s.warmth+dt*9)
    else
        local cold=(.235+math.max(0,alt-4200)/8800+(storm and .37 or 0))*tier.cold
        local highKit=(s.lakeStage or 0)>=4
        s.warmth=math.max(0,s.warmth-dt*cold*(highKit and .91 or 1))
        if alt>=4400 then
            s.oxygen=math.max(0,s.oxygen-dt*(.21+(alt-4400)/8900)*tier.air*effort*(highKit and .94 or 1))
        end
    end
    if s.oxygen<16 then s.ill=math.min(20,(s.ill or 0)+dt) else s.ill=0 end
    if not rest and (s.oxygen<=0 or s.warmth<=0 or s.water<=0 or s.food<=0) then
        s.hp=math.max(0,s.hp-3*dt)
    end
    return (s.ill>4 and .7 or 1)*(storm and .77 or 1)
end
return D
