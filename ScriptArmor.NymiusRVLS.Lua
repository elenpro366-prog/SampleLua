-- ==========================================
-- Nymius Premium Key system
-- ==========================================

local HttpService = game:GetService("HttpService")
local Clipboard = setclipboard or writeclipboard
local BinID = "6a54e769da38895dfe56e88d"
local MasterKey = "$2a$10$XfwH69w.6W2mqAGDkhEHue3Pi8Jg4/P77wWtFSPOLw8eUYtvY2pUm" 
local BinURL = "https://api.jsonbin.io/v3/b/" .. BinID

-- Проверка, поддерживает ли экзютор request()
local function http_request(options)
    if request then
        return request(options)
    else
        -- Fallback для старых экзюторов
        if options.Method == "GET" then
            return {Body = game:HttpGet(options.Url), StatusCode = 200}
        end
        error("Your executor does not support HTTP requests.")
    end
end

-- Функция проверки даты (DD-MM-YY)
local function isExpired(dateStr)
    local day, month, year = dateStr:match("(%d+)-(%d+)-(%d+)")
    if not day then return true end
    year = tonumber(year) + 2000
    local expireTime = os.time({year=year, month=tonumber(month), day=tonumber(day), hour=23, min=59, sec=59})
    return os.time() > expireTime
end

-- Создание UI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ZaloreHUB_GUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = game.CoreGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 300, 0, 200)
MainFrame.Position = UDim2.new(0.5, -150, 0.5, -100)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Title.Text = "Nymius Rivals - Premium"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 18
Title.Parent = MainFrame
local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 8)
TitleCorner.Parent = Title

local KeyInput = Instance.new("TextBox")
KeyInput.Size = UDim2.new(0.8, 0, 0, 35)
KeyInput.Position = UDim2.new(0.1, 0, 0.3, 0)
KeyInput.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
KeyInput.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyInput.PlaceholderText = "Enter your key..."
KeyInput.PlaceholderColor3 = Color3.fromRGB(150, 150, 150)
KeyInput.Font = Enum.Font.Gotham
KeyInput.TextSize = 16
KeyInput.ClearTextOnFocus = false
KeyInput.Parent = MainFrame
local InputCorner = Instance.new("UICorner")
InputCorner.CornerRadius = UDim.new(0, 6)
InputCorner.Parent = KeyInput

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, 0, 0, 25)
StatusLabel.Position = UDim2.new(0, 0, 0.75, 0)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = ""
StatusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextSize = 14
StatusLabel.Parent = MainFrame

local function createButton(text, pos, color, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.4, 0, 0, 35)
    btn.Position = pos
    btn.BackgroundColor3 = color
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 16
    btn.Parent = MainFrame
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = btn
    
    btn.MouseButton1Click:Connect(callback)
    return btn
end

-- Кнопка Get Key
createButton("Get Key", UDim2.new(0.05, 0, 0.55, 0), Color3.fromRGB(88, 101, 242), function()
    if Clipboard then
        Clipboard("https://discord.gg/Uqv7G7jsNW")
        StatusLabel.Text = "Link copied to clipboard!"
        StatusLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
        task.wait(2)
        StatusLabel.Text = ""
    end
end)

-- Кнопка Check Key
createButton("Check Key", UDim2.new(0.55, 0, 0.55, 0), Color3.fromRGB(46, 204, 113), function()
    local key = KeyInput.Text:gsub("^%s*(.-)%s*$", "%1") -- trim
    if key == "" then
        StatusLabel.Text = "Please enter a key!"
        StatusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
        return
    end

    StatusLabel.Text = "Checking..."
    StatusLabel.TextColor3 = Color3.fromRGB(255, 255, 100)

    local success, response = pcall(function()
        return http_request({
            Url = BinURL .. "/latest",
            Method = "GET",
            Headers = { ["X-Master-Key"] = MasterKey }
        })
    end)

    if not success or response.StatusCode ~= 200 then
        StatusLabel.Text = "Connection error!"
        return
    end

    local data = HttpService:JSONDecode(response.Body).record or {}
    local keyData = data[key]

    if not keyData then
        StatusLabel.Text = "Invalid key!"
        StatusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
        return
    end

    if isExpired(keyData.expireDate) then
        StatusLabel.Text = "Key has expired!"
        StatusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
        return
    end

    if keyData.activations >= keyData.maxActivations then
        StatusLabel.Text = "Max activations reached!"
        StatusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
        return
    end

    -- Успешная проверка: увеличиваем счетчик
    keyData.activations = keyData.activations + 1
    
    local updateSuccess, updateResp = pcall(function()
        return http_request({
            Url = BinURL,
            Method = "PUT",
            Headers = { 
                ["X-Master-Key"] = MasterKey,
                ["Content-Type"] = "application/json"
            },
            Body = HttpService:JSONEncode(data)
        })
    end)

    if updateSuccess and updateResp.StatusCode == 200 then
        StatusLabel.Text = "Access granted!"
        StatusLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
        task.wait(1)
        
        -- Убираем UI и запускаем основной код
        ScreenGui:Destroy()
        
        -- ==========================================
        loadstring(game:HttpGet("https://raw.githubusercontent.com/elenpro366-prog/AimbotModule/refs/heads/main/NymiusLoader.lua"))()
        -- ==========================================
    else
        StatusLabel.Text = "Failed to activate!"
        StatusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
    end
end)