-- What each property of the Window node does to a live window.
local function contentOptions(n)
    return {
        width = n.contentWidth,
        height = n.contentHeight,
        mode = n.contentMode,
        aspect = n.contentAspect,
        scaleMode = n.contentScaleMode,
        factor = n.contentFactor,
        filter = n.contentFilter,
        layoutScale = n.contentLayoutScale,
        displayScale = n.contentDisplayScale,
    }
end

-- What each property does to a live window. `keys` are compared with what was applied last.

local SYNC = {
    {
        keys = { 'title' },
        apply = function(w, n)
            w:setTitle(n.title)
        end,
        read = function(w)
            return { title = w:getTitle() }
        end,
    },
    {
        keys = { 'width', 'height' },
        apply = function(w, n)
            w:setSize(n.width, n.height)
        end,
        read = function(w)
            local width, height = w:getSize()
            return { width = width, height = height }
        end,
    },
    {
        keys = { 'resizable' },
        apply = function(w, n)
            w:setResizable(n.resizable)
        end,
        read = function(w)
            return { resizable = w:isResizable() }
        end,
    },
    {
        keys = { 'borderless' },
        apply = function(w, n)
            w:setBorderless(n.borderless)
        end,
        read = function(w)
            return { borderless = w:isBorderless() }
        end,
    },
    {
        keys = { 'alwaysOnTop' },
        apply = function(w, n)
            w:setAlwaysOnTop(n.alwaysOnTop)
        end,
    },
    {
        keys = { 'fullscreen' },
        apply = function(w, n)
            w:setFullscreen(n.fullscreen)
        end,
        read = function(w)
            return { fullscreen = w:isFullscreen() }
        end,
    },
    {
        keys = { 'opacity' },
        apply = function(w, n)
            w:setOpacity(n.opacity)
        end,
        read = function(w)
            return { opacity = w:getOpacity() }
        end,
    },
    {
        keys = { 'minWidth', 'minHeight' },
        apply = function(w, n)
            w:setMinimumSize(n.minWidth, n.minHeight)
        end,
        read = function(w)
            local width, height = w:getMinimumSize()
            return { minWidth = width, minHeight = height }
        end,
    },
    {
        keys = {
            'contentWidth',
            'contentHeight',
            'contentMode',
            'contentAspect',
            'contentScaleMode',
            'contentFactor',
            'contentFilter',
            'contentLayoutScale',
            'contentDisplayScale',
        },
        apply = function(w, n)
            w:setContentScale(contentOptions(n))
        end,
        read = function(w)
            local c = w:getContentScale()
            return {
                contentWidth = c.width,
                contentHeight = c.height,
                contentMode = c.mode,
                contentAspect = c.aspect,
                contentScaleMode = c.scaleMode,
                contentFactor = c.factor,
                contentFilter = c.filter,
                contentLayoutScale = c.layoutScale,
                contentDisplayScale = c.displayScale,
            }
        end,
    },
    {
        keys = { 'visible' },
        apply = function(w, n)
            w:setVisible(n.visible ~= false)
        end,
    },
    {
        keys = { 'enabled' },
        apply = function(w, n)
            local host = w:getHost()
            if host then
                host:setFrozen(n.enabled == false)
            end
        end,
    },
    {
        keys = { 'modal' },
        apply = function(w, n)
            w:setModal(n.modal)
        end,
        read = function(w)
            return { modal = w:isModal() }
        end,
    },
    {
        keys = { 'quitOnClose' },
        apply = function(w, n)
            w:setQuitOnClose(n.quitOnClose)
        end,
        read = function(w)
            return { quitOnClose = w:getQuitOnClose() }
        end,
    },
    {
        keys = { 'centered', 'x', 'y' },
        apply = function(w, n)
            if n.centered then
                w:center()
            else
                w:setPosition(n.x, n.y)
            end
        end,
        -- Only a view follows the position (the OS adds the frame's offset to a window it placed).
        viewRead = function(w)
            local x, y = w:getPosition()
            return { x = x, y = y }
        end,
    },
    {
        keys = { 'display' },
        apply = function(w, n)
            w:moveToDisplay(n.display)
        end,
    },
    {
        keys = { 'parentWindow' },
        apply = function(w, n)
            local parent = n.parentWindow
            w:setParent(parent and rawget(parent, '_window') or nil)
        end,
    },
}

return { entries = SYNC, contentOptions = contentOptions }
