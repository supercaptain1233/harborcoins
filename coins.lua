--[[ Harbor Havoc coin panel - protected, getgenv safe ]]
-- same two buttons, same drag anywhere, same X to chip.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")

local VER = "1.3"
local TAG = "[harborcoins]"
local ERRS = 0
local STEP = "start"

-- never assume getgenv exists, and never let it throw
local function getEnv()
    local ok, env = pcall(function()
        if getgenv then return getgenv() end
        return nil
    end)
    if ok and type(env) == "table" then return env end
    return _G
end
local ENV = getEnv()

local function log(msg)
    pcall(function() print(TAG .. " [" .. STEP .. "] " .. tostring(msg)) end)
end

local function fail(err)
    ERRS = ERRS + 1
    log("swallowed: " .. tostring(err))
end

local function guard(fn)
    return function(...)
        local packed = table.pack(pcall(fn, ...))
        if not packed[1] then fail(packed[2]) end
        return table.unpack(packed, 2, packed.n)
    end
end

if ENV.HARBORCOINS then
    pcall(function() ENV.HARBORCOINS.destroy() end)
end

local REPAIR = {}
local function onRepair(name, fn) REPAIR[name] = fn end
local function repairAll()
    for name, fn in pairs(REPAIR) do
        local ok = pcall(fn)
        if not ok then fail("repair " .. name) end
    end
end

-- a stamp frame built from nothing but a Frame and a TextLabel,
-- so even a total UI failure leaves something to look at
local CORE = nil
do
    local ok, res = pcall(function()
        if gethui then return gethui() end
        return nil
    end)
    if ok and res then CORE = res end
end
if not CORE then
    CORE = (pcall(function() return game:GetService("CoreGui") end) and game:GetService("CoreGui")) or nil
end
if not CORE then CORE = game:GetService("Players") end

local stampGui = Instance.new("ScreenGui")
stampGui.IgnoreGuiInset = true
stampGui.ResetOnSpawn = false
stampGui.DisplayOrder = 870
pcall(function() stampGui.Parent = CORE end)
pcall(function() if syn and syn.protect_gui then syn.protect_gui(stampGui) end end)
pcall(function() if protectgui then protectgui(stampGui) end end)

local stamp = Instance.new("TextLabel")
stamp.Size = UDim2.new(0, 260, 0, 18)
stamp.Position = UDim2.new(0, 16, 0, 76)
stamp.BackgroundColor3 = Color3.fromRGB(10, 11, 14)
stamp.BackgroundTransparency = 0.15
stamp.BorderSizePixel = 0
stamp.Text = " harborcoins v" .. VER .. " booting"
stamp.TextColor3 = Color3.fromRGB(120, 220, 255)
stamp.TextXAlignment = Enum.TextXAlignment.Left
stamp.Font = Enum.Font.Code
stamp.TextSize = 11
stamp.Parent = stampGui

local function stampSay(text, colour)
    pcall(function()
        stamp.Text = " " .. tostring(text)
        stamp.TextColor3 = colour or Color3.fromRGB(120, 220, 255)
    end)
end

