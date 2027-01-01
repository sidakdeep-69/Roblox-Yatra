-- Run the actual bell controller with a clock, simulated streaming and audio loads.
local now,distance,arriving,clipID=0,500,true,nil
local plays,warnings,signals,prompts={},{},{},{}
local function signal(k)
    signals[k]=signals[k] or {Connect=function(self,f) self.fire=f end}
    return signals[k]
end
local function node(id)
    return {GetAttribute=function() return id end,IsDescendantOf=function()return true end,
        Position=setmetatable({},{__sub=function() return {Magnitude=distance} end})}
end
local temple,stop=node(144),node(72)
local player={SetAttribute=function(self,k,v) self[k]=v end,GetAttribute=function()return arriving end,Character={FindFirstChild=function()return {Position={}} end}}
local tags={GetTagged=function()return {temple} end,
    GetInstanceAddedSignal=function()return signal("add")end,GetInstanceRemovedSignal=function()return signal("remove")end}
local group={}
local service={WaitForChild=function()return group end}
local items={Players={LocalPlayer=player},SoundService=service,CollectionService=tags,
    RunService={IsStudio=function()return false end},ReplicatedStorage={FindFirstChild=function()end},
    Debris={AddItem=function()end}}
local workspace={YatraTempleBell=0,YatraWaysideBell=0,GetAttribute=function(self,k)
    if k=="YatraFoley" then return clipID or 78571645220388 end
    return self[k]
end}
function workspace:GetAttributeChangedSignal(k)return signal(k)end
player.GetAttributeChangedSignal=workspace.GetAttributeChangedSignal
local function instance(kind)
    local o={Destroy=function(self)self.Parent=nil end}
    if kind=="ProximityPrompt" then
        prompts[#prompts+1]=o
        o.Triggered=signal("ring"..#prompts)
    else
        o.IsLoaded=true
        o.TimeLength=clipID==99 and 2 or 20
        o.Play=function(self)
            assert(self.Parent==service and self.SoundGroup==group)
            plays[#plays+1]=self
        end
    end
    return o
end
local env=setmetatable({game={GetService=function(_,k)return assert(items[k]) end},workspace=workspace,
    os={clock=function() return now end},Instance={new=instance},NumberRange={new=function(a,b)return {a,b}end},
    task={spawn=function(f)f()end,wait=function(t)
        if t==.18 then coroutine.yield() else now=now+t end
        return t
    end},math=setmetatable({clamp=function(v,a,b)return math.min(b,math.max(a,v)) end},{__index=math}),
    warn=function(msg)warnings[#warnings+1]=msg end},{__index=_G})
local runner=coroutine.wrap(assert(loadfile("src/client/Bells.client.luau","t",env)))
runner()
assert(prompts[1].ActionText=="Ring bell")
distance=120
runner()
assert(#plays==0)
arriving=false
runner()
assert(player.BellStatus=="playing" and #plays==1 and plays[1].Volume<.4 and plays[1].TimePosition==3)
assert(plays[1].PlaybackRegion[2]==9.85 and plays[1].SoundId=="rbxassetid://78571645220388")
distance=20
now=5
runner()
assert(#plays==2 and plays[2].Volume==.86)
signals.ring1.fire()
runner()
signals.ring1.fire()
runner()
assert(#plays==3)
signals.BellStrike.fire()
runner()
assert(#plays==4)
distance=220
runner()
assert(plays[4].Volume==0)
signals.remove.fire(temple)
assert(not prompts[1].Parent and not plays[4].Parent)
distance=8
signals.add.fire(stop)
runner()
assert(plays[5].TimePosition==10 and plays[5].PlaybackRegion[2]==13.82)
clipID=99
signals.YatraFoley.fire()
runner()
assert(plays[6].SoundId=="rbxassetid://9126005605" and #warnings==1)
clipID=123456
signals.BeaconStrike.fire()
assert(plays[7].SoundId=="rbxassetid://123456" and plays[7].TimePosition==10)
workspace.YatraWaysideBell=777
signals.YatraWaysideBell.fire()
runner()
assert(plays[8].SoundId=="rbxassetid://777" and not plays[8].PlaybackRegion)
print("Bell proximity, arrival, prompts, debounce, Darshan, streaming, short-clip fallback and beacon passed")
