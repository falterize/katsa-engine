-- katsa.app: conf.app defaults and validation, run-time icon/title changes, default icon asset.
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
