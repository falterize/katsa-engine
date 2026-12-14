-- A service that keeps its state while a scene switches it off (pause + resume) and takes new
-- settings through configure.
local Audio = {
    className = 'Audio',
    options = { volume = 1 },
}

function Audio:create(context)
    ServicesLog[#ServicesLog + 1] = 'Audio:create ' .. context.options.volume
end

function Audio:update()
    ServicesLog[#ServicesLog + 1] = 'Audio:update'
end

function Audio:configure(options)
    ServicesLog[#ServicesLog + 1] = 'Audio:configure ' .. options.volume
end

function Audio:pause()
    ServicesLog[#ServicesLog + 1] = 'Audio:pause'
end

function Audio:resume()
    ServicesLog[#ServicesLog + 1] = 'Audio:resume'
end

function Audio:destroy()
    ServicesLog[#ServicesLog + 1] = 'Audio:destroy'
end

return Audio
