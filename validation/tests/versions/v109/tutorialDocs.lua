-- The tutorials of the manual are real projects: the files in their pages (code blocks with a
-- `title="path"`) are applied page by page to a project made by createProject.py, and the result
-- must start. `run` checks the pages (cheap); `smoke` starts the project after every page.
local Module = {}

local PAGES = 'docs/manual/tutorials/first-3d-game'
local RUSSIAN = 'docs/translations/ru/manual/tutorials/first-3d-game'

local function read(path)
    local handle = assert(io.open(path, 'rb'))
    local text = handle:read('*a')
    handle:close()
    return text
end

local function pages(folder)
    local list = {}
    local handle = io.popen('ls ' .. folder .. "/*.md | sort")
    for path in handle:lines() do
        list[#list + 1] = path
    end
    handle:close()
    return list
end

-- { { path = 'game/...lua', code = '...' }, ... } in page order.
function Module.files(page)
    local out, current, path = {}, nil, nil
    for line in read(page):gmatch('([^\n]*)\n?') do
        local title = line:match('^```lua title="([^"]+)"$')
        if title then
            current, path = {}, title
        elseif current and line:match('^```%s*$') then
            out[#out + 1] = { path = path, code = table.concat(current, '\n') }
            current = nil
        elseif current then
            current[#current + 1] = line
        end
    end
    return out
end

function Module.run(self)
    local english, russian = pages(PAGES), pages(RUSSIAN)
    self:check(
        #english >= 9 and #english == #russian,
        'The 3D tutorial has the same pages in both languages'
    )
    local same, compiles = true, true
    for index, page in ipairs(english) do
        local other = Module.files(russian[index] or page)
        local mine = Module.files(page)
        same = same and #mine == #other
        for position, file in ipairs(mine) do
            same = same and other[position] and other[position].code == file.code
            compiles = compiles and loadstring(file.code, '=' .. page .. ':' .. file.path) ~= nil
        end
    end
    self:check(same, 'English and Russian tutorial pages hold the same project files')
    self:check(compiles, 'Every project file of the tutorial pages compiles')
end

local function shell(command)
    local ok = os.execute(command)
    return ok == 0 or ok == true
end

-- Builds the project of the first `count` pages in `target` and starts it for ten frames.
local function start(count, target)
    local lua = arg and arg[-1] or 'luajit'
    local created = shell('python3 tools/project/createProject.py ' .. target .. ' --name coin-run >/dev/null')
    for index, page in ipairs(pages(PAGES)) do
        if index <= count then
            for _, file in ipairs(Module.files(page)) do
                local handle = assert(io.open(target .. '/' .. file.path, 'wb'))
                handle:write(file.code, '\n')
                handle:close()
            end
        end
    end
    local command = ('timeout 150 %s tools/dev/katsa.lua %s --smoke-test 2>&1'):format(lua, target)
    local handle = io.popen(command)
    local output = handle:read('*a')
    handle:close()
    return created and output:find('PASSED SMOKE', 1, true) ~= nil, output
end

-- every = true starts the project after every page; otherwise only the finished game.
function Module.smoke(self, every)
    local base = os.tmpname()
    os.remove(base)
    local total = #pages(PAGES)
    for count = every and 1 or total, total do
        local target = base .. count
        local ok, output = start(count, target)
        local message = 'The tutorial project starts after page %d: %s'
        self:check(ok, message:format(count, ok and '' or output:sub(-400)))
        os.execute('rm -rf ' .. target)
    end
end

return Module
