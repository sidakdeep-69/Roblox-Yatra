-- Check the baked Blender data independently of AssetService.
local file=assert(io.open("src/client/MarketLife.client.luau"))
local data=assert(file:read("*a"):match("%-%- Baked cedar start(.-)%-%- Baked cedar end"))
file:close()
local v,f=assert(load(data.." return sprayVertices,sprayFaces","cedar","t",{
    V=function(x,y,z) return {x,y,z} end
}))()
assert(#v==42 and #f==56)
local edges={}
for i,t in ipairs(f) do
    for j=1,3 do
        local a,b=t[j],t[j%3+1]
        assert(v[a] and v[b] and a~=b)
        if i<=24 then assert(a<=18) end
        local key=math.min(a,b)*100+math.max(a,b)
        edges[key]=(edges[key] or 0)+1
    end
end
for _,n in pairs(edges) do assert(n==2) end
math.clamp=function(x,a,b)return math.min(b,math.max(a,x))end
math.noise=function(x,y,z)return .45*math.sin(x+.5*y+z)end
local D=dofile("src/server/Dome.luau")
local wet=0
for x=1860,2680,4 do
    local y,center=D.sample(x)
    for d=-12,12,4 do
        local h,w=D.surface(x,center+d,0)
        assert(not w and math.abs(h-y)<9,"lake approach at "..x)
    end
    for z=-1159,-754,4 do
        local h,w=D.surface(x,z,0)
        if w then
            assert(w==819 and h<w)
            wet=wet+1
        end
    end
end
assert(wet>3000 and wet<11000)
print("Cedar topology and mobile subset passed. Wet lake samples",wet)
