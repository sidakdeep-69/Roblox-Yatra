-- Check the exported contour seam, fixed background, hydrograph and planting data.
math.clamp=function(v,a,b) return math.max(a,math.min(v,b)) end
local D=dofile("src/server/Dome.luau")
local river=dofile("src/server/Drainage.luau")
local grove=dofile("src/client/Groves.luau")
local f=assert(io.open("src/client/CloudSea.luau"))
local data=f:read("*a"):match("%-%- Atlas begin[^\n]*\n(.-)%-%- Atlas end")
f:close()
local grid,shades,sizes=assert(load(data.." return grid,shades,sizes"))()
assert(#grid==81 and #sizes==25)
for i=1,81 do assert(#grid[i]==162 and #shades[i]==81) end
for _,p in ipairs(sizes) do assert(p[2]>0 and p[2]<=2048) end
for x=-384,384 do
    assert(math.abs(D.survey(x,4479.99)-D.survey(x,4480))<.15)
end
for u=-15,186 do assert(river[u][2]>river[u-1][2]) end
-- Sample the same bent channel used in the terrain and grove export.
math.noise=function(x,z,w)return math.sin(x+z+w)*.55 end
local source=assert(io.open("src/server/Relief.luau"))
local fn=source:read("*a"):match("(local function smooth.-)\n%-%- Surveyed benches")
source:close()
local channel=assert(load("local hydro=...\n"..fn.."\nreturn river"))(river)
local trees=0
for k,band in pairs(grove) do
    for _,v in ipairs(band) do
        local x,y,n=v[1],v[2],v[3]
        assert(y<620 and math.abs(x)<380 and math.abs(x)>95)
        local cx=channel(n/36)
        assert(math.abs(x-cx)>26,"cedar in channel "..x.." "..n.." "..cx)
        trees=trees+1
    end
end
assert(trees>1800)
local function elevation(i,j)
    local a,b=grid[j+1]:byte(i*2+1,i*2+2)
    return (a-40)*64+b-680
end
local function horizon(x,n)
    local u,v=(x+7168)/128,(n+1024)/128
    local i,j=math.floor(u),math.floor(v)
    local a,b,c,d=elevation(i,j),elevation(i+1,j),elevation(i,j+1),elevation(i+1,j+1)
    u,v=u-i,v-j
    if u+v<=1 then return a+(b-a)*u+(c-a)*v end
    return d+(b-d)*(1-v)+(c-d)*(1-u)
end
local clearance=10000
for d=43,5020 do
    local y,n=D.sample(d)
    clearance=math.min(clearance,800+y-horizon(-8-d,5184+n))
end
local R=dofile("src/server/Routes.luau")
for d=43,354 do
    local y,z=R.sample(d)
    clearance=math.min(clearance,800+y-horizon(d-8,5184-z))
end
for i=0,142 do
    local x,y=channel(i)
    clearance=math.min(clearance,y-horizon(x,36*i))
end
assert(clearance>8,"backdrop covers route "..clearance)
print("Field seam, runoff,",trees,"forest anchors and preview clearance passed",clearance)
