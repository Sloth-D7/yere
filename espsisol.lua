-- Xmas2026 dia 07 - V5 FINAL: farm + highlight + teleporte + speed + contador
if _G.__XMAS_D07_LOOP then
    _G.__XMAS_D07_LOOP.parar = true
    task.wait(0.5)
    if _G.__XMAS_D07_LOOP.gui then
        pcall(function() _G.__XMAS_D07_LOOP.gui:Destroy() end)
    end
end

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer

local DIA = 7
local KEY = ("Xmas2026D%02d"):format(DIA)
local TAG = KEY .. "Pickup"
local MAX = 20   -- 20 ornamentos + a estrela (indice 8)

local ESTADO = { parar = false, gui = nil, farm = true, speedOn = false, speed = 70, base = 16 }
_G.__XMAS_D07_LOOP = ESTADO

-- ================= HELPERS DE BIT =================
local function contar(n)
    local c = 0
    n = tonumber(n) or 0
    while n ~= 0 do
        n = bit32.band(n, n - 1)
        c = c + 1
    end
    return c
end

local function tem(n, i)
    return bit32.btest(tonumber(n) or 0, bit32.lshift(1, i - 1))
end

-- ================= COR REAL DO DIA =================
local function corDoDia()
    local trees = ReplicatedStorage:FindFirstChild("XmasQuestTrees")
    if trees then
        for _, r in ipairs(trees:GetChildren()) do
            if r:IsA("RemoteEvent") and r:GetAttribute("QuestDay") == DIA then
                return r:GetAttribute("RingColor") or Color3.fromRGB(255, 222, 111)
            end
        end
    end
    return Color3.fromRGB(255, 222, 111)
end

-- ================= HIGHLIGHT =================
local pasta = workspace:FindFirstChild("MeuHighlightXmas")
if not pasta then
    pasta = Instance.new("Folder")
    pasta.Name = "MeuHighlightXmas"
    pasta.Parent = workspace
end

local marcados = {}
local function marcar(parte)
    if marcados[parte] then return end
    marcados[parte] = true
    local h = Instance.new("Highlight")
    h.Name = "HL_" .. parte.Name
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.FillColor = corDoDia()
    h.FillTransparency = 0.55          -- baixo o suficiente pro modelo aparecer
    h.OutlineColor = Color3.new(1, 1, 1)
    h.OutlineTransparency = 0
    h.Adornee = parte
    h.Parent = pasta
end

local function visivel(parte)
    if not parte:IsDescendantOf(workspace) then return false end
    if parte.Transparency >= 1 then return false end
    if parte.LocalTransparencyModifier >= 1 then return false end
    return true
end

local function listar()
    local out = {}
    for _, v in ipairs(CollectionService:GetTagged(TAG)) do
        local base = v:FindFirstChildWhichIsA("BasePart", true)
        if base and visivel(base) then
            marcar(base)
            table.insert(out, {obj = v, base = base, id = tonumber(v:GetAttribute("OrnamentId"))})
        end
    end
    return out
end

-- ================= SPEED =================
local function aplicarSpeed()
    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    hum.WalkSpeed = ESTADO.speedOn and ESTADO.speed or ESTADO.base
end

LP.CharacterAdded:Connect(function()
    task.wait(1)
    aplicarSpeed()
end)

-- ================= GUI =================
local gui = Instance.new("ScreenGui")
gui.Name = "XmasD07_HUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999999
gui.Parent = (gethui and gethui()) or LP:WaitForChild("PlayerGui")
ESTADO.gui = gui

local painel = Instance.new("Frame")
painel.Size = UDim2.new(0, 310, 0, 232)
painel.Position = UDim2.new(0, 16, 0, 120)
painel.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
painel.BackgroundTransparency = 0.12
painel.BorderSizePixel = 0
painel.Active = true
painel.Draggable = true
painel.Parent = gui

local uc = Instance.new("UICorner")
uc.CornerRadius = UDim.new(0, 8)
uc.Parent = painel

local titulo = Instance.new("TextLabel")
titulo.Size = UDim2.new(1, -20, 0, 20)
titulo.Position = UDim2.new(0, 10, 0, 4)
titulo.BackgroundTransparency = 1
titulo.TextColor3 = Color3.fromRGB(255, 220, 120)
titulo.Font = Enum.Font.GothamBold
titulo.TextSize = 14
titulo.TextXAlignment = Enum.TextXAlignment.Left
titulo.Text = "CONCLUINDO A ARVORE DO DIA " .. DIA
titulo.Parent = painel

