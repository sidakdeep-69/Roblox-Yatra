-- Original profile sculptures. Only the plinth and streaming markers replicate.
-- Editable content stays client-local. A faceted version uses ordinary Parts
-- and WedgeParts when mesh creation is unavailable or the device budget is low.
local Figures={}
local V,C,R,rgb=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
local M=Enum.Material
local tags=game:GetService("CollectionService")
local tag="YatraSculpture"
local leather,ebony,brass,wool=rgb(67,38,27),rgb(35,29,28),rgb(215,160,72),rgb(233,207,159)
local function part(parent,name,frame,size,tint,material,kind,solid)
    local p=Instance.new(kind=="Wedge" and "WedgePart" or "Part")
    p.Name=name
    p.Size=size
    p.CFrame=frame
    p.Anchored=true
    p.CanCollide=solid==true
    p.CanQuery=solid==true
    p.CanTouch=false
    p.Color=tint
    p.Material=material or M.SmoothPlastic
    if kind=="Oval" then p.Shape=Enum.PartType.Ball end
    if kind=="Rod" then p.Shape=Enum.PartType.Cylinder end
    p.Parent=parent
    return p
end
local function marker(parent,name,cf,coat,cloth)
    local p=part(parent,name,cf,V(.2,.2,.2),coat)
    p.Transparency=1
    p.CastShadow=false
    p:SetAttribute("Cloth",cloth)
    tags:AddTag(p,tag)
end
function Figures.mule(map,origin,angle,coat,cloth)
    marker(map,"Pack mule",C(origin)*R(0,angle,0),coat,cloth)
end
function Figures.nandi(site,base)
    local f=C(base+V(0,0,-29))
    local grey,edge=rgb(90,91,93),rgb(163,152,132)
    part(site,"Stone footing",f*C(0,.26,0),V(6.4,.52,8.5),grey,M.Cobblestone,nil,true)
    part(site,"Lower moulding",f*C(0,.57,0),V(6.14,.16,8.24),edge,M.Slate,nil,true)
    part(site,"Nandi pedestal",f*C(0,.91,0),V(5.78,.55,7.91),grey,M.Slate,nil,true)
    part(site,"Granite lip",f*C(0,1.26,0),V(6.12,.21,8.26),edge,M.Slate,nil,true)
    for _,s in ipairs({-1,1}) do
        for j=-3,3 do
            part(site,"Carved border",f*C(2.91*s,.91,j)*R(.785,0,0),V(.1,.31,.31),edge,M.Slate)
        end
    end
    marker(site,"Nandi",f*C(0,1.36,0),rgb(79,74,70),rgb(228,144,32))
end

-- A triangle split at the altitude to its longest edge gives two right wedges.
local function facet(model,a,b,c,color,material)
    local ab,bc,ca=(a-b).Magnitude,(b-c).Magnitude,(c-a).Magnitude
    if ab>bc and ab>=ca then a,b,c=c,a,b elseif ca>bc then a,b,c=b,c,a end
    local z=(c-b).Unit
    local t=(a-b):Dot(z)
    local rise=a-b-z*t
    if rise.Magnitude<.005 then return end
    local y=rise.Unit
    local x=y:Cross(z)
    local function half(v,span,side)
        if span>.005 then
            local frame=CFrame.fromMatrix((a+v)*.5,x*side,y,z*side)
            part(model,"Facet",frame,V(.013,rise.Magnitude+.005,span+.005),color,material,"Wedge")
        end
    end
    half(b,t,1)
    half(c,(c-b).Magnitude-t,-1)
end

