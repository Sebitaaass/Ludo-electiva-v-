-- objects/player.lua
-- Gestión del jugador: sus 4 fichas, estado y lógica de movimiento

local Piece = require("objects.piece")
local Helpers = require("utils.helpers")

local Player = {}
Player.__index = Player

function Player.new(color, board)
    local self = setmetatable({}, Player)
    self.color = color
    self.board = board
    self.pieces = {}
    self.name = Helpers.colorNames[color] or color
    self.active = true  -- si participa en la partida

    -- Crear 4 fichas
    for i = 1, 4 do
        self.pieces[i] = Piece.new(color, i, board)
    end

    return self
end

--- Actualizar todas las fichas
function Player:update(dt)
    for _, piece in ipairs(self.pieces) do
        piece:update(dt)
    end
end

--- Dibujar todas las fichas
function Player:draw(isCurrent, selectedPiece)
    for _, piece in ipairs(self.pieces) do
        local isSelected = (selectedPiece == piece)
        piece:draw(isSelected, isCurrent)
    end
end

--- ¿Alguna ficha se está moviendo?
function Player:isAnyPieceMoving()
    for _, piece in ipairs(self.pieces) do
        if piece:isMoving() then return true end
    end
    return false
end

--- Obtener fichas que pueden moverse con el dado dado
function Player:getMovablePieces(diceValue)
    local movable = {}
    for _, piece in ipairs(self.pieces) do
        if self:canMovePiece(piece, diceValue) then
            table.insert(movable, piece)
        end
    end
    return movable
end

--- ¿Se puede mover esta ficha con el valor del dado?
function Player:canMovePiece(piece, diceValue)
    local board = self.board
    local info = board:getPlayerInfo(self.color)
    local mainLen = board:getMainPathLength()
    local homeLen = board:getHomePathLength()

    if piece.state == "home" then
        -- Solo puede salir con un 6
        return diceValue == 6

    elseif piece.state == "active" then
        local newPathIndex = piece.pathIndex + diceValue
        -- Verificar si entra en el home stretch
        -- El home stretch se entra cuando se sobrepasa mainLen pasos desde el inicio
        local stepsToHome = mainLen  -- después de mainLen pasos, llegas al home entrance
        if newPathIndex > stepsToHome then
            local homeSteps = newPathIndex - stepsToHome
            -- Debe caber en el home stretch (exactamente)
            return homeSteps <= homeLen
        end
        return true  -- puede moverse en el camino principal

    elseif piece.state == "homestretch" then
        local newHomeIndex = piece.homeIndex + diceValue
        -- Debe ser movimiento exacto para llegar al final
        return newHomeIndex <= homeLen

    elseif piece.state == "finished" then
        return false
    end

    return false
end

--- Mover una ficha con el valor del dado. Retorna info sobre lo que pasó.
function Player:movePiece(piece, diceValue)
    local board = self.board
    local info = board:getPlayerInfo(self.color)
    local mainLen = board:getMainPathLength()
    local homeLen = board:getHomePathLength()
    local result = {captured = false, finished = false, exitedHome = false}

    if piece.state == "home" and diceValue == 6 then
        piece:exitHome()
        result.exitedHome = true
        return result

    elseif piece.state == "active" then
        local newPathIndex = piece.pathIndex + diceValue
        local stepsToHome = mainLen

        if newPathIndex > stepsToHome then
            -- Entra al home stretch
            local homeSteps = newPathIndex - stepsToHome
            piece.state = "homestretch"
            piece.homeIndex = homeSteps
            piece.pathIndex = 0
            piece:syncPosition()
            if homeSteps == homeLen then
                piece.state = "finished"
                piece:syncPosition()
                result.finished = true
            end
        else
            piece.pathIndex = newPathIndex
            piece:syncPosition()
        end
        return result

    elseif piece.state == "homestretch" then
        piece.homeIndex = piece.homeIndex + diceValue
        if piece.homeIndex >= homeLen then
            piece.state = "finished"
        end
        piece:syncPosition()
        if piece.state == "finished" then
            result.finished = true
        end
        return result
    end

    return result
end

--- ¿El jugador ha ganado? (todas las fichas en finished)
function Player:hasWon()
    for _, piece in ipairs(self.pieces) do
        if piece.state ~= "finished" then
            return false
        end
    end
    return true
end

--- Contar fichas terminadas
function Player:finishedCount()
    local count = 0
    for _, piece in ipairs(self.pieces) do
        if piece.state == "finished" then
            count = count + 1
        end
    end
    return count
end

--- Contar fichas en casa
function Player:homeCount()
    local count = 0
    for _, piece in ipairs(self.pieces) do
        if piece.state == "home" then
            count = count + 1
        end
    end
    return count
end

return Player
