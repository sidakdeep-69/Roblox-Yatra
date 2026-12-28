-- Offline approximation of the Studio noise overlay for camera reviews.
math.clamp=function(t,a,b) return math.max(a,math.min(t,b)) end
math.noise=function(x,y,z) return .24*math.sin(x+y*.65+z)*math.cos(y-x*.53) end
local D=dofile("src/server/Dome.luau")
local f=assert(io.open(arg[1],"w"))
for d=440,5620,4 do
    for n=-100,1060,4 do
        local h,water=D.surface(d,n,0)
        f:write(string.format("%.2f ",water or h))
    end
    f:write("\n")
end
f:close()
