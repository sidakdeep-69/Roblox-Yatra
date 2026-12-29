-- The server controls clipping, movement, rewards and expedition shopping.
local D=require(script.Parent:WaitForChild("Dome"))
local Climb={}
function Climb.release(s,root)
    if s.rope then
        if root then
            root.Anchored=false
            root.AssemblyLinearVelocity=Vector3.zero
        end
        s.rope=nil
        s.peak=nil
    end
end
function Climb.clip(s,root,i,down)
    local gate=i+5+(down and 1 or 0)
    if s.lake==0 or s.rope or s.lakeStage~=gate or (s.down==1)~=down then
        return "Check in at the previous camp first."
    end
    s.run=false
    s.rope={wall=i,t=down and 1 or 0,down=down,paused=false}
    root.Anchored=true
    return "Clipped in • Use the sprint button to pause and regain strength"
end
function Climb.step(s,root,base,dt)
    local r=s.rope
    local wall=D.walls[r.wall]
    local bottom,n=D.sample(wall[1])
    local top=D.sample(wall[2])
    if r.paused then
        s.energy=math.min(100,s.energy+dt*6)
    else
        local pace=(r.down and 6.2 or 4.4)*D.tiers[s.style or s.suit].speed
        r.t=math.clamp(r.t+(r.down and -1 or 1)*pace*dt/(top-bottom),0,1)
        s.energy=math.max(0,s.energy-dt*(r.down and 3 or 4.4))
        if s.energy<1 then r.paused=true end
    end
    -- Stay in front of the ice, then move over the lip.
    local lip=math.clamp((r.t-.95)/.05,0,1)
    local d=wall[1]-6+(wall[2]-wall[1])*r.t+12*lip
    local y=bottom+3.3+(top-bottom)*math.min(1,r.t/.95)
    local done=(r.down and r.t==0) or (not r.down and r.t==1)
    if done then
        d=r.down and wall[1]-6 or wall[2]+6
        s.passed=s.lakeStage
    end
    local dx,dz=D.offset(d,n)
    local p=base+Vector3.new(dx,y,dz)
    root.CFrame=CFrame.lookAt(p,p+Vector3.new(0,0,-1))
    if done then Climb.release(s,root) end
    return y-3.3
end
function Climb.action(s,key,root)
    if key=="DomeLeave" then
        if s.lake==0 then return "Enter from the west gate." end
        D.clear(s)
        return "Back to the courtyard",true,"return"
    end
    if key=="DomeRest" then
        if s.lake==0 then return "Follow the line from the west gate." end
        D.refill(s)
        return "Oxygen, heat, charge and supplies restored",true
    end
    if key=="Mirror" then
        if s.lake==0 or s.lakeStage<4 then return "Follow the glacier route to the lake first." end
        local first=s.mirror==0
        s.mirror=1
        if first then s.coins=s.coins+70 end
        return first and "Mirror Lake • +70 coins" or "Mirror Lake • 5,000 m",true,"PhotoLake"
    end
    if key=="DomeTop" then
        if s.lakeStage~=8 or s.lake==0 then return "Reach each camp and climb both pitches first." end
        if s.down==1 then return "Stamped • Descend along the line." end
        s.summits=s.summits+1
        s.down,s.nextMark,s.passed=1,nil,nil
        s.coins=s.coins+150
        D.refill(s)
        return "Kedar Dome • +150 coins • Follow the rope down",true,"PhotoDome"
    end
    local up=({Up1=1,Up2=2})[key]
    local down=({Down1=1,Down2=2})[key]
    if up or down then return Climb.clip(s,root,up or down,down~=nil) end
end
return Climb
