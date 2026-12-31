local players=game:GetService("Players")
local me=players.LocalPlayer
local store=game:GetService("ReplicatedStorage")
local run=game:GetService("RunService")
local input=game:GetService("UserInputService")
local R=require(store:WaitForChild("WallRules"))
local remote=store:WaitForChild("WallInput")
local function attr(key) return me:GetAttribute("Lab"..key) end
local function now() return workspace:GetServerTimeNow() end
local rgb=Color3.fromRGB
local ink,white,gold,red=rgb(16,34,47),rgb(239,249,251),rgb(255,192,76),rgb(255,120,95)
local colors={rock=rgb(114,217,183),ice=rgb(134,205,251),crack=gold,ledge=white}
local gui=Instance.new("ScreenGui")
gui.Name="OneRope"
gui.ResetOnSpawn=false
gui.Parent=me:WaitForChild("PlayerGui")
local function label(parent,x,y,w,h,click)
    local a=Instance.new(click and "TextButton" or "TextLabel")
    a.AnchorPoint=Vector2.new(.5,.5)
    a.Position=UDim2.fromScale(x,y)
    a.Size=UDim2.fromScale(w,h)
    a.BackgroundColor3=ink
    a.TextColor3=white
    a.Font=Enum.Font.GothamBold
    a.TextScaled=true
    a.Text=""
    a.BorderSizePixel=0
    local limit=Instance.new("UITextSizeConstraint")
    limit.MaxTextSize=17
    limit.Parent=a
    local corner=Instance.new("UICorner")
    corner.CornerRadius=UDim.new(0,9)
    corner.Parent=a
    a.Parent=parent
    return a
end
local function panel(anchor,height)
    local f=Instance.new("Frame")
    f.AnchorPoint=Vector2.new(.5,anchor)
    f.Position=UDim2.new(.5,0,anchor,anchor==1 and -4 or 4)
    f.Size=UDim2.new(.96,0,height,0)
    f.BackgroundTransparency=1
    local c=Instance.new("UISizeConstraint")
    c.MaxSize=Vector2.new(550,anchor==1 and 120 or 70)
    c.Parent=f
    f.Parent=gui
    return f
end
local header=panel(0,.18)
local bar=panel(1,.31)
local status=label(header,.5,.24,1,.48)
local notice=label(header,.5,.76,1,.46)
local moves={}
local left=label(bar,.16,.77,.315,.45,true)
local center=label(bar,.5,.77,.34,.45,true)
local right=label(bar,.84,.77,.315,.45,true)
local msg,expires="",0
remote.OnClientEvent:Connect(function(m) msg,expires=m,now()+2 end)
local function send(key,id)
    if not key then return end
    remote:FireServer(key,id or 0,attr("Row"),attr("Seed"))
end
for i=1,3 do
    local b=label(bar,(i-.5)/3,.25,.32,.49,true)
    moves[i]=b
    b.Activated:Connect(function() send(i) end)
end
local leftKey,rightKey,requester
left.Activated:Connect(function() send(leftKey) end)
center.Activated:Connect(function() send(attr("Done") and "again" or "brace") end)
right.Activated:Connect(function() send(rightKey,requester) end)
local keys={[Enum.KeyCode.A]=1,[Enum.KeyCode.W]=2,[Enum.KeyCode.D]=3,[Enum.KeyCode.Space]="brace"}
input.InputBegan:Connect(function(i,used)
    if not used and not attr("Done") then send(keys[i.KeyCode]) end
end)
local function part(size,pos,color)
    local p=Instance.new("Part")
    p.Anchored=true
    p.CanCollide,p.CanTouch,p.CanQuery=false,false,false
    p.CastShadow=false
    p.Size,p.Position,p.Color=size,pos,color
    p.Material=Enum.Material.Slate
    p.Parent=workspace
    return p
