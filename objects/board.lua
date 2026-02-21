-- objects/board.lua
-- Tablero clásico de Ludo: dibujado con shapes, define caminos y posiciones

local Helpers = require("utils.helpers")

local Board = {}
Board.__index = Board

-- Tamaño de la cuadrícula 15×15
local GRID = 15
local CELL  -- se calcula en :new()

-------------------------------------------------
-- Ruta principal (52 casillas, 1-indexed)
-- Cada entrada es {fila, columna} en la cuadrícula 0-indexed
-------------------------------------------------
local MAIN_PATH = {
    -- Subir por el brazo izquierdo del brazo inferior (col 6)
    {6, 1}, {6, 2}, {6, 3}, {6, 4}, {6, 5},
    -- Subir por el brazo superior (col 6)
    {5, 6}, {4, 6}, {3, 6}, {2, 6}, {1, 6}, {0, 6},
    -- Cruzar arriba
    {0, 7}, {0, 8},
    -- Bajar por brazo superior derecho (col 8)
    {1, 8}, {2, 8}, {3, 8}, {4, 8}, {5, 8},
    -- Ir a la derecha brazo derecho (row 6)
    {6, 9}, {6, 10}, {6, 11}, {6, 12}, {6, 13}, {6, 14},
    -- Bajar esquina derecha
    {7, 14}, {8, 14},
    -- Ir a la izquierda brazo derecho inferior (row 8)
    {8, 13}, {8, 12}, {8, 11}, {8, 10}, {8, 9},
    -- Bajar brazo inferior derecho (col 8)
    {9, 8}, {10, 8}, {11, 8}, {12, 8}, {13, 8}, {14, 8},
    -- Cruzar abajo
    {14, 7}, {14, 6},
    -- Subir brazo inferior izquierdo (col 6)
    {13, 6}, {12, 6}, {11, 6}, {10, 6}, {9, 6},
    -- Ir a la izquierda brazo izquierdo (row 8)
    {8, 5}, {8, 4}, {8, 3}, {8, 2}, {8, 1}, {8, 0},
    -- Subir esquina izquierda
    {7, 0}, {6, 0},
}

-------------------------------------------------
-- Rectas finales (home stretch) por color — 6 casillas cada una
-------------------------------------------------
local HOME_PATHS = {
    red   = {{7, 1}, {7, 2}, {7, 3}, {7, 4}, {7, 5}, {7, 6}},
    green = {{1, 7}, {2, 7}, {3, 7}, {4, 7}, {5, 7}, {6, 7}},
    yellow= {{7, 13},{7, 12},{7, 11},{7, 10},{7, 9}, {7, 8}},
    blue  = {{13,7}, {12,7}, {11,7}, {10,7}, {9, 7}, {8, 7}},
}

-------------------------------------------------
-- Índice de inicio y entrada al home stretch en MAIN_PATH
-- startIndex: casilla donde la ficha aparece al sacar 6
-- homeEntrance: última casilla del recorrido principal antes del home
-------------------------------------------------
local PLAYER_INFO = {
    red    = {startIndex = 52, homeEntrance = 51},  -- (6,0)→enters home at (7,0)=idx51? No, home at (7,1)
    green  = {startIndex = 13, homeEntrance = 12},
    yellow = {startIndex = 26, homeEntrance = 25},
    blue   = {startIndex = 39, homeEntrance = 38},
}

-- Casillas seguras (star positions) — 1-indexed en MAIN_PATH
local SAFE_CELLS = {1, 9, 14, 22, 27, 35, 40, 48}

-- Posiciones de base (home) para las 4 fichas de cada color
-- Coordenadas en la cuadrícula dentro de la zona de home base
local HOME_BASES = {
    red    = {{10.5, 1.5}, {10.5, 3.5}, {12.5, 1.5}, {12.5, 3.5}},
    green  = {{1.5, 1.5},  {1.5, 3.5},  {3.5, 1.5},  {3.5, 3.5}},
    yellow = {{1.5, 10.5}, {1.5, 12.5}, {3.5, 10.5}, {3.5, 12.5}},
    blue   = {{10.5,10.5}, {10.5,12.5}, {12.5,10.5}, {12.5,12.5}},
}

