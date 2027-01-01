-- Portable smoke test. Stub transforms, synthetic noise and voxel counts
-- cannot establish visual quality, engine collision or frame rate.
local function read(path)
    local stream=assert(io.open(path))
    local text=stream:read("*a")
    stream:close()
    return text
end
local stub=[==[
local obj={}
local mt={__index=obj}
function obj.new(x,y,z) return setmetatable({X=x or 0,Y=y or 0,Z=z or 0,Magnitude=40},mt) end
function mt.__add(a,b) return obj.new(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
function mt.__sub(a,b) return obj.new(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
function mt.__div(a,b) return obj.new(a.X/b,a.Y/b,a.Z/b) end
mt.__mul=function(a,b)return a end
function obj:Lerp(b,t)return obj.new(self.X+(b.X-self.X)*t,self.Y+(b.Y-self.Y)*t,self.Z+(b.Z-self.Z)*t) end
obj.Position=obj.new(0,1,2)
obj.FindFirstChild=function()end
obj.FindFirstChildOfClass=function()end
obj.Parent=obj
script=obj
for _,k in ipairs({'NumberRange','ColorSequence','NumberSequence','NumberSequenceKeypoint'}) do _G[k]=obj end
obj.IsStudio=function()return true end
obj.SetAttribute=function(self,key,val)
 if self.Name=="YatraSpine" then self[key]=val end
end
obj.Create=obj.new
obj.Play=function()end
obj.RenderStepped=obj
TweenInfo=obj
function obj:PointToObjectSpace(p)return p-self end
function obj:VectorToObjectSpace(p)return p end
obj.Angles=obj.new
obj.fromRGB=obj.new
obj.lookAt=obj.new
obj.fromScale=obj.new
obj.WaitForChild=obj.new
obj.GetAttribute=function()end
obj.GetAttributeChangedSignal=obj.new
obj.Connect=function()end
obj.GetPlayers=function()return {} end
obj.GetService=function()return obj end
obj.NextNumber=function(_,a,b)return (a+b)/2 end
obj.NextInteger=function(_,a,b)return math.floor((a+b)/2) end
for _,k in ipairs({'PlayerAdded','PlayerRemoving','OnServerEvent','Triggered','Terrain','LocalPlayer','Activated','InputBegan'})do obj[k]=obj end
for _,k in ipairs({'Instance','CFrame','Color3','UDim2','Vector3','Vector2','workspace','game','Random','Region3'})do _G[k]=obj end
CFrame=setmetatable({new=function(x,y,z) if type(x)=="table" and x.X then return obj.new(x.X,x.Y,x.Z) end return obj.new(x,y,z) end},{__index=obj})
Enum=setmetatable({},{__index=function(_,k)return setmetatable({},{__index=function(_,s)return s end}) end})
math.noise=function(x,z,w)return math.sin(x+z+w)*.55 end
math.clamp=function(a,b,c)return math.min(c,math.max(a,b))end
local tiles,visited,cells=0,{},0
local wetGrid={}
Region3={new=function(a,b) return {min=a,max=b} end}
function obj:WriteVoxels(r,res,m,o)
 assert(r.min.Y%4==0 and r.max.Y%4==0,"off-grid voxel write")
 assert(#m==16 and #m[1][1]==16 and #m[1]>0)
 local key=r.min.X..","..r.min.Z
 assert(not visited[key],"duplicate tile "..key)
 assert(#m[1]==(r.max.Y-r.min.Y)/4 and #o[16]==#m[1])
 -- Record actual water cells before the renderer reuses its buffers.
 if r.min.X>=-384 and r.min.X<384 and r.min.Z>=-5120 and r.min.Z<0 then
    for i=1,16 do
        local x=r.min.X+4*i-2
        for j,row in ipairs(m[i]) do
            for k=1,16 do
                if row[k]=="Water" and o[i][j][k]>0 then
                    local z=r.min.Z+4*k-2
                    local y=r.min.Y+4*j-2
                    wetGrid[z]=wetGrid[z] or {}
                    local column=wetGrid[z][x] or {lo=y,hi=y}
                    column.hi=y
                    wetGrid[z][x]=column
                end
            end
        end
    end
 end
 visited[key]=true
 cells=cells+#m[1]*256
 tiles=tiles+1
end
task={defer=function(f,a)f(a)end,wait=function()return .1 end,spawn=function(f)if tiles==0 then coroutine.resume(coroutine.create(function()end))end end}

obj.BindToClose=function() end
obj.UpVector=obj.new(0,1,0)
obj.Unit=obj.new(1,0,0)
obj.AbsoluteSize=obj.new(800,600,0)
obj.PromptButtonHoldBegan=obj
obj.PromptButtonHoldEnded=obj
obj.Heartbeat=obj
obj.OnClientEvent=obj
obj.AddTag=function()end
obj.GetTagged=obj.GetPlayers
obj.GetInstanceAddedSignal=obj.new
obj.GetInstanceRemovedSignal=obj.new
obj.GetPropertyChangedSignal=obj.new
obj.fromOffset=obj.new
UDim=obj
obj.newOrigin=obj.new
local names={}
obj.WaitForChild=function(_,name) if name=="YatraBag" then return obj end return name end
local function require(name) assert(names[name],name) return names[name] end
]==]
for _,name in ipairs({'TrailStats','Encounters','Party','CommerceConfig','Commerce','Figures','Progress','ProfileStore','BadgeIds','Routes','Drainage','Garhwal','Dome','Climb','Alpine','Field','Climate','Highlands','Slides','Summit','Market','TrailVillages','A1Environment','Trek','Outfit','Sessions','Relief'}) do
    stub=stub..'\nnames["'..name..'"]=(function()\n'..read("src/server/"..name..".luau")..'\nend)()\n'
end
local src=read("src/server/Trail.server.luau")
local loop=assert(src:find("while true do\n    local dt",1,true))
src=src:sub(1,loop-1):gsub("task%.spawn%(function%(%)%s+local ok,reason=pcall%(valley%).-\n    end%)","valley()")
local checks=[==[
do
 local oldKit,oldCommerce=kit,commerce
 local root,hum={}, {Health=100}
 local char={FindFirstChild=function() return root end,FindFirstChildOfClass=function() return hum end}
 local player={Character=char}
 local s={}
 states[player]=s
 local calls=0
 local event,guard
 kit={FireClient=function(_,p,key) assert(p==player) event=key end}
 commerce={support=oldCommerce.support,promptSupport=function(p,id,canBuy)
    assert(p==player and id==2 and canBuy())
    calls,guard=calls+1,canBuy
 end}
 local function send(key,index)
    assert(actions[key])
    s.nextAction=0
    act(player,key,nil,nil,index)
 end
 assert(not commerce.support()[1].enabled)
 send("BuySupport",2)
 assert(calls==0)
 send("Support")
 assert(event=="Support" and s.support and not s.support.anchor)
 for _,index in ipairs({0,4,1.5,"2"}) do send("BuySupport",index) end
 assert(calls==0)
 send("BuySupport",2)
 assert(calls==1 and guard())
 s.rope=true
 assert(not guard())
 s.rope=nil
 send("Support")
 assert(not guard())
 s.support.expires=0
 send("BuySupport",2)
 assert(calls==1)
 states[player]=nil
 kit,commerce=oldKit,oldCommerce
 print("Optional support menu, sales disabled, invalid offers and expired sessions passed")
end
do
 for i=0,99 do
    local d=41+50*i
    local h,n=Dome.sample(d)
    local x,z=Dome.offset(d,n)
    local p=spine["A"..i]
    assert(p.X==points[N].X+x and p.Y==points[N].Y+h and p.Z==points[N].Z+z)
 end
 local oldPoints={}
 local previous,oldSurface=require("Relief")(map,terrain,N,oldPoints,true)
 local changed,banks=0,0
 for i=0,N do
    local x,y,r=opening.river(i)
    local p=spine["R"..i]
    assert(p.X==x and p.Y==y and p.Z==r and r>8)
    local ox,oy,ow=previous.river(i)
    assert(x==ox and y==oy)
    if ow~=r then changed=changed+1 end
    local q=points[i]
    assert(surface(q.X,q.Z)==oldSurface(q.X,q.Z))
    if surface(x+r,q.Z)~=oldSurface(x+r,q.Z) then banks=banks+1 end
 end
 for _,rows in pairs(dofile("src/client/Groves.luau")) do
    for _,row in ipairs(rows) do
        local h,_,wet=surface(row[1],-row[3])
        assert(not wet and row[2]<=h and h-row[2]<9,"grove base")
    end
 end
 local cuts=0
 for d=600,4980,10 do
    local _,n=Dome.sample(d)
    local dx,dz=Dome.offset(d,n)
    local x,z=points[N].X+dx,points[N].Z+dz
    for side=-60,60,20 do
        assert(surface(x+side,z)==oldSurface(x+side,z),"changed protected climb "..d)
    end
    if surface(x+300,z)<oldSurface(x+300,z) then cuts=cuts+1 end
 end
 assert(cuts>200)
 assert(changed>50 and banks>40)
 print("Survey matches, changed widths and banks",changed,banks)
end
do
 local old=task
 local jobs={}
 task={spawn=function(f) table.insert(jobs,f) end,wait=function()end}
 for _,x in ipairs({1370,4660}) do
    assert(not testShelf(x,0))
    assert(testShelf(x,-20) and testShelf(x,-20))
    assert(#jobs==1)
    table.remove(jobs)()
    assert(testShelf(x,-20) and #jobs==1)
    table.remove(jobs)()
 end
 task=old
 print("Shared snow shelves, safe lane and timer reset passed")
end
do
 local character={}
 local player={Character=character,Parent=true,SetAttribute=function(self,k,v) self[k]=v end}
 local root={Parent=character,Anchored=true,PivotTo=function()end}
 function character:FindFirstChild() return root end
 function character:PivotTo(cf) self.destination=cf end
 local state={fall={ready=true,char=character,safe=V(0,100,0)},lake=0}
 states[player]=state
 recover(player,state,"NotAnAction")
 assert(root.Anchored and state.fall)
 notice=function() end
 recover(player,state,"UseRecovery")
 assert(character.destination and not state.fall and not root.Anchored and state.hp==100)
 local free=false
 rescue=function() free=true end
 state.fall={ready=true,char=character}
 recover(player,state,"UseRecovery")
 assert(state.fall and not free)
 recover(player,state,"FreeCamp")
 assert(free and not state.fall)
 states[player]=nil
end
for i=1,8 do assert(status.landings[i]) end
assert(status.summitReady and status.built>=5600)
assert(tiles==28672 and #rises==144 and #bends==145)
for x=-64,63 do for z=-208,15 do assert(visited[(x*64)..","..(z*64)]) end end
for j=864,1080 do for x=-12,12,2 do assert(surface(x,-j)<=points[24].Y-4) end end
print("Voxel buffer entries written",cells)
-- A wet centreline alone does not guarantee a connected voxel channel.
-- Follow the connected run in each row and require face contact to the next.
do
    local previous={}
    for z=-2,-5112,-4 do
        local row=assert(wetGrid[z],"dry row "..z)
        local center=math.floor(opening.river(-z/36)/4)*4+2
        local channel=assert(row[center],"dry centre "..z)
        assert(channel.hi-channel.lo>=4,"shallow centre "..z)
        local connected=z==-2
        local run={}
        for side=-1,1,2 do
            local x,prior=center,channel
            while row[x] and row[x].lo<=prior.hi and prior.lo<=row[x].hi do
                local here,old=row[x],previous[x]
                if old and old.lo<=here.hi and here.lo<=old.hi then connected=true end
                run[x]=here
                prior=here
                x=x+4*side
            end
        end
        assert(connected,"disconnected water voxels at "..z)
        previous=run
    end
    print("1278 connected Mandakini voxel rows passed")
end
-- Check the actual southern line of sight. Fog should hide the temple,
-- while the nearby terrain must leave the valley open.
local _,axis=Dome.sample(4980)
local dx,dz=Dome.offset(4980,axis)
for run=10,3700,2 do
    local t=run/(-dz)
    local x,z=points[N].X+dx*(1-t),points[N].Z+dz*(1-t)
    local ground=surface(x,z)
    local ray=points[N].Y+2196*(1-t)
    assert(ground<ray,"south view blocked "..run.." "..ground.." "..ray)
end
local function covered(x,z)
    assert(visited[(math.floor(x/64)*64)..","..(math.floor(z/64)*64)],"missing tile at "..x..","..z)
end
for d=55,5020 do
    local y,n=Dome.sample(d)
    local dx,dz=Dome.offset(d,n)
    local x,z=points[N].X+dx,points[N].Z+dz
    for _,side in ipairs({-36,0,36}) do covered(x+side,z) end
    local h,_,w=surface(x,z)
    assert(not w and (math.abs(h-y-points[N].Y)<6 or (d>=1516 and d<=1556)),"expedition "..d)
end
for d=60,354 do
    local y,z=Routes.sample(d)
    covered(points[N].X+d,points[N].Z+z)
    assert(math.abs(surface(points[N].X+d,points[N].Z+z)-points[N].Y-y+6)<.2)
end
for _,i in ipairs({0,23,47,48,119,120}) do
    for x=-32,32,4 do
        local p=points[i]
        local h,_,w=surface(p.X+x,p.Z)
        assert(not w and p.Y-h>2 and p.Y-h<6, "foundation "..i)
    end
end
print("Main settlements, eight landings, Bhairavnath and full Dome centreline passed")
assert(gola and shops[golaPrompt]==gola)
assert(opening.teaCounter and shops[opening.teaPrompt]==opening.teaCounter)
for i=1,144 do
 assert(rises[i]/math.max(6,math.ceil(rises[i]/.65))<=.65)
 if i>=25 and i<=30 then assert(points[i].Y==points[24].Y and points[i].X==points[24].X) end
end
for x=-54,54 do
 for z=-152,14 do
  local ground=surface(points[N].X+x,points[N].Z+z)
  assert(ground<=points[N].Y-2 and ground>=points[N].Y-8)
  assert(math.abs(x)<66 and z> -161)
 end
end
local highRoad=0
for i=31,144 do
 local a,b=points[i-1],points[i]
 for j=1,36 do
  local p=a:Lerp(b,j/36)
  for x=-6,6 do
   local h,m,w=surface(p.X+x,p.Z)
   assert(h<=p.Y-.8 and not w,"high road "..i.." "..j.." "..x.." "..h.." "..p.Y)
   highRoad=highRoad+1
  end
 end
end
print(highRoad,"high trail clearance checks passed")
print("18203 summit foundation and boundary checks passed")
local samples=0
for i=1,24 do
 local a,b=points[i-1],points[i]
 local length=math.sqrt(36^2+(b.X-a.X)^2)
 for j=0,36 do
  local p=a:Lerp(b,j/36)
  for offset=-8,8,1 do
   local x,z=p.X+offset*36/length,p.Z+offset*(b.X-a.X)/length
   local h,m,w=surface(x,z)
   assert(h<p.Y-2 and not w, "road "..i.." "..j.." "..offset.." "..h.." "..p.Y)
   samples=samples+1
  end
 end
end
for j=0,5112 do
 local u=j/36
 local i=math.min(143,math.floor(u))
 local a=points[i]:Lerp(points[i+1],math.min(1,u-i))
 local x,l=opening.river(u)
 if j>0 then assert(l>select(2,opening.river((j-1)/36))) end
 local h,_,w=surface(x,-j)
 assert(w and w>h and (w<a.Y-8),"river "..j.." "..h)
end
for j=0,144 do
 local p=points[15]:Lerp(points[19],j/144)
 assert(surface(p.X,p.Z)<p.Y-2)
end
print(samples,"paving samples, 5113 channel points, 145 timber samples, 28672 voxel tiles passed")

-- Inspect neighboring terrain sample heights at the outer tread edges.
local lowest=100
for i=34,141 do
    local a,b=points[i-1],points[i]
    local dx=b.X-a.X
    local len=math.sqrt(dx*dx+36*36)
    for j=1,17 do
        local p=a:Lerp(b,j/18)
        for side=-7,7,14 do
            local x,z=p.X+36*side/len,p.Z+dx*side/len
            local x0,z0=math.floor((x-2)/4)*4+2,math.floor((z-2)/4)*4+2
            for xx=x0,x0+4,4 do
                for zz=z0,z0+4,4 do
                    local h=surface(xx,zz)
                    lowest=math.min(lowest,p.Y-h)
                    assert(h<p.Y-.4,"Tread interference at "..i.." near "..xx..","..zz)
                end
            end
        end
    end
end
assert(lowest>1,"outer tread clearance")
print("Outer tread grid clearance",lowest)
-- Check both bird orbits including a five-stud wingtip margin.
for _,i in ipairs({7,31,55,79,103,127}) do
    for k=1,2 do
        for deg=0,359 do
            local phase=math.rad(deg)
            local p=points[i]
            for offset=-5,5,5 do
                local r=33+k*9+offset
                local h=surface(p.X+math.cos(phase)*r,p.Z+math.sin(phase)*r*1.26)
                assert(h+30<p.Y+117+17*k+6*math.sin(phase*2),"low orbit "..i)
            end
        end
    end
end
]==]
assert(load(stub..src..checks,"world"))()
