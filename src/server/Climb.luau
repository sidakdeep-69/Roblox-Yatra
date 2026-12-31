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
function Climb.clip(s,root,i,down,axe)
    local gate=i+5+(down and 1 or 0)
    if s.lake==0 or s.rope or s.lakeStage~=gate or (s.down==1)~=down then
        return "Check in at the previous camp first."
    end
    if axe and not s.gear then return "Equip your free expedition kit first." end
    s.run,s.tether=false,nil
    s.rope={wall=i,t=down and 1 or 0,down=down,paused=false,axe=axe,stroke=0}
    root.Anchored=true
    if axe then return "Ice axe • Tap Plant or Shift to climb. Rest between pulls." end
    return "Clipped in • Use the sprint button to pause and regain strength"
end
function Climb.plant(s)
    local r=s.rope
    if not r or not r.axe or r.stroke>0 or s.energy<7 then return end
    s.energy=s.energy-7
    r.stroke=.85
end
function Climb.step(s,root,base,dt)
    local r=s.rope
    local wall=D.walls[r.wall]
    local bottom,n=D.sample(wall[1])
    local top=D.sample(wall[2])
    if r.axe then
        if r.stroke>0 then
            local step=math.min(r.stroke,dt)
            local function rise(left)
                local t=math.clamp((.70-left)/.59,0,1)
                return t*t*(3-2*t)
            end
            local before=rise(r.stroke)
            r.stroke=r.stroke-step
            r.t=math.min(1,r.t+(rise(r.stroke)-before)*7.65/(top-bottom))
        else
            s.energy=math.min(100,s.energy+dt*7)
        end
    elseif r.paused then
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
    if r.axe then d=wall[1]-2.1+(wall[2]-wall[1])*math.min(1,r.t/.95)+8.1*lip end
    local y=bottom+3.3+(top-bottom)*math.min(1,r.t/.95)
    local done=(r.down and r.t==0) or (not r.down and r.t==1)
    if done then
        d=r.down and wall[1]-6 or wall[2]+6
        s.passed=s.lakeStage
    end
    local dx,dz=D.offset(d,n)
    -- Independent climbing lane to the right of the red rope.
    local p=base+Vector3.new(dx+(r.axe and 4 or 0),y,dz)
    root.CFrame=CFrame.lookAt(p,p+Vector3.new(0,0,-1))
    if done then Climb.release(s,root) end
    return y-3.3
end
function Climb.action(s,key,root)
    if key=="DomeLeave" then
        if s.lake==0 then return "Enter from the west gate." end
        if s.lake~=1 or s.lakeStage~=8 or s.down~=1 then return "Stamp the summit first." end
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
    local axe=({Axe1=1,Axe2=2})[key]
    if axe then return Climb.clip(s,root,axe,false,true) end
    local up=({Up1=1,Up2=2})[key]
    local down=({Down1=1,Down2=2})[key]
    if up or down then return Climb.clip(s,root,up or down,down~=nil) end
end
return Climb
