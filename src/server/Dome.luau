-- Westward distance, local height, north offset. This is a fictional map.
local survey=script and require(script.Parent:WaitForChild("Garhwal")) or dofile("src/server/Garhwal.luau")
local D={survey=survey}
D.nodes={
 {43,0,37},{110,0,37},{310,84,156},{480,130,310},{640,218,207},
 {870,327,389},{892,327,389},{1110,420,585},{1320,489,390},
 {1430,546,454},{1480,546,454},{1670,636,597},{1810,716,495},
 {1930,771,290},{2150,832,204},{2320,832,204},{2470,865,198},
 {2670,941,405},{2850,1048,562},{2880,1048,562},{3130,1156,410},
 {3330,1244,558},{3450,1291,492},{3480,1291,492},{3512,1427,492},
 {3540,1427,492},{3730,1506,608},{3890,1572,428},{4060,1670,318},
 {4090,1670,318},{4122,1792,318},{4160,1792,318},{4388,1909,546},{4412,1909,546},
 {4550,1974,430},{4770,2076,570},{4870,2134,518},{4960,2190,468},{5020,2190,468}}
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
    if water or math.abs(n-axis)<16 or d<460 then return original end
    local grade=math.sqrt(east*east+north*north)
    local exposure=math.clamp(-east*.12+north*.07,-.18,.18)
    local line=.81+math.clamp((h-450)/1350,0,1)*.36+exposure
    if grade>line then return grade>1.42 and m.Rock or m.Slate end
    if d>1110 and d<1820 and n>axis+42 and grade>.36 then return m.Glacier end
    if h<386 and grade>.24 then return m.Pebble end
    return m.Snow
end
function D.surface(d,n,original)
    if d<55 then return original end
    local y,center=D.sample(d)
    local noise=math.noise
    local side=n-center
    local edge=math.abs(side)
    local rough=noise(d/71,n/86,7)*14+noise(d/29,n/33,3)*4
    local upper=smooth((d-3870)/440)
    -- Register the surveyed slopes to the trail. Beyond the shoulder the
    -- height field follows the sampled basin, independent of trail bends.
    local reach=math.max(edge,d-5010)
    local shoulder=smooth((reach-9)/69)
    local crest=smooth((d-4110)/380)
    local a=survey(d,n)
    local b=survey(d+44,n-48)
    local erosion=math.abs(a-b)
    local bench=.5*(select(1,D.sample(d-98))+D.sample(d+98))
    local stone=bench+2.65*a-.91*erosion+rough
    local valley=stone+math.clamp((n-470)*.31,-118,136)
    local high=1935+3.42*a-1.2*erosion+rough
    high=math.clamp(high,1660,2310)
    local ravine=math.abs(math.sin((d+.42*n+1.2*a)/49+.54*math.sin(n/58)+.64*math.sin(d/83)))
    high=high+(12-42*ravine)*smooth((high-1660)/110)
    local basin=valley+(high-valley)*crest
    local ridge=y+rough*shoulder*.42-shoulder*math.min(285,reach*(.44+.62*upper))
    local route=ridge+(basin-ridge)*smooth((reach-38)/178)
    route=route+crest*shoulder*(18-37*ravine)*smooth((route-1660)/100)
    local glacial=bump((d-1490)/498)
    local fluting=math.sin((d+.63*n+a*.6)/28)
    route=route+glacial*shoulder*(142*bump((n-763-23*fluting)/142)
        -95*bump((n-302)/130)+22*fluting+19*math.abs(math.sin((n-d*.32)/21)))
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
    local t=smooth((d-60)/19)
    if d<425 then
        local fade=smooth((d-235)/190)
        t=t*(1-smooth((edge-49)/130)*(1-fade))*(1-(1-smooth((n+10)/40))*(1-fade))
    end
    -- Sink the outermost tile edges into the inversion. The summit view
    -- should never expose a vertical cut where the generated map stops.
    if d>4150 then
        local edgeFade=smooth(math.max((d-5505)/115,(n-967)/115,(-12-n)/112))
        route=route+math.min(0,1830-route)*edgeFade*smooth((d-4150)/340)
    end
    local h=original+(route-original)*t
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
