-- Pure progression rules. Only these fields can enter a saved profile.
local Progress={}
local booleans={"registered","gear","danda","repaired","stamped","visited","light","jacket","coat",
    "darshan","finished","stone","ridge","everRepaired","everDelivered"}
local limits={coins=1000000000,meds=4,bottles=4,snacks=4,k=7,delivery=3,album=7,
    trips=1000000,day=1000000,branch=3}
-- v1 has no field journal. Keep reading it and upgrade on the next write.
local journal={mode=2,charge=150,guide=3,cleanup=7,spring=1,photoFalls=1,photoPeak=1,
    photoChora=1,photoVasuki=1,lake=2,lakeStage=3,hardWins=1000000,nightWins=1000000}
local optional={giftIndex=7,questDay=1000000,weekStart=200000,weekCount=3,lookChoice=10,ownsPack=1,ownsTools=1,ownsJacket=1,passStyle=6,style=6,ownsGreen=1,ownsBlue=1,ownsWhite=1}
local climb={suit=3,ownsRed=1,ownsBlack=1,down=1,summits=1000000,returns=1000000,mirror=1}
local function default(k) return k=="charge" and 150 or 0 end
function Progress.init(s)
    for k in pairs(climb) do s[k]=s[k] or (k=="suit" and 1 or 0) end
    for k in pairs(journal) do s[k]=s[k] or default(k) end
    for _,key in ipairs(booleans) do s[key]=s[key] or false end
    for key in pairs(limits) do s[key]=s[key] or 0 end
    s.receipts=s.receipts or {}
    return s
end
function Progress.encode(s)
    local out={version=3,layer=s.layer,receipts={}}
    for _,key in ipairs(booleans) do out[key]=s[key] end
    for key in pairs(limits) do out[key]=s[key] end
    for k in pairs(optional) do out[k]=s[k] or (k=="style" and s.suit or 0) end
    for k in pairs(climb) do out[k]=s[k] end
    for k in pairs(journal) do out[k]=math.ceil(s[k]) end
    if s.passStyle then
        out.style,out.suit=1,1
        out.charge=math.ceil(s.charge+(s.reserveCharge or 0))
    end
    for id,product in pairs(s.receipts) do out.receipts[id]=product end
    return out
end
local function savedGrade(d)
    if d.version==3 and (d.passStyle or 0)>1 then
        return ({1,2,3,1,2,3})[d.passStyle]
    end
    return d.suit or 1
end
function Progress.valid(d)
    if type(d)~="table" or (d.version~=1 and d.version~=2 and d.version~=3) or type(d.receipts)~="table" then return false end
    if d.version==3 then
        for k,max in pairs(climb) do
            local n=d[k]
            if type(n)~="number" or n%1~=0 or n<0 or n>max then return false end
        end
        for k,max in pairs(optional) do
            local v=d[k]
            if v~=nil and (type(v)~="number" or v%1~=0 or v<0 or v>max) then return false end
        end
        local id=d.style or d.suit
        if d.passStyle==1 or ((d.passStyle or 0)>1 and (id~=1 or not d.gear)) then return false end
        if ({1,2,3,1,2,3})[id]~=d.suit then return false end
        local owner=({"","ownsRed","ownsBlack","ownsGreen","ownsBlue","ownsWhite"})[id]
        if id~=1 and d[owner]~=1 then return false end
        if d.suit<1 then return false end
        if d.returns>d.summits or (d.down==1 and (d.lake==0 or d.summits==0)) then return false end
    end
    if d.version>=2 then
        for k,limit in pairs(journal) do
            local max=limit
            if d.version==3 then
                if k=="charge" then max=75*(savedGrade(d)+1) elseif k=="lakeStage" then max=8 elseif k=="lake" then max=1 end
            end
            local n=d[k]
            if type(n)~="number" or n%1~=0 or n<0 or n>max then return false end
        end
        if (d.lake==0)~=(d.lakeStage==0) then return false end
        if d.lake>0 and (d.k~=7 or d.branch~=0) then return false end
    end
    for key in pairs(d) do
        if key~="version" and key~="layer" and key~="receipts" and limits[key]==nil and not (d.version>=2 and journal[key]) and not ((d.version==3 and climb[key]) or optional[key]) then
            local known=false
            for _,name in ipairs(booleans) do if name==key then known=true break end end
            if not known then return false end
        end
    end
    for _,key in ipairs(booleans) do if type(d[key])~="boolean" then return false end end
    for key,limit in pairs(limits) do
        local max=limit
        if d.version==3 and (key=="meds" or key=="snacks" or key=="bottles") then max=3+savedGrade(d) end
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
    local cap=3+savedGrade(d)
    if d.meds+d.bottles+d.snacks>cap or d.meds*.25+d.snacks*.5+d.bottles>cap-1 then return false end
    if not d.gear and (d.light or d.danda or d.meds+d.bottles+d.snacks>0) then return false end
    return true
end
function Progress.restore(s,d)
    assert(Progress.valid(d),"Unsupported or damaged Yatra profile")
    for _,key in ipairs(booleans) do s[key]=d[key] end
    for key in pairs(limits) do s[key]=d[key] end
    for k in pairs(journal) do s[k]=d[k] or default(k) end
    for k in pairs(climb) do s[k]=d[k] or (k=="suit" and 1 or 0) end
    for k in pairs(optional) do s[k]=(d.version==3 and d[k]) or (k=="style" and s.suit or 0) end
    if s.passStyle==0 then s.passStyle=nil end
    if s.passStyle then
        s.reserveCharge=math.max(0,s.charge-150)
        s.charge=math.min(150,s.charge)
    end
    -- Retired lookouts have no equivalent safe spawn on the new mountain.
    if d.version<3 then s.lake,s.lakeStage=0,0 end
    s.layer=d.layer
    s.receipts={}
    for id,product in pairs(d.receipts) do s.receipts[id]=product end
    return s
end
function Progress.restart(s,fresh)
    local new=Progress.restore(fresh,Progress.encode(s))
    new.k,new.branch,new.delivery=1,0,0
    new.registered,new.stamped,new.visited,new.repaired,new.darshan,new.finished=false,false,false,false,false,false
    new.lake,new.lakeStage,new.guide,new.mode=0,0,0,0
    new.down=0
    new.charge=75*(new.suit+1)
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
    if s.mode==1 then s.nightWins=s.nightWins+1 elseif s.mode==2 then s.hardWins=s.hardWins+1 end
    Progress.record(s)
    return true
end
Progress.gifts={50,75,100,125,150,200,350}
function Progress.quest(s,utc)
    local day=math.floor(utc/86400)
    if s.preview or s.day~=day or (s.questDay or 0)>=day then return 0 end
    s.questDay=day
    local bonus=s.weekCount==2 and 250 or 0
    s.weekCount=math.min(3,s.weekCount+1)
    s.coins=math.min(1000000000,s.coins+100+bonus)
    return 100+bonus
end
function Progress.daily(s,utc)
    local day=math.floor(utc/86400)
    if day<=s.day then return false end
    s.giftIndex=(s.giftIndex or 0)%7+1
    local week=math.floor((day+3)/7)
    if s.weekStart~=week then s.weekStart,s.weekCount=week,0 end
    s.coins=math.min(1000000000,s.coins+Progress.gifts[s.giftIndex])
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
