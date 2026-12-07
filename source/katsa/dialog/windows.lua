-- Dialogs and notifications on Windows through the system libraries: the common file dialogs
-- (comdlg32), the folder browser (shell32), a text prompt built as an in-memory dialog template
-- (user32) and a balloon in the notification area (Shell_NotifyIconW).
local ffi = require('ffi')
local Filters = require('./filters')

local Windows = {}

ffi.cdef([[
typedef struct {
    uint32_t lStructSize; void* hwndOwner; void* hInstance;
    const uint16_t* lpstrFilter; uint16_t* lpstrCustomFilter;
    uint32_t nMaxCustFilter; uint32_t nFilterIndex;
    uint16_t* lpstrFile; uint32_t nMaxFile;
    uint16_t* lpstrFileTitle; uint32_t nMaxFileTitle;
    const uint16_t* lpstrInitialDir; const uint16_t* lpstrTitle;
    uint32_t Flags; uint16_t nFileOffset; uint16_t nFileExtension;
    const uint16_t* lpstrDefExt; intptr_t lCustData; void* lpfnHook;
    const uint16_t* lpTemplateName; void* pvReserved; uint32_t dwReserved; uint32_t FlagsEx;
} KatsaOpenFileName;
typedef int (__stdcall *KatsaBrowseProc)(void* window, unsigned int message, intptr_t param, intptr_t data);
typedef struct {
    void* hwndOwner; void* pidlRoot; uint16_t* pszDisplayName; const uint16_t* lpszTitle;
    uint32_t ulFlags; KatsaBrowseProc lpfn; intptr_t lParam; int iImage;
} KatsaBrowseInfo;
typedef struct {
    uint32_t cbSize; void* hWnd; uint32_t uID; uint32_t uFlags; uint32_t uCallbackMessage; void* hIcon;
    uint16_t szTip[128]; uint32_t dwState; uint32_t dwStateMask; uint16_t szInfo[256]; uint32_t uTimeout;
    uint16_t szInfoTitle[64]; uint32_t dwInfoFlags; uint8_t guidItem[16]; void* hBalloonIcon;
} KatsaNotifyIcon;
typedef intptr_t (__stdcall *KatsaDialogProc)(void* window, unsigned int message, uintptr_t first, intptr_t second);

int __stdcall GetOpenFileNameW(KatsaOpenFileName* dialog);
int __stdcall GetSaveFileNameW(KatsaOpenFileName* dialog);
void* __stdcall SHBrowseForFolderW(KatsaBrowseInfo* info);
int __stdcall SHGetPathFromIDListW(void* list, uint16_t* path);
int __stdcall Shell_NotifyIconW(uint32_t message, KatsaNotifyIcon* data);
void __stdcall CoTaskMemFree(void* memory);
long __stdcall OleInitialize(void* reserved);
intptr_t __stdcall SendMessageW(void* window, unsigned int message, uintptr_t first, intptr_t second);
void* __stdcall LoadIconW(void* instance, const uint16_t* name);
intptr_t __stdcall DialogBoxIndirectParamW(void* instance, const void* template, void* parent, KatsaDialogProc procedure, intptr_t param);
int __stdcall EndDialog(void* dialog, intptr_t result);
int __stdcall SetDlgItemTextW(void* dialog, int id, const uint16_t* text);
unsigned int __stdcall GetDlgItemTextW(void* dialog, int id, uint16_t* text, int size);
intptr_t __stdcall SendDlgItemMessageW(void* dialog, int id, unsigned int message, uintptr_t first, intptr_t second);
]])

local comdlg, shell, user, ole
local initialized = false

local function libraries()
    if not comdlg then
        comdlg, shell, user, ole =
            ffi.load('comdlg32'), ffi.load('shell32'), ffi.load('user32'), ffi.load('ole32')
    end
    if not initialized then
        ole.OleInitialize(nil) -- the folder browser's modern style needs COM; S_FALSE when already set up
        initialized = true
    end
end

--------------------------------------------------------------------------------------------------
-- UTF-8 <-> UTF-16 (the strings of the window system)

