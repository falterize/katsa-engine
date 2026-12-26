-- Error reports with the full call stack. A `pcall` that rethrows loses the stack of the original
-- error, so anything that catches an error and passes it on catches it with `Traceback.handler`
-- (`xpcall(fn, Traceback.handler, ...)`): the stack is read where the error happened.
local Traceback = {}

local MARK = 'stack traceback:'

-- The message of a caught error with its stack, added once. Errors that are not text (tables
-- thrown on purpose) pass through untouched.
function Traceback.handler(message)
    if type(message) ~= 'string' then
        return message
    end
    if message:find(MARK, 1, true) then
        return message
    end
    return debug.traceback(message, 2)
end

-- `message` with `context` in front, for a caller that adds where the error happened ("Cannot
-- create Mesh3D "Crate": ...") before passing it on. The stack, if any, stays as it was.
function Traceback.prefix(context, message)
    if type(message) ~= 'string' then
        return message
    end
    if message:sub(1, #context) == context then
        return message
    end
    return context .. message
end

-- The report shown on the error screen: the original message and stack. Handlers further up add
-- the stack of the place that rethrew it; that second block only repeats the first, so it is cut.
function Traceback.report(message)
    local text = tostring(message)
    local first = text:find(MARK, 1, true)
    local second = first and text:find('\n' .. MARK, first + #MARK, true)
    if second then
        text = text:sub(1, second - 1)
    end
    if first then
        return text
    end
    return debug.traceback(text, 3)
end

return Traceback
