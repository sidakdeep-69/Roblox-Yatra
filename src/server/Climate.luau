-- Weather schedule shared across the server. Altitude and difficulty are personal.
local Climate={}
local fronts={"Fog","Rain","Thunderstorm","Snow"}
function Climate.new(now,rng)
    return {rng=rng,sky="Clear",nextSky=fronts[rng:NextInteger(1,#fronts)],untilTime=now+rng:NextInteger(38,58),
        dark=false,lightChange=now+rng:NextInteger(80,180)}
end
function Climate.force(c,mode,now)
    if mode=="Night" then
        c.dark=true
        c.lightChange=now+60
        return
    end
    if mode=="Clear" then
        c.dark=false
        c.lightChange=now+c.rng:NextInteger(80,180)
    end
    c.sky=mode
    c.nextSky=mode=="Clear" and fronts[c.rng:NextInteger(1,#fronts)] or "Clear"
    c.untilTime=now+30
end
function Climate.tick(c,now)
    if now>=c.lightChange then
        c.dark=not c.dark
        c.lightChange=now+(c.dark and c.rng:NextInteger(45,85) or c.rng:NextInteger(110,215))
    end
    if now>=c.untilTime then
        c.sky=c.nextSky
        if c.sky=="Clear" then
            c.nextSky=fronts[c.rng:NextInteger(1,#fronts)]
            c.untilTime=now+c.rng:NextInteger(38,58)
        else
            c.nextSky="Clear"
            c.untilTime=now+c.rng:NextInteger(19,29)
        end
    end
    return c.sky,c.nextSky,math.ceil(c.untilTime-now)
end
function Climate.localSky(mode,i)
    if i>=96 and mode=="Rain" then return "Snow" end
    if i>=96 and mode=="Thunderstorm" then return "Blizzard" end
    return mode
end
function Climate.night(c)
    return c.dark
end
function Climate.apply(s,dt,sky,night,moving,shelter,summit,mountain)
    local expired=false
    local snow=sky=="Snow" or sky=="Blizzard"
    local wind=sky=="Blizzard" or sky=="Thunderstorm"
    local mult=1
    local hard=s.mode==2
    if s.light then
        s.charge=math.max(0,s.charge-dt*(hard and 1.5 or 1))
        if s.charge==0 then s.light=false expired=true end
    elseif shelter or summit then
        s.charge=math.min(75*((s.suit or 1)+1),s.charge+dt*12)
    end
    if s.registered and not summit and not shelter and not mountain then
        local chill=(night and (s.mode==1 and .67 or .33) or 0)+(snow and .91 or 0)+(wind and .55 or 0)+(sky=="Fog" and .12 or 0)
        if s.layer=="jacket" then chill=chill*.22 elseif s.layer=="coat" then chill=chill*.65 end
        s.warmth=math.max(0,s.warmth-dt*(chill+(hard and .6 or 0)))
        if moving and hard and s.run then s.energy=math.max(0,s.energy-dt*1.1) end
        if snow then mult=s.danda and .91 or .77 end
        if night and not s.light then mult=mult*.9 end
        if sky=="Fog" and s.run then mult=mult*.94 end
    end
    return mult,expired
end
-- A wave can hit only once and only if the player saw advance warning.
function Climate.hit(s,id,start,now,unsafe,y,z)
    local age=now-start
    s.waves=s.waves or {}
    local w=s.waves[id]
    if not w or w.start~=start then
        w={start=start,warned=age<=3.5}
        s.waves[id]=w
    end
    if age<6 then return "warning",math.ceil(6-age) end
    if age>=9 then return "clear" end
    if not s.registered or w.hit or not w.warned or not unsafe or math.abs(z)>12 or y<0 or y>10 then return "active" end
    w.hit=true
    local damage=id=="Avalanche" and 24 or 17
    s.hp=math.max(0,s.hp-damage)
    s.run=false
    s.energy=math.max(0,s.energy-12)
    return "hit",damage
end
return Climate
