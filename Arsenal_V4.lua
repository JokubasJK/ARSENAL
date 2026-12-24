-- SNIPER ARENA V1 | isolated Studio training exercise
-- Install in StarterPlayer > StarterPlayerScripts as a LocalScript.
-- This exercise uses its own synthetic GUI targets and cosmetic preview.
-- It does not read other characters, change the gameplay camera, or fire weapons.
local Run = game:GetService("RunService")
if not Run:IsStudio() then return end
local Input = game:GetService("UserInputService")
local player = game:GetService("Players").LocalPlayer
local pg = player:WaitForChild("PlayerGui")
local old = pg:FindFirstChild("SniperPracticeV1")
if old then old:Destroy() end

local C = {
    bg=Color3.fromRGB(17,17,20), panel=Color3.fromRGB(25,25,30),
    button=Color3.fromRGB(43,43,51), line=Color3.fromRGB(63,63,73),
    accent=Color3.fromRGB(153,116,237), white=Color3.fromRGB(241,241,247),
    muted=Color3.fromRGB(159,159,173)
}
local S = {Assist=false, Team=true, Wall=true, ShowFOV=true, FOV=150, Smooth=.18,
    Target="Head", AimKey=Enum.UserInputType.MouseButton2, Skeleton=false, Box=false,
    Chams=false, ShowTeam=true, Visibility=true, Radar=false, RadarRange=100,
    Color=C.accent, Visible=Color3.fromRGB(82,229,146), Hidden=Color3.fromRGB(239,82,106),
    FOVColor=C.accent, Sahur=false, Third=false, Zoom=10, Spin=false, Speed=180}
local function make(class,parent,props)
    local obj=Instance.new(class)
    for k,v in pairs(props or {}) do obj[k]=v end
    obj.Parent=parent
    return obj
end
local gui=make("ScreenGui",pg,{Name="SniperPracticeV1",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=25})
local conns={}
local function connect(signal,fn)
    local connection=signal:Connect(fn)
    table.insert(conns,connection)
    return connection
end
local function frame(parent,pos,size,color)
    return make("Frame",parent,{Position=pos,Size=size,BackgroundColor3=color or C.panel,BorderSizePixel=0})
end
local function text(parent,label,pos,size,isButton)
    return make(isButton and "TextButton" or "TextLabel",parent,
        {Position=pos,Size=size,Text=label,Font=Enum.Font.GothamMedium,
        TextColor3=C.white,TextSize=13,BackgroundColor3=C.button,
        BackgroundTransparency=isButton and 0 or 1,BorderSizePixel=0})
