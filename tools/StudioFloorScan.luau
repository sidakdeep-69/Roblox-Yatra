-- Run once in the Studio SERVER command bar during Play after the ready line.
-- Read-only. Report terrain above a tread or two overlapping upward faces.
do
    local root=assert(workspace:FindFirstChild("Yatra"),"Start a server playtest first")
    local names={["Split slate paver"]=true,Flagstone=true,["Arrival court"]=true,
        ["Bazaar paving"]=true,["Paved court"]=true,["Wind shelf"]=true,
        ["Forest plaza"]=true,["Plank floor"]=true,["Village terrace"]=true,
        Stop=true,["Rest landing"]=true,["Trail foundation"]=true,["Trail bed"]=true}
    local surfaces={workspace.Terrain}
    for _,p in ipairs(root:GetDescendants()) do
        if p:IsA("BasePart") and names[p.Name] then table.insert(surfaces,p) end
    end
    local filter=RaycastParams.new()
    filter.FilterType=Enum.RaycastFilterType.Include
    filter.FilterDescendantsInstances=surfaces
    local count,issues=0,0
    for i=2,#surfaces do
        local p=surfaces[i]
        if p.Name~="Trail foundation" and p.Name~="Trail bed" then
            local grid=p.Size.X>20 and 8 or 2
            for j=0,grid do
                for k=0,grid do
                    local top=p.CFrame:PointToWorldSpace(Vector3.new((j/grid-.5)*p.Size.X*.92,
                        p.Size.Y*.5,(k/grid-.5)*p.Size.Z*.92))
                    local hit=workspace:Raycast(top+Vector3.new(0,6,0),Vector3.new(0,-7,0),filter)
                    count=count+1
                    if hit and hit.Instance~=p then
                        local diff=hit.Position.Y-top.Y
                        if (hit.Instance==workspace.Terrain and diff>0) or math.abs(diff)<.025 then
                            issues=issues+1
                            if issues<=15 then warn("[Floor]",p.Name,hit.Instance.Name,top,diff) end
                        end
                    end
                end
            end
        end
        if i%60==0 then task.wait() end
    end
    print("[Floor] sampled",count,"potential issues",issues)
end
