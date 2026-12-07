-- SDL2 platform backend: window, OpenGL context, input events, clipboard, display metrics.
-- One code path serves Windows, Linux, macOS and Android; GLES 3.0 is requested on Android.
--
-- Backend contract (shared with any future backend such as GLFW or headless):
--   Platform.new(config) -> platform | nil, message
-- platform:setMode(w, h, flags) -> true | nil, message create/resize the window and GL context
--   platform:getMode() -> w, h, flags
--   platform:getDrawableSize() -> pixel width, pixel height
--   platform:getDPIScale() -> number
--   platform:getSafeArea() -> x, y, w, h
--   platform:swap(), platform:setVSync(n), platform:getProcAddress(name)
--   platform:poll() -> iterator of event tables { name, ... } already translated to katsa events
--   platform:getTicks(), platform:setTitle(s), platform:hasFocus(), platform:isVisible()
--   platform:setRelativeMouse(b), platform:getRelativeMouse(), platform:getMousePosition()
-- platform:setTextInput(b), platform:getClipboard(), platform:setClipboard(s), platform:openURL(u)
--   platform:getPrefPath(org, app), platform:close()
local ffi = require('ffi')
local bit = require('bit')
local Native = require('source.katsa.core.native')
local Keys = require('source.katsa.platform.sdl2keys')
local ContentScale = require('source.katsa.platform.contentScale')

ffi.cdef([[
typedef struct SDL_Window SDL_Window;
typedef void* SDL_GLContext;
typedef struct { int32_t x, y, w, h; } SDL_Rect;
typedef struct { uint32_t type; uint32_t timestamp; } SDL_CommonEvent;
typedef struct { uint32_t type, timestamp, windowID; uint8_t event, padding1, padding2, padding3; int32_t data1, data2; } SDL_WindowEvent;
typedef struct { int32_t scancode; int32_t sym; uint16_t mod; uint32_t unused; } SDL_Keysym;
typedef struct { uint32_t type, timestamp, windowID; uint8_t state, repeat_, padding2, padding3; SDL_Keysym keysym; } SDL_KeyboardEvent;
typedef struct { uint32_t type, timestamp, windowID; char text[32]; } SDL_TextInputEvent;
typedef struct { uint32_t type, timestamp, windowID, which, state; int32_t x, y, xrel, yrel; } SDL_MouseMotionEvent;
typedef struct { uint32_t type, timestamp, windowID, which; uint8_t button, state, clicks, padding1; int32_t x, y; } SDL_MouseButtonEvent;
typedef struct { uint32_t type, timestamp, windowID, which; int32_t x, y; uint32_t direction; float preciseX, preciseY; int32_t mouseX, mouseY; } SDL_MouseWheelEvent;
typedef struct { uint32_t type, timestamp; int64_t touchId, fingerId; float x, y, dx, dy, pressure; uint32_t windowID; } SDL_TouchFingerEvent;
typedef struct { uint32_t type, timestamp; char* file; uint32_t windowID; } SDL_DropEvent;
typedef union {
    uint32_t type;
    SDL_CommonEvent common;
    SDL_WindowEvent window;
    SDL_KeyboardEvent key;
    SDL_TextInputEvent text;
    SDL_MouseMotionEvent motion;
    SDL_MouseButtonEvent button;
    SDL_MouseWheelEvent wheel;
    SDL_TouchFingerEvent tfinger;
    SDL_DropEvent drop;
    uint8_t padding[56];
} SDL_Event;

int SDL_Init(uint32_t flags);
void SDL_Quit(void);
const char* SDL_GetError(void);
SDL_Window* SDL_CreateWindow(const char* title, int x, int y, int w, int h, uint32_t flags);
void SDL_DestroyWindow(SDL_Window* window);
void SDL_SetWindowTitle(SDL_Window* window, const char* title);
const char* SDL_GetWindowTitle(SDL_Window* window);
const char* SDL_GetCurrentVideoDriver(void);
typedef struct { uint32_t flags; int buttonid; const char* text; } SDL_MessageBoxButtonData;
typedef struct {
    uint32_t flags; SDL_Window* window; const char* title; const char* message;
    int numbuttons; const SDL_MessageBoxButtonData* buttons; const void* colorScheme;
} SDL_MessageBoxData;
int SDL_FlashWindow(SDL_Window* window, int operation);
int SDL_ShowMessageBox(const SDL_MessageBoxData* data, int* buttonid);
int SDL_ShowSimpleMessageBox(uint32_t flags, const char* title, const char* message, SDL_Window* window);
typedef struct SDL_Surface SDL_Surface;
SDL_Surface* SDL_CreateRGBSurfaceFrom(void* pixels, int width, int height, int depth, int pitch, uint32_t rmask, uint32_t gmask, uint32_t bmask, uint32_t amask);
void SDL_FreeSurface(SDL_Surface* surface);
void SDL_SetWindowIcon(SDL_Window* window, SDL_Surface* icon);
void SDL_SetWindowSize(SDL_Window* window, int w, int h);
void SDL_SetWindowPosition(SDL_Window* window, int x, int y);
void SDL_SetWindowMinimumSize(SDL_Window* window, int w, int h);
int SDL_SetWindowFullscreen(SDL_Window* window, uint32_t flags);
void SDL_GetWindowSize(SDL_Window* window, int* w, int* h);
uint32_t SDL_GetWindowFlags(SDL_Window* window);
void SDL_GL_GetDrawableSize(SDL_Window* window, int* w, int* h);
SDL_GLContext SDL_GL_CreateContext(SDL_Window* window);
void SDL_GL_DeleteContext(SDL_GLContext context);
int SDL_GL_MakeCurrent(SDL_Window* window, SDL_GLContext context);
int SDL_GL_SetAttribute(int attr, int value);
int SDL_GL_SetSwapInterval(int interval);
int SDL_GL_GetSwapInterval(void);
int SDL_GetWindowBordersSize(SDL_Window* window, int* top, int* left, int* bottom, int* right);
void* SDL_GL_GetProcAddress(const char* proc);
void SDL_GL_SwapWindow(SDL_Window* window);
typedef int (*SDL_EventFilter)(void* userdata, SDL_Event* event);
void SDL_AddEventWatch(SDL_EventFilter filter, void* userdata);
int SDL_PollEvent(SDL_Event* event);
int SDL_WaitEventTimeout(SDL_Event* event, int timeout);
uint32_t SDL_GetTicks(void);
int SDL_GetDisplayUsableBounds(int index, SDL_Rect* rect);
int SDL_GetDisplayBounds(int index, SDL_Rect* rect);
int SDL_GetDisplayDPI(int index, float* ddpi, float* hdpi, float* vdpi);
int SDL_SetRelativeMouseMode(int enabled);
int SDL_GetRelativeMouseMode(void);
uint32_t SDL_GetMouseState(int* x, int* y);
uint32_t SDL_GetGlobalMouseState(int* x, int* y);
void SDL_StartTextInput(void);
void SDL_StopTextInput(void);
void SDL_SetTextInputRect(const SDL_Rect* rect);
char* SDL_GetClipboardText(void);
int SDL_SetClipboardText(const char* text);
int SDL_OpenURL(const char* url);
int SDL_SetWindowOpacity(SDL_Window* window, float opacity);
int SDL_GetWindowOpacity(SDL_Window* window, float* opacity);
void SDL_GetWindowPosition(SDL_Window* window, int* x, int* y);
void SDL_SetWindowPosition(SDL_Window* window, int x, int y);
uint32_t SDL_GetWindowID(SDL_Window* window);
void SDL_HideWindow(SDL_Window* window);
void SDL_ShowWindow(SDL_Window* window);
void SDL_RaiseWindow(SDL_Window* window);
void SDL_SetWindowBordered(SDL_Window* window, int bordered);
void SDL_SetWindowResizable(SDL_Window* window, int resizable);
void SDL_SetWindowAlwaysOnTop(SDL_Window* window, int onTop);
int SDL_SetWindowModalFor(SDL_Window* modal, SDL_Window* parent);
void SDL_MinimizeWindow(SDL_Window* window);
void SDL_MaximizeWindow(SDL_Window* window);
void SDL_RestoreWindow(SDL_Window* window);
int SDL_SetWindowInputFocus(SDL_Window* window);
int SDL_GetWindowDisplayIndex(SDL_Window* window);
void SDL_GetWindowMinimumSize(SDL_Window* window, int* w, int* h);
void SDL_GetVersion(uint8_t* version);
typedef struct { uint8_t major, minor, patch; } SDL_version;
typedef struct { SDL_version version; int subsystem; union { struct { void* window; void* hdc; void* hinstance; } win; uint8_t dummy[64]; } info; } SDL_SysWMinfo;
int SDL_GetWindowWMInfo(SDL_Window* window, SDL_SysWMinfo* info);
void SDL_free(void* memory);
char* SDL_GetPrefPath(const char* org, const char* app);
const char* SDL_GetPlatform(void);
int SDL_GetNumVideoDisplays(void);
void SDL_SetHint(const char* name, const char* value);
int SDL_ShowCursor(int toggle);
void SDL_WarpMouseInWindow(SDL_Window* window, int x, int y);
void SDL_SetWindowGrab(SDL_Window* window, int grabbed);
int SDL_GetWindowGrab(SDL_Window* window);
typedef struct SDL_Cursor SDL_Cursor;
SDL_Cursor* SDL_CreateSystemCursor(int id);
void SDL_SetCursor(SDL_Cursor* cursor);
SDL_Cursor* SDL_GetDefaultCursor(void);
void SDL_FreeCursor(SDL_Cursor* cursor);
int SDL_GetCPUCount(void);
const uint8_t* SDL_GetKeyboardState(int* numkeys);
]])

