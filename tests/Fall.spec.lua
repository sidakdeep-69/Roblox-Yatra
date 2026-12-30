-- Exercise the deployed server sequence with a real delay boundary and
-- deterministic hit distances. Engine camera and particles need Studio.
local file=assert(io.open("src/server/Trail.server.luau"))
local source=file:read("*a")
file:close()
local body=assert(source:match("(local function supportAt.-)local function act%("))
assert(loadfile("src/client/FallView.client.luau"))
local vector={}
vector.__index=vector
local function V(x,y,z) return setmetatable({X=x,Y=y,Z=z,Magnitude=10},vector) end
function vector.__add(a,b) return V(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
function vector.__sub(a,b) return V(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
function vector.__mul(a) return a end
local root={Position=V(0,100,0),CFrame=V(0,100,0),Parent=true}
local char={FindFirstChild=function()return root end,FindFirstChildOfClass=function()return {} end}
local p={Character=char,Parent=true,SetAttribute=function(self,k,v) self[k]=v end}
local states={}
local hit,target,time,after,rescued
local service={GenerateGUID=function()return "test" end,Create=function(_,part,info,data)
 target=data.CFrame
 return {Play=function()end}
end}
local env=setmetatable({
 states=states,V=V,rot=V,studio=true,RaycastParams={new=function()return {}end},
 workspace={GetServerTimeNow=function()return 100 end,FallenPartsDestroyHeight=-500,
 Raycast=function() return hit end},
 M={Water="Water"},Enum={EasingStyle={},EasingDirection={},RaycastFilterType={}},
 Climb={release=function()end},game={GetService=function()return service end},
 TweenInfo={new=function()return {} end},task={delay=function(t,cb)time,after=t,cb end},
 rescue=function()rescued=true end
},{__index=_G})
math.clamp=math.clamp or function(n,lo,hi)return math.max(lo,math.min(hi,n))end
local collapse,recover=assert(load(body.."return collapse,recover","fall","t",env))()
for _,case in ipairs({{"Water",41,60.25},{"Ice",87,15.5},{"Ground",2,100},{"Void",0,20}}) do
    hit=nil
    if case[2]>0 then hit={Distance=case[2],Material=case[1]} end
    local s={hp=100}
    states[p]=s
    rescued=false
    collapse(p,s,char,root,case[1]=="Ice")
    assert(s.hp==0 and root.Anchored and target.Y==case[3])
    assert(time>p.FallDuration and not p.RecoveryState)
    recover(p,s,"FreeCamp")
    assert(not rescued)
    after()
    assert(p.RecoveryState=="Camp")
    recover(p,s,"FreeCamp")
    assert(rescued and not root.Anchored and not p.FallUntil)
end
print("Water, ice, ground and void descent, delayed menu and free return passed")
