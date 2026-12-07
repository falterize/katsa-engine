-- GPU frame time from timer queries (desktop GL); a GLES context simply reports nil.
local Module = {}

function Module.run(self)
    for _ = 1, 8 do
        katsa.graphics.clear(0.1, 0.1, 0.1, 1)
        katsa.graphics.present()
    end
    local value = katsa.graphics.getStats().gpumilliseconds
    self:check(
        value == nil or (type(value) == 'number' and value >= 0),
        'The GPU frame time is a number or absent'
    )
    print('GPUTIMER', value)
end

return Module
