-- conf.lua
-- Configuración de la ventana LÖVE 2D para el juego de Ludo

function love.conf(t)
    t.title = "Ludo - Electviva"
    t.version = "11.4"
    t.window.width = 1280
    t.window.height = 720
    t.window.resizable = false
    t.window.vsync = 1
    t.window.msaa = 4

    -- Módulos habilitados
    t.modules.audio = true
    t.modules.sound = true
    t.modules.graphics = true
    t.modules.image = true
    t.modules.keyboard = true
    t.modules.math = true
    t.modules.mouse = true
    t.modules.timer = true
    t.modules.window = true
    t.modules.event = true

    -- Módulos deshabilitados (no necesarios)
    t.modules.joystick = false
    t.modules.physics = false
    t.modules.touch = false
    t.modules.video = false
    t.modules.thread = false
end
