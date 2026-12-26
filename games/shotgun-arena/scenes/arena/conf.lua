-- The scene's settings. `input` lists the actions the scene reads and what triggers each one: keys,
-- mouse buttons, the wheel and gamepads (docs/manual/input/01-actions.md). Gameplay code reads only
-- these names, so every key can be rebound and touch or gamepad can press the same actions.
return {
    input = {
        moveLeft = { 'key:a', 'key:left', 'axis:leftx.left' },
        moveRight = { 'key:d', 'key:right', 'axis:leftx.right' },
        moveForward = { 'key:w', 'key:up', 'axis:lefty.up' },
        moveBack = { 'key:s', 'key:down', 'axis:lefty.down' },
        lookLeft = { 'axis:rightx.left' },
        lookRight = { 'axis:rightx.right' },
        lookUp = { 'axis:righty.up' },
        lookDown = { 'axis:righty.down' },
        jump = { 'key:space', 'pad:a' },
        sprint = { 'key:lshift', 'key:rshift', 'pad:leftstick' },
        fire = { 'mouse:1', 'axis:triggerright' },
        reload = { 'key:r', 'pad:x' },
        aim = { 'mouse:2', 'axis:triggerleft' },
        flashlight = { 'key:f', 'pad:dpup' },
        freeCursor = { 'key:escape' },
        confirm = { 'key:return', 'key:kpenter', 'pad:start' },
        toggleHelp = { 'key:f1', 'key:h' },
        toggleRetro = { 'key:f5' },
        respawnTargets = { 'key:t' },
    },
}
