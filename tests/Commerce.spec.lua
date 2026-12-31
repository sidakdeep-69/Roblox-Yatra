-- Offline mocks only. No calls reach a payment service or a real data store.
local function signal()
    return {Connect=function(self,fn) self.fire=fn end}
end
local config=dofile("src/server/CommerceConfig.luau")
local function setup(cfg)
    local marketplace={PromptProductPurchaseFinished=signal(),PromptGamePassPurchaseFinished=signal()}
    local players={UserSubscriptionStatusChanged=signal(),PlayerAdded=signal(),PlayerRemoving=signal()}
    local storage={online=true}
    local p={Parent=players,UserId=9876}
    local attrs,active,ledger,notices={},{},{},{}
    local clock=0
    local function advance() clock=clock+3 end
    function p:SetAttribute(k,v) attrs[k]=v end
    function players:GetPlayers() return {p} end
    function players:GetPlayerByUserId(uid) if uid==p.UserId then return p end end
    function marketplace:GetUserSubscriptionStatusAsync(who,id)
        assert(who==p and id=="EXP-999")
        if active.failure then error("unavailable") end
        return {IsSubscribed=active[999]==true}
    end
    function marketplace:UserOwnsGamePassAsync(uid,id)
        assert(uid==p.UserId)
        if active.failure then error("Marketplace unavailable") end
        return active[id]==true
    end
    function marketplace:PromptGamePassPurchase(player,id)
        assert(player==p)
        self.lastPass=id
    end
    function marketplace:PromptProductPurchase(player,id)
        assert(player==p)
        self.lastProduct=id
    end
    function storage:GetDataStore(name)
        assert(name=="Yatra_Support_Studio_v1")
        return self
    end
    function storage:GetAsync(key) return ledger[key] end
    function storage:UpdateAsync(key,fn)
        if not self.online then error("offline") end
        local nextValue,users=fn(ledger[key])
        if not nextValue then return nil end
        assert(users[1]==p.UserId)
        ledger[key]=nextValue
        if self.retry then
            self.retry=false
            nextValue=fn(ledger[key])
        end
        return nextValue
    end
    local services={MarketplaceService=marketplace,Players=players,DataStoreService=storage,
        RunService={IsStudio=function() return true end}}
    local function run(fn,...) fn(...) end
    local function spawn(fn,...)
        local ok,reason=coroutine.resume(coroutine.create(fn),...)
        assert(ok,reason)
    end
    local env=setmetatable({
        game={GetService=function(_,name) return assert(services[name]) end},
        Enum={ProductPurchaseDecision={NotProcessedYet="retry",PurchaseGranted="ok"}},
        script={Parent={WaitForChild=function(_,name) return name end}},
        require=function(name) assert(name=="CommerceConfig") return cfg end,
        os={clock=function() return clock end},
        task={defer=run,spawn=spawn,wait=function()
            local _,main=coroutine.running()
            if not main then coroutine.yield() end
        end},
    },{__index=_G})
    local Commerce=assert(loadfile("src/server/Commerce.luau","t",env))()
    local api=Commerce.new({FireClient=function(_,player,event,msg)
        assert(player==p and event=="CommerceNotice")
        table.insert(notices,msg)
    end})
    return api,p,attrs,marketplace,active,ledger,notices,advance,storage,players
end

-- Disabled sales and zero IDs never launch a purchase.
local off,pl,_,shop=setup({enabled=false,passes={},products={},retiredProducts={}})
assert(off.ready(pl) and not off.kits(pl,{})[2].enabled and not off.support()[1].enabled)
off.promptKit(pl,{},2)
off.promptSupport(pl,1)
assert(not shop.lastProduct and not shop.lastPass)
assert(off.verify(pl,{},1) and off.owns(pl,{ownsBlue=1},5))
assert(not off.verify(pl,{},5))
assert(config.passes and config.products and config.retiredProducts)

local cfg={enabled=true,passes={[2]=100,[3]=101,[4]=102,[5]=103,[6]=104},
    products={701,702,703},retiredProducts={704}}
local api,p,attrs,m,active,ledger,notices,advance,db,players=setup(cfg)
assert(api.ready(p) and attrs.CommerceReady and attrs.SupportCount==0)
assert(api.kits(p,{})[2].price==80 and api.kits(p,{})[3].price==149)
assert(api.support()[2].price==50 and api.support()[3].id==703)
local s={ownsBlack=1,coins=500}
assert(api.owns(p,s,3) and api.verify(p,s,3))
api.promptKit(p,s,3)
assert(not m.lastPass)
api.promptKit(p,s,2,function() return false end)
assert(not m.lastPass)
advance()
api.promptKit(p,s,2)
assert(m.lastPass==100 and not api.owns(p,s,2))
m.PromptGamePassPurchaseFinished.fire(p,100,true)
assert(not api.owns(p,s,2))
active[100]=true
m.PromptGamePassPurchaseFinished.fire(p,100,true)
assert(api.owns(p,s,2) and attrs.Pass2 and not s.ownsRed)
active[100]=false
assert(not api.verify(p,s,2) and not attrs.Pass2)
active.failure=true
assert(api.verify(p,s,6)==nil and api.kits(p,s)[6].pending)
active.failure=false

