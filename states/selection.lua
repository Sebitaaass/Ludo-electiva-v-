-- states/selection.lua
-- Pantalla de selección de jugadores (2-4)

local Helpers = require("utils.helpers")

local Selection = {}

local selectedCount = 4
local buttons = {}
local countButtons = {}
local titleFont, bodyFont, btnFont, bigFont
local fadeAlpha = 1

function Selection:enter(data)
    titleFont = love.graphics.newFont(40)
    bodyFont  = love.graphics.newFont(18)
    btnFont   = love.graphics.newFont(22)
    bigFont   = love.graphics.newFont(32)

    selectedCount = 4
    fadeAlpha = 1

    -- Botones de cantidad
    countButtons = {}
    for i = 2, 4 do
        local bw, bh = 80, 80
        local cx = 640 - 140 + (i - 2) * 140
        countButtons[i] = {
            x = cx, y = 340, w = bw, h = bh,
            value = i, hover = false, hoverAnim = 0,
        }
    end

    -- Botón comenzar
    local bw, bh = 260, 55
    local cx = 640 - bw / 2
    buttons = {}
    buttons.start = Helpers.newButton("▶  Comenzar", cx, 530, bw, bh, {
        font = btnFont,
        color = {0.15, 0.55, 0.30},
        hoverColor = {0.20, 0.70, 0.40},
        onClick = function()
            if _G.StateManager then
                _G.StateManager:switch("game", {playerCount = selectedCount})
            end
        end
    })

    buttons.back = Helpers.newButton("←  Volver", cx, 605, bw, bh, {
        font = btnFont,
        color = {0.45, 0.45, 0.55},
        hoverColor = {0.55, 0.55, 0.65},
        onClick = function()
            if _G.StateManager then
                _G.StateManager:switch("menu")
            end
        end
    })
end

function Selection:update(dt)
    -- Fade in
    if fadeAlpha > 0 then
        fadeAlpha = math.max(0, fadeAlpha - dt * 2.5)
    end

    local mx, my = love.mouse.getPosition()
    for _, cb in pairs(countButtons) do
        cb.hover = Helpers.pointInRect(mx, my, cb.x, cb.y, cb.w, cb.h)
        local target = (cb.hover or cb.value == selectedCount) and 1 or 0
        cb.hoverAnim = Helpers.lerp(cb.hoverAnim, target, dt * 10)
    end

    for _, btn in pairs(buttons) do
        btn:update(dt)
    end
end

function Selection:draw()
    -- Fondo
    love.graphics.setColor(Helpers.colors.bg)
    love.graphics.rectangle("fill", 0, 0, 1280, 720)

    -- Decoración
    love.graphics.setColor(1, 1, 1, 0.03)
    love.graphics.circle("fill", 640, 360, 300)

    -- Título
    Helpers.drawCenteredText("Selección de Jugadores", 80, titleFont, {0.95, 0.80, 0.20})

    -- Descripción
    Helpers.drawCenteredText("Modo: Jugador vs Jugador (Local)", 145, bodyFont, {0.65, 0.65, 0.75})

    -- Subtítulo
    Helpers.drawCenteredText("¿Cuántos jugadores?", 270, btnFont, Helpers.colors.white)

    -- Botones de cantidad
    for _, cb in pairs(countButtons) do
        local isSelected = (cb.value == selectedCount)
        local t = cb.hoverAnim

        -- Sombra
        love.graphics.setColor(0, 0, 0, 0.2)
        love.graphics.rectangle("fill", cb.x + 3, cb.y + 3, cb.w, cb.h, 12)

        -- Fondo
        if isSelected then
            love.graphics.setColor(0.25, 0.60, 0.95, 0.8 + t * 0.2)
        else
            love.graphics.setColor(0.25, 0.25, 0.35, 0.6 + t * 0.3)
        end
        love.graphics.rectangle("fill", cb.x, cb.y, cb.w, cb.h, 12)

        -- Borde
        if isSelected then
            love.graphics.setColor(0.5, 0.8, 1, 0.8)
        else
            love.graphics.setColor(0.5, 0.5, 0.6, 0.3 + t * 0.3)
        end
        love.graphics.setLineWidth(2)
        love.graphics.rectangle("line", cb.x, cb.y, cb.w, cb.h, 12)
        love.graphics.setLineWidth(1)

        -- Número
        love.graphics.setFont(bigFont)
        love.graphics.setColor(1, 1, 1)
        local text = tostring(cb.value)
        local tw = bigFont:getWidth(text)
        local th = bigFont:getHeight()
        love.graphics.print(text,
            math.floor(cb.x + (cb.w - tw) / 2),
            math.floor(cb.y + (cb.h - th) / 2))
    end

    -- Preview de colores activos
    local colorOrder = Helpers.turnOrder
    local previewY = 455
    local startX = 640 - (selectedCount * 50) / 2
    for i = 1, selectedCount do
        local color = colorOrder[i]
        local c = Helpers.colors[color]
        local cx = startX + (i - 1) * 50 + 15
        love.graphics.setColor(c[1], c[2], c[3], 0.9)
        love.graphics.circle("fill", cx, previewY, 14)
        love.graphics.setColor(1, 1, 1, 0.3)
        love.graphics.circle("fill", cx - 3, previewY - 3, 6)
        -- Nombre
        love.graphics.setFont(bodyFont)
        love.graphics.setColor(c[1], c[2], c[3], 0.8)
        local name = Helpers.colorNames[color]
        local nw = bodyFont:getWidth(name)
        love.graphics.print(name, cx - nw/2, previewY + 20)
    end

    -- Botones
    for _, btn in pairs(buttons) do
        btn:draw()
    end

    -- Fade
    if fadeAlpha > 0 then
        love.graphics.setColor(0, 0, 0, fadeAlpha)
        love.graphics.rectangle("fill", 0, 0, 1280, 720)
    end
end

function Selection:mousepressed(x, y, button)
    if button == 1 then
        for _, cb in pairs(countButtons) do
            if cb.hover then
                selectedCount = cb.value
            end
        end
    end
    for _, btn in pairs(buttons) do
        btn:mousepressed(x, y, button)
    end
end

function Selection:keypressed(key)
    if key == "escape" then
        if _G.StateManager then
            _G.StateManager:switch("menu")
        end
    end
end

return Selection
