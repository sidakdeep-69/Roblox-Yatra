local file=assert(io.open("src/client/HUD.client.luau"))
local src=file:read("*a")
file:close()
local code=assert(src:match("(local function journey%(.-)local paintJourney"))
math.clamp=math.clamp or function(n,a,b) return math.max(a,math.min(b,n)) end
local journey=assert(load(code.." return journey"))()
for i,name in ipairs({"Jungle Chatti","Bheembali","Rambara","Linchauli","Base Camp","Kedarnath"}) do
    local title,progress,route=journey((i-1)*17/6,i,"Gaurikund")
    assert(title:find(name) and route=="valley" and math.abs(progress-(i-1)/6)<.001)
end
assert(journey(2.9,1,"Bheembali"):find("Jungle Chatti"))
assert(journey(5.1,2,"Rambara"):find("0.6 km",1,true))
assert(journey(17,6,"Kedarnath • Arrived"):find("Arrived"))
local _,up,mode=journey(17,7,"",80,nil,0,94)
assert(mode=="dome" and up==.8)
assert(select(2,journey(17,7,"",80,nil,1,94))==.2)
assert(select(2,journey(17,7,"",nil,0))==0)
print("Gate targets, distance, arrival, ridge and summit directions passed")
