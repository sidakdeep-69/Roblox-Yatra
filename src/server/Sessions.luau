local Players=game:GetService("Players")
local studio=game:GetService("RunService"):IsStudio()
local Progress=require(script.Parent:WaitForChild("Progress"))
local Store=require(script.Parent:WaitForChild("ProfileStore"))
local Trek=require(script.Parent:WaitForChild("Trek"))
local badgeIds=require(script.Parent:WaitForChild("BadgeIds"))
local Sessions={}
-- Name is the authenticated Roblox account username, never DisplayName.
local testers={ayushgamerunited=true}
function Sessions.canTest(p)
    return studio or (game.CreatorType==Enum.CreatorType.User and p.UserId==game.CreatorId)
        or testers[string.lower(p.Name)]==true
end
local function newState() return Progress.init(Trek.new()) end

local function open(p)
    if studio and (game.GameId==0 or p.UserId<=0 or workspace:GetAttribute("YatraLocalOnly")==true) then
        return nil,"local"
    end
    local ok,db=pcall(function()
        local name=studio and "Yatra_Studio_v1" or "Yatra_Live_v1"
        return game:GetService("DataStoreService"):GetDataStore(name)
    end)
    if not ok then return nil,"offline" end
    local owner=game:GetService("HttpService"):GenerateGUID(false)
    return Store.open(db,"p_"..p.UserId,owner,Progress.encode(newState()),Progress.valid,os.time,task.wait,p.UserId)
end

local function award(p,session,data)
    if studio or not p.Parent or session.leaving then return end
    for name,earned in pairs(Progress.badges(data)) do
        local id=badgeIds[name]
        if earned and id and id>0 and not session.awards[id] then
            session.awards[id]=true
            task.spawn(function()
                local badges=game:GetService("BadgeService")
                local ok,got=pcall(function()
                    return badges:UserHasBadgeAsync(p.UserId,id) or badges:AwardBadgeAsync(p.UserId,id)
                end)
                if not ok or not got then
                    session.awards[id]=nil
                    warn("[Yatra] Badge retry on next save",name)
                end
            end)
        end
    end
end

function Sessions.start(states,reset)
    local records={}
    local closing=false
    local api={}
    local function status(p,r,text)
        r.status=text
        if p.Parent then p:SetAttribute("SaveStatus",r.preview and "Admin preview • unsaved" or text) end
    end
    local function write(p,r,release)
        if not r.store then return end
        r.busy=true
        local version=r.version
        local snapshot=Progress.encode(r.state)
        status(p,r,"Saving…")
        local ok,why=r.store:write(snapshot,release)
        r.busy=false
        r.nextWrite=os.clock()+(ok and 8 or 4)
        if ok then
            r.saved=version
            p:SetAttribute("SavedSummits",snapshot.summits)
            r.renew=os.clock()+45
            status(p,r,r.saved==r.version and (studio and "Studio saved" or "Saved") or "Save pending")
            if not release then award(p,r,snapshot) end
        else
            warn("[Yatra] Profile write failed",p.UserId,why)
            status(p,r,"Save failed • retrying")
            if not release and (why=="lost" or why=="invalid" or os.time()>=r.store.expires-10) then
                states[p]=nil
                if p.Parent then p:Kick("Save connection lost. Please rejoin to protect your progress.") end
            end
        end
    end
    local function leave(p)
        local r=records[p]
        if not r or r.leaving then return end
        r.leaving=true
        states[p]=nil
        while r.loading or r.busy do task.wait(.1) end
        if r.store then write(p,r,true) end
        records[p]=nil
    end
    local function join(p)
        if closing or records[p] or p.Parent~=Players then return end
        local r={loading=true,version=0,saved=0,awards={}}
        records[p]=r
        p:SetAttribute("YatraTester",Sessions.canTest(p))
        status(p,r,"Loading passport…")
        local db,reason=open(p)
        r.store=db
        r.state=newState()
        if db then
            Progress.restore(r.state,db.data)
            p:SetAttribute("SavedSummits",r.state.summits)
        end
        r.loading=false
        if r.leaving then return end
        if closing or p.Parent~=Players then leave(p) return end
        if not db and (not studio or (reason~="local" and reason~="offline")) then
            records[p]=nil
            warn("[Yatra] Save unavailable",p.UserId,reason)
            p:Kick("Passport unavailable ("..reason.."). Please rejoin shortly. Your save was not replaced.")
            return
        end
        if not db then warn("[Yatra] Studio session only. No persistent writes.",reason) end
        status(p,r,db and (studio and "Studio saved" or "Saved") or "Local test • unsaved")
        r.renew=os.clock()+45
        r.nextWrite=0
        states[p]=r.state
        p.CharacterAdded:Connect(function(char) reset(p,char) end)
        if p.Character then task.spawn(reset,p,p.Character) end
        if db then award(p,r,db.data) end
    end
    function api.changed(p)
        local r=records[p]
        if not r or r.preview or r.leaving or r.loading or not r.store then return end
        r.version=r.version+1
        if not r.busy then status(p,r,"Save pending") end
    end
    function api.restart(p)
        local r=records[p]
        -- Preview jumps can create checkpoint combinations that are invalid
        -- for a normal run. Never serialize those combinations.
        if r.preview then
            states[p]=newState()
            states[p].preview=true
            return
        end
        local fresh=Progress.restart(states[p],newState())
        states[p]=fresh
        r.state=fresh
        api.changed(p)
    end
    -- Admin teleports operate on an isolated copy, including in Studio API tests.
    function api.preview(p)
        local r=records[p]
        if not r or not Sessions.canTest(p) then return nil end
        if not r.preview then
            states[p]=Progress.restore(newState(),Progress.encode(r.state))
            r.state.quest=nil
            states[p].preview=true
            r.preview=true
            p:SetAttribute("YatraPreview",true)
            status(p,r,r.status)
        end
        return states[p]
    end
    function api.resume(p)
        local r=records[p]
        if r and Sessions.canTest(p) and r.preview then
            r.preview=false
            p:SetAttribute("YatraPreview",false)
            states[p]=r.state
            status(p,r,r.status)
            if p.Character then reset(p,p.Character) end
        end
    end
    Players.PlayerAdded:Connect(join)
    Players.PlayerRemoving:Connect(leave)
    for _,p in ipairs(Players:GetPlayers()) do task.spawn(join,p) end
    task.spawn(function()
        while not closing do
            task.wait(1)
            local now=os.clock()
            for p,r in pairs(records) do
                if r.store and not r.leaving and not r.busy and not r.loading and now>=r.nextWrite
                    and (r.version~=r.saved or now>=r.renew) then
                    task.spawn(write,p,r,false)
                end
            end
        end
    end)
    game:BindToClose(function()
        closing=true
        local deadline=os.clock()+27
        local list={}
        for p in pairs(records) do table.insert(list,p) end
        for _,p in ipairs(list) do task.spawn(leave,p) end
        while next(records) and os.clock()<deadline do task.wait(.1) end
        if next(records) then warn("[Yatra] Shutdown reached save deadline") end
    end)
    return api
end
return Sessions
