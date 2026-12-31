-- Display only. Kit ownership, prompt eligibility and receipts live on the server.
local market=game:GetService("MarketplaceService")
local Checkout={}
function Checkout.offer(entry,offer,support,changed)
    local version={}
    entry.version=version
    local function show(price,action,verb)
        entry.text=entry.title.."\n"..price.."\n"..entry.subtitle
        entry.action=action
        entry.cta=verb
    end
    if offer.owned then
        show(entry.index==1 and "Free" or "Owned","ChooseSuit","Equip")
    elseif offer.pending then
        show("Verifying…",nil,"Check later")
    elseif not offer.enabled then
        show(offer.price..(offer.monthly and " R$/mo · Preview" or " Robux · Preview"),nil,"Sales off")
    elseif offer.monthly then
        show("Checking…",nil,"Checking…")
        task.defer(function()
            local ok,info=pcall(function() return market:GetSubscriptionProductInfoAsync(offer.id) end)
            if entry.version~=version then return end
            local price=ok and info and (info.DisplayPrice or (info.PriceInRobux and tostring(info.PriceInRobux).." Robux"))
            if price and price~="" and info.IsForSale~=false then
                show(tostring(price).."/month","BuyPass","Review monthly")
            else show("Unavailable",nil,"Check later") end
            changed(entry)
        end)
    else
        show("Checking price…",nil,"Checking…")
        task.defer(function()
            local ok,info=pcall(function()
                return market:GetProductInfoAsync(offer.id,support and Enum.InfoType.Product or Enum.InfoType.GamePass)
            end)
            if entry.version~=version then return end
            if ok and info and info.IsForSale and type(info.PriceInRobux)=="number" then
                local price=info.PriceInRobux.." Robux"
                show(price,support and "BuySupport" or "BuyPass","Review · "..price)
            else
                show("Off sale",nil,"Unavailable")
            end
            changed(entry)
        end)
    end
end
return Checkout

