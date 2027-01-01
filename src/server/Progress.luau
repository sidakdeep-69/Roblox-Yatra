-- Pure progression rules. Only these fields can enter a saved profile.
local Progress={}
local booleans={"registered","gear","danda","repaired","stamped","visited","light","jacket","coat",
    "darshan","finished","stone","ridge","everRepaired","everDelivered"}
local limits={coins=1000000000,meds=4,bottles=4,snacks=4,k=7,delivery=3,album=7,
    trips=1000000,day=1000000,branch=3}
-- v1 has no field journal. Keep reading it and upgrade on the next write.
local journal={mode=2,charge=150,guide=3,cleanup=7,spring=1,photoFalls=1,photoPeak=1,
    photoChora=1,photoVasuki=1,lake=2,lakeStage=3,hardWins=1000000,nightWins=1000000}
local optional={
    spinDay=1000000,spinSlot=8,winterPin=1,packFinish=2,poleFinish=3,claimStreak=7,expeditionWeek=200000,expeditionMask=7,
    teamDay=1000000,errandDay=1000000,errandMask=127,goalXP=1000000000,guided=1,
    dailyPeriod=1000000,dailyMask=131071,weeklyPeriod=200000,weeklyMask=131071,
    giftIndex=7,questDay=1000000,weekStart=200000,weekCount=3,lookChoice=10,ownsPack=1,ownsTools=1,ownsJacket=1,passStyle=6,style=6,ownsGreen=1,ownsBlue=1,ownsWhite=1}
local climb={suit=3,ownsRed=1,ownsBlack=1,down=1,summits=1000000,returns=1000000,mirror=1}
local function default(k) return k=="charge" and 150 or 0 end
-- The six gate bits are followed by repair, delivery, guiding,
-- darshan and seven errands.
-- Track transitions on the server. A login, a repeat prompt or a new day
-- must never turn a previous stamp into a newly completed objective.
local function activities(s)
    if not s.registered then return 0 end
    return 2^(s.k-1)-1+(s.repaired and 64 or 0)+(s.delivery==3 and 128 or 0)
        +(s.guide==3 and 256 or 0)+(s.finished and 512 or 0)
end
local function count(mask)
    local n=0
    while mask>0 do
        n=n+mask%2
        mask=math.floor(mask/2)
    end
    return math.floor(n)
