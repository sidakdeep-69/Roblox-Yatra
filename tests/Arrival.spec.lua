local f=assert(io.open("src/first/Arrival.client.luau"))
local source=f:read("*a")
f:close()
local function run(slow)
    local now,stage,steps,timeout=0,0,{},false
    local function noop() end
    local function vec(x,y) return {X=x,Y=y} end
    local root={Position={},Anchored=true}
    local gui={AbsoluteSize=vec(360,640)}
    local player={Character={FindFirstChild=function()
        if stage>=3 then return root end
    end}}
    function player:WaitForChild() return gui end
    function player:GetAttribute(k)
        if k=="Health" and stage>=4 then return 100 end
        if k=="MountainLoading" then return stage==5 end
    end
    function player:SetAttribute(k,v)
        assert(k=="YatraArriving")
        steps[#steps+1]=v
    end
    local storage={}
    function storage:FindFirstChild(k)
        if stage>=2 and k=="YatraSpine" then return {GetAttribute=function()return {} end} end
    end
    local screen
    function gui:FindFirstChild(k) return stage>=4 and k=="YatraHUD" end
    local services={Players={LocalPlayer=player},ReplicatedStorage=storage,
        TweenService={Create=function(_,target,info,props)
            if target.Name=="Completed" then
                assert(props.Size.X<1 or stage>=7)
                steps.full=props.Size.X==1
            end
            return {Play=noop}
        end},
        ReplicatedFirst={RemoveDefaultLoadingScreen=function()assert(screen.Parent==gui)end}}
    local function instance(kind)
        local o={AbsoluteSize=gui.AbsoluteSize,GetPropertyChangedSignal=function()return {Connect=noop}end,
            Destroy=function(self)self.destroyed=true end}
        if kind=="ScreenGui" then screen=o end
        return o
    end
    local obj={new=vec,fromScale=vec,fromOffset=vec,fromRGB=vec}
    local env=setmetatable({
        Instance={new=instance},Color3=obj,UDim2=obj,UDim=obj,Vector2=obj,Vector3=obj,ColorSequence=obj,
        ColorSequenceKeypoint=obj,NumberSequence=obj,NumberSequenceKeypoint=obj,RaycastParams={new=function()return {} end},
        TweenInfo=obj,Enum=setmetatable({},{__index=function()return {}end}),
        time=function()return now end,
        game={GetService=function(_,name)return services[name]end,IsLoaded=function()return stage>=1 end},
        workspace={Raycast=function(_,origin,direction,params)
            assert(params.RespectCanCollide and params.IgnoreWater and params.FilterDescendantsInstances[1]==player.Character)
            if stage>=7 then return {} end
        end},
        warn=function(msg,err) assert(msg:find("pending"),err) timeout=true end,
        task={wait=function(t)
            now=now+t
            assert(now<35)
            if not slow then stage=stage+1 end
            root.Anchored=stage<5
        end}
    },{__index=_G})
    assert(load(source,"Arrival","t",env))()
    assert(screen.destroyed and steps[1] and steps[2]==false)
    assert(timeout==slow and steps.full==not slow)
    if not slow then assert(now<3) end
end
run(false)
run(true)
print("Join stages, streamed landing, failsafe and overlay removal passed")
