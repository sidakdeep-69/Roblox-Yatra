-- Optional, session-only first leg. Nothing here grants permanent progress.
local Trek={}
function Trek.new()
    return {k=1,energy=100,run=false,last=-1,due=os.clock()+26,
        food=100,water=100,snacks=0,bottles=0,registered=false,gear=false,
        danda=false,repaired=false,stamped=false,visited=false,light=false}
end
function Trek.weight(s)
    return (s.gear and 1 or 0)+s.snacks*.5+s.bottles
end
function Trek.act(s,key)
    if key=="Register" then
        if s.registered then return "Your Gaurikund stamp is already here." end
        s.k=1
        s.quest=nil
        s.registered=true
        return "Dadaji left one page blank. Carry his passport to Jungle Chatti."
    end
    if key=="Rest" or key=="Aid" then
        s.energy=100
        return key=="Aid" and "Take it slow, beta. Rest whenever you need." or "Rested at Gauri Lodge  •  Full stamina"
    end
    if key=="Handler" then return "Namaste! My mules are resting. The stone steps are safer in rain." end
    if not s.registered then return "Start at the registration desk left of the Gaurikund gate." end
    if key=="Gear" then
        if s.gear then return "Your kit is ready. Open Bag to use it." end
        s.gear=true
        s.danda=true
        return "Pack, torch and danda ready. Choose four supplies at the shops opposite."
    elseif key=="Repair" then
        if s.repaired then return "Rope secured. Shukriya!" end
        s.repaired=true
        s.energy=100
        return "Seva  •  You tied the handrail. Full stamina."
    elseif key=="Stamp" then
        if s.stamped then return "Your Jungle Chatti memory is in the passport." end
        if not s.visited then return "Visit the waterfall lookout on the way here first." end
        s.stamped=true
        s.k=math.max(s.k,2)
        s.energy=100
        return "Jungle Chatti • Dadaji shared his last paratha here. I still remember him."
    elseif key=="Lookout" then
        s.visited=true
        return "A faded note reads, ‘I rested by these falls. Listen for a minute.’"
    end
    if not s.gear then return "Pick up a free pack at Packs & Gear, left of the lodge." end
    if key=="PackFood" or key=="PackWater" then
        local drink=key=="PackWater"
        if s.snacks+s.bottles>=4 or Trek.weight(s)+(drink and 1 or .5)>4 then
            return "Bag full  •  Four slots, 4 kg. Eat or drink to make space."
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
    if not s.registered or s.k>1 then
        s.energy=math.clamp(s.energy+dt*((s.run and moving) and -12 or 8),0,100)
    elseif moving then
        local effort=(s.run and 8 or 0)+(climbing and 3.8 or .42)+(wet and .54 or 0)
        effort=effort*(1+.11*Trek.weight(s))*(s.danda and .74 or 1)
        s.water=math.max(0,s.water-dt*(s.run and 1.36 or .81))
        s.food=math.max(0,s.food-dt*(s.run and 1.05 or .57))
        if s.food<25 or s.water<25 then effort=effort*1.35 end
        s.energy=math.max(0,s.energy-dt*effort)
    else
        s.energy=math.min(100,s.energy+dt*(sitting and 17 or 8))
    end
    if s.energy<1 or sitting then s.run=false end
    local speed=s.run and 23 or 14
    if s.energy<10 and s.registered and s.k==1 then speed=9 end
    if timber and not s.danda then speed=math.min(speed,7) end
    return speed*(wet and (s.danda and .95 or .85) or 1)
end
function Trek.hint(s,i,timber)
    if s.k>1 and not s.registered then return "Exploring  •  Register at Gaurikund for the story" end
    if s.k>1 then return s.stamped and "Jungle Chatti stamped  •  A1 complete" or "Stamp desk beside the Jungle Chatti gate" end
    if not s.registered then return i<3 and "Register inside the first shop on the left" or "Exploring  •  Register at Gaurikund for the story" end
    if i<3 and not s.gear then return "Left side  •  Collect your kit at Packs & Gear" end
    if i<3 and s.snacks+s.bottles==0 then return "Right side  •  Pack parathas and water" end
    if s.energy<15 then return "Rest for a moment, eat, or take chai" end
    if not s.visited then return i>13 and "Return to the lookout at the waterfall tea stop" or "Read Dadaji’s note by the waterfall railing" end
    if timber and not s.repaired then return "Loose rope ahead  •  Hold to help repair it" end
    if i<=15 then return "Left for stone steps  •  Right for timber across the gorge" end
    return "Collect the stamp by the Jungle Chatti gate"
end
return Trek
