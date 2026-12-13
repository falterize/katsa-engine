# katsa.gamepad

Gamepads and joysticks.

game controllers.  for _, pad in ipairs(katsa.gamepad.getGamepads()) do print(pad:getName()) end pad:isDown('a'), pad:getAxis('leftx')            -- sticks -1..1 (up/left negative), triggers 0..1 pad:setVibration(0.5, 1, 0.3)                    -- low motor, high motor, seconds pad:setSensorEnabled('gyro', true); pad:getSensor('gyro')   -- rad/s around x, y, z  Buttons: a b x y back guide start leftstick rightstick leftshoulder rightshoulder dpup dpdown dpleft dpright misc1 paddle1..paddle4 touchpad. Axes: leftx lefty rightx righty triggerleft triggerright. Events (katsa.gamepadadded/removed/pressed/released/axis) pass the Gamepad object.

## Functions

| Function | Description |
| --- | --- |
| `katsa.gamepad.byIndex(number)` | The n-th connected pad (1-based, connection order), or nil. Allocation-free, for per-frame use. |
| `katsa.gamepad.first()` | The pad that was connected first and still is, or nil. Allocation-free, for per-frame use. |
| `katsa.gamepad.forget(id)` | Forgets a removed pad; the object stays valid but reports isConnected() == false. |
| `katsa.gamepad.get(id)` | The Pad object of an instance id (created on first use). Used by the event bridge. |
| `katsa.gamepad.getCount()` | Returns how many gamepads are connected. |
| `katsa.gamepad.getGamepads()` | Returns a list of every connected gamepad object. |
| `katsa.gamepad.setPlatform(p)` | Connects the window layer that reads the gamepads. Called once by the host at start; games do not call it. |

## Gamepad

| Function | Description |
| --- | --- |
| `gamepad:getAxis(axis)` | Returns the axis. |
| `gamepad:getID()` | Returns the id. |
| `gamepad:getIndex()` | 1-based position among the connected pads: the number `pad:a@2` and `axis:leftx.left@2` use. |
| `gamepad:getName()` | Returns the name. |
| `gamepad:getPlayerIndex()` | 1-based player slot (the lit LED on many pads), or nil when the system gives none. |
| `gamepad:getSensor(kind)` | x, y, z of the last reading, or nil while the sensor is off or missing. |
| `gamepad:hasSensor(kind)` | kind: 'gyro' or 'accel'. |
| `gamepad:isConnected()` | Returns a boolean: connected. |
| `gamepad:isDown(...)` | Returns a boolean: down. |
| `gamepad:setSensorEnabled(kind, enabled)` | Sets the sensor enabled. |
| `gamepad:setTriggerVibration(left, right, duration)` | Impulse triggers (Xbox One / Series). Same arguments as setVibration. |
| `gamepad:setVibration(low, high, duration)` | Both motors run for `duration` seconds (default 0.5); strengths 0..1. Returns false when this pad cannot vibrate. A new call replaces the running one; setVibration(0, 0) stops it. |

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 8 of 25

[← katsa.filesystem](filesystem.md) · [Contents](../../book/README.md) · [katsa.graphics →](graphics.md)
<!-- /book:nav -->
