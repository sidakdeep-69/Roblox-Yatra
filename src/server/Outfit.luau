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
    local polar=mountain and (s.lakeStage or 1)>=4
    local suit=({rgb(245,179,28),rgb(191,43,35),rgb(31,35,44),rgb(46,146,96),rgb(51,113,204),rgb(225,235,241)})[s.style or s.suit or 1]
    local ochre=(mountain or (s.style or 1)>1) and suit or rgb(221,128,43)
    local vip=s.look==10
    local tools=vip or s.look==8
    local trim=vip and rgb(245,192,83) or rgb(188,103,59)
    if vip or s.look==9 then suit=vip and rgb(40,36,72) or rgb(43,179,192) end
    if vip or s.look==7 then ochre=vip and trim or rgb(195,46,92) end
    local dark=rgb(33,62,65)
    local cloth,edge=dark,ochre
    if not vip and s.look~=7 then
        if s.packFinish==1 then cloth,edge=rgb(25,77,65),rgb(127,196,141)
        elseif s.packFinish==2 then cloth,edge=rgb(44,60,103),rgb(148,217,239) end
    end
    if vip then
        local tag=Instance.new("BillboardGui")
        tag.Name="Summit Club"
        tag.Adornee=torso
        tag.Size=UDim2.fromOffset(112,24)
        tag.StudsOffset=V(0,3,0)
        tag.MaxDistance=45
        local label=Instance.new("TextLabel",tag)
        label.Size=UDim2.fromScale(1,1)
        label.BackgroundColor3=suit
        label.TextColor3=trim
        label.Text="VIP  •  YATRA"
        label.Font=Enum.Font.GothamBold
        tag.Parent=group
    end
    if not mountain and (vip or s.look==9) and s.layer=="none" then
        attach(torso,C(),torso.Size+V(.12,.13,.13),suit)
        attach(torso,C(0,.25,-torso.Size.Z*.5-.09),V(torso.Size.X,.14,.06),vip and trim or rgb(231,249,255))
    end
    local pack=C(0,-torso.Size.Y*.07,torso.Size.Z*.5+(mountain and .57 or .42))
    attach(torso,pack,V(1.56,1.75,.8),cloth)
    attach(torso,pack*C(0,.54,.17),V(1.76,.79,.83),edge).Shape=Enum.PartType.Ball
    for sign=-1,1,2 do
        attach(torso,pack*C(sign*.76,-.35,.11),V(.39,.88,.61),cloth).Shape=Enum.PartType.Ball
        attach(torso,pack*C(sign*.76,-.01,.11),V(.27,.19,.36),rgb(146,175,179))
        attach(torso,pack*C(sign*.53,-.06,.66),V(.22,.18,.08),rgb(189,199,196),M.Metal)
    end
    attach(torso,pack*C(0,-.28,.5),V(1.37,.83,.26),edge)
    -- Sew a row of earned pins onto the rear pocket. In climbing gear
    -- shift the row below the rope coil. Pins never grant equipment stats.
    local pinY=mountain and -.55 or -.33
    local function pin(x,name,color)
        local base=pack*C(x,pinY,.657)
        attach(torso,base,V(.19,.19,.045),cloth).Name=name
        attach(torso,base*C(0,0,.03)*R(0,0,math.pi/4),V(.115,.115,.03),color,M.Metal)
    end
    if s.winterPin==1 then
        local pos=pack*C(.72,-.18,.69)
        for i=0,2 do
            attach(torso,pos*R(0,0,i*math.pi/3),V(.053,.38,.045),rgb(143,233,255),M.Neon).Name="Winter star"
        end
    end
    if (s.album or 0)>=3 then pin(-.26,"Jhula pin",rgb(120,225,188)) end
    if (s.album or 0)>=7 then pin(0,"Kedarnath pin",rgb(255,208,97)) end
    if (s.summits or 0)>0 then pin(.26,"Dome pin",rgb(188,230,255)) end
    attach(torso,pack*C(0,.89,0),V(1.96,.55,.55),edge).Shape=Enum.PartType.Cylinder
    for _,side in ipairs({-1,1}) do
        attach(torso,pack*C(side*.55,.25,.48),V(.13,1.59,.14),rgb(224,191,127))
    end
    if mountain then
        local steel=rgb(158,176,188)
        local strap=rgb(33,39,46)
        -- Coil and hardware sit behind the pouch, clear of the shoulder joints.
        -- Compact radio pouch, reflective rescue tabs and an insulated collar.
        local front=-torso.Size.Z*.5-.27
        attach(torso,C(0,torso.Size.Y*.44,0),V(torso.Size.X+.21,.27,torso.Size.Z+.48),dark)
        attach(torso,C(-.42,.16,front),V(.42,.49,.18),strap)
        attach(torso,C(-.53,.54,front),V(.055,.38,.06),dark)
        for _,side in ipairs({-1,1}) do
            attach(torso,C(side*torso.Size.X*.33,.29,front-.12),V(.23,.09,.04),rgb(236,222,155))
        end
        local rope=rgb(238,116,48)
        for j=0,9 do
            local angle=j*math.pi/5
            attach(torso,pack*C(.38*math.cos(angle),.19+.46*math.sin(angle),.76)*R(0,0,angle),
                V(.14,.33,.12),rope)
        end
        attach(torso,C(0,-torso.Size.Y*.39,-torso.Size.Z*.5-.27),V(.37,.24,.11),steel,M.Metal)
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
            local glove=char:FindFirstChild(side.."Hand") or arm
            if glove then
                local r6=glove==arm
                attach(glove,C(0,r6 and -.38*glove.Size.Y or 0,0),
                    V(glove.Size.X+.16,r6 and .57 or glove.Size.Y+.15,glove.Size.Z+.18),strap)
            end
            local thigh=char:FindFirstChild(side.."UpperLeg") or char:FindFirstChild(side.." Leg")
            if thigh then
                attach(thigh,C(0,0,0),thigh.Size+V(.16,.04,.14),polar and suit or dark)
                attach(thigh,C(0,.12*thigh.Size.Y,0),V(thigh.Size.X+.21,.14,thigh.Size.Z+.23),strap)
            end
            for _,joint in ipairs({"LowerArm","LowerLeg"}) do
                local limb=char:FindFirstChild(side..joint)
                if limb then attach(limb,C(),limb.Size+V(.15,.04,.15),joint=="LowerArm" and suit or dark) end
            end
            local clip=pack*C(sign*.99,-.44,.32)*R(0,0,sign*.31)
            for _,k in ipairs({-1,1}) do
                attach(torso,clip*C(k*.11,0,0),V(.06,.35,.06),steel,M.Metal)
                attach(torso,clip*C(0,k*.17,0),V(.26,.06,.06),rope,M.Metal)
            end
            if boot then
                attach(boot,C(0,-boot.Size.Y*.5+.26,-.06),V(boot.Size.X+.15,.51,boot.Size.Z+.29),strap)
                attach(boot,C(0,-boot.Size.Y*.5,0),V(boot.Size.X+.12,.16,boot.Size.Z+.24),steel,M.Metal)
                for j=-1,1 do
                    attach(boot,C(.32*j*boot.Size.X,-boot.Size.Y*.5,-boot.Size.Z*.47),V(.12,.24,.38),tools and trim or strap,M.Metal)
                end
            end
            attach(torso,C(sign*torso.Size.X*.32,0,-torso.Size.Z*.5-.18)*R(0,0,sign*.19),V(.21,torso.Size.Y,.13),strap)
            if polar then
                attach(torso,pack*C(sign*.66,0,.71)*R(0,0,1.57),V(2,.51,.51),steel,M.Metal).Shape=Enum.PartType.Cylinder
                attach(torso,pack*C(sign*.66,.94,.71),V(.32,.3,.31),rope,M.Metal)
            end
        end
        local head=char:FindFirstChild("Head")
        if head then
            local w,h,z=head.Size.X,head.Size.Y,head.Size.Z
            attach(head,C(0,.08,.13),V(w+.47,h+.65,z+.57),suit).Shape=Enum.PartType.Ball
            attach(head,C(0,-h*.16,-.13),V(w*.96,h*.87,z+.27),strap).Shape=Enum.PartType.Ball
            attach(head,C(0,h*.13,-z*.5-.23),V(w*.87,h*.42,.26),strap)
            for _,sign in ipairs({-1,1}) do
                attach(head,C(sign*w*.192,h*.13,-z*.5-.38)*R(0,-sign*.09,0),
                    V(w*.38,h*.31,.12),rgb(64,146,181),M.Metal)
            end
            if polar then attach(head,C(0,-.28,-z*.5-.31),V(.45,.4,.32),steel,M.Metal) end
        end
        if hand then
            local grip=C(0,hand.Name=="Right Arm" and -hand.Size.Y*.38 or 0,-hand.Size.Z*.22)*R(-.19,0,0)
            attach(hand,grip,V(.16,2.45,.16),tools and trim or strap,M.Metal)
            attach(hand,grip*C(0,1.15,-.18)*R(.16,0,0),V(.17,.18,1.28),steel,M.Metal)
            attach(hand,grip*C(0,.97,-.77)*R(-.4,0,0),V(.13,.49,.11),steel,M.Metal)
        end
    elseif torso then
        local held=hand and s.danda
        local mount=held and hand or torso
        local grip=held and C(0,hand.Name=="Right Arm" and -hand.Size.Y*.38 or 0,-hand.Size.Z*.22)*R(.1,0,.09) or pack*C(-1.12,.93,.57)*R(0,0,.12)
        local length=math.clamp((char:FindFirstChildOfClass("Humanoid").HipHeight+2.9)*.54,2.3,3)
        local function ring(y,h,w,tint,mat)
            local p=attach(mount,grip*C(0,y,0)*R(0,0,math.pi/2),V(h,w,w),tint,mat)
            p.Shape=Enum.PartType.Cylinder
            p.Name="Danda"
        end
        local metal=tools and trim or rgb(159,122,70)
        local shaft=tools and rgb(46,41,50) or rgb(137,84,46)
        if not tools and not vip then
            if s.poleFinish==1 then shaft,metal=rgb(65,42,37),rgb(95,209,162)
            elseif s.poleFinish==3 then shaft,metal=rgb(62,27,97),rgb(255,111,207)
            elseif s.poleFinish==2 then shaft,metal=rgb(41,53,94),rgb(151,232,255) end
            if (s.poleFinish or 0)>0 then
                for j=1,3 do ring(-.75-j*.12,.085,.24,metal,M.Metal) end
            end
        end
        ring(-length/2,length,.19,shaft,tools and M.Metal or M.Wood)
        if tools or (s.poleFinish or 0)>0 then
            ring(-length+.46,.56,.218,metal,M.Metal)
            ring(.63,.12,.32,metal,M.Metal)
        end
        ring(.19,1.05,.23,rgb(67,44,31),M.Fabric)
        for j=-3,6 do ring(j*.092,.033,.245,j%3==0 and metal or ochre,M.Fabric) end
        if not tools and s.poleFinish==3 then
            attach(mount,grip*C(0,.98,0)*R(0,0,.785),V(.32,.32,.32),metal,M.Neon)
        end
        ring(.77,.14,.3,metal,M.Metal)
        ring(-length+.08,.23,.19,rgb(158,176,188),M.Metal)
        ring(-length,.11,.23,dark,M.SmoothPlastic)
        if tools then
            for j=1,3 do ring(-j*.56,.14,.25,metal,M.Metal) end
            ring(-length+.23,.06,.47,metal,M.Metal)
        end
        if vip then attach(mount,grip*C(0,.94,0),V(.36,.4,.36),trim,M.Metal).Shape=Enum.PartType.Ball end
    end
    if s.layer~="none" and not mountain then
        local coat=(vip or s.look==9) and suit or s.layer=="coat" and rgb(230,166,42) or rgb(142,55,50)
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