function Windows.toWide(text)
    local units = {}
    for char in tostring(text):gmatch('[%z\1-\127\194-\244][\128-\191]*') do
        local b1, b2, b3, b4 = char:byte(1, 4)
        local code
        if not b2 then
            code = b1
        elseif not b3 then
            code = (b1 % 0x20) * 0x40 + (b2 % 0x40)
        elseif not b4 then
            code = (b1 % 0x10) * 0x1000 + (b2 % 0x40) * 0x40 + (b3 % 0x40)
        else
            code = (b1 % 0x08) * 0x40000 + (b2 % 0x40) * 0x1000 + (b3 % 0x40) * 0x40 + (b4 % 0x40)
        end
        if code >= 0x10000 then
            code = code - 0x10000
            units[#units + 1] = 0xD800 + math.floor(code / 0x400)
            units[#units + 1] = 0xDC00 + code % 0x400
        else
            units[#units + 1] = code
        end
    end
    local buffer = ffi.new('uint16_t[?]', #units + 1)
    for index, unit in ipairs(units) do
        buffer[index - 1] = unit
    end
    return buffer, #units
end

local function encode(code)
    if code < 0x80 then
        return string.char(code)
    elseif code < 0x800 then
        return string.char(0xC0 + math.floor(code / 0x40), 0x80 + code % 0x40)
    elseif code < 0x10000 then
        return string.char(
            0xE0 + math.floor(code / 0x1000),
            0x80 + math.floor(code / 0x40) % 0x40,
            0x80 + code % 0x40
        )
    end
    return string.char(
        0xF0 + math.floor(code / 0x40000),
        0x80 + math.floor(code / 0x1000) % 0x40,
        0x80 + math.floor(code / 0x40) % 0x40,
        0x80 + code % 0x40
    )
end

-- UTF-8 text of `count` units (or up to the terminator when count is nil), and the next index.
function Windows.fromWide(buffer, offset, count)
    offset = offset or 0
    local finish = offset
    while (count and finish < offset + count) or (not count and buffer[finish] ~= 0) do
        finish = finish + 1
    end
    local parts, index = {}, offset
    while index < finish do
        local unit = buffer[index]
        if unit >= 0xD800 and unit < 0xDC00 and index + 1 < finish then
            unit = 0x10000 + (unit - 0xD800) * 0x400 + (buffer[index + 1] - 0xDC00)
            index = index + 1
        end
        parts[#parts + 1] = encode(unit)
        index = index + 1
    end
    return table.concat(parts), finish + 1
end

--------------------------------------------------------------------------------------------------
-- File and folder dialogs

local function backslashes(path)
    return path and (path:gsub('/', '\\')) or nil
end

local function filterText(filters)
    if #filters == 0 then
        filters = { { name = 'All files', patterns = { '*' } } }
    end
    local parts = {}
    for _, filter in ipairs(filters) do
        local patterns = {}
        for index, item in ipairs(filter.patterns) do
            patterns[index] = item == '*' and '*.*' or item
        end
        parts[#parts + 1] = filter.name .. '\0' .. table.concat(patterns, ';') .. '\0'
    end
    return table.concat(parts) .. '\0'
end

local MAX_PATH_UNITS = 32768
local OFN_OVERWRITEPROMPT, OFN_PATHMUSTEXIST, OFN_FILEMUSTEXIST = 0x2, 0x800, 0x1000
local OFN_NOCHANGEDIR, OFN_ALLOWMULTISELECT, OFN_EXPLORER, OFN_FORCESHOWHIDDEN =
    0x8, 0x200, 0x80000, 0x10000000

local function pickFiles(owner, kind, options)
    local save = kind == 'saveFile'
    local filters = Filters.parse(options.filters)
    local filterBuffer = Windows.toWide(filterText(filters))
    local file = ffi.new('uint16_t[?]', MAX_PATH_UNITS)
    if save and options.filename then
        local initial, count = Windows.toWide(options.filename)
        ffi.copy(file, initial, math.min(count, MAX_PATH_UNITS - 1) * 2)
    end
    local title = Windows.toWide(options.title)
    local directory = options.directory and Windows.toWide(backslashes(options.directory)) or nil
    local dialog = ffi.new('KatsaOpenFileName')
    dialog.lStructSize = ffi.sizeof(dialog)
    dialog.hwndOwner = owner
    dialog.lpstrFilter = filterBuffer
    dialog.nFilterIndex = 1
    dialog.lpstrFile = file
    dialog.nMaxFile = MAX_PATH_UNITS
    dialog.lpstrTitle = title
    dialog.lpstrInitialDir = directory
    local flags = OFN_PATHMUSTEXIST + OFN_NOCHANGEDIR + OFN_EXPLORER
    if save then
        flags = flags + OFN_OVERWRITEPROMPT
        -- A single '*.ext' first pattern lets the dialog add the extension the player left out.
        local first = filters[1] and filters[1].patterns[1]
        if first and first ~= '*' then
            dialog.lpstrDefExt = Windows.toWide(first:sub(3))
        end
    else
        flags = flags + OFN_FILEMUSTEXIST + (kind == 'openFiles' and OFN_ALLOWMULTISELECT or 0)
    end
    if options.showHidden then
        flags = flags + OFN_FORCESHOWHIDDEN
    end
    dialog.Flags = flags
    libraries()
    local ok = (save and comdlg.GetSaveFileNameW(dialog) or comdlg.GetOpenFileNameW(dialog)) ~= 0
    if not ok then
        return {}
    end
    local selected = tonumber(dialog.nFilterIndex) - 1
    -- One name: a full path. Several: the folder, then each file name, separated by NULs.
    local first, nextOffset = Windows.fromWide(file, 0)
    if first == '' then
        return {}
    end
    if file[nextOffset] == 0 then
        return { first }, selected
    end
    local result, offset = {}, nextOffset
    while file[offset] ~= 0 do
        local name
        name, offset = Windows.fromWide(file, offset)
        result[#result + 1] = first .. '\\' .. name
    end
    return result, selected
end

local BIF_RETURNONLYFSDIRS, BIF_EDITBOX, BIF_NEWDIALOGSTYLE = 0x1, 0x10, 0x40
local BFFM_INITIALIZED, BFFM_SETSELECTIONW = 1, 0x467

local function pickFolder(owner, options)
    libraries()
    local info = ffi.new('KatsaBrowseInfo')
    local display = ffi.new('uint16_t[?]', 260)
    local title = Windows.toWide(options.title)
    local directory, callback
    info.hwndOwner = owner
    info.pszDisplayName = display
    info.lpszTitle = title
    info.ulFlags = BIF_RETURNONLYFSDIRS + BIF_EDITBOX + BIF_NEWDIALOGSTYLE
    if options.directory then
        directory = Windows.toWide(backslashes(options.directory))
        callback = ffi.cast('KatsaBrowseProc', function(window, message, _, data)
            if message == BFFM_INITIALIZED then
                user.SendMessageW(window, BFFM_SETSELECTIONW, 1, data)
            end
            return 0
        end)
        info.lpfn = callback
        info.lParam = ffi.cast('intptr_t', ffi.cast('void*', directory))
    end
    local list = shell.SHBrowseForFolderW(info)
    if callback then
        callback:free()
    end
    if list == nil then
        return {}
    end
    local path = ffi.new('uint16_t[?]', 1024)
    local found = shell.SHGetPathFromIDListW(list, path) ~= 0
    ole.CoTaskMemFree(list)
    return found and { (Windows.fromWide(path, 0)) } or {}
end

-- kind: 'openFile', 'openFiles', 'openDir' or 'saveFile'. Returns the chosen paths ({} when the
-- player cancelled) and the 0-based index of the chosen filter.
function Windows.pick(owner, kind, options)
    if kind == 'openDir' then
        return pickFolder(owner, options), 0
    end
    return pickFiles(owner, kind, options)
end

--------------------------------------------------------------------------------------------------
-- The text prompt: one small dialog (message, edit box, OK, Cancel) described in memory.

local bit = require('bit')

local DS_SETFONT, DS_MODALFRAME, DS_CENTER = 0x40, 0x80, 0x800
local WS_POPUP, WS_CAPTION, WS_SYSMENU = 0x80000000, 0xC00000, 0x80000
local WS_CHILD_VISIBLE, WS_TABSTOP = 0x50000000, 0x10000
local ES_AUTOHSCROLL, ES_PASSWORD, WS_EX_CLIENTEDGE = 0x80, 0x20, 0x200
local ID_MESSAGE, ID_EDIT, ID_OK, ID_CANCEL = 100, 101, 1, 2

-- Little-endian writer for the DLGTEMPLATE bytes.
local function newWriter()
    local bytes = {}
    local writer = {}
    function writer.word(value)
        bytes[#bytes + 1] = bit.band(value, 0xFF)
        bytes[#bytes + 1] = bit.band(bit.rshift(value, 8), 0xFF)
    end
    function writer.dword(value)
        writer.word(bit.band(value, 0xFFFF))
        writer.word(bit.band(bit.rshift(value, 16), 0xFFFF))
    end
    function writer.text(value)
        local buffer, count = Windows.toWide(value)
        for index = 0, count do
            writer.word(buffer[index])
        end
    end
    function writer.align()
        while #bytes % 4 ~= 0 do
            bytes[#bytes + 1] = 0
        end
    end
    function writer.bytes()
        local buffer = ffi.new('uint8_t[?]', #bytes)
        for index, value in ipairs(bytes) do
            buffer[index - 1] = value
        end
        return buffer
    end
    return writer
end

-- The template of the prompt, in dialog units. Returns a byte buffer.
function Windows.promptTemplate(options)
    local w = newWriter()
    w.dword(bit.bor(WS_POPUP, WS_CAPTION, WS_SYSMENU, DS_MODALFRAME, DS_CENTER, DS_SETFONT))
    w.dword(0)
    w.word(4) -- items
    w.word(0)
    w.word(0)
    w.word(220)
    w.word(96)
    w.word(0) -- no menu
    w.word(0) -- default class
    w.text(options.title)
    w.word(9)
    w.text('Segoe UI')
    local function item(style, extended, x, y, width, height, id, class, text)
        w.align()
        w.dword(style)
        w.dword(extended)
        w.word(x)
        w.word(y)
        w.word(width)
        w.word(height)
        w.word(id)
        w.word(0xFFFF)
        w.word(class)
        w.text(text)
        w.word(0) -- no creation data
    end
    local edit =
        bit.bor(WS_CHILD_VISIBLE, WS_TABSTOP, ES_AUTOHSCROLL, options.password and ES_PASSWORD or 0)
    item(WS_CHILD_VISIBLE, 0, 7, 7, 206, 30, ID_MESSAGE, 0x0082, options.description)
    item(edit, WS_EX_CLIENTEDGE, 7, 42, 206, 14, ID_EDIT, 0x0081, '')
    item(bit.bor(WS_CHILD_VISIBLE, WS_TABSTOP, 1), 0, 100, 74, 50, 14, ID_OK, 0x0080, 'OK')
    item(bit.bor(WS_CHILD_VISIBLE, WS_TABSTOP), 0, 156, 74, 50, 14, ID_CANCEL, 0x0080, 'Cancel')
    return w.bytes()
end

local WM_INITDIALOG, WM_COMMAND, WM_CLOSE, EM_SETSEL = 0x110, 0x111, 0x10, 0xB1

-- Returns the entered text, or nil when the player cancelled.
function Windows.prompt(owner, options)
    libraries()
    local template = Windows.promptTemplate(options)
    local initial = Windows.toWide(options.text)
    local entered
    local procedure = ffi.cast('KatsaDialogProc', function(window, message, first)
        if message == WM_INITDIALOG then
            user.SetDlgItemTextW(window, ID_EDIT, initial)
            user.SendDlgItemMessageW(window, ID_EDIT, EM_SETSEL, 0, -1)
            return 1
        elseif message == WM_COMMAND then
            local id = tonumber(bit.band(first, 0xFFFF))
            if id == ID_OK then
                local buffer = ffi.new('uint16_t[?]', 4096)
                user.GetDlgItemTextW(window, ID_EDIT, buffer, 4096)
                entered = (Windows.fromWide(buffer, 0))
                user.EndDialog(window, 1)
                return 1
            elseif id == ID_CANCEL then
                user.EndDialog(window, 0)
                return 1
            end
        elseif message == WM_CLOSE then
            user.EndDialog(window, 0)
            return 1
        end
        return 0
    end)
    user.DialogBoxIndirectParamW(nil, template, owner, procedure, 0)
    procedure:free()
    return entered
end

--------------------------------------------------------------------------------------------------
-- Notifications: a balloon of a notification-area icon. The icon stays until the next notification
-- replaces it or `closeNotifications` runs (the program calls it when it quits).

local NIM_ADD, NIM_DELETE = 0, 2
local NIF_ICON, NIF_TIP, NIF_INFO = 0x2, 0x4, 0x10
local BALLOON = { info = 1, warning = 2, error = 3 }
local WM_GETICON = 0x7F
local IDI_APPLICATION = 32512
local ICON_ID = 1

local shown

local function copyText(target, text, capacity)
    local buffer, count = Windows.toWide(text)
    count = math.min(count, capacity - 1)
    for index = 0, count - 1 do
        target[index] = buffer[index]
    end
    target[count] = 0
end

function Windows.closeNotifications()
    if shown then
        libraries()
        shell.Shell_NotifyIconW(NIM_DELETE, shown)
        shown = nil
    end
end

function Windows.notify(owner, options)
    libraries()
    Windows.closeNotifications()
    local data = ffi.new('KatsaNotifyIcon')
    data.cbSize = ffi.sizeof(data)
    data.hWnd = owner
    data.uID = ICON_ID
    data.uFlags = NIF_ICON + NIF_TIP + NIF_INFO
    local icon = owner ~= nil and ffi.cast('void*', user.SendMessageW(owner, WM_GETICON, 0, 0))
        or nil
    if icon == nil then
        icon = user.LoadIconW(nil, ffi.cast('const uint16_t*', IDI_APPLICATION))
    end
    data.hIcon = icon
    copyText(data.szTip, options.title, 128)
    copyText(data.szInfo, options.message, 256)
    copyText(data.szInfoTitle, options.title, 64)
    data.dwInfoFlags = BALLOON[options.type] or 1
    if shell.Shell_NotifyIconW(NIM_ADD, data) == 0 then
        return false
    end
    shown = data
    return true
end

return Windows
