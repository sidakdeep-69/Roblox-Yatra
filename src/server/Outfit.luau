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
    local mountain=s.lake==1
    local suit=({rgb(245,179,28),rgb(191,43,35),rgb(31,35,44),rgb(46,146,96),rgb(51,113,204),rgb(225,235,241)})[s.style or s.suit or 1]
    local ochre=(mountain or (s.style or 1)>1) and suit or rgb(221,128,43)
    local dark=rgb(33,62,65)
    local pack=C(0,-torso.Size.Y*.07,torso.Size.Z*.5+(mountain and .57 or .42))
    attach(torso,pack,V(1.56,1.75,.8),dark)
    attach(torso,pack*C(0,.54,.17),V(1.76,.79,.83),ochre).Shape=Enum.PartType.Ball
    for sign=-1,1,2 do
        attach(torso,pack*C(sign*.76,-.35,.11),V(.39,.88,.61),dark).Shape=Enum.PartType.Ball
        attach(torso,pack*C(sign*.76,-.01,.11),V(.27,.19,.36),rgb(146,175,179))
        attach(torso,pack*C(sign*.53,-.06,.66),V(.22,.18,.08),rgb(189,199,196),M.Metal)
    end
    attach(torso,pack*C(0,-.28,.5),V(1.37,.83,.26),ochre)
    attach(torso,pack*C(0,.89,0),V(1.96,.55,.55),ochre).Shape=Enum.PartType.Cylinder
    for _,side in ipairs({-1,1}) do
        attach(torso,pack*C(side*.55,.25,.48),V(.13,1.59,.14),rgb(224,191,127))
    end
    if mountain then
        local steel=rgb(158,176,188)
        local strap=rgb(33,39,46)
        for j=0,3 do
            attach(torso,C(0,torso.Size.Y*(j/4-.375),0),V(torso.Size.X+.32,torso.Size.Y*.29,torso.Size.Z+.35),suit)
        end
        attach(torso,C(0,0,-torso.Size.Z*.5-.185),V(.067,torso.Size.Y,.055),strap)
        attach(torso,C(0,-torso.Size.Y*.39,0),V(torso.Size.X+.43,.2,torso.Size.Z+.48),strap)
        for _,sign in ipairs({-1,1}) do
            local side=sign==1 and "Right" or "Left"
            local arm=char:FindFirstChild(side.."UpperArm") or char:FindFirstChild(side.." Arm")
            local boot=char:FindFirstChild(side.."Foot") or char:FindFirstChild(side.." Leg")
            if arm then
                for j=-1,1 do
                    attach(arm,C(0,j*arm.Size.Y*.31,0),V(arm.Size.X+.26,arm.Size.Y*.34,arm.Size.Z+.26),suit)
                end
            end
            if boot then
                attach(boot,C(0,-boot.Size.Y*.5,0),V(boot.Size.X+.12,.16,boot.Size.Z+.24),steel,M.Metal)
                for j=-1,1 do
                    attach(boot,C(.32*j*boot.Size.X,-boot.Size.Y*.5,-boot.Size.Z*.47),V(.12,.24,.38),strap,M.Metal)
                end
            end
            attach(torso,C(sign*torso.Size.X*.32,0,-torso.Size.Z*.5-.18)*R(0,0,sign*.19),V(.21,torso.Size.Y,.13),strap)
            attach(torso,pack*C(sign*.64,0,.7)*R(0,0,1.57),V(2,.51,.51),steel,M.Metal).Shape=Enum.PartType.Cylinder
        end
        local head=char:FindFirstChild("Head")
        if head then
            attach(head,C(0,.39,0),V(1.65,.93,1.65),suit).Shape=Enum.PartType.Ball
            attach(head,C(0,.29,-.77),V(.5,.3,.21),steel,M.Metal)
        end
        if hand then
            local grip=C(0,hand.Name=="Right Arm" and -hand.Size.Y*.38 or 0,-hand.Size.Z*.22)*R(-.19,0,0)
            attach(hand,grip,V(.16,2.45,.16),strap,M.Metal)
            attach(hand,grip*C(0,1.15,-.18)*R(.16,0,0),V(.17,.18,1.28),steel,M.Metal)
            attach(hand,grip*C(0,.97,-.77)*R(-.4,0,0),V(.13,.49,.11),steel,M.Metal)
        end
    elseif hand and s.danda then
        local grip=C(0,hand.Name=="Right Arm" and -hand.Size.Y*.38 or 0,-hand.Size.Z*.22)*R(.1,0,.09)
        attach(hand,grip*C(0,-.43,0),V(.14,4.42,.14),rgb(127,86,48),M.Wood)
        attach(hand,grip*C(0,.57,0),V(.18,.84,.18),ochre)
    elseif not s.danda then
        attach(torso,pack*C(-.97,0,0),V(.14,3.85,.14),rgb(127,86,48),M.Wood)
    end
    if s.layer~="none" and not mountain then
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