advance()
api.promptSupport(p,2)
assert(m.lastProduct==702)
m.PromptProductPurchaseFinished.fire(p.UserId,702,true)
assert(attrs.SupportCount==0)
local function receipt(id,key)
    return m.ProcessReceipt({PlayerId=p.UserId,ProductId=id,PurchaseId=key})
end
assert(receipt(555,"other")=="retry")
assert(receipt(702,"one")=="ok" and attrs.SupportCount==1)
local messages=#notices
assert(receipt(702,"one")=="ok" and attrs.SupportCount==1 and #notices==messages)
assert(receipt(703,"one")=="retry")
db.online=false
assert(receipt(702,"two")=="retry")
db.online=true
db.retry=true
assert(receipt(702,"two")=="ok" and attrs.SupportCount==2)
assert(receipt(704,"retired")=="ok" and attrs.SupportCount==3)
assert(s.coins==500)
players.PlayerRemoving.fire(p)
assert(not api.ready(p))
assert(receipt(701,"late")=="ok")
players.PlayerAdded.fire(p)
assert(api.ready(p) and attrs.SupportCount==4)
ledger["p_"..p.UserId].count=100
assert(receipt(703,"four")=="retry")
local dup,person=setup({enabled=true,passes={[2]=12,[3]=12},products={18,18,18},retiredProducts={}})
assert(not dup.kits(person,{})[2].enabled and not dup.kits(person,{})[3].enabled)
assert(not dup.support()[1].enabled and not dup.support()[3].enabled)
print("Commerce passed: disabled checkout, legacy ownership, access verification, remote guards, duplicate and retried receipts, rejoin and offline recovery")
local cfg={enabled=true,recoveryProduct=160,passes={},products={},retiredProducts={}}
local api56,user,atts,mkt,_,ledger56,_,_,db56=setup(cfg)
assert(atts.RecoveryCredits==0 and atts.RecoveryProduct==160)
api56.promptRecovery(user,function()return true end)
assert(mkt.lastProduct==160 and atts.RecoveryCredits==0)
local rec={ProductId=160,PlayerId=user.UserId,PurchaseId="rescue1"}
db56.online=false
assert(mkt.ProcessReceipt(rec)=="retry")
db56.online=true
db56.retry=true
assert(mkt.ProcessReceipt(rec)=="ok" and mkt.ProcessReceipt(rec)=="ok")
assert(atts.RecoveryCredits==1 and not ledger56.p_9876)
assert(api56.spendRecovery(user,"fall1") and atts.RecoveryCredits==0)
assert(not api56.spendRecovery(user,"fall2"))
assert(mkt.ProcessReceipt(rec)=="ok" and atts.RecoveryCredits==0)
print("C5.6 recovery duplicate, outage, consumption and isolated support passed")
api56.restoreRecovery(user.UserId,"fall1")
api56.restoreRecovery(user.UserId,"fall1")
assert(atts.RecoveryCredits==1 and not api56.spendRecovery(user,"fall1"))
assert(api56.spendRecovery(user,"newFall") and atts.RecoveryCredits==0)
do
    local P=dofile("src/server/Progress.luau")
    local T=dofile("src/server/Trek.luau")
    local profile=P.init(T.new())
    profile.registered=true
    profile.gear=true
    profile.coins=50000
    local offers=off.kits(pl,profile)
    assert(#offers==10 and offers[10].price==299 and not offers[10].coins)
    for i=2,9 do
        local before=profile.coins
        if i==8 then assert(not offers[i].coins and not select(2,off.unlock(profile,i)) and profile.coins==before) profile.ownsTools=1 else
        assert(select(2,off.unlock(profile,i)))
        assert(not select(2,off.unlock(profile,i)))
        assert(profile.coins==before-offers[i].coins and off.owns(pl,profile,i))
        end
    end
    profile.lookChoice=7
    local encoded=P.encode(profile)
    assert(P.valid(encoded))
    local restored=P.restore(P.init(T.new()),encoded)
    for i=2,9 do assert(off.owns(pl,restored,i)) end
    assert(restored.lookChoice==7 and not off.owns(pl,restored,10))
    assert(not select(2,off.unlock(profile,10)))
    assert(not select(2,off.unlock({registered=true,coins=5},2)))
    local shop,user,attributes,market,owned=setup({enabled=true,passes={},clubSubscription="EXP-999",products={},retiredProducts={}})
    assert(not shop.owns(user,profile,10))
    owned[999]=true
    assert(shop.verify(user,profile,10) and attributes.Pass10)
    owned[999]=false
    assert(not shop.verify(user,profile,10))
    owned.failure=true
    assert(shop.verify(user,profile,10)==nil)
    print("Phase E coin unlocks, saved styles and VIP verification passed")
end

