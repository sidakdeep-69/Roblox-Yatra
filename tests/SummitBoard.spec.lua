local function signal()
    return {Connect=function(self,fn)
        self.fire=fn
        return {Disconnect=function() self.fire=nil end}
    end}
end
local function check(studio)
    local changed=signal()
    local p={UserId=69,SavedSummits=3,summits=100,
        GetAttribute=function(self,k) return self[k] end,
        GetAttributeChangedSignal=function(_,k) assert(k=="SavedSummits") return changed end}
    local players={GetPlayers=function() return {p} end,PlayerAdded=signal(),PlayerRemoving=signal(),
        GetNameFromUserIdAsync=function(_,id) assert(id==69) return "Trekker" end}
    local value,writes=4,0
    local store={}
    function store:UpdateAsync(key,fn)
        assert(key=="69")
        writes=writes+1
        value=fn(value) or value
    end
    function store:GetSortedAsync(up,count)
        assert(up==false and count==5)
        return {GetCurrentPage=function() return {{key="69",value=value}} end}
    end
    local board={SetAttribute=function(self,k,v) self[k]=v end}
    local services={RunService={IsStudio=function() return studio end},Players=players,ReplicatedStorage={},
        DataStoreService={GetOrderedDataStore=function(_,name) assert(not studio and name=="YatraDome_v1") return store end}}
    local env={game={GetService=function(_,key) return services[key] end},Instance={new=function() return board end},
        task={spawn=function(fn) fn() end,wait=function(n) assert(n==90) board.Parent=nil end}}
    assert(loadfile("src/server/SummitBoard.server.luau","t",setmetatable(env,{__index=_G})))()
    if studio then assert(writes==0 and not board.Ready) return end
    assert(board.Ready and board.Row1:match("@Trekker.*4") and not board.Row2)
    assert(writes==1 and value==4)
    changed.fire()
    assert(writes==1)
    p.SavedSummits=5
    changed.fire()
    assert(writes==2 and value==5)
    players.PlayerRemoving.fire(p)
    assert(not changed.fire)
end
check(true)
check(false)
print("Studio isolation and monotone saved summit index passed")
