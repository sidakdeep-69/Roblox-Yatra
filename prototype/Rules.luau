-- Pure simulation. A team shares a course seed. Only the server advances a run.
local R={top=120,pitch=6}
function R.new(seed)
    return {row=0,lane=2,grip=100,seed=seed,ready=0,brace=0,rest=0,untilFall=0}
end
function R.hold(seed,row,lane)
    if row%R.pitch==0 then return "ledge" end
    local safe=1+math.floor((math.sin(seed*17+row*9.71)*10000)%3)
    if lane==safe then return "rock" end
    return (lane+row+seed)%3==0 and "crack" or "ice"
end
function R.cost(s,lane)
    local kind=R.hold(s.seed,s.row+1,lane)
    return (kind=="crack" and 31 or kind=="ice" and 22 or 13)
        +math.abs(lane-s.lane)*5+(s.passenger and 9 or 0)
end
function R.duration(kind)
    return kind=="crack" and .95 or kind=="ice" and 1.5 or 2.25
end
function R.wind(s,t)
    if s.row<6 then return 0 end
    local x=(t+s.seed%13)%16
    if x>=13 then return 2 end
    return x>=10 and 1 or 0
end
function R.available(s,t)
    return not s.done and not s.carrier and not s.fall and t>=s.untilFall
end
function R.tick(s,t,dt)
    if not R.available(s,t) or t<s.ready then return end
    local ledge=s.row%6==0
    local rate=ledge and 30 or s.rest>t and 15 or -2
    s.grip=math.min(100,math.max(0,s.grip+dt*rate))
    if s.grip<=0 and not ledge then return R.slip(s,t) end
end
function R.slip(s,t)
    s.fall=t+1.65
    s.brace,s.rest=0,0
    return "slip"
end
function R.act(s,t,key)
    if not R.available(s,t) or t<s.ready then return end
    if key=="brace" then
        s.brace=t+2.8
        s.rest=t+2.8
        s.ready=t+.65
        return "brace"
    end
    if key~=1 and key~=2 and key~=3 then return end
    local cost=R.cost(s,key)
    local kind=R.hold(s.seed,s.row+1,key)
    if s.grip<cost or (R.wind(s,t)==2 and kind~="ledge" and kind~="rock") then
        return R.slip(s,t)
    end
    s.row,s.lane=s.row+1,key
    s.grip=s.grip-cost
    s.brace,s.rest=0,0
    s.ready=t+R.duration(kind)+(s.passenger and .8 or 0)
    if s.row==R.top then s.done=true end
    return "move"
end
function R.release(a)
    local b=a.passenger
    if not b then return end
    b.carrier,a.passenger=nil,nil
    b.row,b.lane,b.ready=a.row,a.lane,a.ready
    b.grip=math.max(50,b.grip)
end
function R.carry(a,b,t)
    if a==b or not R.available(a,t) or not R.available(b,t) or a.passenger or b.passenger
        or a.row==0 or a.row~=b.row or a.row%6~=0 or a.grip<60 or (b.ask or 0)<=t then return false end
    a.passenger,b.carrier,b.ask=b,a,nil
    a.grip=a.grip-15
    return true
end
-- One adjacent rope segment takes the load. No recursive chain wipes.
function R.resolve(s,team,t)
    if not s.fall or t<s.fall then return end
    s.fall=nil
    local near,catch
    for i,v in ipairs(team) do
        if v==s then
            for _,j in ipairs({i-1,i+1}) do
                local b=team[j]
                if b and R.available(b,t) and not b.passenger and math.abs(b.row-s.row)<=4 then
                    if b.brace>=t and b.grip>=20 then catch=b break end
                    near=near or b
                end
            end
            break
        end
    end
    local checkpoint=s.row-s.row%6
    local drop=s.row-checkpoint
    local drag
    if catch then
        catch.grip=math.max(1,catch.grip-19)
        s.row=math.max(checkpoint,s.row-1)
    else
        s.row=checkpoint
        if near and drop>=3 and near.row%6~=0 then
            near.row=near.row-1
            near.grip=math.max(10,near.grip-20)
            near.untilFall=t+.75
            drag=near
        end
    end
    s.untilFall=t+1
    s.grip=70
    R.release(s)
    return catch and "caught" or "reset",catch,drag
end
return R
