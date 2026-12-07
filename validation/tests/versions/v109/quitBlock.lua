-- Message boxes (argument checks only: a real dialog would wait for a click) and quit blocking.
local Module = {}

function Module.run(self)
    local ok, message = pcall(katsa.window.showMessageBox, 'T', 'M', 'bogus')
    self:check(
        not ok and tostring(message):find('type', 1, true),
        'An unknown message box type is refused'
    )
    ok, message = pcall(katsa.window.showMessageBox, 'T', 'M', {})
    self:check(
        not ok and tostring(message):find('at least one', 1, true),
        'A message box needs a button'
    )

    local refuse = true
    local asked = 0
    local manager = self.manager
    assert(manager:switch(function()
        return {
            quit = function()
                asked = asked + 1
                return refuse
            end,
        }
    end))
    self:check(
        katsa.quit() == true and asked == 1,
        'A scene returning true from quit keeps the program running'
    )
    self:check(manager.stack[1] ~= nil, 'A refused quit releases nothing')
    refuse = false
end

return Module
