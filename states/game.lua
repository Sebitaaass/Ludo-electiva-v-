-- states/game.lua
-- Estado principal del juego: tablero, turnos, reglas de Ludo

local Helpers = require("utils.helpers")
local Board   = require("objects.board")
local Dice    = require("objects.dice")
local Player  = require("objects.player")

local Game = {}

local board, dice
local players = {}
local turnOrder = {}
local currentTurnIdx = 1
local currentColor = ""

-- Fases: "roll", "select", "animate", "next"
local phase = "roll"
local diceResult = 0
local selectedPiece = nil
local movablePieces = {}
local extraTurn = false
local message = ""
local messageTimer = 0
local fadeAlpha = 1

-- Fuentes
local titleFont, bodyFont, smallFont

-- Panel lateral
local PANEL_X = 740
local PANEL_W = 520

function Game:enter(data)
    titleFont = love.graphics.newFont(28)
    bodyFont  = love.graphics.newFont(18)
    smallFont = love.graphics.newFont(14)

    local playerCount = data and data.playerCount or 4
    fadeAlpha = 1

    -- Crear tablero
    board = Board.new()

    -- Crear jugadores
    players = {}
    turnOrder = {}
    for i = 1, playerCount do
        local color = Helpers.turnOrder[i]
        players[color] = Player.new(color, board)
        table.insert(turnOrder, color)
    end

    -- Dado (posición en el panel lateral)
    dice = Dice.new(PANEL_X + PANEL_W / 2, 400)
    dice:setCanRoll(true)

    -- Iniciar turno
    currentTurnIdx = 1
    currentColor = turnOrder[1]
    phase = "roll"
    diceResult = 0
    selectedPiece = nil
    movablePieces = {}
    extraTurn = false
    message = "Turno de " .. Helpers.colorNames[currentColor]
    messageTimer = 2
end

function Game:update(dt)
    -- Fade in
    if fadeAlpha > 0 then
        fadeAlpha = math.max(0, fadeAlpha - dt * 2.5)
    end

    -- Mensaje temporal
    if messageTimer > 0 then
        messageTimer = messageTimer - dt
    end

    -- Actualizar dado
    dice:update(dt)

    -- Actualizar jugadores
    for _, player in pairs(players) do
        player:update(dt)
    end

    -- Fase de animación: esperar a que termine el movimiento
    if phase == "animate" then
        local current = players[currentColor]
        if not current:isAnyPieceMoving() then
            -- Verificar victoria
            if current:hasWon() then
                if _G.StateManager then
                    _G.StateManager:switch("victory", {winner = currentColor})
                end
                return
            end

            -- Verificar captura
            if selectedPiece and selectedPiece.state == "active" then
                self:checkCapture(selectedPiece)
            end

            -- ¿Turno extra por sacar 6?
            if extraTurn then
                extraTurn = false
                phase = "roll"
                dice:setCanRoll(true)
                message = Helpers.colorNames[currentColor] .. " sacó 6 — ¡Turno extra!"
                messageTimer = 2
            else
                phase = "next"
            end
        end
    end

    -- Pasar al siguiente turno
    if phase == "next" then
        self:nextTurn()
    end
end

function Game:draw()
    -- Fondo
    love.graphics.setColor(Helpers.colors.bg)
    love.graphics.rectangle("fill", 0, 0, 1280, 720)

    -- Tablero
    board:draw()

    -- Fichas de todos los jugadores
    for _, color in ipairs(turnOrder) do
        local player = players[color]
        local isCurrent = (color == currentColor)
        player:draw(isCurrent, selectedPiece)
    end

    -- Resaltar fichas movibles en fase "select"
    if phase == "select" then
        for _, piece in ipairs(movablePieces) do
            local px, py = piece.x, piece.y
            love.graphics.setColor(1, 1, 1, 0.3 + math.sin(love.timer.getTime() * 5) * 0.2)
            love.graphics.setLineWidth(2)
            love.graphics.circle("line", px, py, piece.radius + 7)
            love.graphics.setLineWidth(1)
        end
    end

    -- Panel lateral
    self:drawPanel()

    -- Fade
    if fadeAlpha > 0 then
        love.graphics.setColor(0, 0, 0, fadeAlpha)
        love.graphics.rectangle("fill", 0, 0, 1280, 720)
    end
end

function Game:drawPanel()
    -- Fondo del panel
    love.graphics.setColor(0.10, 0.10, 0.16, 0.95)
    love.graphics.rectangle("fill", PANEL_X - 20, 10, PANEL_W + 10, 700, 12)
    love.graphics.setColor(0.3, 0.3, 0.4, 0.5)
    love.graphics.rectangle("line", PANEL_X - 20, 10, PANEL_W + 10, 700, 12)

    -- Título
    love.graphics.setFont(titleFont)
    Helpers.drawCenteredText("LUDO", 25, titleFont, {0.95, 0.80, 0.20})

    -- Indicador de turno actual
    local y = 80
    love.graphics.setFont(bodyFont)
    local c = Helpers.colors[currentColor]
    love.graphics.setColor(c[1], c[2], c[3])
    love.graphics.circle("fill", PANEL_X + 20, y + 10, 12)
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Turno: " .. Helpers.colorNames[currentColor], PANEL_X + 40, y)

    -- Fase actual
    y = y + 35
    love.graphics.setFont(smallFont)
    local phaseText = ""
    if phase == "roll" then
        phaseText = "Lanza el dado"
    elseif phase == "select" then
        phaseText = "Selecciona una ficha para mover"
    elseif phase == "animate" then
        phaseText = "Moviendo..."
    end
    love.graphics.setColor(0.7, 0.7, 0.8, 0.8)
    love.graphics.print(phaseText, PANEL_X + 20, y)

    -- Resultado del dado
    if diceResult > 0 then
        y = y + 25
        love.graphics.setFont(bodyFont)
        love.graphics.setColor(1, 1, 1, 0.9)
        love.graphics.print("Dado: " .. diceResult, PANEL_X + 20, y)
    end

    -- Dado visual
    dice:draw()

    -- Mensaje de evento
    if messageTimer > 0 and message ~= "" then
        love.graphics.setFont(bodyFont)
        local alpha = math.min(1, messageTimer)
        love.graphics.setColor(1, 0.9, 0.3, alpha)
        local mw = bodyFont:getWidth(message)
        love.graphics.print(message, PANEL_X + (PANEL_W - mw) / 2, 480)
    end

    -- Scoreboard
    self:drawScoreboard(530)
