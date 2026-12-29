-- Exercise weather transitions with and without the distant terrain preview.
local mist={}
local lighting={FindFirstChildOfClass=function() return mist end}
local function noop() end
local services={
    Lighting=lighting,RunService={BindToRenderStep=noop,RenderStepped={Connect=noop}},
    UserInputService={TouchEnabled=true},
    TweenService={Create=function()return {Play=noop} end}
}
local env=setmetatable({
    game={GetService=function(_,name)return services[name] end},
    Color3={fromRGB=noop},TweenInfo={new=noop},Enum={RenderPriority={Camera={Value=200}},PartType={}},
    Instance={new=function()return {} end},
    Random={new=function()return {NextNumber=function()return 1 end} end},
    Vector3={new=function()return 1 end}
},{__index=_G})
local signals={}
local player={Weather="Clear",Altitude=3583,HorizonLimited=true}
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
    for _,limited in ipairs({true,false,true}) do
        set("HorizonLimited",limited)
        assert(lighting.FogEnd==100000 and mist.Parent==lighting)
        set("Weather","Fog")
        assert(lighting.FogEnd==134 and not mist.Parent)
        set("Weather","Blizzard")
        assert(lighting.FogEnd==91 and not mist.Parent)
        set("Weather","Clear")
        assert(lighting.FogEnd==100000 and mist.Parent==lighting)
    end
end
print("Skyline failure and recovery leave weather visibility intact")
set("RidgeStorm","warn")
assert(lighting.FogEnd==87)
set("RidgeStorm","gust")
assert(lighting.FogEnd==47)
set("RidgeStorm",nil)
assert(lighting.FogEnd==100000)
