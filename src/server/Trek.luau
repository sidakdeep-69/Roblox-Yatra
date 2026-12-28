-- Run rules. Progress selects the fields retained across sessions.
local Trek={}
function Trek.new()
    return {coins=250,meds=0,hp=100,warmth=100,coat=false,jacket=false,layer="none",delivery=0,k=1,energy=100,run=false,last=-1,due=os.clock()+26,
        food=100,water=100,snacks=0,bottles=0,registered=false,gear=false,
        danda=false,repaired=false,stamped=false,visited=false,light=false}
end
function Trek.capacity(s) return 3+(s.suit or 1) end
local function carried(s)
    -- Worn hardware affects sprint effort but uses no provision slots.
    local rig=s.lake==1 and ((s.lakeStage or 1)>=4 and 2 or 1) or 0
    return rig+Trek.weight(s)
end
function Trek.weight(s)
    return (s.gear and 1 or 0)+s.snacks*.5+s.bottles+s.meds*.25
end
-- Prices, quantities and weights live on the server. Worn outerwear has
-- a separate slot. Medicine and provisions share the four pack slots.
Trek.catalog={
    {"Paratha",25,"snacks",.5},{"Water",15,"bottles",1},
    {"Medicine",40,"meds",.25},{"Raincoat",120,"coat",0},
    {"Warm jacket",200,"jacket",0},{"Hot Maggi",30,"meal",0}
}
function Trek.buy(s,id)
    local row=Trek.catalog[id]
    if not row or not s.registered then return "Register first." end
    local name,cost,field,kg=table.unpack(row)
    if s.coins<cost then return "You need "..(cost-s.coins).." more coins." end
    if kg>0 then
        if not s.gear then return "Collect the free trek kit first." end
        if s.snacks+s.bottles+s.meds>=Trek.capacity(s) or Trek.weight(s)+kg>Trek.capacity(s) then return "Bag full. Eat or drink first." end
        s[field]=s[field]+1
    elseif field=="meal" then
        if s.food==100 and s.warmth==100 then return "Already fed and warm." end
        s.food=math.min(100,s.food+65)
        s.warmth=math.min(100,s.warmth+45)
    else
        if s[field] then return "You already own this." end
        s[field]=true
        s.layer=field
    end
    s.coins=s.coins-cost
    return name.."  •  −"..cost.." coins"
end
function Trek.rescue(s)
    s.hp,s.warmth,s.food,s.water,s.energy=100,90,85,85,100
    s.run=false
    s.shop=nil
    s.peak=nil
end
function Trek.survive(s,dt,rain,index,moving,sheltered)
    if not s.registered then return end
    local chill=rain and (s.layer=="coat" and .35 or 2.6) or 0
    local cold=math.clamp((index-44)/65,0,1)*1.35
    if s.layer=="jacket" then cold=cold*.18 end
    local change=sheltered and 10 or ((rain or cold>0) and -chill-cold or .65)
    s.warmth=math.clamp(s.warmth+dt*change,0,100)
    local harm=(s.warmth<1 and 3 or 0)+(moving and s.water<1 and 2 or 0)
        +(moving and s.food<1 and 1 or 0)
    s.hp=math.clamp(s.hp+dt*(sheltered and 5 or -harm),0,100)
end
function Trek.contract(s,key)
    if key=="Dispatch" then
        if not s.stamped then return "Show your Jungle Chatti stamp first." end
        if s.delivery==0 then
            s.delivery=1
            return "Meena • Take this bandage parcel to the worker beyond the bridge."
        end
        return "One parcel per yatri. Shukriya!"
    elseif key=="Worker" then
        if s.delivery~=1 then return "Meena at Jungle Chatti sends our supplies." end
        s.delivery=2
        s.coins=s.coins+65
        return "Hari • +65 coins! Please tell the Bheembali medic we’re safe."
    elseif key=="Medic" then
        s.hp=100
        if s.delivery~=2 then return "Bheembali clinic • Free treatment. Rest here, beta." end
        s.delivery=3
        s.coins=s.coins+75
        return "Dr Tara • +75 coins. Dadaji once carried our very first aid kit."
    end
end

