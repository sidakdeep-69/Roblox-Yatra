-- Keys are bound only to physical server prompts. Never accept a photo,
-- quest, location, reward, or completed route ID from a client.
local Field={}
local photos={
    PhotoFalls={"photoFalls",1,"Mist on the Mandakini",25},
    PhotoPeak={"photoPeak",6,"First light at camp",35},
    PhotoChora={"photoChora",7,"Chorabari Tal",70,1},
    PhotoVasuki={"photoVasuki",7,"Vasuki Tal",100,2}
}
local litter={Clean1={1,3},Clean2={2,4},Clean3={4,5}}
-- Guide at walking speed. A sprint stretches the gap, and a brief pause
-- lets Asha catch up without failing or restarting the quest.
function Field.pace(s,moving,dt)
    if s.guide==1 or s.guide==2 then
        local delta=not moving and -9 or (s.run and 6 or -3)
        s.gap=math.clamp((s.gap or 0)+dt*delta,0,24)
    else s.gap=0 end
end
function Field.act(s,key)
    if key=="Mode" then
        if s.registered or s.k~=1 then return "Choose your trek before registration at Gaurikund." end
        s.mode=(s.mode+1)%3
        return ({"Standard • Night only above Linchauli","Night trek • Bring a torch","Hardcore • All night, faster cold, effort and battery drain"})[s.mode+1],true
    end
    if key=="Spring" then
        s.energy,s.warmth,s.water=100,100,100
        s.spring=1
        return "Gaurikund • Dadaji warmed his hands here before leaving.",true
    end
    if key=="Charge" or key=="LakeFire" then
        s.warmth,s.energy,s.charge=100,100,150
        return "Campfire • Warm again. Torch fully charged."
    end
    if key=="LakeBack" then
        if s.lake>0 then return "Free return to Kedarnath",true,"return" end
        return "Enter the trail from the courtyard first."
    end
    if key=="LakeGuide" then
        return "Nima • Rest by the fire. The ice bridge ahead is easier at a walk."
    end
    local shot=photos[key]
    if shot then
        if s.k<shot[2] or (shot[5] and (s.lake~=shot[5] or s.lakeStage~=3)) then
            return "Follow the marked trail through its checkpoints first."
        end
        if s[shot[1]]==1 then return shot[3].." • Already in your field journal.",false,key end
        s[shot[1]]=1
        s.coins=s.coins+shot[4]
        return shot[3].." • +"..shot[4].." coins",true,key
    end
    local item=litter[key]
    if item then
        if not s.registered or s.k<item[2] then return "Register and reach the local gate first." end
        if math.floor(s.cleanup/item[1])%2==1 then return "This stretch is clean. Shukriya!" end
        s.cleanup=s.cleanup+item[1]
        if s.cleanup==7 then
            s.coins=s.coins+90
            return "Three stretches cleared • +90 coins",true
        end
        return "Wrapper collected • Look near the next camp for another.",true
    end
    if key=="Meet" or key=="Signal" or key=="Reunite" then
        if not s.registered or s.k<4 then return "Reach Rambara on a registered trek first." end
        if s.guide==3 then return "Asha • Thank you for bringing me back, dost." end
        if (s.gap or 0)>5 then return "Pause for Asha to catch up, then try again." end
        if key=="Meet" and s.guide==0 then
            s.guide=1
            return "Asha • I lost my group. Walk with me to the orange beacon?",true
        elseif key=="Signal" and s.guide==1 then
            s.guide=2
            s.warmth=100
            return "Asha • I see their lamp! Take me to Tara at Linchauli.",true
        elseif key=="Reunite" and s.guide==2 and s.k>=5 then
            s.guide=3
            s.coins=s.coins+120
            return "Tara • You brought Asha home. Dadaji helped us too. +120 coins",true
        end
        return ({"Meet Asha at Rambara.","Ring the beacon bell halfway up.","Find Tara at the Linchauli gate."})[s.guide+1]
    end
end
return Field