-- contador grande igual o do jogo
local contador = Instance.new("TextLabel")
contador.Size = UDim2.new(1, -20, 0, 28)
contador.Position = UDim2.new(0, 10, 0, 24)
contador.BackgroundTransparency = 1
contador.TextColor3 = Color3.fromRGB(255, 205, 60)
contador.Font = Enum.Font.GothamBlack
contador.TextSize = 22
contador.TextXAlignment = Enum.TextXAlignment.Left
contador.Text = "0/" .. MAX
contador.Parent = painel

local relogio = Instance.new("TextLabel")
relogio.Size = UDim2.new(1, -20, 0, 20)
relogio.Position = UDim2.new(0, 10, 0, 52)
relogio.BackgroundTransparency = 1
relogio.TextColor3 = Color3.fromRGB(230, 230, 230)
relogio.Font = Enum.Font.GothamBold
relogio.TextSize = 13
relogio.TextXAlignment = Enum.TextXAlignment.Left
relogio.Text = "NEXT ORNAMENT IN --:--"
relogio.Parent = painel

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 44)
status.Position = UDim2.new(0, 10, 0, 74)
status.BackgroundTransparency = 1
status.TextColor3 = Color3.fromRGB(150, 220, 255)
status.Font = Enum.Font.Code
status.TextSize = 13
status.TextXAlignment = Enum.TextXAlignment.Left
status.TextYAlignment = Enum.TextYAlignment.Top
status.Text = "iniciando..."
status.Parent = painel

local function botaoNovo(txt, x, y, w, cor)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, w, 0, 28)
    b.Position = UDim2.new(0, x, 0, y)
    b.BackgroundColor3 = cor
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Text = txt
    b.Parent = painel
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = b
    return b
end

local bFarm  = botaoNovo("FARM: ON", 10, 122, 142, Color3.fromRGB(40, 170, 90))
local bSpeed = botaoNovo("SPEED: OFF", 158, 122, 142, Color3.fromRGB(190, 55, 55))
local bMenos = botaoNovo("-", 10, 156, 42, Color3.fromRGB(60, 60, 70))
local bMais  = botaoNovo("+", 58, 156, 42, Color3.fromRGB(60, 60, 70))

local lblSpeed = Instance.new("TextLabel")
lblSpeed.Size = UDim2.new(0, 186, 0, 28)
lblSpeed.Position = UDim2.new(0, 106, 0, 156)
lblSpeed.BackgroundTransparency = 1
lblSpeed.TextColor3 = Color3.fromRGB(255, 220, 120)
lblSpeed.Font = Enum.Font.Code
lblSpeed.TextSize = 14
lblSpeed.TextXAlignment = Enum.TextXAlignment.Left
lblSpeed.Text = "speed: " .. ESTADO.speed
lblSpeed.Parent = painel

local bFechar = botaoNovo("FECHAR (mata tudo)", 10, 192, 290, Color3.fromRGB(60, 60, 70))

local function pintar()
    bFarm.BackgroundColor3  = ESTADO.farm and Color3.fromRGB(40, 170, 90) or Color3.fromRGB(190, 55, 55)
    bFarm.Text              = ESTADO.farm and "FARM: ON" or "FARM: OFF"
    bSpeed.BackgroundColor3 = ESTADO.speedOn and Color3.fromRGB(40, 170, 90) or Color3.fromRGB(190, 55, 55)
    bSpeed.Text             = ESTADO.speedOn and "SPEED: ON" or "SPEED: OFF"
    lblSpeed.Text           = "speed: " .. ESTADO.speed
end

bFarm.MouseButton1Click:Connect(function()
    ESTADO.farm = not ESTADO.farm
    pintar()
end)

bSpeed.MouseButton1Click:Connect(function()
    ESTADO.speedOn = not ESTADO.speedOn
    aplicarSpeed()
    pintar()
end)

bMenos.MouseButton1Click:Connect(function()
    ESTADO.speed = math.max(16, ESTADO.speed - 10)
    aplicarSpeed(); pintar()
end)

