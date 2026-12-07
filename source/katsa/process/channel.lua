-- A message channel between two programs of the same game (the one that started the other with
-- `katsa.process.openScene(..., { channel = 'name' })` and the started one). Each side appends
-- JSON lines to its own file in the save directory (`ipc/<name>.<role>`) and reads the other's, so
-- it needs nothing but the file system: no sockets, no ports, and it works the same on every
-- desktop system. Messages are `name` plus plain values (numbers, strings, booleans, tables of
-- those; no functions, no nil holes), delivered from `katsa.update`, at most `POLL` seconds late.
--
--   host:    local child = katsa.process.openScene('viewer', { channel = 'viewer' })
--            child.channel:send('load', 'level1.xml')
--   child:   local channel = katsa.process.getChannel()          -- from --channel on its command
--            line
--            channel:on('load', function(path) ... end); channel:send('ready')
local Json = require('vendor.json')

local Channel = {}
Channel.__index = Channel

local POLL = 0.05
local open = {}

local function path(name, role)
    return 'ipc/' .. name .. '.' .. role
end

-- role: 'host' (starts fresh files) or 'child'.
function Channel.open(name, role)
    assert(
        type(name) == 'string' and name:match('^[%w_%-]+$'),
        'A channel name is letters, digits, _ or -'
    )
    assert(role == 'host' or role == 'child', 'The role is host or child')
    local other = role == 'host' and 'child' or 'host'
    local self = setmetatable({
        name = name,
        role = role,
        out = path(name, role),
        into = path(name, other),
        offset = 0,
        handlers = {},
        elapsed = 0,
    }, Channel)
    if role == 'host' then
        katsa.filesystem.remove(self.out)
        katsa.filesystem.remove(self.into)
    end
    -- A child reads everything the host said before it was ready (offset 0).
    open[#open + 1] = self
    return self
end

-- Sends a message to the other side.
function Channel:send(name, ...)
    assert(not self.closed, 'The channel is closed')
    assert(type(name) == 'string', 'A message needs a name')
    local ok, line = pcall(Json.encode, { name, { ... }, select('#', ...) })
    assert(ok, 'The message values cannot be sent: ' .. tostring(line))
    assert(katsa.filesystem.append(self.out, line .. '\n'))
end

-- Calls `handler(...)` for every message named `name`. Returns the channel.
function Channel:on(name, handler)
    assert(type(handler) == 'function', 'A handler is a function')
    self.handlers[name] = self.handlers[name] or {}
    table.insert(self.handlers[name], handler)
    return self
end

-- Reads what the other side added since the last call and delivers it. Called by pollAll.
function Channel:poll()
    local info = katsa.filesystem.getInfo(self.into)
    if not info or info.size <= self.offset then
        return 0
    end
    local text = katsa.filesystem.read(self.into)
    local count = 0
    while true do
        local finish = text:find('\n', self.offset + 1, true)
        if not finish then
            break
        end
        local line = text:sub(self.offset + 1, finish - 1)
        self.offset = finish
        local ok, message = pcall(Json.decode, line)
        if ok and type(message) == 'table' then
            count = count + 1
            local values = message[2] or {}
            for _, handler in ipairs(self.handlers[message[1]] or {}) do
                handler(unpack(values, 1, message[3] or #values))
            end
        end
    end
    return count
end

function Channel:close()
    if self.closed then
        return
    end
    self.closed = true
    for index, other in ipairs(open) do
        if other == self then
            table.remove(open, index)
            break
        end
    end
    katsa.filesystem.remove(self.out)
end

-- Polls every open channel, at most every POLL seconds. Called from the frame by the bootstrap.
function Channel.pollAll(dt)
    if #open == 0 then
        return
    end
    for _, channel in ipairs({ unpack(open) }) do
        channel.elapsed = channel.elapsed + dt
        if channel.elapsed >= POLL then
            channel.elapsed = 0
            channel:poll()
        end
    end
end

function Channel.closeAll()
    for index = #open, 1, -1 do
        open[index]:close()
    end
end

return Channel
