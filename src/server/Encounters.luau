-- Optional wayside jobs. Coordinates are signed segment numbers. Each prop
-- sits on the outside of the paved tread, clear of slide and crossing zones.
local stops={
    {"Gaurikund",4,-6,8,"Chai round","Collect hot chai","Pour chai","Kettles returned"},
    {"Jungle Chatti",-20,21,-22,"Forest watch","Take a bird tally","Log bird calls","Counts sent to the ranger"},
    {"Bheembali",41,-43,45,"Clinic run","Collect dressings","Stock first aid","The clinic is stocked"},
    {"Rambara",-61,63,-65,"Mule team","Collect buckles","Mend harness","The mule team can leave"},
    {"Linchauli",89,-91,93,"Rain watch","Take a field log","Read rain gauge","Rain report filed"},
    {"Base Camp",-109,111,114,"Radio relay","Collect batteries","Power radio","Base camp has a signal"},
    {"Kedarnath",136,-138,141,"Evening rounds","Pick up lamp oil","Refill lamp","The evening path is lit"}
}
local colours={"Amber","Blue"}
local function has(mask,bit) return math.floor(mask/bit)%2==1 end
local counts={[0]=0}
for i=1,2^#stops-1 do counts[i]=counts[math.floor(i/2)]+i%2 end
local function sync(player,s,today)
    local mask=s.errandDay==today and s.errandMask or 0
    local n=counts[mask]
    if s.errand and s.errand.day~=today then s.errand=nil end
    local hint=s.errand and s.errand.hint or ""
    if player:GetAttribute("ErrandCount")~=n then player:SetAttribute("ErrandCount",n) end
    if player:GetAttribute("ErrandHint")~=hint then player:SetAttribute("ErrandHint",hint) end
end
local function interact(player,s,index,endId,today,commit,notice)
    local row=stops[index]
    if not s.registered then return notice(player,"Register at Gaurikund for wayside jobs") end
    if s.k<index-1 then return notice(player,"Visit the previous checkpoint first") end
    local bit=2^(index-1)
    local mask=s.errandDay==today and s.errandMask or 0
    if has(mask,bit) then return notice(player,row[1].." job done today") end
    local job=s.errand
    if not job or job.index~=index or job.day~=today then
        if endId~=0 then return notice(player,"Start downhill at the striped post • "..row[5]) end
        -- The destination rotates daily. On every third
        -- round service both posts in either order. The server owns all state.
        local shift=(today+index*5+player.UserId)%3
        job={day=today,index=index,amber=shift~=1,blue=shift~=0}
        s.errand=job
    end
    local accepted=false
    if endId==1 and job.amber then job.amber=false accepted=true end
    if endId==2 and job.blue then job.blue=false accepted=true end
    if job.amber or job.blue then
        local target=job.amber and (job.blue and "both posts" or "Amber 1") or "Blue 2"
        local direction=endId==2 and " downhill" or " uphill"
        job.hint=row[7].." • "..target..direction
        sync(player,s,today)
        local prefix=endId==0 and "" or accepted and "One left • " or "Check the tag • "
        return notice(player,prefix..job.hint)
    end
    -- Consume first. A second Triggered callback cannot pay twice, even if
    -- the caller's commit yields or a player starts a fresh trip.
    s.errand=nil
    s.errandDay=today
    s.errandMask=mask+bit
    local reward=math.min(1000000000-s.coins,25)
    s.coins=s.coins+reward
    sync(player,s,today)
    commit(player,s)
    notice(player,row[8].." • +"..reward.." coins")
end

return function(map,points,states,commit,notice)
    local folder=Instance.new("Folder",map)
    folder.Name="Wayside rounds"
    local V,C,rgb=Vector3.new,CFrame.new,Color3.fromRGB
    local M=Enum.Material
    local amber,blue,linen=rgb(254,151,37),rgb(41,142,217),rgb(255,235,186)
    local wood,iron=rgb(96,59,40),rgb(45,57,62)
    local function build(index,row,endId)
        local seg=row[2+endId]
        local a,b=points[math.abs(seg)-1],points[math.abs(seg)]
        local mid=a:Lerp(b,.5)
        local frame=CFrame.lookAt(mid,V(b.X,mid.Y,b.Z))*C(seg<0 and -5.42 or 5.42,0,0)
        local function part(name,x,y,z,w,h,d,colour,material)
            local p=Instance.new("Part")
            p.Name=name
            p.Size=V(w,h,d)
            p.Anchored=true
            p.CanCollide=false
            p.CanTouch=false
            p.CanQuery=false
            p.CastShadow=false
            p.Material=material
            p.Color=colour
            p.CFrame=frame*C(x,y,z)
            p.Parent=folder
            return p
        end
        local tint=endId==1 and amber or endId==2 and blue or linen
        part("Post",0,.78,0,.38,4.16,.38,wood,M.Wood)
        part("Collar",0,1.96,0,.46,.25,.46,tint,M.Metal)
        local base=part(row[5],0,2.66,0,1.65,.26,1.12,wood,M.WoodPlanks)
        if endId==0 then
            part("Stripe",0,2.27,0,.46,.26,.46,amber,M.Neon)
            part("Stripe",0,1.65,0,.46,.26,.46,blue,M.Neon)
            local case=part("Field supply",0,3.25,0,1.36,.93,.9,index==3 and rgb(175,54,45) or iron,M.Metal)
            if index==1 or index==7 then
                case.Shape=Enum.PartType.Ball
                part("Lid",0,3.72,0,.66,.1,.66,linen,M.Metal)
                part("Spout",.65,3.36,0,.48,.21,.25,iron,M.Metal)
            elseif index==3 then
                part("Bandage",0,3.25,.46,.76,.2,.03,linen,M.Fabric)
                part("Bandage",0,3.25,.47,.2,.76,.03,linen,M.Fabric)
            else
                for _,x in ipairs({-.38,.38}) do
                    part("Webbing",x,3.25,0,.14,.99,.95,linen,M.Fabric)
                end
                if index==6 then part("Antenna",.55,4.12,0,.08,1.15,.09,iron,M.Metal) end
            end
        else
            part("Signal glass",0,3.22,0,.7,.87,.7,tint,M.Neon)
            part("Cap",0,3.72,0,1,.16,1,iron,M.Metal)
            if endId==2 then part("Second band",0,1.63,0,.46,.22,.46,tint,M.Metal) end
        end
        local prompt=Instance.new("ProximityPrompt")
        prompt.MaxActivationDistance=8
        prompt.RequiresLineOfSight=false
        prompt.HoldDuration=endId==0 and .45 or .85
        prompt.ActionText=endId==0 and row[6] or row[7]
        prompt.ObjectText=endId==0 and (row[5].." • 25 coins") or (row[1].." • "..colours[endId].." "..endId)
        prompt.Triggered:Connect(function(p)
            local s=states[p]
            local char=p.Character
            local root=char and char:FindFirstChild("HumanoidRootPart")
            local hum=char and char:FindFirstChildOfClass("Humanoid")
            if not s or not root or root.Anchored or not hum or hum.Health<=0 or s.hp<=0
                or s.fall or s.rope or s.loadingDome or s.branch~=0 or s.lake~=0 then return end
            if not ((root.Position-base.Position).Magnitude<=9) then return end
            local now=os.clock()
            if (s.nextAction or 0)>now then return end
            s.nextAction=now+.36
            interact(p,s,index,endId,math.floor(os.time()/86400),commit,notice)
        end)
        prompt.Parent=base
    end
    for i,row in ipairs(stops) do
        for j=0,2 do build(i,row,j) end
    end
    return sync
end