bMais.MouseButton1Click:Connect(function()
    ESTADO.speed = math.min(250, ESTADO.speed + 10)
    aplicarSpeed(); pintar()
end)

bFechar.MouseButton1Click:Connect(function()
    ESTADO.parar = true
    ESTADO.speedOn = false
    aplicarSpeed()
    if gui then gui:Destroy() end
    local p = workspace:FindFirstChild("MeuHighlightXmas")
    if p then p:Destroy() end
end)

pintar()

-- ================= LOOP =================
task.spawn(function()
    local ultimoAlvo, ultimoTempo = nil, 0

    while not ESTADO.parar do
        local lista = listar()
        local recogidos = LP:GetAttribute(KEY .. "Recogidos")
        local libres    = LP:GetAttribute(KEY .. "Libres")
        local activo    = tonumber(LP:GetAttribute("AdvientoDiaActivo")) == DIA

        -- quantos bits de Libres ainda nao foram pegos = os que faltam
        local faltando = contar(bit32.band(tonumber(libres) or 0, bit32.bnot(tonumber(recogidos) or 0)))
        local pegos = contar(recogidos)

        if contador and contador.Parent then
            contador.Text = string.format("%d/%d", pegos, MAX)
        end

        -- relogio: Inicio + Liberados * Intervalo - agora
        if relogio and relogio.Parent then
            local tree
            local trees = ReplicatedStorage:FindFirstChild("XmasQuestTrees")
            if trees then
                for _, r in ipairs(trees:GetChildren()) do
                    if r:IsA("RemoteEvent") and r:GetAttribute("QuestDay") == DIA then
                        tree = r
                        break
                    end
                end
            end

            local inicio  = tonumber(LP:GetAttribute(KEY .. "Inicio"))
            local livres  = tonumber(LP:GetAttribute(KEY .. "Liberados"))
            local intervalo = tree and tonumber(tree:GetAttribute("Intervalo"))
            local reloj   = tree and tree:GetAttribute("Reloj") == true

            if not reloj and inicio and livres and intervalo and livres < MAX then
                local seg = math.max(0, math.ceil(inicio + livres * intervalo - workspace:GetServerTimeNow()))
                relogio.Text = string.format("NEXT ORNAMENT IN %d:%02d", seg // 60, seg % 60)
            elseif reloj then
                relogio.Text = "TODOS LIBERADOS"
            elseif faltando > 0 then
                relogio.Text = "FOLLOW THE HIGHLIGHTS!"
            else
                relogio.Text = "RETURN TO THE TREE"
            end
        end

        if status and status.Parent then
            status.Text = string.format(
                "dia ativo: %s | faltam: %d\nvisiveis na tag: %d\nfarm: %s",
                tostring(activo), faltando, #lista,
                ESTADO.farm and "teleportando" or "parado"
            )
        end

        -- speed reaplica se o jogo resetar
        if ESTADO.speedOn then
            local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.WalkSpeed ~= ESTADO.speed then
                hum.WalkSpeed = ESTADO.speed
            end
        end

        -- teleporte pro pickup visivel mais proximo que ainda nao peguei
        if ESTADO.farm and #lista > 0 then
            local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                local ordenado = {}
                for _, p in ipairs(lista) do
                    local id = p.id or 1
                    if not tem(recogidos, id) then
                        table.insert(ordenado, {p = p, d = (p.base.Position - hrp.Position).Magnitude})
                    end
                end
                table.sort(ordenado, function(a, b) return a.d < b.d end)
                local alvo = ordenado[1]
                if alvo and alvo.d > 6 then
                    local novo = (alvo.p.base ~= ultimoAlvo) or (tick() - ultimoTempo > 2.5)
                    if novo then
                        hrp.CFrame = alvo.p.base.CFrame + Vector3.new(0, 3, 0)
                        ultimoAlvo = alvo.p.base
                        ultimoTempo = tick()
                    end
                end
            end
        end

        task.wait(0.35)
    end
end)

UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.RightControl then
        ESTADO.farm = not ESTADO.farm
        pintar()
    elseif i.KeyCode == Enum.KeyCode.RightShift then
        ESTADO.speedOn = not ESTADO.speedOn
        aplicarSpeed()
        pintar()
    end
end)
