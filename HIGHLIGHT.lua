-- TENMASKI HIGHLIGHT OUTLINE (ТОЛЬКО ОБВОДКА)

local players = game:GetService("Players")
local localPlayer = players.LocalPlayer
local runService = game:GetService("RunService")

-- ========== НАСТРОЙКИ ==========
local settings = {
    enabled = true,
    outlineThickness = 2,      -- толщина обводки
    outlineTransparency = 0,    -- прозрачность (0 = видно, 1 = невидимо)
    
    -- Цвета для разных ситуаций
    colors = {
        enemy = Color3.new(1, 0, 0),     -- красный для врагов
        ally = Color3.new(0, 0, 1),       -- синий для союзников
        neutral = Color3.new(1, 1, 0),    -- желтый для нейтральных
        teamColor = true,                  -- использовать цвет команды врага
    }
}

-- ========== ХРАНИЛИЩЕ ==========
local outlines = {}

-- ========== ФУНКЦИЯ ПОЛУЧЕНИЯ ЦВЕТА ==========
local function getOutlineColor(player)
    -- Если нет команды у игрока
    if not player.Team then
        return settings.colors.neutral
    end
    
    -- Если есть команда у локального игрока
    if localPlayer.Team then
        if localPlayer.Team == player.Team then
            return settings.colors.ally  -- союзник
        else
            if settings.colors.teamColor then
                return player.Team.TeamColor.Color  -- цвет команды врага
            else
                return settings.colors.enemy  -- фиксированный красный
            end
        end
    end
    
    -- Если у локального игрока нет команды
    return settings.colors.enemy
end

-- ========== СОЗДАНИЕ OUTLINE ==========
local function createOutline(player)
    if player == localPlayer then return end
    
    local function updateOutline()
        local character = player.Character
        if not character then return end
        
        -- Удаляем старую обводку
        local oldOutline = character:FindFirstChild("OutlineHighlight")
        if oldOutline then
            oldOutline:Destroy()
        end
        
        -- Создаем Highlight только для обводки
        local outline = Instance.new("Highlight")
        outline.Name = "OutlineHighlight"
        outline.Parent = character
        
        -- Убираем заливку, оставляем только обводку
        outline.FillTransparency = 1  -- полностью прозрачная заливка
        outline.OutlineColor = getOutlineColor(player)
        outline.OutlineTransparency = settings.outlineTransparency
        
        -- Делаем обводку толще (через DepthMode)
        outline.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop  -- всегда видно
        
        -- Сохраняем в хранилище
        outlines[player] = outline
    end
    
    -- Обновляем при появлении персонажа
    player.CharacterAdded:Connect(function()
        task.wait(0.5)
        updateOutline()
    end)
    
    -- Обновляем при смене команды
    player:GetPropertyChangedSignal("Team"):Connect(function()
        if outlines[player] then
            outlines[player].OutlineColor = getOutlineColor(player)
        end
    end)
    
    -- Если персонаж уже есть
    if player.Character then
        updateOutline()
    end
end

-- ========== УДАЛЕНИЕ ==========
local function removeOutline(player)
    if outlines[player] then
        outlines[player]:Destroy()
        outlines[player] = nil
    end
end

-- Создаем для всех игроков
for _, player in ipairs(players:GetPlayers()) do
    createOutline(player)
end

players.PlayerAdded:Connect(createOutline)
players.PlayerRemoving:Connect(removeOutline)

-- Обновляем при смене команды у локального игрока
localPlayer:GetPropertyChangedSignal("Team"):Connect(function()
    for _, player in ipairs(players:GetPlayers()) do
        if player ~= localPlayer and outlines[player] then
            outlines[player].OutlineColor = getOutlineColor(player)
        end
    end
end)

-- ========== API ==========
local Outline = {}

function Outline:Toggle()
    settings.enabled = not settings.enabled
    for _, outline in pairs(outlines) do
        outline.Enabled = settings.enabled
    end
    return settings.enabled
end

function Outline:SetThickness(thickness)
    settings.outlineThickness = thickness
    -- В Highlight нет прямой настройки толщины,
    -- но можно использовать DepthMode для эффекта
end

function Outline:SetTransparency(transparency)
    settings.outlineTransparency = transparency
    for _, outline in pairs(outlines) do
        outline.OutlineTransparency = transparency
    end
end

function Outline:SetEnemyColor(color)
    settings.colors.enemy = color
    -- Обновляем всех врагов
    for player, outline in pairs(outlines) do
        if localPlayer.Team and player.Team and localPlayer.Team ~= player.Team then
            outline.OutlineColor = getOutlineColor(player)
        end
    end
end

function Outline:SetAllyColor(color)
    settings.colors.ally = color
    for player, outline in pairs(outlines) do
        if localPlayer.Team and player.Team and localPlayer.Team == player.Team then
            outline.OutlineColor = getOutlineColor(player)
        end
    end
end

function Outline:SetTeamColor(state)
    settings.colors.teamColor = state
    -- Обновляем всех
    for player, outline in pairs(outlines) do
        outline.OutlineColor = getOutlineColor(player)
    end
end

return Outline
