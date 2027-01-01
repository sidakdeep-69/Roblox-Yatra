local file=assert(io.open("src/client/TrailLife.client.luau"))
local source=file:read("*a")
file:close()
local code=assert(source:match("(local voice,voiceOrigin.-)local bells="))
local first=assert(io.open("src/first/Audio.client.luau"))
code=code..assert(first:read("*a"):match("(local function loop.-)local wind="))
first:close()
local function noop() end
local update
local recorded,spoken,clips,asset=0,0,{}
local function object(kind)
    return {IsLoaded=true,Stop=noop,Play=function(self)
        if kind=="AudioTextToSpeech" then
            assert(self.Text=="हर हर महादेव!" and self.VoiceId=="601")
            spoken=spoken+1
        end
    end}
end
local env=setmetatable({
    service={},time=os.clock,task={delay=noop,spawn=function(fn) fn() end,wait=noop},player={GetAttribute=noop},
    Instance={new=object},UDim2={fromOffset=noop,fromScale=noop},Enum={Font={}},V=noop,rgb=noop,
    game={GetService=function()return {AddItem=noop} end},
    store={FindFirstChild=function()return {FindFirstChild=function(_,k)return clips[k] end} end},
    workspace={GetAttribute=function()return asset end,GetAttributeChangedSignal=function()return {Connect=function(_,fn) update=fn end} end},
    rng={NextInteger=function(_,lo,hi)assert(lo==1 and hi==1)return 1 end},
    play=function(_,name)assert(name=="Palki2")recorded=recorded+1 end,
    warn=error
},{__index=_G})
local chant,music=assert(load(code.." return chant,music","audio","t",env))()
chant({})
clips.Palki2={Name="Palki2",IsA=function()return true end,SoundId="rbxassetid://15"}
chant({})
assert(spoken==1 and recorded==1 and music.SoundId=="rbxassetid://110397662610483")
asset=12345
update()
assert(music.SoundId=="rbxassetid://12345" and music.Looped)
print("Palki voice fallback, sparse recorded clips and music configuration passed")