end
local function gates(m) return count(m%64) end
local function service(m) return count(math.floor(m/64)%8) end
local function finish(m) return math.floor(m/512)%2 end
local function higher(m) return count(math.floor(m/2)%32) end
local function errands(m) return count(math.floor(m/1024)) end
local dailyGoals={
    {"Cross different gates",2,gates},
    {"Repair, deliver or guide",1,service},
    {"Reach Bheembali or a later gate",1,higher},
    {"Help at two stops",2,errands},
}
local weeklyGoals={
    {"Cross different gates",5,gates},
    {"Repair, deliver or guide",2,service},
    {"Finish a registered trek",1,finish},
    {"Help at five stops",5,errands},
}
local function objective(s,period,key,catalog,bonus,events)
    local goal=catalog[period%#catalog+1]
    local when=s[key.."Period"] or 0
    local field=key.."Mask"
    local mask=when==period and (s[field] or 0) or 0
    local before=goal[3](mask)
    if events then
        if when>period or before>=goal[2] then return end
        for _,bit in ipairs(events) do
            if math.floor(mask/bit)%2==0 then mask=mask+bit end
        end
        s[key.."Period"],s[field]=period,mask
        if goal[3](mask)>=goal[2] then
            s.goalXP=math.min(1000000000,(s.goalXP or 0)+bonus)
        end
        return
    end
    local done=before>=goal[2]
    local progress=done and "✓" or (before.."/"..goal[2])
    return progress.."  "..goal[1].."  +"..bonus.." XP"
end
local function recordGoals(s,utc)
    if s.preview then return end
    local day=math.floor(utc/86400)
    local before,after=s._activities or 0,activities(s)
    local errandsNow=s.errandDay==day and (s.errandMask or 0) or 0
    local errandsThen=s._errandDay==day and (s._errandMask or 0) or 0
    s._activities=after
    s._errandDay,s._errandMask=day,errandsNow
    before,after=before+1024*errandsThen,after+1024*errandsNow
    if s.guide==3 then s.guided=1 end
    if before==after then return end
    local events={}
    for i=0,16 do
        local bit=2^i
        if math.floor(before/bit)%2==0 and math.floor(after/bit)%2==1 then
            events[#events+1]=bit
        end
    end
    if #events==0 then return end
    objective(s,day,"daily",dailyGoals,50,events)
    objective(s,math.floor((day+3)/7),"weekly",weeklyGoals,150,events)
end

-- Permanent progress drives XP directly, giving old saves credit without
-- paying twice on replay. Every credited page matches Passport.has().
local titles={{20,"Dome Legend"},{15,"Summit Guide"},{10,"Glacier Scout"},
    {7,"Ridge Walker"},{5,"Trail Keeper"},{3,"Valley Guide"},{1,"Yatri"}}
local function experience(s)
    local pages=s.album+(s.album>=3 and 1 or 0)+(s.stone and 1 or 0)
        +(s.ridge and 1 or 0)+s.mirror+(s.summits>0 and 1 or 0)
    local xp=pages*25+(s.album==7 and 75 or 0)+(pages==12 and 150 or 0)
        +(s.everRepaired and 25 or 0)+(s.everDelivered and 50 or 0)
        +(s.guided==1 and 50 or 0)+count(s.cleanup)*15
        +(s.spring+s.photoFalls+s.photoPeak)*15
        +s.trips*50+s.nightWins*25+s.hardWins*50
        +s.summits*100+s.returns*75+(s.goalXP or 0)
    return xp,pages
end
-- Character resets and admin preview can swap the state for the same Player.
-- Cache only the most recent publication, never the authoritative profile.
local published=setmetatable({},{__mode="k"})
-- Only the checkpoint transition and the actual stamp can add a bit.
function Progress.expedition(s,bit,utc)
    if s.preview or not s.registered or s.lake~=1 then return false end
    local stage=({[1]=4,[2]=7,[4]=8})[bit]
    if not stage or s.lakeStage~=stage or s.down~=(bit==4 and 1 or 0) then return false end
    local week=math.floor((math.floor(utc/86400)+3)/7)
    if week<(s.expeditionWeek or 0) then return false end
    local mask=s.expeditionWeek==week and s.expeditionMask or 0
    if math.floor(mask/bit)%2==1 then return false end
    s.expeditionWeek,s.expeditionMask=week,mask+bit
    if mask+bit==7 then
        s.coins=math.min(limits.coins,s.coins+250)
        return true
    end
    return false
end
function Progress.finishStyle(s,key,id)
    if not s.gear or s.lake~=0 or (id~=0 and id~=1 and id~=2 and not (key=="PoleTint" and id==3 and s.summits>=3)) then return false end
    if id==1 and s.album<3 then return false end
    if id==2 and s.album<7 and s.summits<1 then return false end
    if key=="PackTint" then
        s.packFinish=id
        if s.lookChoice==7 or s.lookChoice==10 then s.lookChoice,s.look=0,0 end
    elseif key=="PoleTint" then
        s.poleFinish,s.danda=id,true
        if s.lookChoice==8 or s.lookChoice==10 then s.lookChoice,s.look=0,0 end
    else return false end
    return true
end
function Progress.publish(p,s,utc)
    local day=math.floor(utc/86400)
    local last=published[p]
    if last and last.state==s and last.day==day and last.revision==s._goalRevision then return end
    local xp,pages=experience(s)
    local level=math.floor(xp/100)+1
    for _,row in ipairs(titles) do
        if level>=row[1] then p:SetAttribute("Title",row[2]) break end
    end
    p:SetAttribute("ExpeditionMask",s.expeditionWeek==math.floor((day+3)/7) and s.expeditionMask or 0)
    p:SetAttribute("PackFinish",s.packFinish or 0)
    p:SetAttribute("PoleFinish",s.poleFinish or 0)
    p:SetAttribute("XP",xp)
    p:SetAttribute("Level",level)
    p:SetAttribute("LevelXP",xp%100)
    p:SetAttribute("NextXP",100)
    p:SetAttribute("DailyGoal",objective(s,day,"daily",dailyGoals,50))
    p:SetAttribute("WeeklyGoal",objective(s,math.floor((day+3)/7),"weekly",weeklyGoals,150))
    local passport=pages.."/12 pages  •  +25 XP each"
    if pages==12 then passport="✓ 12/12 pages  •  +150 XP"
    elseif s.album==7 then passport=pages.."/12 pages  •  All pages +150 XP"
    else passport=passport.."  •  7 stamps +75 XP" end
    p:SetAttribute("PassportGoal",passport)
    published[p]={state=s,day=day,revision=s._goalRevision}
end

function Progress.init(s)
    s.teamDay=s.teamDay or 0
    s.errandDay,s.errandMask=s.errandDay or 0,s.errandMask or 0
    for k in pairs(climb) do s[k]=s[k] or (k=="suit" and 1 or 0) end
    for k in pairs(journal) do s[k]=s[k] or default(k) end
    for _,key in ipairs(booleans) do s[key]=s[key] or false end
    for key in pairs(limits) do s[key]=s[key] or 0 end
    s.receipts=s.receipts or {}
    s._activities=activities(s)
    s._errandDay,s._errandMask=s.errandDay,s.errandMask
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
    end
    -- Preserve untouched full legacy batteries. Once used, save only the
    -- remaining playable charge or rejoining would recharge the torch.
    if s.charge==150 and s.reserveCharge then out.charge=150+s.reserveCharge end
    for id,product in pairs(s.receipts) do out.receipts[id]=product end
    return out
end
-- Historical limits for validating existing profiles, never for runtime stats.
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
    s.reserveCharge=math.max(0,s.charge-150)
    s.charge=math.min(150,s.charge)
    -- Retired lookouts have no equivalent safe spawn on the new mountain.
    if d.version<3 then s.lake,s.lakeStage=0,0 end
    s._activities=activities(s)
    s._errandDay,s._errandMask=s.errandDay,s.errandMask
    if s.guide==3 then s.guided=1 end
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
    new._activities=0
    new.charge=150
    return new
end
function Progress.current(s)
    if not s.registered then return 0 end
    if s.finished then return 7 end
    return math.min(s.k,6)
end
function Progress.record(s,utc)
    s.album=math.max(s.album,Progress.current(s))
    s.everRepaired=s.everRepaired or s.repaired
    s.everDelivered=s.everDelivered or s.delivery==3
    recordGoals(s,utc or os.time())
    s._goalRevision=(s._goalRevision or 0)+1
end
function Progress.finish(s,utc)
    s.darshan=true
    if not s.registered or not s.stamped or s.k~=7 or s.finished then return false end
    s.trips=s.trips+1
    s.finished=true
    if s.mode==1 then s.nightWins=s.nightWins+1 elseif s.mode==2 then s.hardWins=s.hardWins+1 end
    Progress.record(s,utc)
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
function Progress.giftBonus(s,day)
    return s.day==day-1 and math.min(6,s.claimStreak or 0)*10 or 0
end
local spinCoins={25,50,35,75,25,50,35,100}
function Progress.spin(s,utc)
    local day=math.floor(utc/86400)
    if day<=(s.spinDay or 0) then return false end
    s.spinDay=day
    s.spinSlot=math.random(1,#spinCoins)
    local payout=math.min(1000000000-s.coins,spinCoins[s.spinSlot])
    s.coins=s.coins+payout
    return true,payout
end
function Progress.daily(s,utc)
    local day=math.floor(utc/86400)
    if day<=s.day then return false end
    s.giftIndex=(s.giftIndex or 0)%7+1
    local week=math.floor((day+3)/7)
    if s.weekStart~=week then s.weekStart,s.weekCount=week,0 end
    local bonus=Progress.giftBonus(s,day)
    s.claimStreak=1+bonus/10
    local amount=math.floor(Progress.gifts[s.giftIndex]*(100+bonus)/100)
    s.coins=math.min(1000000000,s.coins+amount)
    if day>=20819 and day<20850 then s.winterPin=1 end
    s.day=day
    return true,amount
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

