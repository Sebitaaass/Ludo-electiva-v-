-- objects/piece.lua
-- Ficha del jugador con estados, animación de movimiento y renderizado

local Helpers = require("utils.helpers")

local Piece = {}
Piece.__index = Piece

-- Estados: "home", "active", "finished"
function Piece.new(color, index, board)
    local self = setmetatable({}, Piece)
    self.color = color
    self.index = index  -- 1-4 (qué ficha del jugador)
    self.board = board
    self.state = "home"
    self.pathIndex = 0  -- Índice en el camino principal (1-52)
    self.homeIndex = 0  -- Índice en el home stretch (1-6)
    self.radius = board.cellSize * 0.32

    -- Posición visual (para animación suave)
    local hx, hy = board:getHomeBasePos(color, index)
    self.x = hx
    self.y = hy
    self.targetX = hx
    self.targetY = hy
    self.moving = false
    self.moveSpeed = 8

    return self
end

--- Actualizar animación de movimiento
function Piece:update(dt)
    if self.moving then
        self.x = Helpers.lerp(self.x, self.targetX, dt * self.moveSpeed)
        self.y = Helpers.lerp(self.y, self.targetY, dt * self.moveSpeed)
        if Helpers.distance(self.x, self.y, self.targetX, self.targetY) < 1 then
            self.x = self.targetX
            self.y = self.targetY
            self.moving = false
        end
    end
end

--- Mover la ficha a la posición visual correcta según su estado
function Piece:syncPosition()
    if self.state == "home" then
        self.targetX, self.targetY = self.board:getHomeBasePos(self.color, self.index)
    elseif self.state == "active" then
        -- Calcular posición real en el tablero
        local info = self.board:getPlayerInfo(self.color)
        local mainLen = self.board:getMainPathLength()
        -- pathIndex cuenta desde 1 en relación al startIndex del jugador
        local actualIndex = ((info.startIndex - 1 + self.pathIndex - 1) % mainLen) + 1
        self.targetX, self.targetY = self.board:getMainPathPos(actualIndex)
    elseif self.state == "homestretch" then
        self.targetX, self.targetY = self.board:getHomePathPos(self.color, self.homeIndex)
    elseif self.state == "finished" then
        -- Centro del tablero
        self.targetX, self.targetY = self.board:gridToPixel(7, 7)
    end
    self.moving = true
end

--- Enviar la ficha a la base
function Piece:sendHome()
    self.state = "home"
    self.pathIndex = 0
    self.homeIndex = 0
    self:syncPosition()
end

--- Sacar la ficha de la base al camino (al sacar 6)
function Piece:exitHome()
    self.state = "active"
    self.pathIndex = 1
    self.homeIndex = 0
    self:syncPosition()
end

--- Obtener el índice real (absoluto) de la ficha en el camino principal
function Piece:getAbsolutePathIndex()
    if self.state ~= "active" then return -1 end
    local info = self.board:getPlayerInfo(self.color)
    local mainLen = self.board:getMainPathLength()
    return ((info.startIndex - 1 + self.pathIndex - 1) % mainLen) + 1
end

--- ¿La ficha está animándose?
function Piece:isMoving()
    return self.moving
end

--- Dibujar la ficha
function Piece:draw(isSelected, isCurrent)
    local px, py = self.x, self.y
    local r = self.radius
    local c = Helpers.colors[self.color]

    if self.state == "finished" then
        -- No dibujar fichas terminadas (están en el centro)
        return
    end

    -- Sombra
    love.graphics.setColor(0, 0, 0, 0.25)
    love.graphics.circle("fill", px + 2, py + 2, r)

    -- Cuerpo principal
    love.graphics.setColor(c[1], c[2], c[3])
    love.graphics.circle("fill", px, py, r)

    -- Gradiente visual (anillo interior claro)
    local lightKey = self.color .. "Light"
    local lc = Helpers.colors[lightKey] or {1, 1, 1}
    love.graphics.setColor(lc[1], lc[2], lc[3], 0.5)
    love.graphics.circle("fill", px - r*0.15, py - r*0.15, r * 0.55)

    -- Borde
    local darkKey = self.color .. "Dark"
    local dc = Helpers.colors[darkKey] or {0, 0, 0}
    love.graphics.setColor(dc[1], dc[2], dc[3])
    love.graphics.setLineWidth(2)
    love.graphics.circle("line", px, py, r)
    love.graphics.setLineWidth(1)

    -- Indicador de selección
    if isSelected then
        love.graphics.setColor(1, 1, 1, 0.7 + math.sin(love.timer.getTime() * 6) * 0.3)
        love.graphics.setLineWidth(3)
        love.graphics.circle("line", px, py, r + 4)
        love.graphics.setLineWidth(1)
    end

    -- Brillo si es turno actual
    if isCurrent and not isSelected then
        love.graphics.setColor(1, 1, 1, 0.15 + math.sin(love.timer.getTime() * 3) * 0.1)
        love.graphics.circle("fill", px, py, r + 2)
    end

    -- Número de ficha
    love.graphics.setColor(1, 1, 1, 0.9)
    local f = love.graphics.getFont()
    local num = tostring(self.index)
    local tw = f:getWidth(num)
    local th = f:getHeight()
    love.graphics.print(num, math.floor(px - tw/2), math.floor(py - th/2))
end

--- Comprobar si el clic está sobre esta ficha
function Piece:containsPoint(mx, my)
    return Helpers.distance(mx, my, self.x, self.y) <= self.radius + 4
end

return Piece