function Trek.act(s,key)
    if key=="Register" then
        if s.registered then return "Your Gaurikund stamp is already here." end
        s.k=1
        s.quest=nil
        s.registered=true
        return "Dadaji left one page blank. Collect the stamps on your way to Kedarnath."
    end
    if key=="Rest" or key=="Aid" then
        s.energy=100
        s.warmth=100
        s.hp=100
        return key=="Aid" and "Take it slow, beta. Rest whenever you need." or "Rested at Gauri Lodge  •  Full stamina"
    end
    if key=="Handler" then return "Namaste! My mules are resting. The stone steps are safer in rain." end
    if not s.registered then return "Start at the registration desk left of the Gaurikund gate." end
    if key=="Dispatch" or key=="Worker" or key=="Medic" then return Trek.contract(s,key) end
    if key=="Medicine" then
        if s.meds==0 then return "No medicine. Visit a supply shop." end
        if s.hp==100 then return "Already healthy." end
        s.meds=s.meds-1
        s.hp=math.min(100,s.hp+45)
        return "Medicine • Health restored"
    elseif key=="Layer" then
        if s.coat and s.layer=="none" then s.layer="coat"
        elseif s.jacket and s.layer~="jacket" then s.layer="jacket"
        else s.layer="none" end
        return s.layer=="none" and "No outer layer equipped" or "Wearing "..s.layer
    end
    if key=="Gear" then
        if s.gear then return "Your kit is ready. Open Bag to use it." end
        s.gear=true
        s.danda=true
        return "Pack, torch and danda ready. Choose four supplies at the shops opposite."
    elseif key=="Repair" then
        if s.repaired then return "Rope secured. Shukriya!" end
        s.repaired=true
        s.coins=s.coins+35
        s.energy=100
        return "Seva  •  Rope secured. +35 coins and full stamina."
    elseif key=="Stamp" then
        if s.stamped then return "Your Jungle Chatti memory is in the passport." end
        if not s.visited then return "Visit the waterfall lookout on the way here first." end
        s.stamped=true
        s.k=math.max(s.k,2)
        s.energy=100
        return "Dadaji shared his last paratha here. Turn back to Meena by the lodge."
    elseif key=="Lookout" then
        s.visited=true
        return "A faded note reads, ‘I rested by these falls. Listen for a minute.’"
    end
    if not s.gear then return "Pick up a free pack at Packs & Gear, left of the lodge." end
    if key=="PackFood" or key=="PackWater" then
        local drink=key=="PackWater"
        if s.snacks+s.bottles+s.meds>=Trek.capacity(s) or Trek.weight(s)+(drink and 1 or .5)>Trek.capacity(s) then
            return "Bag full  •  Eat or drink to make space."
        end
        if drink then s.bottles=s.bottles+1 else s.snacks=s.snacks+1 end
        return drink and "Packed one water bottle  •  1 kg" or "Packed one paratha  •  0.5 kg"
    elseif key=="Danda" then
        s.danda=not s.danda
        return s.danda and "Danda equipped  •  Better grip" or "Danda stowed"
    elseif key=="Torch" then
        s.light=not s.light
        return s.light and "Torch on" or "Torch off"
    elseif key=="Eat" then
        if s.snacks<1 then return "No food in your bag." end
        s.snacks=s.snacks-1
        s.food=math.min(100,s.food+48)
        s.energy=math.min(100,s.energy+32)
        return "Paratha  •  Food and energy restored"
    elseif key=="Drink" then
        if s.bottles<1 then return "Refill at the general store or waterfall tea stop." end
        s.bottles=s.bottles-1
        s.water=math.min(100,s.water+55)
        s.energy=math.min(100,s.energy+18)
        return "Water  •  Hydration restored"
    end
end
function Trek.tick(s,dt,moving,climbing,wet,timber,sitting)
    if not s.registered then
        s.energy=math.clamp(s.energy+dt*((s.run and moving) and -12 or 8),0,100)
    elseif moving then
        local effort=(s.run and 8 or 0)+(climbing and 3.8 or .42)+(wet and .54 or 0)
        effort=effort*(1+.11*carried(s))*(s.danda and .74 or 1)
        s.water=math.max(0,s.water-dt*(s.run and 1.1 or .53))
        s.food=math.max(0,s.food-dt*(s.run and .82 or .41))
        if s.food<25 or s.water<25 then effort=effort*1.35 end
        s.energy=s.run and math.max(0,s.energy-dt*effort) or math.min(100,s.energy+dt*3)
    else
        s.energy=math.min(100,s.energy+dt*(sitting and 17 or 8))
    end
    if s.energy<1 or sitting then s.run=false end
    local speed=s.run and 23 or 14

    if timber and not s.danda then speed=math.min(speed,7) end
    return speed*(wet and (s.danda and .95 or .85) or 1)
