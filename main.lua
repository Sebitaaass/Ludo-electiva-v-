-- main.lua
-- Punto de entrada de LÖVE 2D. Gestor de estados y delegación de eventos.

-------------------------------------------------
-- State Manager
-------------------------------------------------
local StateManager = {}
StateManager.__index = StateManager

function StateManager:new()
    local sm = setmetatable({}, self)
    sm.states = {}
    sm.current = nil
    sm.currentName = ""
    return sm
end

function StateManager:register(name, state)
    self.states[name] = state
end

function StateManager:switch(name, data)
    if self.states[name] then
        self.current = self.states[name]
        self.currentName = name
        if self.current.enter then
            self.current:enter(data)
        end
    else
        print("[StateManager] Estado no encontrado: " .. tostring(name))
    end
end

function StateManager:update(dt)
    if self.current and self.current.update then
        self.current:update(dt)
    end
end

function StateManager:draw()
    if self.current and self.current.draw then
        self.current:draw()
    end
end

function StateManager:mousepressed(x, y, btn)
    if self.current and self.current.mousepressed then
        self.current:mousepressed(x, y, btn)
    end
end

function StateManager:mousereleased(x, y, btn)
    if self.current and self.current.mousereleased then
        self.current:mousereleased(x, y, btn)
    end
end

function StateManager:keypressed(key)
    if self.current and self.current.keypressed then
        self.current:keypressed(key)
    end
end

-------------------------------------------------
-- Carga de estados
-------------------------------------------------
local Menu      = require("states.menu")
local Selection = require("states.selection")
local GameState = require("states.game")
local Victory   = require("states.victory")

-------------------------------------------------
-- LÖVE callbacks
-------------------------------------------------

function love.load()
    -- Semilla aleatoria
    math.randomseed(os.time())

    -- Anti-aliasing de líneas
    love.graphics.setLineStyle("smooth")

    -- Fuente por defecto legible
    local defaultFont = love.graphics.newFont(16)
    love.graphics.setFont(defaultFont)

    -- Cursor
    love.mouse.setCursor(love.mouse.getSystemCursor("hand"))

    -- Crear state manager global
    _G.StateManager = StateManager:new()
    _G.StateManager:register("menu",      Menu)
    _G.StateManager:register("selection", Selection)
    _G.StateManager:register("game",      GameState)
    _G.StateManager:register("victory",   Victory)

    -- Iniciar en menú
    _G.StateManager:switch("menu")
end

function love.update(dt)
    _G.StateManager:update(dt)
end

function love.draw()
    _G.StateManager:draw()
end

function love.mousepressed(x, y, button)
    _G.StateManager:mousepressed(x, y, button)
end

function love.mousereleased(x, y, button)
    _G.StateManager:mousereleased(x, y, button)
end

function love.keypressed(key)
    _G.StateManager:keypressed(key)
end
