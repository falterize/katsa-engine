local Previous = require('validation.tests.versions.v108_9.focused')
local Tests = setmetatable({}, { __index = Previous })
Tests.__index = Tests

function Tests.new(manager)
    return setmetatable(Previous.new(manager), Tests)
end

function Tests:update() end

function Tests:draw()
    if self.done then
        return
    end
    self.done = true
    require('validation.tests.versions.v109.tutorialDocs').smoke(self, true)
    print('PASSED ' .. self.count .. ' tutorial checks')
    katsa.event.quit()
end

return Tests
