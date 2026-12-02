--[[ Harbor Havoc coin panel - protected build ]]
-- same two buttons, same drag anywhere, same X to chip. protection only.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local VER = "1.2"
local TAG = "[harborcoins]"
local SILENT = true
local ERRS = 0
local LASTERR = ""
local LAYER = "boot"

local function log(msg)
    pcall(function() print(TAG .. " [" .. LAYER .. "] " .. tostring(msg)) end)
end

local function note(err)
    ERRS = ERRS + 1
    LASTERR = tostring(err)
    log("swallowed: " .. LASTERR)
end

-- wraps a callback so a thrown error can never kill a connection
local function guard(fn)
    return function(...)
        local packed = table.pack(pcall(fn, ...))
        if not packed[1] then
            note(packed[2])
        end
        return table.unpack(packed, 2, packed.n)
    end
end

-- single instance, the old one is torn down first
if getgenv().HARBORCOINS then
    pcall(function() getgenv().HARBORCOINS.destroy() end)
end

-- every element registers a repair routine so the guardian can rebuild it
local REPAIR = {}
local function registerRepair(name, fn)
    REPAIR[name] = fn
end

local function repairAll()
    for name, fn in pairs(REPAIR) do
        local ok = pcall(fn)
        if not ok then note("repair failed: " .. name) end
    end
end

