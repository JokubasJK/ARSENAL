-- Arsenal V1 | standard Roblox Luau APIs | client-side
-- Local demo key: ARSENAL2026. Not secure authentication.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer
local PlayerGui = LP:WaitForChild("PlayerGui")
local KEY = "ARSENAL2026"
local Unlocked = false

-- Retain the shared cleanup event for older versions.
local previous = PlayerGui:FindFirstChild("ArsenalV3Cleanup")
if previous and previous:IsA("BindableEvent") then previous:Fire() end
local cleanupSignal = Instance.new("BindableEvent")
cleanupSignal.Name = "ArsenalV3Cleanup"
cleanupSignal.Parent = PlayerGui
local connections = {}
local function connect(signal, callback)
    local c = signal:Connect(callback)
    table.insert(connections, c)
    return c
end

local S = {
    Aim = false, AimTeam = true, AimWall = true,
    FOV = 150, Smooth = 0.18, Target = "Head",
    ShowFOV = false, FOVColor = Color3.fromRGB(180, 125, 255),
    AimKey = Enum.UserInputType.MouseButton2,
    Skeleton = false, Box = false, Chams = false,
    ShowTeam = false, ESPVisibility = false, RadarPreview = false,
    ESPColor = Color3.fromRGB(180, 125, 255),
    VisibleColor = Color3.fromRGB(75, 235, 135),
    HiddenColor = Color3.fromRGB(255, 75, 95)
}
local C = {
    bg = Color3.fromRGB(17,17,19), panel = Color3.fromRGB(24,24,28),
    surface = Color3.fromRGB(36,36,42), accent = Color3.fromRGB(152,116,237),
    text = Color3.fromRGB(240,240,244), muted = Color3.fromRGB(145,145,155),
    border = Color3.fromRGB(59,59,68), selected = Color3.fromRGB(53,53,64)
}
local function make(class, parent, props)
    local obj = Instance.new(class)
    for k,v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end
local function rounded(obj, radius)
    make("UICorner", obj, {CornerRadius = UDim.new(0,0)})
end
local function text(parent, value, size, pos, color)
    return make("TextLabel", parent, {
        BackgroundTransparency = 1, Size = size, Position = pos or UDim2.new(),
        Text = value, Font = Enum.Font.GothamMedium, TextSize = 14,
        TextColor3 = color or C.text, TextXAlignment = Enum.TextXAlignment.Left
    })
end
local function button(parent, value, size, pos)
    local b = make("TextButton", parent, {
        Size = size, Position = pos or UDim2.new(), BackgroundColor3 = C.surface,
        BorderSizePixel = 0, TextColor3 = C.text, Font = Enum.Font.GothamBold,
        TextSize = 13, Text = value, AutoButtonColor = true
    })
    rounded(b)
    return b
end
local function inputBox(parent, value, size, pos)
    local b = make("TextBox", parent, {
        Size = size, Position = pos or UDim2.new(), BackgroundColor3 = C.surface,
        BorderSizePixel = 0, TextColor3 = C.text, Font = Enum.Font.Gotham,
        TextSize = 14, Text = value, ClearTextOnFocus = false,
        PlaceholderColor3 = C.muted
    })
    rounded(b)
    return b
end

local GUI = make("ScreenGui", PlayerGui, {Name="ArsenalV1", ResetOnSpawn=false,
    IgnoreGuiInset=true, DisplayOrder=100})
local Overlay = make("ScreenGui", PlayerGui, {Name="ArsenalV1Overlay", ResetOnSpawn=false,
    IgnoreGuiInset=true, DisplayOrder=10})
