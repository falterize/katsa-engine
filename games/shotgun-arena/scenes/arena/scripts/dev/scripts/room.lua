-- A room with a bot player: hosts here, joins a scripted second client, shoots it, gets killed by it
-- (killcam), respawns. Prints what the roster and health say and takes screenshots.
local Net = require('source.engine.net')
local S = {}
local PORT = 47123
local bot, botLog

function S.drive(pilot, command, dt, look, state)
    local f = pilot.frame
    if f == 60 then look.pitch = -4 end
    command.firePressed = f == 75
    command.fire = command.firePressed
end

local function botPose(state, f)
    if bot and bot:isConnected() and f % 3 == 0 then
        bot:remote('state'):unreliable():fireServer(0, 0.9, -14, 180, 0, f > 40 and 1 or 0)
    end
end

function S.update(pilot, dt, state)
    local f = pilot.frame
    if f == 3 then
        print('ROOM start', state:startRoom({ host = true, port = PORT, name = 'ME' }))
        bot = Net.Client.new({}, { address = '127.0.0.1', port = PORT, name = 'BOT' })
        for _, name in ipairs({ 'state', 'shot', 'kill', 'respawn', 'health', 'roster' }) do
            bot:remote(name):onClient(function() end)
        end
        bot:remote('state'):unreliable():onClient(function() end)
        bot:connect()
    end
    if bot and bot.host then bot:update(dt) end
    botPose(state, f)
    if f % 20 == 0 and state.net then
        print(string.format('ROOM f=%d status=%s id=%s roster=%d health=%d alive=%s peers=%d', f, state.net.status, tostring(state.net.id), #state.net.roster, state.net.health, tostring(state.net.alive), (function() local n = 0 for _ in pairs(state.net.peers) do n = n + 1 end return n end)()))
    end
    if f == 70 then pilot:shot('r1_peer') end
    if f == 90 then pilot:shot('r2_hit') end
    if f == 95 then
        state.menu:show(false)
        state.look.pitch = 0
        if bot and state.net.id then bot:remote('hit'):fireServer(state.net.id, 120) end
    end
    if f == 110 then pilot:shot('r3_killcam') end
    if f == 200 then pilot:shot('r4_respawn') end
    if f == 205 then
        for _, e in ipairs(state.net and state.net.roster or {}) do print('ROSTER', e.id, e.name, e.kills, e.deaths) end
        katsa.quit()
    end
end
return S
