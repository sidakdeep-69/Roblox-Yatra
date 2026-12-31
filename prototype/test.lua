local R=dofile("Rules.luau")
local function at(row)
    local s=R.new(1)
    s.row=row
    return s
end
local a,b,c=at(11),at(10),at(10)
assert(R.act(a,1,"brace")=="brace" and not R.act(a,1.1,2))
assert(R.act(a,2,2)=="move" and a.row==12)
a=at(11)
a.grip=1
assert(R.act(a,5,1)=="slip")
assert(not R.act(a,6,"brace") and not R.resolve(a,{a},6))
assert(R.resolve(a,{a},7)=="reset" and a.row==6 and a.grip==70)
a=at(11)
R.slip(a,5)
R.act(b,6,"brace")
local action,who=R.resolve(a,{a,b},7)
assert(action=="caught" and who==b and a.row==10 and b.grip==81)
R.slip(a,15)
local result,_,drag=R.resolve(a,{a,b,c},17)
assert(result=="reset" and drag==b and b.row==9 and c.row==10)
a,b=at(6),at(6)
assert(not R.carry(a,b,1))
b.ask=4
assert(R.carry(a,b,2) and a.grip==85 and not R.act(b,3,1))
assert(R.cost(a,1)==R.cost(b,1)+9)
a.row=12
R.release(a)
assert(not b.carrier and not a.passenger and b.row==12)
a=at(7)
a.grip=.1
assert(R.tick(a,2,.2)=="slip")
a=at(6)
assert(R.wind(a,10)==1 and R.wind(a,13)==2)
for i=1,3 do
    if R.hold(1,7,i)~="rock" then assert(R.act(a,13,i)=="slip") break end
end
for seed=1,500 do
    local s=R.new(seed)
    local t=0
    while not s.done do
        local pick
        for i=1,3 do
            local k=R.hold(seed,s.row+1,i)
            if k=="rock" or k=="ledge" then pick=i end
        end
        assert(pick)
        if s.grip<R.cost(s,pick) then
            assert(R.act(s,t,"brace")=="brace")
            for j=1,26 do t=t+.1 R.tick(s,t,.1) end
        end
        assert(R.act(s,t,pick)=="move")
        t=s.ready
    end
    assert(s.row==120 and not R.act(s,t,3))
end
print("PASS: 500 solo layouts, grip, wind, cooldown, reset, catch, drag, carry, finish")
