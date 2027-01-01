-- Run real page callbacks against lightweight controls.
local callbacks,signals={},{}
local function node()
    local o={UICorner={},AbsoluteSize={X=640,Y=480}}
    function o:FindFirstChildOfClass() return {} end
    function o:ClearAllChildren() end
    function o:Destroy() end
    function o:GetAttribute(k) return self[k] end
    function o:SetAttribute(k,v) self[k]=v end
    function o:GetAttributeChangedSignal(k) return {Connect=function(_,f) signals[k]=f end} end
    o.GetPropertyChangedSignal=o.GetAttributeChangedSignal
    return o
end
local function button(_,x,y,w,h,str,fn)
    callbacks[str]=fn
    return node()
end
local env=setmetatable({UDim2={new=node,fromScale=node,fromOffset=node},UDim={new=node},Vector2={new=node},
 Color3={fromRGB=node},Instance={new=function(k,p) local o=node() p[k]=o return o end},
 Enum={Font={},ApplyStrokeMode={},ScaleType={}},TweenInfo={new=node},
 game={GetService=function() return {Create=function()return {Play=node,Completed={Wait=node}} end} end}},{__index=_G})
local player=node()
player.DisplayName="Tester"
local claims=0
local page=assert(loadfile("src/client/Passport.luau","t",env))()(node(),player,{FireServer=function(_,key) assert(key=="Daily") claims=claims+1 end},node,button,node,node)
for i=1,12 do callbacks["Next ›"]() end
callbacks["‹ Back"]()
callbacks["★  Daily gifts"]()
signals.Gifts()
callbacks.Claim()
assert(claims==0)
player.DailyReady=true
signals.DailyReady()
callbacks.Claim()
assert(claims==1)
print("Passport spread navigation and gift control passed")
local controls={}
local function widget(_,_,name)
    controls[name]=node()
    return controls[name]
end
env.task={delay=function()end,wait=function()end}
local snap="image1"
env.game.GetService=function()return {CaptureScreenshot=function(_,done)done(snap)end,
    Create=function()return {Play=node,Completed={Wait=node}}end}end
local gui=node()
assert(loadfile("src/client/Passport.luau","t",env))()(gui,player,{},widget,button,node,node)
callbacks["Take photo for this page"]()
assert(gui.Enabled)
callbacks["Next ›"]()
callbacks["Next ›"]()
snap="image3"
callbacks["Take photo for this page"]()
callbacks[""]()
assert(controls["Trail album"].Visible and controls["Full photo"].Image=="image3")
callbacks["‹"]()
assert(controls["Full photo"].Image=="image1")
callbacks["›"]()
assert(controls["Full photo"].Image=="image3")
callbacks.Done()
assert(not controls["Trail album"].Visible)
print("Album opens, skips empty pages and closes")
