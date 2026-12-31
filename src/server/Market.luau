-- Small, repeated materials tie the stalls together. Each frontage has a different use.
local Market={}
local V,C,R,rgb=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
local M=Enum.Material
local steel,wood,khaki=rgb(167,174,168),rgb(111,70,43),rgb(233,198,138)
local spice={rgb(200,62,42),rgb(234,160,32),rgb(28,128,129),rgb(63,99,157),rgb(143,48,78)}
local function kit(f,part)
    local function put(name,x,y,z,w,h,d,tint,mat,tilt)
        return part(name,V(w,h,d),f*C(x,y,z)*(tilt or C()),tint,mat or M.Fabric,false)
    end
    local function can(name,x,y,z,w,h,tint,mat)
        local p=put(name,x,y,z,h,w,w,tint,mat or M.Metal,R(0,0,math.pi/2))
        p.Shape=Enum.PartType.Cylinder
        return p
    end
    local function snacks(x,y,z,count)
        put("Packet string",x,y-count*.37,z,.035,count*.8,.04,khaki)
        for j=1,count do
            local c=spice[(j+math.floor(x))%5+1]
            local shift=math.sin(j*1.9)*.07
            put("Namkeen pouch",x+shift,y-j*.73,z,.67,.81,.22,c,M.Foil,R(.15,0,shift))
            put("Printed wrapper",x+shift,y-j*.73,z-.12,.47,.24,.04,khaki,M.SmoothPlastic,R(0,0,.14))
        end
    end
    local function cook(x,y,z)
        can("Burner",x,y+.15,z,1.56,.3,rgb(35,44,44))
        local pot=can("Pressure cooker",x,y+.78,z,1.34,1.05,steel)
        can("Lid",x,y+1.33,z,1.42,.12,steel)
        can("Whistle",x,y+1.5,z,.16,.32,wood)
        put("Handle",x-.87,y+1.28,z,.84,.16,.23,wood,M.Wood)
        local steam=Instance.new("ParticleEmitter",pot)
        steam.Texture="rbxasset://textures/particles/smoke_main.dds"
        steam.Size=NumberSequence.new(.2,1.3)
        steam.Speed=NumberRange.new(1.4,2.1)
        steam.Lifetime=NumberRange.new(1.2,1.85)
        steam.Transparency=NumberSequence.new(.46,1)
        steam.Rate=5
    end
    return put,can,snacks,cook
end

function Market.tea(f,part)
    local put,can,snacks=kit(f,part)
    for x=-4,-3 do snacks(x,5.94,-3.36,3) end
    put("Chai shelf",0,4.21,2.38,10,.2,1.12,wood,M.Wood)
    for j=1,7 do
        can("Tea caddy",j*1.12-4.5,4.93,2.37,.84,1.23,spice[j%5+1])
        can("Tin rim",j*1.12-4.5,5.58,2.37,.9,.11,steel)
    end
    can("Milk churn",4,.94,0,1.4,1.85,steel)
    can("Milk churn neck",4,2,0,.9,.4,steel)
    put("Cloth",1.2,2.9,-3.43,1.42,1.1,.08,spice[2])
    put("Cloth stripe",1.2,2.53,-3.48,1.43,.13,.04,spice[5])
end

