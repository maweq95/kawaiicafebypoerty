--[[ kawaii aura: item aura + fling ]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local LP = Players.LocalPlayer

local LIFT_HEIGHT = 500   -- на сколько студов поднять вещи НАД ТОБОЙ перед fling
local LIFT_TIME   = 0.9   -- сколько летим вверх
local HOLD_TIME   = 1.0   -- сколько висим перед fling

local FLING_SPEED    = 2     -- множитель скорости fling
local FLING_STANDOFF = 1.1   -- отступ орбиты от цели (x радиус), чтобы не липло к телу
local FLING_MIN_DIST = 6     -- минимальный отступ в студах

local function notify(t)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "kawaii aura", Text = t, Duration = 2,
        })
    end)
end

local function mk(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end

local function font(fam, weight)
    return Font.new("rbxasset://fonts/families/" .. fam .. ".json", weight or Enum.FontWeight.Bold, Enum.FontStyle.Normal)
end

local old = CoreGui:FindFirstChild("KAWAII_AURA")
if old then old:Destroy() end

local screengui = mk("ScreenGui", {Name = "KAWAII_AURA"}, CoreGui)

local frame = mk("ImageLabel", {
    BorderSizePixel = 0,
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    Image = "rbxassetid://94981088555754",
    Size = UDim2.new(0, 370, 0, 275),
    Position = UDim2.new(0.35, 0, 0.30, 0),
    ZIndex = 2,
}, screengui)
mk("UICorner", {CornerRadius = UDim.new(0, 4)}, frame)

local title = mk("TextLabel", {
    Text = "kawaii AURA !!", Name = "title1",
    TextWrapped = true, TextStrokeTransparency = 0.73, BorderSizePixel = 0, TextScaled = true,
    BackgroundColor3 = Color3.fromRGB(0, 151, 255), TextColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.3, Size = UDim2.new(0, 369, 0, 35),
    Position = UDim2.new(0, 0, 0, 0), FontFace = font("SourceSansPro"), ZIndex = 3,
}, frame)
mk("UICorner", {CornerRadius = UDim.new(0, 4)}, title)

local function box(x, name)
    local b = mk("TextBox", {
        Name = name, Text = "", PlaceholderText = "", PlaceholderColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0, TextWrapped = true, TextScaled = true, ClearTextOnFocus = false,
        BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.2,
        TextColor3 = Color3.fromRGB(255, 255, 255), TextTransparency = 0,
        FontFace = font("ComicNeueAngular"), Size = UDim2.new(0.32254, -20, 0, 52),
        Position = UDim2.new(0, x, 0, 42), ZIndex = 3,
    }, frame)
    mk("UICorner", {CornerRadius = UDim.new(0, 2)}, b)
    return b
end

local amountbox = box(11, "amountbox")
local radiusbox = box(135, "radiusbox")
local timebox = box(259, "timebox")

local function desc(text, x)
    return mk("TextLabel", {
        Text = text, TextWrapped = true, BorderSizePixel = 0,
        BackgroundColor3 = Color3.fromRGB(140, 140, 255), TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 14, FontFace = font("SourceSansPro", Enum.FontWeight.Regular),
        Size = UDim2.new(0, 96, 0, 48), Position = UDim2.new(0, x, 0, 98), ZIndex = 3,
    }, frame)
end
desc("Enter the number of points around your head for the parts to move to.", 14)
desc("how far (in studs) you want the points to be from you.", 135)
desc("how long (in seconds) you want the aura to last for.", 259)

local initiate = mk("TextButton", {
    Name = "DOIT", Text = "INITIATE!", TextWrapped = true, BorderSizePixel = 0, TextScaled = true,
    TextColor3 = Color3.fromRGB(255, 252, 240), BackgroundColor3 = Color3.fromRGB(255, 232, 204),
    BackgroundTransparency = 0.2, FontFace = font("PermanentMarker"),
    Size = UDim2.new(0, 348, 0, 32), Position = UDim2.new(0, 11, 0, 152), ZIndex = 4,
}, frame)
mk("UICorner", {CornerRadius = UDim.new(0, 2)}, initiate)

local status = mk("TextLabel", {
    Name = "status", Text = "idle", TextScaled = true, BorderSizePixel = 0, TextWrapped = true,
    BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.45,
    TextColor3 = Color3.fromRGB(255, 255, 255), FontFace = font("SourceSansPro", Enum.FontWeight.Regular),
    Size = UDim2.new(0, 348, 0, 18), Position = UDim2.new(0, 11, 0, 188), ZIndex = 3,
}, frame)
mk("UICorner", {CornerRadius = UDim.new(0, 2)}, status)

local choicebtn = mk("TextButton", {
    Name = "choise", Text = "CHOISE", TextScaled = true, BorderSizePixel = 0,
    BackgroundColor3 = Color3.fromRGB(255, 140, 150), BackgroundTransparency = 0.2,
    TextColor3 = Color3.fromRGB(0, 0, 0), FontFace = font("SourceSansPro"),
    Size = UDim2.new(0, 120, 0, 30), Position = UDim2.new(0, 11, 0, 212), ZIndex = 4,
}, frame)
mk("UICorner", {CornerRadius = UDim.new(0, 2)}, choicebtn)

local namebox = mk("TextBox", {
    Name = "namebox", Text = "", PlaceholderText = "nick (il = ilductal)", ClearTextOnFocus = false,
    PlaceholderColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0, TextScaled = true,
    BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.2,
    TextColor3 = Color3.fromRGB(255, 255, 255), FontFace = font("ComicNeueAngular"),
    Size = UDim2.new(0, 222, 0, 30), Position = UDim2.new(0, 137, 0, 212), ZIndex = 4,
}, frame)
mk("UICorner", {CornerRadius = UDim.new(0, 2)}, namebox)

local bg = mk("TextButton", {
    Name = "bg", Text = "look at FIRE bg !", TextScaled = true, BorderSizePixel = 0,
    BackgroundColor3 = Color3.fromRGB(255, 140, 150), BackgroundTransparency = 0.3,
    TextColor3 = Color3.fromRGB(0, 0, 0), FontFace = font("SourceSansPro"),
    Size = UDim2.new(0, 83, 0, 19), Position = UDim2.new(0, 11, 0, 248), ZIndex = 4,
}, frame)
mk("UICorner", {CornerRadius = UDim.new(0, 2)}, bg)

local togglesettings = mk("ImageButton", {
    Name = "extrasettings", BorderSizePixel = 0, Image = "rbxassetid://14134158045",
    BackgroundTransparency = 1, Size = UDim2.new(0, 35, 0, 35),
    Position = UDim2.new(0, 323, 0, 210), ZIndex = 4,
}, frame)

local dropdown = mk("Frame", {
    Name = "dropdown", Visible = false, BorderSizePixel = 0,
    BackgroundColor3 = Color3.fromRGB(20, 20, 20), BackgroundTransparency = 0.15,
    Size = UDim2.new(0, 130, 0, 162), Position = UDim2.new(0, 11, 0, 46), ZIndex = 20,
}, frame)
mk("UICorner", {CornerRadius = UDim.new(0, 3)}, dropdown)

local ITEMS = {
    {label = "Micro H.I.D", keys = {"microhid", "micro", "hid"}},
    {label = "Rat Poison", keys = {"ratpoison", "rat"}},
    {label = "Meat Helm", keys = {"meathelm", "meat", "helm"}},
    {label = "FAKE_frjuan_dollar", keys = {"fakefrjuan", "frjuan"}},
}

local selectedItem = nil

local function norm(s)
    return (s:lower():gsub("[%s%.%-%_'%(%)]", ""))
end

local function inAnyChar(part)
    for _, p in ipairs(Players:GetPlayers()) do
        local c = p.Character
        if c and part:IsDescendantOf(c) then return true end
    end
    return false
end

local function itemRoot(part, item)
    local best = nil
    local node = part
    for _ = 1, 5 do
        if not node or node == workspace then break end
        local n = norm(node.Name)
        local hit = false
        for _, key in ipairs(item.keys) do
            if n:find(key, 1, true) then
                hit = true
                break
            end
        end
        if hit then best = node end
        node = node.Parent
    end
    return best
end

local function closeDropdown()
    dropdown.Visible = false
end

local function pick(item)
    selectedItem = item
    choicebtn.Text = item and item.label or "CHOISE"
    closeDropdown()
    status.Text = item and ("selected: " .. item.label) or "reset: pulls everything"
end

for i, item in ipairs(ITEMS) do
    local b = mk("TextButton", {
        Name = "opt" .. i, Text = item.label, TextScaled = true, BorderSizePixel = 0,
        BackgroundColor3 = Color3.fromRGB(0, 151, 255), BackgroundTransparency = 0.35,
        TextColor3 = Color3.fromRGB(255, 255, 255), FontFace = font("SourceSansPro"),
        Size = UDim2.new(1, -8, 0, 24), Position = UDim2.new(0, 4, 0, 4 + (i - 1) * 26), ZIndex = 21,
    }, dropdown)
    mk("UICorner", {CornerRadius = UDim.new(0, 2)}, b)
    b.MouseButton1Click:Connect(function() pick(item) end)
end

local resetbtn = mk("TextButton", {
    Name = "reset", Text = "ALL", TextScaled = true, BorderSizePixel = 0,
    BackgroundColor3 = Color3.fromRGB(140, 140, 255), BackgroundTransparency = 0.35,
    TextColor3 = Color3.fromRGB(255, 255, 255), FontFace = font("SourceSansPro"),
    Size = UDim2.new(1, -8, 0, 24), Position = UDim2.new(0, 4, 0, 4 + #ITEMS * 26), ZIndex = 21,
}, dropdown)
mk("UICorner", {CornerRadius = UDim.new(0, 2)}, resetbtn)
resetbtn.MouseButton1Click:Connect(function() pick(nil) end)

choicebtn.MouseButton1Click:Connect(function()
    dropdown.Visible = not dropdown.Visible
end)

local dragging, dragInput, dragStart, startPos
frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
frame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UIS.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local d = input.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)

local function toggleVisibility()
    closeDropdown()
    for _, child in ipairs(frame:GetChildren()) do
        if child ~= bg and (child:IsA("TextBox") or child:IsA("TextButton") or child:IsA("TextLabel")) then
            child.Visible = not child.Visible
        end
    end
end
bg.MouseButton1Click:Connect(toggleVisibility)

local extraframe = mk("Frame", {
    Name = "extrasettings", Visible = false, BorderSizePixel = 0,
    BackgroundColor3 = Color3.fromRGB(30, 131, 255), BackgroundTransparency = 0.5,
    Size = UDim2.new(0, 190, 0, 297), Position = UDim2.new(0.43, 0, 0.33, 0), ZIndex = 5,
}, screengui)
mk("UICorner", {CornerRadius = UDim.new(0, 4)}, extraframe)

local demopic = mk("ImageLabel", {
    Name = "image", BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    Image = "rbxasset://textures/ui/GuiImagePlaceholder.png",
    Size = UDim2.new(0, 100, 0, 100), Position = UDim2.new(0.23, 0, 0.23, 0),
}, extraframe)

local title2 = mk("TextLabel", {
    Text = "kawaii AURA !! - advanced settings", TextWrapped = true, TextScaled = true,
    BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(0, 151, 255), BackgroundTransparency = 0.3,
    TextColor3 = Color3.fromRGB(255, 255, 255), FontFace = font("SourceSansPro"),
    Size = UDim2.new(0, 189, 0, 50), Position = UDim2.new(0, 0, 0, 0),
}, extraframe)
mk("UICorner", {CornerRadius = UDim.new(0, 4)}, title2)

local xz, xy, yz = true, false, false

local function axisBtn(text, x, y, on)
    return mk("TextButton", {
        Text = text, TextScaled = true, BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        TextColor3 = on and Color3.fromRGB(102, 187, 106) or Color3.fromRGB(189, 189, 189),
        FontFace = font("SourceSansPro"), Size = UDim2.new(0, 59, 0, 36), Position = UDim2.new(0, x, 0, y),
    }, extraframe)
end

local xzt = axisBtn("XZ", 21, 186, true)
local xyt = axisBtn("XY", 109, 186, false)
local yzt = axisBtn("YZ", 21, 238, false)

local function flip(btn, get, set)
    btn.MouseButton1Click:Connect(function()
        set(not get())
        btn.TextColor3 = get() and Color3.fromRGB(102, 187, 106) or Color3.fromRGB(189, 189, 189)
    end)
end
flip(xzt, function() return xz end, function(v) xz = v end)
flip(xyt, function() return xy end, function(v) xy = v end)
flip(yzt, function() return yz end, function(v) yz = v end)

local pics = {
    none = "70393715716527", xz = "119250750365515", xy = "90966956806252", yz = "87948807349463",
    xzxy = "103202290679412", xzyz = "139263460431222", xyyz = "72795101243039", all = "135125329747026",
}

coroutine.wrap(function()
    while task.wait(0.2) do
        local id = pics.none
        if xz and xy and yz then
            id = pics.all
        elseif xz and xy then
            id = pics.xzxy
        elseif xz and yz then
            id = pics.xzyz
        elseif xy and yz then
            id = pics.xyyz
        elseif xz then
            id = pics.xz
        elseif xy then
            id = pics.xy
        elseif yz then
            id = pics.yz
        end
        demopic.Image = "http://www.roblox.com/asset/?id=" .. id
    end
end)()

do
    local d2, di2, ds2, sp2
    extraframe.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            d2 = true
            ds2 = input.Position
            sp2 = extraframe.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then d2 = false end
            end)
        end
    end)
    extraframe.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            di2 = input
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if input == di2 and d2 then
            local d = input.Position - ds2
            extraframe.Position = UDim2.new(sp2.X.Scale, sp2.X.Offset + d.X, sp2.Y.Scale, sp2.Y.Offset + d.Y)
        end
    end)