end
local V=Vector3.new
part(V(34,640,5),V(0,305,-2.5),rgb(62,85,104))
local holds={}
for i=1,33 do holds[i]=part(V(4,1,1),V(0,0,0),white) end
local function draw(s)
    for i,p in ipairs(holds) do
        local lane=(i-1)%3+1
        local row=s.row+math.floor((i-1)/3)-4
        local kind=R.hold(s.seed,row,lane)
        local nextRow=row==s.row+1
        p.Transparency=(row<0 or row>R.top) and 1 or 0
        p.Size=kind=="ledge" and V(5,1.2,4) or V(4.4,nextRow and 1.55 or 1,1.8)
        p.CFrame=CFrame.new((lane-2)*5,11+5*row,p.Size.Z/2)
            *CFrame.Angles(0,0,kind=="ledge" and 0 or .11*math.sin(row*5+lane))
        p.Color=colors[kind]:Lerp(ink,nextRow and 0 or .42)
        p.Material=kind=="ice" and Enum.Material.Ice or Enum.Material.Slate
    end
end
local links={}
local function updateLinks()
    local active={}
    for _,p in ipairs(players:GetPlayers()) do
        local char=p.Character
        local root=char and char:FindFirstChild("HumanoidRootPart")
        local visible=p:GetAttribute("LabTeam")==attr("Team")
        if char then
            for _,v in ipairs(char:GetDescendants()) do
                if v:IsA("BasePart") then v.LocalTransparencyModifier=visible and 0 or 1 end
            end
            local human=char:FindFirstChildOfClass("Humanoid")
            if human then human.DisplayDistanceType=visible and Enum.HumanoidDisplayDistanceType.Viewer or Enum.HumanoidDisplayDistanceType.None end
        end
        local id=p:GetAttribute("LabNext")
        local other=id and players:GetPlayerByUserId(id)
        local tip=other and other.Character and other.Character:FindFirstChild("HumanoidRootPart")
        if visible and root and tip then
            active[root]=tip
            if not links[root] or links[root].tip~=tip then
                if links[root] then links[root].a:Destroy() links[root].b:Destroy() end
                local a,b=Instance.new("Attachment"),Instance.new("Attachment")
                a.Position,b.Position=V(0,0,.9),V(0,0,.9)
                a.Parent,b.Parent=root,tip
                local beam=Instance.new("Beam")
                beam.Attachment0,beam.Attachment1=a,b
                beam.Width0,beam.Width1=.15,.15
                beam.Color=ColorSequence.new(gold)
                beam.Transparency=NumberSequence.new(0)
                beam.FaceCamera=true
                beam.Parent=a
                links[root]={a=a,b=b,tip=tip}
            end
        end
    end
    for root,l in pairs(links) do
        if not active[root] then l.a:Destroy() l.b:Destroy() links[root]=nil end
    end
end
local lastSeed,lastRow,nextUI,nextLinks=nil,nil,0,0
local function refresh(t)
    local s={seed=attr("Seed"),row=attr("Row"),lane=attr("Lane"),passenger=attr("Pack")}
    if not s.seed or not s.row or not s.lane then return end
    if s.seed~=lastSeed or s.row~=lastRow then
        draw(s)
        lastSeed,lastRow=s.seed,s.row
    end
    if t>=nextLinks then updateLinks() nextLinks=t+.4 end
    local done,rider=attr("Done"),attr("Rider")
    local grip=attr("Grip") or 0
    local size=attr("Size") or 1
    local wind=R.wind(s,t)
    local delay=math.max(0,(attr("Ready") or 0)-t)
    local warning=wind==2 and "GUST • ROCK ONLY" or wind==1 and "GUST IN "..math.ceil(13-(t+s.seed%13)%16) or "CALM"
    status.Text=done and "SUMMIT  /  600 studs" or string.format("%d/%d   •   Grip %d   •   %s   •   Team %d",s.row,R.top,grip,warning,size)
    status.TextColor3=wind>0 and red or white
    local braced=(attr("Brace") or 0)>t
    notice.Text=t<expires and msg or done and "Run complete" or rider and "Being carried" or
        delay>0 and string.format("Moving  %.1f s",delay) or braced and "Braced • recovering grip" or
        s.row==0 and "Pick a hold  /  Faster moves cost more grip" or "Brace to rest or catch a friend"
    for i,b in ipairs(moves) do
        local kind=R.hold(s.seed,s.row+1,i)
        local cost=R.cost(s,i)
        local danger=cost>grip or (wind==2 and kind~="rock" and kind~="ledge")
        b.Visible=not done and not rider
        b.BackgroundColor3=danger and red or colors[kind]
        b.TextColor3=ink
        b.Text=string.format("%s  %s\n−%d  /  %.1fs",({"A","W","D"})[i],string.upper(kind),cost,R.duration(kind)+(s.passenger and .8 or 0))
        b.BackgroundTransparency=delay>0 and .4 or 0
    end
    center.Visible=not rider
    center.Text=done and "Restart" or braced and "BRACED" or "BRACE"
    center.BackgroundColor3=gold
    center.TextColor3=ink
    leftKey=(size>1 or attr("Open")) and "detach" or "team"
    left.Visible=not done and (s.row==0 or size>1)
    left.Text=leftKey=="team" and "Rope up" or "Detach"
    rightKey,requester=nil,nil
    if size>1 and s.row>0 and s.row%6==0 and not rider and not s.passenger and not done then
        rightKey="help"
        right.Text=(attr("Ask") or 0)>t and "Requested" or "Ask for lift"
        for _,p in ipairs(players:GetPlayers()) do
            if p~=me and p:GetAttribute("LabTeam")==attr("Team") and p:GetAttribute("LabRow")==s.row and (p:GetAttribute("LabAsk") or 0)>t then
                rightKey,requester="carry",p.UserId
                right.Text="Carry "..p.DisplayName
                break
            end
        end
    end
    right.Visible=rightKey~=nil
