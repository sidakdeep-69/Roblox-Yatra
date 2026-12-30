-- Run every server prompt with mock positions and a controllable UTC day.
local Progress=dofile("src/server/Progress.luau")
local Trek=dofile("src/server/Trek.luau")
local prompts,states={},{}
local day,clock,writes=20001,10,0
local mt={}
local function V(x,y,z)
    return setmetatable({X=x,Y=y,Z=z,Magnitude=math.sqrt(x*x+y*y+z*z)},mt)
end
function mt.__sub(a,b) return V(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
function mt.__mul(a,b) return V(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
mt.__index={Lerp=function(a,b,t) return V(0,10,a.Z+(b.Z-a.Z)*t) end}
local env=setmetatable({
    Vector3={new=V},CFrame={lookAt=function(a) return a end,new=V},
    Color3={fromRGB=V},Enum={Material={},PartType={}},
    os={time=function()return day*86400 end,clock=function()return clock end},
    Instance={new=function(kind)
        local obj={}
        if kind=="ProximityPrompt" then
            prompts[#prompts+1]=obj
            obj.Triggered={Connect=function(_,fn) obj.action=fn end}
        end
        return setmetatable(obj,{__newindex=function(self,k,v)
            rawset(self,k,v)
            if k=="CFrame" then self.Position=v end
        end})
    end}
},{__index=_G})
local function commit(_,s)
    Progress.record(s,day*86400)
    writes=writes+1
end
local points={}
for i=0,144 do points[i]=V(0,10,-i*36) end
local start=assert(loadfile("src/server/Encounters.luau","t",env))()
local sync=start({},points,states,commit,function(p,text)p.message=text end)
assert(#prompts==21)
local function player(id)
    local p={UserId=id,root={},Character={}}
    function p:GetAttribute(k) return self[k] end
    function p:SetAttribute(k,v) self[k]=v end
    function p.Character:FindFirstChild() return p.root end
    function p.Character:FindFirstChildOfClass() return {Health=100} end
    states[p]=Progress.init(Trek.new())
    return p
end
local function press(p,i,endId,distant)
    local prompt=prompts[(i-1)*3+1+endId]
    p.root.Position=distant and V(999,1,1) or prompt.Parent.Position
    clock=clock+1
    prompt.action(p)
end
local p,q=player(1),player(2)
local s=states[p]
press(p,1,0)
assert(not s.errand)
s.registered=true
press(p,1,0,true)
assert(not s.errand)
press(p,7,0)
assert(not s.errand)
s.fall={}
press(p,1,0)
assert(not s.errand)
s.fall=nil
press(p,1,2)
assert(writes==0)
states[q].registered=true
press(q,1,0)
press(p,1,0)
assert(p.ErrandHint~=q.ErrandHint)
s.k=7
s.stamped,s.visited=true,true
for i=1,7 do
    press(p,i,0)
    local amber,blue=s.errand.amber,s.errand.blue
    if blue and amber then
        press(p,i,1)
        assert(writes==i-1 and p.ErrandHint:find("Blue"))
        press(p,i,2)
    else
        press(p,i,amber and 2 or 1)
        assert(writes==i-1)
        press(p,i,amber and 1 or 2)
    end
    assert(p.ErrandHint=="" and p.ErrandCount==i)
    assert(s.coins==250+25*i and writes==i)
    press(p,i,0)
    press(p,i,1)
    press(p,i,2)
    assert(writes==i)
end
assert(states[q].coins==250 and states[q].errand)
local saved=Progress.encode(s)
assert(saved.errandMask==127 and saved.errandDay==day)
states[p]=Progress.restart(Progress.restore(Trek.new(),saved),Trek.new())
states[p].registered=true
press(p,1,0)
assert(not states[p].errand and writes==7)
day=day+1
sync(p,states[p],day)
sync(q,states[q],day)
assert(p.ErrandCount==0 and q.ErrandHint=="")
press(q,1,1)
assert(writes==7)
press(p,1,0)
press(p,1,1)
press(p,1,2)
assert(writes==8 and states[p].errandMask==1 and p.ErrandCount==1)
print("Wayside jobs verified across seven stops, two players, restart and UTC rollover")
