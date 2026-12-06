-- VoxelWars V1 | authorized Studio training utility
-- LocalScript: StarterPlayer > StarterPlayerScripts
-- Tag NPC models TrainingTarget with Studio's Tags property.
-- This is intentionally Studio-only; it does not target other players.
local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local Tags = game:GetService("CollectionService")
if not Run:IsStudio() then return end
local lp = Players.LocalPlayer
local pg = lp:WaitForChild("PlayerGui")
local old = pg:FindFirstChild("VoxelTrainingV1")
if old then old:Destroy() end
local S = {aim=false, fov=150, smooth=0.18, circle=false, wall=true, team=true,
    part="Head", key=Enum.UserInputType.MouseButton2, box=false, skeleton=false,
    chams=false, radar=false, friends=false, vis=true, range=180,
    color=Color3.fromRGB(180,125,255), visible=Color3.fromRGB(75,235,135),
    hidden=Color3.fromRGB(255,75,95)}
local bg=Color3.fromRGB(17,17,20)
local panel=Color3.fromRGB(29,29,34)
local accent=Color3.fromRGB(151,115,235)
local white=Color3.fromRGB(238,238,245)
local function new(class,parent,p)
    local o=Instance.new(class)
    for k,v in pairs(p or {}) do o[k]=v end
    o.Parent=parent
    return o
end
local gui=new("ScreenGui",pg,{Name="VoxelTrainingV1",ResetOnSpawn=false,IgnoreGuiInset=true})
local function frame(parent,x,y,w,h,color)
    return new("Frame",parent,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=color or panel,BorderSizePixel=0})
end
local function text(parent,x,y,w,h,value,button)
    return new(button and "TextButton" or "TextLabel",parent,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),Text=value,Font=Enum.Font.GothamMedium,TextSize=13,TextColor3=white,BackgroundColor3=panel,BackgroundTransparency=button and 0 or 1,BorderSizePixel=0})
end
local overlay=new("Frame",gui,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Active=false})
local circle=new("Frame",overlay,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),BackgroundTransparency=1,Visible=false})
new("UICorner",circle,{CornerRadius=UDim.new(1,0)})
new("UIStroke",circle,{Color=accent,Thickness=1})
local radar=frame(overlay,20,90,200,220,bg)
radar.Visible=false
text(radar,0,0,200,20,"RADAR / NPC TRAINING")
local radarMap=frame(radar,0,20,200,200,panel)
radarMap.ClipsDescendants=true
for i=1,3 do
    local r=frame(radarMap,100-i*30,100-i*30,i*60,i*60)
    r.BackgroundTransparency=1
    new("UICorner",r,{CornerRadius=UDim.new(1,0)})
    new("UIStroke",r,{Color=Color3.fromRGB(65,65,75),Thickness=1})
end
frame(radarMap,99,5,1,190,Color3.fromRGB(65,65,75))
frame(radarMap,5,99,190,1,Color3.fromRGB(65,65,75))
frame(radarMap,97,97,6,6,white)
local win=frame(gui,0,0,440,440,bg)
win.AnchorPoint=Vector2.new(.5,.5)
win.Position=UDim2.fromScale(.5,.5)
local header=text(win,0,0,440,38,"VOXELWARS V1   /   STUDIO TRAINING",true)
local dragging,start,origin
header.InputBegan:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 then dragging=true; start=i.Position; origin=win.Position end
end)
Input.InputChanged:Connect(function(i)
    if dragging and i.UserInputType==Enum.UserInputType.MouseMovement then
        local d=i.Position-start
        win.Position=UDim2.new(origin.X.Scale,origin.X.Offset+d.X,origin.Y.Scale,origin.Y.Offset+d.Y)
    end
end)
Input.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false end end)
local lock=frame(win,8,46,424,386,bg)
text(lock,12,65,400,30,"LOCAL TRAINING KEY")
local keybox=new("TextBox",lock,{Position=UDim2.fromOffset(72,110),Size=UDim2.fromOffset(280,36),BackgroundColor3=panel,TextColor3=white,PlaceholderText="Enter key",Text="",ClearTextOnFocus=false,Font=Enum.Font.Gotham,TextSize=14})
local unlock=text(lock,72,155,280,36,"UNLOCK",true)
local status=text(lock,12,200,400,30,"")
local open=false
local menu=frame(win,8,46,424,386,bg); menu.Visible=false
local pages,buttons={},{}
local function choose(name)
    for k,p in pairs(pages) do p.Visible=k==name; buttons[k].BackgroundColor3=k==name and accent or panel end
end
for i,n in ipairs({"Aim","Visuals","Settings"}) do
    local b=text(menu,(i-1)*142,0,140,32,n,true)
    buttons[n]=b
    pages[n]=frame(menu,0,40,424,346,bg)
    b.Activated:Connect(function() choose(n) end)
end
local function auth()
    if keybox.Text=="TRAINING2026" then open=true; lock.Visible=false; menu.Visible=true; choose("Aim") else status.Text="Invalid key" end
end
unlock.Activated:Connect(auth)
keybox.FocusLost:Connect(function(enter) if enter then auth() end end)
local function toggle(p,y,label,k)
    text(p,8,y,210,28,label)
    local b=text(p,270,y,145,28,"",true)
    local function refresh() b.Text=S[k] and "ON" or "OFF"; b.BackgroundColor3=S[k] and accent or panel end
    b.Activated:Connect(function() S[k]=not S[k]; refresh() end); refresh()
end
