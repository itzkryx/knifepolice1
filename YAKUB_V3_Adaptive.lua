--// YAKUB V3 + CUSTOM TEXTURE + KNIFEPOLICE SFX
--// AUTOMATIC PERSISTENT SKY / TEXTURE / WEAPON BG / SFX PACK
--// Client-side | No UI | Reapplies automatically
--// Re-run safe | Restores previous copy before starting

local Rules = {
    --// SKY - KNIFEPOLICE YACHIYO 2K
    {
        name="Skybox bk",
        url="https://raw.githubusercontent.com/louisvilleabsalon8-hue/knifepolice/refs/heads/main/sky512_bk.jpg",
        enabled=true, ids={}
    },
    {
        name="Skybox dn",
        url="https://raw.githubusercontent.com/louisvilleabsalon8-hue/knifepolice/refs/heads/main/sky512_dn.jpg",
        enabled=true, ids={}
    },
    {
        name="Skybox ft",
        url="https://raw.githubusercontent.com/louisvilleabsalon8-hue/knifepolice/refs/heads/main/sky512_ft.jpg",
        enabled=true, ids={}
    },
    {
        name="skybox lf",
        url="https://raw.githubusercontent.com/louisvilleabsalon8-hue/knifepolice/refs/heads/main/sky512_lf.jpg",
        enabled=true, ids={}
    },
    {
        name="Skybox rt",
        url="https://raw.githubusercontent.com/louisvilleabsalon8-hue/knifepolice/refs/heads/main/sky512_rt.jpg",
        enabled=true, ids={}
    },
    {
        name="Skybox up",
        url="https://raw.githubusercontent.com/louisvilleabsalon8-hue/knifepolice/refs/heads/main/sky512_up.jpg",
        enabled=true, ids={}
    },

    --// KNIFEPOLICE SFX
    {name="Load in sound", url="https://files.catbox.moe/ufjhxz.mp3", enabled=true, ids={"6384899588"}},
    {name="Kill sound", url="https://files.catbox.moe/jdntvt.mp3", enabled=true, ids={"16530229616","16530229541","16530229695"}},
    {name="Double jump sound", url="https://files.catbox.moe/0ut9pd.wav", enabled=true, ids={"16770456156"}},
    {name="Weapon switch sound", url="https://files.catbox.moe/tjjhtd.mp3", enabled=true, ids={"13158734943","13158735106","13158735037"}},
    {name="Click UI sound", url="https://files.catbox.moe/d7x6vx.mp3", enabled=true, ids={"177266782"}},
    {name="Round loss sound", url="https://files.catbox.moe/7b1g1u.mp3", enabled=true, ids={"17016581922"}},
    {name="Matchpoint sound", url="https://files.catbox.moe/ipbe38.mp3", enabled=true, ids={"17026600996"}},
    {name="Sudden death sound", url="https://files.catbox.moe/g39j91.mp3", enabled=true, ids={"17467242617"}},
    {name="Lobby music", url="https://files.catbox.moe/f8wr4p.mp3", enabled=true, ids={"17697682466","17733314783","120824068504773","114306049661290"}},
    {name="Round win sound", url="https://files.catbox.moe/oid7n6.mp3", enabled=true, ids={"16810041280"}},
    {name="Win theme", url="https://files.catbox.moe/3nk8yt.mp3", enabled=true, ids={"18221725850","18239670056","18221726246"}},
    {name="Matchmaking sound", url="https://files.catbox.moe/iddabj.mp3", enabled=true, ids={"18525513345"}},
    {name="Profile 35", url="https://github.com/leitopatatua-lab/imaen/raw/refs/heads/main/sparkle.wav", enabled=true, ids={"16737738420"}},

    --// MAIN TEXTURE
    {
        name="Main textures",
        url="https://raw.githubusercontent.com/jakub7-svg/Fleasion-texture/main/flower_texture_2.0-removebg-preview.png",
        enabled=true, ids={"7658055825"}
    },

    --// WEAPON BACKGROUND
    {
        name="Weapon background",
        url="https://raw.githubusercontent.com/jakub7-svg/fleasion-custom-bg/main/flower%20gun%20cosmetic.png",
        enabled=true, ids={"13220167337","13188242420","13220167472","13188153054","13188242287"}
    },
}

