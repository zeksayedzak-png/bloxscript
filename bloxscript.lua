-- ================================================
-- 🏴‍☠️ BLOX FRUITS GAMEPASS DETECTOR
-- 💰 يكتشف كل Gamepasses المدفوعة في Blox Fruits
-- 📱 يعمل على: loadstring(game:HttpGet(""))()
-- 🎯 مخصص للعبة Blox Fruits فقط
-- ================================================

-- أولاً: نتأكد أننا في لعبة Blox Fruits
local gameId = game.PlaceId
local isBloxFruits = (gameId == 2753915549) or (gameId == 2753915549) -- Blox Fruits IDs

if not isBloxFruits then
    print("❌ هذا السكربت مخصص لـ Blox Fruits فقط!")
    print("🎮 انتقل إلى لعبة Blox Fruits وحاول مرة أخرى")
    return
end

print("🏴‍☠️ تحميل ماسح Blox Fruits Gamepasses...")

-- الخدمات الأساسية
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")
local plr = Players.LocalPlayer

-- 🔧 إعدادات الماسح الضوئي للهاتف
local MOBILE_CONFIG = {
    SessionID = "BFG_" .. HttpService:GenerateGUID():sub(1, 6),
    MaxScanTime = 90, -- 90 ثانية فقط للهاتف
    ScanDelay = 0.05, -- تأخير بين العمليات
    MobileMode = true
}

-- 🎮 قائمة Gamepasses المعروفة في Blox Fruits
local KNOWN_BLOX_FRUITS_PASSES = {
    -- Gamepasses أساسية
    {name = "2x Money", id = nil, commonNames = {"2xMoney", "DoubleMoney", "Money2x"}},
    {name = "2x Experience", id = nil, commonNames = {"2xExp", "DoubleEXP", "EXP2x"}},
    {name = "Fruit Notifier", id = nil, commonNames = {"FruitNotifier", "FruitAlert"}},
    {name = "+1 Fruit Storage", id = nil, commonNames = {"FruitStorage", "ExtraStorage"}},
    {name = "Private Server", id = nil, commonNames = {"PrivateServer", "PServer"}},
    
    -- Gamepasses إضافية
    {name = "Boss Notifier", id = nil, commonNames = {"BossNotifier", "BossAlert"}},
    {name = "Race Reroll", id = nil, commonNames = {"RaceReroll", "RerollRace"}},
    {name = "Swim Speed", id = nil, commonNames = {"SwimSpeed", "FastSwim"}},
    {name = "Dark Blade", id = nil, commonNames = {"DarkBlade", "DarkSaber"}},
    {name = "Perma Portal", id = nil, commonNames = {"PermaPortal", "PortalPerma"}},
    
    -- Gamepasses نادرة
    {name = "Perma Flame", id = nil, commonNames = {"PermaFlame", "FlamePerma"}},
    {name = "Perma Ice", id = nil, commonNames = {"PermaIce", "IcePerma"}},
    {name = "Perma Sand", id = nil, commonNames = {"PermaSand", "SandPerma"}},
    {name = "Perma Light", id = nil, commonNames = {"PermaLight", "LightPerma"}},
    {name = "Perma Magma", id = nil, commonNames = {"PermaMagma", "MagmaPerma"}},
}

-- 📊 النتائج
local DISCOVERED_PASSES = {}
local SCAN_STATS = {scanned = 0, found = 0}