local SDL_INIT_VIDEO, SDL_INIT_EVENTS = 0x20, 0x4000
local WINDOW_FULLSCREEN, WINDOW_OPENGL, WINDOW_SHOWN, WINDOW_HIDDEN = 0x1, 0x2, 0x4, 0x8
local WINDOW_BORDERLESS, WINDOW_RESIZABLE, WINDOW_MINIMIZED = 0x10, 0x20, 0x40
local WINDOW_MAXIMIZED, WINDOW_INPUT_FOCUS, WINDOW_ALLOW_HIGHDPI = 0x80, 0x200, 0x2000
local WINDOW_FULLSCREEN_DESKTOP = 0x1001
local WINDOW_ALWAYS_ON_TOP = 0x8000
local CENTERED = 0x2FFF0000

local ATTR = {
    RED = 0,
    GREEN = 1,
    BLUE = 2,
    ALPHA = 3,
    DOUBLEBUFFER = 5,
    DEPTH = 6,
    STENCIL = 7,
    MULTISAMPLEBUFFERS = 13,
    MULTISAMPLESAMPLES = 14,
    MAJOR = 17,
    MINOR = 18,
    FLAGS = 20,
    PROFILE = 21,
    SHARE = 22,
    FRAMEBUFFER_SRGB = 23,
}
local PROFILE_CORE, PROFILE_ES = 1, 4

local EVENT = {
    QUIT = 0x100,
    WINDOW = 0x200,
    KEYDOWN = 0x300,
    KEYUP = 0x301,
    TEXTINPUT = 0x303,
    MOUSEMOTION = 0x400,
    MOUSEBUTTONDOWN = 0x401,
    MOUSEBUTTONUP = 0x402,
    MOUSEWHEEL = 0x403,
    FINGERDOWN = 0x700,
    FINGERUP = 0x701,
    FINGERMOTION = 0x702,
    DROPFILE = 0x1000,
    LOWMEMORY = 0x106,
}
local WINDOW_EVENT = {
    SHOWN = 1,
    HIDDEN = 2,
    EXPOSED = 3,
    MOVED = 4,
    RESIZED = 5,
    SIZE_CHANGED = 6,
    MINIMIZED = 7,
    MAXIMIZED = 8,
    RESTORED = 9,
    ENTER = 10,
    LEAVE = 11,
    FOCUS_GAINED = 12,
    FOCUS_LOST = 13,
    CLOSE = 14,
}

local Platform = {}
Platform.__index = Platform

local MODAL_AFTER_MS = 30 -- a poll call longer than this is the OS running its own move/size loop
local MODAL_FRAME_MS = 8 -- at most one frame per this many ms from inside that loop

local function sdlError(sdl)
    return ffi.string(sdl.SDL_GetError())
end

