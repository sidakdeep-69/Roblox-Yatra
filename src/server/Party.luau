-- Session-only parties. Membership work is bounded by four players.
local Party={}
function Party.new(states,send,save)
    local groups,pending,cool,blocked={},{},{},{}
    local api={}
    local function sync(g)
        for _,p in ipairs(g) do send(p,"Roster",g) end
    end
    local function live(p)
        local s=states[p]
        if not s or s.fall or s.loadingDome or s.hp<=0 then return end
        local c=p.Character
        local h=c and c:FindFirstChildOfClass("Humanoid")
        local r=c and c:FindFirstChild("HumanoidRootPart")
        if r and h and h.Health>0 then return r.Position end
    end
    local function near(p,q,radius)
        local a,b=live(p),live(q)
        return a and b and states[p].preview==states[q].preview and (a-b).Magnitude<=radius
    end
    local function leave(p)
        local g=groups[p]
        pending[p]=nil
        if not g then return end
        for i,v in ipairs(g) do if v==p then table.remove(g,i) break end end
        groups[p]=nil
        send(p,"Roster",{})
        if #g==1 then
            groups[g[1]]=nil
            send(g[1],"Roster",{})
        else sync(g) end
    end
    function api.remove(p)
        leave(p)
        cool[p],blocked[p]=nil,nil
        for q,i in pairs(pending) do if i.from==p then pending[q]=nil end end
    end
    function api.warm(p)
        local g=groups[p]
        if g then
            for _,q in ipairs(g) do
                if q~=p and near(p,q,14) then return true end
            end
        end
        return false
    end
    -- Both players must have legitimately reached the same gate. Only the
    -- server checkpoint transition calls this. Inviting alone gives no coins.
    function api.gate(p,day)
        local g,a=groups[p],states[p]
        if not g or not a or a.preview or not a.registered or a.k<2 then return end
        local mates={}
        for _,q in ipairs(g) do
            local b=states[q]
            if q~=p and b and b.registered and b.k==a.k and not b.preview and
                b.lake==0 and b.branch==0 and near(p,q,24) then
                mates[#mates+1]=q
            end
        end
        if #mates==0 then return end
        mates[#mates+1]=p
        for _,q in ipairs(mates) do
            local b=states[q]
            if (b.teamDay or 0)<day then
                b.teamDay=day
                b.coins=math.min(1000000000,b.coins+40)
                save(q,b)
                send(q,"Note","Together at the gate • +40 daily coins")
            end
        end
    end
    local supplies={Food={"snacks","food",48},Water={"bottles","water",55},Medicine={"meds","hp",45}}
    function api.request(p,key,q,t)
        if not states[p] or type(key)~="string" or #key>16 then return end
        local g=groups[p]
        if key=="Sync" then
            if t<(cool[p] or 0) then return end
            cool[p]=t+.25
            send(p,"Roster",g or {})
            return
        end
        if t<(cool[p] or 0) then return end
        cool[p]=t+.25
        if key=="Disband" and g and g[1]==p then
            for _,member in ipairs(g) do groups[member]=nil send(member,"Roster",{}) end
            for target,offer in pairs(pending) do if offer.from==p then pending[target]=nil end end
            return
        end
        if key=="Leave" then leave(p) return end
        if key=="Decline" then pending[p]=nil blocked[p]=t+15 return end
        if key=="Accept" then
            local i=pending[p]
            pending[p]=nil
            if g or not i or i.untilTime<t or i.from~=q or not states[q] then return "Invite expired" end
            local team=groups[q] or {q}
            if team[1]~=q or #team>=4 then return "Party unavailable" end
            team[#team+1]=p
            groups[q],groups[p]=team,team
            sync(team)
            return "Joined "..q.Name
        end
        if q==nil or p==q or not states[q] then return "Player unavailable" end
        if key=="Invite" then
            if g and (g[1]~=p or #g>=4) then return "Only a leader with space can invite" end
            if groups[q] or t<(blocked[q] or 0) or (pending[q] and pending[q].untilTime>t) then return "Player busy" end
            pending[q]={from=p,untilTime=t+30}
            cool[p]=t+1
            send(q,"Invite",p)
            return "Invited "..q.Name
        end
        if not g or groups[q]~=g then return "Party members only" end
        if key=="Remove" and g[1]==p then leave(q) return "Member removed" end
        local a,b=states[p],states[q]
        if not near(p,q,12) or not a.registered or not b.registered or a.rope or b.rope then
            return "Register and stand together off the ropes"
        end
        if key=="Meal" then
            if a.coins<35 then return "Need 35 coins" end
            if b.food>=100 and b.warmth>=100 then return "Already full and warm" end
            a.coins=a.coins-35
            b.food=math.min(100,b.food+45)
            b.warmth=math.min(100,b.warmth+20)
            save(p,a)
        elseif key=="Oxygen" then
            if a.lake~=1 or b.lake~=1 or a.oxygen<=20 or b.oxygen>=100 then return "Dome only • Keep 20% in reserve" end
            local amount=math.min(15,a.oxygen-20,100-b.oxygen)
            a.oxygen,b.oxygen=a.oxygen-amount,b.oxygen+amount
        else
            local row=supplies[key]
            if not row then return end
            local slot,stat,gain=table.unpack(row)
            if a[slot]<1 then return "No "..key.." in your bag" end
            if b[stat]>=100 then return "Teammate already full" end
            a[slot]=a[slot]-1
            b[stat]=math.min(100,b[stat]+gain)
            save(p,a)
        end
        cool[p]=t+1
        send(q,"Note",p.Name.." shared "..key)
        return key.." shared with "..q.Name
    end
    -- Only validated station interactions can advance a nearby partner.
    function api.mission(p,field,previous,apply)
        local g=groups[p]
        local a=states[p]
        if not g or a[field]~=previous+1 then return end
        local helpers={}
        for _,q in ipairs(g) do
            local b=states[q]
            if q~=p and b and b.registered and b[field]==previous and not b.rope and near(p,q,10) then
                apply(b)
                if b[field]==a[field] then helpers[#helpers+1]=q end
            end
        end
        if #helpers==0 then return end
        if a[field]==3 then helpers[#helpers+1]=p end
        for _,q in ipairs(helpers) do
            local b=states[q]
            if b[field]==3 then b.coins=math.min(1000000000,b.coins+30) end
            save(q,b)
            send(q,"Note",b[field]==3 and "Mission complete • +30 team coins" or "Team mission advanced")
        end
    end
    return api
end
function Party.start(states,save)
    local players=game:GetService("Players")
    local remote=Instance.new("RemoteEvent")
    remote.Name="YatraParty"
    local function send(p,key,value)
        if p.Parent then remote:FireClient(p,key,value) end
    end
    local api=Party.new(states,send,save)
    remote.OnServerEvent:Connect(function(p,key,q)
        if q~=nil and (typeof(q)~="Instance" or not q:IsA("Player") or q.Parent~=players) then return end
        local msg=api.request(p,key,q,os.clock())
        if msg then send(p,"Note",msg) end
    end)
    players.PlayerRemoving:Connect(api.remove)
    remote.Parent=game:GetService("ReplicatedStorage")
    return api
end
return Party
