-- Modules declare a global with `className = 'Name'` under scripts/: scanned as text, loaded on
-- first use, in a project scope (on _G) and a scene scope (that scene only).
local ClassNames = require('source.engine.core.classNames')
local Package = require('source.engine.scenes.package')

local Module = {}

local FIXTURES = 'validation/tests/fixtures/classNames/'

local function fails(fn, text)
    local ok, message = pcall(fn)
    return not ok and tostring(message):find(text, 1, true) ~= nil
end

function Module.run(self)
    self:check(
        ClassNames.parse("return {\n    className = 'Bag',\n}") == 'Bag',
        'className is read from the table'
    )
    self:check(
        ClassNames.parse("-- className = 'Bag'\n-- { className = 'Bag' }\nreturn {}") == nil,
        'a comment does not declare a class'
    )
    self:check(
        ClassNames.parse('local module = { className = "TestClass" }') == 'TestClass'
            and ClassNames.parse("local module = {className = 'Tight'}\nreturn module")
                == 'Tight',
        'a one-line table declares a class, with either kind of quotes'
    )
    self:check(
        ClassNames.parse("local world = root:find({ className = 'World3D' })") == nil,
        'a call with a className argument is not a declaration'
    )

    local index = ClassNames.installProject(FIXTURES .. 'project')
    self:check(
        fails(function()
            ClassNames.scan(FIXTURES .. 'project', index)
        end, 'declared twice'),
        'a scope cannot reuse a name of an outer scope'
    )
    self:check(rawget(_G, 'Bag') == nil, 'a project class is not loaded before its first use')
    local bag = Bag.new()
    self:check(
        rawget(_G, 'Bag') ~= nil and bag.items[1].name == 'apple',
        'a project class loads on first use and sees other project classes as globals'
    )
    self:check(index.Bag.module == 'scripts.bag', 'the entry names the module to require')

    local package = Package.open(FIXTURES .. 'scene')
    package:require('scripts.plain.helper')
    local env = package.environment
    self:check(
        rawget(env, 'Door') == nil and rawget(_G, 'Door') == nil,
        'a scene class is not loaded early'
    )
    local door = env.Door.new()
    self:check(
        door.key.name == 'key' and door.frame == env.Frame and rawget(_G, 'Door') == nil,
        'a scene class sees project and scene classes and stays out of _G'
    )
    self:check(env.math == math and env.Nonexistent == nil, 'plain globals still resolve')
    self:check(
        package:require('scripts.plain.helper').value == 7,
        'a module without className stays a module'
    )
    self:check(package:loadClasses() == 2, 'loadClasses loads every class of the scene')
    package:release()

    self:check(
        fails(function()
            ClassNames.scan(FIXTURES .. 'reserved')
        end, 'already a global'),
        'a built-in global name is refused'
    )
    self:check(
        fails(function()
            ClassNames.scan(FIXTURES .. 'lowercase')
        end, 'PascalCase'),
        'a class name must be PascalCase'
    )
    local mismatch = ClassNames.scan(FIXTURES .. 'mismatch')
    self:check(
        fails(function()
            ClassNames.loadAll(mismatch, ClassNames.requireRooted)
        end, 'must return a table with className'),
        'the loaded module must carry the declared name'
    )
    self:check(
        ClassNames.loadAll(index, ClassNames.requireRooted) == 2,
        'loadAll loads every project class'
    )

    ClassNames.uninstall()
    self:check(
        rawget(_G, 'Bag') == nil and getmetatable(_G) == nil,
        'uninstall removes the project scope'
    )
    ClassNames.installProject()
end

return Module
