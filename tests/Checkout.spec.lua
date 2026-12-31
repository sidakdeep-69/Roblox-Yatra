-- Client price presentation. No checkout is opened by this module.
local pending={}
local price=11
local mock={}
function mock:GetProductInfoAsync(id,kind)
    if id==400 then error("No access") end
    assert((id==900 and kind=="product") or (id==800 and kind=="pass"))
    return {PriceInRobux=price,IsForSale=price~=nil}
end
local env=setmetatable({game={GetService=function() return mock end},
    task={defer=function(f) table.insert(pending,f) end},
    Enum={InfoType={GamePass="pass",Product="product"}}},{__index=_G})
local c=assert(loadfile("src/client/Checkout.luau","t",env))()
local item={index=1,title="Basic",subtitle="4 slots"}
local function refresh() end
c.offer(item,{owned=true},false,refresh)
assert(item.action=="ChooseSuit" and string.find(item.text,"Free"))
item.index=3
c.offer(item,{enabled=false,price=149},false,refresh)
assert(not item.action and string.find(item.text,"149 Robux") and not string.find(item.text,"coins"))
c.offer(item,{id=800,enabled=true,price=149},false,refresh)
assert(not item.action)
table.remove(pending,1)()
assert(item.action=="BuyPass" and string.find(item.text,"11 Robux"))
c.offer(item,{id=800,enabled=true},false,refresh)
c.offer(item,{owned=true},false,refresh)
table.remove(pending,1)()
assert(item.action=="ChooseSuit")
c.offer(item,{id=900,enabled=true},true,refresh)
table.remove(pending,1)()
assert(item.action=="BuySupport")
for _,id in ipairs({400,900}) do
    price=nil
    c.offer(item,{id=id,enabled=true},true,refresh)
    table.remove(pending,1)()
    assert(not item.action)
end
print("Client checkout passed • preview, localized price, ownership race, support, failed and unavailable offers")

function mock:GetSubscriptionProductInfoAsync(id)
    assert(id=="EXP-123")
    return {DisplayPrice="249 Robux",IsForSale=true}
end
item.index=10
c.offer(item,{monthly=true,id="EXP-123",enabled=true},false,refresh)
table.remove(pending,1)()
assert(item.action=="BuyPass" and item.text:find("249 Robux/month"))
