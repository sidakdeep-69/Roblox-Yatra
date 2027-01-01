-- Exercise weather transitions at low and high altitude.
local mist={}
local lighting={FindFirstChildOfClass=function() return mist end}
local function noop() end
local services={
    Lighting=lighting,RunService={Heartbeat={Connect=noop},BindToRenderStep=noop,RenderStepped={Connect=noop}},
    UserInputService={TouchEnabled=true},
    TweenService={Create=function(_,target,_,props)return {Play=function() for k,v in pairs(props) do target[k]=v end end} end}
}
local env=setmetatable({
    workspace={GetAttribute=noop},
    game={GetService=function(_,name)return services[name] end},
    Color3={fromRGB=noop},TweenInfo={new=noop},Enum={EasingStyle={},EasingDirection={},RenderPriority={Camera={Value=200}},PartType={}},
    Instance={new=function()return {} end},
    Random={new=function()return {NextNumber=function()return 1 end} end},
    Vector3={new=function()return 1 end}
},{__index=_G})
local signals={}
local player={Weather="Clear",Altitude=3583}
function player:GetAttribute(k) return self[k] end
function player:GetAttributeChangedSignal(k)
    return {Connect=function(_,fn) signals[k]=fn end}
end
local function set(k,v)
    player[k]=v
    if signals[k] then signals[k]() end
end
assert(loadfile("src/client/Sky.luau","t",env))()(player)
for _,height in ipairs({3583,6831}) do
    set("Altitude",height)
    local offset=height>=5050 and .054 or 0
    local scale=height>=5050 and .77 or 1
    for _,row in ipairs({{"Clear",.12,.25},{"Fog",.53,5.3},{"Blizzard",.48,4.4},{"Clear",.12,.25}}) do
        set("Weather",row[1])
        assert(mist.Density==row[2]-offset and mist.Haze==row[3]*scale)
    end
end
set("RidgeStorm","warn")
assert(mist.Density==.57 and mist.Haze==5)
set("RidgeStorm","gust")
assert(mist.Density==.69 and mist.Haze==8)
set("RidgeStorm",nil)
assert(mist.Density==.12-.054 and mist.Haze==.25*.77)
print("Weather, altitude and ridge storm atmosphere transitions passed")
