-- Run on a fresh local OneRope.rbxlx with Studio CLI RunScript. Never save the injected test scripts.
-- Use one seat for a complete touchscreen run, two for rescue, or four for tension and relinking.
local seats=1
assert(seats==1 or seats==2 or seats==4)
local test=game:GetService("StudioTestService")
local ss=game:GetService("ServerScriptService")
local rs=game:GetService("ReplicatedStorage")
assert(game.PlaceId==0 and rs:FindFirstChild("WallRules") and not ss:FindFirstChild("Trail"), "Unexpected place")
task.wait(7)
local server=Instance.new("Script")
server.Name="TestDriver"
server.Source=[==[
local players=game:GetService("Players")
local test=game:GetService("StudioTestService")
local rs=game:GetService("ReplicatedStorage")
local report=Instance.new("RemoteEvent")
report.Name="Report"
report.Parent=rs
local ended=false
local function finish(msg)
    if ended then return end
    ended=true
    print("WALL_SERVER_RESULT",msg)
    test:EndTest(msg)
end
task.delay(620, function() finish("TIMEOUT") end)
if script:GetAttribute("Seats")==1 then
    report.OnServerEvent:Connect(function(_,message) finish(message) end)
    return
end
local count=script:GetAttribute("Seats")
local R=require(rs:WaitForChild("WallRules"))
local roster={}
local buttons,statCount=0,0
local function now() return workspace:GetServerTimeNow() end
local function attr(p,k) return p:GetAttribute("Lab"..k) end
local function await(label,f,duration)
    local untilTime=now()+(duration or 5)
    repeat
        if f() then return end
        task.wait(.035)
    until now()>untilTime or ended
    error(label)
end
local function ready(p)
    await("ready "..p.Name,function() return attr(p,"Ready")<=now() and attr(p,"Fall")==0 end,9)
end
local function command(p,key,id)
    local rev=attr(p,"Rev")
    report:FireClient(p,key,id,rev)
    return rev
end
local function hit(p,key,id)
    if key~="brace" then ready(p) end
    task.wait(.13)
    local ask=attr(p,"Ask")
    local rev=command(p,key,id)
    await(p.Name.." "..key.." row "..attr(p,"Row").." rev "..rev,function()
        return attr(p,"Rev")~=rev or attr(p,"Ask")~=ask
    end,3.5)
end
local function pick(p,kind)
    for lane=1,3 do
        if R.hold(attr(p,"Seed"),attr(p,"Row")+1,lane)==kind then return lane end
    end
    return attr(p,"Lane")
end
local function safe(p)
    ready(p)
    local row=attr(p,"Row")
    local extra=attr(p,"Pack") and 9 or 0
    if attr(p,"Grip")<29+extra then
        if attr(p,"Brace")>now() then task.wait(math.max(.01,attr(p,"Brace")-now()+.15)) end
        if attr(p,"Grip")<29+extra then hit(p,"brace") task.wait(2.85) end
    end
    hit(p,pick(p,"rock"))
    assert(attr(p,"Row")==row+1,p.Name.." slip at "..row)
end
local function run()
    for i,p in ipairs(roster) do
        hit(p,"team")
        assert(attr(p,"Size")==i,"rope size "..i)
    end
    local a,b=roster[1],roster[2]
    assert(attr(a,"Size")==count and attr(a,"Next")==b.UserId,"roster")
    for _,p in ipairs(roster) do
        assert(attr(p,"Seed")==attr(a,"Seed"),"seed mismatch")
        command(p,"stale")
    end
    task.wait(.75)
    for _,p in ipairs(roster) do assert(attr(p,"Row")==0,"stale accepted") end
    print("WALL_PROGRESS",count,"team formed")
    if count==4 then
        for i=1,4 do safe(a) end
        ready(a)
        command(a,"taut")
        task.wait(.7)
        assert(attr(a,"Row")==4,"rope limit")
        for i=2,4 do safe(roster[i]) end
        task.wait(1)
        for _,p in ipairs(roster) do command(p,"summary") end
        await("beams",function() return statCount==count end)
        hit(b,"detach")
        assert(attr(a,"Next")==roster[3].UserId and attr(b,"Size")==1 and attr(a,"Size")==3,"relink")
        safe(a)
        return "four clients shared seed, 3 beams, rope limit, detach, relink"
    end
    local function approach(row)
        local limit=26
        while attr(a,"Row")<row or attr(b,"Row")<row do
            local p=attr(a,"Row")<=attr(b,"Row") and a or b
            safe(p)
            limit-=1
            assert(limit>=0,"not advancing")
        end
        ready(a)
        ready(b)
    end
    local function slip()
        for i=1,2 do
            if attr(a,"Fall")>0 then break end
            hit(a,pick(a,"crack"))
        end
        assert(attr(a,"Fall")>0,"expected fall")
        await("catch hint",function() return (attr(b,"Catch") or 0)>now() end,.35)
        return attr(a,"Row")
    end
    approach(3)
    local high=slip()
    hit(b,"brace")
    ready(a)
    assert(attr(a,"Row")==high-1 and attr(b,"Row")==3,"catch")
    print("WALL_PROGRESS","catch",high)
    approach(6)
    command(a,"without",b.UserId)
    task.wait(.55)
    assert(not attr(a,"Pack") and not attr(b,"Rider"),"lift without consent")
    hit(b,"help")
    task.wait(.3)
    hit(a,"carry",b.UserId)
    assert(attr(a,"Pack") and attr(b,"Rider") and attr(a,"Grip")==85,"pickup")
    print("WALL_PROGRESS","carry")
    for row=7,12 do
        safe(a)
        assert(attr(b,"Row")==row and attr(b,"Rider")== (row<12),"rider "..row)
        if row==7 then assert(attr(a,"Grip")<=63,"carry cost") end
    end
    ready(a)
    assert(not attr(a,"Pack") and attr(b,"Grip")==100,"drop-off")
    print("WALL_PROGRESS","released")
    approach(15)
    slip()
    ready(a)
    assert(attr(a,"Row")==12 and attr(b,"Row")==14,"drag "..attr(a,"Row").."/"..attr(b,"Row"))
    for _,p in ipairs(roster) do command(p,"summary") end
    await("beams",function() return statCount==count end)
    hit(b,"detach")
    assert(attr(a,"Size")==1 and attr(b,"Size")==1,"detach")
    return "two clients catch, consent, carry, release, drag, detach"
end
report.OnServerEvent:Connect(function(p,msg,n,beams,minGap)
    if msg=="ready" then
        table.insert(roster,p)
        print("WALL_PROGRESS","client ready",#roster)
        if #roster==count then
            local ok,detail=pcall(run)
            finish((ok and "PASS " or "FAIL ")..tostring(detail)..string.format(" touches=%d",buttons))
        end
    elseif msg=="stats" then
        print("WALL_PROGRESS","rope",beams,"gap",minGap)
        if minGap<0 then finish("FAIL player behind panel") end
        if beams~=count-1 then finish("FAIL beams "..tostring(beams)) end
        buttons+=n statCount+=1
    else finish(msg) end
end)
]==]
server:SetAttribute("Seats",seats)
server.Parent=ss
local client=Instance.new("LocalScript")
client.Name="TestClient"
client.Source=[==[
local rs=game:GetService("ReplicatedStorage")
local players=game:GetService("Players")
local p=players.LocalPlayer
local report=rs:WaitForChild("Report")
local function waitFor(label,fn,timeout)
    local limit=os.clock()+(timeout or 10)
    repeat
        if fn() then return end
        task.wait(.05)
    until os.clock()>limit
    error("timeout "..label)
end
local function now() return workspace:GetServerTimeNow() end
local touches=0
local vi=assert(game:GetService("UserInputService"):CreateVirtualInput(),"Studio virtual input unavailable")
local function press(button,changed)
    assert(button and button.Visible and button.AbsoluteSize.X>0,"missing button")
    local point=button.AbsolutePosition+button.AbsoluteSize*.5+game:GetService("GuiService"):GetGuiInset()
    vi:SendTouch(1,Enum.UserInputState.Begin,point)
    task.wait(.10)
    vi:SendTouch(1,Enum.UserInputState.End,point)
    touches+=1
    waitFor("touch "..button.Name,changed,2)
end
local ok,message=pcall(function()
if script:GetAttribute("Seats")==1 then
    local R=require(rs:WaitForChild("WallRules"))
    local gui=p:WaitForChild("PlayerGui"):WaitForChild("OneRope",18)
    local function attr(k) return p:GetAttribute("Lab"..k) end
    local root=(p.Character or p.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart",12)
    task.wait(1)
    assert(attr("Row")==0 and root.Anchored and workspace.CurrentCamera.CameraType==Enum.CameraType.Scriptable,"initial view")
    local function checkLayouts()
        local panel=gui:FindFirstChild("Hold1",true).Parent
        local header=gui:FindFirstChild("Status",true).Parent
        local host=Instance.new("Frame")
        host.Position=UDim2.fromOffset(-2400,0)
        host.Parent=gui
        local bar,head=panel:Clone(),header:Clone()
        bar.Parent,head.Parent=host,host
        bar.Lift.Visible=true
        bar.Lift.Text="Ask for lift"
        head.Notice.Text="Partner slipping • Catch costs 20 grip"
        for _,size in ipairs({Vector2.new(320,536),Vector2.new(650,278),Vector2.new(360,720),Vector2.new(800,312)}) do
            host.Size=UDim2.fromOffset(size.X,size.Y)
            task.wait(.2)
            assert(head.AbsolutePosition.Y+head.AbsoluteSize.Y<bar.AbsolutePosition.Y,"stacked panels")
            for _,b in ipairs(bar:GetChildren()) do
                if b:IsA("TextButton") then
                    assert(b.AbsoluteSize.X>=44 and b.AbsoluteSize.Y>=44,"small button "..b.Name)
                    assert(b.TextFits,"text clipped "..b.Name)
                    for _,other in ipairs(bar:GetChildren()) do
                        if other:IsA("TextButton") and b~=other then
                            local d=b.AbsolutePosition-other.AbsolutePosition
                            assert(d.X>=other.AbsoluteSize.X or -d.X>=b.AbsoluteSize.X
                                or d.Y>=other.AbsoluteSize.Y or -d.Y>=b.AbsoluteSize.Y,"overlap "..b.Name)
                        end
                    end
                end
            end
            assert(head.Status.TextFits and head.Notice.TextFits,"status text clipped")
        end
        host:Destroy()
        print("WALL_PROGRESS","layout checks passed for four panel sizes")
    end
    checkLayouts()
    local seed=attr("Seed")
    local function ready()
        waitFor("ready row "..attr("Row"),function() return attr("Ready")<=now() and attr("Fall")==0 and not attr("Finishing") end,8)
    end
    local function tap(key)
        ready()
        task.wait(.12)
        local rev=attr("Rev")
        local b=gui:FindFirstChild(type(key)=="number" and "Hold"..key or "Brace",true)
        local function changed() return attr("Rev")~=rev or attr("Seed")~=seed end
        press(b,changed)
    end
    local function choose(k)
        for lane=1,3 do
            if R.hold(attr("Seed"),attr("Row")+1,lane)==k then return lane end
        end
        return attr("Lane")
    end
    local started=now()
    for i=1,5 do
        tap(choose("crack"))
        if attr("Fall")>0 then break end
    end
    assert(attr("Fall")>0,"no fall")
    local fell=now()
    local initialY=root.Position.Y
    task.wait(1.15)
    assert(root.Position.Y<initialY-3,"no visible drop")
    ready()
    assert(attr("Row")==0,"ledge reset")
    tap(choose("rock"))
    local recovery=now()-fell
    assert(attr("Row")==1 and recovery<5,"recovery")
    ready()
    local grip=attr("Grip")
    tap("brace")
    task.wait(2.9)
    assert(attr("Grip")>grip and attr("Grip")>=95,"brace "..grip.." to "..attr("Grip"))
    local rests=1
    while attr("Row")<R.top do
        ready()
        if attr("Grip")<28 and (attr("Row")+1)%6~=0 then
            tap("brace")
            task.wait(2.9)
            rests+=1
        end
        local row=attr("Row")
        tap(choose("rock"))
        assert(attr("Row")==row+1 and attr("Fall")==0,"blocked row "..row)
        if attr("Row")%20==0 then print("WALL_PROGRESS",attr("Row"),touches) end
    end
    assert(attr("Finishing") and not attr("Done"),"finish before landing")
    waitFor("done",function() return attr("Done") end)
    local duration=now()-started
    task.wait(.25)
    assert(math.abs(root.Position.Y-(R.top*5+14))<.6,"landing position "..root.Position.Y)
    tap("again")
    assert(attr("Seed")~=seed and attr("Row")==0 and not attr("Started"),"restart")
    seed=attr("Seed")
    tap(2)
    assert(attr("Row")==1 and attr("Started"),"second climb")
    return string.format("One Rope recovery=%.2fs, %d rests, 120 moves summit=%.2fs, new seed, second climb",recovery,rests,duration)
end
local remote=rs:WaitForChild("WallInput")
local gui=p:WaitForChild("PlayerGui"):WaitForChild("OneRope",25)
local root=(p.Character or p.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart",20)
local function attr(k) return p:GetAttribute("Lab"..k) end
waitFor("root",function() return root.Anchored and attr("Seed")~=nil and gui:FindFirstChild("Hold1",true) end,20)
local control={team="Rope",detach="Rope",brace="Brace",carry="Lift",help="Lift"}
report.OnClientEvent:Connect(function(key,id,rev)
    if key=="summary" then
        local top=gui:FindFirstChild("Notice",true)
        local bottom=gui:FindFirstChild("Hold1",true)
        local topY=top.AbsolutePosition.Y+top.AbsoluteSize.Y
        local minGap=1e6
        local beams=0
        for _,q in ipairs(players:GetPlayers()) do
            if q.Character then
                local r=q.Character:FindFirstChild("HumanoidRootPart")
                if r then
                    local point,onScreen=workspace.CurrentCamera:WorldToScreenPoint(r.Position)
                    minGap=math.min(minGap,point.Y-topY,bottom.AbsolutePosition.Y-point.Y)
                    if not onScreen then report:FireServer("FAIL partner outside camera") end
                end
                for _,v in ipairs(q.Character:GetDescendants()) do if v:IsA("Beam") then beams+=1 end end
            end
        end
        report:FireServer("stats",touches,beams,minGap)
        return
    end
    local worked,err=pcall(function()
        if key=="stale" then remote:FireServer(2,0,attr("Row"),attr("Seed"),rev-1) return end
        waitFor("rev "..rev,function() return attr("Rev")==rev end,1)
        task.wait(.13)
        local b=gui:FindFirstChild(control[key] or "Hold"..key,true)
        local ask=attr("Ask")
        local function changed() return attr("Rev")~=rev or attr("Ask")~=ask end
        if key=="taut" then remote:FireServer(2,0,attr("Row"),attr("Seed"),rev) return end
        if key=="without" then remote:FireServer("carry",id,attr("Row"),attr("Seed"),rev) return end
        press(b,changed)
    end)
    if not worked then report:FireServer("FAIL "..p.Name.." "..tostring(key).." "..tostring(err)) end
end)
task.wait(.8)
report:FireServer("ready")
task.wait(360)
return "timeout"
end)
report:FireServer((ok and "PASS " or "FAIL ")..tostring(message)..string.format(" touches=%d",touches))
]==]
client:SetAttribute("Seats",seats)
client.Parent=game:GetService("StarterPlayer").StarterPlayerScripts
local result
if seats==1 then result=test:ExecutePlayModeAsync("YatraWallTest")
else result=test:ExecuteMultiplayerTestAsync(seats,"YatraWallTest") end
client:Destroy()
server:Destroy()
assert(type(result)=="string" and result:sub(1,4)=="PASS",tostring(result))
print("RESULT",result)
