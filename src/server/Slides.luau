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
            if snow then
                p.CastShadow=false
                p.CanTouch=false
                p.CanQuery=false
                p.Size=V(size*1.6,size*.64,size*1.35)
            end
            if j<=5 or (snow and j%2==0) then
                local dust=Instance.new("ParticleEmitter",p)
                dust.Name="Powder"
                dust.Enabled=false
                dust.Texture="rbxasset://textures/particles/smoke_main.dds"
                dust.Rate=snow and 12 or 8
                if snow then
                    dust.SpreadAngle=Vector2.new(50,65)
                    dust.Acceleration=V(-side*9,3,0)
                    dust.Rotation=NumberRange.new(-180,180)
                    dust.RotSpeed=NumberRange.new(-35,35)
                end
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
                    if z.snow then
                        -- Four overlapping waves. The first reaches the trail at six seconds.
                        local row=math.floor((j-1)/7)
                        local lane=(j-1)%7-3
                        local start=4.75+row*.78+.07*math.abs(lane)+.05*math.sin(j)
                        local t=math.clamp((age-start)/2.27,0,1)
                        local crack=j<=5 and age>=1 and age<4.75
                        local plume=p:FindFirstChild("Powder")
                        if plume then plume.Enabled=crack or (t>0 and t<.91) end
                        if crack or (t>0 and t<1) then
                            local x=crack and (38-(age-1)*2) or 43-72*t^.93
                            local height=math.max(0,x-4)^1.25*.57+1.1+row*.46
                            local span=crack and (j-3)*5 or lane*(3.5+1.55*t)+math.sin(j+t*4)
                            p.CFrame=C(z.pos+V(z.side*x,height,span))*R(.08*math.sin(j+t*6),.13*lane,.14*math.sin(j+5*t))
                            p.Transparency=crack and 1 or 1-.78*math.clamp(math.min(t*6,(1-t)*4),0,1)
                        else
                            p.Transparency=1
                        end
                    else
                        local dust=j<=5 and age<6
                        local t=dust and (age*.85+j*.22)%1 or math.clamp((age-5.6-(j-1)*.043)/2.23,0,1)
                        if t>0 and t<1 then
                            local x=dust and (31-17*t) or (43-68*t)
                            local y=math.max(0,x-4)^1.25*.57+1.6+math.sin(t*3.14)*z.strength
                            if j<=5 then p.Powder.Enabled=dust end
                            p.Transparency=dust and 1 or (z.snow and .1 or 0)
                            p.CFrame=C(z.pos+V(z.side*x,y,(j*7)%29-14))*R(j,t*5,t*8)
                        else
                            if p:FindFirstChild("Powder") then p.Powder.Enabled=false end
                            if p.Transparency~=1 then p.Transparency=1 end
                        end
                    end
                end
            elseif z.start and not z.done then
                for j,p in ipairs(z.pieces) do
                    if p:FindFirstChild("Powder") then p.Powder.Enabled=false end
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
