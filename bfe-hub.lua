--[[═══════════════════════════════════════════════
    Bid For An Egg — Full System Hub
    แท็บ: Main / Eggs / Pets / Money / Tools
═══════════════════════════════════════════════]]--

if getgenv().BFE_Hub then pcall(function() getgenv().BFE_Hub:Destroy() end) end

local Players  = game:GetService("Players")
local UIS      = game:GetService("UserInputService")
local Tween    = game:GetService("TweenService")
local Http     = game:GetService("HttpService")
local lp       = Players.LocalPlayer
local pg       = lp:WaitForChild("PlayerGui")

local CFG = {
    -- ไข่
    eggList = {}, lock = true, autoBid = true, autoHatch = true, autoJoin = false,
    bidPct = 20, bidFixed = 0, maxBid = 5000, usePct = false,
    -- สัตว์
    autoSellDup = false, keepList = {}, keepCount = 1, keepRareOnly = true,
    rareNames = {}, minValue = 0,
    -- เงิน
    autoLuck = false, autoCollect = false, autoRebirth = false,
    sellSpam = false, spoof = false, spoofAmount = 99999999,
    -- remote
    bidRemote = "", hatchRemote = "", luckRemote = "",
    collectRemote = "", rebirthRemote = "", sellRemote = "", joinRemote = "",
    -- stats
    statBid = 0, statHatch = 0, statSold = 0,
}
getgenv().BFE = CFG

local function mk(c, p, par)
    local o = Instance.new(c)
    for k, v in pairs(p) do o[k] = v end
    o.Parent = par
    return o
end

local function click(btn)
    if not btn then return end
    pcall(function() btn:Activate() end)
    pcall(function() firesignal(btn.MouseButton1Click) end)
end

------------------------------------------------------------
-- GUI
------------------------------------------------------------
local gui = mk("ScreenGui", {Name="BFE_Hub", ResetOnSpawn=false, ZIndexBehavior=Enum.ZIndexBehavior.Sibling, DisplayOrder=99}, pg)
getgenv().BFE_Hub = gui

local main = mk("Frame", {
    Size=UDim2.new(0,300,0,470), Position=UDim2.new(0,20,0,80),
    BackgroundColor3=Color3.fromRGB(24,24,30), BorderSizePixel=0, Active=true,
}, gui)
mk("UICorner", {CornerRadius=UDim.new(0,10)}, main)
mk("UIStroke", {Color=Color3.fromRGB(70,70,90), Thickness=1}, main)

local bar = mk("Frame", {Size=UDim2.new(1,0,0,32), BackgroundColor3=Color3.fromRGB(36,36,46), BorderSizePixel=0}, main)
mk("UICorner", {CornerRadius=UDim.new(0,10)}, bar)
mk("TextLabel", {Size=UDim2.new(1,-34,1,0), BackgroundTransparency=1,
    Text="  🥚 BFE — FULL SYSTEM", TextColor3=Color3.fromRGB(255,255,255),
    Font=Enum.Font.GothamBold, TextSize=12, TextXAlignment=Enum.TextXAlignment.Left}, bar)
local xBtn = mk("TextButton", {Size=UDim2.new(0,32,0,32), Position=UDim2.new(1,-32,0,0),
    BackgroundTransparency=1, Text="✕", TextColor3=Color3.fromRGB(230,90,90),
    Font=Enum.Font.GothamBold, TextSize=14}, bar)
xBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

local drag, dStart, sPos
bar.InputBegan:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
        drag=true; dStart=i.Position; sPos=main.Position
    end
end)
bar.InputEnded:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag=false end
end)
UIS.InputChanged:Connect(function(i)
    if drag and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
        main.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset+(i.Position.X-dStart.X), sPos.Y.Scale, sPos.Y.Offset+(i.Position.Y-dStart.Y))
    end
end)

-- แถบแท็บ
local tabBar = mk("Frame", {Size=UDim2.new(1,-16,0,26), Position=UDim2.new(0,8,0,36),
    BackgroundTransparency=1}, main)
