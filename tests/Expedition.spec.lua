local P=dofile("src/server/Progress.luau")
local T=dofile("src/server/Trek.luau")
local R=dofile("src/server/Routes.luau")
local function fresh() return P.init(T.new()) end
local s=fresh()
local old=P.encode(s)
old.packFinish,old.poleFinish,old.expeditionWeek,old.expeditionMask=nil,nil,nil,nil
s=P.restore(fresh(),old)
assert(s.packFinish==0 and s.poleFinish==0 and s.expeditionMask==0)
assert(not P.finishStyle(s,"PackTint",0))
s.gear=true
for _,bad in ipairs({1,2,0/0,math.huge,"0",{},-1,.5,3}) do assert(not P.finishStyle(s,"PackTint",bad)) end
assert(P.finishStyle(s,"PoleTint",0) and s.danda)
s.album=3
assert(P.finishStyle(s,"PackTint",1) and not P.finishStyle(s,"PoleTint",2))
s.album=7
s.lookChoice=8
assert(P.finishStyle(s,"PoleTint",2) and s.lookChoice==0)
s=P.restore(fresh(),P.encode(s))
assert(s.packFinish==1 and s.poleFinish==2)
s.registered,s.stamped,s.visited,s.k,s.lake,s.lakeStage=true,true,true,7,1,4
local now=20003*86400
local coins=s.coins
s.preview=true
assert(not P.expedition(s,1,now) and s.expeditionMask==0)
s.preview=nil
assert(not P.expedition(s,2,now) and s.expeditionMask==0)
assert(not P.expedition(s,1,now) and s.expeditionMask==1)
s.lakeStage=7
assert(not P.expedition(s,2,now) and s.expeditionMask==3)
s=P.restore(fresh(),P.encode(s))
s.lakeStage,s.down,s.summits=8,1,1
assert(P.expedition(s,4,now) and s.coins==coins+250)
s=P.restore(fresh(),P.encode(s))
assert(not P.expedition(s,4,now) and s.coins==coins+250)
local p={SetAttribute=function(self,k,v) self[k]=v end}
P.publish(p,s,now)
assert(p.ExpeditionMask==7 and p.PoleFinish==2 and p.PackFinish==1)
P.publish(p,s,now+604800)
assert(p.ExpeditionMask==0)
s.lakeStage,s.down=4,0
P.expedition(s,1,now+604800)
assert(s.expeditionMask==1 and not P.expedition(s,1,now))
local bad=P.encode(s)
bad.expeditionMask=8
assert(not P.valid(bad))
math.clamp=function(x,a,b) return math.min(b,math.max(a,x)) end
local ridge={branch=1,ridgeTime=0,ridgeStep=0}
for x=65,333 do
    local y,z=R.sample(x)
    for _,fork in ipairs({{65,100},{258,291}}) do
        if x>=fork[1] and x<=fork[2] then
            local offset=math.sin(math.pi*(x-fork[1])/(fork[2]-fork[1]))
            y,z=y+1.1*offset,z-11.7*offset
        end
    end
    local _,lost=R.update(ridge,x,y+3,z,x)
    assert(not lost,x)
end
assert(ridge.ridgeStep==4 and ridge.branch==3)
print("Weekly ascent, style validation, legacy saves and both ridge detours passed")
