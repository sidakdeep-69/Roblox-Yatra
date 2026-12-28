-- Optional game support sits outside the darshan queue and the stamp zones.
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local M,rgb=Enum.Material,Color3.fromRGB
return function(map,base,station)
    local function box(frame)
        local model=Instance.new("Model",map)
        model.Name="Support Yatra development"
        local brass,cedar,dark=rgb(207,153,73),rgb(97,56,41),rgb(25,51,55)
        local function make(name,x,y,z,w,h,d,color,material,solid)
            local a=Instance.new("Part")
            a.Name=name
            a.Anchored=true
            a.CanCollide=solid==true
            a.CanTouch=false
            a.Size=V(w,h,d)
            a.CFrame=frame*C(x,y,z)
            a.Color=color
            a.Material=material
            a.Parent=model
            return a
        end
        make("Slate base",0,.21,0,3.8,.42,2.52,rgb(91,90,86),M.Slate,true)
        make("Cedar chest",0,1.59,0,3.3,2.42,2,cedar,M.WoodPlanks,true)
        for _,side in ipairs({-1,1}) do
            make("Corner binding",side*1.52,1.64,0,.16,2.45,2.09,brass,M.Metal)
            make("Edge",0,1.57+side*1.05,0,3.42,.11,2.12,brass,M.Metal)
        end
        make("Lid",0,2.87,0,3.58,.22,2.28,cedar,M.Wood,true)
        make("Inlay",0,3,0,1.65,.05,.34,brass,M.Metal)
        make("Slot",0,3.04,0,1.4,.04,.16,dark,M.Metal)
        local sign=make("Game development",0,1.57,-1.05,2.76,1.48,.11,dark,M.Metal)
        local gui=Instance.new("SurfaceGui",sign)
        gui.CanvasSize=Vector2.new(440,232)
        gui.Face=Enum.NormalId.Front
        gui.LightInfluence=.25
        local label=Instance.new("TextLabel",gui)
        label.BackgroundTransparency=1
        label.Size=UDim2.fromScale(1,1)
        label.Font=Enum.Font.GothamBold
        label.TextColor3=rgb(255,227,163)
        label.TextSize=44
        label.Text="SUPPORT YATRA\nGame development\nOptional • Robux"
        station(frame.Position+V(0,3.4,0),"Support","Support game development","View options",6)
    end
    box(C(base+V(23,0,-36))*R(0,math.pi*.53,0))
    box(C(base+V(331,72,-106))*R(0,.38,0))
end
