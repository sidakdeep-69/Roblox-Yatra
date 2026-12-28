-- Terrain cover is represented by the same boulder coordinates used for damage.
local Climate=require(script.Parent:WaitForChild("Climate"))
local V,C,R,rgb=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
return function(points,oval)
    local rng=Random.new()
    local zones={}
    for _,id in ipairs({"Landslide","Avalanche"}) do
        local snow=id=="Avalanche"
        local center=points[snow and 118 or 70]
        local side=snow and -1 or 1
        local z={pos=center,side=side,pieces={},cover={-10,9},snow=snow}
        for _,dz in ipairs(z.cover) do
            for j=0,2 do
                local q=center+V(side*(5+j*1.5),2-j,dz+j-1)
                local rock=oval("Outcrop",C(q)*R(j*.2,j,.44),5+j,7-j,7+j,rgb(75,79,85),Enum.Material.Rock)
                rock.CanCollide=true
                if snow then oval("Cornice",C(q+V(0,2,0)),5+j,3,6+j,rgb(221,232,237),Enum.Material.Snow) end
            end
        end
        for j=1,28 do
            local size=snow and (5+j%6) or (2+j%4)
            local p=oval(id,C(center),size*1.6,size,size*1.32,snow and rgb(222+j%3*8,232,242) or rgb(107,83,63),
                snow and Enum.Material.Snow or Enum.Material.Rock)
            p.Transparency=1
            if j<=5 then
                local dust=Instance.new("ParticleEmitter",p)
                dust.Name="Powder"
                dust.Enabled=false
                dust.Texture="rbxasset://textures/particles/smoke_main.dds"
                dust.Rate=8
                dust.Speed=NumberRange.new(2,5)
                dust.Lifetime=NumberRange.new(.45,.85)
                dust.Size=NumberSequence.new(3,snow and 13 or 7)
                dust.Color=ColorSequence.new(snow and rgb(230,240,249) or rgb(173,151,123))
                dust.Transparency=NumberSequence.new(.32,1)
            end
            z.pieces[j]=p
        end
        zones[id]=z
    end
    local api={}
    local function trigger(z,now)
        z.start=now
        z.done=false
        z.again=now+rng:NextInteger(34,68)
        z.strength=rng:NextNumber(.78,1.25)
    end
    function api.test(id,now)
        local z=zones[id]
        if not z then return end
        trigger(z,now)
        return z.pos+V(0,5,50)
    end
    function api.draw(now)
        for _,z in pairs(zones) do
            if z.start and now-z.start<=10 then
                local age=now-z.start
                for j,p in ipairs(z.pieces) do
                    local dust=j<=5 and age<6
                    local t=dust and (age*.85+j*.22)%1 or math.clamp((age-5.6-(j-1)*.043)/2.23,0,1)
                    if t>0 and t<1 then
                        local x=dust and (31-17*t) or (43-68*t)
                        local y=math.max(0,x-4)^1.25*.57+1.6+math.sin(t*3.14)*z.strength
                        if j<=5 then p.Powder.Enabled=dust end
                        p.Transparency=dust and 1 or (z.snow and .1 or 0)
                        p.CFrame=C(z.pos+V(z.side*x,y,(j*7)%29-14))*R(j,t*5,t*8)
                    else
                        if j<=5 then p.Powder.Enabled=false end
                        if p.Transparency~=1 then p.Transparency=1 end
                    end
                end
            elseif z.start and not z.done then
                for j,p in ipairs(z.pieces) do
                    if j<=5 then p.Powder.Enabled=false end
                    p.Transparency=1
                end
                z.done=true
            end
        end
    end
    function api.check(s,root,now)
        for id,z in pairs(zones) do
            local offset=root.Position-z.pos
            if offset.Z>=-28 and offset.Z<115 and math.abs(offset.X)<36 then
                if not z.start or now>=z.again then trigger(z,now) end
                local protected=false
                for _,dz in ipairs(z.cover) do
                    if offset.X*z.side<3 and math.abs(offset.Z-dz)<4.5 then protected=true end
                end
                local stage,value=Climate.hit(s,id,z.start,now,not protected,offset.Y,offset.Z)
                if stage=="warning" then return (z.snow and "Snow cracking overhead" or "Loose stones above").." • Seek cover or wait" end
                if stage=="hit" then
                    if not root.Anchored then
                        root:ApplyImpulse(V(-z.side*12,5,13)*root.AssemblyMass*z.strength)
                    end
                    return id.." • −"..value.." HP",true
                end
                if stage=="active" then return protected and "Sheltered by rock" or id.." • Keep back" end
            end
        end
    end
    return api
end