local function boot()
    LAYER = "boot"
    local LP = Players.LocalPlayer
    local waited = 0
    while not LP and waited < 80 do
        task.wait(0.1)
        LP = Players.LocalPlayer
        waited = waited + 1
    end
    if not LP then error("no LocalPlayer after 8s") end
    local R = RS:FindFirstChild("Remotes")

    local ST = {
        alive = true,
        busy = false,
        busyAt = 0,
        farm = nil,
        heartbeat = 0,
    }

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

    local function safeFire(remote, ...)
        if not remote then return false end
        return pcall(function()
            if remote:IsA("RemoteFunction") then
                remote:InvokeServer(...)
            else
                remote:FireServer(...)
            end
        end)
    end

    -- gui
    LAYER = "gui"
    local CORE = (gethui and gethui()) or game:GetService("CoreGui")
    local gui = Instance.new("ScreenGui")
    gui.Name = "HARBORCOINS"
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 860

    local function attachGui()
        local ok = pcall(function() gui.Parent = CORE end)
        if not ok or not gui.Parent then
            pcall(function() gui.Parent = game:GetService("CoreGui") end)
        end
    end

    for _ = 1, 10 do
        attachGui()
        if gui.Parent then break end
        task.wait(0.15)
    end
    pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
    pcall(function() if protectgui then protectgui(gui) end end)
    registerRepair("gui", attachGui)

    local function corner(inst, radius)
        local c = Instance.new("UICorner")
        c.CornerRadius = radius
        c.Parent = inst
        return c
    end

    local function stroke(inst, colour, thickness, transparency)
        local s = Instance.new("UIStroke")
        s.Color = colour
        s.Thickness = thickness
        s.Transparency = transparency or 0
        s.Parent = inst
        return s
    end

    LAYER = "panel"
    local box = Instance.new("Frame")
    box.Name = "Box"
    box.Size = UDim2.new(0, 220, 0, 250)
    box.Position = UDim2.new(0, 16, 0, 100)
    box.BackgroundColor3 = BG
    box.BackgroundTransparency = 0.04
    box.BorderSizePixel = 0
    box.Active = true
    box.Parent = gui
    corner(box, UDim.new(0, 14))
    local boxStroke = stroke(box, Color3.fromRGB(70, 78, 92), 1, 0.5)

    registerRepair("box", function()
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
    corner(xBtn, UDim.new(0, 7))

    local stats = Instance.new("TextLabel")
    stats.Size = UDim2.new(1, -24, 0, 34)
    stats.Position = UDim2.new(0, 12, 0, 32)
    stats.BackgroundColor3 = Color3.fromRGB(9, 10, 13)
    stats.BorderSizePixel = 0
    stats.Text = " reading stats"
    stats.TextColor3 = Color3.fromRGB(150, 200, 170)
    stats.TextXAlignment = Enum.TextXAlignment.Left
    stats.TextYAlignment = Enum.TextYAlignment.Top
    stats.TextWrapped = true
    stats.Font = Enum.Font.Code
    stats.TextSize = 10
    stats.Parent = box
    corner(stats, UDim.new(0, 8))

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
        corner(b, UDim.new(0, 11))
        b.MouseButton1Click:Connect(guard(handler))
        return b
    end

    local moneyBtn = makeButton("MONEY +1000", 72, MONEY, function() end)
    local gemBtn = makeButton("GEM +1000", 178, GEM, function() end)

    local noteLbl = Instance.new("TextLabel")
    noteLbl.Size = UDim2.new(1, -24, 0, 40)
    noteLbl.Position = UDim2.new(0, 12, 0, 136)
    noteLbl.BackgroundTransparency = 1
    noteLbl.Text = " tap to load remotes"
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
    corner(chip, UDim.new(1, 0))
    registerRepair("chip", function()
        if chip and chip.Parent ~= gui then chip.Parent = gui end
    end)

    LAYER = "drag"
    -- the whole box is the handle, no move button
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

    local function setNote(text, colour)
        pcall(function()
            noteLbl.Text = text
            noteLbl.TextColor3 = colour or MUT
        end)
    end

    LAYER = "detect"
    local function findPayingRemote()
        local candidates = {}
        local claimMission = R and R:FindFirstChild("ClaimMission")
        local claimBonus = R and R:FindFirstChild("ClaimBonus")

        if claimMission then
            table.insert(candidates, { remote = claimMission, arg = nil, label = "ClaimMission()" })
            for i = 1, 8 do
                table.insert(candidates, { remote = claimMission, arg = i, label = "ClaimMission(" .. i .. ")" })
            end
        end
        if claimBonus then
            table.insert(candidates, { remote = claimBonus, arg = nil, label = "ClaimBonus()" })
            for i = 1, 6 do
                table.insert(candidates, { remote = claimBonus, arg = i, label = "ClaimBonus(" .. i .. ")" })
            end
        end

        local moneyStat = moneyName()
        for _, candidate in ipairs(candidates) do
            if not ST.alive then return nil end
            local before = val(moneyStat)
            safeFire(candidate.remote, candidate.arg)
            task.wait(0.28)
            safeFire(candidate.remote, candidate.arg)
            task.wait(0.5)
            local gained = val(moneyStat) - before
            if gained > 0 then
                return candidate
            end
        end
        return nil
    end

    LAYER = "bootcheck"
    local function prepare()
        local moneyStat = moneyName()
        local gemStat = gemName()
        stats.Text = " money: " .. (moneyStat or "none") .. "  gem: " .. (gemStat or "none")
        if not moneyStat then
            setNote("no money stat found", WARN)
            return
        end
        setNote("loading...", Color3.fromRGB(150, 200, 170))
        local hit = findPayingRemote()
        if hit then
            ST.farm = hit
            setNote("ready - " .. hit.label, OK)
        else
            setNote("no paying remote yet", WARN)
        end
    end

    LAYER = "give"
    local function give(statName, button, label)
        if ST.busy then return end
        if not ST.farm then
            setNote("still loading", WARN)
            return
        end
        if not statName then
            setNote(label .. " stat missing in this game", WARN)
            return
        end
        ST.busy = true
        ST.busyAt = os.clock()
        local before = val(statName)
        local originalText = button.Text
        local tries = 0
        while ST.alive and tries < 240 do
            safeFire(ST.farm.remote, ST.farm.arg)
            tries = tries + 1
            if tries % 4 == 0 then
                task.wait(0.1)
                local gained = val(statName) - before
                button.Text = label .. " +" .. gained
                if gained >= 1000 then break end
            end
        end
        local total = val(statName) - before
        button.Text = label .. " +" .. total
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

    LAYER = "loops"
    local function supervise(name, body)
        task.spawn(function()
            while ST.alive do
                local ok = pcall(body)
                if not ok and ST.alive then
                    note(name .. " loop died")
                    task.wait(0.6)
                else
                    task.wait(0.05)
                end
            end
        end)
    end

    -- live stat reader
    supervise("stats", function()
        local moneyStat = moneyName()
        local gemStat = gemName()
        local moneyText = "none"
        local gemText = "none"
        if moneyStat then moneyText = tostring(val(moneyStat)) end
        if gemStat then gemText = tostring(val(gemStat)) end
        stats.Text = " money: " .. moneyText .. "  gem: " .. gemText
        task.wait(0.4)
    end)

    -- guardian: puts the gui back, un-hides it, heals the error budget
    supervise("guardian", function()
        ST.heartbeat = ST.heartbeat + 1
        if not gui.Parent then attachGui() end
        if not box.Visible and not chip.Visible then box.Visible = true end
        if ERRS > 22 then
            ERRS = 0
            ST.busy = false
            moneyBtn.Text = "MONEY +1000"
            gemBtn.Text = "GEM +1000"
            setNote("recovered", OK)
        end
        if ST.heartbeat % 6 == 0 then repairAll() end
        if ST.heartbeat % 10 == 0 and noteLbl.Text == "" then setNote("ok", MUT) end
        task.wait(0.5)
    end)

    -- watchdog: a stuck burst can never lock the buttons forever
    supervise("watchdog", function()
        if ST.busy and os.clock() - ST.busyAt > 12 then
            ST.busy = false
            moneyBtn.Text = "MONEY +1000"
            gemBtn.Text = "GEM +1000"
            setNote("unlocked", OK)
        end
        task.wait(0.7)
    end)

    LP.CharacterAdded:Connect(guard(function()
        ST.busy = false
        setNote("ok", MUT)
    end))

    LAYER = "ready"
    local function destroy()
        ST.alive = false
        ST.busy = false
        pcall(function() gui:Destroy() end)
        getgenv().HARBORCOINS = nil
        log("unloaded")
    end

    getgenv().HARBORCOINS = { destroy = destroy, version = VER }
    setNote("ok", MUT)
    task.spawn(function()
        task.wait(1)
        pcall(prepare)
    end)
    log("loaded v" .. VER)
end

LAYER = "entry"
local ok, err = xpcall(boot, function(e)
    note(e)
    return e
end)

if not ok then
    log("boot failed: " .. tostring(err))
    task.delay(1, function() pcall(boot) end)
end
