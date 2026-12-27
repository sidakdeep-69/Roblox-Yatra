-- Pure progression rules. Only these fields can enter a saved profile.
local Progress={}
local booleans={"registered","gear","danda","repaired","stamped","visited","light","jacket","coat",
    "darshan","finished","stone","ridge","everRepaired","everDelivered"}
local limits={coins=1000000000,meds=4,bottles=4,snacks=4,k=7,delivery=3,album=7,
    trips=1000000,day=1000000,branch=3}
function Progress.init(s)
    for _,key in ipairs(booleans) do s[key]=s[key] or false end
    for key in pairs(limits) do s[key]=s[key] or 0 end
    s.receipts=s.receipts or {}
    return s
end
function Progress.encode(s)
    local out={version=1,layer=s.layer,receipts={}}
    for _,key in ipairs(booleans) do out[key]=s[key] end
    for key in pairs(limits) do out[key]=s[key] end
    for id,product in pairs(s.receipts) do out.receipts[id]=product end
    return out
end
function Progress.valid(d)
    if type(d)~="table" or d.version~=1 or type(d.receipts)~="table" then return false end
    for key in pairs(d) do
        if key~="version" and key~="layer" and key~="receipts" and limits[key]==nil then
            local known=false
            for _,name in ipairs(booleans) do if name==key then known=true break end end
            if not known then return false end
        end
    end
    for _,key in ipairs(booleans) do if type(d[key])~="boolean" then return false end end
    for key,max in pairs(limits) do
        local n=d[key]
        if type(n)~="number" or n%1~=0 or n<0 or n>max then return false end
    end
    for id,product in pairs(d.receipts) do
        if type(id)~="string" or type(product)~="number" or product%1~=0 or product<=0 then return false end
    end
    if d.layer~="none" and not ((d.layer=="jacket" and d.jacket) or (d.layer=="coat" and d.coat)) then return false end
    if d.k<1 or (d.branch>0 and d.k~=7) or (d.finished and d.k~=7) then return false end
    if d.registered and d.k>=2 and not (d.stamped and d.visited) then return false end
    if d.stamped and (not d.registered or d.k<2) then return false end
    if d.meds+d.bottles+d.snacks>4 or d.meds*.25+d.snacks*.5+d.bottles>3 then return false end
    if not d.gear and (d.light or d.danda or d.meds+d.bottles+d.snacks>0) then return false end
    return true
end
function Progress.restore(s,d)
    assert(Progress.valid(d),"Unsupported or damaged Yatra profile")
    for _,key in ipairs(booleans) do s[key]=d[key] end
    for key in pairs(limits) do s[key]=d[key] end
    s.layer=d.layer
    s.receipts={}
    for id,product in pairs(d.receipts) do s.receipts[id]=product end
    return s
end
function Progress.restart(s,fresh)
    local new=Progress.restore(fresh,Progress.encode(s))
    new.k,new.branch,new.delivery=1,0,0
    new.registered,new.stamped,new.visited,new.repaired,new.darshan,new.finished=false,false,false,false,false,false
    return new
end
function Progress.current(s)
    if not s.registered then return 0 end
    if s.finished then return 7 end
    return math.min(s.k,6)
end
function Progress.record(s)
    s.album=math.max(s.album,Progress.current(s))
    s.everRepaired=s.everRepaired or s.repaired
    s.everDelivered=s.everDelivered or s.delivery==3
end
function Progress.finish(s)
    s.darshan=true
    if not s.registered or not s.stamped or s.k~=7 or s.finished then return false end
    s.trips=s.trips+1
    s.finished=true
    Progress.record(s)
    return true
end
function Progress.daily(s,utc)
    local day=math.floor(utc/86400)
    if day<=s.day then return false end
    s.coins=s.coins+50
    s.day=day
    return true
end
-- Sample three ordered sections between gates. A touch at the next gate by
-- itself cannot advance a registered player. Use a wide band for timber detours.
function Progress.observe(s,u,lateral,vertical,now)
    if not s.registered or s.k>=7 or math.abs(lateral)>59 or math.abs(vertical)>16 then return end
    local offset=u-(s.k-1)*24
    if s.leg~=s.k then s.leg=s.k s.sections=0 s.lastSection=now end
    local target=(s.sections+1)*6
    if s.sections<3 and math.abs(offset-target)<=2 and now-s.lastSection>=2 then
        s.sections=s.sections+1
        s.lastSection=now
    end
end
function Progress.ready(s,now)
    return not s.registered or (s.leg==s.k and s.sections==3 and now-s.lastSection>=2)
end
function Progress.badges(s)
    return {FirstSteps=s.album>=1,Seva=s.everDelivered and s.everRepaired,
        Homecoming=s.trips>0,Explorer=s.ridge and s.stone}
end
return Progress
