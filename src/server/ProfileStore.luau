-- Atomic, expiring exclusive leases. A late server may never reclaim a key
-- from a newer session through an autosave or a delayed close retry.
local Store={}
function Store.open(db,key,owner,initial,valid,clock,sleep,userId)
    local function transact(mode,snapshot)
        if not valid(snapshot) then return nil,"invalid" end
        local reason
        for attempt=1,4 do
            reason="offline"
            local ok,result=pcall(function()
                return db:UpdateAsync(key,function(old)
                    local now=clock()
                    if old~=nil and (type(old)~="table" or old.schema~=1 or not valid(old.data)
                        or type(old.owner)~="string" or type(old.untilTime)~="number") then
                        reason="invalid"
                        return nil
                    end
                    if mode=="open" then
                        if old and old.owner~="" and old.owner~=owner and old.untilTime>now then
                            reason="busy"
                            return nil
                        end
                    elseif not old or old.owner~=owner then
                        reason="lost"
                        return nil
                    end
                    local closing=mode=="close"
                    local data=mode=="open" and old and old.data or snapshot
                    return {schema=1,owner=closing and "" or owner,untilTime=closing and 0 or now+150,
                        data=data}, {userId}
                end)
            end)
            if ok and result then return result end
            if ok and (reason=="invalid" or reason=="lost") then break end
            if attempt<4 then sleep(2^(attempt-1)) end
        end
        return nil,reason
    end
    local record,why=transact("open",initial)
    if not record then return nil,why end
    local handle={data=record.data,expires=record.untilTime}
    function handle:write(snapshot,closing)
        if self.closed then return false,"lost" end
        local saved,err=transact(closing and "close" or "save",snapshot)
        if saved then self.expires=saved.untilTime end
        if closing or err=="lost" then self.closed=true end
        return saved~=nil,err
    end
    return handle
end
return Store
