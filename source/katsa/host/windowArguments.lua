-- The window options a program can be started with, as command line arguments:
--   --window-size 640x360   --window-position 100,80   --window-title "Tools"   --window-borderless
-- One table describes each option. The host (boot.lua) reads them into the window settings before
-- the window is created, and katsa.process.openScene writes them for the program it starts, so the
-- spelling exists in one place only.
local WindowArguments = {}

-- keys: the window settings the option sets; separator: how a number pair is written; text and
-- switch options have one key (a switch takes no value).
local OPTIONS = {
    { flag = '--window-size', keys = { 'width', 'height' }, separator = 'x' },
    { flag = '--window-position', keys = { 'x', 'y' }, separator = ',' },
    { flag = '--window-title', keys = { 'title' }, text = true },
    { flag = '--window-borderless', keys = { 'borderless' }, switch = true },
}

local function split(value, separator, count)
    local result = {}
    for part in tostring(value):gmatch('[^' .. separator .. ']+') do
        result[#result + 1] = tonumber(part)
    end
    if #result ~= count then
        return nil
    end
    for index = 1, count do
        if result[index] == nil then
            return nil
        end
    end
    return result
end

-- The arguments for `options` ({ width, height, x, y, title, borderless }; any may be missing).
-- A pair is written only when both of its numbers are given.
function WindowArguments.build(options)
    local arguments = {}
    for _, option in ipairs(OPTIONS) do
        local values = {}
        for _, key in ipairs(option.keys) do
            values[#values + 1] = options[key]
        end
        if option.switch then
            if values[1] then
                arguments[#arguments + 1] = option.flag
            end
        elseif #values == #option.keys and not (values[1] == nil or values[#values] == nil) then
            arguments[#arguments + 1] = option.flag
            arguments[#arguments + 1] = option.text and tostring(values[1])
                or table.concat(values, option.separator)
        end
    end
    return arguments
end

-- Reads the window options out of `arguments` (a list of strings) into the `window` settings
-- table. Returns the names of the options that could not be read (a pair that is not two numbers,
-- a missing value), so the caller can say so.
function WindowArguments.apply(window, arguments)
    local problems = {}
    for index, argument in ipairs(arguments or {}) do
        for _, option in ipairs(OPTIONS) do
            if argument == option.flag then
                if option.switch then
                    window[option.keys[1]] = true
                else
                    local value = arguments[index + 1]
                    local parsed = option.text and { value }
                        or value and split(value, option.separator, #option.keys)
                    if parsed and parsed[1] ~= nil then
                        for keyIndex, key in ipairs(option.keys) do
                            window[key] = parsed[keyIndex]
                        end
                    else
                        problems[#problems + 1] = option.flag
                    end
                end
            end
        end
    end
    return problems
end

return WindowArguments
