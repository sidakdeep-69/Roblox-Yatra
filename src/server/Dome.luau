-- Westward distance, local height, north offset. This is a fictional map.
local D={}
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
 {name="Yellow",cost=0,price=0,cold=1,air=1,speed=1,charge=150,capacity=4},
 {name="Red",cost=550,price=80,cold=.8,air=.9,speed=1.1,charge=225,capacity=5},
 {name="Black",cost=1100,price=149,cold=.65,air=.8,speed=1.2,charge=300,capacity=6},
 {name="Green",cost=180,price=39,cold=.94,air=.98,speed=1.04,charge=150,capacity=4,grade=1},
 {name="Blue",cost=350,price=59,cold=.88,air=.95,speed=1.07,charge=225,capacity=5,grade=2},
 {name="White",cost=810,price=109,cold=.73,air=.85,speed=1.15,charge=300,capacity=6,grade=3}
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
    local t=clock%39
    if t>=30 and t<36 then return "warn",math.ceil(36-t) end
    if t>=36 then return "gust",math.floor(clock/39)%2==0 and 1 or -1 end
end
function D.surface(d,n,original)
    if d<55 then return original end
    local y,center=D.sample(d)
    local noise=math.noise
    local side=n-center
    local edge=math.abs(side)
    local rib=1-math.abs(noise(d/117,n/167,3.2))
    local rough=noise(d/39,n/42,7)*17+noise(d/17,n/21,3)*6
    local width=d>4200 and 6 or 15+6*noise(d/65,1.4,3)
    local away=math.max(0,edge-width)
    local mountain=away*(.47+rib*.7)+rough+noise(d/221,n/187,2)*217
    local skirt=side<0 and -away*.98+rough or mountain
    if d>4150 then skirt=-away*1.31+rough end
    local route=y+smooth(away/69)*skirt+math.min(1,edge/13)*noise(d/19,n/29,5)*2
    -- Serrated outer ridge beyond the valley. Preserve an exposed final spine.
    if d>455 and edge>135 then
        local teeth=math.max(0,1-math.abs(edge-445-96*noise(d/200,n/179,4))/320)
        local flutes=1-math.abs(noise(d/114,n/180,3)*1.55)
        local distant=y-225+teeth*(395+206*flutes+116*noise(d/86,n/57,3))+rough
        route=math.max(route,distant)
    end
    if d>5020 then
        local r=d-5020
        route=route-math.min(610,r*1.65)
        local crest=411+54*noise(n/120,3,2)
        local teeth=math.max(0,1-math.abs(r-crest)/255)
        route=route+teeth^1.6*(740+460*noise(n/115,2,4)+160*noise(n/45,d/65,8))
    end
    if d<110 then route=route-4*(1-smooth((d-75)/35)) end
    local t=smooth((d-60)/19)*smooth((n+10)/40)
    if d<425 then t=t*(1-smooth((edge-49)/130)*(1-smooth((d-235)/190))) end
    if d>=425 then t=1 end
    local h=original+(route-original)*t
    -- Keep the tent platforms level and trim the mountain behind the camps.
    for _,mark in ipairs(D.camps) do
        if math.abs(d-mark)<52 then
            local floor,z=D.sample(mark)
            local dist=math.max(math.abs(d-mark),math.abs(n-z))
            if dist<52 then
                local blend=1-smooth((dist-16)/36)
                h=h+(floor-(mark==78 and (4*(1-smooth((d-75)/20))) or .8)-h)*blend
            end
        end
    end
    if d>1860 and d<2680 then
        -- Glacial cirque, an eroded gravel lip and a deep central bowl.
        local r=math.sqrt(((d-2270)/241)^2+((n-409)/158)^2)
            +.066*noise(d/41,n/38,.7)+.04*math.sin(d/38+n/59)
        local shelf=smooth((n-230)/40)*smooth((1.48-r)/.44)
        if shelf>0 then
            local bed=819+math.clamp((r-1)*109,-48,37)+rough*.16
            h=h+(bed-h)*shelf
            if h<818 and r<1.09 and n>250 then return h,819 end
        end
    end
    if d>=1516 and d<=1556 then
        local f=math.min(1,(d-1516)/7,(1556-d)/7)
        h=h-68*f*smooth((92-edge)/30)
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
function D.equip(s,id)
    local tier=D.tiers[id]
    if not tier then return "Choose a kit." end
    local key="owns"..tier.name
    if s.meds+s.snacks+s.bottles>tier.capacity or 1+s.meds*.25+s.snacks*.5+s.bottles>tier.capacity then
        return "Use spare provisions before switching to a smaller pack."
    end
    if id>1 and s[key]~=1 then
        if s.coins<tier.cost then return "Need "..(tier.cost-s.coins).." more coins. Yellow is free." end
        s.coins=s.coins-tier.cost
        s[key]=1
    end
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
        s.warmth=math.max(0,s.warmth-dt*cold)
        if alt>=4400 then
            s.oxygen=math.max(0,s.oxygen-dt*(.21+(alt-4400)/8900)*tier.air*effort)
        end
    end
    if s.oxygen<16 then s.ill=math.min(20,(s.ill or 0)+dt) else s.ill=0 end
    if not rest and (s.oxygen<=0 or s.warmth<=0 or s.water<=0 or s.food<=0) then
        s.hp=math.max(0,s.hp-3*dt)
    end
    return (s.ill>4 and .7 or 1)*(storm and .77 or 1)
end
return D
