-- Share the same four visitors across the server. Stagger replacements so
-- the entire group never changes at once. No client picks the stop or reward.
return function(map,points,figures,act)
    local rng=Random.new()
    local V,C,rgb=Vector3.new,CFrame.new,Color3.fromRGB
    local zones={{9,11,14},{34,39,53,57},{68,77,81,88},{103,108,116,130}}
    local roles={
        {"Shop","Mohan • Trail merchant","Buy supplies",rgb(174,85,46)},
        {"TrailGuide","Dev • Mountain guide","Take a breather",rgb(42,107,119)},
        {"Shop","Neel • Caravan store","Buy supplies",rgb(92,82,144)},
        {"TrailTea","Meera • Chai stop","Warm up",rgb(169,60,68)}
    }
    local function visit(index,role)
        local a,b=points[index-1],points[index]
        local dir=V(b.X-a.X,0,b.Z-a.Z)
        local side=rng:NextInteger(0,1)==0 and -1 or 1
        local base=C(a:Lerp(b,.5))*CFrame.lookAt(Vector3.zero,dir)*C(side*4.45,0,0)*CFrame.Angles(0,-side*math.pi/2,0)
        local model=Instance.new("Model")
        model.Name=role[2]
        local function prop(name,x,y,z,w,h,d,tint)
            local p=Instance.new("Part")
            p.Name=name
            p.Size=V(w,h,d)
            p.CFrame=base*C(x,y,z)
            p.Color=tint
            p.Anchored=true
            p.CanCollide=false
            p.CanTouch=false
            p.CanQuery=false
            p.CastShadow=false
            p.Parent=model
            return p
        end
        figures.vendor(prop,role[1],role[4])
        local crate=prop("Supply trunk",1.8,.67,-.62,1.65,1.7,1.5,rgb(125,83,51))
        crate.Material=Enum.Material.WoodPlanks
        prop("Canvas roll",1.8,1.87,-.62,1.89,.79,.79,role[4]).Shape=Enum.PartType.Cylinder
        local anchor=prop("Offer",0,3,0,.3,.3,.3,role[4])
        anchor.Transparency=1
        local prompt=Instance.new("ProximityPrompt")
        prompt.ObjectText=role[2]
        prompt.ActionText=role[3]
        prompt.RequiresLineOfSight=false
        prompt.MaxActivationDistance=8
        prompt.HoldDuration=.55
        prompt.Triggered:Connect(function(p)
            if model.Parent==map and anchor.Parent==model then act(p,role[1],anchor,9) end
        end)
        prompt.Parent=anchor
        model.Parent=map
        return model,anchor
    end
    for i=#roles,2,-1 do
        local j=rng:NextInteger(1,i)
        roles[i],roles[j]=roles[j],roles[i]
    end
    local active,last,anchors={},{},{}
    local players=game:GetService("Players")
    local function replace(i)
        local zone=zones[i]
        -- Keep a visitor in place while anyone is browsing or approaching.
        if anchors[i] then
            for _,p in ipairs(players:GetPlayers()) do
                local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                if root and (root.Position-anchors[i].Position).Magnitude<45 then return end
            end
        end
        local nextIndex=rng:NextInteger(1,#zone-(last[i] and 1 or 0))
        if last[i] and nextIndex>=last[i] then nextIndex=nextIndex+1 end
        if active[i] then active[i]:Destroy() end
        active[i],anchors[i]=visit(zone[nextIndex],roles[i])
        last[i]=nextIndex
    end
    for i=1,#zones do replace(i) end
    local i=1
    while map.Parent do
        task.wait(35)
        if not map.Parent then break end
        replace(i)
        i=i%#zones+1
    end
end