-- 🔍 دالة البحث عن Gamepasses في Blox Fruits
local function SCAN_BLOX_FRUITS_GAMEPASSES()
    DISCOVERED_PASSES = {}
    SCAN_STATS = {scanned = 0, found = 0}
    
    print("🔍 بدء المسح في Blox Fruits...")
    
    -- أماكن البحث الرئيسية في Blox Fruits
    local searchLocations = {
        game:GetService("ReplicatedStorage"),
        game:GetService("ServerScriptService"),
        game:GetService("ServerStorage"),
        workspace,
        game:GetService("Lighting"),
        plr.PlayerGui
    }
    
    local startTime = os.time()
    
    for _, location in pairs(searchLocations) do
        -- تحقق من الوقت للهاتف
        if os.time() - startTime > MOBILE_CONFIG.MaxScanTime then
            print("⏰ توقف المسح للهاتف - وقت كافي")
            break
        end
        
        pcall(function()
            for _, obj in pairs(location:GetDescendants()) do
                SCAN_STATS.scanned = SCAN_STATS.scanned + 1
                
                -- البحث عن Gamepass IDs
                local foundId = nil
                
                -- طريقة 1: من Attributes
                local attrs = {"ProductId", "GamepassId", "PassId", "AssetId", "ID"}
                for _, attr in pairs(attrs) do
                    foundId = foundId or obj:GetAttribute(attr)
                end
                
                -- طريقة 2: من القيمة إذا كان String/Int Value
                if not foundId and (obj:IsA("StringValue") or obj:IsA("IntValue")) then
                    local val = tostring(obj.Value)
                    if #val >= 6 and val:match("^%d+$") then
                        foundId = tonumber(val)
                    end
                end
                
                -- طريقة 3: من الاسم
                if not foundId then
                    local name = obj.Name
                    local idMatch = name:match("%d%d%d%d%d%d+")
                    if idMatch then
                        foundId = tonumber(idMatch)
                    end
                end
                
                -- إذا وجدنا ID، نتحقق منه
                if foundId and foundId >= 100000 then
                    local success, productInfo = pcall(function()
                        return MarketplaceService:GetProductInfo(foundId)
                    end)
                    
                    if success and productInfo then
                        -- نتحقق إذا كان هذا Gamepass معروف في Blox Fruits
                        local passName = productInfo.Name
                        local isBloxFruitsPass = false
                        
                        for _, knownPass in pairs(KNOWN_BLOX_FRUITS_PASSES) do
                            if passName:find(knownPass.name) or knownPass.name:find(passName) then
                                isBloxFruitsPass = true
                                
                                -- تحديث ID في القائمة المعروفة
                                knownPass.id = foundId
                                break
                            end
                        end
                        
                        -- إذا كان سعره > 0 واسمه يبدو كـ Gamepass
                        if productInfo.PriceInRobux and productInfo.PriceInRobux > 0 then
                            if isBloxFruitsPass or passName:find("Gamepass") or passName:find("Pass") then
                                SCAN_STATS.found = SCAN_STATS.found + 1
                                
                                table.insert(DISCOVERED_PASSES, {
                                    id = foundId,
                                    name = productInfo.Name,
                                    price = productInfo.PriceInRobux,
                                    description = productInfo.Description or "No description",
                                    location = obj:GetFullName(),
                                    isBloxFruits = isBloxFruitsPass
                                })
                                
                                print(string.format(
                                    "💰 %s: %d Robux | ID: %d",
                                    productInfo.Name,
                                    productInfo.PriceInRobux,
                                    foundId
                                ))
                            end
                        end
                    end
                end
                
                -- تأخير بسيط للهاتف
                if SCAN_STATS.scanned % 100 == 0 then
                    task.wait(MOBILE_CONFIG.ScanDelay)
                end
            end
        end)
    end
    
    -- إذا لم نجد شيئاً، نستخدم Gamepasses معروفة
    if #DISCOVERED_PASSES == 0 then
        print("⚠️ لم أعثر على Gamepasses، أستخدم القائمة المعروفة...")
        
        for _, knownPass in pairs(KNOWN_BLOX_FRUITS_PASSES) do
            -- محاولة الحصول على معلومات
            if knownPass.id then
                local success, productInfo = pcall(function()
                    return MarketplaceService:GetProductInfo(knownPass.id)
                end)
                
                if success and productInfo and productInfo.PriceInRobux and productInfo.PriceInRobux > 0 then
                    table.insert(DISCOVERED_PASSES, {
                        id = knownPass.id,
                        name = productInfo.Name,
                        price = productInfo.PriceInRobux,
                        description = "Known Blox Fruits Gamepass",
                        location = "Predefined List",
                        isBloxFruits = true
                    })
                end
            end
        end
    end
    
    -- ترتيب حسب السعر
    table.sort(DISCOVERED_PASSES, function(a, b)
        return a.price > b.price
    end)
    
    print(string.format(
        "✅ اكتمل المسح: وجدت %d Gamepass مدفوع من %d عنصر مسح",
        #DISCOVERED_PASSES,
        SCAN_STATS.scanned
    ))
    
    return DISCOVERED_PASSES
end

