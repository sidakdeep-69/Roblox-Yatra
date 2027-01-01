local R=dofile("Rules.luau")
local function at(row,seed)
    local s=R.new(seed or 1)
    s.row=row
    return s
end

local function laneFor(s,kind)
    for i=1,3 do
        if R.hold(s.seed,s.row+1,i)==kind then return i end
    end
    error("Missing "..kind.." above row "..s.row)
end

local a,b,c,d=at(11),at(10),at(10),at(11)
assert(R.act(a,1,"brace")=="brace" and not R.act(a,1.1,2))
assert(not R.act(a,1.7,"brace") and a.ready==1.65)
assert(R.act(a,2,2)=="move" and a.row==12 and a.grip==100)
assert(not R.request(a,2.1))
assert(not R.act(a,4,0) and not R.act(a,4,4) and not R.act(a,4,"bad"))
a=at(11)
a.grip=1
assert(R.act(a,5,1)=="slip")
assert(not R.act(a,6,"brace") and not R.resolve(a,{a},6))
assert(R.resolve(a,{a},7)=="reset" and a.row==6 and a.grip==100)
assert(not R.act(a,7.99,2) and R.act(a,8,2)=="move")

-- The other end of the team cannot reach through the middle player.
a=at(11)
R.slip(a,5)
assert(R.catchDeadline(b,{a,b,c,d},6)==a.fall)
assert(not R.catchDeadline(c,{a,b,c,d},6))
R.act(b,6,"brace")
local action,who=R.resolve(a,{a,b,c,d},7)
assert(action=="caught" and who==b and a.row==10 and b.grip==80)
R.slip(a,15)
local result,_,drag=R.resolve(a,{a,b,c},17)
assert(result=="reset" and drag==b and b.row==9 and c.row==10)
assert(not R.act(b,17.2,2))

-- Bracing before the deadline queues a catch when the current reach ends.
-- Late packets cannot earn a catch, even with a slow heartbeat.
a,b=at(11),at(10)
R.slip(a,5)
b.ready=6.5
assert(not R.act(b,6,"brace"))
assert(R.act(b,6,"brace",R.catchDeadline(b,{a,b},6)))
assert(R.resolve(a,{a,b},7)=="caught")
-- A rest that ends during a swing must not lock out an intentional catch.
a,b=at(11),at(10)
R.act(b,3,"brace")
R.slip(a,5)
assert(R.act(b,5.3,"brace",R.catchDeadline(b,{a,b},5.3)))
assert(not R.act(b,5.4,"brace",R.catchDeadline(b,{a,b},5.4)))
assert(R.resolve(a,{a,b},7)=="caught")
a,b=at(11),at(10)
R.slip(a,5)
R.act(b,6.7,"brace")
assert(R.resolve(a,{a,b},7)=="reset")
a,b,c,d=at(11),at(6),at(9),at(10)
R.slip(a,5)
R.act(b,6,"brace")
R.act(c,6,"brace")
assert(R.resolve(a,{a,b,c,d},7)=="reset")
assert(b.row==6 and c.row==9 and d.row==10)
a,b=at(11),at(8)
R.slip(a,7)
b.grip=2
R.resolve(a,{a,b},9)
assert(b.grip<=2 and b.row==7)

-- Both teammates must be settled and the request must be live.
a,b=at(6),at(6)
assert(not R.carry(a,b,1))
assert(R.request(b,1) and not R.carry(a,b,13))
a.ready=15
assert(R.request(b,14) and not R.carry(a,b,14))
assert(R.request(a,16) and R.carry(a,b,16))
assert(a.grip==85 and not a.ask and not b.ask and not R.act(b,17,1))
local _,cost,seconds=R.option(a,1,16)
local _,soloCost,soloSeconds=R.option(b,1,16)
assert(cost==soloCost+9 and seconds==soloSeconds+.8)
R.tick(a,17,1)
assert(a.grip==85)
assert(R.act(a,17,laneFor(a,"rock"))=="move" and a.row==b.row)
R.slip(a,21)
local unlock=a.fall+R.settle
R.release(a)
assert(not b.carrier and not a.passenger and b.row==6 and not R.act(b,21.1,2))
assert(R.act(b,unlock,2)=="move")

a,b=at(11),at(11)
a.passenger,b.carrier=b,a
R.slip(a,5)
assert(R.resolve(a,{a,b},7)=="reset")
assert(a.row==6 and b.row==6 and b.untilFall==a.untilFall and not b.carrier)
a,b=at(R.top-1),at(R.top-1)
a.passenger,b.carrier=b,a
assert(R.act(a,1,2)=="move" and not b.carrier and b.row==a.row)
for _,s in ipairs({a,b}) do
    assert(s.finishing and not s.done and not R.act(s,6,1))
    assert(not R.tick(s,s.ready-.01,.05))
    assert(R.tick(s,s.ready,.05)=="finish" and s.done)
    assert(not R.tick(s,s.ready+1,.05) and not R.act(s,s.ready+1,1))
end

a=at(7)
a.grip=.1
assert(R.tick(a,2,.2)=="slip")
a=at(6)
assert(R.wind(a,10)==1 and R.wind(a,13)==2)
assert(R.act(a,13,laneFor(a,"ice"))=="slip")
a=at(6)
assert(R.act(a,12.1,laneFor(a,"ice"))=="move")
a=at(6)
assert(R.act(a,13,laneFor(a,"rock"))=="move")

local layouts={}
local minTime,maxTime=math.huge,0
for seed=1,500 do
    local s=R.new(seed)
    local t,route=0,{}
    while not s.done do
        local ledge=(s.row+1)%R.pitch==0
        local pick=ledge and s.lane or laneFor(s,"rock")
        if not ledge then
            laneFor(s,"ice")
            laneFor(s,"crack")
        end
        route[#route+1]=pick
        local _,_,_,danger=R.option(s,pick,t)
        if danger then
            assert(R.act(s,t,"brace")=="brace")
            for j=1,29 do
                t=t+.1
                assert(not R.tick(s,t,.1))
            end
        end
        assert(R.act(s,t,pick)=="move")
        assert(not R.act(s,t+.01,pick))
        t=s.ready
        R.tick(s,t,.05)
        assert(s.row<=R.top)
    end
    layouts[table.concat(route)]=true
    minTime,maxTime=math.min(t,minTime),math.max(t,maxTime)
    assert(s.row==R.top and not R.act(s,t,3))
end
local count=0
for _ in pairs(layouts) do count=count+1 end
print(string.format("Solo: %d unique rock routes in 500 seeds, %.1f–%.1fs without reaction time",count,minTime,maxTime))
assert(count>450)
print("PASS: wind, grip, ledges, catch timing, drag, carry, detach, cooldowns and finish")
