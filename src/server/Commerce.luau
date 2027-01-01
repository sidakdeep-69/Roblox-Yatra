-- No prompt is opened on join, on approach, or in response to a receipt.
-- The caller resolves a physical counter and checks proximity before prompting.
local config=require(script.Parent:WaitForChild("CommerceConfig"))
local Commerce={}
local fields={"","ownsRed","ownsBlack","ownsGreen","ownsBlue","ownsWhite","ownsPack","ownsTools","ownsJacket"}
local prices={0,80,149,39,59,109,49,39,79,299}
local coins={0,1600,3000,780,1180,2180,980,nil,1580}
local tips={10,50,100}

local function validId(id)
    return type(id)=="number" and id>0 and id%1==0 and id<9007199254740992
end

-- Ambiguous IDs never unlock two tiers or open a mislabelled checkout.
local function resolve(ids,start,finish)
    local byIndex,byId={},{}
    for i=start,finish do
        local id=ids[i]
        if validId(id) then
            if byId[id]~=nil then
                byIndex[byId[id]]=nil
                byId[id]=false
            else
                byIndex[i]=id
                byId[id]=i
            end
        end
    end
    return byIndex,byId
end

local function validLedger(data)
    if type(data)~="table" or data.schema~=1 or type(data.receipts)~="table"
        or type(data.count)~="number" or data.count<0 or data.count%1~=0 then return false end
    local n=0
    for receipt,product in pairs(data.receipts) do
        if type(receipt)~="string" or not validId(product) then return false end
        n=n+1
    end
    return n==data.count
end

local function retry(fn)
    for i=1,3 do
        local ok,data=pcall(fn)
        if ok then return true,data end
        if i<3 then task.wait(i) end
    end
    return false
end

