math.clamp=function(x,a,b) return math.min(b,math.max(x,a)) end
math.noise=function(x,y,z) return .24*math.sin(x+y*.65+z)*math.cos(y-x*.53) end
local d=dofile('src/server/Dome.luau')
for x=-2048,464,16 do
    local a,b,c=d.survey(x,5200),d.survey(x+8,5200),d.survey(x+16,5200)
    assert(math.abs(b-(a+c)*.5)<1e-6)
    assert(b>100 and b<3240)
end
for _,x in ipairs({1260,1731,1858}) do
    local h,z=d.sample(x)
    assert(math.abs(d.surface(x,z,0)-h)<1)
end
local y,n=d.sample(1536)
assert(d.surface(1536,n,0)<y-61)
for _,path in ipairs({'src/server/Trail.server.luau','tools/BakeTerrain.luau'}) do
    local f=assert(io.open(path))
    local code=f:read('*a')
    if path:match("Trail") then
        assert(code:find('bake~="Cota-3"',1,true) and code:find('bake=="Cota-2"',1,true))
    else assert(code:find('SetAttribute("YatraBaked","Cota-3")',1,true)) end
    f:close()
end
print('Garhwal sample interpolation, route mask, ladder gap and bake version passed')
for _,v in ipairs(d.faults) do
    local x=v[1]
    assert(d.warning(x-28,0) and d.warning(x+28,0))
    assert(not d.exposure(x,37))
    local y,z=d.sample(x)
    assert(d.surface(x,z+20,0)<y-20,"fault depth "..x)
    for i=x-22,x+22 do
        local h,north=d.sample(i)
        for side=-4,4 do assert(math.abs(d.surface(i,north+side,0)-h)<3) end
    end
end