local tabs, tabBtns = {}, {}
local names = {"Main","Eggs","Pets","Money","Tools"}
for i, n in ipairs(names) do
    local b = mk("TextButton", {Size=UDim2.new(0.2,-2,1,0), Position=UDim2.new((i-1)*0.2, 0,0,0),
        BackgroundColor3=Color3.fromRGB(45,45,58), Text=n, TextColor3=Color3.fromRGB(210,210,225),
        Font=Enum.Font.GothamBold, TextSize=10, BorderSizePixel=0, AutoButtonColor=false}, tabBar)
    mk("UICorner", {CornerRadius=UDim.new(0,5)}, b)
    tabBtns[n] = b
end

local pageHost = mk("Frame", {Size=UDim2.new(1,-16,1,-72), Position=UDim2.new(0,8,0,66),
    BackgroundTransparency=1}, main)

local function newPage()
    local f = mk("ScrollingFrame", {Size=UDim2.new(1,0,1,0), BackgroundTransparency=1,
        BorderSizePixel=0, ScrollBarThickness=3, CanvasSize=UDim2.new(0,0,0,900),
        Visible=false}, pageHost)
    f.ChildAdded:Connect(function()
        task.wait(); f.CanvasSize = UDim2.new(0,0,0, f.UIListLayout and 0 or (f.AbsoluteCanvasSize.Y.Offset + 40))
    end)
    return f
end

for _, n in ipairs(names) do tabs[n] = newPage() end

local cur = "Main"
local function switch(n)
    cur = n
    for k, f in pairs(tabs) do f.Visible = (k == n) end
    for k, b in pairs(tabBtns) do
        b.BackgroundColor3 = (k == n) and Color3.fromRGB(55,110,190) or Color3.fromRGB(45,45,58)
    end
end
for k, b in pairs(tabBtns) do b.MouseButton1Click:Connect(function() switch(k) end) end

-- widget helpers
local function label(par, txt, col)
    mk("TextLabel", {Size=UDim2.new(1,0,0,17), BackgroundTransparency=1, Text=txt,
        TextColor3=col or Color3.fromRGB(145,145,160), Font=Enum.Font.Gotham, TextSize=11,
        TextXAlignment=Enum.TextXAlignment.Left}, par)
end
local function gap(par, h) mk("Frame", {Size=UDim2.new(1,0,0,h or 5), BackgroundTransparency=1}, par) end

