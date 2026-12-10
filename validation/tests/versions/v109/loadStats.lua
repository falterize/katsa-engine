-- Scene load statistics: the summary printed after a load and the counters lower layers feed.
local Module = {}

function Module.run(self)
    local profiler = require('source.plugins.tools.profiler.profiler').new()
    profiler:beginLoad('statsScene')
    self:check(type(katsa.loadNote) == 'function', 'A load opens the note hook for lower layers')
    katsa.loadNote('model', 5, 'a.glb')
    katsa.loadNote('model', 9, 'b.glb')
    profiler:markLoad('Create world')
    profiler:finishLoad()
    local notes = profiler.loading.notes
    self:check(
        notes.model.count == 2 and notes.model.ms == 14,
        'The model counter adds up count and time'
    )
    self:check(notes.model.slow[1].label == 'b.glb', 'The heaviest item is listed first')
    self:check(katsa.loadNote == nil, 'The note hook closes when the load is finished')
    -- Importers time their stages only while a load is open.
    local Timing = require('source.engine.import.timing')
    self:check(Timing.start() == nil, 'Importer timing is off outside a load')
    profiler:beginLoad('timing')
    local started = Timing.start()
    Timing.stop('glb: test', started, 'x')
    self:check(
        profiler.loading.notes['glb: test'].count == 1,
        'Importer timing reports into the open load'
    )
    profiler:finishLoad()
end

return Module
