-- Verify which rig owns every attachment without simulating Roblox joints.
math.clamp=math.clamp or function(x,a,b) return math.min(b,math.max(a,x)) end
local mt={}
local function v(x,y,z) return setmetatable({X=x or 0,Y=y or 0,Z=z or 0},mt) end
mt.__add=function(a,b) return v(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
mt.__mul=function(a,b) return a end
Vector3={new=v}
CFrame={new=v,Angles=v}
Color3={fromRGB=v}
Enum={Material={},PartType={Ball="ball",Cylinder="cylinder"}}
local parts,welds
Instance={new=function(k)
    local a={}
    if k=="Part" then parts[#parts+1]=a elseif k=="WeldConstraint" then welds[#welds+1]=a end
    return a
end}
local outfit=dofile("src/server/Outfit.luau")
for _,names in ipairs({"Head Torso Right_Arm Left_Arm Right_Leg Left_Leg",
    "Head UpperTorso LeftUpperArm RightUpperArm LeftLowerArm RightLowerArm LeftUpperLeg RightUpperLeg LeftLowerLeg RightLowerLeg LeftFoot RightFoot LeftHand RightHand"}) do
    local rig={FindFirstChild=function(self,name) return self[name] end}
    for name in names:gmatch("%S+") do
        local id=name:gsub("_"," ")
        rig[id]={Name=id,Size=v(1,1,1),CFrame=v()}
    end
    function rig:FindFirstChildOfClass() return {HipHeight=2} end
    for _,id in ipairs({1,2}) do
        parts,welds={},{}
        outfit(rig,{gear=true,lake=0,danda=true,packFinish=id,poleFinish=id,layer="none"})
        local bands=0
        for _,part in ipairs(parts) do
            if part.Name=="Danda" and part.Size.X==.065 then bands=bands+1 end
        end
        assert(bands==3 and parts[1].Color.X==(id==1 and 25 or 44))
    end
    local count=0
    for _,stage in ipairs({0,2,6}) do
        parts,welds={},{}
        outfit(rig,{gear=true,lake=stage>0 and 1 or 0,lakeStage=stage,layer="none"})
        assert(#parts==#welds and #parts>count)
        count=#parts
        parts,welds={},{}
        outfit(rig,{gear=true,lake=stage>0 and 1 or 0,lakeStage=stage,layer="none",album=7,summits=1})
        assert(#parts==count+6 and #welds==#parts)
        for i,p in ipairs(parts) do
            assert(welds[i].Part0 and welds[i].Part1==p and welds[i].Parent==p)
            assert(p.Massless and not p.CanCollide and not p.CanTouch and not p.CanQuery)
            assert(p.Size.X>0 and p.Size.Y>0 and p.Size.Z>0)
        end
    end
end
print("R6/R15 attachment ownership and collision flags passed")
