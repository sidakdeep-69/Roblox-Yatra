-- This is a derived index. Never let unavailability hold up a profile write.
local players=game:GetService("Players")
local board=Instance.new("Folder")
board.Name="YatraLeaders"
board.Parent=game:GetService("ReplicatedStorage")
if game:GetService("RunService"):IsStudio() then return end
local available,store=pcall(function()
    return game:GetService("DataStoreService"):GetOrderedDataStore("YatraDome_v1")
end)
if not available then
    warn("[Yatra H] Showing server rankings while global data is unavailable")
    return
end
local watching={}
local function watch(p)
    if watching[p] then return end
    local last=0
    local function submit()
        local n=p:GetAttribute("SavedSummits")
        if type(n)~="number" or n<=last or n>1000000 or n%1~=0 or p.UserId<=0 then return end
        last=n
        local key=tostring(p.UserId)
        task.spawn(function()
            for attempt=1,3 do
                if pcall(function()
                    store:UpdateAsync(key,function(old)
                        if not old or old<n then return n end
                        return nil
                    end)
                end) then return end
                task.wait(3*attempt)
            end
            warn("[Yatra H] Summit ranking deferred until next summit or join",key)
        end)
    end
    watching[p]=p:GetAttributeChangedSignal("SavedSummits"):Connect(submit)
    submit()
end
players.PlayerAdded:Connect(watch)
players.PlayerRemoving:Connect(function(p)
    if watching[p] then watching[p]:Disconnect() watching[p]=nil end
end)
for _,p in ipairs(players:GetPlayers()) do watch(p) end
local names={}
while board.Parent do
    local ok,rows=pcall(function() return store:GetSortedAsync(false,5):GetCurrentPage() end)
    if ok then
        local nextNames={}
        for i=1,5 do
            local row=rows[i]
            local line
            if row then
                local name=names[row.key]
                if not name then
                    local found,value=pcall(function() return players:GetNameFromUserIdAsync(tonumber(row.key)) end)
                    if found then name=value end
                end
                nextNames[row.key]=name
                line=(name and "@"..name or "Climber").."   •   "..row.value
            end
            board:SetAttribute("Row"..i,line)
        end
        names=nextNames
    end
    board:SetAttribute("Ready",ok)
    task.wait(90)
end