end
local y
run:BindToRenderStep("WallView",Enum.RenderPriority.Camera.Value+1,function(dt)
    local cam=workspace.CurrentCamera
    local root=me.Character and me.Character:FindFirstChild("HumanoidRootPart")
    if not cam or not root or not attr("Row") then return end
    local t=now()
    if t>=nextUI then refresh(t) nextUI=t+.09 end
    local goal=root.Position.Y+1
    y=(not y or math.abs(y-goal)>40) and goal or y+(goal-y)*(1-math.exp(-9*dt))
    cam.CameraType=Enum.CameraType.Scriptable
    cam.FieldOfView=56
    local distance=math.max(33,19*cam.ViewportSize.Y/math.max(1,cam.ViewportSize.X))
    cam.CFrame=CFrame.new(0,y,distance+3)
    cam.Focus=CFrame.new(0,y,1)
end)

-- Pose shoulders and knees locally. The server owns the root and the outcome.
local rigs={}
local function cacheRig(p,char)
    local joints={}
    for _,v in ipairs(char:GetDescendants()) do
        if v:IsA("Motor6D") then
            joints[(v.Name:gsub(" ",""))]=v
        end
    end
    rigs[p]={char=char,joints=joints}
end
players.PlayerRemoving:Connect(function(p) rigs[p]=nil end)
run.PreSimulation:Connect(function()
    local t=now()
    for _,p in ipairs(players:GetPlayers()) do
        local char=p.Character
        local row=p:GetAttribute("LabRow")
        if char and row and p:GetAttribute("LabTeam")==attr("Team") then
            if not rigs[p] or rigs[p].char~=char or not rigs[p].joints.LeftShoulder then cacheRig(p,char) end
            local joints=rigs[p].joints
            local fall=(p:GetAttribute("LabFall") or 0)>t
            local brace=(p:GetAttribute("LabBrace") or 0)>t
            for i,side in ipairs({"Left","Right"}) do
                local high=(row+i)%2==0
                local arm=joints[side.."Shoulder"]
                local knee=joints[side.."Knee"]
                local hip=joints[side.."Hip"]
                local angle=fall and 1.6+math.sin(t*15+i*3) or brace and 1.3 or high and 2.7 or 1.75
                if arm then
                    arm.Transform=joints.LeftKnee and CFrame.Angles(angle,0,(i==1 and -.22 or .22))
                        or CFrame.Angles(0,0,angle*(i==1 and -1 or 1))
                end
                if knee and hip then
                    hip.Transform=CFrame.Angles(high and .38 or 1,0,0)
                    knee.Transform=CFrame.Angles(high and -.45 or -1.15,0,0)
                end
            end
        end
    end
end)
