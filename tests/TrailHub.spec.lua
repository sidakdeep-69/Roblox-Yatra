-- Exercise the real UI callbacks without requiring a Roblox player.
local function signal()
    return {Connect=function(self,fn) self.fire=fn end}
end
local function node()
    local obj={signals={},AbsoluteSize={X=660,Y=380}}
    function obj:GetAttributeChangedSignal(k)
        self.signals[k]=self.signals[k] or signal()
        return self.signals[k]
    end
    obj.GetPropertyChangedSignal=obj.GetAttributeChangedSignal
    function obj:GetAttribute(k) return self[k] end
    function obj:SetAttribute(k,v) self[k]=v end
    function obj:FindFirstChild(k) return self[k] end
    return obj
end
local calls,ui={},{}
local function widget(parent,kind,name,x,y,w,h,col,words)
    local o=node()
    o.Text=words
    ui[name]=o
    return o
end
local function button(parent,x,y,w,h,title,fn)
    calls[title]=fn
    return widget(parent,"Button",title,x,y,w,h,nil,title)
end
local player=node()
player.Name="Sidak"
player.CharacterRemoving=signal()
local party={Enabled=true,Parent=true}
local services={Players={GetPlayers=function() return {player} end},ReplicatedStorage=node(),
    ProximityPromptService={Enabled=true},RunService={RenderStepped={Wait=function() end}},
    CollectionService={GetInstanceAddedSignal=signal,GetTagged=function() return {} end}}
local delayed={}
local env=setmetatable({Color3={fromRGB=node,new=node},Vector2={new=node},
    Enum={TextXAlignment={},ScreenshotCaptureResult={Success=1}},
    UDim2={new=node,fromOffset=node,fromScale=node},UDim={new=node},
    Instance={new=node},game={GetService=function(_,k) return assert(services[k],k) end},
    task={delay=function(t,fn) delayed[t]=fn end}},{__index=_G})
local menu=node()
local sent
local remote={FireServer=function(_,k,v) sent={k,v} end}
assert(loadfile("src/client/TrailHub.luau","t",env))()(menu,player,remote,widget,button,node)
calls.Hub()
calls.Forest()
assert(not sent)
player.album=3
calls.Hub()
calls.Forest()
assert(sent[1]=="PackTint" and sent[2]==1)
calls.Summits()
assert(ui.Place1.Text:find("Sidak"))
services.ReplicatedStorage.YatraLeaders=node()
services.ReplicatedStorage.YatraLeaders.Ready=true
services.ReplicatedStorage.YatraLeaders.Row1="@Winner"
calls.Summits()
assert(ui.Place1.Text:find("Winner"))
player.ExpeditionMask=7
calls.Week()
assert(ui.Milestone.Text:find("✓"))
local gui=node()
gui.Enabled=true
gui.Parent=node()
gui.Parent.YatraParty=party
local page,show=assert(loadfile("src/client/Journal.luau","t",env))()(gui,player,widget,button,node)
local function photo()
    show("PhotoDome")
    calls.Photo()
    assert(not gui.Enabled and not party.Enabled and not services.ProximityPromptService.Enabled)
end
local function clean()
    assert(gui.Enabled and party.Enabled and services.ProximityPromptService.Enabled)
    assert(not ui["Camera controls"].Visible)
end
photo()
calls.Cancel()
clean()
photo()
player.signals.FallUntil.fire()
clean()
local ready
services.CaptureService={TakeScreenshotCaptureAsync=function(_,fn)
    assert(not ui["Camera controls"].Visible)
    ready=fn
end,PromptSaveCapturesToGallery=function(_,shots,done) done({saved=true}) end}
photo()
calls["Take photo"]()
ready(1,{})
assert(ui["Take photo"].Text=="Photo saved")
delayed[2]()
clean()
photo()
calls["Take photo"]()
delayed[15]()
ready(1,{})
assert(ui["Take photo"].Text=="Capture timed out")
delayed[2]()
clean()
print("Hub locks, board fallback, weekly tab, clean capture, cancellation, fall and timeout passed")