function Platform.new(config)
    local sdl, message = Native.load('SDL2')
    if not sdl then
        return nil, message
    end
    sdl.SDL_SetHint('SDL_HINT_VIDEO_X11_NET_WM_BYPASS_COMPOSITOR', '0')
    -- A server has no display: SDL's offscreen video driver gives it a GL context without X or a
    -- desktop. An explicit SDL_VIDEODRIVER wins; if the driver is missing, the default one is used.
    local headless = config and config.headless and not os.getenv('SDL_VIDEODRIVER')
    -- The offscreen driver needs EGL, which only Linux reliably has. Windows and macOS keep their
    -- normal driver and the server's window is created hidden instead.
    local offscreen = headless and ffi.os == 'Linux'
    if offscreen then
        sdl.SDL_SetHint('SDL_VIDEODRIVER', 'offscreen')
    end
    local initialized = sdl.SDL_Init(bit.bor(SDL_INIT_VIDEO, SDL_INIT_EVENTS)) == 0
    if not initialized and offscreen then
        sdl.SDL_SetHint('SDL_VIDEODRIVER', '')
        initialized = sdl.SDL_Init(bit.bor(SDL_INIT_VIDEO, SDL_INIT_EVENTS)) == 0
    end
    if not initialized then
        return nil, 'SDL_Init failed: ' .. sdlError(sdl)
    end
    local self = setmetatable({
        sdl = sdl,
        config = config or {},
        event = ffi.new('SDL_Event'),
        pending = {},
        focus = true,
        visible = true,
        textInput = false,
        mouseX = 0,
        mouseY = 0,
        hidden = headless == true and not offscreen,
        es = Native.os() == 'Android' or (config and config.gles) == true,
        rects = { ffi.new('int[1]'), ffi.new('int[1]') },
    }, Platform)
    self:initGamepads()
    return self
end

function Platform:getName()
    return ffi.string(self.sdl.SDL_GetPlatform())
end

-- flags: resizable, borderless, fullscreen ('desktop' | 'exclusive'), minwidth, minheight, vsync,
-- msaa, depth, stencil, highdpi, x, y, centered, title, srgb
function Platform:setMode(width, height, flags)
    self.rawSize = nil
    flags = flags or {}
    local sdl = self.sdl
    local existing = self.window ~= nil
    if existing then
        local scale = self:getUIScale(self:getShortSide())
        sdl.SDL_SetWindowSize(self.window, width * scale, height * scale)
        if flags.borderless == nil then
            -- keep current decorations
        end
        if flags.fullscreen then
            sdl.SDL_SetWindowFullscreen(
                self.window,
                flags.fullscreen == 'exclusive' and WINDOW_FULLSCREEN or WINDOW_FULLSCREEN_DESKTOP
            )
        else
            sdl.SDL_SetWindowFullscreen(self.window, 0)
        end
        if flags.minwidth and flags.minheight then
            sdl.SDL_SetWindowMinimumSize(self.window, flags.minwidth, flags.minheight)
        end
        if flags.x and flags.y then
            sdl.SDL_SetWindowPosition(self.window, flags.x, flags.y)
        elseif flags.centered ~= false then
            sdl.SDL_SetWindowPosition(self.window, CENTERED, CENTERED)
        end
        self.flags = flags
        -- The size was read (cached) before SDL_SetWindowSize above: drop that stale copy.
        self.rawSize = nil
        self:setVSync(flags.vsync == nil and 1 or flags.vsync)
        return true
    end
    if self.es then
        sdl.SDL_GL_SetAttribute(ATTR.MAJOR, 3)
        sdl.SDL_GL_SetAttribute(ATTR.MINOR, 0)
        sdl.SDL_GL_SetAttribute(ATTR.PROFILE, PROFILE_ES)
    else
        sdl.SDL_GL_SetAttribute(ATTR.MAJOR, 3)
        sdl.SDL_GL_SetAttribute(ATTR.MINOR, 3)
        sdl.SDL_GL_SetAttribute(ATTR.PROFILE, PROFILE_CORE)
    end
    sdl.SDL_GL_SetAttribute(ATTR.DOUBLEBUFFER, 1)
    sdl.SDL_GL_SetAttribute(ATTR.DEPTH, flags.depth or 24)
    sdl.SDL_GL_SetAttribute(ATTR.STENCIL, flags.stencil or 8)
    sdl.SDL_GL_SetAttribute(ATTR.MULTISAMPLEBUFFERS, (flags.msaa or 0) > 0 and 1 or 0)
    sdl.SDL_GL_SetAttribute(ATTR.MULTISAMPLESAMPLES, flags.msaa or 0)
    sdl.SDL_GL_SetAttribute(ATTR.FRAMEBUFFER_SRGB, flags.srgb and 1 or 0)
    -- Destination alpha is on unless `transparent = false`, so a window can be made transparent
    -- later without recreating its context; every window shares this pixel format.
    sdl.SDL_GL_SetAttribute(ATTR.ALPHA, flags.transparent == false and 0 or 8)
    local windowFlags = bit.bor(WINDOW_OPENGL, self.hidden and WINDOW_HIDDEN or WINDOW_SHOWN)
    if flags.highdpi ~= false then
        windowFlags = bit.bor(windowFlags, WINDOW_ALLOW_HIGHDPI)
    end
    if flags.resizable then
        windowFlags = bit.bor(windowFlags, WINDOW_RESIZABLE)
    end
    if flags.borderless then
        windowFlags = bit.bor(windowFlags, WINDOW_BORDERLESS)
    end
    if flags.alwaysontop then
        windowFlags = bit.bor(windowFlags, WINDOW_ALWAYS_ON_TOP)
    end
    if flags.fullscreen then
        windowFlags = bit.bor(
            windowFlags,
            flags.fullscreen == 'exclusive' and WINDOW_FULLSCREEN or WINDOW_FULLSCREEN_DESKTOP
        )
    end
    local x = flags.x or CENTERED
    local y = flags.y or CENTERED
    self.window = sdl.SDL_CreateWindow(
        flags.title or self.config.title or 'Katsa',
        x,
        y,
        width,
        height,
        windowFlags
    )
    if self.window == nil then
        self.window = nil
        return nil, 'Could not create window: ' .. sdlError(sdl)
    end
    self.windowID = sdl.SDL_GetWindowID(self.window)
    self.context = sdl.SDL_GL_CreateContext(self.window)
    if self.context == nil then
        local reason = sdlError(sdl)
        sdl.SDL_DestroyWindow(self.window)
        self.window = nil
        return nil, 'Could not create OpenGL context: ' .. reason
    end
    if flags.minwidth and flags.minheight then
        sdl.SDL_SetWindowMinimumSize(self.window, flags.minwidth, flags.minheight)
    end
    self.flags = flags
    self:setVSync(flags.vsync == nil and 1 or flags.vsync)
    if flags.transparent then
        self:setTransparent(true)
    end
    return true