end
local function stroke(obj,col,width)
    return make("UIStroke",obj,{Color=col or C.line,Thickness=width or 1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
local win=frame(gui,UDim2.fromScale(.5,.5),UDim2.fromOffset(850,460),C.bg)
win.AnchorPoint=Vector2.new(.5,.5)
stroke(win)
local scaler=make("UIScale",win,{Scale=1})
local function resize()
    local cam=workspace.CurrentCamera
    if cam then scaler.Scale=math.min(1,math.max(.25,(cam.ViewportSize.X-24)/850),math.max(.25,(cam.ViewportSize.Y-24)/460)) end
end
resize()
local header=text(win,"SNIPER ARENA / V1     •     STUDIO PRACTICE",UDim2.fromOffset(12,0),UDim2.new(1,-60,0,42),false)
header.TextXAlignment=Enum.TextXAlignment.Left
header.TextSize=16
header.Active=true
local close=text(win,"−",UDim2.new(1,-42,0,8),UDim2.fromOffset(30,26),true)
local unlocked=false
local pending=nil
local cancelBind
local drag=nil
local sliding=nil
local function setOpen(open)
    win.Visible=open
    if cancelBind then cancelBind() else pending=nil end
    drag=nil
    if sliding then sliding.page.ScrollingEnabled=true; sliding=nil end
end
connect(close.Activated,function() setOpen(false) end)
connect(header.InputBegan,function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 then drag={start=i.Position,pos=win.Position} end
end)
connect(Input.InputChanged,function(i)
    if drag and i.UserInputType==Enum.UserInputType.MouseMovement then
        local d=i.Position-drag.start
        win.Position=UDim2.new(drag.pos.X.Scale,drag.pos.X.Offset+d.X,drag.pos.Y.Scale,drag.pos.Y.Offset+d.Y)
    end
    if sliding and i.UserInputType==Enum.UserInputType.MouseMovement then sliding.update(i.Position.X) end
end)
connect(Input.InputEnded,function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 then
        drag=nil
        if sliding then sliding.page.ScrollingEnabled=true; sliding=nil end
    end
end)
local login=frame(win,UDim2.fromOffset(12,46),UDim2.new(1,-24,1,-58),C.panel)
text(login,"ACCESS KEY",UDim2.new(.5,-150,0,90),UDim2.fromOffset(300,30))
local keybox=make("TextBox",login,{Position=UDim2.new(.5,-150,0,130),Size=UDim2.fromOffset(300,38),
    Text="",PlaceholderText="Enter training key",ClearTextOnFocus=false,TextColor3=C.white,
    BackgroundColor3=C.button,Font=Enum.Font.Gotham,TextSize=14,BorderSizePixel=0})
local unlock=text(login,"UNLOCK",UDim2.new(.5,-150,0,178),UDim2.fromOffset(300,34),true)
unlock.BackgroundColor3=C.accent
local status=text(login,"",UDim2.new(.5,-150,0,218),UDim2.fromOffset(300,30))
local main=frame(win,UDim2.fromOffset(12,46),UDim2.new(1,-24,1,-58),C.bg)
main.Visible=false
local sidebar=frame(main,UDim2.fromOffset(0,0),UDim2.fromOffset(350,402),C.panel)
local pages,tabs={},{}
local controls,bindings,bindButtons={},{},{}
local function keyName(k)
    if k==Enum.UserInputType.MouseButton1 then return "M1" end
    if k==Enum.UserInputType.MouseButton2 then return "M2" end
    if k==Enum.UserInputType.MouseButton3 then return "M3" end
    if not k then return "…" end
    return k.Name
end
local function refreshBind(id)
    local b=bindButtons[id]
    if b then b.Text=keyName(id=="AimKey" and S.AimKey or bindings[id]); b.BackgroundColor3=C.button end
end
cancelBind=function()
    if pending then local id=pending; pending=nil; refreshBind(id) end
end
local function selectTab(name)
    cancelBind()
    for n,p in pairs(pages) do p.Visible=n==name; tabs[n].BackgroundColor3=n==name and C.accent or C.button end
end
for i,name in ipairs({"Aim","ESP","Misc","Settings"}) do
    local b=text(sidebar,name,UDim2.fromOffset((i-1)*87,0),UDim2.fromOffset(84,34),true)
    tabs[name]=b
    local p=make("ScrollingFrame",sidebar,{Position=UDim2.fromOffset(0,40),Size=UDim2.new(1,0,1,-40),
        BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=4,CanvasSize=UDim2.new(),
        AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollingDirection=Enum.ScrollingDirection.Y,Visible=false})
    make("UIPadding",p,{PaddingTop=UDim.new(0,6),PaddingBottom=UDim.new(0,8),PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,10)})
    make("UIListLayout",p,{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder})
    pages[name]=p
    connect(b.Activated,function() selectTab(name) end)
end
local function row(p,label,height)
    local r=frame(p,UDim2.new(),UDim2.new(1,-4,0,height or 30),C.panel)
    r.LayoutOrder=#p:GetChildren()
    local l=text(r,label,UDim2.new(),UDim2.new(.62,0,0,24))
    l.TextXAlignment=Enum.TextXAlignment.Left
    return r
end
local function bindBox(parent,id,offset)
    local b=text(parent,"…",UDim2.new(1,-offset,0,1),UDim2.fromOffset(63,28),true)
    b.TextSize=11
    b.TextTruncate=Enum.TextTruncate.AtEnd
    bindButtons[id]=b; refreshBind(id)
    connect(b.Activated,function()
        local same=pending==id; cancelBind()
        if not same then pending=id; b.Text="…"; b.BackgroundColor3=C.accent end
    end)
end
local function toggle(p,label,id,bindable)
    local r=row(p,label)
    local b=text(r,"",UDim2.new(1,-60,0,1),UDim2.fromOffset(60,28),true)
    local function refresh() b.Text=S[id] and "ON" or "OFF"; b.BackgroundColor3=S[id] and C.accent or C.button end
    local function flip() S[id]=not S[id]; refresh() end
    controls[id]=flip; connect(b.Activated,flip); refresh()
    if bindable then bindBox(r,id,129) end
end
local function slider(p,label,id,lo,hi,step,suffix)
    local r=row(p,label,48)
    local value=text(r,"",UDim2.new(.64,0,0,0),UDim2.new(.36,0,0,24))
    value.TextXAlignment=Enum.TextXAlignment.Right
    value.TextColor3=C.accent
    local hit=text(r,"",UDim2.fromOffset(5,24),UDim2.new(1,-10,0,22),true)
    hit.BackgroundTransparency=1
    local bar=frame(hit,UDim2.new(0,0,.5,-3),UDim2.new(1,0,0,6),C.line)
    local fill=frame(bar,UDim2.new(),UDim2.fromScale(0,1),C.accent)
    local knob=frame(bar,UDim2.fromScale(0,.5),UDim2.fromOffset(9,14),C.white)
    knob.AnchorPoint=Vector2.new(.5,.5)
    local function refresh()
        local f=(S[id]-lo)/(hi-lo)
        fill.Size=UDim2.fromScale(f,1); knob.Position=UDim2.fromScale(f,.5)
        value.Text=string.format(step<1 and "%.2f" or "%.0f",S[id])..(suffix or "")
    end
    local function update(x)
        if bar.AbsoluteSize.X<=0 then return end
        local t=math.clamp((x-bar.AbsolutePosition.X)/bar.AbsoluteSize.X,0,1)
        S[id]=math.clamp(lo+math.floor(t*(hi-lo)/step+.5)*step,lo,hi); refresh()
    end
    connect(hit.InputBegan,function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 then
            if sliding then sliding.page.ScrollingEnabled=true end
            sliding={page=p,update=update}; p.ScrollingEnabled=false; update(i.Position.X)
        end
    end)
    refresh()
end
local function choice(p,label,id,options)
    local r=row(p,label)
    local b=text(r,tostring(S[id]),UDim2.new(1,-106,0,1),UDim2.fromOffset(106,28),true)
    connect(b.Activated,function()
        local n=table.find(options,S[id]) or 1
        S[id]=options[n%#options+1]; b.Text=tostring(S[id])
    end)
end
local function color(p,label,id)
    local r=row(p,label)
    local b=text(r,"",UDim2.new(1,-106,0,1),UDim2.fromOffset(106,28),true)
    local colors={C.accent,C.white,Color3.fromRGB(82,229,146),Color3.fromRGB(239,82,106),Color3.fromRGB(73,163,252)}
    local function refresh() b.BackgroundColor3=S[id]; b.Text=S[id]:ToHex(); b.TextColor3=Color3.new(0,0,0) end
    connect(b.Activated,function() local n=table.find(colors,S[id]) or 1; S[id]=colors[n%#colors+1]; refresh() end)
    refresh()
end
local a=pages.Aim
toggle(a,"Practice aim assist","Assist",true)
slider(a,"FOV radius","FOV",20,250,1," px")
slider(a,"Smoothing","Smooth",.01,1,.01)
toggle(a,"Team filter","Team")
toggle(a,"Visibility filter","Wall")
choice(a,"Target point","Target",{"Head","Torso"})
bindBox(row(a,"Aim key"),"AimKey",63)
toggle(a,"Show FOV","ShowFOV")
color(a,"FOV color","FOVColor")
local e=pages.ESP
toggle(e,"Skeleton","Skeleton")
toggle(e,"Boxes","Box")
toggle(e,"Chams","Chams")
toggle(e,"Show friendly targets","ShowTeam")
toggle(e,"Visibility colors","Visibility")
color(e,"Default color","Color"); color(e,"Visible color","Visible"); color(e,"Hidden color","Hidden")
toggle(e,"Practice radar","Radar")
slider(e,"Radar range","RadarRange",20,100,5,"%")
local m=pages.Misc
toggle(m,"Wooden mascot","Sahur",true)
toggle(m,"Third-person preview","Third",true)
slider(m,"Preview camera zoom","Zoom",5,18,1," studs")
toggle(m,"Cosmetic spin","Spin",true)
slider(m,"Spin speed","Speed",0,1440,15,"°/s")
local sr=row(pages.Settings,"Menu key")
text(sr,"Right Shift",UDim2.new(1,-100,0,0),UDim2.fromOffset(100,28))
local rst=text(row(pages.Settings,"Reset score"),"RESET",UDim2.new(1,-75,0,1),UDim2.fromOffset(75,28),true)

-- A closed exercise surface: all target positions are synthetic, local UI data.
local stage=frame(main,UDim2.fromOffset(362,0),UDim2.fromOffset(464,402),Color3.fromRGB(12,15,20))
stage.ClipsDescendants=true
stroke(stage)
local surface=frame(stage,UDim2.fromOffset(0,34),UDim2.new(1,0,1,-34),Color3.fromRGB(18,24,31))
surface.ClipsDescendants=true
surface.Active=true
local score=0
local attempts=0
local scoreText=text(stage,"",UDim2.fromOffset(8,0),UDim2.new(1,-16,0,34))
scoreText.TextXAlignment=Enum.TextXAlignment.Left
local function updateScore() scoreText.Text=string.format("PRACTICE RANGE   •   Hits %d / %d",score,attempts) end
updateScore()
connect(rst.Activated,function() score=0; attempts=0; updateScore() end)
local function centerObject(parent,size,color)
    local f=frame(parent,UDim2.fromScale(.5,.5),size,color)
    f.AnchorPoint=Vector2.new(.5,.5)
    return f
end
local radius=centerObject(surface,UDim2.fromOffset(300,300),C.bg)
radius.BackgroundTransparency=1
make("UICorner",radius,{CornerRadius=UDim.new(.5,0)})
local radiusStroke=stroke(radius,C.accent,1)
local reticle=centerObject(surface,UDim2.fromOffset(18,18),C.panel)
reticle.BackgroundTransparency=1; reticle.ZIndex=10
local h=centerObject(reticle,UDim2.fromOffset(18,1),C.white); h.ZIndex=11
local v=centerObject(reticle,UDim2.fromOffset(1,18),C.white); v.ZIndex=11
local wall=frame(surface,UDim2.fromScale(.37,.2),UDim2.fromScale(.13,.6),Color3.fromRGB(43,53,64))
wall.ZIndex=3
local radar=frame(surface,UDim2.new(1,-116,0,8),UDim2.fromOffset(108,108),C.bg)
radar.ZIndex=15; stroke(radar); radar.ClipsDescendants=true
for _,n in ipairs({30,60,90}) do
    local circle=centerObject(radar,UDim2.fromOffset(n,n),C.bg);circle.BackgroundTransparency=1;circle.ZIndex=16
    make("UICorner",circle,{CornerRadius=UDim.new(.5,0)});stroke(circle,C.line)
end
local own=centerObject(radar,UDim2.fromOffset(5,5),C.white);own.ZIndex=18
local targets={}
for i=1,5 do
    local g=centerObject(surface,UDim2.fromOffset(34,58),C.panel);g.BackgroundTransparency=1; g.ZIndex=2
    local head=frame(g,UDim2.fromOffset(10,0),UDim2.fromOffset(14,15),C.white)
    local body=frame(g,UDim2.fromOffset(6,17),UDim2.fromOffset(22,28),C.white)
    local legs=frame(g,UDim2.fromOffset(10,45),UDim2.fromOffset(14,13),C.white)
    local box=centerObject(g,UDim2.fromOffset(42,64),C.bg); box.BackgroundTransparency=1; box.ZIndex=4
    local outline=stroke(box,C.accent,1)
    local skeleton=frame(g,UDim2.new(),UDim2.fromScale(1,1),C.bg);skeleton.BackgroundTransparency=1;skeleton.ZIndex=5
    local bones={}
    local function bone(x,y,w,h,rot)
        local b=frame(skeleton,UDim2.fromOffset(x,y),UDim2.fromOffset(w,h),C.accent);b.Rotation=rot or 0;b.ZIndex=6;table.insert(bones,b)
    end
    bone(16,8,2,34);bone(4,23,26,2);bone(13,40,2,16,15);bone(20,40,2,16,-15)
    local dot=centerObject(radar,UDim2.fromOffset(5,5),C.accent);dot.ZIndex=18
    table.insert(targets,{g=g,parts={head,body,legs},box=box,stroke=outline,skeleton=skeleton,bones=bones,dot=dot,
        friendly=i==5,x=.1+i*.15,y=.25+(i%3)*.18,visible=true,active=true})
end
local function held()
    if S.AimKey.EnumType==Enum.KeyCode then return Input:IsKeyDown(S.AimKey) end
    return Input:IsMouseButtonPressed(S.AimKey)
end
local elapsed=0
local pointer=Vector2.new(.5,.5)
local function targetPoint(target)
    return Vector2.new(target.x,target.y + (S.Target=="Head" and -21 or 0)*scaler.Scale/math.max(1,surface.AbsoluteSize.Y))
end
local function onStage()
    local mouse=Input:GetMouseLocation()-surface.AbsolutePosition
    local size=surface.AbsoluteSize
    if size.X<=0 or size.Y<=0 then return nil end
    local p=Vector2.new(mouse.X/size.X,mouse.Y/size.Y)
    if p.X<0 or p.X>1 or p.Y<0 or p.Y>1 then return nil end
    return p
end
local function shoot()
    if not unlocked or not win.Visible or pages.Misc.Visible then return end
    local p=onStage()
    if not p then return end
    attempts+=1
    local chosen=S.Assist and held() and pointer or p
    for _,t in ipairs(targets) do
        if t.active and t.visible and not t.friendly then
            local d=targetPoint(t)-chosen
            local px=Vector2.new(d.X*surface.AbsoluteSize.X,d.Y*surface.AbsoluteSize.Y).Magnitude/scaler.Scale
            if px<18 then score+=1; t.active=false; t.respawn=elapsed+.8; break end
        end
    end
    updateScore()
end

-- Original wooden mascot and block avatar in an independent ViewportFrame.
local preview=make("ViewportFrame",stage,{Position=UDim2.fromOffset(0,34),Size=UDim2.new(1,0,1,-34),
    BackgroundColor3=Color3.fromRGB(18,24,31),BorderSizePixel=0,Ambient=Color3.fromRGB(190,190,190),
    LightColor=C.white,LightDirection=Vector3.new(-1,-1,-1),Visible=false})
local previewWorld=make("WorldModel",preview,{})
local camera=make("Camera",preview,{FieldOfView=45})
preview.CurrentCamera=camera
local hiddenModels=make("Folder",gui,{Name="HiddenPreviewModels"})
local classic=make("Model",previewWorld,{Name="BlockAvatar"})
local mascot=make("Model",previewWorld,{Name="WoodMascot"})
local function piece(model,name,size,col,cf,shape)
    return make("Part",model,{Name=name,Size=size,Color=col,CFrame=cf,Shape=shape or Enum.PartType.Block,
        Anchored=true,CanCollide=false,CanTouch=false,CanQuery=false})
end
local wood=Color3.fromRGB(159,98,53)
local tan=Color3.fromRGB(215,155,91)
piece(classic,"Head",Vector3.new(1.3,1.3,1.1),tan,CFrame.new(0,2.1,0))
piece(classic,"Body",Vector3.new(1.8,2,1),C.accent,CFrame.new(0,.45,0))
piece(mascot,"Body",Vector3.new(3.4,1.85,1.85),wood,CFrame.new(0,.85,0)*CFrame.Angles(0,0,math.pi/2),Enum.PartType.Cylinder)
for _,side in ipairs({-1,1}) do
    piece(classic,"Arm",Vector3.new(.45,1.9,.55),tan,CFrame.new(side*1.25,.4,0))
    piece(classic,"Leg",Vector3.new(.8,1.8,.72),C.button,CFrame.new(side*.47,-1.45,0))
    piece(mascot,"Eye",Vector3.new(.46,.52,.22),C.white,CFrame.new(side*.34,1.63,-.9),Enum.PartType.Ball)
    piece(mascot,"Pupil",Vector3.new(.18,.28,.1),C.bg,CFrame.new(side*.34,1.63,-1.04),Enum.PartType.Ball)
    piece(mascot,"Arm",Vector3.new(.4,1.8,.4),wood,CFrame.new(side*1.11,.25,0))
    piece(mascot,"Leg",Vector3.new(.48,1.3,.5),wood,CFrame.new(side*.45,-1.46,0))
end
piece(mascot,"Smile",Vector3.new(.75,.09,.15),C.bg,CFrame.new(0,.86,-.94))
piece(mascot,"Decorative club",Vector3.new(.36,2.1,.36),tan,CFrame.new(1.45,.1,-.3)*CFrame.Angles(0,0,-.3))
-- Set model pivots explicitly to the same origin for visual-only spin.
classic.WorldPivot=CFrame.new()
mascot.WorldPivot=CFrame.new()
local angle=0

local function auth()
    if keybox.Text~="SNIPER2026" then status.Text="Invalid key"; return end
    unlocked=true;login.Visible=false;main.Visible=true;selectTab("Aim")
end
connect(unlock.Activated,auth)
connect(keybox.FocusLost,function(enter) if enter then auth() end end)
connect(Input.InputBegan,function(i,processed)
    local code=i.KeyCode
    if pending then
        local id=pending
        if code==Enum.KeyCode.Escape or code==Enum.KeyCode.RightShift then cancelBind();return end
        if Input:GetFocusedTextBox() then cancelBind();return end
        if code==Enum.KeyCode.Delete or code==Enum.KeyCode.Backspace then
            if id=="AimKey" then S.AimKey=Enum.UserInputType.MouseButton2 else bindings[id]=nil end
            cancelBind();return
        end
        local capture
        if i.UserInputType==Enum.UserInputType.Keyboard and code~=Enum.KeyCode.Unknown then capture=code
        elseif id=="AimKey" and not processed and (i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.MouseButton2 or i.UserInputType==Enum.UserInputType.MouseButton3) then capture=i.UserInputType end
        if capture then if id=="AimKey" then S.AimKey=capture else bindings[id]=capture end;cancelBind() end
        return
    end
    if code==Enum.KeyCode.RightShift and not processed then cancelBind();setOpen(not win.Visible);return end
    if not unlocked or Input:GetFocusedTextBox() then return end
    if i.UserInputType==Enum.UserInputType.MouseButton1 then shoot(); return end
    if processed then return end
    if i.UserInputType==Enum.UserInputType.Keyboard then
        for id,k in pairs(bindings) do if k==code and controls[id] then controls[id]() end end
    end
end)
connect(Input.WindowFocusReleased,function() cancelBind();drag=nil;if sliding then sliding.page.ScrollingEnabled=true;sliding=nil end end)

connect(Run.RenderStepped,function(dt)
    resize()
    if not unlocked or not win.Visible then return end
    preview.Visible=pages.Misc.Visible
    surface.Visible=not preview.Visible
    if preview.Visible then
        if S.Sahur then classic.Parent=hiddenModels; mascot.Parent=previewWorld
        else mascot.Parent=hiddenModels; classic.Parent=previewWorld end
        local selected=S.Sahur and mascot or classic
        if S.Spin then angle=(angle+math.rad(S.Speed)*dt)%(math.pi*2) else angle=0 end
        selected:PivotTo(CFrame.Angles(0,angle,0))
        local distance=S.Zoom
        camera.CFrame=CFrame.lookAt(S.Third and Vector3.new(distance*.65,2.6,distance) or Vector3.new(0,1,-distance),Vector3.new(0,.5,0))
        return
    end
    elapsed+=dt
    local size=surface.AbsoluteSize
    if size.X<=0 or size.Y<=0 then return end
    local mouse=onStage() or pointer
    local best=nil
    local bestDist=S.FOV
    for i,t in ipairs(targets) do
        if not t.active and elapsed>=(t.respawn or 0) then t.active=true end
        t.x=.12+((i*.177+elapsed*(.025+i*.004))%.72)
        t.y=.23+.47*(.5+.5*math.sin(elapsed*.65+i*1.27))
        t.visible=not(t.x>=.37 and t.x<=.5 and t.y>=.2 and t.y<=.8)
        local show=t.active and (S.ShowTeam or not t.friendly)
        t.g.Visible=show
        t.g.Position=UDim2.fromScale(t.x,t.y)
        local col=S.Visibility and (t.visible and S.Visible or S.Hidden) or S.Color
        if t.friendly then col=Color3.fromRGB(91,161,250) end
        for _,p in ipairs(t.parts) do p.BackgroundColor3=S.Chams and col or Color3.fromRGB(190,195,205) end
        t.box.Visible=show and S.Box;t.stroke.Color=col
        t.skeleton.Visible=show and S.Skeleton
        for _,b in ipairs(t.bones) do b.BackgroundColor3=col end
        local delta=Vector2.new(t.x-.5,t.y-.5)
        t.dot.Visible=show and S.Radar and delta.Magnitude<=S.RadarRange/100*.7
        t.dot.Position=UDim2.fromScale(.5+delta.X/(S.RadarRange/100)*.8,.5+delta.Y/(S.RadarRange/100)*.8)
        t.dot.BackgroundColor3=col
        local point=targetPoint(t)
        local d=point-mouse
        local dist=Vector2.new(d.X*size.X,d.Y*size.Y).Magnitude/scaler.Scale
        if t.active and (not S.Team or not t.friendly) and (not S.Wall or t.visible) and dist<bestDist then best=point;bestDist=dist end
    end
    radar.Visible=S.Radar
    if S.Assist and held() and best and not pending and not sliding then
        local alpha=1-(1-S.Smooth)^(dt*60)
        pointer=pointer:Lerp(best,alpha)
    else pointer=mouse end
    reticle.Position=UDim2.fromScale(pointer.X,pointer.Y)
    radius.Visible=S.ShowFOV
    radius.Position=UDim2.fromScale(mouse.X,mouse.Y)
    radius.Size=UDim2.fromOffset(S.FOV*2,S.FOV*2)
    radiusStroke.Color=S.FOVColor
end)
gui.Destroying:Connect(function() for _,connection in ipairs(conns) do connection:Disconnect() end end)
