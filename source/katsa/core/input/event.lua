-- katsa.event: a FIFO of events plus the pump that moves OS events into it.
local Event = {}

local queue, head, tail = {}, 1, 0
local pumpSource
local deferred = {}

-- The platform registers the function that yields OS events as tables { name, ... }.
function Event.setSource(iteratorFactory)
    pumpSource = iteratorFactory
end

-- Appends an event to the queue: a name and any arguments, delivered in order by poll. Built-in
-- names are the ones the window layer sends (keypressed, mousepressed, resize, quit ...); any other
-- name is allowed.
function Event.push(name, ...)
    assert(type(name) == 'string', 'Event name must be a string')
    tail = tail + 1
    queue[tail] = { name, n = select('#', ...), ... }
end

-- Runs `fn` at the start of the next pump (the next frame). Programmatic input uses it to
-- release what it pressed one frame later, so a press is visible for a whole frame.
function Event.defer(fn)
    deferred[#deferred + 1] = fn
end

-- Runs the calls queued with defer, then moves the pending OS events into the queue. Called by the
-- main loop once per frame.
function Event.pump()
    local due = deferred
    if #due > 0 then
        deferred = {}
        for _, fn in ipairs(due) do
            fn()
        end
    end
    if not pumpSource then
        return
    end
    for event in pumpSource() do
        tail = tail + 1
        queue[tail] = event
    end
end

local function unpackEvent(event)
    return event[1], unpack(event, 2, event.n and event.n + 1 or #event)
end

-- Iterator over queued events: for name, a, b, c in katsa.event.poll() do ... end
function Event.poll()
    return function()
        if head > tail then
            head, tail = 1, 0
            return nil
        end
        local event = queue[head]
        queue[head] = nil
        head = head + 1
        return unpackEvent(event)
    end
end

-- Pumps pending work and returns the next event, or nil when the queue is empty. It does not block.
function Event.wait()
    Event.pump()
    if head <= tail then
        return Event.poll()()
    end
    return nil
end

-- Discards every queued event.
function Event.clear()
    queue, head, tail = {}, 1, 0
end

-- Asks the program to quit. exitStatus becomes the process exit code (0 when nil). Scenes may
-- refuse through their quit callback.
function Event.quit(exitStatus)
    Event.push('quit', exitStatus)
end

return Event
