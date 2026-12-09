-- SDL2 platform: translating SDL events to katsa events and the poll loop, including the
-- live-resize watch that keeps frames coming while the OS runs its own move/size loop.
local ffi = require('ffi')
local Keys = require('source.katsa.platform.sdl2.keys')

local MODAL_AFTER_MS = 30 -- a poll call longer than this is the OS running its own move/size loop
local MODAL_FRAME_MS = 8 -- at most one frame per this many ms from inside that loop

-- EVENT and WINDOW_EVENT are the SDL event type and window event numbers of sdl2/init.lua.
return function(Platform, EVENT, WINDOW_EVENT)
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
    -- (its size, its pointer scale) and wrapped: { 'window', id, { name, ... } }. The frame loop
    -- hands them to katsa.window.deliver, which gives them to that window's scenes in the order
    -- they came.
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
        -- (its HIDDEN, FOCUS_LOST, CLOSE...) still arrive after its record is gone; taken as the
        -- main window's they turned the game "unfocused and hidden" (a frozen scene) or even quit
        -- it.
        if
            owner
            and owner ~= 0
            and owner ~= self.sdl.SDL_GetWindowID(self.mainWindow or self.window)
        then
            return nil
        end
        return self:translateEvent(e, self)
    end

    -- One SDL event as { name, ... } for the window the calls are aimed at. `state` is the table
    -- that keeps that window's focus, visibility and pointer position (the platform, or a window
    -- record); a close request of the main window is a 'quit', of any other a 'close'.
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
                    -- The main window quits the program unless its quit-on-close flag is switched
                    -- off; then the close only hides it.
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

    -- A single frame's SDL_PollEvent calls beyond this are logged with a breakdown.
    local SLOW_POLL_MS = 100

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
        require('source.katsa.core.system.log').write(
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
        -- A touch screen reports a moving finger 120-240 times a second, and every move costs a UI
        -- hit test and often a layout. Moves of one finger that arrive in the same poll are merged
        -- into one (latest position, summed delta) and delivered before the next event of another
        -- kind. A finger gets at most one move per poll: handling a move takes longer than the next
        -- one needs to arrive, so without the cap one drag would keep a frame busy for as long as
        -- it lasted. The rest is carried to the next frame.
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
            -- SDL calls event watches from inside SDL_PollEvent too; `polling` tells those
            -- deliveries (the frame loop handles them) from the ones sent while the OS runs its own
            -- resize loop.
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
                        -- Moves held back by the cap come before a press or release that follows
                        -- them.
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
        -- A failing translation must not take the frame loop down (a phone shows no console): the
        -- error and its traceback are logged once per message and the queue is left for the next
        -- frame.
        return function()
            local ok, result = xpcall(nextEvent, debug.traceback)
            if ok then
                return result
            end
            self.polling = false
            if not failures[result] then
                failures[result] = true
                require('source.katsa.core.system.log').write(
                    'error',
                    'SDL event handling failed: ' .. tostring(result),
                    'window'
                )
            end
            return nil
        end
    end

    -- While the user drags a window edge or its title bar, Windows (and macOS) run a modal loop
    -- inside SDL_PollEvent that keeps the frame loop from running: the UI would keep the old size
    -- and the game would freeze until the button is released. SDL still reports the window events
    -- to an event watch on the main thread, so `handler(width, height, resized)` is called there to
    -- run and draw a frame. A poll call that has lasted longer than a normal one (see
    -- MODAL_AFTER_MS) is such a loop. Only where such a modal loop exists. An event watch is a Lua
    -- callback that SDL runs on whichever thread pushes the event: on Android that is the Java UI
    -- thread (touch, window events), and a callback entering the Lua state from a second thread
    -- corrupts it (garbled errors, crashes on the first touch).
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
                -- What does not count: EXPOSED of an extra window (every move exposes its
                -- neighbours) and the moves and resizes the game itself asked for (setPosition,
                -- setSize), which SDL reports with the very values that were requested.
                if not main and kind == WINDOW_EVENT.EXPOSED then
                    return 0
                end
                local asked = self.requested and self.requested[id]
                local expectedKind = sized and 'size'
                    or kind == WINDOW_EVENT.MOVED and 'move'
                    or nil
                if
                    asked
                    and asked.kind == expectedKind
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
end
