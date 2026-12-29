-- Cloud scenery must work without imports or dynamic mesh permissions.
Vector3={new=function() end}
CFrame={new=function() end}
Color3={fromRGB=function() end}
local beat,stamp
local services={
    RunService={Heartbeat={Connect=function(_,fn) beat=fn end}},
    UserInputService={TouchEnabled=false}
}
game={GetService=function(_,key) return assert(services[key],key) end}
workspace={GetAttribute=function() return nil end}
local player={GetAttributeChangedSignal=function(_,key)
    assert(key=="SummitView")
    return {Connect=function(_,fn) stamp=fn end}
end}
dofile("src/client/CloudSea.luau")(player)
beat(.2)
stamp()
print("No client mountain dependency on startup")
