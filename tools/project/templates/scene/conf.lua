-- The scene's settings. `input` lists the actions the scene reads and what triggers each one: keys,
-- mouse buttons, the wheel and gamepads (docs/manual/input/01-actions.md). The touch controls press
-- the same actions, so the player code reads one thing for every device.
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
        zoomIn = { 'wheel:up', 'pad:dpup' },
        zoomOut = { 'wheel:down', 'pad:dpdown' },
        freeCursor = { 'key:escape' },
    },
}
