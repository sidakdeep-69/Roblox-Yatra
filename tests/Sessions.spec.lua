-- Deterministic scheduler and fake UpdateAsync. Exercises the real Sessions
-- module through join, delayed I/O, autosave, leave and concurrent shutdown.
local function signal()
    return {Connect=function(self,f) self.fire=f end}
end
local function run(studio)
    local now,queue,stores,uid,grants=0,{},{},0,{}
    local function schedule(at,thread,args)
        queue[#queue+1]={at=at,thread=thread,args=args}
    end
    local function advance(elapsed)
        local target=now+elapsed
        while true do
            local first=1
            for i,v in ipairs(queue) do if v.at<queue[first].at then first=i end end
            if not queue[first] or queue[first].at>target then break end
            local t=table.remove(queue,first)
            now=t.at
            local ok,delay=coroutine.resume(t.thread,table.unpack(t.args))
            assert(ok,delay)
            if coroutine.status(t.thread)~="dead" then schedule(now+delay,t.thread,{}) end
        end
        now=target
    end
    local task={
        spawn=function(fn,...) schedule(now,coroutine.create(fn),{...}) end,
        wait=function(dt) return coroutine.yield(dt) end,
    }
    local players={PlayerAdded=signal(),PlayerRemoving=signal(),GetPlayers=function() return {} end}
    local services={
        Players=players,
        RunService={IsStudio=function() return studio end},
        DataStoreService={GetDataStore=function(_,name)
            assert(name==(studio and "Yatra_Studio_v1" or "Yatra_Live_v1"))
            if not stores[name] then
                stores[name]={UpdateAsync=function(self,k,cb)
                    task.wait(.4)
                    if self.offline then error("down") end
                    local nextValue=cb(self[k])
                    if nextValue then self[k]=nextValue end
                    return nextValue
                end}
            end
            return stores[name]
        end},
        HttpService={GenerateGUID=function() uid=uid+1 return "test"..uid end},
        BadgeService={UserHasBadgeAsync=function() return false end,
            AwardBadgeAsync=function(_,id,badge) grants[id]=badge return true end}
    }
    local game={GetService=function(_,name) return assert(services[name]) end,
        GameId=1,BindToClose=function(self,fn) self.close=fn end}
    local function player(id)
        return {Name="Tester"..id,UserId=id,Parent=players,CharacterAdded=signal(),Character={},
            SetAttribute=function(self,key,value) self[key]=value end,
            Kick=function(self,msg) self.kick=msg end}
    end
    local lib={}
    local env=setmetatable({
        Enum={CreatorType={User="User"}},
        task=task,game=game,workspace={GetAttribute=function() return false end},
        script={Parent={WaitForChild=function(_,name) return name end}},
        require=function(k) return assert(lib[k]) end,
        os={time=function() return 100000+math.floor(now) end,clock=function() return now end},
        warn=function() end
    },{__index=_G})
    for _,name in ipairs({"Progress","ProfileStore","Trek","BadgeIds","Sessions"}) do
        lib[name]=assert(loadfile("src/server/"..name..".luau","t",env))()
    end
    lib.BadgeIds.FirstSteps=999
    local states={}
    local api=lib.Sessions.start(states,function()end)
    local a,b,c=player(11),player(12),player(13)
    for _,p in ipairs({a,b,c}) do task.spawn(players.PlayerAdded.fire,p) end
    advance(.1)
    assert(not states[a])
    task.spawn(players.PlayerRemoving.fire,c)
    advance(.5)
    assert(states[a] and states[b] and not states[c])
    local db=services.DataStoreService:GetDataStore(studio and "Yatra_Studio_v1" or "Yatra_Live_v1")
    lib.Trek.act(states[a],"Register")
    lib.Progress.record(states[a])
    api.changed(a)
    advance(.45)
    -- The save already took a snapshot but has not committed.
    assert(a.SavedSummits==0)
    states[a].summits=1
    states[a].coins=115
    api.changed(a)
    advance(.5)
    assert(a.SavedSummits==0)
    assert(db.p_11.data.coins==250 and db.p_13.owner=="")
    assert(studio and not grants[11] or not studio and grants[11]==999)
    advance(10)
    assert(db.p_11.data.coins==115 and a.SavedSummits==1)
    if studio then
        api.preview(a).coins=5
        api.changed(a)
        assert(a.SaveStatus:find("Admin"))
        states[a].k=7
        api.restart(a)
        assert(states[a].preview and states[a].k==1 and not states[a].registered)
        api.resume(a)
        assert(states[a].coins==115)
        api.preview(a).coins=1
    end
    task.spawn(players.PlayerRemoving.fire,a)
    advance(1)
    assert(db.p_11.owner=="" and db.p_11.data.coins==115)
    local blocked=player(11)
    db.offline=true
    task.spawn(players.PlayerAdded.fire,blocked)
    advance(10)
    assert(db.p_11.data.coins==115)
    if studio then
        assert(states[blocked] and blocked.SaveStatus:find("unsaved"))
        states[blocked].coins=999
        api.changed(blocked)
    else
        assert(blocked.kick and not states[blocked])
    end
    db.offline=false
    task.spawn(players.PlayerRemoving.fire,blocked)
    advance(1)
    assert(db.p_11.data.coins==115)
    local other=player(11)
    task.spawn(players.PlayerAdded.fire,other)
    advance(1)
    assert(other.SavedSummits==1)
    assert(states[other].registered and states[other].coins==115)
    states[other].coins=71
    api.changed(other)
    advance(.49)
    states[other].coins=66
    api.changed(other)
    states[b].coins=88
    task.spawn(game.close)
    task.spawn(players.PlayerRemoving.fire,b)
    advance(3)
    assert(db.p_11.owner=="" and db.p_12.owner=="")
    assert(db.p_11.data.coins==66 and db.p_12.data.coins==88)
    assert(next(states)==nil)
end
run(true)
run(false)
print("Sessions: delayed load, mid-save changes, Studio isolation, badge dispatch, rejoin, close passed")
