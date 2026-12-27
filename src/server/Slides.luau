local Climate=require(script.Parent:WaitForChild("Climate"))
local V,C,R,rgb=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
return function(points,marker,oval)
    local zones={}
    for _,id in ipairs({"Landslide","Avalanche"}) do
        local snow=id=="Avalanche"
        local center=points[snow and 118 or 70]
        local side=snow and -1 or 1
        local z={pos=center,side=side,pieces={},safe=snow and "RIGHT" or "LEFT"}
        marker(-side,"SAFE "..z.safe,rgb(26,103,77),center)
        z.sign=marker(side,string.upper(id),rgb(155,68,38),center)
        for j=1,15 do
            local p=oval(id,C(center),2+j%4,2+j%3,3+j%3,snow and rgb(224,238,246) or rgb(107,83,63),
                snow and Enum.Material.Snow or Enum.Material.Rock)
            p.Transparency=1
            z.pieces[j]=p
        end
        zones[id]=z
    end
    local api={}
    function api.test(id,now)
        local z=zones[id]
        if not z then return end
        z.start=now
        z.done=false
        return z.pos+V(0,5,50)
    end
    function api.draw(now)
        for _,z in pairs(zones) do
            if z.start and now-z.start<=10 then
                local age=now-z.start
                z.sign.Text=age<6 and ("WAIT "..math.ceil(6-age)) or (age<9 and "DANGER" or "CLEAR")
                for j,p in ipairs(z.pieces) do
                    local t=math.clamp((age-6-(j-1)*.11)/1.46,0,1)
                    if t>0 and t<1 then
                        p.Transparency=0
                        p.CFrame=C(z.pos+V(z.side*(2+13*(1-t)),1.3+15*(1-t)^2,(j*7)%23-11))*R(j,t*5,t*8)
                    else p.Transparency=1 end
                end
            elseif z.start and not z.done then
                for _,p in ipairs(z.pieces) do p.Transparency=1 end
                z.sign.Text="CLEAR"
                z.done=true
            end
        end
    end
    function api.check(s,pos,now)
        for id,z in pairs(zones) do
            local offset=pos-z.pos
            if offset.Z>=-21 and offset.Z<100 and math.abs(offset.X)<33 then
                if not z.start or now-z.start>35 then z.start=now z.done=false end
                local stage,value=Climate.hit(s,id,z.start,now,offset.X*z.side>0 and math.abs(offset.X)<9,offset.Y,offset.Z)
                if stage=="warning" then return id.." in "..value.."s • Keep "..z.safe.." or wait" end
                if stage=="hit" then return id.." • −"..value.." HP",true end
                if stage=="active" then return id.." • Stay "..z.safe end
                return "Path clear • Cross now"
            end
        end
    end
    return api
end
