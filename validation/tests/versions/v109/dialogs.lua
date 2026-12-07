-- Native dialogs and notifications: filters, the command lines of the desktop helpers, the
-- Windows string and template helpers and argument checks. A real dialog would wait for a click,
-- so none is opened here.
local Filters = require('source.katsa.dialog.filters')
local Posix = require('source.katsa.dialog.posix')
local Windows = require('source.katsa.dialog.windows')
local ffi = require('ffi')

local Module = {}

function Module.run(self)
    local parsed = Filters.parse({ '*.png, *.jpg ; Images', '*', '*.txt, *.md ; Text' })
    self:check(
        parsed[1].name == 'Images'
            and parsed[1].patterns[2] == '*.jpg'
            and parsed[2].patterns[1] == '*',
        'Godot filter strings give a name and patterns'
    )
    self:check(
        parsed[3].name == 'Text' and parsed[3].patterns[2] == '*.md',
        'A third filter string gives its own name and patterns'
    )
    local extensions = Filters.extensions(Filters.parse({ '*.png, *.jpg' }))
    self:check(
        #extensions == 2 and extensions[1] == 'png',
        'The extensions come without the wildcard'
    )
    self:check(
        Filters.extensions(Filters.parse({ '*' })) == nil,
        'An any-file filter has no extension list'
    )

    local options = {
        title = "It's mine",
        description = 'Name?',
        text = 'x',
        password = false,
        directory = '/home/me',
        filename = 'a.png',
        filters = Filters.parse({ '*.png ; Pictures' }),
    }
    local zenity = Posix.commands('openFiles', options, 'Linux')[1].command
    self:check(
        zenity:find('--multiple', 1, true)
            and zenity:find("'It'\\''s mine'", 1, true)
            and zenity:find('Pictures | *.png', 1, true),
        'The zenity command quotes the title and lists the filter'
    )
    local save = Posix.commands('saveFile', options, 'Linux')[1].command
    self:check(
        save:find('--save', 1, true) and save:find('/home/me/a.png', 1, true),
        'The save dialog starts at folder and name'
    )
    local kde = Posix.commands('openDir', options, 'Linux')[2].command
    self:check(kde:find('--getexistingdirectory', 1, true), 'The kdialog command picks a folder')
    local mac = Posix.commands('openFile', options, 'OSX')[1].command
    self:check(mac:find('of type {"png"}', 1, true), 'The macOS script filters by extension')
    local prompt = Posix.commands('input', options, 'OSX')[1].command
    self:check(prompt:find('text returned of', 1, true), 'The macOS prompt returns the typed text')
    local notice =
        Posix.commands('notify', { title = 'T', message = 'M', type = 'error' }, 'Linux')[1].command
    self:check(
        notice:find('notify-send', 1, true) and notice:find('critical', 1, true),
        'An error notification is critical on Linux'
    )

    local text = 'A\xD0\x96\xE2\x82\xAC\xF0\x9F\x98\x80'
    local wide, count = Windows.toWide(text)
    self:check(
        count == 5 and Windows.fromWide(wide, 0) == text,
        'UTF-8 text survives a round trip through UTF-16'
    )
    local template =
        Windows.promptTemplate({ title = 'Name', description = 'Your name?', password = false })
    self:check(
        ffi.sizeof(template) > 100 and template[0] == 0xC0 and template[3] == 0x80,
        'The prompt template starts with the dialog style'
    )

    self:check(
        not pcall(katsa.window.fileDialogShow, 'T', '', '', false, 'bogus', {}),
        'An unknown file dialog mode is refused'
    )
    self:check(
        not pcall(katsa.notification.show, 'T', 'M', { type = 'bogus' }),
        'An unknown notification type is refused'
    )
    self:check(
        katsa.notification.hasPermission() == true,
        'Desktops need no notification permission'
    )
    self:check(
        type(katsa.notification.isSupported()) == 'boolean',
        'Notification support is a boolean'
    )
    self:check(
        type(katsa.window.requestAttention(false)) == 'boolean',
        'Requesting attention answers whether it worked'
    )
    self:check(
        type(katsa.window.cancelAttention()) == 'boolean',
        'Cancelling attention answers whether it worked'
    )
end

return Module
