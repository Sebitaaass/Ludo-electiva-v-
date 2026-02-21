-- objects/dice.lua
-- Dado con animación de lanzamiento y renderizado visual

local Helpers = require("utils.helpers")

local Dice = {}
Dice.__index = Dice

function Dice.new(x, y)
    local self = setmetatable({}, Dice)
    self.x = x
    self.y = y
    self.size = 70
    self.value = 1
    self.rolling = false
    self.rollTimer = 0
    self.rollDuration = 0.8
    self.rollCallback = nil
    self.animValue = 1
    self.canRoll = true
    self.hover = false
    self.hoverAnim = 0
    self.shakeOffset = {x = 0, y = 0}
    return self
end

--- Lanzar el dado con callback al terminar
function Dice:roll(callback)
    if self.rolling or not self.canRoll then return end
    self.rolling = true
    self.rollTimer = 0
    self.rollCallback = callback
    self.canRoll = false
end

function Dice:update(dt)
    local mx, my = love.mouse.getPosition()
    self.hover = self.canRoll and Helpers.pointInRect(
        mx, my,
        self.x - self.size/2 - 10, self.y - self.size/2 - 10,
        self.size + 20, self.size + 20
    )
    local ht = self.hover and 1 or 0
    self.hoverAnim = Helpers.lerp(self.hoverAnim, ht, dt * 8)

    if self.rolling then
        self.rollTimer = self.rollTimer + dt
        -- Cambiar cara rápidamente durante la animación
        local changeRate = 0.05 + 0.1 * (self.rollTimer / self.rollDuration)
        self.animValue = math.random(1, 6)

        -- Vibración
        local intensity = (1 - self.rollTimer / self.rollDuration) * 4
        self.shakeOffset.x = math.random(-1, 1) * intensity
        self.shakeOffset.y = math.random(-1, 1) * intensity

        if self.rollTimer >= self.rollDuration then
            self.rolling = false
            self.value = math.random(1, 6)
            self.animValue = self.value
            self.shakeOffset = {x = 0, y = 0}
            if self.rollCallback then
                self.rollCallback(self.value)
                self.rollCallback = nil
            end
        end
    end
end

function Dice:draw()
    local dx = self.x + self.shakeOffset.x
    local dy = self.y + self.shakeOffset.y
    local s = self.size
    local half = s / 2

    -- Escala por hover
    local scale = 1 + self.hoverAnim * 0.08

    love.graphics.push()
    love.graphics.translate(dx, dy)
    love.graphics.scale(scale, scale)

    -- Sombra
    love.graphics.setColor(0, 0, 0, 0.3)
    love.graphics.rectangle("fill", -half + 4, -half + 4, s, s, 10)

    -- Fondo del dado
    if self.rolling then
        love.graphics.setColor(1, 0.95, 0.85)
    elseif self.canRoll then
        love.graphics.setColor(1, 1, 1)
    else
        love.graphics.setColor(0.85, 0.85, 0.85)
    end
    love.graphics.rectangle("fill", -half, -half, s, s, 10)

    -- Borde
    love.graphics.setColor(0.3, 0.3, 0.3)
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line", -half, -half, s, s, 10)
    love.graphics.setLineWidth(1)

    -- Puntos del dado
    local v = self.rolling and self.animValue or self.value
    self:drawDots(0, 0, s * 0.7, v)

    love.graphics.pop()

    -- Texto "Lanzar" si puede
    if self.canRoll and not self.rolling then
        love.graphics.setColor(1, 1, 1, 0.7 + self.hoverAnim * 0.3)
        local f = love.graphics.getFont()
        local text = "🎲 Lanzar"
        local tw = f:getWidth(text)
        love.graphics.print(text, dx - tw/2, dy + half + 12)
    end
end

function Dice:drawDots(cx, cy, area, value)
    love.graphics.setColor(0.15, 0.15, 0.15)
    local r = area * 0.1
    local off = area * 0.28

    -- Patrones de puntos para 1-6
    local patterns = {
        [1] = {{0, 0}},
        [2] = {{-off, -off}, {off, off}},
        [3] = {{-off, -off}, {0, 0}, {off, off}},
        [4] = {{-off, -off}, {off, -off}, {-off, off}, {off, off}},
        [5] = {{-off, -off}, {off, -off}, {0, 0}, {-off, off}, {off, off}},
        [6] = {{-off, -off}, {off, -off}, {-off, 0}, {off, 0}, {-off, off}, {off, off}},
    }

    local dots = patterns[value] or patterns[1]
    for _, d in ipairs(dots) do
        love.graphics.circle("fill", cx + d[1], cy + d[2], r)
    end
end

function Dice:mousepressed(mx, my, button)
    if button == 1 and self.canRoll and not self.rolling then
        if Helpers.pointInRect(mx, my,
            self.x - self.size/2 - 10, self.y - self.size/2 - 10,
            self.size + 20, self.size + 20)
        then
            return true -- indica que se debe lanzar
        end
    end
    return false
end

function Dice:setCanRoll(canRoll)
    self.canRoll = canRoll
end

return Dice