end
function Trek.hint(s,i,timber)
    if s.registered then
        if s.hp<30 then return "Low health! Use medicine or rest at a camp" end
        if s.warmth<25 then return "Cold! Take chai, sit or change layers" end
        if s.water<20 or s.food<20 then return "Low supplies! Open Bag or stop for food and water" end
        if s.stamped and i>=22 then
            if s.delivery==1 then return "Deliver bandages to Hari beyond the bridge · 3.8 km" end
            if s.delivery==2 then return "Report to the medic at Bheembali · 5.7 km" end
            if s.delivery==3 then return "Seva complete • Follow the trail to the next gate" end
            if i<26 then return "Optional • Meet Meena at the left Jungle Chatti lodge" end
            return i<48 and "Follow the stone path to Bheembali" or "Continue through the next gate to stamp your passport"
        end
    end
    if s.k>1 and not s.registered then return "Exploring  •  Register at Gaurikund for the story" end
    if s.k>1 then return s.stamped and "Jungle Chatti stamped  •  Visit Meena" or "Stamp desk beside the Jungle Chatti gate" end
    if not s.registered then return i<3 and "Register inside the first shop on the left" or "Exploring  •  Register at Gaurikund for the story" end
    if i<3 and not s.gear then return "Left side  •  Collect your kit at Packs & Gear" end
    if i<3 and s.snacks+s.bottles==0 then return "Right side • Visit the supply shop or take free food" end
    if s.energy<15 then return "Rest for a moment, eat, or take chai" end
    if not s.visited then return i>13 and "Return to the lookout at the waterfall tea stop" or "Read Dadaji’s note by the waterfall railing" end
    if timber and not s.repaired then return "Loose rope ahead  •  Hold to help repair it" end
    if i<=15 then return "Left for stone steps  •  Right for timber across the gorge" end
    return "Collect the stamp by the Jungle Chatti gate"
end
-- Signed offsets relative to each crossing. Registered players can always
-- walk the marked side at their normal pace. No forced movement on touch.
-- Shared irregular footprints for scenery and server grip checks.
Trek.patches={Ice={{-3,0,2.6,5},{-2,5,2.3,4},{-4,-7,2,5},{-1,-10,1.65,2.6},{-4,10,1.7,3.4}},
    Boards={{3,0,2.4,3},{2,6,1.8,2.5},{3.6,-8,1.6,4}}}
function Trek.patch(id,x,z)
    for _,v in ipairs(Trek.patches[id]) do
        if ((x-v[1])/v[3])^2+((z-v[2])/v[4])^2<=1 then return true end
    end
    return false
end
function Trek.crossing(s,id,x,z,now,moving)
    local ice=id=="Ice"
    local half=ice and 13 or 16
    if math.abs(z)>62 or math.abs(x)>14 then
        if s.crossing==id then s.crossing=nil end
        return
    end
    if s.crossing~=id then
        s.crossing=id
        s.cautionAt=now
        s.slipped=false
    end
    local hazard=ice and "Ice" or "Weak boards"
    local risky=Trek.patch(id,x,z)
    if math.abs(z)>half then
        if z<0 then return end
        return hazard.." ahead • Slow down"
    end
    if not risky then return "Firm footing" end
    if not s.registered then return hazard.." • Walk carefully" end
    if s.run and moving and now-s.cautionAt>=1.5 and not s.slipped then
        s.slipped=true
        s.run=false
        local cost=s.danda and 6 or 18
        s.energy=math.max(0,s.energy-cost)
        return "Lost footing • −"..cost.." stamina",5
    end
    return hazard.." • Walk carefully",s.danda and 12 or 8
end

function Trek.strike(s,wave,age,x,y,z)
    if not s.registered or s.lastWave==wave or age<5 or age>=7 then return false end
    if x<=0 or x>8 or math.abs(z)>10 or y<0 or y>9 then return false end
    s.lastWave=wave
    s.hp=math.max(0,s.hp-22)
    return true
end
return Trek
