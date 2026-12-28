-- Export the actual gameplay height function with the portable test noise.
local f=assert(io.open('tests/World.spec.lua'))
local spec=f:read('*a')
f:close()
local head=spec:sub(1,assert(spec:find('local src=read',1,true))-1)
local prelude=assert(load(head..'return stub'))()
assert(load(prelude..[==[
local pts={}
local first,surface=names.Relief(obj,obj,144,pts)
if not arg[1] then
 local lowest=1e6
 for j=0,5112 do
    local u=j/36
    local i=math.min(143,math.floor(u))
    local a=pts[i]:Lerp(pts[i+1],math.min(1,u-i))
    local x,l=first.river(u)
    local h,m,w=surface(x,-j)
    if not w or h>=w then print("dry",j,h,l) break end
    if j<=5184 then lowest=math.min(lowest,a.Y-w) end
 end
 print("Smallest water clearance",lowest)
 return
end
local out=assert(io.open(arg[1],"wb"))
for n=-2048,10240,8 do
 local row={}
 for x=-8192,4096,8 do
    local h=-999
    if (x>=-384 and x<=384 and n>=-320 and n<=5824)
        or (x>=-3328 and x<=-384 and n>=4800 and n<=6336)
        or (x>=-5632 and x<=-3328 and n>=4992 and n<=7232) then
        local y,m,w=surface(x,-n)
        h=w or y
        if w then h=-10000-w end
    end
    row[#row+1]=string.pack('<f',h)
 end
 out:write(table.concat(row))
end
out:close()
]==],"sample"))()
