-- Procedural horizon and altitude culling checks with mock Roblox types.
local vec={}
local mt={}
local function v(x,y,z) return setmetatable({X=x,Y=y,Z=z},mt) end
function vec:Dot(p) return self.X*p.X+self.Y*p.Y+self.Z*p.Z end
function vec:Cross(p) return v(self.Y*p.Z-self.Z*p.Y,self.Z*p.X-self.X*p.Z,self.X*p.Y-self.Y*p.X) end
function mt.__unm(a) return a*(-1) end
function mt.__add(a,b) return v(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
function mt.__sub(a,b) return v(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
function mt.__mul(a,b) return v(a.X*b,a.Y*b,a.Z*b) end
function mt.__div(a,b) return a*(1/b) end
function mt.__index(self,k)
  if k=="Unit" then assert(self.Magnitude>0,"zero normal") return self*(1/self.Magnitude) end
  if k=="Magnitude" then return math.sqrt(self:Dot(self)) end
  return vec[k]
end
local dummy={}
local function node() return setmetatable({},{__index=dummy,__mul=function(a,b) return a end}) end
dummy.new=node dummy.lookAt=node dummy.fromMatrix=node dummy.Angles=node dummy.GetService=node dummy.fromObject=node
dummy.CreateMeshPartAsync=node
dummy.Clone=node
dummy.Destroy=node
game=node() CFrame=dummy Vector3={new=v} Color3={fromRGB=v} Content=dummy
Enum=setmetatable({},{__index=function(_,k)return {} end})
local parts
Instance={new=function(k)
 parts=parts+1
 return node()
end}
math.clamp=function(x,a,b)return math.max(a,math.min(b,x)) end

function vec:Lerp(b,t) return self+(b-self)*t end
local tick
local crown=v(-4988,2700,-5652)
local root={Position=crown}
local player={Character={FindFirstChild=function()return root end},GetAttribute=function(_,key) if key=="lake" then return 1 end end}
local signal={Connect=function(self,cb) tick=cb end}
workspace={GetAttribute=function()return crown end}
game={GetService=function(_,k)return {Heartbeat=signal,TouchEnabled=k=="UserInputService"} end}
dummy.fromScale=node
UDim2=dummy
CFrame.new=node
Random={new=function() return {NextNumber=function(_,a,b) return a and (a+b)/2 or .5 end} end}
math.noise=function(x,y,z)return math.sin(x+y+z)*.47 end
local model
local spans=0
local render
dummy.SetAttribute=function(self,k,v) self[k]=v end
dummy.GetAttribute=function(self,k) return self[k] end
dummy.GetPivot=function() return {Position=v(0,0,0)} end
dummy.PivotTo=function() end
workspace.CurrentCamera={CFrame={Position=crown}}
function warn() end
local function immediate(f) f() end
task={spawn=immediate,wait=function()end}
local triangles,attempts=0,0
local function create()
    attempts=attempts+1
    local vertices={}
    return {
        AddNormal=node,SetFaceNormals=node,AddColor=node,SetFaceColors=node,GetCenter=function() return v(0,0,0) end,
        AddVertex=function(_,p) vertices[#vertices+1]=p return #vertices end,
        AddTriangle=function(_,a,b,c)
            local normal=(vertices[b]-vertices[a]):Cross(vertices[c]-vertices[a])
            assert(normal.Magnitude>.1)
            triangles=triangles+1
            return triangles
        end,
        GetVertices=function() return {} end,Destroy=node
    }
end
Instance.new=function(k)
 parts=parts+1
 if k=="WedgePart" or k=="SpecialMesh" then spans=spans+1 end
 local x=node()
 if k=="Model" then model=x end
 return x
end
player.SetAttribute=dummy.SetAttribute
for _,mode in ipairs({"mobile","desktop","denied","imported","late","recover"}) do
    local mobile=mode=="mobile"
    triangles,attempts=0,0
    local pack
    local probes,clones=0,0
    if mode=="imported" or mode=="late" or mode=="recover" then
        pack={FindFirstChild=function(_,name)
            assert(name:match("^Garhwal%d%d$"))
            return {IsA=function(_,kind) return kind=="MeshPart" end,Clone=function() clones=clones+1 return node() end}
        end}
    end
    game.GetService=function()return {FindFirstChild=function()
        probes=probes+1
        if mode=="late" and probes<6 or mode=="recover" and probes<24 then return nil end
        return pack
    end,RenderStepped={Connect=function(_,f) render=f end},Heartbeat=signal,TouchEnabled=mobile,CreateEditableMesh=(mode=="denied" or mode=="recover") and function() attempts=attempts+1 return nil end or create,CreateMeshPartAsync=node} end
    model=nil
    parts,spans=0,0
    local f=dofile("src/client/CloudSea.luau")
    f(player)
    assert(not render,"skyline must never track camera zoom")
    local baseline=parts
    tick(.2)
    assert(model and model.Parent==workspace and spans==0 and parts-baseline==1+3*(mobile and 22 or 36))
    assert(attempts==((mode=="denied" or mode=="recover") and 1 or pack and 0 or 25) and baseline==0)
    assert(player.HorizonLimited==(mode=="denied"))
    assert(clones==(pack and 25 or 0))
    assert(triangles==(pack and 0 or mode=="denied" and 0 or 12800))
    local n=parts
    root.Position=crown-v(0,290,0)
    tick(.2)
    assert(not model.Parent)
    root.Position=crown
    tick(.2)
    assert(model.Parent==workspace and parts==n)
    print("Summit layer passed",mode,triangles,"triangles, no wall or solid clouds, reuses cached backdrop")
end
