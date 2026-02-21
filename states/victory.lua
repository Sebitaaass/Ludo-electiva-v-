-- states/victory.lua
-- Pantalla de victoria con confeti y opciones

local Helpers = require("utils.helpers")

local Victory = {}

local winnerColor = "red"
local buttons = {}
local titleFont, bodyFont, btnFont, bigFont
local confetti = {}
local fadeAlpha = 1
local timer = 0

function Victory:enter(data)
    winnerColor = data and data.winner or "red"
    titleFont = love.graphics.newFont(48)
    bodyFont  = love.graphics.newFont(22)
    btnFont   = love.graphics.newFont(22)
    bigFont   = love.graphics.newFont(64)

    fadeAlpha = 1
    timer = 0

    -- Crear confeti
    confetti = {}
    for i = 1, 120 do
        table.insert(confetti, {
            x = math.random(0, 1280),
            y = math.random(-720, 0),
            w = math.random(4, 10),
            h = math.random(8, 16),
            speed = math.random(80, 220),
            rot = math.random() * math.pi * 2,
            rotSpeed = (math.random() - 0.5) * 6,
            color = Helpers.turnOrder[math.random(1, 4)],
            drift = (math.random() - 0.5) * 40,
        })
    end

    -- Botones
    local bw, bh = 260, 55
    local cx = 640 - bw / 2

    buttons = {}
    buttons.restart = Helpers.newButton("🔄  Reiniciar", cx, 500, bw, bh, {
        font = btnFont,
        color = {0.15, 0.55, 0.30},
        hoverColor = {0.20, 0.70, 0.40},
        onClick = function()
            if _G.StateManager then
                _G.StateManager:switch("selection")
            end
        end
    })

    buttons.menu = Helpers.newButton("🏠  Volver al Menú", cx, 575, bw, bh, {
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

function Victory:update(dt)
    timer = timer + dt

    if fadeAlpha > 0 then
        fadeAlpha = math.max(0, fadeAlpha - dt * 2)
    end

    -- Actualizar confeti
    for _, c in ipairs(confetti) do
        c.y = c.y + c.speed * dt
        c.x = c.x + c.drift * dt
        c.rot = c.rot + c.rotSpeed * dt
        if c.y > 740 then
            c.y = math.random(-50, -10)
            c.x = math.random(0, 1280)
        end
    end

    for _, btn in pairs(buttons) do
        btn:update(dt)
    end
end

function Victory:draw()
    -- Fondo oscuro
    love.graphics.setColor(0.08, 0.08, 0.14)
    love.graphics.rectangle("fill", 0, 0, 1280, 720)

    -- Resplandor del color ganador
    local c = Helpers.colors[winnerColor]
    love.graphics.setColor(c[1], c[2], c[3], 0.08 + math.sin(timer * 2) * 0.04)
    love.graphics.circle("fill", 640, 300, 350)

    -- Confeti
    for _, conf in ipairs(confetti) do
        local cc = Helpers.colors[conf.color]
        love.graphics.setColor(cc[1], cc[2], cc[3], 0.85)
        love.graphics.push()
        love.graphics.translate(conf.x, conf.y)
        love.graphics.rotate(conf.rot)
        love.graphics.rectangle("fill", -conf.w/2, -conf.h/2, conf.w, conf.h, 2)
        love.graphics.pop()
    end

    -- Trofeo emoji
    love.graphics.setFont(bigFont)
    local trophy = "🏆"
    local tw = bigFont:getWidth(trophy)
    love.graphics.setColor(1, 1, 1)
    love.graphics.print(trophy, math.floor(640 - tw/2), 120)

    -- Texto de victoria
    love.graphics.setFont(titleFont)
    local winText = "¡Victoria!"
    local wtw = titleFont:getWidth(winText)
    -- Sombra
    love.graphics.setColor(0, 0, 0, 0.5)
    love.graphics.print(winText, math.floor(640 - wtw/2) + 3, 213)
    -- Color del ganador
    love.graphics.setColor(c[1], c[2], c[3])
    love.graphics.print(winText, math.floor(640 - wtw/2), 210)

    -- Nombre del ganador
    love.graphics.setFont(bodyFont)
    local name = "Jugador " .. Helpers.colorNames[winnerColor] .. " gana la partida"
    Helpers.drawCenteredText(name, 280, bodyFont, {1, 1, 1, 0.9})

    -- Ficha decorativa del ganador
    love.graphics.setColor(c[1], c[2], c[3])
    love.graphics.circle("fill", 640, 360, 30)
    love.graphics.setColor(1, 1, 1, 0.35)
    love.graphics.circle("fill", 632, 352, 12)
    local darkKey = winnerColor .. "Dark"
    local dc = Helpers.colors[darkKey] or {0, 0, 0}
    love.graphics.setColor(dc[1], dc[2], dc[3])
    love.graphics.setLineWidth(3)
    love.graphics.circle("line", 640, 360, 30)
    love.graphics.setLineWidth(1)

    -- Sombra del texto estrella
    love.graphics.setColor(1, 0.85, 0.2, 0.6 + math.sin(timer * 3) * 0.3)
    local stars = "★ ★ ★"
    local sw = bodyFont:getWidth(stars)
    love.graphics.print(stars, math.floor(640 - sw/2), 410)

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

function Victory:mousepressed(x, y, button)
    for _, btn in pairs(buttons) do
        btn:mousepressed(x, y, button)
    end
end

function Victory:keypressed(key)
    if key == "escape" then
        if _G.StateManager then
            _G.StateManager:switch("menu")
        end
    end
end

return Victory