local CUSTOM_TEXTURE_ID = "7658055825"
local CUSTOM_TEXTURE = "rbxassetid://81061271479254"

local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local env = (getgenv and getgenv()) or _G
local assetFn = rawget(env, "getcustomasset") or getcustomasset or getsynasset
local requestFn = (syn and syn.request) or http_request or request

if not assetFn or not writefile then
    warn("[YAKUB V3] Executor needs writefile + getcustomasset/getsynasset.")
    return
end

if env.YAKUB_V3_STOP then
    pcall(env.YAKUB_V3_STOP)
end

local cache = {}
local originals = {}
local connections = {}
local objectConnections = {}
local skyOriginals = {}

local active = false
local busy = false
local disposed = false
local batchBusy = false

local stats = {matched=0, changed=0, failed=0}
local skyName = "YakubV3Sky"

local function log(msg)
    warn("[YAKUB V3 AUTO] " .. tostring(msg))
end

local function normalizeId(value)
    local s = tostring(value or "")
    return s:match("[?&]id=(%d+)")
        or s:match("rbxassetid://(%d+)")
        or s:match("/(%d+)")
        or s:match("^(%d+)$")
end

local function fetch(url)
    if requestFn then
        local response = requestFn({Url=url, Method="GET"})
        assert(response and (response.Success or response.StatusCode == 200), "HTTP error: " .. url)
        return response.Body
    end
    return game:HttpGet(url)
end

