-- ServerScriptService/CommerceConfig. Configure this experience's own IDs in
-- Creator Dashboard first. Prices here are previews until a live price loads.
-- Keep old supporter product IDs in retiredProducts if replacing a product.
-- Disabling sales blocks prompts while allowing existing entitlements and
-- outstanding receipts to be verified. Never reuse IDs for other benefits.
return {
    enabled=false,
    clubSubscription="", -- EXP-... Monthly Summit Club. Set 299 Robux in Creator Dashboard.
    recoveryProduct=0, -- Dedicated 16 Robux consumable. Keep this ID for pending receipts.
    passes={
        [2]=0, -- Expedition red, 80 Robux
        [3]=0, -- Summit black, 149 Robux
        [4]=0, -- Explorer green, 39 Robux
        [5]=0, -- Alpine blue, 59 Robux
        [7]=0, -- Rhododendron pack, 49
        [8]=0, -- Copper tools, 39
        [9]=0, -- Glacier jacket, 79
        [6]=0, -- Glacier white, 109 Robux
    },
    products={0,0,0}, -- Support Yatra development, 10 / 50 / 100 Robux
    retiredProducts={},
}