end

function Game:drawScoreboard(startY)
    love.graphics.setFont(bodyFont)
    local y = startY
    love.graphics.setColor(0.8, 0.8, 0.9, 0.7)
    love.graphics.print("Progreso:", PANEL_X + 20, y)
    y = y + 30

    love.graphics.setFont(smallFont)
    for _, color in ipairs(turnOrder) do
        local player = players[color]
        local c = Helpers.colors[color]
        local isCurrent = (color == currentColor)

        -- Fondo si es turno actual
        if isCurrent then
            love.graphics.setColor(c[1], c[2], c[3], 0.15)
            love.graphics.rectangle("fill", PANEL_X + 10, y - 4, PANEL_W - 40, 28, 6)
        end

        -- Icono de color
        love.graphics.setColor(c[1], c[2], c[3])
        love.graphics.circle("fill", PANEL_X + 30, y + 8, 8)

        -- Nombre
        love.graphics.setColor(1, 1, 1, 0.9)
        love.graphics.print(player.name, PANEL_X + 48, y)

        -- Fichas terminadas
        local finished = player:finishedCount()
        for fi = 1, 4 do
            local fx = PANEL_X + 160 + (fi - 1) * 22
            if fi <= finished then
                love.graphics.setColor(c[1], c[2], c[3], 0.9)
                love.graphics.circle("fill", fx, y + 8, 7)
            else
                love.graphics.setColor(0.3, 0.3, 0.4, 0.5)
                love.graphics.circle("fill", fx, y + 8, 7)
            end
            love.graphics.setColor(0.5, 0.5, 0.6, 0.4)
            love.graphics.circle("line", fx, y + 8, 7)
        end

        y = y + 34
    end
end

function Game:mousepressed(x, y, button)
    if button ~= 1 then return end

    if phase == "roll" then
        if dice:mousepressed(x, y, button) then
            dice:roll(function(value)
                diceResult = value
                self:onDiceRolled(value)
            end)
        end

    elseif phase == "select" then
        -- Intentar seleccionar una ficha movible
        for _, piece in ipairs(movablePieces) do
            if piece:containsPoint(x, y) then
                selectedPiece = piece
                self:executeMove(piece)
                return
            end
        end
    end
end

function Game:keypressed(key)
    if key == "escape" then
        if _G.StateManager then
            _G.StateManager:switch("menu")
        end
    end
end

-------------------------------------------------
-- LÓGICA DEL JUEGO
-------------------------------------------------

function Game:onDiceRolled(value)
    local current = players[currentColor]

    -- ¿Es 6? Turno extra
    if value == 6 then
        extraTurn = true
    end

    -- Obtener fichas movibles
    movablePieces = current:getMovablePieces(value)

    if #movablePieces == 0 then
        -- No puede mover: pasar turno
        message = Helpers.colorNames[currentColor] .. " no puede mover"
        messageTimer = 1.5
        if extraTurn then
            extraTurn = false
            phase = "roll"
            dice:setCanRoll(true)
        else
            phase = "next"
        end
        return
    end

    if #movablePieces == 1 then
        -- Solo una opción: mover automáticamente
        selectedPiece = movablePieces[1]
        self:executeMove(movablePieces[1])
    else
        -- Varias opciones: el jugador elige
        phase = "select"
        message = "Elige una ficha para mover"
        messageTimer = 3
    end
end

function Game:executeMove(piece)
    local current = players[currentColor]
    local result = current:movePiece(piece, diceResult)
    phase = "animate"

    if result.exitedHome then
        message = Helpers.colorNames[currentColor] .. " saca una ficha"
        messageTimer = 2
    elseif result.finished then
        message = "¡" .. Helpers.colorNames[currentColor] .. " llega a meta!"
        messageTimer = 2
    end
end

function Game:checkCapture(movedPiece)
    if movedPiece.state ~= "active" then return end

    local absIndex = movedPiece:getAbsolutePathIndex()
    if absIndex < 1 then return end

    -- No capturar en casillas seguras
    if board:isSafeCell(absIndex) then return end

    -- Buscar fichas enemigas en la misma casilla
    for _, color in ipairs(turnOrder) do
        if color ~= currentColor then
            local player = players[color]
            for _, piece in ipairs(player.pieces) do
                if piece.state == "active" then
                    local enemyAbs = piece:getAbsolutePathIndex()
                    if enemyAbs == absIndex then
                        piece:sendHome()
                        message = "¡" .. Helpers.colorNames[currentColor] .. " captura a " .. Helpers.colorNames[color] .. "!"
                        messageTimer = 2.5
                    end
                end
            end
        end
    end
end

function Game:nextTurn()
    currentTurnIdx = (currentTurnIdx % #turnOrder) + 1
    currentColor = turnOrder[currentTurnIdx]
    phase = "roll"
    diceResult = 0
    selectedPiece = nil
    movablePieces = {}
    extraTurn = false
    dice:setCanRoll(true)
    message = "Turno de " .. Helpers.colorNames[currentColor]
    messageTimer = 2
end

return Game