function Market.dress(f,kind,k,part,sign)
    local put,can,snacks,cook=kit(f,part)
    local trim=({desk=2,gear=3,food=1,rest=5,aid=4,store=2})[kind]
    local shade=spice[trim]
    -- One fixed tie at the outer poles and a second at the wall anchor the
    -- sloped canvas. Striped dhabas and checked hems mark the busier stalls.
    put("Awning tie",0,8.51,-14,23.6,.21,.22,wood,M.Wood)
    put("Awning ledger",0,9.54,-8.7,24.2,.33,.5,wood,M.Wood)
    for i=-2,2 do
        local y=9.17-.14*math.cos(i)
        local canvas=(kind=="food" or kind=="rest") and i%2==1 and khaki or shade
        put("Patched monsoon tarp",i*4.8,y,-11.48,4.91,.12,5.76,canvas,M.Fabric,R(-.19,0,0))
        put("Awning fringe",i*4.8,y-.84,-14.28,4.8,.63,.1,canvas)
        put("Stitched hem",i*4.8,y-1.07,-14.36,4.82,.08,.04,canvas==khaki and shade or khaki)
    end
    for _,s in ipairs({-1,1}) do
        put("Bamboo prop",s*11.5,4.31,-14,.19,8.65,.19,wood,M.Wood)
        put("Bound joint",s*11.5,8.26,-14,.32,.5,.32,khaki,M.Fabric)
        put("Awning knee",s*10.66,7.69,-14,.18,2.42,.18,wood,M.Wood,R(0,0,s*.79))
        for j=0,2 do
            put("Painted shutter",s*11.94,2.5+j*1.48,-6,1.15,1.42,3.5,shade,M.WoodPlanks)
        end
    end
    -- Stacked crates of bottled water and returned empties by the entrance.
    for j=0,k%2 do
        put("Water crate",9,1+j*2,-8,3.5,1.79,2.4,spice[4],M.Plastic)
        put("Crate rim",9,1.76+j*2,-8,3.62,.21,2.54,spice[3],M.Plastic)
    end
    for x=8,10 do
        for z=-8.5,-7.5 do
            can("Water bottle",x,2+(k%2)*2,z,.64,1.2,rgb(108,171,196),M.Glass)
            can("Bottle cap",x,2.67+(k%2)*2,z,.34,.17,spice[4])
        end
    end
    if kind=="food" or kind=="store" then
        for j=1,4 do snacks(-10+j*.84,7.12,-8.73,6-j%2) end
        for j=0,2 do
            put("Kitchen rack",0,2.2+j*1.75,7.4,15,.19,1.45,wood,M.Wood)
            for i=-5,5 do
                local a=i*1.28
                can("Biscuit and spice tins",a,2.92+j*1.75,7.35,1,1.24,spice[(j+i)%5+1])
                can("Label",a,2.82+j*1.75,7.35,1.03,.35,khaki)
            end
        end
        if kind=="food" then
            sign(f*C(0,1.9,-.19),"गरम पराठा  •  FREE PARATHA",11,1.56)
            cook(-3,3.34,.8)
            can("Gas cylinder",-8.1,1.56,.2,1.7,2.9,spice[1])
            can("Valve shield",-8.1,3.16,.2,.87,.35,steel)
            sign(f*C(4.2,4.65,5.9),"गरम चाय  •  PARATHA",6,1.8)
        else
            sign(f*C(0,2,-.05),"पानी   •   WATER REFILL",11,1.55)
        end
        for j=0,2 do
            can("Biscuit jar",3+j*1.36,3.98,.72,1.04,1.31,khaki,M.Glass)
            can("Jar lid",3+j*1.36,4.68,.72,1.08,.15,spice[j+1])
            local stool=f*C(-9+j*2.4,.14,-10-j%2*1.6)*R(0,j*.41,0)
            local plastic=kit(stool,part)
            plastic("Plastic stool",0,1.43,0,1.95,.24,1.65,spice[j+1],M.Plastic)
            for _,side in ipairs({-1,1}) do
                plastic("Stool sides",side*.74,.66,0,.18,1.4,1.4,spice[j+1],M.Plastic,R(0,0,side*.1))
            end
        end
    elseif kind=="gear" then
        sign(f*C(-3,2,-.17),"FREE TREK KIT",7,1.41)
        put("Coat rail",0,6.45,6.97,18,.12,.14,steel,M.Metal)
        for j=-2,2 do
            local x=j*3.45
            local dye=spice[j+3]
            put("Hood",x,6.19,7,1.57,1.22,.98,dye).Shape=Enum.PartType.Ball
            put("Rain jacket",x,4.66,7,2.19,3.3,.63,dye)
            put("Zip",x,4.7,6.65,.07,3.2,.08,steel)
            for _,s in ipairs({-1,1}) do
                put("Sleeve",x+s*1.31,4.95,7,.56,2.44,.57,dye,M.Fabric,R(0,0,s*.14))
            end
        end
        for j=1,3 do
            local x=-11+j*2.32
            put("Hiking pack",x,5.34,-8.6,1.93,2.58,1.1,spice[j])
            put("Outer pocket",x,4.92,-9.28,1.58,1.18,.42,khaki)
            put("Strap",x,5.31,-9.53,.25,1.92,.09,wood)
        end
        for j=1,7 do put("Danda bundle",6.1+j*.23,2.86,-7,.18,5.6,.2,wood,M.Wood,R(0,0,.04*j)) end
    elseif kind=="desk" then
        sign(f*C(0,6.74,7.86),"यात्रा पंजीकरण   •   GAURIKUND",18,2)
        for j=0,6 do put("Ledger",-4,3.46+j*.19,1,2.9,.17,1.64,spice[j%5+1],M.Fabric,R(0,.07*j,0)) end
        put("Open register",.25,3.39,.81,3.2,.11,1.48,khaki,M.SmoothPlastic)
        can("Stamp",2.46,3.66,1,.48,.68,wood,M.Wood)
        sign(f*C(0,1.92,-.17),"01   •   START HERE",11,1.73)
    elseif kind=="aid" then
        for _,size in ipairs({V(1,4,.3),V(4,1,.3)}) do
            part("Medical sign",size,f*C(-8,5.1,-8.5),rgb(91,202,154),M.Neon,false)
        end
        for j=0,3 do put("First aid bag",-4+j*2.6,1.45,6,2.14,2.57,2,spice[3]) end
    else
        sign(f*C(0,5.5,7.88),"विश्राम  •  REST HERE",14,2)
        for i=0,4 do put("Folded blanket",8,1.15+i*.45,-4,4,.42,2.5,spice[i+1]) end
    end