end

togglesettings.MouseButton1Click:Connect(function()
    extraframe.Visible = not extraframe.Visible
end)

local function matchesItem(part)
    if not selectedItem then return true end
    return itemRoot(part, selectedItem) ~= nil
end

local function findPlayer(q)
    q = q:lower():gsub("^%s+", ""):gsub("%s+$", "")
    if q == "" then return nil end
    local exact, partial
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local n = p.Name:lower()
            local dn = p.DisplayName:lower()
            if n == q or dn == q then
                exact = p
            elseif not partial and (n:sub(1, #q) == q or dn:sub(1, #q) == q or n:find(q, 1, true) or dn:find(q, 1, true)) then
                partial = p
            end
        end
    end
    return exact or partial
end

local function playerFromPart(part)
    if not part then return nil end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character and part:IsDescendantOf(p.Character) then return p end
    end
    return nil
end

local function circlePositions(center, r, count, plane)
    local out = {}
    for i = 1, count do
        local a = math.rad((360 / count) * i)
        local u = math.cos(a) * r
        local v = math.sin(a) * r
        if plane == "xz" then
            out[i] = center + Vector3.new(u, 0, v)
        elseif plane == "yz" then
            out[i] = center + Vector3.new(0, u, v)
        else
            out[i] = center + Vector3.new(u, v, 0)
        end
    end
    return out
end

local running = false

local function run(target)
    if running then return end
    local char = LP.Character
    local myHead = char and char:FindFirstChild("Head")
    if not myHead then notify("no character") return end

    local fling = target ~= nil
    local anchor = myHead
    local targetHum = nil
    local targetChar = nil

    if fling then
        local hrp = nil
        local t = 0
        while not hrp and t < 5 do
            local tc = target.Character
            hrp = tc and tc:FindFirstChild("HumanoidRootPart")
            if not hrp then task.wait(0.1) t = t + 0.1 end
        end
        if not hrp then notify(target.Name .. " has no character") return end
        anchor = hrp
        targetChar = target.Character
        targetHum = targetChar and targetChar:FindFirstChildOfClass("Humanoid")
    end

    local radius = tonumber(radiusbox.Text) or (fling and 6 or 10)
    local count = math.max(tonumber(amountbox.Text) or (fling and 16 or 12), 1)
    local duration = tonumber(timebox.Text) or (fling and 8 or 6)

    local parts = {}
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("BasePart") and not d.Anchored then
            local skip = false
            if fling then
                skip = inAnyChar(d)
            else
                skip = char ~= nil and d:IsDescendantOf(char)
            end
            if not skip and matchesItem(d) then
                table.insert(parts, d)
            end
        end
    end

    if #parts == 0 then
        status.Text = selectedItem and ("not found: " .. selectedItem.label) or "nothing to pull"
        return
    end

    status.Text = "kawaii aura activated " .. duration .. (fling and (" -> " .. target.Name) or "")

    running = true
    local movers = {}
    local oldCollide = {}

    for i, part in ipairs(parts) do
        for _, c in ipairs(part:GetChildren()) do
            if c:IsA("BodyPosition") or c:IsA("BodyGyro") then c:Destroy() end
        end
        oldCollide[part] = part.CanCollide
        part.CanCollide = fling
        local bp = Instance.new("BodyPosition")
        bp.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bp.P = fling and 320000 or 90000
        bp.D = fling and 5200 or 2600
        bp.Position = anchor.Position
        bp.Parent = part
        table.insert(movers, {
            bp = bp,
            phase = math.random() * math.pi * 2,
            dir = math.random(0, 1) == 0 and 1 or -1,
            r = radius * (0.6 + math.random() * 0.9),
            speed = 42 + math.random() * 45,
        })
    end

    if not fling then
        local pts = {}
        if xz then
            for _, p in ipairs(circlePositions(myHead.Position, radius, count, "xz")) do table.insert(pts, p) end
        end
        if yz then
            for _, p in ipairs(circlePositions(myHead.Position, radius, count, "yz")) do table.insert(pts, p) end
        end
        if xy then
            for _, p in ipairs(circlePositions(myHead.Position, radius, count, "xy")) do table.insert(pts, p) end
        end
        if #pts == 0 then
            pts = circlePositions(myHead.Position, radius, count, "xz")
        end
        for i = #pts, 2, -1 do
            local j = math.random(i)
            pts[i], pts[j] = pts[j], pts[i]
        end
        for i, m in ipairs(movers) do
            m.offset = pts[(i - 1) % #pts + 1] - myHead.Position
        end
    else
        for _, m in ipairs(movers) do
            local a = math.random() * math.pi * 2
            local rr = math.random() * 14
            m.lift = Vector3.new(math.cos(a) * rr, math.random() * 12, math.sin(a) * rr)
        end
    end

    local t0 = os.clock()
    local conn, diedConn, charConn
    local phase = fling and "lift" or "aura"
    local phaseStart = os.clock()
    local flingStart = nil

    local function cleanup()
        if conn then conn:Disconnect() end
        if diedConn then diedConn:Disconnect() end
        if charConn then charConn:Disconnect() end
        for _, m in ipairs(movers) do
            if m.bp and m.bp.Parent then m.bp:Destroy() end
        end
        for part, cc in pairs(oldCollide) do
            if part.Parent then part.CanCollide = cc end
        end
        running = false
        status.Text = fling and ("fling done -> " .. target.Name) or "aura done"
    end

    local function killAura(reason)
        cleanup()
        status.Text = reason
    end

    if fling then
        status.Text = "lifting " .. #parts .. " parts over me..."
        if targetHum then
            diedConn = targetHum.Died:Connect(function()
                killAura("target died, aura off -> " .. target.Name)
            end)
        end
        charConn = target.CharacterAdded:Connect(function()
            task.wait(1)
            killAura("target respawned, aura off -> " .. target.Name)
        end)
    end

    conn = RunService.Heartbeat:Connect(function()
        if not anchor.Parent then
            killAura(fling and "target gone, aura off" or "aura done")
            return
        end
        if fling then
            if targetHum and (targetHum.Health <= 0 or not targetHum.Parent) then
                killAura("target died, aura off -> " .. target.Name)
                return
            end
            if not targetChar or not targetChar.Parent then
                killAura("target gone, aura off")
                return
            end
        end

        if phase == "lift" or phase == "hold" then
            local liftBase = myHead.Position + Vector3.new(0, LIFT_HEIGHT, 0)
            for _, m in ipairs(movers) do
                m.bp.Position = liftBase + m.lift
            end
            local el = os.clock() - phaseStart
            if phase == "lift" and el >= LIFT_TIME then
                phase = "hold"
                phaseStart = os.clock()
                status.Text = "holding " .. HOLD_TIME .. "s over me..."
            elseif phase == "hold" and el >= HOLD_TIME then
                phase = "fling"
                flingStart = os.clock()
                status.Text = "fling -> " .. target.Name
                for _, m in ipairs(movers) do
                    m.phase = math.random() * math.pi * 2
                    m.dir = math.random(0, 1) == 0 and 1 or -1
                    m.r = math.max(radius * (FLING_STANDOFF + math.random() * 1.0), FLING_MIN_DIST)
                    m.speed = (42 + math.random() * 45) * FLING_SPEED
                end
            end
            return
        end

        local base = anchor.Position
        local now = os.clock() - (flingStart or t0)
        for _, m in ipairs(movers) do
            if m.offset then
                m.bp.Position = base + m.offset
            else
                local a = now * m.speed * m.dir + m.phase
                m.bp.Position = base + Vector3.new(math.cos(a) * m.r, math.sin(a * 1.7 + m.phase) * m.r * 0.55, math.sin(a) * m.r)
            end
        end
        if now >= duration then cleanup() end
    end)
end

initiate.MouseButton1Click:Connect(function()
    local name = namebox.Text:gsub("^%s+", ""):gsub("%s+$", "")
    if name ~= "" then
        local target = findPlayer(name)
        if not target then
            status.Text = "player not found: " .. name
            return
        end
        run(target)
    else
        run(nil)
    end
end)

-- M = вписать ник игрока под курсором в поле цели (fling не запускает)
local hoverParams = RaycastParams.new()
hoverParams.FilterType = Enum.RaycastFilterType.Exclude
hoverParams.IgnoreWater = true

UIS.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode ~= Enum.KeyCode.M then return end

    local cam = workspace.CurrentCamera
    if not cam then return end

    hoverParams.FilterDescendantsInstances = { LP.Character }

    local loc = UIS:GetMouseLocation()
    local ray = cam:ViewportPointToRay(loc.X, loc.Y)
    local hit = workspace:Raycast(ray.Origin, ray.Direction * 2000, hoverParams)
    local found = hit and playerFromPart(hit.Instance) or nil

    if found then
        namebox.Text = found.Name
        status.Text = "target: " .. found.Name
        namebox.BackgroundColor3 = Color3.fromRGB(0, 151, 255)
        task.delay(0.35, function()
            if namebox.BackgroundColor3 == Color3.fromRGB(0, 151, 255) then
                namebox.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            end
        end)
    else
        status.Text = "M: no player under cursor"
        namebox.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
        task.delay(0.35, function()
            if namebox.BackgroundColor3 == Color3.fromRGB(255, 60, 60) then
                namebox.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            end
        end)
    end
end)

coroutine.wrap(function()
    while task.wait() do
        LP.SimulationRadius = math.huge
    end
end)()

coroutine.wrap(function()
    while task.wait() do
        initiate.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
        for i = 0, 255, 10 do task.wait() initiate.BackgroundColor3 = Color3.fromRGB(255, i, 0) end
        for i = 255, 0, -10 do task.wait() initiate.BackgroundColor3 = Color3.fromRGB(i, 255, 0) end
        for i = 0, 255, 10 do task.wait() initiate.BackgroundColor3 = Color3.fromRGB(0, 255, i) end
        for i = 255, 0, -10 do task.wait() initiate.BackgroundColor3 = Color3.fromRGB(0, i, 255) end
        for i = 0, 255, 10 do task.wait() initiate.BackgroundColor3 = Color3.fromRGB(i, 0, 255) end
        for i = 255, 0, -10 do task.wait() initiate.BackgroundColor3 = Color3.fromRGB(255, 0, i) end
    end
end)()
