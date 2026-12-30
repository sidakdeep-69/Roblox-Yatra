local P=dofile("src/server/Progress.luau")
local T=dofile("src/server/Trek.luau")
local function fresh() return P.init(T.new()) end
local function roundtrip(s)
    local d=P.encode(s)
    assert(P.valid(d) and not d._activities and not d._goalRevision)
    return P.restore(fresh(),d)
end
local p={writes=0}
function p:SetAttribute(k,v)
    self[k]=v
    self.writes=self.writes+1
end
local function record(s,day)
    P.record(s,day*86400)
    P.publish(p,s,day*86400)
    assert(p.LevelXP==p.XP%100 and p.Level==math.floor(p.XP/100)+1 and p.NextXP==100)
end
local function begin(s,day)
    T.act(s,"Register")
    T.act(s,"Lookout")
    T.act(s,"Stamp")
    record(s,day)
end
-- Day 28 and week 4 both ask for different gates.
local s=fresh()
record(s,28)
assert(p.XP==0 and p.Title=="Yatri")
begin(s,28)
assert(p.XP==50 and p.DailyGoal:find("1/2") and p.WeeklyGoal:find("1/5"))
s=roundtrip(s)
s=P.restart(s,fresh())
begin(s,28)
assert(p.XP==50 and p.DailyGoal:find("1/2"))
s.k=3
record(s,28)
assert(p.XP==150 and p.DailyGoal:find("✓") and p.Level==2)
local writes=p.writes
P.publish(p,s,28*86400+10)
assert(p.writes==writes)
s.k=6
record(s,28)
assert(s.goalXP==200 and p.WeeklyGoal:find("✓"))
s=roundtrip(s)
s.k=7
record(s,28)
assert(s.goalXP==200)
assert(P.finish(s,28*86400))
record(s,28)
assert(p.XP==525 and p.PassportGoal:find("8/12"))
s.mirror,s.ridge,s.stone,s.summits=1,true,true,1
record(s,28)
assert(p.XP==875 and p.PassportGoal:find("✓"))
s=roundtrip(s)
record(s,28)
assert(p.XP==875)
P.publish(p,s,29*86400)
assert(p.DailyGoal:find("0/1") and p.WeeklyGoal:find("✓"))
s.repaired=true
record(s,29)
assert(s.goalXP==250)
record(s,29)
assert(s.goalXP==250)
-- Service awards require two separate activities for the week.
s=fresh()
begin(s,33)
T.act(s,"Repair")
record(s,33)
assert(s.goalXP==50 and p.WeeklyGoal:find("1/2"))
s=roundtrip(s)
for _,key in ipairs({"Dispatch","Worker","Medic"}) do T.act(s,key) record(s,33) end
assert(s.goalXP==200 and p.WeeklyGoal:find("✓"))
-- A completed save cannot earn a gate bonus just by logging in.
s.k=7
record(s,38)
assert(s.goalXP==250)
s=roundtrip(s)
record(s,42)
assert(s.goalXP==250 and p.DailyGoal:find("0/1"))
assert(P.finish(s,42*86400))
record(s,42)
assert(s.goalXP==400 and p.WeeklyGoal:find("✓"))
-- Fresh errands on a different day still count each stop only once per week.
s=fresh()
begin(s,47)
s.teamDay=47
s.errandDay,s.errandMask=47,3
record(s,47)
assert(s.goalXP==50 and p.WeeklyGoal:find("2/5"))
s=P.restart(s,fresh())
assert(s.teamDay==47 and s.errandDay==47 and s.errandMask==3)
T.act(s,"Register")
s.errandDay,s.errandMask=48,3
record(s,48)
assert(p.WeeklyGoal:find("2/5"))
s.errandMask=31
record(s,48)
assert(s.goalXP==200)
local d=P.encode(s)
for _,key in ipairs({"dailyPeriod","dailyMask","weeklyPeriod","weeklyMask","goalXP","teamDay","errandDay","errandMask","guided"}) do
    local old=d[key]
    d[key]=-1
    assert(not P.valid(d))
    d[key]=old
end
d.weeklyMask=131072
assert(not P.valid(d))
d=P.encode(s)
d.goalXP,d.dailyPeriod,d.weeklyPeriod,d.dailyMask,d.weeklyMask=nil,nil,nil,nil,nil
s=P.restore(fresh(),d)
record(s,48)
assert(s.goalXP==0 and p.WeeklyGoal:find("0/5"))
s.preview=true
s.errandMask=127
record(s,48)
assert(s.goalXP==0)
print("XP, titles, passport rewards, UTC goals, replay, migration and save validation passed")