end

function Platform:setVSync(interval)
    -- Adaptive vsync (-1) falls back to regular vsync where unsupported.
    if self.sdl.SDL_GL_SetSwapInterval(interval) ~= 0 and interval < 0 then
        self.sdl.SDL_GL_SetSwapInterval(1)
    end
    self.vsync = interval
end

-- Window units are SDL pixels divided by the UI scale. The scale is 1 on desktop unless
-- KATSA_UI_SCALE (or `uiscale` in the window flags) is set; on Android it makes the logical window
-- about ANDROID_LOGICAL_HEIGHT units on the short side (landscape height, portrait width), so
-- buttons are finger sized in both orientations. Everything above the
-- platform (layout, pointer coordinates, graphics) works in window units, exactly as with a
-- high-DPI display, because getDPIScale() reports the ratio of drawable pixels to window units.
local ANDROID_LOGICAL_HEIGHT = 540

function Platform:getUIScale(shortSide)
    local fixed = tonumber(os.getenv('KATSA_UI_SCALE')) or (self.flags and self.flags.uiscale)
    if fixed then
        return math.max(0.25, fixed)
    end
    if Native.os() == 'Android' and shortSide and shortSide > 0 then
        return math.min(3, math.max(1, shortSide / ANDROID_LOGICAL_HEIGHT))
    end
    return 1
end

function Platform:getShortSide()
    local rw, rh = self:getRawMode()
    return math.min(rw, rh)
end

-- The size is asked for many times per frame (pointer conversion, layout, drawing) and every
-- call crosses into SDL, which on Android takes a lock shared with the UI thread (9% of a scene's
-- Lua time in a profile). It only changes through setMode or an OS event, so it is read once per
-- frame: the cache is dropped when events are polled, a frame is presented, or the mode is set.
function Platform:getRawMode()
    local cached = self.rawSize
    -- The cache belongs to one window: Platform:target/bind point every call at another window
    -- (extra OS windows), and that window's size must not leak into the main one.
    if cached and cached[3] == self.window then
        return cached[1], cached[2]
    end
    local w, h = self.rects[1], self.rects[2]
    self.sdl.SDL_GetWindowSize(self.window, w, h)
    self.rawSize = { w[0], h[0], self.window }
    return w[0], h[0]
end

function Platform:getMode()
    local rw, rh = self:getRawMode()
    local scale = self:getUIScale(math.min(rw, rh))
    return rw / scale, rh / scale, self.flags or {}
end

function Platform:getDrawableSize()
    local w, h = self.rects[1], self.rects[2]
    self.sdl.SDL_GL_GetDrawableSize(self.window, w, h)
    return w[0], h[0]
end

-- Content scaling (see contentScale.lua) is kept per window: the settings, and the layout worked
-- out from them for the window's current size, which is cached until the size is read again.
-- A number that names the aimed window (its address); for tables kept per window.
function Platform:getWindowKey()
    return tonumber(ffi.cast('intptr_t', self.window))
end

local function contentEntry(self, create)
    local entries = self.contents
    if not entries then
        if not create then
            return nil
        end
        entries = {}
        self.contents = entries
    elseif not create and next(entries) == nil then
        return nil -- no window has scaled content: no cdata is made for the lookup
    end
    local key = self:getWindowKey()
    local entry = entries[key]
    if not entry and create then
        entry = { key = key }
        entries[key] = entry
    end
    return entry
end

function Platform:setContentScale(options)
    local entry = contentEntry(self, true)
    entry.config = ContentScale.normalize(options, entry.config)
    entry.stamp, entry.layout = nil, nil
    entry.revision = (entry.revision or 0) + 1
    return entry.config
end

function Platform:getContentScale()
    local entry = contentEntry(self, false)
    return ContentScale.normalize(nil, entry and entry.config)
end

function Platform:forgetContentScale()
    local entry = contentEntry(self, false)
    if entry then
        self.contents[entry.key] = nil
    end
end

-- The layout of the aimed window, nil when its content is not scaled. `revision` changes with the
-- settings, so the graphics layer knows when to rebuild its canvas.
function Platform:getContentLayout()
    local entry = contentEntry(self, false)
    if not entry or not entry.config or not ContentScale.isActive(entry.config) then
        return nil
    end
    local mw, mh = self:getMode()
    local stamp = self.rawSize
    if entry.layout and stamp and entry.stamp == stamp then
        return entry.layout
    end
    local dw, dh = self:getDrawableSize()
    local layout = ContentScale.layout(entry.config, mw, mh, dw, dh)
    layout.k = dw / math.max(1, mw)
    layout.revision = entry.revision
    entry.layout, entry.stamp = layout, self.rawSize
    return layout
end

-- The size the game sees: the content size when the content is scaled, else the window size.
function Platform:getContentSize()
    local layout = self:getContentLayout()
    if layout then
        return layout.lw, layout.lh
    end
    local w, h = self:getMode()
    return w, h
end

-- A pointer position in window units to game units (unchanged when the content is not scaled).
function Platform:toContent(x, y)
    local layout = self:getContentLayout()
    if layout then
        return ContentScale.toContent(layout, layout.k, x, y)
    end
    return x, y
end

function Platform:deltaToContent(dx, dy)
    local layout = self:getContentLayout()
    if layout then
        return ContentScale.deltaToContent(layout, layout.k, dx, dy)
    end
    return dx, dy
end

-- A position in game units back to window units (warping the pointer).
function Platform:fromContent(x, y)
    local layout = self:getContentLayout()
    if layout then
        return (x * layout.sx + layout.rx) / layout.k, (y * layout.sy + layout.ry) / layout.k
    end
    return x, y
end

