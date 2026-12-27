-- Cosmetic equipment is welded to the existing avatar with no custom rig.
local V,C,R,rgb=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
local M=Enum.Material
return function(char,s)
    local torso=char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
    local hand=char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
    local old=char:FindFirstChild("YatraKit")
    if old then old:Destroy() end
    if not s.gear or not torso then return end
    local group=Instance.new("Folder")
    group.Name="YatraKit"
    local function attach(anchor,cf,size,tint,mat)
        local part=Instance.new("Part")
        part.Name="Trek equipment"
        part.Size=size
        part.Color=tint
        part.Material=mat or M.Fabric
        part.CanCollide=false
        part.CanQuery=false
        part.CanTouch=false
        part.Massless=true
        part.CFrame=anchor.CFrame*cf
        local weld=Instance.new("WeldConstraint")
        weld.Part0=anchor
        weld.Part1=part
        weld.Parent=part
        part.Parent=group
        return part
    end
    local ochre=rgb(221,128,43)
    local dark=rgb(33,62,65)
    local pack=C(0,-.13,torso.Size.Z*.5+.42)
    attach(torso,pack,V(1.66,1.92,.86),dark)
    attach(torso,pack*C(0,-.28,.5),V(1.37,.83,.26),ochre)
    attach(torso,pack*C(0,.89,0),V(2.04,.62,.62),rgb(144,89,55)).Shape=Enum.PartType.Cylinder
    for _,side in ipairs({-1,1}) do
        attach(torso,pack*C(side*.55,.25,.48),V(.13,1.59,.12),rgb(224,191,127))
    end
    if hand and s.danda then
        local grip=C(0,hand.Name=="Right Arm" and -.85 or 0,-.29)*R(.1,0,.09)
        attach(hand,grip*C(0,-.43,0),V(.14,4.42,.14),rgb(127,86,48),M.Wood)
        attach(hand,grip*C(0,.57,0),V(.18,.84,.18),ochre)
    elseif not s.danda then
        attach(torso,pack*C(-.97,0,0),V(.14,3.85,.14),rgb(127,86,48),M.Wood)
    end
    if s.layer~="none" then
        local coat=s.layer=="coat" and rgb(230,166,42) or rgb(142,55,50)
        attach(torso,C(0,0,0),torso.Size+V(.12,.13,.13),coat)
        attach(torso,C(0,torso.Size.Y*.43,0),V(torso.Size.X+.25,.23,torso.Size.Z+.28),dark)
    end
    if s.light then
        local torch=attach(torso,C(.66,.34,-torso.Size.Z*.5-.12),V(.31,.31,.22),rgb(255,231,181),M.Neon)
        local lamp=Instance.new("SpotLight",torch)
        lamp.Range=37
        lamp.Angle=62
        lamp.Brightness=2.4
    end
    group.Parent=char
end
