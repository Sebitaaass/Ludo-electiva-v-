-- states/menu.lua
-- Pantalla de inicio con título, botones y fondo animado

local Helpers = require("utils.helpers")

local Menu = {}

local buttons = {}
local titleFont, subtitleFont, btnFont
local bgHue = 0
local fadeAlpha = 1  -- para transición de entrada
local particles = {}

function Menu:enter(data)
    -- Fuentes
    titleFont    = love.graphics.newFont(56)
    subtitleFont = love.graphics.newFont(20)
    btnFont      = love.graphics.newFont(22)

    fadeAlpha = 1

    -- Crear partículas decorativas
    particles = {}
    for i = 1, 40 do
        table.insert(particles, {
            x = math.random(0, 1280),
            y = math.random(0, 720),
            r = math.random(2, 6),
            speed = math.random(10, 40),
            alpha = math.random(10, 40) / 100,
            color = Helpers.turnOrder[math.random(1, 4)],
        })
    end

    -- Botones
    local bw, bh = 260, 55
    local cx = 640 - bw / 2

    buttons = {}
    buttons.play = Helpers.newButton("🎮  Jugar", cx, 400, bw, bh, {
        font = btnFont,
        color = {0.15, 0.55, 0.30},
        hoverColor = {0.20, 0.70, 0.40},
        onClick = function()
            if _G.StateManager then
                _G.StateManager:switch("selection")
            end
        end
    })

    buttons.exit = Helpers.newButton("✖  Salir", cx, 475, bw, bh, {
        font = btnFont,
        color = {0.65, 0.18, 0.18},
        hoverColor = {0.80, 0.25, 0.25},
        onClick = function()
            love.event.quit()
        end
    })
end

function Menu:update(dt)
    -- Fondo animado
    bgHue = (bgHue + dt * 0.02) % 1

    -- Fade in
    if fadeAlpha > 0 then
        fadeAlpha = math.max(0, fadeAlpha - dt * 2)
    end

    -- Partículas
    for _, p in ipairs(particles) do
        p.y = p.y - p.speed * dt
        if p.y < -10 then
            p.y = 730
            p.x = math.random(0, 1280)
        end
    end

    -- Botones
    for _, btn in pairs(buttons) do
        btn:update(dt)
    end
end

function Menu:draw()
    -- Fondo con gradiente
    local r, g, b = Helpers.colors.bg[1], Helpers.colors.bg[2], Helpers.colors.bg[3]
    love.graphics.setColor(r, g, b)
    love.graphics.rectangle("fill", 0, 0, 1280, 720)

    -- Gradiente sutil
    for i = 0, 720, 4 do
        local t = i / 720
        love.graphics.setColor(
            r + 0.08 * math.sin(bgHue * math.pi * 2 + t * 3),
            g + 0.06 * math.cos(bgHue * math.pi * 2 + t * 2),
            b + 0.10 * math.sin(bgHue * math.pi * 2 + t),
            0.3
        )
        love.graphics.rectangle("fill", 0, i, 1280, 4)
    end

    -- Partículas
    for _, p in ipairs(particles) do
        local c = Helpers.colors[p.color]
        love.graphics.setColor(c[1], c[2], c[3], p.alpha)
        love.graphics.circle("fill", p.x, p.y, p.r)
    end

    -- Decoración circular detrás del título
    love.graphics.setColor(1, 1, 1, 0.04)
    love.graphics.circle("fill", 640, 280, 200)
    love.graphics.circle("fill", 640, 280, 160)

    -- Título
    love.graphics.setFont(titleFont)
    local title = "LUDO"
    local tw = titleFont:getWidth(title)
    -- Sombra
    love.graphics.setColor(0, 0, 0, 0.5)
    love.graphics.print(title, math.floor(640 - tw/2) + 3, 183)
    -- Texto principal con color
    love.graphics.setColor(0.95, 0.80, 0.20)
    love.graphics.print(title, math.floor(640 - tw/2), 180)

    -- Subtítulo
    love.graphics.setFont(subtitleFont)
    Helpers.drawCenteredText("Electviva Edition", 250, subtitleFont, {0.7, 0.7, 0.8, 0.8})

    -- Fichas decorativas
    local dcolors = {"red", "green", "yellow", "blue"}
    local startX = 640 - 90
    for i, color in ipairs(dcolors) do
        local cx = startX + (i - 1) * 60
        local cy = 320
        local c = Helpers.colors[color]
        love.graphics.setColor(c[1], c[2], c[3], 0.8)
        love.graphics.circle("fill", cx, cy, 16)
        love.graphics.setColor(1, 1, 1, 0.3)
        love.graphics.circle("fill", cx - 3, cy - 3, 7)
    end

    -- Botones
    for _, btn in pairs(buttons) do
        btn:draw()
    end

    -- Créditos
    love.graphics.setFont(subtitleFont)
    Helpers.drawCenteredText("Hecho con LÖVE 2D  ❤", 670, subtitleFont, {0.5, 0.5, 0.6, 0.5})

    -- Fade overlay
    if fadeAlpha > 0 then
        love.graphics.setColor(0, 0, 0, fadeAlpha)
        love.graphics.rectangle("fill", 0, 0, 1280, 720)
    end
end

function Menu:mousepressed(x, y, button)
    for _, btn in pairs(buttons) do
        btn:mousepressed(x, y, button)
    end
end

function Menu:keypressed(key)
    if key == "escape" then
        love.event.quit()
    end
end

return Menu