-------------------------------------------------
-- Constructor
-------------------------------------------------
function Board.new()
    local self = setmetatable({}, Board)
    -- El tablero se dibuja centrado verticalmente, desplazado a la izquierda
    self.cellSize = math.floor(720 / GRID) - 2  -- ~46 px
    CELL = self.cellSize
    self.size = CELL * GRID
    self.offsetX = 40
    self.offsetY = math.floor((720 - self.size) / 2)
    return self
end

-------------------------------------------------
-- Convertir coordenada de cuadrícula a píxeles (centro de la celda)
-------------------------------------------------
function Board:gridToPixel(row, col)
    local px = self.offsetX + col * CELL + CELL / 2
    local py = self.offsetY + row * CELL + CELL / 2
    return px, py
end

--- Obtener posición en píxeles de una casilla del camino principal
function Board:getMainPathPos(index)
    local cell = MAIN_PATH[index]
    if not cell then return 0, 0 end
    return self:gridToPixel(cell[1], cell[2])
end

--- Obtener posición en píxeles de una casilla del home stretch
function Board:getHomePathPos(color, index)
    local path = HOME_PATHS[color]
    if not path or not path[index] then return 0, 0 end
    return self:gridToPixel(path[index][1], path[index][2])
end

--- Obtener posición de la base (home) para la ficha i del color dado
function Board:getHomeBasePos(color, pieceIndex)
    local base = HOME_BASES[color]
    if not base or not base[pieceIndex] then return 0, 0 end
    return self:gridToPixel(base[pieceIndex][1], base[pieceIndex][2])
end

--- Información del jugador
function Board:getPlayerInfo(color)
    return PLAYER_INFO[color]
end

--- ¿Es casilla segura?
function Board:isSafeCell(mainIndex)
    for _, s in ipairs(SAFE_CELLS) do
        if s == mainIndex then return true end
    end
    -- Las casillas de inicio también son seguras
    for _, info in pairs(PLAYER_INFO) do
        if info.startIndex == mainIndex then return true end
    end
    return false
end

--- Longitud del camino principal
function Board:getMainPathLength()
    return #MAIN_PATH
end

--- Longitud del home stretch
function Board:getHomePathLength()
    return 6
end

-------------------------------------------------
-- DIBUJO
-------------------------------------------------
function Board:draw()
    self:drawBackground()
    self:drawHomeBases()
    self:drawPath()
    self:drawHomePaths()
    self:drawCenter()
    self:drawSafeMarkers()
end

function Board:drawBackground()
    -- Fondo del tablero
    love.graphics.setColor(0.92, 0.90, 0.82)
    love.graphics.rectangle("fill", self.offsetX, self.offsetY, self.size, self.size, 8)
    -- Borde
    love.graphics.setColor(0.3, 0.25, 0.2)
    love.graphics.setLineWidth(3)
    love.graphics.rectangle("line", self.offsetX, self.offsetY, self.size, self.size, 8)
    love.graphics.setLineWidth(1)
end

function Board:drawHomeBases()
    local bases = {
        {color = "green",  row = 0, col = 0,  w = 6, h = 6},
        {color = "yellow", row = 0, col = 9,  w = 6, h = 6},
        {color = "red",    row = 9, col = 0,  w = 6, h = 6},
        {color = "blue",   row = 9, col = 9,  w = 6, h = 6},
    }
    for _, b in ipairs(bases) do
        local x = self.offsetX + b.col * CELL
        local y = self.offsetY + b.row * CELL
        local w = b.w * CELL
        local h = b.h * CELL
        -- Fondo de color
        local c = Helpers.colors[b.color]
        love.graphics.setColor(c[1], c[2], c[3], 0.85)
        love.graphics.rectangle("fill", x, y, w, h, 10)
        -- Borde
        love.graphics.setColor(c[1] * 0.6, c[2] * 0.6, c[3] * 0.6)
        love.graphics.setLineWidth(2)
        love.graphics.rectangle("line", x, y, w, h, 10)
        love.graphics.setLineWidth(1)

        -- Zona interna blanca para las fichas en base
        local margin = CELL * 0.8
        love.graphics.setColor(1, 1, 1, 0.9)
        love.graphics.rectangle("fill", x + margin, y + margin, w - margin*2, h - margin*2, 8)
        love.graphics.setColor(0.7, 0.7, 0.7)
        love.graphics.rectangle("line", x + margin, y + margin, w - margin*2, h - margin*2, 8)

        -- Círculos de posición de fichas en base
        local basePositions = HOME_BASES[b.color]
        for _, pos in ipairs(basePositions) do
            local px, py = self:gridToPixel(pos[1], pos[2])
            love.graphics.setColor(c[1], c[2], c[3], 0.35)
            love.graphics.circle("fill", px, py, CELL * 0.35)
            love.graphics.setColor(c[1] * 0.7, c[2] * 0.7, c[3] * 0.7, 0.5)
            love.graphics.circle("line", px, py, CELL * 0.35)
        end
    end