-- FOV circle shares the aim-selection viewport coordinates.
local FOVCircle = make("Frame", Overlay, {
    Name="FOVCircle", AnchorPoint=Vector2.new(0.5,0.5),
    Position=UDim2.fromScale(0.5,0.5), Size=UDim2.fromOffset(S.FOV*2,S.FOV*2),
    BackgroundTransparency=1, BorderSizePixel=0, Visible=false, ZIndex=2
})
make("UICorner",FOVCircle,{CornerRadius=UDim.new(0.5,0)})
local FOVStroke=make("UIStroke",FOVCircle,{
    ApplyStrokeMode=Enum.ApplyStrokeMode.Border, Color=S.FOVColor, Thickness=1.5, Transparency=0
})
local Frame = make("Frame", GUI, {
    Size=UDim2.fromOffset(520,460), Position=UDim2.new(0.5,-260,0.5,-230),
    BackgroundColor3=C.bg, BorderSizePixel=0, Active=true
})
rounded(Frame,12)
make("UIStroke", Frame, {Color=C.border, Thickness=1, Transparency=0})
local Header = make("Frame", Frame, {Size=UDim2.new(1,0,0,46),
    BackgroundColor3=C.panel, BorderSizePixel=0, Active=true})
rounded(Header,12)
local Title = text(Header,"  ARSENAL  /  V1",UDim2.new(1,-90,1,0),UDim2.fromOffset(10,0))
Title.Font = Enum.Font.GothamBold
Title.TextSize = 18
local Close = button(Header,"—",UDim2.fromOffset(34,28),UDim2.new(1,-44,0,9))
connect(Close.Activated,function() GUI.Enabled=false end)

-- Drag by title bar (mouse or touch).
local dragging, dragInput, dragStart, startPos = false,nil,nil,nil
connect(Header.InputBegan,function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
        dragging,dragInput,dragStart,startPos=true,i,i.Position,Frame.AbsolutePosition
    end
end)
connect(UIS.InputChanged,function(i)
    if not dragging then return end
    if i==dragInput or (dragInput.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement) then
        local d=i.Position-dragStart
        local camera=workspace.CurrentCamera
        if not camera then return end
        local vp=camera.ViewportSize
        Frame.Position=UDim2.fromOffset(
            math.clamp(startPos.X+d.X,0,math.max(0,vp.X-Frame.AbsoluteSize.X)),
            math.clamp(startPos.Y+d.Y,0,math.max(0,vp.Y-46)))
    end
end)
connect(UIS.InputEnded,function(i)
    if i==dragInput then dragging=false; dragInput=nil end
end)

-- Key-entry screen.
local Login=make("Frame",Frame,{Position=UDim2.fromOffset(16,60),Size=UDim2.new(1,-32,1,-76),BackgroundTransparency=1})
text(Login,"ACCESS KEY",UDim2.new(1,0,0,30),UDim2.fromOffset(0,20),C.muted)
local KeyBox=inputBox(Login,"",UDim2.new(1,0,0,42),UDim2.fromOffset(0,65))
KeyBox.PlaceholderText="Enter your key"
local Unlock=button(Login,"UNLOCK",UDim2.new(1,0,0,38),UDim2.fromOffset(0,120))
Unlock.BackgroundColor3=C.accent
local Status=text(Login,"Enter your access key to continue.",UDim2.new(1,0,0,30),UDim2.fromOffset(0,170),C.muted)

