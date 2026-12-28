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
        show(offer.price.." Robux · Preview",nil,"Sales off")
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