-- 🎨 واجهة الهاتف لـ Blox Fruits
local function CREATE_BLOX_FRUITS_UI()
    -- تنظيف واجهات قديمة
    for _, gui in pairs(plr.PlayerGui:GetChildren()) do
        if gui.Name:find("BloxFruitsScanner") then
            gui:Destroy()
        end
    end
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "BloxFruitsScannerUI"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = plr.PlayerGui
    
    -- الإطار الرئيسي
    local main = Instance.new("Frame")
    main.Size = UDim2.new(0.95, 0, 0.9, 0)
    main.Position = UDim2.new(0.025, 0, 0.05, 0)
    main.BackgroundColor3 = Color3.fromRGB(20, 15, 30) -- لون Blox Fruits
    main.BorderSizePixel = 3
    main.BorderColor3 = Color3.fromRGB(255, 100, 0) -- لون برتقالي
    main.Active = true
    main.Draggable = true
    main.Parent = gui
    
    -- عنوان Blox Fruits
    local title = Instance.new("TextLabel")
    title.Text = "🏴‍☠️ BLOX FRUITS GAMEPASS SCANNER"
    title.Size = UDim2.new(1, 0, 0.07, 0)
    title.BackgroundColor3 = Color3.fromRGB(255, 100, 0)
    title.TextColor3 = Color3.new(1, 1, 1)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 14
    title.Parent = main
    
    -- زر المسح
    local scanBtn = Instance.new("TextButton")
    scanBtn.Text = "🔍 مسح Gamepasses Blox Fruits"
    scanBtn.Size = UDim2.new(0.92, 0, 0.08, 0)
    scanBtn.Position = UDim2.new(0.04, 0, 0.08, 0)
    scanBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 200)
    scanBtn.TextColor3 = Color3.new(1, 1, 1)
    scanBtn.Font = Enum.Font.GothamBold
    scanBtn.TextSize = 12
    scanBtn.Parent = main
    
    -- إطار النتائج
    local resultsFrame = Instance.new("ScrollingFrame")
    resultsFrame.Size = UDim2.new(0.92, 0, 0.68, 0)
    resultsFrame.Position = UDim2.new(0.04, 0, 0.17, 0)
    resultsFrame.BackgroundColor3 = Color3.fromRGB(30, 25, 40)
    resultsFrame.BorderSizePixel = 2
    resultsFrame.BorderColor3 = Color3.fromRGB(60, 60, 80)
    resultsFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    resultsFrame.ScrollBarThickness = 8
    resultsFrame.ScrollBarImageColor3 = Color3.fromRGB(255, 100, 0)
    resultsFrame.Visible = false
    resultsFrame.Parent = main
    
    -- الإحصائيات
    local statsLabel = Instance.new("TextLabel")
    statsLabel.Text = "📊 انتظر بدء المسح..."
    statsLabel.Size = UDim2.new(0.92, 0, 0.05, 0)
    statsLabel.Position = UDim2.new(0.04, 0, 0.86, 0)
    statsLabel.BackgroundColor3 = Color3.fromRGB(40, 35, 50)
    statsLabel.TextColor3 = Color3.new(1, 1, 1)
    statsLabel.Font = Enum.Font.Gotham
    statsLabel.TextSize = 10
    statsLabel.Parent = main
    
    -- زر نسخ
    local copyBtn = Instance.new("TextButton")
    copyBtn.Text = "📋 نسخ القائمة"
    copyBtn.Size = UDim2.new(0.45, 0, 0.05, 0)
    copyBtn.Position = UDim2.new(0.04, 0, 0.92, 0)
    copyBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 100)
    copyBtn.TextColor3 = Color3.new(1, 1, 1)
    copyBtn.Font = Enum.Font.GothamBold
    copyBtn.TextSize = 11
    copyBtn.Visible = false
    copyBtn.Parent = main
    
    -- زر إغلاق
    local closeBtn = Instance.new("TextButton")
    closeBtn.Text = "✕ إغلاق"
    closeBtn.Size = UDim2.new(0.45, 0, 0.05, 0)
    closeBtn.Position = UDim2.new(0.51, 0, 0.92, 0)
    closeBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
    closeBtn.TextColor3 = Color3.new(1, 1, 1)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 11
    closeBtn.Parent = main
    
    -- ===== الوظائف =====
    
    local function DISPLAY_BLOX_FRUITS_RESULTS()
        resultsFrame:ClearAllChildren()
        resultsFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
        
        if #DISCOVERED_PASSES == 0 then
            local emptyLabel = Instance.new("TextLabel")
            emptyLabel.Text = "❌ لم أعثر على Gamepasses في Blox Fruits\n\n🔍 تأكد أنك في اللعبة الصحيحة"
            emptyLabel.Size = UDim2.new(0.9, 0, 0, 100)
            emptyLabel.Position = UDim2.new(0.05, 0, 0, 20)
            emptyLabel.BackgroundColor3 = Color3.fromRGB(60, 40, 40)
            emptyLabel.TextColor3 = Color3.new(1, 1, 1)
            emptyLabel.Font = Enum.Font.Gotham
            emptyLabel.TextSize = 12
            emptyLabel.TextWrapped = true
            emptyLabel.Parent = resultsFrame
            
            resultsFrame.CanvasSize = UDim2.new(0, 0, 0, 130)
            return
        end
        
        local yPos = 10
        
        for i, pass in pairs(DISCOVERED_PASSES) do
            -- إطار Gamepass
            local passFrame = Instance.new("Frame")
            passFrame.Size = UDim2.new(0.9, 0, 0, 85)
            passFrame.Position = UDim2.new(0.05, 0, 0, yPos)
            passFrame.BackgroundColor3 = pass.isBloxFruits and Color3.fromRGB(40, 35, 60) or Color3.fromRGB(35, 30, 45)
            passFrame.BorderSizePixel = 2
            passFrame.BorderColor3 = pass.isBloxFruits and Color3.fromRGB(255, 150, 0) or Color3.fromRGB(100, 100, 150)
            
            -- رقم التسلسل
            local numberLabel = Instance.new("TextLabel")
            numberLabel.Text = i .. "."
            numberLabel.Size = UDim2.new(0.1, 0, 0.3, 0)
            numberLabel.Position = UDim2.new(0.02, 0, 0.05, 0)
            numberLabel.BackgroundTransparency = 1
            numberLabel.TextColor3 = Color3.fromRGB(255, 200, 100)
            numberLabel.Font = Enum.Font.GothamBold
            numberLabel.TextSize = 14
            numberLabel.Parent = passFrame
            
            -- الاسم
            local nameLabel = Instance.new("TextLabel")
            nameLabel.Text = "🎮 " .. pass.name
            nameLabel.Size = UDim2.new(0.85, 0, 0.3, 0)
            nameLabel.Position = UDim2.new(0.15, 0, 0.05, 0)
            nameLabel.BackgroundTransparency = 1
            nameLabel.TextColor3 = Color3.new(1, 1, 1)
            nameLabel.Font = Enum.Font.GothamBold
            nameLabel.TextSize = 11
            nameLabel.TextXAlignment = Enum.TextXAlignment.Left
            nameLabel.Parent = passFrame
            
            -- السعر وID
            local priceLabel = Instance.new("TextLabel")
            priceLabel.Text = string.format("💸 %d Robux | 🎯 ID: %d", pass.price, pass.id)
            priceLabel.Size = UDim2.new(0.9, 0, 0.4, 0)
            priceLabel.Position = UDim2.new(0.05, 0, 0.4, 0)
            priceLabel.BackgroundTransparency = 1
            priceLabel.TextColor3 = Color3.fromRGB(200, 200, 100)
            priceLabel.Font = Enum.Font.Gotham
            priceLabel.TextSize = 10
            priceLabel.TextXAlignment = Enum.TextXAlignment.Left
            priceLabel.Parent = passFrame
            
            -- الموقع
            local locLabel = Instance.new("TextLabel")
            locLabel.Text = "📍 " .. (pass.location:len() > 40 and pass.location:sub(1, 40) .. "..." or pass.location)
            locLabel.Size = UDim2.new(0.9, 0, 0.3, 0)
            locLabel.Position = UDim2.new(0.05, 0, 0.75, 0)
            locLabel.BackgroundTransparency = 1
            locLabel.TextColor3 = Color3.fromRGB(150, 200, 255)
            locLabel.Font = Enum.Font.Gotham
            locLabel.TextSize = 8
            locLabel.TextXAlignment = Enum.TextXAlignment.Left
            locLabel.Parent = passFrame
            
            passFrame.Parent = resultsFrame
            yPos = yPos + 90
        end
        
        resultsFrame.CanvasSize = UDim2.new(0, 0, 0, yPos + 10)
    end
    
    -- زر المسح
    scanBtn.MouseButton1Click:Connect(function()
        if scanBtn.Text:find("جاري") then return end
        
        scanBtn.Text = "⏳ جاري المسح في Blox Fruits..."
        scanBtn.BackgroundColor3 = Color3.fromRGB(255, 150, 0)
        statsLabel.Text = "🔍 يبدأ المسح... قد يستغرق 90 ثانية"
        
        task.spawn(function()
            SCAN_BLOX_FRUITS_GAMEPASSES()
            
            -- عرض النتائج
            DISPLAY_BLOX_FRUITS_RESULTS()
            resultsFrame.Visible = true
            
            -- تحديث الإحصائيات
            statsLabel.Text = string.format(
                "📊 Blox Fruits Stats:\n🔍 Scanned: %d | 💰 Found: %d",
                SCAN_STATS.scanned,
                #DISCOVERED_PASSES
            )
            
            -- إظهار زر النسخ
            copyBtn.Visible = #DISCOVERED_PASSES > 0
            
            scanBtn.Text = "✅ اكتمل! إعادة المسح"
            scanBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 0)
        end)
    end)
    
    -- زر النسخ
    copyBtn.MouseButton1Click:Connect(function()
        if #DISCOVERED_PASSES == 0 then return end
        
        local report = "🏴‍☠️ Blox Fruits Gamepasses Report\n"
        report = report .. "=" .. string.rep("=", 50) .. "\n\n"
        
        local totalRobux = 0
        
        for i, pass in pairs(DISCOVERED_PASSES) do
            report = report .. string.format(
                "%d. %s\n   💸 Price: %d Robux\n   🎯 ID: %d\n\n",
                i,
                pass.name,
                pass.price,
                pass.id
            )
            totalRobux = totalRobux + pass.price
        end
        
        report = report .. "=" .. string.rep("=", 50) .. "\n"
        report = report .. string.format(
            "📊 Total: %d Gamepasses | 💰 Total Cost: %d Robux",
            #DISCOVERED_PASSES,
            totalRobux
        )
        
        -- محاولة حفظ التقرير
        local reportValue = Instance.new("StringValue")
        reportValue.Name = "BloxFruits_Gamepasses_Report"
        reportValue.Value = report
        reportValue.Parent = plr
        
        print("\n🏴‍☠️" .. string.rep("☠️", 20))
        print(report)
        print("🏴‍☠️" .. string.rep("☠️", 20))
        
        copyBtn.Text = "✅ تم النسخ!"
        task.wait(1.5)
        copyBtn.Text = "📋 نسخ القائمة"
    end)
    
    -- زر الإغلاق
    closeBtn.MouseButton1Click:Connect(function()
        gui:Destroy()
    end)
    
    return gui
