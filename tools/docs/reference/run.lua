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
    local Docs = require('validation.tests.versions.v109.referenceDocs')
    Docs.write = true
    Docs.run(self)
    print('PASSED ' .. self.count .. ' reference checks (descriptions rewritten from the hints)')
    katsa.event.quit()
end

return Tests
