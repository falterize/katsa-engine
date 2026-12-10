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
    require('validation.tests.versions.v109.structure').run(self)
    require('validation.tests.versions.v109.projects').run(self)
    require('validation.tests.versions.v109.referenceDocs').run(self)
    require('validation.tests.versions.v109.phoneConsole').run(self)
    require('validation.tests.versions.v109.touchEvents').run(self)
    require('validation.tests.versions.v109.crispText').run(self)
    require('validation.tests.versions.v109.bench').run(self)
    require('validation.tests.versions.v109.textCache').run(self)
    require('validation.tests.versions.v109.jitGuard').run(self)
    require('validation.tests.versions.v109.clipCorner').run(self)
    require('validation.tests.versions.v109.video').run(self)
    require('validation.tests.versions.v109.buttons').run(self)
    require('validation.tests.versions.v109.buttons').physics(self)
    require('validation.tests.versions.v109.carHits').run(self)
    require('validation.tests.versions.v109.carHits').fast(self)
    require('validation.tests.versions.v109.loadStats').run(self)
    require('validation.tests.versions.v109.textBoxLine').run(self)
    require('validation.tests.versions.v109.actorStats').run(self)
    require('validation.tests.versions.v109.gpuTimer').run(self)
    require('validation.tests.versions.v109.glCache').run(self)
    require('validation.tests.versions.v109.drawGolden').run(self)
    require('validation.tests.versions.v109.instancing').run(self)
    require('validation.tests.versions.v109.renderBudget').run(self)
    require('validation.tests.versions.v109.clipMode').run(self)
    require('validation.tests.versions.v109.groupColor').run(self)
    require('validation.tests.versions.v109.sceneFreeze').run(self)
    require('validation.tests.versions.v109.focusModel').run(self)
    require('validation.tests.versions.v109.appInfo').run(self)
    require('validation.tests.versions.v109.peResources').run(self)
    require('validation.tests.versions.v109.windowIds').run(self)
    require('validation.tests.versions.v109.openScene').run(self)
    require('validation.tests.versions.v109.programmaticInput').run(self)
    require('validation.tests.versions.v109.appShowcase').run(self)
    require('validation.tests.versions.v109.sceneCamera').run(self)
    require('validation.tests.versions.v109.windowParity').run(self)
    require('validation.tests.versions.v109.mediaDevices').run(self)
    require('validation.tests.versions.v109.headStatus').run(self)
    require('validation.tests.versions.v109.imguiToolbar').run(self)
    require('validation.tests.versions.v109.menuHost').run(self)
    require('validation.tests.versions.v109.pluginFolders').run(self)
    require('validation.tests.versions.v109.devTools').run(self)
    require('validation.tests.versions.v109.windowFailure').run(self)
    require('validation.tests.versions.v109.windowNode').run(self)
    require('validation.tests.versions.v109.contentScale').run(self)
    require('validation.tests.versions.v109.windowRows').run(self)
    require('validation.tests.versions.v109.channel').run(self)
    require('validation.tests.versions.v109.dialogs').run(self)
    require('validation.tests.versions.v109.netFaults').run(self)
    require('validation.tests.versions.v109.quitBlock').run(self)
    print('PASSED ' .. self.count .. ' v109 focused checks')
    katsa.event.quit()
end

return Tests
