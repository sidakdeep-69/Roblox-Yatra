-- Compare the optimized column fill with the original per-cell definition
-- using consecutive tall, shallow, wet and dry tiles in the same buffers.
local source=assert(io.open("src/server/Relief.luau"))
local fill=source:read("*a"):match("(local mat,occ=materials,occupancy.-)terrain:WriteVoxels")
source:close()
local render=assert(load([[
local materials,occupancy={},{}
local M={Air="Air",Rock="Rock",Snow="Snow",Water="Water"}
return function(heights,skin,water,lo,hi)
]]..fill.." return mat,occ end"))()
local checks=0
for _,size in ipairs({47,10,82,12,19}) do
    local h,m,w={},{},{}
    local lo=-64
    for i=1,16 do
        h[i],m[i],w[i]={},{},{}
        for k=1,16 do
            local top=lo+4+((k*13+i*43)%(4*(size-4)))+((k+i)%4)*.25
            h[i][k]=top
            m[i][k]=({"Snow","Ice","Slate","Grass"})[k%4+1]
            if i%2==0 then w[i][k]=top+(k%5)+.25 end
        end
    end
    local mats,occ=render(h,m,w,lo,lo+4*size)
    for i=1,16 do
        assert(#mats[i]==size and #occ[i]==size)
        for j=1,size do
            for k=1,16 do
                local bottom=lo+(j-1)*4
                local depth=h[i][k]-bottom
                local material=depth<=0 and "Air" or (depth>24 and m[i][k]~="Snow" and "Rock" or m[i][k])
                if w[i][k] and depth<=0 and w[i][k]>bottom then
                    material,depth="Water",w[i][k]-bottom
                end
                assert(mats[i][j][k]==material)
                assert(occ[i][j][k]==math.max(0,math.min(1,depth/4)))
                checks=checks+1
            end
        end
    end
end
print(checks,"voxel material and occupancy comparisons passed")