end

function Board:drawPath()
    -- Dibujar cada celda del camino principal
    for i, cell in ipairs(MAIN_PATH) do
        local x = self.offsetX + cell[2] * CELL
        local y = self.offsetY + cell[1] * CELL

        -- Color base de la casilla
        love.graphics.setColor(Helpers.colors.path)
        love.graphics.rectangle("fill", x + 1, y + 1, CELL - 2, CELL - 2, 3)

        -- Casillas de inicio coloreadas
        for color, info in pairs(PLAYER_INFO) do
            if info.startIndex == i then
                local c = Helpers.colors[color]
                love.graphics.setColor(c[1], c[2], c[3], 0.45)
                love.graphics.rectangle("fill", x + 1, y + 1, CELL - 2, CELL - 2, 3)
            end
        end

        -- Borde
        love.graphics.setColor(0.6, 0.58, 0.52)
        love.graphics.rectangle("line", x + 1, y + 1, CELL - 2, CELL - 2, 3)
    end
end

function Board:drawHomePaths()
    for color, path in pairs(HOME_PATHS) do
        local c = Helpers.colors[color]
        for _, cell in ipairs(path) do
            local x = self.offsetX + cell[2] * CELL
            local y = self.offsetY + cell[1] * CELL
            love.graphics.setColor(c[1], c[2], c[3], 0.55)
            love.graphics.rectangle("fill", x + 1, y + 1, CELL - 2, CELL - 2, 3)
            love.graphics.setColor(c[1] * 0.7, c[2] * 0.7, c[3] * 0.7)
            love.graphics.rectangle("line", x + 1, y + 1, CELL - 2, CELL - 2, 3)
        end
    end
end

function Board:drawCenter()
    -- Centro del tablero — triángulos decorativos
    local cx, cy = self:gridToPixel(7, 7)
    local r = CELL * 1.2

    local triangleColors = {"green", "yellow", "blue", "red"}
    local angles = {-math.pi/2, 0, math.pi/2, math.pi}
    for i, color in ipairs(triangleColors) do
        local a = angles[i]
        local c = Helpers.colors[color]
        love.graphics.setColor(c[1], c[2], c[3], 0.9)
        local x1 = cx + math.cos(a - 0.6) * r
        local y1 = cy + math.sin(a - 0.6) * r
        local x2 = cx + math.cos(a + 0.6) * r
        local y2 = cy + math.sin(a + 0.6) * r
        love.graphics.polygon("fill", cx, cy, x1, y1, x2, y2)
    end

    -- Borde del centro
    love.graphics.setColor(0.3, 0.25, 0.2)
    love.graphics.setLineWidth(2)
    love.graphics.circle("line", cx, cy, r)
    love.graphics.setLineWidth(1)
end

function Board:drawSafeMarkers()
    -- Dibujar estrella en casillas seguras
    for _, idx in ipairs(SAFE_CELLS) do
        local cell = MAIN_PATH[idx]
        local cx = self.offsetX + cell[2] * CELL + CELL / 2
        local cy = self.offsetY + cell[1] * CELL + CELL / 2
        self:drawStar(cx, cy, CELL * 0.18, CELL * 0.08, 5)
    end
end

function Board:drawStar(cx, cy, outerR, innerR, points)
    love.graphics.setColor(0.85, 0.65, 0.05, 0.8)
    local verts = {}
    for i = 0, points * 2 - 1 do
        local angle = -math.pi / 2 + (math.pi * i / points)
        local r = (i % 2 == 0) and outerR or innerR
        table.insert(verts, cx + math.cos(angle) * r)
        table.insert(verts, cy + math.sin(angle) * r)
    end
    love.graphics.polygon("fill", verts)
end

return Board
