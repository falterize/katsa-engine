-- Headless check of the room rules: two clients join, one reports hits until the other dies, the
-- kill reaches everyone with the killer's viewpoint, and the victim respawns.
--   cd <katsa-engine> && luajit <game>/tools/netTest.lua
package.path = './?.lua;./?/init.lua;' .. package.path
_G.require = require('source.katsa.core.native.relativeRequire').wrap(require)
local Nat = require('source.katsa.core.native.native')
Nat.addDirectory('native/build/' .. ({ Windows = 'windows', Linux = 'linux', OSX = 'macos' })[Nat.os()])
katsa = katsa or require('source.katsa')
local Net = require('source.engine.net')

local rulesPath = arg[0]:gsub('tools/netTest.lua$', 'scenes/arena/scripts/net/netRules.lua')
local NetRules = dofile(rulesPath)

local failures = 0
local function check(condition, message)
    if not condition then
        failures = failures + 1
        print('FAIL ' .. message)
    else
        print('ok   ' .. message)
    end
end

local port = 48100 + os.time() % 500
local rules = NetRules.new({ port = port, name = 'test', spawns = { { 1, 2, 3, 90 } }, respawnTime = 0.5 }):start()
local function client(name)
    local c = Net.Client.new({}, { address = '127.0.0.1', port = port, name = name })
    local log = { kills = {}, respawns = {}, health = {}, shots = {}, states = {}, roster = nil }
    c:remote('state'):unreliable():onClient(function(...) log.states[#log.states + 1] = { ... } end)
    c:remote('shot'):onClient(function(...) log.shots[#log.shots + 1] = { ... } end)
    c:remote('kill'):onClient(function(...) log.kills[#log.kills + 1] = { ... } end)
    c:remote('respawn'):onClient(function(...) log.respawns[#log.respawns + 1] = { ... } end)
    c:remote('health'):onClient(function(id, h) log.health[id] = h end)
    c:remote('roster'):onClient(function(list) log.roster = list end)
    c:connect()
    return c, log
end
local a, la = client('Alice')
local b, lb = client('Bob')
local function run(seconds)
    for _ = 1, math.floor(seconds * 60) do
        rules:update(1 / 60)
        if a.host then a:update(1 / 60) end
        if b.host then b:update(1 / 60) end
    end
end
run(2)
check(a:isConnected() and b:isConnected(), 'both clients connect')
check(la.roster and #la.roster == 10, 'the roster lists both players')

a:remote('state'):unreliable():fireServer(5, 1, 6, 30, 10, 0)
run(0.2)
check(#lb.states >= 1 and lb.states[1][1] == a.playerId, 'a pose reaches the other player with the sender id')
check(#la.states == 0, 'a pose is not echoed to its sender')
a:remote('state'):unreliable():fireServer(0 / 0, 1, 6, 30, 10, 0)
a:remote('shot'):fireServer(1, 2, 3, 0, 0, 77)
run(0.2)
check(#lb.shots == 1 and lb.shots[1][7] == 77, 'a shot is relayed to the others')

for _ = 1, 3 do
    a:remote('hit'):fireServer(b.playerId, 40)
    run(0.3)
end
check(lb.health[b.playerId] == 0, 'three hits of 40 take 100 health to 0')
check(#la.kills == 1 and la.kills[1][1] == a.playerId and la.kills[1][2] == b.playerId, 'the kill names killer and victim')
check(la.kills[1][3] == 5 and la.kills[1][6] == 30, 'the kill carries the killer viewpoint for the killcam')
a:remote('hit'):fireServer(b.playerId, 40)
run(0.2)
check(#la.kills == 1, 'a dead player cannot be hurt again')
a:remote('hit'):fireServer(a.playerId, 40)
run(0.2)
check(la.health[a.playerId] == nil, 'a player cannot hurt themselves')
run(1)
check(#lb.respawns == 1 and lb.respawns[1][1] == b.playerId and lb.respawns[1][5] == 90, 'the victim respawns after the delay')
check(lb.health[b.playerId] == 100, 'health is restored on respawn')
local roster = la.roster
local found
for i = 1, #roster, 5 do
    if roster[i] == a.playerId then found = roster[i + 2] end
end
check(found == 1, 'the killer has one kill on the roster')
a:disconnect() b:disconnect() rules:stop()
print(failures == 0 and 'ALL PASSED' or (failures .. ' FAILED'))
os.exit(failures == 0 and 0 or 1)