local function build()
    local LP = Players.LocalPlayer
    local waited = 0
    while not LP and waited < 80 do
        task.wait(0.1)
        LP = Players.LocalPlayer
        waited = waited + 1
    end
    if not LP then error("no LocalPlayer after 8 seconds") end

    STEP = "remotes"
    local R = RS:FindFirstChild("Remotes")

    local ST = { alive = true, busy = false, busyAt = 0, farm = nil, beat = 0 }

    local BG = Color3.fromRGB(14, 15, 20)
    local FG = Color3.fromRGB(232, 236, 242)
    local MUT = Color3.fromRGB(140, 146, 158)
    local OK = Color3.fromRGB(120, 255, 160)
    local WARN = Color3.fromRGB(255, 170, 120)
    local MONEY = Color3.fromRGB(44, 150, 88)
    local GEM = Color3.fromRGB(96, 88, 200)

    local function statOf(name)
        local ls = LP:FindFirstChild("leaderstats")
        if not ls then return nil end
        return ls:FindFirstChild(name)
    end
    local function val(name)
        local s = statOf(name)
        if not s then return -1 end
        return s.Value
    end
    local function moneyName()
        for _, n in ipairs({ "Score", "Coins", "Money", "Cash" }) do
            if statOf(n) then return n end
        end
        return nil
    end
    local function gemName()
        for _, n in ipairs({ "Gem", "Gems", "Diamond", "Diamonds", "Crystal" }) do
            if statOf(n) then return n end
        end
        return nil
    end
    local function fire(remote, ...)
        if not remote then return false end
        return pcall(function()
            if remote:IsA("RemoteFunction") then
                remote:InvokeServer(...)
            else
                remote:FireServer(...)
            end
        end)
    end

    STEP = "gui"
    local gui = Instance.new("ScreenGui")
    gui.Name = "HARBORCOINS"
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 860
    pcall(function() gui.Parent = CORE end)
    pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
    pcall(function() if protectgui then protectgui(gui) end end)
    onRepair("gui", function()
        if gui and gui.Parent ~= CORE then pcall(function() gui.Parent = CORE end) end
    end)

    STEP = "panel"
    local box = Instance.new("Frame")
    box.Size = UDim2.new(0, 220, 0, 250)
    box.Position = UDim2.new(0, 16, 0, 100)
    box.BackgroundColor3 = BG
    box.BackgroundTransparency = 0.04
    box.BorderSizePixel = 0
    box.Active = true
    box.Parent = gui
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 14)
    bc.Parent = box
    local bs = Instance.new("UIStroke")
    bs.Color = Color3.fromRGB(70, 78, 92)
    bs.Thickness = 1
    bs.Transparency = 0.5
    bs.Parent = box
    onRepair("box", function()
        if box and box.Parent ~= gui then box.Parent = gui end
    end)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -34, 0, 26)
    title.Position = UDim2.new(0, 12, 0, 6)
    title.BackgroundTransparency = 1
    title.Text = "Harbor Coins"
    title.TextColor3 = FG
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Font = Enum.Font.GothamBold
    title.TextSize = 13
    title.Parent = box

    local xBtn = Instance.new("TextButton")
    xBtn.Size = UDim2.new(0, 24, 0, 22)
    xBtn.Position = UDim2.new(1, -30, 0, 7)
    xBtn.BackgroundColor3 = Color3.fromRGB(38, 41, 48)
    xBtn.BorderSizePixel = 0
    xBtn.Text = "x"
    xBtn.TextColor3 = Color3.fromRGB(255, 160, 160)
    xBtn.TextSize = 13
    xBtn.Font = Enum.Font.GothamBold
    xBtn.AutoButtonColor = false
    xBtn.Parent = box
    local xc = Instance.new("UICorner")
    xc.CornerRadius = UDim.new(0, 7)
    xc.Parent = xBtn

    local stats = Instance.new("TextLabel")
    stats.Size = UDim2.new(1, -24, 0, 34)
    stats.Position = UDim2.new(0, 12, 0, 32)
    stats.BackgroundColor3 = Color3.fromRGB(9, 10, 13)
    stats.BorderSizePixel = 0
    stats.Text = " reading"
    stats.TextColor3 = Color3.fromRGB(150, 200, 170)
    stats.TextXAlignment = Enum.TextXAlignment.Left
    stats.TextYAlignment = Enum.TextYAlignment.Top
    stats.TextWrapped = true
    stats.Font = Enum.Font.Code
    stats.TextSize = 10
    stats.Parent = box
    local sc = Instance.new("UICorner")
    sc.CornerRadius = UDim.new(0, 8)
    sc.Parent = stats

    STEP = "buttons"
    local function makeButton(text, y, colour, handler)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, -24, 0, 56)
        b.Position = UDim2.new(0, 12, 0, y)
        b.BackgroundColor3 = colour
        b.BorderSizePixel = 0
        b.Text = text
        b.TextColor3 = Color3.fromRGB(255, 255, 255)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 14
        b.AutoButtonColor = false
        b.Parent = box
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 11)
        c.Parent = b
        b.MouseButton1Click:Connect(guard(handler))
        return b
    end

    local moneyBtn = makeButton("MONEY +1000", 72, MONEY, function() end)
    local gemBtn = makeButton("GEM +1000", 178, GEM, function() end)

    local noteLbl = Instance.new("TextLabel")
    noteLbl.Size = UDim2.new(1, -24, 0, 40)
    noteLbl.Position = UDim2.new(0, 12, 0, 136)
    noteLbl.BackgroundTransparency = 1
    noteLbl.Text = " loading"
    noteLbl.TextColor3 = MUT
    noteLbl.TextXAlignment = Enum.TextXAlignment.Center
    noteLbl.TextYAlignment = Enum.TextYAlignment.Top
    noteLbl.TextWrapped = true
    noteLbl.Font = Enum.Font.Code
    noteLbl.TextSize = 10
    noteLbl.Parent = box

    local chip = Instance.new("TextButton")
    chip.Size = UDim2.new(0, 34, 0, 34)
    chip.Position = UDim2.new(0, 16, 0, 100)
    chip.BackgroundColor3 = BG
    chip.Text = "C"
    chip.TextColor3 = Color3.fromRGB(120, 220, 255)
    chip.TextSize = 14
    chip.Font = Enum.Font.GothamBold
    chip.BorderSizePixel = 0
    chip.AutoButtonColor = false
    chip.Visible = false
    chip.Parent = gui
    local cc = Instance.new("UICorner")
    cc.CornerRadius = UDim.new(1, 0)
    cc.Parent = chip
    onRepair("chip", function()
        if chip and chip.Parent ~= gui then chip.Parent = gui end
    end)

    STEP = "drag"
    local function drag(frame)
        local held = false
        local startPos = nil
        local startInput = nil
        frame.InputBegan:Connect(guard(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                held = true
                startPos = frame.Position
                startInput = input.Position
            end
        end))
        UIS.InputChanged:Connect(guard(function(input)
            if not held then return end
            if input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch then
                local delta = input.Position - startInput
                frame.Position = UDim2.new(
                    0,
                    startPos.X.Offset + delta.X,
                    0,
                    startPos.Y.Offset + delta.Y
                )
            end
        end))
        UIS.InputEnded:Connect(guard(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                held = false
            end
        end))
    end
    drag(box)
    drag(chip)

    xBtn.MouseButton1Click:Connect(guard(function()
        box.Visible = false
        chip.Visible = true
        chip.Position = UDim2.new(0, box.Position.X.Offset, 0, box.Position.Y.Offset)
    end))
    chip.MouseButton1Click:Connect(guard(function()
        chip.Visible = false
        box.Visible = true
        box.Position = UDim2.new(0, chip.Position.X.Offset, 0, chip.Position.Y.Offset)
    end))

    local function say(text, colour)
        pcall(function()
            noteLbl.Text = text
            noteLbl.TextColor3 = colour or MUT
        end)
    end

    STEP = "detect"
    local function findPayer()
        local list = {}
        local cm = R and R:FindFirstChild("ClaimMission")
        local cb = R and R:FindFirstChild("ClaimBonus")
        if cm then
            table.insert(list, { remote = cm, arg = nil, label = "ClaimMission()" })
            for i = 1, 8 do
                table.insert(list, { remote = cm, arg = i, label = "ClaimMission(" .. i .. ")" })
            end
        end
        if cb then
            table.insert(list, { remote = cb, arg = nil, label = "ClaimBonus()" })
            for i = 1, 6 do
                table.insert(list, { remote = cb, arg = i, label = "ClaimBonus(" .. i .. ")" })
            end
        end
        local moneyStat = moneyName()
        for _, entry in ipairs(list) do
            if not ST.alive then return nil end
            local before = val(moneyStat)
            fire(entry.remote, entry.arg)
            task.wait(0.28)
            fire(entry.remote, entry.arg)
            task.wait(0.5)
            if val(moneyStat) - before > 0 then
                return entry
            end
        end
        return nil
    end

    STEP = "prepare"
    local function prepare()
        local moneyStat = moneyName()
        local gemStat = gemName()
        stats.Text = " money: " .. (moneyStat or "none") .. "  gem: " .. (gemStat or "none")
        if not moneyStat then
            say("no money stat found", WARN)
            return
        end
        say("testing remotes...", Color3.fromRGB(150, 200, 170))
        local hit = findPayer()
        if hit then
            ST.farm = hit
            say("ready - " .. hit.label, OK)
        else
            say("no paying remote yet", WARN)
        end
    end

    STEP = "give"
    local function give(statName, button, label)
        if ST.busy then return end
        if not ST.farm then
            say("still loading", WARN)
            return
        end
        if not statName then
            say(label .. " stat missing", WARN)
            return
        end
        ST.busy = true
        ST.busyAt = os.clock()
        local before = val(statName)
        local originalText = button.Text
        local tries = 0
        while ST.alive and tries < 240 do
            fire(ST.farm.remote, ST.farm.arg)
            tries = tries + 1
            if tries % 4 == 0 then
                task.wait(0.1)
                local gained = val(statName) - before
                button.Text = label .. " +" .. gained
                if gained >= 1000 then break end
            end
        end
        button.Text = label .. " +" .. (val(statName) - before)
        task.wait(0.6)
        button.Text = originalText
        ST.busy = false
    end

    moneyBtn.MouseButton1Click:Connect(guard(function()
        give(moneyName(), moneyBtn, "MONEY")
    end))
    gemBtn.MouseButton1Click:Connect(guard(function()
        give(gemName(), gemBtn, "GEM")
    end))

    STEP = "loops"
    local function supervise(name, body)
        task.spawn(function()
            while ST.alive do
                local ok = pcall(body)
                if not ok and ST.alive then
                    fail(name .. " loop died")
                    task.wait(0.6)
                else
                    task.wait(0.05)
                end
            end
        end)
    end

    supervise("stats", function()
        local moneyStat = moneyName()
        local gemStat = gemName()
        stats.Text = " money: " .. (moneyStat and tostring(val(moneyStat)) or "none")
            .. "  gem: " .. (gemStat and tostring(val(gemStat)) or "none")
        task.wait(0.4)
    end)

    supervise("guardian", function()
        ST.beat = ST.beat + 1
        if not gui.Parent then pcall(function() gui.Parent = CORE end) end
        if not box.Visible and not chip.Visible then box.Visible = true end
        if ERRS > 22 then
            ERRS = 0
            ST.busy = false
            moneyBtn.Text = "MONEY +1000"
            gemBtn.Text = "GEM +1000"
            say("recovered", OK)
        end
        if ST.beat % 6 == 0 then repairAll() end
        task.wait(0.5)
    end)

    supervise("watchdog", function()
        if ST.busy and os.clock() - ST.busyAt > 12 then
            ST.busy = false
            moneyBtn.Text = "MONEY +1000"
            gemBtn.Text = "GEM +1000"
            say("unlocked", OK)
        end
        task.wait(0.7)
    end)

    LP.CharacterAdded:Connect(guard(function()
        ST.busy = false
        say("ok", MUT)
    end))

    STEP = "ready"
    local function destroy()
        ST.alive = false
        ST.busy = false
        pcall(function() gui:Destroy() end)
        pcall(function() stampGui:Destroy() end)
        ENV.HARBORCOINS = nil
        log("unloaded")
    end
    ENV.HARBORCOINS = { destroy = destroy, version = VER }

    say("ok", MUT)
    stampSay("loaded v" .. VER .. " - panel should be on the left", OK)
    task.delay(4, function() pcall(function() stamp.Visible = false end) end)
    task.spawn(function()
        task.wait(1)
        pcall(prepare)
    end)
    log("loaded v" .. VER)
end

STEP = "entry"
stampSay("building...")
local ok, err = xpcall(build, function(e)
    fail(e)
    return e
end)

if not ok then
    stampSay("BUILD FAILED: " .. tostring(err), Color3.fromRGB(255, 130, 130))
    log("build failed: " .. tostring(err))
end
