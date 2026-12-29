-- Run the real client pool on an artificial walk through the survey.
local file=assert(io.open("src/client/MarketLife.client.luau"))
local data=file:read("*a")
file:close()
local code=assert(data:match("(local function hillside.-)\nlocal function forest"))
local grove=dofile("src/client/Groves.luau")
local mt={}
local function vector(x,y,z)
    if type(x)=="table" then return x end
    return setmetatable({X=x,Y=y,Z=z},mt)
end
function mt.__mul(a,b)
    if type(b)=="number" then return vector(a.X*b,a.Y*b,a.Z*b) end
    return vector(a.X+b.X,a.Y+b.Y,a.Z+b.Z)
end
local function run(hasMesh)
    local made={}
    local function make()
        local p={}
        made[#made+1]=p
        return p
    end
    local root={}
    local player={Parent=true,Character={FindFirstChild=function()return root end}}
    local level=1
    function player:GetAttribute()return level end
    local state={FindFirstChild=function()end,LocalPlayer=player}
    local service={GetService=function()return state end}
    local env=setmetatable({
        script={Parent={WaitForChild=function()end}},require=function()return grove end,
        game=service,workspace={},V=vector,C=vector,CFrame={Angles=function()return vector(0,0,0)end},
        Color3={fromRGB=vector},Instance={new=make},Enum={Material={Wood="Wood",Grass="Grass"}},
        task={wait=function(t)if t then coroutine.yield() end end}
    },{__index=_G})
    local hillside=assert(load(code.."\nreturn hillside","hillside","t",env))()
    local tree=hasMesh and {Clone=make,Size=vector(0,0,0)}
    local co=coroutine.create(function()hillside(tree,vector(0,0,0))end)
    local previous={}
    local function move(z,l)
        root.Position=vector(0,80,-z)
        level=l
        assert(coroutine.resume(co))
        local current={}
        local count,kept=0,0
        for _,p in ipairs(made) do
            if p.Parent and (hasMesh or p.Material==env.Enum.Material.Wood) then
                local key=p.CFrame.X*65536+p.CFrame.Z
                assert(not current[key],"duplicate tree")
                if previous[key] then
                    assert(previous[key]==p,"retained tree moved slot")
                    kept=kept+1
                end
                current[key]=p
                count=count+1
            end
        end
        previous=current
        local cap=(hasMesh and {145,330,530} or {83,188,300})[l]
        assert(count<=cap)
        if z>5000 then assert(count==0) else assert(count>0) end
        return kept
    end
    move(550,2)
    local kept=move(590,2)
    assert(kept>(hasMesh and 220 or 110))
    move(620,3)
    move(620,1)
    move(2540,1)
    move(9500,2)
    move(550,2)
    assert(#made<=(hasMesh and 530 or 2100))
    print(hasMesh and "Cedar mesh" or "Native fallback","peak children",#made,"retained",kept)
end
run(true)
run(false)

-- Check that streamed lodges match the current weather and time of day.
local pane,chimney={Color="day",Material="Glass",Position=vector(0,0,0)},{Position=vector(2,0,0)}
local added,removed={},{}
local function signal(list,key)return {Connect=function(_,fn)list[key]=fn end}end
local tags={
    GetInstanceAddedSignal=function(_,key)return signal(added,key) end,
    GetInstanceRemovedSignal=function(_,key)return signal(removed,key) end,
    GetTagged=function(_,key)return {key=="YatraWindow" and pane or chimney} end
}
local root={Position=vector(0,0,0)}
function mt.__sub(a,b)return {Magnitude=math.abs(a.X-b.X)}end
local player={Parent=true,Character={FindFirstChild=function()return root end},
    GetAttribute=function(self,key)return self[key] end,
    GetAttributeChangedSignal=function(_,key)return signal(added,key) end}
local co,plume
local stub={new=function()return {}end}
local env=setmetatable({
    tags=tags,game={GetService=function()return {LocalPlayer=player} end},
    Enum={Material={Neon="Neon"}},Color3={fromRGB=vector},Vector3={new=vector},
    NumberRange=stub,NumberSequence=stub,NumberSequenceKeypoint=stub,ColorSequence=stub,
    Instance={new=function()
        plume={Destroy=function(self) self.dead=true end}
        return plume
    end},
    task={spawn=function(fn)co=coroutine.create(fn) end,wait=coroutine.yield}
},{__index=_G})
local fragment=assert(data:match("(%f[%a]do%s+local player=game.-local panes,flues=.+)$"))
assert(load(fragment,"lodge","t",env))()
assert(pane.Material=="Glass" and pane.Color=="day")
player.Night=true
added.Night()
assert(pane.Material=="Neon")
player.Night=false
added.Night()
assert(pane.Material=="Glass" and pane.Color=="day")
assert(coroutine.resume(co) and plume.Enabled)
player.Weather="Thunderstorm"
assert(coroutine.resume(co) and not plume.Enabled)
player.Weather="Clear"
root.Position=vector(999,0,0)
assert(coroutine.resume(co) and not plume.Enabled)
removed.YatraFlue(chimney)
assert(plume.dead)
print("Night panes, daytime restoration and cooking smoke lifecycle passed")