local function localAsset(rule)
    if cache[rule.url] then return cache[rule.url] end

    local extension = rule.url:lower():match("%.([a-z0-9]+)$") or "dat"
    local filename = "yakub_v3_" ..
        rule.name:gsub("[^%w]", "_") .. "_" ..
        HttpService:GenerateGUID(false) .. "." .. extension

    local body = fetch(rule.url)
    assert(type(body) == "string" and #body > 0, "Empty download: " .. rule.name)
    writefile(filename, body)

    local asset = assetFn(filename)
    assert(type(asset) == "string" and #asset > 0, "Cannot register asset: " .. rule.name)

    cache[rule.url] = asset
    return asset
end

local faces = {
    ["Skybox bk"]="SkyboxBk",
    ["Skybox dn"]="SkyboxDn",
    ["Skybox ft"]="SkyboxFt",
    ["skybox lf"]="SkyboxLf",
    ["Skybox rt"]="SkyboxRt",
    ["Skybox up"]="SkyboxUp",
}

local map = {}
for _, rule in ipairs(Rules) do
    if rule.enabled and not faces[rule.name] then
        for _, id in ipairs(rule.ids) do
            map[id] = rule
        end
    end
end

local function propertyOf(obj)
    if obj:IsA("Sound") then return "SoundId" end
    if obj:IsA("Decal") or obj:IsA("Texture") then return "Texture" end
    if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then return "Image" end
    if obj:IsA("MeshPart") then return "TextureID" end
    if obj:IsA("SpecialMesh") then return "TextureId" end
end

local function replaceObject(obj, prop)
    if not active or disposed or not obj or not obj.Parent then return end

    local ok, current = pcall(function() return obj[prop] end)
    if not ok then return end

    if obj:IsA("Decal") or obj:IsA("Texture") then
        local currentId = normalizeId(current)
        if currentId == CUSTOM_TEXTURE_ID then
            if originals[obj] == nil then
                originals[obj] = {prop=prop, value=current}
            end
            if obj[prop] ~= CUSTOM_TEXTURE then
                obj[prop] = CUSTOM_TEXTURE
                stats.matched = stats.matched + 1
                stats.changed = stats.changed + 1
            end
            return
        end
    end

    local rule = map[normalizeId(current)]
    if not rule then return end

    stats.matched = stats.matched + 1
    local success, err = pcall(function()
        local replacement = localAsset(rule)
        if originals[obj] == nil then
            originals[obj] = {prop=prop, value=current}
        end
        if obj[prop] ~= replacement then
            obj[prop] = replacement
            stats.changed = stats.changed + 1
        end
    end)

    if not success then
        stats.failed = stats.failed + 1
        log(rule.name .. ": " .. tostring(err))
    end
end

local function watchObject(obj, enqueue)
    if not active or disposed or not obj then return end
    local prop = propertyOf(obj)
    if not prop then return end

    if not objectConnections[obj] then
        local success, connection = pcall(function()
            return obj:GetPropertyChangedSignal(prop):Connect(function()
                if not active or disposed then return end
                task.defer(function()
                    if active and not disposed and obj and obj.Parent then
                        enqueue(obj, prop)
                    end
                end)
            end)
        end)
        if success and connection then objectConnections[obj] = connection end
    end

    enqueue(obj, prop)
end

local function applySky()
    if not active or disposed then return end
    local sky = Lighting:FindFirstChild(skyName)

    if not sky then
        sky = Instance.new("Sky")
        sky.Name = skyName
    end

    for _, obj in ipairs(Lighting:GetChildren()) do
        if obj:IsA("Sky") and obj ~= sky then
            if not skyOriginals[obj] then skyOriginals[obj] = true end
            obj.Parent = nil
        end
    end

    for _, rule in ipairs(Rules) do
        local face = faces[rule.name]
        if face and rule.enabled then
            local success, err = pcall(function()
                sky[face] = localAsset(rule)
            end)
            if not success then
                stats.failed = stats.failed + 1
                log("Sky " .. face .. ": " .. tostring(err))
            end
        end
    end

    sky.Parent = Lighting
end

local function disconnectObjects()
    for obj, connection in pairs(objectConnections) do
        pcall(function() connection:Disconnect() end)
        objectConnections[obj] = nil
    end
end

local function restore()
    for obj, entry in pairs(originals) do
        if obj and obj.Parent then
            pcall(function() obj[entry.prop] = entry.value end)
        end
    end
    originals = {}

    local sky = Lighting:FindFirstChild(skyName)
    if sky then pcall(function() sky:Destroy() end) end

    for obj in pairs(skyOriginals) do
        if obj then pcall(function() obj.Parent = Lighting end) end
    end
    skyOriginals = {}
end

local function stopWatch()
    active = false
    for _, connection in ipairs(connections) do
        pcall(function() connection:Disconnect() end)
    end
    connections = {}
    disconnectObjects()
end

local function teardown()
    if disposed then return end
    disposed = true
    stopWatch()
    restore()
    log("Stopped; original client visuals and sounds restored.")
end

env.YAKUB_V3_STOP = teardown

local function startWatch()
    local queue = {}
    local head = 1
    local queued = setmetatable({}, {__mode="k"})

    local function enqueue(obj, prop)
        if not active or disposed or not obj or not obj.Parent or queued[obj] then return end

        local ok, current = pcall(function() return obj[prop] end)
        if not ok then return end

        local id = normalizeId(current)
        local isCustomTexture =
            (obj:IsA("Decal") or obj:IsA("Texture")) and id == CUSTOM_TEXTURE_ID

        if not map[id] and not isCustomTexture then return end

        queued[obj] = true
        queue[#queue + 1] = {obj=obj, prop=prop}
    end

    table.insert(connections, game.DescendantAdded:Connect(function(obj)
        if not active or disposed then return end
        task.defer(function()
            if active and not disposed and obj and obj.Parent then
                watchObject(obj, enqueue)
            end
        end)
    end))

    task.spawn(function()
        while active and not disposed do
            local processed = 0
            while head <= #queue and processed < 40 do
                local item = queue[head]
                head = head + 1
                processed = processed + 1

                local obj = item.obj
                if obj and obj.Parent then
                    pcall(function() replaceObject(obj, item.prop) end)
                end
                queued[obj] = nil
            end

            if head > 1000 then
                local newQueue = {}
                for i = head, #queue do
                    newQueue[#newQueue + 1] = queue[i]
                end
                queue = newQueue
                head = 1
            end
            task.wait(0.05)
        end
    end)

    table.insert(connections, Lighting.ChildAdded:Connect(function(obj)
        if active and not disposed and obj:IsA("Sky") and obj.Name ~= skyName then
            task.defer(function()
                if active and not disposed then applySky() end
            end)
        end
    end))

    table.insert(connections, Lighting.ChildRemoved:Connect(function(obj)
        if active and not disposed and obj:IsA("Sky") and obj.Name ~= skyName then
            task.defer(function()
                if active and not disposed then applySky() end
            end)
        end
    end))

    local player = Players.LocalPlayer
    if player then
        table.insert(connections, player.CharacterAdded:Connect(function()
            task.delay(0.5, function()
                if active and not disposed then applySky() end
            end)
        end))
    end

    return enqueue
end

--// BATCH REAPPLICATION
--// Rechecks matching objects in small batches; cached assets are reused.
local BATCH_SIZE = 8
local BATCH_DELAY = 0.10
local REAPPLY_INTERVAL = 3

local function batchReapply()
    if not active or disposed or batchBusy then return end
    batchBusy = true

    local success, err = pcall(function()
        local descendants = game:GetDescendants()
        local batch = {}

        for _, obj in ipairs(descendants) do
            if not active or disposed then break end

            local prop = propertyOf(obj)
            if prop then
                local ok, current = pcall(function() return obj[prop] end)
                if ok then
                    local id = normalizeId(current)
                    local custom = (obj:IsA("Decal") or obj:IsA("Texture"))
                        and id == CUSTOM_TEXTURE_ID

                    if map[id] or custom then
                        batch[#batch + 1] = {obj=obj, prop=prop}
                    end
                end
            end
        end

        for i = 1, #batch, BATCH_SIZE do
            if not active or disposed then break end

            for j = i, math.min(i + BATCH_SIZE - 1, #batch) do
                local item = batch[j]
                if item.obj and item.obj.Parent then
                    replaceObject(item.obj, item.prop)
                end
            end

            task.wait(BATCH_DELAY)
        end
    end)

    batchBusy = false
    if not success then
        stats.failed = stats.failed + 1
        log("Batch reapplication error: " .. tostring(err))
    end
end

local function startBatchReapplication()
    task.spawn(function()
        while active and not disposed do
            task.wait(REAPPLY_INTERVAL)
            if active and not disposed then
                task.spawn(batchReapply)
            end
        end
    end)
end

local function startPack()
    if busy or active or disposed then return end
    busy = true

    task.spawn(function()
        local success, err = pcall(function()
            log("Fast-loading YAKUB V3 assets...")

            local preloadQueue = {}
            for _, rule in ipairs(Rules) do
                if rule.enabled then
                    preloadQueue[#preloadQueue + 1] = rule
                end
            end

            local nextRule = 1
            local preloadWorkers = 6
            local preloadDone = 0

            for _ = 1, math.min(preloadWorkers, #preloadQueue) do
                task.spawn(function()
                    while true do
                        local index = nextRule
                        nextRule = nextRule + 1
                        local rule = preloadQueue[index]
                        if not rule then break end

                        local ok, assetErr = pcall(localAsset, rule)
                        if not ok then
                            stats.failed = stats.failed + 1
                            log("Asset " .. rule.name .. ": " .. tostring(assetErr))
                        end
                        preloadDone = preloadDone + 1
                    end
                end)
            end

            while preloadDone < #preloadQueue do task.wait() end

            active = true
            local enqueue = startWatch()
            applySky()

            local descendants = game:GetDescendants()
            for i, obj in ipairs(descendants) do
                if not active or disposed then break end
                watchObject(obj, enqueue)
                if i % 500 == 0 then task.wait() end
            end

            --// Start periodic batch reapplication after the first scan.
            startBatchReapplication()
        end)

        busy = false

        if not success then
            stats.failed = stats.failed + 1
            log("Startup error: " .. tostring(err))
        end

        log("YAKUB V3 loaded | Matched: " .. stats.matched ..
            " | Changed: " .. stats.changed ..
            " | Errors: " .. stats.failed)

        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title="YAKUB V3",
                Text="KnifePolice SFX + sky + textures loaded",
                Duration=5
            })
        end)
    end)
end

startPack()