end
-- Shop01 is the chai stand, 02–11 form one cart. Bounds come from
-- tools/bazaar.py, so a Studio import scale or pivot change is harmless.
local bounds={
    {0.00000,3.82500,0.00000,7.22478,7.65000,5.56642},
    {-0.06308,3.69792,-1.08652,0.35522,0.35644,0.86887},
    {0.00000,3.67500,-0.00000,7.33793,7.35000,4.96061},
    {-0.04999,3.48392,1.38935,6.67611,1.22859,1.52383},
    {-0.04999,3.48392,1.21263,6.67611,1.22859,1.87727},
    {-0.04999,3.48392,1.04072,6.67611,1.22859,2.22108},
    {-0.04999,3.48392,0.86664,6.67611,1.22859,2.56925},
    {-0.04999,3.48392,0.69217,6.67611,1.22859,2.91820},
    {-0.04999,3.48410,0.51599,6.67611,1.22895,3.27055},
    {-0.06903,3.48397,0.33830,6.71420,1.22869,3.62594},
    {-0.07446,3.13154,-1.00776,0.41766,0.79196,1.94875},
}
function Market.install(f,kind,parent)
    local pack=game:GetService("ReplicatedStorage"):FindFirstChild("YatraBazaar")
        or workspace:FindFirstChild("YatraBazaar")
    if not pack then return false end
    local first,last=1,1
    if kind=="Gola" then first,last=2,11 end
    local parts={}
    for i=first,last do
        local part=pack:FindFirstChild(string.format("Shop%02d",i),true)
        if not part or not part:IsA("MeshPart") then return false end
        parts[i]=part
    end
    for i=first,last do
        local p=parts[i]:Clone()
        local b=bounds[i]
        p.Anchored=true
        p.CanCollide=false
        p.CanTouch=false
        p.CanQuery=false
        p.Size=V(b[4],b[5],b[6])
        p.CFrame=f*C(b[1],b[2],b[3])
        p.Parent=parent
    end
    return true
end
return Market
