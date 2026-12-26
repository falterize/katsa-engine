local Describe = require('../core.util.describe')

local Paths = {}

-- A rejected identifier or path is quoted back with the rule it breaks.
local function check(condition, value, rule)
    if not condition then
        error(('%s is not a valid data name: %s'):format(Describe.value(value), rule), 3)
    end
end

function Paths.identifier(value)
    check(
        type(value) == 'string' and value:match('^[%w_-]+$'),
        value,
        'a save identifier uses only letters, digits, "_" and "-"'
    )
    check(
        #value <= 80,
        value,
        ('a save identifier has at most 80 characters (it has %d)'):format(#value)
    )
    return value
end

function Paths.relative(value, directory)
    check(type(value) == 'string', value, 'a data file path must be a string')
    check(
        #value <= 1024,
        value,
        ('a data file path has at most 1024 characters (it has %d)'):format(#value)
    )
    if directory and value == '' then
        return value
    end
    value = value:gsub('\\', '/')
    check(value ~= '', value, 'a data file path must not be empty')
    check(
        not value:find('[%c:*?"<>|]'),
        value,
        'a data file path cannot contain control characters or : * ? " < > |'
    )
    check(
        value:sub(1, 1) ~= '/' and value:sub(-1) ~= '/' and not value:find('//', 1, true),
        value,
        'use a relative data file path: no leading or trailing "/" and no "//"'
    )
    for part in value:gmatch('[^/]+') do
        check(
            part ~= '.' and part ~= '..' and not part:find('[ .]$'),
            value,
            ('the segment "%s" is "." or "..", or ends with a space or a dot'):format(part)
        )
        local stem = (part:match('^[^.]+') or part):upper()
        check(
            stem ~= 'CON'
                and stem ~= 'PRN'
                and stem ~= 'AUX'
                and stem ~= 'NUL'
                and not stem:match('^COM[1-9]$')
                and not stem:match('^LPT[1-9]$'),
            value,
            ('"%s" is a name Windows reserves'):format(part)
        )
    end
    check(
        directory or not value:lower():match('%.tmp$') and not value:lower():match('%.bak$'),
        value,
        'the .tmp and .bak suffixes are reserved for data recovery'
    )
    return value
end

function Paths.namespace(value)
    value = Paths.relative(value, true)
    check(value ~= '', value, 'a data scope must have a name')
    for part in value:gmatch('[^/]+') do
        check(
            #part <= 80,
            value,
            ('the scope segment "%s" is longer than 80 characters'):format(part)
        )
    end
    return value
end

return Paths