-- Drawable pixels per game unit: the content canvas's own density when the content is scaled.
function Platform:getDPIScale()
    local layout = self:getContentLayout()
    if layout then
        return layout.d
    end
    local w = self:getMode()
    local dw = self:getDrawableSize()
    return w > 0 and dw / w or 1
end

function Platform:getSafeArea()
    local rect = ffi.new('SDL_Rect')
    if self.sdl.SDL_GetDisplayUsableBounds(0, rect) == 0 and Native.os() == 'Android' then
        local w, h = self:getMode()
        return 0, 0, w, h
    end
    -- The game's own area: the size it sees when the content is scaled (the window may be larger,
    -- as with the overscan).
    local w, h = self:getContentSize()
    return 0, 0, w, h
end

function Platform:getProcAddress(name)
    local pointer = self.sdl.SDL_GL_GetProcAddress(name)
    return pointer ~= nil and pointer or nil
end

function Platform:swap()
    self.rawSize = nil
    self.sdl.SDL_GL_SwapWindow(self.window)
end

-- Shows a system message box and waits for it. `kind` is the SDL icon flag (error 0x10, warning
-- 0x20, information 0x40). Without buttons it returns whether the box was shown; with a list of
-- button labels it returns the 1-based index of the pressed one (nil when the box could not be
-- shown or was closed). `enter` and `escape` are button indexes answering those keys.
function Platform:showMessageBox(title, message, kind, buttons, attach, enter, escape)
    local window = attach and self.window or nil
    if not buttons then
        return self.sdl.SDL_ShowSimpleMessageBox(kind, title, message, window) == 0
    end
    local list = ffi.new('SDL_MessageBoxButtonData[?]', #buttons)
    local keep = {}
    for index, label in ipairs(buttons) do
        -- Button ids count from 0 and SDL shows them right to left on some systems.
        keep[index] = tostring(label)
        list[index - 1].buttonid = index - 1
        list[index - 1].text = keep[index]
        list[index - 1].flags = (index == enter and 1 or 0) + (index == escape and 2 or 0)
    end
    local data = ffi.new('SDL_MessageBoxData', kind, window, title, message, #buttons, list, nil)
    local pressed = ffi.new('int[1]', -1)
    if self.sdl.SDL_ShowMessageBox(data, pressed) ~= 0 or pressed[0] < 0 then
        return nil
    end
    return pressed[0] + 1
end

-- Asks the system to draw attention to the window (taskbar button flashes, dock icon bounces).
-- `untilFocused` keeps it up until the window is focused; otherwise it flashes briefly. Needs
-- SDL 2.0.16; returns false where the call is missing or the system has no such thing.
function Platform:flashWindow(untilFocused)
    local ok, result = pcall(function()
        return self.sdl.SDL_FlashWindow(self.window, untilFocused and 2 or 1)
    end)
    return ok and result == 0
end

function Platform:cancelFlash()
    local ok, result = pcall(function()
        return self.sdl.SDL_FlashWindow(self.window, 0)
    end)
    return ok and result == 0
end

function Platform:getTicks()
    return self.sdl.SDL_GetTicks()
end

function Platform:setTitle(title)
    if self.window then
        self.sdl.SDL_SetWindowTitle(self.window, title)
    end
    if self.window == (self.mainWindow or self.window) then
        self.config.title = title
    end
end

-- The title of the window the calls are aimed at, as the system has it.
function Platform:getTitle()
    return ffi.string(self.sdl.SDL_GetWindowTitle(self.window))
end

-- Sets the window icon from straight RGBA8 pixels (`width * height * 4` bytes). SDL copies them,
-- so the caller keeps ownership of `pixels`.
function Platform:setIcon(pixels, width, height)
    if not self.window then
        return false
    end
    local sdl = self.sdl
    local surface = sdl.SDL_CreateRGBSurfaceFrom(
        pixels,
        width,
        height,
        32,
        width * 4,
        0xff,
        0xff00,
        0xff0000,
        0xff000000
    )
    if surface == nil then
        return false
    end
    sdl.SDL_SetWindowIcon(self.window, surface)
    sdl.SDL_FreeSurface(surface)
    return true
end

-- The table that keeps focus, visibility and pointer position of the window the calls are aimed
-- at: the platform itself for the main window, the window's record for any other.
function Platform:state()
    if self.mainWindow and self.window ~= self.mainWindow and self.subWindows then
        return self.subWindows[self.sdl.SDL_GetWindowID(self.window)] or self
    end
    return self
end

function Platform:hasFocus()
    return self:state().focus == true
end

function Platform:isVisible()
    return self:state().visible ~= false
end

function Platform:setRelativeMouse(enabled)
    self.sdl.SDL_SetRelativeMouseMode(enabled and 1 or 0)
end

function Platform:getRelativeMouse()
    return self.sdl.SDL_GetRelativeMouseMode() ~= 0
end

function Platform:getMousePosition()
    local x, y = self.rects[1], self.rects[2]
    self.sdl.SDL_GetMouseState(x, y)
    -- getShortSide() reuses the same rects buffers, so copy the pointer position out first.
    local px, py = x[0], y[0]
    local scale = self:getUIScale(self:getShortSide())
    return self:toContent(px / scale, py / scale)
end

-- Where the operating system's pointer is on the desktop, in raw pixels. Unlike getMousePosition
-- it is not what the window last saw: it is right when the pointer is outside the window or was
-- just moved by the program.
function Platform:getScreenMousePosition()
    local x, y = self.rects[1], self.rects[2]
    self.sdl.SDL_GetGlobalMouseState(x, y)
    return x[0], y[0]
end

function Platform:isScancodeDown(name)
    local code = Keys.scancodeByName[name]
    if not code then
        return false
    end
    return self.sdl.SDL_GetKeyboardState(nil)[code] ~= 0
end

-- button: katsa numbering (1 left, 2 right, 3 middle, 4/5 extra).
function Platform:isMouseDown(button)
    local mask = self.sdl.SDL_GetMouseState(nil, nil)
    local bitIndex = button == 1 and 0 or button == 2 and 2 or button == 3 and 1 or button - 1
    return bit.band(mask, bit.lshift(1, bitIndex)) ~= 0
end

function Platform:setCursorVisible(visible)
    self.sdl.SDL_ShowCursor(visible and 1 or 0)
end

function Platform:isCursorVisible()
    return self.sdl.SDL_ShowCursor(-1) == 1 -- -1 only queries
end

-- Moves the pointer; x, y are in the same units getMousePosition returns.
function Platform:setMousePosition(x, y)
    local scale = self:getUIScale(self:getShortSide())
    x, y = self:fromContent(x, y)
    self.sdl.SDL_WarpMouseInWindow(
        self.window,
        math.floor(x * scale + 0.5),
        math.floor(y * scale + 0.5)
    )
end

function Platform:setMouseGrab(grabbed)
    self.sdl.SDL_SetWindowGrab(self.window, grabbed and 1 or 0)
end

function Platform:getMouseGrab()
    return self.sdl.SDL_GetWindowGrab(self.window) ~= 0
end

-- SDL_SystemCursor ids by name.
local SYSTEM_CURSORS = {
    arrow = 0,
    ibeam = 1,
    wait = 2,
    crosshair = 3,
    waitarrow = 4,
    sizenwse = 5,
    sizenesw = 6,
    sizewe = 7,
    sizens = 8,
    sizeall = 9,
    no = 10,
    hand = 11,
}

-- Returns an SDL cursor that is freed with the platform's other resources; nil for unknown names.
function Platform:getSystemCursor(name)
    local id = SYSTEM_CURSORS[name]
    if not id then
        return nil
    end
    self.cursors = self.cursors or {}
    if not self.cursors[name] then
        local cursor = self.sdl.SDL_CreateSystemCursor(id)
        if cursor == nil then
            return nil
        end
        self.cursors[name] = ffi.gc(cursor, self.sdl.SDL_FreeCursor)
    end
    return self.cursors[name]
end

function Platform:setCursor(cursor)
    self.activeCursor = cursor
    self.sdl.SDL_SetCursor(cursor)
end

function Platform:setTextInput(enabled)
    if enabled then
        self.sdl.SDL_StartTextInput()
    else
        self.sdl.SDL_StopTextInput()
    end
    self.textInput = enabled
end

function Platform:getClipboard()
    local text = self.sdl.SDL_GetClipboardText()
    if text == nil then
        return ''
    end
    local value = ffi.string(text)
    self.sdl.SDL_free(text)
    return value
end

function Platform:setClipboard(text)
    self.sdl.SDL_SetClipboardText(text)
end

function Platform:openURL(url)
    return self.sdl.SDL_OpenURL(url) == 0
end

function Platform:getPrefPath(organization, application)
    local path = self.sdl.SDL_GetPrefPath(organization, application)
    if path == nil then
        return nil
    end
    local value = ffi.string(path):gsub('[\\/]+$', '')
    self.sdl.SDL_free(path)
    return value
end

function Platform:getProcessorCount()
    return self.sdl.SDL_GetCPUCount()
end

local buttonNames = { 'l', 'm', 'r', 'x1', 'x2' }
local loveButtons = { 1, 3, 2, 4, 5 } -- SDL left, middle, right, x1, x2 -> katsa 1, 3, 2 ...

-- Translates one SDL event to a katsa event table, or nil for events katsa ignores.
-- The id of the window an event was raised for, or nil for events that have none.
function Platform:windowIdOf(e)
    local t = e.type
    if t == EVENT.WINDOW then
        return e.window.windowID
    elseif t == EVENT.KEYDOWN or t == EVENT.KEYUP then
        return e.key.windowID
    elseif t == EVENT.TEXTINPUT then
        return e.text.windowID
    elseif t == EVENT.MOUSEMOTION then
        return e.motion.windowID
    elseif t == EVENT.MOUSEBUTTONDOWN or t == EVENT.MOUSEBUTTONUP then
        return e.button.windowID
    elseif t == EVENT.MOUSEWHEEL then
        return e.wheel.windowID
    elseif t == EVENT.FINGERDOWN or t == EVENT.FINGERUP or t == EVENT.FINGERMOTION then
        return e.tfinger.windowID
    elseif t == EVENT.DROPFILE then
        return e.drop.windowID
    end
    return nil
end

-- Events of a window other than the main one are translated with the calls aimed at that window
-- (its size, its pointer scale) and wrapped: { 'window', id, { name, ... } }. The frame loop hands
-- them to katsa.window.deliver, which gives them to that window's scenes in the order they came.
function Platform:translateFor(record, e)
    local previous = self.window
    self:target(record.raw)
    local ok, event = pcall(self.translateEvent, self, e, record)
    self:target(previous)
    if not ok then
        error(event, 0)
    end
    return event and { 'window', record.id, event } or nil
end

function Platform:translate(e)
    local t = e.type
    if self:isGamepadEvent(t) then
        return self:translateGamepad(e)
    end
    local owner = self:windowIdOf(e)
    local record = owner and self.subWindows and self.subWindows[owner]
    if record then
        return self:translateFor(record, e)
    end
    -- Whatever is left must belong to the main window. Events of a window that was just closed
    -- (its HIDDEN, FOCUS_LOST, CLOSE...) still arrive after its record is gone; taken as the main
    -- window's they turned the game "unfocused and hidden" (a frozen scene) or even quit it.
    if
        owner
        and owner ~= 0
        and owner ~= self.sdl.SDL_GetWindowID(self.mainWindow or self.window)
    then
        return nil
    end
    return self:translateEvent(e, self)
end

-- One SDL event as { name, ... } for the window the calls are aimed at. `state` is the table that
-- keeps that window's focus, visibility and pointer position (the platform, or a window record);
-- a close request of the main window is a 'quit', of any other a 'close'.
function Platform:translateEvent(e, state)
    local t = e.type
    if t == EVENT.QUIT then
        return { 'quit' }
    elseif t == EVENT.KEYDOWN or t == EVENT.KEYUP then
        local key, scancode = Keys.fromSDL(e.key.keysym.sym, e.key.keysym.scancode)
        if t == EVENT.KEYDOWN then
            return { 'keypressed', key, scancode, e.key.repeat_ ~= 0 }
        end
        return { 'keyreleased', key, scancode }
    elseif t == EVENT.TEXTINPUT then
        return { 'textinput', ffi.string(e.text.text) }
    elseif t == EVENT.MOUSEMOTION then
        local touch = e.motion.which == 0xFFFFFFFF
        local scale = self:getUIScale(self:getShortSide())
        state.mouseX, state.mouseY = self:toContent(e.motion.x / scale, e.motion.y / scale)
        local dx, dy = self:deltaToContent(e.motion.xrel / scale, e.motion.yrel / scale)
        return { 'mousemoved', state.mouseX, state.mouseY, dx, dy, touch }
    elseif t == EVENT.MOUSEBUTTONDOWN or t == EVENT.MOUSEBUTTONUP then
        local button = e.button.button
        local mapped = button == 1 and 1 or button == 3 and 2 or button == 2 and 3 or button
        local touch = e.button.which == 0xFFFFFFFF
        local scale = self:getUIScale(self:getShortSide())
        local bx, by = self:toContent(e.button.x / scale, e.button.y / scale)
        return {
            t == EVENT.MOUSEBUTTONDOWN and 'mousepressed' or 'mousereleased',
            bx,
            by,
            mapped,
            touch,
            e.button.clicks,
        }
    elseif t == EVENT.MOUSEWHEEL then
        local flip = e.wheel.direction == 1 and -1 or 1
        return { 'wheelmoved', e.wheel.x * flip, e.wheel.y * flip }
    elseif t == EVENT.FINGERDOWN or t == EVENT.FINGERUP or t == EVENT.FINGERMOTION then
        local w, h = self:getMode()
        local id = tonumber(e.tfinger.fingerId)
        local name = 'touchmoved'
        if t == EVENT.FINGERDOWN then
            name = 'touchpressed'
        elseif t == EVENT.FINGERUP then
            name = 'touchreleased'
        end
        local finger = e.tfinger
        local x, y, dx, dy = finger.x * w, finger.y * h, finger.dx * w, finger.dy * h
        x, y = self:toContent(x, y)
        dx, dy = self:deltaToContent(dx, dy)
        return { name, id, x, y, dx, dy, finger.pressure }
    elseif t == EVENT.DROPFILE then
        local path = ffi.string(e.drop.file)
        self.sdl.SDL_free(e.drop.file)
        return { 'filedropped', path }
    elseif t == EVENT.LOWMEMORY then
        return { 'lowmemory' }
    elseif t == EVENT.WINDOW then
        local kind = e.window.event
        if kind == WINDOW_EVENT.SIZE_CHANGED or kind == WINDOW_EVENT.RESIZED then
            self.rawSize = nil
            local w, h = self:getContentSize()
            return { 'resize', w, h }
        elseif kind == WINDOW_EVENT.FOCUS_GAINED then
            state.focus = true
            return { 'focus', true }
        elseif kind == WINDOW_EVENT.FOCUS_LOST then
            state.focus = false
            return { 'focus', false }
        elseif kind == WINDOW_EVENT.MINIMIZED or kind == WINDOW_EVENT.HIDDEN then
            state.visible = false
            return { 'visible', false }
        elseif
            kind == WINDOW_EVENT.RESTORED
            or kind == WINDOW_EVENT.SHOWN
            or kind == WINDOW_EVENT.MAXIMIZED
        then
            state.visible = true
            return { 'visible', true }
        elseif kind == WINDOW_EVENT.CLOSE then
            if state == self then
                -- The main window quits the program unless its quit-on-close flag is switched off;
                -- then the close only hides it.
                local main = katsa.window.get('main')
                if main and not main:getQuitOnClose() then
                    self:setVisible(false)
                    return nil
                end
                return { 'quit' }
            end
            return { 'close' }
        end
    end
    return nil
end

local SLOW_POLL_MS = 100 -- a single frame's SDL_PollEvent calls beyond this are logged with a breakdown

local function eventName(key)
    local kind, window = key % 256, math.floor(key / 256)
    for name, value in pairs(WINDOW_EVENT) do
        if value == kind and window == EVENT.WINDOW then
            return 'window.' .. name
        end
    end
    return 'event ' .. window .. (kind > 0 and ('.' .. kind) or '')
end

-- Writes what SDL delivered during a slow poll: a message storm from the extra windows shows up
-- here as thousands of one kind (MOVED, EXPOSED...), a driver stall as few events and many ms.
local function reportSlowPoll(self, spent)
    local rows = {}
    for key, count in pairs(self.pollCounts) do
        rows[#rows + 1] = { key = key, count = count }
    end
    table.sort(rows, function(a, b)
        return a.count > b.count
    end)
    local parts = {}
    for index = 1, math.min(5, #rows) do
        parts[index] = eventName(rows[index].key) .. ' x' .. rows[index].count
    end
    require('source.katsa.core.log').write(
        'warn',
        ('Slow SDL poll: %d ms in %d events (%s)'):format(
            spent,
            self.pollEvents,
            table.concat(parts, ', ')
        ),
        'window',
        true
    )
end

-- Iterator over translated events currently queued by the OS.
function Platform:poll()
    local sdl, event = self.sdl, self.event
    self:flushClosedWindows()
    self.rawSize = nil
    self.pollCounts, self.pollEvents, self.pollSpent = {}, 0, 0
    local failures = self.pollFailures
    if not failures then
        failures = {}
        self.pollFailures = failures
    end
    -- A touch screen reports a moving finger 120-240 times a second, and every move costs a UI hit
    -- test and often a layout. Moves of one finger that arrive in the same poll are merged into one
    -- (latest position, summed delta) and delivered before the next event of another kind.
    -- A finger gets at most one move per poll: handling a move takes longer than the next one needs
    -- to arrive, so without the cap one drag would keep a frame busy for as long as it lasted. The
    -- rest is carried to the next frame.
    local carried = self.carriedMoves or {}
    self.carriedMoves = carried
    local ready, moves, moved, delivered = {}, {}, {}, {}
    for id, move in pairs(carried) do
        moves[id], moved[#moved + 1], carried[id] = move, id, nil
    end
    local function flushMoves()
        for index = 1, #moved do
            local id = moved[index]
            ready[#ready + 1] = moves[id]
            delivered[id] = true
            moves[id], moved[index] = nil, nil
        end
    end
    local function nextEvent()
        if #ready > 0 then
            return table.remove(ready, 1)
        end
        -- SDL calls event watches from inside SDL_PollEvent too; `polling` tells those deliveries
        -- (the frame loop handles them) from the ones sent while the OS runs its own resize loop.
        self.polling = true
        self.pollStarted = sdl.SDL_GetTicks()
        while true do
            local before = sdl.SDL_GetTicks()
            local pending = sdl.SDL_PollEvent(event) ~= 0
            self.pollSpent = self.pollSpent + (sdl.SDL_GetTicks() - before)
            if not pending then
                break
            end
            local translated = self:translate(event)
            if translated then
                if translated[1] == 'touchmoved' then
                    local id = translated[2]
                    local previous = moves[id] or carried[id]
                    if previous then
                        translated[5] = translated[5] + previous[5]
                        translated[6] = translated[6] + previous[6]
                    end
                    if delivered[id] then
                        carried[id] = translated
                    else
                        if not moves[id] then
                            moved[#moved + 1] = id
                        end
                        moves[id] = translated
                    end
                else
                    flushMoves()
                    -- Moves held back by the cap come before a press or release that follows them.
                    for id, move in pairs(carried) do
                        ready[#ready + 1], carried[id] = move, nil
                    end
                    ready[#ready + 1] = translated
                    self.polling = false
                    return table.remove(ready, 1)
                end
            end
            self.pollStarted = sdl.SDL_GetTicks()
        end
        flushMoves()
        self.polling = false
        if self.pollSpent >= SLOW_POLL_MS then
            reportSlowPoll(self, self.pollSpent)
            self.pollSpent = 0
        end
        return table.remove(ready, 1)
    end
    -- A failing translation must not take the frame loop down (a phone shows no console): the error
    -- and its traceback are logged once per message and the queue is left for the next frame.
    return function()
        local ok, result = xpcall(nextEvent, debug.traceback)
        if ok then
            return result
        end
        self.polling = false
        if not failures[result] then
            failures[result] = true
            require('source.katsa.core.log').write(
                'error',
                'SDL event handling failed: ' .. tostring(result),
                'window'
            )
        end
        return nil
    end
end

-- While the user drags a window edge or its title bar, Windows (and macOS) run a modal loop inside
-- SDL_PollEvent that keeps the frame loop from running: the UI would keep the old size and the game
-- would freeze until the button is released. SDL still reports the window events to an event watch
-- on the main thread, so `handler(width, height, resized)` is called there to run and draw a frame.
-- A poll call that has lasted longer than a normal one (see MODAL_AFTER_MS) is such a loop.
-- Only where such a modal loop exists. An event watch is a Lua callback that SDL runs on whichever
-- thread pushes the event: on Android that is the Java UI thread (touch, window events), and a
-- callback entering the Lua state from a second thread corrupts it (garbled errors, crashes on
-- the first touch).
function Platform:onLiveResize(handler)
    if ffi.os ~= 'Windows' and ffi.os ~= 'OSX' then
        return
    end
    if self.liveResizeWatch then
        self.liveResizeHandler = handler
        return
    end
    self.liveResizeHandler = handler
    self.liveResizeWatch = ffi.cast('SDL_EventFilter', function(_, event)
        local kind = event.type == EVENT.WINDOW and event.window.event
        local counts = self.pollCounts
        if counts and self.polling then
            local key = event.type * 256 + (kind or 0)
            counts[key] = (counts[key] or 0) + 1
            self.pollEvents = self.pollEvents + 1
        end
        local sized = kind == WINDOW_EVENT.SIZE_CHANGED or kind == WINDOW_EVENT.RESIZED
        local moved = kind == WINDOW_EVENT.MOVED or kind == WINDOW_EVENT.EXPOSED
        if sized or moved then
            local id = event.window.windowID
            local main = id == self.sdl.SDL_GetWindowID(self.mainWindow or self.window)
            -- The OS runs its move/size loop for whichever window is being dragged, and every
            -- window waits for it, so a drag of an extra window must keep the frames going too.
            -- What does not count: EXPOSED of an extra window (every move exposes its neighbours)
            -- and the moves and resizes the game itself asked for (setPosition, setSize), which
            -- SDL reports with the very values that were requested.
            if not main and kind == WINDOW_EVENT.EXPOSED then
                return 0
            end
            local asked = self.requested and self.requested[id]
            if
                asked
                and asked.kind == (sized and 'size' or kind == WINDOW_EVENT.MOVED and 'move' or nil)
                and asked[1] == event.window.data1
                and asked[2] == event.window.data2
            then
                return 0
            end
        end
        local now = self.sdl.SDL_GetTicks()
        local modal = self.polling and now - (self.pollStarted or now) > MODAL_AFTER_MS
        if
            (sized or moved)
            and modal
            and not self.liveResizing
            and now - (self.lastModalFrame or 0) >= MODAL_FRAME_MS
        then
            self.liveResizing = true
            local ok, message = pcall(self.liveResizeHandler, self:getMode())
            self.lastModalFrame = self.sdl.SDL_GetTicks()
            self.liveResizing = false
            if not ok then
                io.stderr:write('Live resize failed: ', tostring(message), '\n')
            end
        end
        return 0
    end)
    self.sdl.SDL_AddEventWatch(self.liveResizeWatch, nil)
end

function Platform:close()
    if self.context then
        self.sdl.SDL_GL_DeleteContext(self.context)
        self.context = nil
    end
    if self.window then
        self.sdl.SDL_DestroyWindow(self.window)
        self.window = nil
    end
    self.sdl.SDL_Quit()
end

-- Game controllers, rumble and motion sensors (see sdl2gamepad.lua).
require('./sdl2gamepad')(Platform)

-- Extra windows and per-window opacity (see sdl2windows.lua).
require('./sdl2windows')(Platform, {
    OPENGL = WINDOW_OPENGL,
    SHOWN = WINDOW_SHOWN,
    BORDERLESS = WINDOW_BORDERLESS,
    RESIZABLE = WINDOW_RESIZABLE,
    ALWAYS_ON_TOP = WINDOW_ALWAYS_ON_TOP,
    FULLSCREEN = WINDOW_FULLSCREEN,
    FULLSCREEN_DESKTOP = WINDOW_FULLSCREEN_DESKTOP,
    HIGHDPI = WINDOW_ALLOW_HIGHDPI,
    CENTERED = CENTERED,
    EVENT = EVENT,
    WINDOW_EVENT = WINDOW_EVENT,
})

return Platform
