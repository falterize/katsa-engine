-- katsa.app: conf.app defaults and validation, run-time icon/title changes, default icon asset;
-- app.orientation fixes the way a phone may turn the game (the APK manifest and SDL's hint).
local Module = {}

function Module.run(self)
    local App = katsa.app
    local info = App.configure({
        identity = 'my-game',
        title = 'My Game',
        app = { version = '2.3.4' },
    })
    self:check(
        info.assemblyName == 'my-game' and info.product == 'My Game',
        'App names default to identity and title'
    )
    self:check(
        info.fileVersion == '2.3.4.0' and info.informationalVersion == '2.3.4',
        'App versions derive from app.version'
    )
    self:check(info.packageId == 'com.katsa.mygame', 'The package id derives from the identity')
    self:check(
        App.configure({ identity = 'x', version = '1.0.9a' }).version == '1.0.0',
        'conf.version is the engine version and never the game version'
    )

    local custom = App.configure({
        identity = 'x',
        app = { product = 'P', company = 'C', assemblyName = 'Px', fileVersion = '9.8.7.6' },
    })
    self:check(
        custom.company == 'C' and custom.assemblyName == 'Px' and custom.fileVersion == '9.8.7.6',
        'conf.app overrides the defaults'
    )
    self:check(
        not pcall(App.configure, { identity = 'x', app = { company = 5 } }),
        'A non-string app field is rejected'
    )

    self:check(info.orientation == 'Any', 'A game may turn any way by default')
    self:check(
        App.configure({ identity = 'x', app = { orientation = 'Landscape' } }).orientation
            == 'Landscape',
        'app.orientation = Landscape is accepted'
    )
    local okSideways, sideways =
        pcall(App.configure, { identity = 'x', app = { orientation = 'Sideways' } })
    self:check(
        not okSideways and tostring(sideways):find('Any, Landscape or Portrait', 1, true) ~= nil,
        'An unknown orientation is rejected with the valid names: ' .. tostring(sideways)
    )
    self:check(
        App.configure({ identity = 'x', app = { orientation = 'Portrait' } }).screenOrientation
            == 'sensorPortrait',
        'The packager gets the manifest value of the orientation'
    )
    local Orientations = require('source.katsa.core.system.orientations')
    local java =
        assert(io.open('android/app/src/main/java/org/katsa/game/KatsaActivity.java')):read('*a')
    local prepare = assert(io.open('android/prepare.py')):read('*a')
    local manifest = assert(io.open('android/app/src/main/AndroidManifest.xml')):read('*a')
    local covered = true
    for _, name in ipairs({ 'Any', 'Landscape', 'Portrait' }) do
        covered = covered
            and java:find('case "' .. Orientations.get(name, 'test').android .. '"', 1, true)
                ~= nil
    end
    self:check(
        covered
            and prepare:find("info['screenOrientation']", 1, true)
            and manifest:find('android:screenOrientation="${screenOrientation}"', 1, true),
        'Every orientation reaches the APK manifest and the activity'
    )
    -- At run time: fixed, freed again, and told apart from an unknown name.
    local Window = katsa.window
    local before = Window.getOrientation()
    local turned = Window.setOrientation('Landscape')
    self:check(
        turned == false and Window.getOrientation() == 'Landscape',
        'setOrientation keeps the setting; the desktop has nothing to turn'
    )
    Window.setOrientation('Any')
    self:check(Window.getOrientation() == 'Any', 'setOrientation(Any) frees the orientation')
    local okUp, up = pcall(Window.setOrientation, 'Upside')
    self:check(
        not okUp
            and tostring(up):find(
                'katsa.window.setOrientation must be Any, Landscape or Portrait',
                1,
                true
            ),
        'An unknown orientation names the function and the valid names: ' .. tostring(up)
    )
    Window.setOrientation(before)
    self:check(
        App.setIcon() == true and App.getIcon():getWidth() == 256,
        'The default icon is a 256 px image and can be set'
    )
    local small = katsa.image.newImageData(16, 16)
    self:check(
        App.setIcon(small) == true and App.getIcon() == small,
        'An ImageData can replace the icon at run time'
    )
    App.setTitle('Renamed')
    self:check(katsa.window.getTitle() == 'Renamed', 'The title changes at run time')
    self:check(
        type(App.setProcessName('katsa-test')) == 'boolean',
        'setProcessName reports whether the OS took it'
    )
end

return Module