end

-- 🚀 التشغيل التلقائي
task.spawn(function()
    task.wait(3) -- وقت تحميل للهاتف
    
    CREATE_BLOX_FRUITS_UI()
    
    -- إشعار تحميل
    local notify = Instance.new("TextLabel")
    notify.Text = "🏴‍☠️ Blox Fruits Scanner جاهز!"
    notify.Size = UDim2.new(0.8, 0, 0.05, 0)
    notify.Position = UDim2.new(0.1, 0, 0.01, 0)
    notify.BackgroundColor3 = Color3.fromRGB(255, 100, 0)
    notify.TextColor3 = Color3.new(1, 1, 1)
    notify.Font = Enum.Font.GothamBold
    notify.Parent = plr.PlayerGui
    
    task.wait(4)
    notify:Destroy()
end)

-- 📊 معلومات التشغيل
print("\n" .. string.rep("🏴‍☠️", 20))
print("🏴‍☠️ BLOX FRUITS GAMEPASS SCANNER")
print("📱 Mobile Optimized v1.0")
print("⏱️ Scan Time: 90 seconds max")
print("🎯 Detects only paid Gamepasses")
print(string.rep("🏴‍☠️", 20))
print("\n📱 للاستخدام على الهاتف:")
print('loadstring(game:HttpGet("URL"))()')
print("\n✅ جاهز للمسح في Blox Fruits!")

return {
    ScanBloxFruits = SCAN_BLOX_FRUITS_GAMEPASSES,
    GetResults = function() return DISCOVERED_PASSES end,
    GetStats = function() return SCAN_STATS end
}
