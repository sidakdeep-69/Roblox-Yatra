-- Check the exported contour seam, fixed background, hydrograph and planting data.
math.clamp=function(v,a,b) return math.max(a,math.min(v,b)) end
local D=dofile("src/server/Dome.luau")
local river=dofile("src/server/Drainage.luau")
local grove=dofile("src/client/Groves.luau")
local f=assert(io.open("src/client/CloudSea.luau"))
local data=f:read("*a"):match("%-%- Atlas begin[^\n]*\n(.-)%-%- Atlas end")
f:close()
local grid,shades=assert(load(data.." return grid,shades"))()
assert(#grid==113)
for i=1,113 do assert(#grid[i]==130 and #shades[i]==65) end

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
-- Exact agreement between the registered terrain and its coarse client grid.
for x=-2048,1280,128 do
    for n=4608,10880,128 do assert(elevation((x+4096)/128,(n+1024)/128)==D.survey(x,n)) end
end
for d=78,5020 do
    local y,n=D.sample(d)
    local a,b=D.project(D.offset(d,n))
    assert(math.abs(a-d)<.0001 and math.abs(b-n)<.0001)
    assert(math.abs(D.survey(n-123,5143+d)-800-y)<240)
end
local _,x=D.sample(2260)
local _,summit=D.sample(4980)
assert(x< -1000 and summit>600)
print("CotaMap seam, runoff,",trees,"forest anchors, route transforms and preview passed")