function Commerce.new(remote)
    local market=game:GetService("MarketplaceService")
    local players=game:GetService("Players")
    local studio=game:GetService("RunService"):IsStudio()
    local pass,passIndex=resolve(config.passes,2,9)
    local club=config.clubSubscription
    if type(club)=="string" and club:match("^EXP%-%d+$") then pass[10]=club end
    local product,accepted=resolve(config.products,1,3)
    for _,id in ipairs(config.retiredProducts) do
        if validId(id) then accepted[id]=true end
    end
    local records={}
    local api={}
    local db
    local function store()
        if not db then
            local name=studio and "Yatra_Support_Studio_v1" or "Yatra_Support_Live_v1"
            db=game:GetService("DataStoreService"):GetDataStore(name)
        end
        return db
    end
    local function tell(p,msg)
        if p and p.Parent==players then remote:FireClient(p,"CommerceNotice",msg) end
    end
    local function updateCount(p,count)
        if not p or p.Parent~=players then return end
        local r=records[p]
        if r and count>=r.count then
            r.count=count
            r.ledgerReady=true
            p:SetAttribute("SupportCount",count)
        end
    end
    local function loadSupport(p,r)
        if r.reading or r.ledgerReady or not next(accepted) then return end
        r.reading=true
        task.spawn(function()
            local ok,data=retry(function() return store():GetAsync("p_"..p.UserId) end)
            r.reading=false
            if records[p]==r and ok and (data==nil or validLedger(data)) then
                updateCount(p,data and data.count or 0)
            end
        end)
    end

    -- Recovery credits have their own ledger. PurchaseId and spend token
    -- are committed together with the balance on the same player key.
    local recovery=config.recoveryProduct
    if not validId(recovery) or accepted[recovery]~=nil then recovery=nil end
    local function publish(p,data)
        local r=records[p]
        if not r or data.version<(r.version or -1) then return end
        r.version,r.balance=data.version,data.balance
        p:SetAttribute("RecoveryCredits",data.balance)
        p:SetAttribute("RecoveryProduct",config.enabled and recovery or nil)
    end
    local function change(uid,receipt,token,restore)
        local ok,data=retry(function()
            return store():UpdateAsync("r_"..uid,function(old)
                old=old or {balance=0,version=0,receipts={},uses={}}
                if restore then
                    if old.uses[token]==true then
                        old.uses[token]="restored"
                        old.balance=old.balance+1
                        old.version=old.version+1
                    end
                elseif receipt and not old.receipts[receipt] then
                    old.receipts[receipt]=true
                    old.balance=old.balance+1
                    old.version=old.version+1
                elseif token and not old.uses[token] and old.balance>0 then
                    old.uses[token]=true
                    old.balance=old.balance-1
                    old.version=old.version+1
                end
                return old,{uid}
            end)
        end)
        if not ok or not data then return false end
        local p=players:GetPlayerByUserId(uid)
        if p then publish(p,data) end
        return receipt and data.receipts[receipt] or token and data.uses[token]==true
    end
    function api.restoreRecovery(uid,token)
        change(uid,nil,token,true)
    end
    function api.spendRecovery(p,token)
        return recovery and records[p] and change(p.UserId,nil,token)
    end
    -- This is the only receipt dispatcher. Extend it for future consumables.
    -- The persisted count and PurchaseId live in the same UpdateAsync key.
    -- Replays or concurrently processed receipts cannot add a second credit.
    market.ProcessReceipt=function(receipt)
        local retryLater=Enum.ProductPurchaseDecision.NotProcessedYet
        local uid,id,key=receipt.PlayerId,receipt.ProductId,receipt.PurchaseId
        if not validId(uid) or type(key)~="string" or key=="" then
            return retryLater
        end
        if recovery and id==recovery then
            return change(uid,key,nil) and Enum.ProductPurchaseDecision.PurchaseGranted or retryLater
        end
        if not accepted[id] then return retryLater end
        local created=false
        local ok,data=retry(function()
            return store():UpdateAsync("p_"..uid,function(old)
                created=false
                if old==nil then old={schema=1,count=0,receipts={}} end
                if not validLedger(old) then return nil end
                local existing=old.receipts[key]
                if existing and existing~=id then return nil end
                if not existing then
                    old.receipts[key]=id
                    old.count=old.count+1
                    created=true
                end
                return old,{uid}
            end)
        end)
        if not ok or not data or data.receipts[key]~=id then return retryLater end
        local p=players:GetPlayerByUserId(uid)
        updateCount(p,data.count)
        if created then tell(p,"Thank you for supporting Yatra development! Support count: "..data.count) end
        return Enum.ProductPurchaseDecision.PurchaseGranted
    end

    -- Never persist pass access in the old coin-unlock flags. A refund or
    -- expired trial must be reflected on the next successful ownership check.
    local function check(p,i)
        local r=records[p]
        if not r or not pass[i] then return false end
        local serial=(r.serial[i] or 0)+1
        r.serial[i]=serial
        local ok,value=pcall(function() if i==10 then
                return market:GetUserSubscriptionStatusAsync(p,club).IsSubscribed
            end
            return market:UserOwnsGamePassAsync(p.UserId,pass[i]) end)
        if records[p]~=r or r.serial[i]~=serial then return nil end
        if ok and type(value)=="boolean" then
            r.access[i]=value
            p:SetAttribute("Pass"..i,value)
            return value
        end
        r.access[i]=nil
        p:SetAttribute("Pass"..i,nil)
        return nil
    end
    local function join(p)
        if records[p] or p.Parent~=players then return end
        local r={access={},serial={},count=0,ready=false,nextPrompt=0}
        records[p]=r
        if recovery then
            task.spawn(function()
                local ok,data=retry(function() return store():GetAsync("r_"..p.UserId) end)
                if ok and records[p]==r then publish(p,data or {version=0,balance=0}) end
            end)
        end
        p:SetAttribute("CommerceReady",false)
        loadSupport(p,r)
        local left=0
        for _ in pairs(pass) do left=left+1 end
        local function finish()
            if left==0 and records[p]==r then
                r.ready=true
                p:SetAttribute("CommerceReady",true)
            end
        end
        finish()
        for i in pairs(pass) do
            task.spawn(function()
                check(p,i)
                left=left-1
                finish()
            end)
        end
        if next(pass) then
            task.spawn(function()
                while records[p]==r do
                    task.wait(90)
                    if records[p]~=r then break end
                    for i in pairs(pass) do task.spawn(check,p,i) end
                end
            end)
        end
    end
    if pass[10] then
        players.UserSubscriptionStatusChanged:Connect(function(p,id)
            if id==club then task.spawn(check,p,10) end
        end)
    end
    players.PlayerAdded:Connect(join)
    players.PlayerRemoving:Connect(function(p) records[p]=nil end)
    for _,p in ipairs(players:GetPlayers()) do join(p) end

    function api.ready(p)
        return records[p]~=nil and records[p].ready
    end
    local function legacy(s,i)
        return i==1 or (fields[i]~=nil and s[fields[i]]==1)
    end
    -- Snapshot for presentation. Use verify before a new equip.
    function api.owns(p,s,i)
        local r=records[p]
        return s.preview==true or legacy(s,i) or (r~=nil and r.access[i]==true)
    end
    -- The only yielding public method. Recheck desk and session afterwards.
    function api.verify(p,s,i)
        if s.preview or legacy(s,i) then return true end
        return check(p,i)
    end
    function api.unlock(s,i)
        local cost=coins[i]
        if not cost or cost<=0 or not s.registered or legacy(s,i) then return "Unavailable" end
        if s.passStyle==i then return "Recheck your active pass first." end
        if s.coins<cost then return "Need "..(cost-s.coins).." more coins" end
        s.coins=s.coins-cost
        s[fields[i]]=1
        return "Unlocked permanently • Select Equip",true
    end
    function api.kits(p,s)
        local rows={}
        local r=records[p]
        for i=1,10 do
            local owned=api.owns(p,s,i)
            local pending=not owned and pass[i]~=nil and (not r or r.access[i]==nil)
            rows[i]={monthly=i==10,id=pass[i] or 0,price=prices[i],coins=coins[i],owned=owned,pending=pending,
                enabled=config.enabled==true and pass[i]~=nil and not pending}
        end
        return rows
    end
    function api.support()
        local rows={}
        for i,price in ipairs(tips) do
            rows[i]={id=product[i] or 0,price=price,enabled=config.enabled==true and product[i]~=nil}
        end
        return rows
    end
    local function release(p,id,isPass)
        local r=records[p]
        if r and r.prompt and r.prompt.id==id and r.prompt.isPass==isPass then r.prompt=nil end
    end
    if next(pass) then
        market.PromptGamePassPurchaseFinished:Connect(function(p,id,purchased)
            release(p,id,true)
            local i=passIndex[id]
            if not i or not purchased or not records[p] then return end
            if check(p,i) then
                tell(p,"Pass verified. Select the item at the counter to equip it.")
            else
                tell(p,"Verification pending. Reopen the counter shortly.")
            end
        end)
    end
    if next(product) or recovery then
        market.PromptProductPurchaseFinished:Connect(function(uid,id)
            -- Prompt closure is never proof of payment.
            release(players:GetPlayerByUserId(uid),id,false)
        end)
    end
    local function prompt(p,id,i,guard)
        if config.enabled~=true or not id then return "Unavailable until the creator enables sales." end
        local r=records[p]
        if not r or not r.ready then return "Please wait for verification." end
        local now=os.clock()
        if now<r.nextPrompt or (r.prompt and r.prompt.untilTime>now) then return "Please finish your previous checkout." end
        r.nextPrompt=now+2
        if not i and id~=recovery and not r.ledgerReady then
            loadSupport(p,r)
            return "Support records unavailable. Please try later."
        end
        local request={id=id,isPass=i~=nil,untilTime=now+90}
        r.prompt=request
        task.defer(function()
            if records[p]~=r or r.prompt~=request then return end
            local ok,reason=pcall(function()
                if i then
                    local owned=check(p,i)
                    if owned==nil then return "Could not verify ownership. Try later." end
                    if owned then return "Already owned. Select Equip." end
                end
                if records[p]~=r or r.prompt~=request or p.Parent~=players or (guard and not guard()) then
                    return not i and id~=recovery and "Reopen game support in Settings." or "Return to the counter."
                end
                if i then market:PromptGamePassPurchase(p,id)
                else market:PromptProductPurchase(p,id) end
            end)
            if not ok or reason then
                if r.prompt==request then r.prompt=nil end
                tell(p,ok and reason or "Roblox checkout is unavailable.")
            end
        end)
        return "Review the price in the Roblox purchase window."
    end
    function api.promptRecovery(p,guard)
        if not recovery or not records[p] or records[p].balance~=0 or not guard() then return end
        return prompt(p,recovery,nil,guard)
    end
    function api.promptKit(p,s,i,guard)
        if api.owns(p,s,i) then return "Already owned. Select Equip." end
        if i==10 then
            if not pass[10] or not config.enabled then return "Subscription unavailable." end
            local r=records[p]
            if not r or r.access[10]~=false or not guard() or r.nextPrompt>os.clock() then return "Check membership again shortly." end
            r.nextPrompt=os.clock()+4
            remote:FireClient(p,"ReviewClub",club)
            return "Review monthly renewal in Roblox."
        end
        return prompt(p,pass[i],i,guard)
    end
    function api.promptSupport(p,index,guard)
        return prompt(p,product[index],nil,guard)
    end
    return api
end
return Commerce

