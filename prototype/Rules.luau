-- Shared previews and server-side simulation. Time is in server seconds.
local R = {top=120, pitch=6, reach=4, swing=1.65, settle=1, braceCost=20}
local holds = {
    rock={cost=13, seconds=2.25},
    ice={cost=22, seconds=1.5},
    crack={cost=31, seconds=.95},
    ledge={cost=0, seconds=1.25},
}

function R.new(seed)
    return {row=0, lane=2, grip=100, seed=seed, rev=0, ready=0, brace=0, untilFall=0}
end

function R.hold(seed,row,lane)
    if row%R.pitch==0 then return "ledge" end
    -- Same deterministic shuffle as the Stage 1 solo lab.
    local n=seed
    for _=1,row+1 do n=(n*48271)%2147483647 end
    local rock=n%3+1
    local crack=(rock+math.floor(n/3)%2)%3+1
    if lane==rock then return "rock" end
    if lane==crack then return "crack" end
    return "ice"
end

function R.wind(s,t)
    if s.row<R.pitch then return 0 end
    local phase=(t+s.seed%13)%16
    if phase>=13 then return 2 end
    if phase>=10 then return 1,math.ceil(13-phase) end
    return 0
end

function R.option(s,lane,t)
    local kind=R.hold(s.seed,s.row+1,lane)
    local hold=holds[kind]
    local cost=hold.cost+math.abs(lane-s.lane)*5+(s.passenger and 9 or 0)
    local seconds=hold.seconds+(s.passenger and .8 or 0)
    local danger
    local needed=cost+(kind=="ledge" and 0 or 1)
    if s.grip<needed then
        danger="Need "..needed.." grip"
    elseif (kind=="crack" or kind=="ice") and R.wind(s,t)==2 then
        danger="Gust"
    end
    return kind,cost,seconds,danger
end

function R.available(s,t)
    return not s.done and not s.finishing and not s.carrier and not s.fall and t>=s.untilFall
end

function R.slip(s,t,reason)
    s.fall=t+R.swing
    s.reason=reason or "Out of grip"
    s.brace,s.ask=0,nil
    s.rev=s.rev+1
    return "slip"
end

function R.tick(s,t,dt)
    if t<s.ready then return end
    if s.finishing then
        s.finishing=nil
        s.done=true
        s.rev=s.rev+1
        return "finish"
    end
    if not R.available(s,t) then return end
    local ledge=s.row%R.pitch==0
    if ledge and s.passenger then return end
    local rate=ledge and 30 or s.brace>t and 15 or -2
    local active=math.min(dt,t-math.max(s.ready,s.untilFall))
    s.grip=math.min(100,math.max(0,s.grip+active*rate))
    if s.grip<=0 and not ledge then return R.slip(s,t) end
end

function R.act(s,t,key,catchDeadline)
    if not R.available(s,t) then return end
    if t<s.ready and not (key=="brace" and catchDeadline and s.ready<=catchDeadline) then return end
    if key=="brace" then
        -- Repeated taps must not postpone recovery or refresh a catch for free.
        if s.brace>t and (not catchDeadline or s.brace>=catchDeadline) then return end
        s.bracedAt=math.max(t,s.ready)
        s.brace=s.bracedAt+2.8
        s.ready=s.bracedAt+.65
        s.rev=s.rev+1
        return "brace"
    end
    if key~=1 and key~=2 and key~=3 then return end
    local kind,cost,seconds,danger=R.option(s,key,t)
    -- A tap sent just before the gust can arrive after the warning expires.
    if danger=="Gust" and R.wind(s,t-.2)~=2 then danger=nil end
    if danger then return R.slip(s,t,danger) end
    s.row,s.lane=s.row+1,key
    s.grip=kind=="ledge" and 100 or s.grip-cost
    s.brace,s.ask=0,nil
    s.ready=t+seconds
    s.rev=s.rev+1
    if s.row==R.top then s.finishing=true end
    local b=s.passenger
    if b then
        b.row,b.lane,b.ready=s.row,s.lane,s.ready
        b.rev=b.rev+1
        if kind=="ledge" then
            b.grip,b.finishing=100,s.finishing
            R.release(s)
        end
    end
    return "move"
end

function R.request(s,t)
    if not R.available(s,t) or s.passenger or t<s.ready or s.row==0 or s.row%R.pitch~=0 then return false end
    s.ask=t+12
    return true
end

function R.carry(a,b,t)
    if a==b or not R.available(a,t) or not R.available(b,t) or a.passenger or b.passenger
        or t<a.ready or t<b.ready or a.row==0 or a.row~=b.row or a.row%R.pitch~=0
        or a.grip<60 or (b.ask or 0)<=t then return false end
    a.passenger,b.carrier=b,a
    a.ask,b.ask=nil,nil
    a.brace,b.brace=0,0
    a.grip=a.grip-15
    a.rev,b.rev=a.rev+1,b.rev+1
    return true
end

function R.release(a)
    local b=a.passenger
    if not b then return end
    b.carrier,a.passenger=nil,nil
    b.row,b.lane,b.ready=a.row,a.lane,a.ready
    b.untilFall=a.untilFall
    -- Leaving a rope during a swing can't turn the fall into a free climb.
    if a.fall then
        b.row=b.row-b.row%R.pitch
        b.untilFall=a.fall+R.settle
        b.grip=100
    end
    a.rev,b.rev=a.rev+1,b.rev+1
end

function R.canReach(a,b,t)
    return b and R.available(b,t) and not b.passenger and math.abs(b.row-a.row)<=R.reach
end

function R.catchDeadline(s,team,t)
    for i,v in ipairs(team) do
        if v==s then
            for _,j in ipairs({i-1,i+1}) do
                local b=team[j]
                if b and b.fall and t<=b.fall and R.canReach(b,s,t) and s.ready<=b.fall then
                    return b.fall
                end
            end
            return
        end
    end
end

-- Resolve against the original deadline even if this frame arrives late.
function R.resolve(s,team,t)
    if not s.fall or t<s.fall then return end
    local deadline=s.fall
    local near,catch
    for i,v in ipairs(team) do
        if v==s then
            for _,j in ipairs({i-1,i+1}) do
                local b=team[j]
                if R.canReach(s,b,deadline) then
                    if b.brace>=deadline and b.bracedAt<=deadline and b.grip>=R.braceCost then
                        catch=b
                        break
                    end
                    if b.row%R.pitch~=0 then near=near or b end
                end
            end
            break
        end
    end
    s.fall=nil
    local checkpoint=s.row-s.row%R.pitch
    local drop=s.row-checkpoint
    local drag
    if catch then
        catch.grip=math.max(1,catch.grip-R.braceCost)
        catch.rev=catch.rev+1
        s.row=math.max(checkpoint,s.row-1)
    else
        s.row=checkpoint
        if near and drop>=3 then
            near.row=near.row-1
            near.grip=math.max(1,near.grip-20)
            near.untilFall=t+.75
            near.rev=near.rev+1
            drag=near
        end
    end
    s.untilFall=t+R.settle
    s.grip=s.row==checkpoint and 100 or 70
    s.reason=nil
    s.rev=s.rev+1
    R.release(s)
    return catch and "caught" or "reset",catch,drag
end
return R