local function box(par, ph, key, numeric, multi)
    local h = multi and 70 or 26
    local t = mk("TextBox", {Size=UDim2.new(1,0,0,h), BackgroundColor3=Color3.fromRGB(38,38,48),
        Text="", PlaceholderText=ph, PlaceholderColor3=Color3.fromRGB(105,105,120),
        TextColor3=Color3.fromRGB(235,235,245), Font=Enum.Font.Gotham, TextSize=11,
        ClearTextOnFocus=false, BorderSizePixel=0, MultiLine=multi or false,
        TextXAlignment=Enum.TextXAlignment.Left, TextYAlignment=Enum.TextYAlignment.Top}, par)
    mk("UICorner", {CornerRadius=UDim.new(0,6)}, t)
    mk("UIStroke", {Color=Color3.fromRGB(62,62,78), Thickness=1}, t)
    mk("UIPadding", {PaddingLeft=UDim.new(0,7), PaddingRight=UDim.new(0,7), PaddingTop=UDim.new(0,5)}, t)
    local function commit()
        if numeric then CFG[key] = tonumber(t.Text) or CFG[key]
        elseif multi then
            local out = {}
            for line in t.Text:gmatch("[^\n]+") do
                line = line:gsub("^%s+",""):gsub("%s+$","")
                if line ~= "" then out[#out+1] = line end
            end
            CFG[key] = out
        else CFG[key] = t.Text end
    end
    t.FocusLost:Connect(commit)
    t:GetPropertyChangedSignal("Text"):Connect(function() if multi then commit() end end)
    return t
end

local function toggle(par, text, key)
    local b = mk("TextButton", {Size=UDim2.new(1,0,0,27), BackgroundColor3=Color3.fromRGB(42,42,54),
        Text="  ○ "..text, TextColor3=Color3.fromRGB(212,212,228), Font=Enum.Font.Gotham,
        TextSize=11, TextXAlignment=Enum.TextXAlignment.Left, BorderSizePixel=0, AutoButtonColor=false}, par)
    mk("UICorner", {CornerRadius=UDim.new(0,6)}, b)
    local function paint()
        local on = CFG[key]
        b.BackgroundColor3 = on and Color3.fromRGB(40,130,80) or Color3.fromRGB(42,42,54)
        b.Text = (on and "  ● " or "  ○ ") .. text
    end
    paint()
    b.MouseButton1Click:Connect(function() CFG[key] = not CFG[key]; paint() end)
    b.Changed:Connect(function(p) if p == "BackgroundColor3" then end end)
    return b
end

local function button(par, txt, col, cb)
    local b = mk("TextButton", {Size=UDim2.new(1,0,0,26), BackgroundColor3=col or Color3.fromRGB(55,55,130),
        Text=txt, TextColor3=Color3.fromRGB(240,240,255), Font=Enum.Font.GothamBold,
        TextSize=11, BorderSizePixel=0}, par)
    mk("UICorner", {CornerRadius=UDim.new(0,6)}, b)
    b.MouseButton1Click:Connect(cb)
    return b
end

------------------------------------------------------------
-- Toast + log
------------------------------------------------------------
local logLines = {}
local function log(msg)
    table.insert(logLines, 1, os.date("%H:%M:%S ")..msg)
    if #logLines > 60 then table.remove(logLines) end
end
local function toast(msg, good)
    log(msg)
    local t = mk("TextLabel", {Size=UDim2.new(0,240,0,26), Position=UDim2.new(0.5,-120,0,-30),
        BackgroundColor3= good and Color3.fromRGB(35,120,70) or Color3.fromRGB(120,45,45),
        Text=msg, TextColor3=Color3.fromRGB(255,255,255), Font=Enum.Font.GothamBold,
        TextSize=11, BorderSizePixel=0, BackgroundTransparency=0.1}, main)
    mk("UICorner", {CornerRadius=UDim.new(0,6)}, t)
    Tween:Create(t, TweenInfo.new(0.25), {Position=UDim2.new(0.5,-120,0,8)}):Play()
    task.delay(2.5, function()
        Tween:Create(t, TweenInfo.new(0.3), {BackgroundTransparency=1, TextTransparency=1}):Play()
        task.wait(0.35); t:Destroy()
    end)
end

------------------------------------------------------------
-- หน้า MAIN
------------------------------------------------------------
local pMain = tabs.Main
label(pMain, "สถานะระบบ")
local statLbl = mk("TextLabel", {Size=UDim2.new(1,0,0,40), BackgroundColor3=Color3.fromRGB(32,32,42),
    Text="", TextColor3=Color3.fromRGB(180,230,190), Font=Enum.Font.Code, TextSize=11,
    TextXAlignment=Enum.TextXAlignment.Left, BorderSizePixel=0}, pMain)
mk("UICorner", {CornerRadius=UDim.new(0,6)}, statLbl)
mk("UIPadding", {PaddingLeft=UDim.new(0,8), PaddingTop=UDim.new(0,4)}, statLbl)
gap(pMain, 8)
label(pMain, "การทำงาน")
toggle(pMain, "ล็อคไข่ (สลับชื่อทุกการยิง)", "lock")
toggle(pMain, "สไนเปอร์บิดอัตโนมัติ", "autoBid")
toggle(pMain, "ฟักอัตโนมัติ", "autoHatch")
toggle(pMain, "เข้าห้องอัตโนมัติ", "autoJoin")
gap(pMain, 8)
label(pMain, "งบประมาณบิด")
toggle(pMain, "ใช้ % ของเงินที่มี", "usePct")
box(pMain, "% ของเงิน (เช่น 20)", "bidPct", true)
box(pMain, "ยอดบิดคงที่ (ถ้าไม่ใช้ %)", "bidFixed", true)
box(pMain, "เพดานบิดสูงสุด", "maxBid", true)
gap(pMain, 8)
button(pMain, "เริ่มทำงานทั้งหมด", Color3.fromRGB(40,140,85), function()
    CFG.lock=true; CFG.autoBid=true; CFG.autoHatch=true
    toast("เปิดระบบหลักทั้งหมด", true)
end)
gap(pMain, 4)
button(pMain, "หยุดทั้งหมด", Color3.fromRGB(150,50,50), function()
    for k in pairs(CFG) do if type(CFG[k]) == "boolean" then CFG[k] = false end end
    toast("หยุดระบบทั้งหมด")
end)

------------------------------------------------------------
-- หน้า EGGS
------------------------------------------------------------
local pEgg = tabs.Eggs
label(pEgg, "คิวไข่เป้าหมาย (บรรทัดละ 1 ตัว / บนสุด = สำคัญสุด)")
box(pEgg, "Dragon Egg\nUnicorn Egg\n...", "eggList", false, true)
gap(pEgg, 6)
label(pEgg, "สัตว์หายาก — จะไม่ถูกขาย (บรรทัดละชื่อ)")
box(pEgg, "ใส่ชื่อสัตว์ที่ต้องการเก็บ", "rareNames", false, true)
gap(pEgg, 6)
button(pEgg, "บันทึกชื่อไข่/สัตว์ที่เห็นใน UI", Color3.fromRGB(55,55,130), function()
    local seen = {}
    for _, v in ipairs(pg:GetDescendants()) do
        if v:IsA("TextLabel") and v.Text ~= "" and #v.Text < 24 then
            if not seen[v.Text] then seen[v.Text] = true; print("[UI]", v.Text) end
        end
    end
    toast("พิมพ์รายการที่เห็นลง F9", true)
end)
gap(pEgg, 4)
button(pEgg, "คัดลอกสัตว์ในกระเป๋าไปยังรายการเก็บ", Color3.fromRGB(55,55,130), function()
    local names = {}
    for _, p in ipairs(scanPets()) do names[p.name] = true end
    local out = {}
    for n in pairs(names) do out[#out+1] = n end
    table.sort(out)
    CFG.keepList = out
    toast("เก็บไว้ "..#out.." ชนิด", true)
end)

------------------------------------------------------------
-- หน้า PETS
------------------------------------------------------------
local pPet = tabs.Pets
label(pPet, "การขายสัตว์")
toggle(pPet, "ขายตัวซ้ำอัตโนมัติ", "autoSellDup")
toggle(pPet, "เก็บสัตว์หายากไว้ (ตามรายการในแท็บ Eggs)", "keepRareOnly")
box(pPet, "เก็บชื่อละกี่ตัว", "keepCount", true)
gap(pPet, 8)
label(pPet, "รายชื่อสัตว์ที่กระเป๋าตอนนี้")
local petList = mk("Frame", {Size=UDim2.new(1,0,0,220), BackgroundColor3=Color3.fromRGB(30,30,40),
    BorderSizePixel=0}, pPet)
mk("UICorner", {CornerRadius=UDim.new(0,6)}, petList)
mk("UIPadding", {PaddingAll=UDim.new(0,6)}, petList)
mk("UIListLayout", {Padding=UDim.new(0,2), SortOrder=Enum.SortOrder.LayoutOrder}, petList)
gap(pPet, 6)
button(pPet, "รีเฟรชรายการสัตว์", Color3.fromRGB(55,55,130), function() renderPets() end)

------------------------------------------------------------
-- หน้า MONEY
------------------------------------------------------------
local pMon = tabs.Money
label(pMon, "รายได้")
toggle(pMon, "เก็บเงินอัตโนมัติ", "autoCollect")
toggle(pMon, "รีเบิร์ธอัตโนมัติ", "autoRebirth")
toggle(pMon, "อัปเกรด Luck อัตโนมัติ", "autoLuck")
gap(pMon, 8)
label(pMon, "ตัวเลขบนจอ")
toggle(pMon, "หลอกตัวเลขเงิน", "spoof")
box(pMon, "ยอดหลอก", "spoofAmount", true)
gap(pMon, 8)
label(pMon, "สแปมยิงขาย (จำนวนมหาศาล)")
toggle(pMon, "เปิดสแปมขาย", "sellSpam")
gap(pMon, 8)
label(pMon, "ยอดเงินที่อ่านได้ตอนนี้")
local cashLbl = mk("TextLabel", {Size=UDim2.new(1,0,0,26), BackgroundColor3=Color3.fromRGB(32,32,42),
    Text="$0", TextColor3=Color3.fromRGB(190,235,200), Font=Enum.Font.Code, TextSize=13,
    BorderSizePixel=0}, pMon)
mk("UICorner", {CornerRadius=UDim.new(0,6)}, cashLbl)

------------------------------------------------------------
-- หน้า TOOLS
------------------------------------------------------------
local pTool = tabs.Tools
label(pTool, "Remote (เว้นว่าง = หาอัตโนมัติ)")
box(pTool, "BidRemote", "bidRemote"); gap(pTool,3)
box(pTool, "HatchRemote", "hatchRemote"); gap(pTool,3)
box(pTool, "LuckRemote", "luckRemote"); gap(pTool,3)
box(pTool, "CollectRemote", "collectRemote"); gap(pTool,3)
box(pTool, "RebirthRemote", "rebirthRemote"); gap(pTool,3)
box(pTool, "SellRemote", "sellRemote"); gap(pTool,3)
box(pTool, "JoinRemote", "joinRemote")
gap(pTool, 8)
button(pTool, "สแกน Remote ทั้งหมด", Color3.fromRGB(55,55,130), function()
    for _, v in ipairs(pg:GetDescendants()) do
        if v:IsA("RemoteEvent") then print("[REMOTE]", v:GetFullName()) end
    end
    toast("สแกนเสร็จ — ดู F9", true)
end)
gap(pTool, 4)
button(pTool, "บันทึกคอนฟิก", Color3.fromRGB(40,140,85), function()
    pcall(function()
        writefile("BFE_Config.json", Http:JSONEncode(CFG))
        toast("บันทึกแล้ว", true)
    end)
end)
gap(pTool, 4)
button(pTool, "โหลดคอนฟิก", Color3.fromRGB(40,140,85), function()
    pcall(function()
        local d = Http:JSONDecode(readfile("BFE_Config.json"))
        for k, v in pairs(d) do if CFG[k] ~= nil then CFG[k] = v end end
        toast("โหลดคอนฟิกแล้ว", true)
    end)
end)
gap(pTool, 8)
label(pTool, "คอนโซล")
local console = mk("TextLabel", {Size=UDim2.new(1,0,0,140), BackgroundColor3=Color3.fromRGB(22,22,30),
    Text="", TextColor3=Color3.fromRGB(160,200,175), Font=Enum.Font.Code, TextSize=10,
    TextXAlignment=Enum.TextXAlignment.Left, TextYAlignment=Enum.TextYAlignment.Top,
    TextWrapped=true, BorderSizePixel=0}, pTool)
mk("UIPadding", {PaddingAll=UDim.new(0,6)}, console)

------------------------------------------------------------
-- ระบบอ่านค่า
------------------------------------------------------------
local function findRemote(kw)
    for _, v in ipairs(pg:GetDescendants()) do
        if v:IsA("RemoteEvent") and v.Name:lower():find(kw) then return v end
    end
end
local function R(key, kw)
    if CFG[key] ~= "" then
        for _, v in ipairs(pg:GetDescendants()) do
            if v:IsA("RemoteEvent") and v.Name == CFG[key] then return v end
        end
    end
    return findRemote(kw)
end

local function getCash()
    for _, v in ipairs(pg:GetDescendants()) do
        if v:IsA("TextLabel") and (v.Name:lower():find("cash") or v.Name:lower():find("money") or v.Name:lower():find("coin")) then
            local n = tonumber((v.Text:gsub("[^%d%.]", "")))
            if n then return n end
        end
    end
    return 0
end

-- อ่านสัตว์จาก UI: หา card ที่มี TextLabel ชื่อสัตว์ + ปุ่ม Sell
function scanPets()
    local out = {}
    for _, v in ipairs(pg:GetDescendants()) do
        if v:IsA("TextLabel") and v.Text ~= "" and #v.Text < 26 and v.Parent then
            local card = v.Parent
            local sell
            for _, c in ipairs(card:GetDescendants()) do
                if c:IsA("TextButton") and (c.Name:lower():find("sell") or c.Text:lower():find("sell")) then
                    sell = c; break
                end
            end
            if sell then out[#out+1] = {name=v.Text, sell=sell} end
        end
    end
    return out
end

local function renderPets()
    for _, c in ipairs(petList:GetChildren()) do
        if not c:IsA("UIListLayout") then c:Destroy() end
    end
    local list = scanPets()
    local counts = {}
    for _, p in ipairs(list) do counts[p.name] = (counts[p.name] or 0) + 1 end
    local i = 0
    for name, cnt in pairs(counts) do
        i = i + 1
        local row = mk("TextLabel", {Size=UDim2.new(1,0,0,16), BackgroundTransparency=1,
            Text=("  %s  x%d"):format(name, cnt), TextColor3=Color3.fromRGB(200,220,235),
            Font=Enum.Font.Code, TextSize=10, TextXAlignment=Enum.TextXAlignment.Left,
            LayoutOrder=i}, petList)
        local keep = false
        for _, k in ipairs(CFG.keepList) do if k == name then keep = true break end end
        if keep then row.TextColor3 = Color3.fromRGB(140,235,170) end
    end
end

------------------------------------------------------------
-- Hook ล็อคไข่
------------------------------------------------------------
local oldNC
oldNC = hookmetamethod(game, "__namecall", function(self, ...)
    if getnamecallmethod() == "FireServer" and CFG.lock and typeof(self) == "Instance"
       and self:IsA("RemoteEvent") and #CFG.eggList > 0 then
        local a = table.pack(...)
        for i = 1, a.n do
            local v = a[i]
            if type(v) == "string" and v:lower():find("egg") then
                local keep = false
                for _, t in ipairs(CFG.eggList) do if t == v then keep = true break end end
                if not keep then a[i] = CFG.eggList[1] end
                break
            end
        end
        return oldNC(self, table.unpack(a, 1, a.n))
    end
    return oldNC(self, ...)
end)

------------------------------------------------------------
-- ลูป
------------------------------------------------------------
local function loop(dt, fn)
    task.spawn(function() while task.wait(dt) do pcall(fn) end end)
end

local lastBid, lastJoin = 0, 0

-- สไนเปอร์บิด (ไล่ตามลำดับคิว + เพดานงบ)
loop(0.1, function()
    if not CFG.autoBid or #CFG.eggList == 0 then return end
    local bidR = R("bidRemote", "bid")
    if not bidR then return end
    local cash = getCash()
    local amount = CFG.usePct and math.floor(cash * (CFG.bidPct/100)) or CFG.bidFixed
    if CFG.maxBid > 0 then amount = math.min(amount, CFG.maxBid) end
    if amount <= 0 then return end
    if not CFG.usePct and cash < amount then return end

    local visible = {}
    for _, v in ipairs(pg:GetDescendants()) do
        if v:IsA("TextLabel") then visible[v.Text] = true end
    end
    for _, egg in ipairs(CFG.eggList) do
        if visible[egg] and os.clock() - lastBid > 0.6 then
            lastBid = os.clock()
            bidR:FireServer(amount, egg)
            CFG.statBid = CFG.statBid + 1
            return
        end
    end
end)

-- ฟัก
loop(0.9, function()
    if not CFG.autoHatch or #CFG.eggList == 0 then return end
    local h = R("hatchRemote", "hatch")
    if not h then return end
    for _, egg in ipairs(CFG.eggList) do
        h:FireServer(egg)
    end
end)

-- เข้าห้อง
loop(0.6, function()
    if not CFG.autoJoin or os.clock() - lastJoin < 1 then return end
    local j = R("joinRemote", "join")
    if j then lastJoin = os.clock(); j:FireServer() return end
    for _, v in ipairs(pg:GetDescendants()) do
        if v:IsA("TextButton") and v.Text:lower():find("join") then
            lastJoin = os.clock(); click(v); return
        end
    end
end)

-- ขายตัวซ้ำ
local lastSell = 0
loop(0.5, function()
    if not CFG.autoSellDup or os.clock() - lastSell < 0.35 then return end
    local list = scanPets()
    if #list == 0 then return end
    local counts = {}
    for _, p in ipairs(list) do counts[p.name] = (counts[p.name] or 0) + 1 end
    local seen = {}
    for _, p in ipairs(list) do
        seen[p.name] = (seen[p.name] or 0) + 1
        local rare = false
        if CFG.keepRareOnly then
            for _, k in ipairs(CFG.rareNames) do if k == p.name then rare = true break end end
        end
        local cap = rare and math.huge or (tonumber(CFG.keepCount) or 1)
        if seen[p.name] > cap then
            lastSell = os.clock()
            click(p.sell)
            CFG.statSold = CFG.statSold + 1
            return
        end
    end
end)

-- Luck / เก็บเงิน / รีเบิร์ธ / สแปมขาย
loop(0.35, function() if CFG.autoLuck then local l = R("luckRemote","luck"); if l then l:FireServer() end end end)
loop(0.5,  function() if CFG.autoCollect then local c = R("collectRemote","collect") or R("collectRemote","cash"); if c then c:FireServer() end end end)
loop(2,    function() if CFG.autoRebirth then local r = R("rebirthRemote","rebirth"); if r then r:FireServer() end end end)
loop(0.4,  function() if CFG.sellSpam then local s = R("sellRemote","sell"); if s then s:FireServer(1e9) end end end)

-- หลอกเงิน + อัปเดตสถานะ
loop(0.15, function()
    local cash = getCash()
    cashLbl.Text = "$" .. tostring(cash)
    if CFG.spoof then
        for _, v in ipairs(pg:GetDescendants()) do
            if v:IsA("TextLabel") and (v.Name:lower():find("cash") or v.Name:lower():find("money") or v.Name:lower():find("coin")) then
                v.Text = "$" .. tostring(CFG.spoofAmount)
            end
        end
    end
    statLbl.Text = ("บิด: %d  ฟัก: %d  ขาย: %d\nไข่ในคิว: %d"):format(CFG.statBid, CFG.statHatch, CFG.statSold, #CFG.eggList)
    console.Text = table.concat(logLines, "\n")
end)

------------------------------------------------------------
-- เริ่มต้น
------------------------------------------------------------
switch("Main")
pcall(function()
    if isfile and isfile("BFE_Config.json") then
        local d = Http:JSONDecode(readfile("BFE_Config.json"))
        for k, v in pairs(d) do if CFG[k] ~= nil then CFG[k] = v end end
    end
end)
toast("โหลดระบบแล้ว — ใส่คิวไข่ในแท็บ Eggs", true)
print("[BFE] Full System พร้อมใช้งาน")