-- Stations are {x,y,z,transverse radius,depth radius}. Their axes follow
-- the centreline, so the hocks, noses and horns can turn as well as taper.
local function carver(model,mesh,stone)
    local material=stone and M.Slate or M.SmoothPlastic
    local function loft(color,path,shell,axis)
        local count=mesh and (shell and 12 or 8) or 6
        local previous,lastPoint
        local shade=mesh and mesh:AddColor(color,1)
        local function point(p)
            if not mesh then return p end
            return {mesh:AddVertex(p),mesh:AddNormal()}
        end
        local function triangle(a,b,c)
            if not mesh then return facet(model,a,b,c,color,material) end
            local face=mesh:AddTriangle(a[1],b[1],c[1])
            mesh:SetFaceNormals(face,{a[2],b[2],c[2]})
            mesh:SetFaceColors(face,{shade,shade,shade})
        end
        local function center(i)
            local p=path[math.clamp(i,1,#path)]
            return V(p[1],p[2],p[3])
        end
        for i,row in ipairs(path) do
            local p=center(i)
            if not mesh and not shell then
                if lastPoint then
                    local old=path[i-1]
                    local r=math.max(old[4],row[4])
                    local d=math.max(old[5],row[5])
                    local f=CFrame.lookAt((p+lastPoint)/2,p,axis or V(1,0,0))
                    local len=(p-lastPoint).Magnitude
                    part(model,"Contour",f,V(2*d,2*r,len+math.min(r,d)*1.21),color,material,"Oval")
                end
            else
                local along=(center(i+1)-center(i-1)).Unit
                local up=along:Cross(axis or V(1,0,0)).Unit
                local side=up:Cross(along)
                local ring={}
                for j=1,count do
                    local angle=(j-.5)*math.pi*2/count
                    ring[j]=point(p+side*(row[4]*math.cos(angle))+up*(row[5]*math.sin(angle)))
                end
                local cap=(i==1 or i==#path) and point(p)
                for j=1,count do
                    local k=j%count+1
                    if previous then
                        triangle(previous[j],previous[k],ring[j])
                        triangle(previous[k],ring[k],ring[j])
                    end
                    if i==1 then triangle(cap,ring[k],ring[j])
                    elseif i==#path then triangle(cap,ring[j],ring[k]) end
                end
                previous=ring
            end
            lastPoint=p
        end
    end
    local function line(name,a,b,width,tint,mat)
        local f=CFrame.lookAt((a+b)*.5,b)*R(0,math.pi/2,0)
        part(model,name,f,V((a-b).Magnitude+.04,width,width),tint,mat or M.Fabric,"Rod")
    end
    local function bead(name,x,y,z,w,h,d,tint,tilt,mat)
        part(model,name,C(x,y,z)*R(tilt or 0,0,0),V(w,h,d),tint,mat or material,"Oval")
    end
    return loft,line,bead
end
local function packAnimal(model,mesh,coat,cloth,moving)
    local loft,line,bead=carver(model,mesh,false)
    local pale,inner,hoof=rgb(204,187,161),rgb(127,88,76),rgb(49,43,39)
    -- Croup, flank, barrel, withers and breast.
    loft(coat,{{0,3.2,2.18,.34,.42},{0,3.23,1.62,.85,.94},{0,3,.47,1,1.05},
        {0,3,-.6,.99,1.06},{0,3.13,-1.46,.83,1.05},{0,3.21,-1.97,.44,.6}},true)
    loft(coat,{{0,3,-1.27,.76,.88},{0,3.76,-1.69,.69,.86},
        {0,4.54,-2.17,.49,.64},{0,4.99,-2.51,.39,.47}},true)
    loft(coat,{{0,5.18,-2.25,.35,.4},{0,4.99,-2.73,.54,.7},
        {0,4.72,-3.21,.44,.47},{0,4.27,-3.74,.35,.33}},true)
    loft(pale,{{0,4.48,-3.5,.37,.34},{0,4.21,-3.81,.41,.34},{0,4.07,-3.99,.32,.23}})
    loft(ebony,{{0,3.84,-.97,.16,.2},{0,4.33,-1.3,.16,.23},{0,5.1,-1.88,.14,.29},{0,5.55,-2.4,.09,.14}})
    loft(ebony,{{0,3.53,2.09,.12,.11},{.07,2.92,2.39,.16,.14},{.16,1.94,2.55,.23,.19},{.29,1.13,2.52,.21,.16},{.42,.72,2.4,.04,.04}})
    for _,s in ipairs({-1,1}) do
        local x=s*.61
        local z=1.51+s*.18
        if not moving then
        -- Stifle points forwards. Hock points back above the cannon bone.
        loft(coat,{{x,3.53,z,.35,.52},{x,2.86,z-.12,.45,.69},
            {x,2.37,z-.34,.32,.39},{x,1.6,z+.24,.17,.24}})
        loft(coat,{{x,3.45,-z,.31,.44},{x,2.56,-z,.34,.44},
            {x,2.1,-z+.12,.22,.27},{x,1.55,-z,.17,.19}})
        for _,rear in ipairs({false,true}) do
            local knee=rear and z+.24 or -z
            local ankle=rear and z+.07 or -z+.03
            loft(coat,{{x,1.72,knee,.17,.19},{x,1.43,knee,.16,.18},{x,.63,ankle,.115,.14}})
            loft(pale,{{x,.84,ankle,.13,.15},{x,.51,ankle+.03,.17,.19},{x,.27,ankle-.11,.155,.18}})
            loft(hoof,{{x,.36,ankle-.08,.17,.19},{x,.12,ankle-.15,.24,.29},{x,.025,ankle-.18,.25,.3}})
        end
        end
        local u=s*.28
        loft(coat,{{u,5.31,-2.55,.095,.16},{u*1.38,5.93,-2.53,.15,.22},
            {u*1.86,6.39,-2.47,.115,.16},{u*2.04,6.65,-2.44,.017,.026}})
        loft(inner,{{u*1.13,5.63,-2.71,.04,.045},{u*1.52,6,-2.73,.093,.037},{u*1.88,6.4,-2.61,.02,.018}})
        bead("Eye",s*.483,5.04,-2.97,.16,.2,.21,ebony)
        bead("Catchlight",s*.553,5.08,-3,.033,.044,.04,wool)
        bead("Nostril",s*.268,4.16,-4,.13,.096,.15,ebony,-.4)
        line("Cheek strap",V(s*.43,5.34,-2.59),V(s*.48,4.58,-3.43),.096,leather)
        line("Nose band",V(s*.48,4.58,-3.43),V(0,4.85,-3.61),.109,cloth)
        line("Rein",V(s*.47,4.53,-3.48),V(s*.67,3.59,-2.03),.058,leather)
        line("Rein",V(s*.67,3.59,-2.03),V(s*.64,4.15,-.79),.058,leather)
        bead("Brass cheek ring",s*.48,4.54,-3.46,.116,.2,.2,brass,0,M.Metal)
        -- Felted saddle cloth, bulging panniers and hand-tied luggage.
        local xx=1.08*s
        loft(cloth,{{xx,2.78,1.1,.29,.47},{xx,3.11,.8,.4,.68},
            {xx,3.16,-.64,.41,.72},{xx,3.1,-.94,.29,.51}})
        for j=-1,1,2 do
            local k=.12+j*.64
            line("Pannier braid",V(1.45*s,2.67,k),V(1.48*s,3.65,k),.11,wool)
            line("Lashing",V(1.48*s,3.65,k),V(.73*s,4.44,k),.1,wool)
            bead("Copper clasp",1.5*s,3.56,k,.11,.19,.22,brass,0,M.Metal)
            bead("Wool knot",1.45*s,2.69,k,.2,.18,.18,cloth)
            bead("Tassel",1.45*s,2.51,k,.16,.34,.16,brass)
        end
        line("Cross stitch",V(1.51*s,2.86,-.51),V(1.51*s,3.53,.76),.057,wool)
        line("Cross stitch",V(1.51*s,2.86,.76),V(1.51*s,3.53,-.51),.057,wool)
        line("Blanket binding",V(.98*s,3.76,-1.09),V(.98*s,3.76,1.35),.14,brass)
        line("Girth",V(.83*s,3.92,-1),V(.99*s,2.7,-1),.13,leather)
    end
    loft(cloth,{{0,3.71,1.42,.75,.19},{0,3.79,1.18,1.02,.31},{0,3.87,-1.01,1.02,.26},{0,3.76,-1.2,.76,.16}})
    line("Bedroll",V(-.91,4.33,.82),V(.91,4.33,.82),.64,ebony)
    line("Bedroll",V(-.91,4.35,-.15),V(.91,4.35,-.15),.88,leather)
    for _,j in ipairs({-.58,.58}) do
        line("Rope",V(j,4.79,-.48),V(j,4.64,1.03),.103,wool)
    end
end
local function sculpture(model,mesh,stone)
    local loft,line,bead=carver(model,mesh,true)
    local rim=rgb(108,98,83)
    -- Recumbent zebu. The shoulder hump rises from the back, leaving a
    -- shallow saddle behind the neck and the folded knees under the breast.
    loft(stone,{{0,1.11,3.34,.58,.83},{0,1.28,2.87,1.51,1.16},{0,1.36,1.69,1.94,1.44},
        {0,1.4,.16,1.89,1.46},{0,1.48,-1.11,1.68,1.53},{0,1.4,-2.12,1.17,1.21}},true)
    loft(stone,{{0,2.42,.92,1.11,.39},{0,2.76,-.24,1.22,.73},{0,2.9,-.78,1.13,.85},{0,2.59,-1.54,.91,.5}})
    loft(stone,{{0,1.53,-1.28,1.44,1.17},{0,2.17,-1.79,1.29,1.23},
        {0,3,-2.25,.97,.97},{0,3.55,-2.43,.82,.74}},true)
    loft(stone,{{0,3.59,-1.99,.62,.61},{0,3.63,-2.6,1.02,.93},
        {0,3.51,-3.29,.78,.73},{0,3.49,-4.02,.71,.52}},true)
    -- Raised snout, lip, dewlap and the loop of the carved stone collar.
    bead("Muzzle",0,3.54,-3.97,1.55,.98,.84,stone)
    bead("Lower lip",0,3.23,-3.95,1.26,.42,.78,rim)
    loft(stone,{{0,2.93,-3,.47,.39},{0,2.24,-2.92,.4,.45},{0,1.34,-2.37,.28,.32}})
    for _,s in ipairs({-1,1}) do
        loft(stone,{{s*1.27,1.35,2.21,.57,.87},{s*1.67,.68,1.59,.52,.66},{s*1.78,.43,.58,.4,.42}})
        loft(stone,{{s*1.46,.48,-.3,.44,.45},{s*1.62,.4,-1.37,.46,.39},
            {s*1.65,.42,-2.51,.44,.44},{s*1.46,.38,-2.9,.29,.31}})
        loft(stone,{{s*.68,4.06,-2.34,.32,.34},{s*.95,4.34,-2.27,.27,.3},
            {s*1.1,4.62,-2.34,.17,.21},{s*1.04,4.78,-2.64,.088,.11},{s*.93,4.8,-2.83,.017,.02}},false,V(0,1,0))
        loft(stone,{{s*.77,3.84,-2.5,.18,.17},{s*1.24,3.72,-2.24,.28,.23},
            {s*1.69,3.64,-1.91,.043,.04}},false,V(0,1,0))
        bead("Carved eyelid",s*.918,3.82,-2.98,.27,.38,.57,rim,.24)
        bead("Eye",s*1.003,3.82,-3.02,.18,.19,.33,ebony,.24)
        bead("Nostril",s*.396,3.68,-4.29,.23,.14,.12,ebony)
        local prev=V(0,3.61,-1.07)
        for i=1,14 do
            local t=i*math.pi/14
            local q=V(1.63*s*math.sin(t),2.25+1.19*math.cos(t),-2.08+1.09*math.cos(t))
            line("Carved necklace",prev+V(0,-.22,.24),q+V(0,-.22,.24),.14,rim,M.Slate)
            bead("Flowers",q.X,q.Y,q.Z,.38,.37,.4,i%3==0 and rgb(245,192,54) or rgb(219,109,28),0,M.Fabric)
            prev=q
        end
    end
    bead("Bell",0,.77,-3.21,.43,.56,.4,brass,0,M.Metal)
    -- The tail is carved in low relief on the side seen from the approach.
    loft(rim,{{0,2.17,2.83,.14,.11},{0,1.48,3.43,.13,.14},{.09,.81,3.48,.14,.14},{.65,.36,3.18,.21,.14},{1.1,.3,2.96,.13,.11}})
end
local function template(markerPart,mesh)
    local model=Instance.new("Model")
    model.Name=markerPart.Name.." • local relief"
    if markerPart.Name=="Nandi" then sculpture(model,mesh,markerPart.Color)
    else packAnimal(model,mesh,markerPart.Color,markerPart:GetAttribute("Cloth"),markerPart.Name=="Caravan") end
    if mesh then
        -- Store vertices relative to the bounding box, then restore its
        -- translation exactly once alongside the marker-local tack and beads.
        local center=mesh:GetCenter()
        for _,id in ipairs(mesh:GetVertices()) do
            mesh:SetPosition(id,mesh:GetPosition(id)-center)
        end
        local asset=game:GetService("AssetService")
        local p=asset:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
        p.Name="Profile sculpture"
        p.Anchored=true
        p.CanTouch=false
        p.CanCollide=false
        p.CanQuery=false
        p.Color=rgb(255,255,255)
        p.CFrame=C(center)
        p.Parent=model
    end
    return model
end
local function build(p)
    local mesh
    local ok,result=pcall(function()
        mesh=game:GetService("AssetService"):CreateEditableMesh()
        if mesh then return template(p,mesh) end
    end)
    if ok and result then return result,mesh end
    if mesh then mesh:Destroy() end
    return template(p,nil)
end
-- One shared body with separate articulated legs for passing animals.
function Figures.caravan()
    local markerPart=Instance.new("Part")
    markerPart.Name="Caravan"
    markerPart.Color=rgb(132,90,64)
    markerPart:SetAttribute("Cloth",rgb(158,54,41))
    local body,mesh=build(markerPart)
    markerPart:Destroy()
    body.WorldPivot=C()
    return body,mesh
end
-- Max three cached templates (one sacred sculpture, two load colours). Cull
-- distant detail independently of the place's streaming radius.
function Figures.render()
    if Figures.started then return end
    Figures.started=true
    local cache,visible={},{}
    local timer,busy=0,false
    local function remove(p)
        if visible[p] then visible[p]:Destroy() visible[p]=nil end
    end
    tags:GetInstanceRemovedSignal(tag):Connect(remove)
    local function update()
        local cam=workspace.CurrentCamera
        if not cam then return end
        for _,p in ipairs(tags:GetTagged(tag)) do
            if p:IsDescendantOf(workspace) then
                local distance=(cam.CFrame.Position-p.Position).Magnitude
                if distance>185 then remove(p)
                elseif distance<157 and not visible[p] then
                    local key=p.Name..tostring(p.Color)
                    if not cache[key] then
                        local source,mesh=build(p)
                        cache[key]={source=source,mesh=mesh}
                    end
                    if p:IsDescendantOf(workspace) then
                        local copy=cache[key].source:Clone()
                        for _,piece in ipairs(copy:GetChildren()) do
                            piece.CFrame=p.CFrame*piece.CFrame
                        end
                        copy.Parent=workspace
                        visible[p]=copy
                    end
                end
            end
        end
    end
    game:GetService("RunService").Heartbeat:Connect(function(dt)
        timer=timer+dt
        if busy or timer<.4 then return end
        busy,timer=true,0
        local ok,reason=pcall(update)
        busy=false
        if not ok then warn("[Yatra] Sculptures",reason) end
    end)
end
-- Mission vendors face the approaching player (+Z). The booth supplies the
-- parent and tags each piece of the guide so her entire silhouette can hide.
function Figures.vendor(prop,key,tint)
    local clinic=key=="Medic" or key=="Reunite"
    local worker=key=="Worker" or key=="Shop"
    local skin=clinic and rgb(178,117,78) or worker and rgb(153,94,62) or rgb(192,133,91)
    local cloth=clinic and rgb(227,228,210) or key=="Meet" and rgb(175,67,39) or tint
    local trim=clinic and rgb(32,112,117) or key=="Worker" and rgb(241,161,52) or wool
    local function piece(name,x,y,z,w,h,d,col,mat,round,angle)
        local p=prop(name,x,y,z,w,h,d,col)
        p.Material=mat or M.SmoothPlastic
        p.CanTouch=false
        p.CanQuery=false
        if round then p.Shape=Enum.PartType.Ball end
        if angle then p.CFrame=p.CFrame*angle end
        return p
    end
    for _,s in ipairs({-1,1}) do
        piece("Trousers",s*.38,1.07,-.66,.63,1.98,.71,rgb(49,56,68),M.Fabric)
        piece("Boot",s*.38,.19,-.49,.72,.49,1,leather)
        piece("Sleeve",s*.97,3.34,-.53,.53,1.29,.69,cloth,M.Fabric,false,R(0,0,s*.16))
        piece("Bent sleeve",s*.96,3.02,.01,.57,.58,1.18,cloth,M.Fabric,false,R(0,-s*.19,0))
        piece("Cuff",s*.84,3.04,.54,.58,.56,.21,trim,M.Fabric)
        piece("Hand",s*.81,3.04,.8,.5,.43,.6,skin,nil,true)
    end
    piece("Jacket",0,3,-.62,1.74,2.11,1.05,cloth,M.Fabric)
    piece("Pocket",-.48,3.27,-.05,.52,.39,.095,trim,M.Fabric)
    piece("Name tag",-.48,3.37,.013,.39,.14,.042,wool)
    for _,s in ipairs({-1,1}) do
        piece("Shoulder panel",s*.71,3.92,-.58,.44,.16,1.08,trim,M.Fabric)
        piece("Eye glint",s*.258+.023,4.698,.105,.035,.04,.035,wool,nil,true)
    end
    piece("Seam",0,3.44,-.08,.06,1,.05,trim,M.Fabric)
    piece("Collar",0,4,-.57,1.59,.33,1.22,trim,M.Fabric)
    piece("Face",0,4.65,-.55,1.46,1.52,1.32,skin,nil,true)
    piece("Hair",0,4.86,-.78,1.57,1.55,1.22,ebony,nil,true)
    for _,s in ipairs({-1,1}) do
        piece("Eye",s*.258,4.66,.076,.10,.15,.065,ebony,nil,true)
        piece("Brow",s*.264,4.84,.04,.215,.049,.045,ebony,nil,false,R(0,0,-s*.13))
        piece("Ear",s*.68,4.57,-.54,.2,.32,.19,skin,nil,true)
        if not worker then piece("Stud",s*.709,4.43,-.45,.116,.116,.105,brass,M.Metal,true) end
    end
    piece("Smile",0,4.38,.073,.236,.046,.052,rgb(109,48,41))
    if clinic then
        piece("Hair bun",0,5.21,-1.36,.82,.73,.68,ebony,nil,true)
        piece("Bindi",0,4.96,.065,.086,.086,.075,rgb(151,47,36),nil,true)
        piece("Clinic badge",.45,3.5,-.058,.48,.53,.08,trim,M.Fabric)
        piece("Medical emblem",.45,3.5,-.006,.35,.09,.04,wool)
        piece("Medical emblem",.45,3.5,-.006,.09,.35,.04,wool)
        for _,s in ipairs({-1,1}) do
            piece("Stethoscope tube",s*.22-.38,3.73,.07,.068,.77,.068,ebony,nil,false,R(0,0,-s*.4))
        end
        piece("Chestpiece",-.38,3.33,.115,.26,.26,.11,rgb(119,142,146),M.Metal,true)
    else
        piece("Wool hat",0,5.28,-.58,1.64,.93,1.54,key=="Meet" and brass or tint,M.Fabric,true)
        piece("Knit brim",0,5.08,-.58,1.72,.25,1.59,trim,M.Fabric,true)
        piece("Scarf end",-.43,3.55,.031,.4,1.02,.15,trim,M.Fabric,false,R(0,0,-.12))
        if worker then
            piece("Moustache",0,4.46,.075,.56,.12,.1,ebony,nil,true)
            piece("Apron pocket",.47,3.37,-.047,.56,.43,.08,leather,M.Fabric)
            piece("Pencil",.51,3.6,-.025,.07,.43,.07,brass,M.Wood)
        end
    end
end
return Figures
