-- Run with texlua from the repository root. Only the procedural geometry is
-- exercised here. Roblox streaming, materials and asset permissions need Studio.
local vec={}
local mt={}
local function v(x,y,z) return setmetatable({X=x,Y=y,Z=z},mt) end
function vec:Dot(p) return self.X*p.X+self.Y*p.Y+self.Z*p.Z end
function vec:Cross(p) return v(self.Y*p.Z-self.Z*p.Y,self.Z*p.X-self.X*p.Z,self.X*p.Y-self.Y*p.X) end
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
game=node() CFrame=dummy Vector3={new=v} Color3={fromRGB=v} Content=dummy
Enum=setmetatable({},{__index=function(_,k)return {} end})
local parts
Instance={new=function(k)
 parts=parts+1
 return node()
end}
math.clamp=function(x,a,b)return math.max(a,math.min(b,x)) end
local file=assert(io.open('src/server/Figures.luau'))
local s=file:read('*a')
file:close()
local template=assert(load((s:gsub('return Figures%s*$','return template'))))()
for _,name in ipairs({'Nandi','Pack mule','Caravan'}) do
 local vertices,faces,colors={}, {}, {}
 local mesh={AddVertex=function(self,p) table.insert(vertices,p) return #vertices end,
  AddTriangle=function(self,a,b,c)
   local normal=(vertices[b]-vertices[a]):Cross(vertices[c]-vertices[a])
   assert(normal.Magnitude>1e-6)
   table.insert(faces,{a,b,c})
   return #faces
  end,
  AddColor=function(self,c) table.insert(colors,c) return #colors end,SetFaceColors=function(self,f,cl) faces[f][4]=cl[1] end,
  AddNormal=node,SetFaceNormals=node,GetCenter=function() return v(.2,3,-.5) end,
  GetVertices=function()
   local ids={}
   for i=1,#vertices do ids[i]=i end
   return ids
  end,
  GetPosition=function(_,id) return vertices[id] end,
  SetPosition=function(_,id,pos)
   assert((vertices[id]-pos-v(.2,3,-.5)).Magnitude<1e-6)
   vertices[id]=pos
  end}
 local p={Name=name,Color=v(111,86,68),GetAttribute=function()return v(184,54,30) end}
 parts=0
 template(p,mesh)
 assert(#vertices>250 and #faces>600 and #faces<3000)
 assert(parts<100)
 parts=0
 template(p,nil)
 assert(parts>150 and parts<500)
 print(name,#faces,"triangles and",parts-1,"fallback parts passed")
end
local vendors=assert(load(s))()
for _,key in ipairs({"Medic","Reunite","Shop","Worker","Meet","Dispatch"}) do
    local count,names=0,{}
    vendors.vendor(function(name,x,y,z,w,h,d,col)
        assert(w>0 and h>0 and d>0 and col and y+h/2<5.9)
        count=count+1
        names[name]=(names[name] or 0)+1
        return {CFrame=node()}
    end,key,v(1,2,3))
    assert(count<=40 and names.Hand==2 and names.Eye==2 and names.Boot==2)
    assert((names.Chestpiece==1)==(key=="Medic" or key=="Reunite"))
    assert((names.Pencil==1)==(key=="Worker" or key=="Shop"))
end
print("Six vendor profiles, canopy clearance and role accessories passed")