local Menu=make("Frame",Frame,{Position=UDim2.fromOffset(12,56),Size=UDim2.new(1,-24,1,-68),BackgroundTransparency=1,Visible=false})
local TabBar=make("Frame",Menu,{Size=UDim2.new(1,0,0,36),BackgroundTransparency=1})
make("UIListLayout",TabBar,{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
local Pages,Tabs,TabIndicators={},{},{}
local function selectTab(name)
    for n,p in pairs(Pages) do
        local selected=n==name
        p.Visible=selected
        Tabs[n].BackgroundColor3=selected and C.selected or C.surface
        Tabs[n].TextColor3=selected and C.text or C.muted
        TabIndicators[n].Visible=selected
    end
end
local function tab(name,order)
    local b=button(TabBar,name,UDim2.new(1/3,-4,1,0)); b.LayoutOrder=order
    TabIndicators[name]=make("Frame",b,{Size=UDim2.new(1,0,0,2),Position=UDim2.new(0,0,1,-2),BackgroundColor3=C.accent,BorderSizePixel=0,Visible=false})
    local p=make("ScrollingFrame",Menu,{Position=UDim2.fromOffset(0,46),Size=UDim2.new(1,0,1,-70),
        BackgroundColor3=C.panel,BorderSizePixel=0,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,
        ScrollBarThickness=4,ScrollBarImageColor3=C.accent,Visible=false})
    rounded(p,9)
    make("UIStroke",p,{Color=C.border,Thickness=1,Transparency=0.3})
    make("UIPadding",p,{PaddingTop=UDim.new(0,10),PaddingBottom=UDim.new(0,10),PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,10)})
    make("UIListLayout",p,{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
    Tabs[name],Pages[name]=b,p
    connect(b.Activated,function() selectTab(name) end)
    return p
end
local function row(parent,label,height)
    local r=make("Frame",parent,{Size=UDim2.new(1,-5,0,height or 36),BackgroundTransparency=1,LayoutOrder=#parent:GetChildren()})
    text(r,label,UDim2.new(0.55,0,1,0))
    return r
end
local function toggle(parent,label,key,onChange)
    local r=row(parent,label)
    local b=button(r,"",UDim2.fromOffset(92,30),UDim2.new(1,-92,0,3))
    local function refresh()
        b.Text=S[key] and "ON" or "OFF"
        b.BackgroundColor3=S[key] and C.accent or C.surface
    end
    connect(b.Activated,function() S[key]=not S[key]; refresh(); if onChange then onChange(S[key]) end end)
    refresh()
end
-- One active slider at a time; mouse and touch are both supported.
local activeSlider=nil
local function endSlider()
    if activeSlider then
        local drag=activeSlider
        activeSlider=nil
        drag.page.ScrollingEnabled=drag.wasScrolling
    end
end
connect(UIS.InputChanged,function(i)
    local drag=activeSlider
    if not drag then return end
    if (drag.input.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement)
        or (drag.input.UserInputType==Enum.UserInputType.Touch and i==drag.input) then
        drag.update(i.Position.X)
    end
end)
connect(UIS.InputEnded,function(i)
    local drag=activeSlider
    if drag and (i==drag.input or (drag.input.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseButton1)) then
        endSlider()
    end
end)
connect(UIS.WindowFocusReleased,endSlider)
connect(GUI:GetPropertyChangedSignal("Enabled"),function()
    if not GUI.Enabled then endSlider() end
end)
local function slider(parent,label,key,min,max,step,decimals,suffix)
    local r=make("Frame",parent,{Size=UDim2.new(1,-5,0,62),BackgroundTransparency=1,LayoutOrder=#parent:GetChildren()})
    text(r,label,UDim2.new(0.7,0,0,26))
    local value=text(r,"",UDim2.new(0.3,0,0,26),UDim2.new(0.7,0,0,0),C.accent)
    value.TextXAlignment=Enum.TextXAlignment.Right
    value.Font=Enum.Font.GothamBold
    local hit=make("TextButton",r,{
        Size=UDim2.new(1,-14,0,30),Position=UDim2.fromOffset(7,28),
        BackgroundTransparency=1,Text="",AutoButtonColor=false,Active=true
    })
    local track=make("Frame",hit,{
        Size=UDim2.new(1,0,0,4),Position=UDim2.new(0,0,0.5,-2),
        BackgroundColor3=C.surface,BorderSizePixel=0
    })
    rounded(track,3)
    local fill=make("Frame",track,{Size=UDim2.fromScale(0,1),BackgroundColor3=C.accent,BorderSizePixel=0})
    rounded(fill,3)
    local knob=make("Frame",track,{
        AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0,0.5),
        Size=UDim2.fromOffset(10,14),BackgroundColor3=C.text,BorderSizePixel=0,ZIndex=3
    })
    rounded(knob,7)
    local fmt="%."..tostring(decimals).."f"
    local function refresh()
        local fraction=math.clamp((S[key]-min)/(max-min),0,1)
        fill.Size=UDim2.fromScale(fraction,1)
        knob.Position=UDim2.fromScale(fraction,0.5)
        value.Text=string.format(fmt,S[key])..(suffix or "")
    end
    local function update(x)
        if track.AbsoluteSize.X<=0 then return end
        local fraction=math.clamp((x-track.AbsolutePosition.X)/track.AbsoluteSize.X,0,1)
        local n=min+math.floor(fraction*(max-min)/step+0.5)*step
        S[key]=math.clamp(tonumber(string.format(fmt,n)) or n,min,max)
        refresh()
    end
    connect(hit.InputBegan,function(i)
        if i.UserInputType~=Enum.UserInputType.MouseButton1 and i.UserInputType~=Enum.UserInputType.Touch then return end
        endSlider()
        activeSlider={input=i,update=update,page=parent,wasScrolling=parent.ScrollingEnabled}
        parent.ScrollingEnabled=false
        update(i.Position.X)
    end)
    refresh()
end
local function note(parent,value)
    local r=row(parent,"",27)
    local l=text(r,value,UDim2.new(1,0,1,0),nil,C.muted); l.TextSize=12
end
local function choice(parent,label,key,choices)
    local r=row(parent,label)
    local b=button(r,"",UDim2.fromOffset(154,30),UDim2.new(1,-154,0,3))
    local index=table.find(choices,S[key]) or 1
    local function refresh() b.Text=choices[index].."  >" end
    connect(b.Activated,function() index=index%#choices+1; S[key]=choices[index]; refresh() end)
    refresh()
end
local function hex(c)
    return string.format("#%02X%02X%02X",math.floor(c.R*255+0.5),math.floor(c.G*255+0.5),math.floor(c.B*255+0.5))
end
local function parseHex(s)
    local raw=s:gsub("^#",""):gsub("%s","")
    if #raw~=6 or not raw:match("^%x+$") then return nil end
    return Color3.fromRGB(tonumber(raw:sub(1,2),16),tonumber(raw:sub(3,4),16),tonumber(raw:sub(5,6),16))
end
local function colorField(parent,label,key)
    local r=row(parent,label)
    local swatch=make("Frame",r,{Size=UDim2.fromOffset(25,25),Position=UDim2.new(1,-146,0,5),BackgroundColor3=S[key],BorderSizePixel=0}); rounded(swatch,5)
    local b=inputBox(r,hex(S[key]),UDim2.fromOffset(112,30),UDim2.new(1,-112,0,3))
    connect(b.FocusLost,function()
        local c=parseHex(b.Text)
        if c then S[key]=c end
        b.Text=hex(S[key]); swatch.BackgroundColor3=S[key]
    end)
end

local AimPage=tab("Aimbot",1)
local ESPPage=tab("ESP",2)
local SettingsPage=tab("Settings",3)
toggle(AimPage,"Enable Aimbot","Aim")
toggle(AimPage,"Team Check","AimTeam")
toggle(AimPage,"Wall Check","AimWall")
choice(AimPage,"Target part","Target",{"Head","Torso","UpperTorso","LowerTorso","HumanoidRootPart"})
local binding=false
local keyRow=row(AimPage,"Aim key")
local keyButton=button(keyRow,"",UDim2.fromOffset(154,30),UDim2.new(1,-154,0,3))
local function keyName(k)
    if k==Enum.UserInputType.MouseButton1 then return "Left Mouse" end
    if k==Enum.UserInputType.MouseButton2 then return "Right Mouse" end
    if k==Enum.UserInputType.MouseButton3 then return "Middle Mouse" end
    return k.Name
end
keyButton.Text=keyName(S.AimKey)
connect(keyButton.Activated,function() binding=not binding; keyButton.Text=binding and "Press a key..." or keyName(S.AimKey) end)
slider(AimPage,"FOV radius","FOV",10,1000,1,0," px")
slider(AimPage,"Smoothing","Smooth",0.01,1,0.01,2)
toggle(AimPage,"Show FOV circle","ShowFOV")
colorField(AimPage,"FOV circle color","FOVColor")
note(AimPage,"Hold the selected key to activate aim.")

toggle(ESPPage,"Skeleton ESP","Skeleton")
toggle(ESPPage,"Box ESP","Box")
toggle(ESPPage,"Chams","Chams")
toggle(ESPPage,"Show teammates","ShowTeam")
toggle(ESPPage,"Visibility check","ESPVisibility")
colorField(ESPPage,"Default color","ESPColor")
colorField(ESPPage,"Visible color","VisibleColor")
colorField(ESPPage,"Obstructed color","HiddenColor")
note(ESPPage,"Colors: #RRGGBB. All ESP types can be combined.")

-- Radar UI preview only. All dots are fixed examples, not player data.
local radarRow
toggle(ESPPage,"Radar preview","RadarPreview",function(enabled)
    if radarRow then radarRow.Visible=enabled end
end)
radarRow=make("Frame",ESPPage,{
    Size=UDim2.new(1,-5,0,222), BackgroundTransparency=1,
    LayoutOrder=#ESPPage:GetChildren(),Visible=S.RadarPreview
})
local radar=make("Frame",radarRow,{
    AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,0,4),
    Size=UDim2.fromOffset(184,184),BackgroundColor3=Color3.fromRGB(16,16,20),
    BorderSizePixel=0,ClipsDescendants=true
})
make("UIStroke",radar,{Color=C.border,Thickness=1})
for _,radius in ipairs({28,56,84}) do
    local ring=make("Frame",radar,{
        AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),
        Size=UDim2.fromOffset(radius*2,radius*2),BackgroundTransparency=1
    })
    make("UICorner",ring,{CornerRadius=UDim.new(0.5,0)})
    make("UIStroke",ring,{Color=C.border,Thickness=1})
end
make("Frame",radar,{Size=UDim2.new(1,0,0,1),Position=UDim2.fromScale(0,0.5),BackgroundColor3=C.border,BorderSizePixel=0})
make("Frame",radar,{Size=UDim2.new(0,1,1,0),Position=UDim2.fromScale(0.5,0),BackgroundColor3=C.border,BorderSizePixel=0})
local center=text(radar,"▲",UDim2.fromOffset(20,20),UDim2.new(0.5,-10,0.5,-10),C.text)
center.TextXAlignment=Enum.TextXAlignment.Center
for _,sample in ipairs({{0.28,0.32,false},{0.7,0.23,false},{0.76,0.67,false},{0.4,0.77,true}}) do
    local dot=make("Frame",radar,{
        AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(sample[1],sample[2]),
        Size=UDim2.fromOffset(6,6),BorderSizePixel=0,
        BackgroundColor3=sample[3] and Color3.fromRGB(105,198,154) or Color3.fromRGB(239,98,109)
    })
    make("UICorner",dot,{CornerRadius=UDim.new(0.5,0)})
end
local radarLabel=text(radarRow,"RADAR PREVIEW / SAMPLE POSITIONS",UDim2.new(1,0,0,25),UDim2.fromOffset(0,194),C.muted)
radarLabel.TextSize=11
radarLabel.TextXAlignment=Enum.TextXAlignment.Center
note(SettingsPage,"Right Shift: show / hide menu")
note(SettingsPage,"Drag the title bar to move the window.")
note(SettingsPage,"Local key authentication | V1")
text(Menu,"V1  /  RIGHT SHIFT TO HIDE",UDim2.new(1,0,0,20),UDim2.new(0,0,1,-20),C.muted).TextSize=11
local function authenticate()
    if Unlocked then return end
    if KeyBox.Text==KEY then
        Unlocked=true; Login.Visible=false; Menu.Visible=true; selectTab("Aimbot")
    else Status.Text="Invalid key"; Status.TextColor3=Color3.fromRGB(255,80,100) end
end
connect(Unlock.Activated,authenticate)
connect(KeyBox.FocusLost,function(enter) if enter then authenticate() end end)
connect(UIS.InputBegan,function(i,processed)
    if binding then
        if i.KeyCode==Enum.KeyCode.Escape or i.KeyCode==Enum.KeyCode.RightShift then
            binding=false; keyButton.Text=keyName(S.AimKey); return
        end
        local t=i.UserInputType
        if t==Enum.UserInputType.Keyboard and i.KeyCode~=Enum.KeyCode.Unknown then S.AimKey=i.KeyCode
        elseif t==Enum.UserInputType.MouseButton1 or t==Enum.UserInputType.MouseButton2 or t==Enum.UserInputType.MouseButton3 then S.AimKey=t
        else return end
        binding=false; keyButton.Text=keyName(S.AimKey); return
    end
    if not processed and i.KeyCode==Enum.KeyCode.RightShift then GUI.Enabled=not GUI.Enabled end
end)

-- Shared character helpers.
local function teammate(p) return LP.Team~=nil and p.Team==LP.Team end
local function alive(p)
    local c=p.Character
    local h=c and c:FindFirstChildOfClass("Humanoid")
    if c and h and h.Health>0 then return c end
end
local function part(c,name)
    local p=c:FindFirstChild(name)
    return p and p:IsA("BasePart") and p or nil
end
local function aimPart(c)
    if S.Target=="Torso" then return part(c,"Torso") or part(c,"UpperTorso") end
    local p=part(c,S.Target)
    if p then return p end
    if S.Target=="UpperTorso" or S.Target=="LowerTorso" then return part(c,"Torso") end
    return nil
end
local function rayParams()
    local p=RaycastParams.new()
    p.FilterType=Enum.RaycastFilterType.Exclude
    p.FilterDescendantsInstances=LP.Character and {LP.Character} or {}
    return p
end
local function visible(camera,c,p,params)
    local origin=camera.CFrame.Position
    local hit=workspace:Raycast(origin,p.Position-origin,params)
    return not hit or hit.Instance:IsDescendantOf(c)
end
local function held()
    if S.AimKey.EnumType==Enum.KeyCode then return UIS:IsKeyDown(S.AimKey) end
    return UIS:IsMouseButtonPressed(S.AimKey)
end
local function getTarget(camera,params)
    local best,dist=nil,S.FOV
    local center=camera.ViewportSize/2
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=LP and (not S.AimTeam or not teammate(p)) then
            local c=alive(p)
            local target=c and aimPart(c)
            if target then
                local v,on=camera:WorldToViewportPoint(target.Position)
                local d=(Vector2.new(v.X,v.Y)-center).Magnitude
                if on and v.Z>0 and d<dist and (not S.AimWall or visible(camera,c,target,params)) then best,dist=target,d end
            end
        end
    end
    return best
end

-- ESP graphics: standard ScreenGui lines, no executor Drawing API.
local records={}
local function line(parent)
    return make("Frame",parent,{AnchorPoint=Vector2.new(0.5,0.5),BorderSizePixel=0,Visible=false})
end
local function drawLine(l,a,b,color,width)
    local d=b-a
    if d.Magnitude<0.01 then l.Visible=false; return end
    local m=(a+b)/2
    l.Position=UDim2.fromOffset(m.X,m.Y); l.Size=UDim2.fromOffset(d.Magnitude,width or 2)
    l.Rotation=math.deg(math.atan2(d.Y,d.X)); l.BackgroundColor3=color; l.Visible=true
end
local R15={{"Head","UpperTorso"},{"UpperTorso","LowerTorso"},{"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},{"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},{"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},{"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"}}
local R6={{"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},{"Torso","Left Leg"},{"Torso","Right Leg"}}
local function remove(p)
    local r=records[p]
    if r then
        if r.cham then r.cham:Destroy() end
        r.folder:Destroy(); records[p]=nil
    end
end
local function record(p,c)
    if records[p] and records[p].character~=c then remove(p) end
    if not records[p] then
        local folder=make("Frame",Overlay,{Name="ESP_"..p.UserId,Size=UDim2.fromScale(1,1),BackgroundTransparency=1})
        local holder=folder
        local r={character=c,folder=folder,box={},bones={}}
        for i=1,4 do r.box[i]=line(holder) end
        for i=1,#R15 do r.bones[i]=line(holder) end
        records[p]=r
    end
    return records[p]
end
local function hide(lines) for _,l in ipairs(lines) do l.Visible=false end end
local function project(camera,pos)
    local v=camera:WorldToViewportPoint(pos)
    if v.Z<=0.05 then return nil end
    return Vector2.new(v.X,v.Y)
end
local function bounds(camera,c)
    local cf,size=c:GetBoundingBox()
    local x1,y1,x2,y2=math.huge,math.huge,-math.huge,-math.huge
    for _,x in ipairs({-1,1}) do for _,y in ipairs({-1,1}) do for _,z in ipairs({-1,1}) do
        local v=project(camera,cf:PointToWorldSpace(Vector3.new(size.X*x/2,size.Y*y/2,size.Z*z/2)))
        if not v then return nil end
        x1,y1=math.min(x1,v.X),math.min(y1,v.Y); x2,y2=math.max(x2,v.X),math.max(y2,v.Y)
    end end end
    local vp=camera.ViewportSize
    if x2<0 or y2<0 or x1>vp.X or y1>vp.Y then return nil end
    return Vector2.new(x1,y1),Vector2.new(x2,y2)
end
local function espColor(camera,c,params)
    if not S.ESPVisibility then return S.ESPColor end
    for _,name in ipairs({"Head","UpperTorso","Torso","HumanoidRootPart"}) do
        local p=part(c,name)
        if p and visible(camera,c,p,params) then return S.VisibleColor end
    end
    return S.HiddenColor
end
local function updateESP(camera,params)
    local enabled=Unlocked and (S.Skeleton or S.Box or S.Chams)
    for _,p in ipairs(Players:GetPlayers()) do
        local c=enabled and p~=LP and (S.ShowTeam or not teammate(p)) and alive(p)
        if not c then remove(p) else
            local r=record(p,c)
            local col=espColor(camera,c,params)
            if S.Chams then
                if not r.cham then r.cham=make("Highlight",c,{Name="ArsenalV1Chams",Adornee=c,DepthMode=Enum.HighlightDepthMode.AlwaysOnTop,FillTransparency=0.65,OutlineTransparency=0}) end
                r.cham.FillColor=col; r.cham.OutlineColor=col
            elseif r.cham then r.cham:Destroy(); r.cham=nil end
            hide(r.box)
            if S.Box then
                local a,b=bounds(camera,c)
                if a then
                    local tr,bl=Vector2.new(b.X,a.Y),Vector2.new(a.X,b.Y)
                    drawLine(r.box[1],a,tr,col,2); drawLine(r.box[2],tr,b,col,2)
                    drawLine(r.box[3],b,bl,col,2); drawLine(r.box[4],bl,a,col,2)
                end
            end
            hide(r.bones)
            if S.Skeleton then
                local pairsList=part(c,"UpperTorso") and R15 or R6
                for i,pair in ipairs(pairsList) do
                    local a,b=part(c,pair[1]),part(c,pair[2])
                    if a and b then
                        local va,vb=project(camera,a.Position),project(camera,b.Position)
                        if va and vb then drawLine(r.bones[i],va,vb,col,2) end
                    end
                end
            end
        end
    end
end
connect(Players.PlayerRemoving,remove)
local renderName="ArsenalV1Render_"..game:GetService("HttpService"):GenerateGUID(false)
local elapsed=0
RunService:BindToRenderStep(renderName,Enum.RenderPriority.Camera.Value+1,function(dt)
    local camera=workspace.CurrentCamera
    FOVCircle.Visible=Unlocked and S.ShowFOV and camera~=nil
    if not camera then return end
    if FOVCircle.Visible then
        local center=camera.ViewportSize/2
        FOVCircle.Position=UDim2.fromOffset(center.X,center.Y)
        FOVCircle.Size=UDim2.fromOffset(S.FOV*2,S.FOV*2)
        FOVStroke.Color=S.FOVColor
    end
    local params=rayParams()
    if Unlocked and S.Aim and not binding and not activeSlider and not UIS:GetFocusedTextBox() and held() then
        local target=getTarget(camera,params)
        if target then
            local alpha=1-(1-S.Smooth)^(dt*60)
            camera.CFrame=camera.CFrame:Lerp(CFrame.lookAt(camera.CFrame.Position,target.Position),alpha)
        end
    end
    elapsed=elapsed+dt
    if elapsed>=1/60 then elapsed=0; updateESP(camera,params) end
end)
connect(cleanupSignal.Event,function()
    RunService:UnbindFromRenderStep(renderName)
    for _,c in ipairs(connections) do c:Disconnect() end
    local toRemove={}
    for p in pairs(records) do table.insert(toRemove,p) end
    for _,p in ipairs(toRemove) do remove(p) end
    GUI:Destroy(); Overlay:Destroy(); cleanupSignal:Destroy()
end)
