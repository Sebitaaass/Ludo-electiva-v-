-- utils/helpers.lua
-- Funciones utilitarias, colores y fábricas de botones

local Helpers = {}

-------------------------------------------------
-- Paleta de colores
-------------------------------------------------
Helpers.colors = {
    red       = {0.85, 0.18, 0.18},
    blue      = {0.15, 0.40, 0.85},
    green     = {0.13, 0.65, 0.20},
    yellow    = {0.92, 0.78, 0.05},

    redLight    = {1.0, 0.60, 0.60},
    blueLight   = {0.55, 0.70, 1.0},
    greenLight  = {0.50, 0.88, 0.55},
    yellowLight = {1.0, 0.95, 0.50},

    redDark    = {0.55, 0.08, 0.08},
    blueDark   = {0.08, 0.20, 0.55},
    greenDark  = {0.05, 0.35, 0.10},
    yellowDark = {0.60, 0.50, 0.00},

    white     = {1, 1, 1},
    black     = {0, 0, 0},
    gray      = {0.45, 0.45, 0.45},
    grayLight = {0.80, 0.80, 0.80},
    grayDark  = {0.25, 0.25, 0.25},

    bg        = {0.12, 0.12, 0.18},
    bgLight   = {0.18, 0.18, 0.26},
    accent    = {0.95, 0.55, 0.15},
    safe      = {1.0, 1.0, 1.0},
    path      = {0.93, 0.91, 0.85},
}

-- Nombres legibles de los colores de jugador
Helpers.colorNames = {
    red    = "Rojo",
    blue   = "Azul",
    green  = "Verde",
    yellow = "Amarillo",
}

-- Orden de turnos
Helpers.turnOrder = {"red", "green", "yellow", "blue"}

-------------------------------------------------
-- Matemáticas
-------------------------------------------------

--- Interpolación lineal
function Helpers.lerp(a, b, t)
    return a + (b - a) * t
end

--- Distancia entre dos puntos
function Helpers.distance(x1, y1, x2, y2)
    local dx = x2 - x1
    local dy = y2 - y1
    return math.sqrt(dx * dx + dy * dy)
end

--- Clamp
function Helpers.clamp(v, lo, hi)
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end

--- Ease out quad
function Helpers.easeOutQuad(t)
    return t * (2 - t)
end

--- Ease in out quad
function Helpers.easeInOutQuad(t)
    if t < 0.5 then return 2 * t * t end
    return -1 + (4 - 2 * t) * t
end

-------------------------------------------------
-- Detección de colisiones
-------------------------------------------------

function Helpers.pointInRect(px, py, rx, ry, rw, rh)
    return px >= rx and px <= rx + rw and py >= ry and py <= ry + rh
end

function Helpers.pointInCircle(px, py, cx, cy, r)
    return Helpers.distance(px, py, cx, cy) <= r
end

-------------------------------------------------
-- Fábrica de botones con hover
-------------------------------------------------

function Helpers.newButton(text, x, y, w, h, opts)
    opts = opts or {}
    local btn = {
        text = text,
        x = x, y = y, w = w, h = h,
        color     = opts.color     or {0.25, 0.55, 0.95},
        hoverColor= opts.hoverColor or {0.35, 0.65, 1.0},
        textColor = opts.textColor or {1, 1, 1},
        cornerRadius = opts.cornerRadius or 12,
        font      = opts.font,
        hover     = false,
        hoverAnim = 0,
        onClick   = opts.onClick or function() end,
    }

    function btn:update(dt)
        local mx, my = love.mouse.getPosition()
        self.hover = Helpers.pointInRect(mx, my, self.x, self.y, self.w, self.h)
        local target = self.hover and 1 or 0
        self.hoverAnim = Helpers.lerp(self.hoverAnim, target, dt * 10)
    end

    function btn:draw()
        -- Sombra
        love.graphics.setColor(0, 0, 0, 0.25)
        love.graphics.rectangle("fill", self.x + 3, self.y + 3, self.w, self.h, self.cornerRadius)

        -- Fondo interpolado
        local c = self.color
        local h = self.hoverColor
        local t = self.hoverAnim
        love.graphics.setColor(
            Helpers.lerp(c[1], h[1], t),
            Helpers.lerp(c[2], h[2], t),
            Helpers.lerp(c[3], h[3], t)
        )
        love.graphics.rectangle("fill", self.x, self.y, self.w, self.h, self.cornerRadius)

        -- Borde
        love.graphics.setColor(1, 1, 1, 0.15 + 0.15 * t)
        love.graphics.rectangle("line", self.x, self.y, self.w, self.h, self.cornerRadius)

        -- Texto
        love.graphics.setColor(self.textColor)
        local f = self.font or love.graphics.getFont()
        love.graphics.setFont(f)
        local tw = f:getWidth(self.text)
        local th = f:getHeight()
        love.graphics.print(self.text,
            math.floor(self.x + (self.w - tw) / 2),
            math.floor(self.y + (self.h - th) / 2))
    end

    function btn:mousepressed(mx, my, button)
        if button == 1 and self.hover then
            self.onClick()
            return true
        end
        return false
    end

    return btn
end

-------------------------------------------------
-- Dibujo de texto centrado
-------------------------------------------------

function Helpers.drawCenteredText(text, y, font, color)
    love.graphics.setColor(color or Helpers.colors.white)
    if font then love.graphics.setFont(font) end
    local f = love.graphics.getFont()
    local tw = f:getWidth(text)
    love.graphics.print(text, math.floor((1280 - tw) / 2), y)
end

return Helpers
