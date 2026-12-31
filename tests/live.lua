-- Asks a running plugin all the routes over HTTP and checks what each answers
-- has the shape it should, and how long it took. For trying a new version
-- of grandMA3: start the plugin in any show, then
--
--   lua5.4 tests/live.lua [http://127.0.0.1:8089] [--playback] [--record]
--
-- It only reads. A change is only asked for when it isn't allowed, to check
-- it's refused: nothing in the show changes. With --playback, and only in
-- a throwaway show with everything allowed, it also stores a sequence, an
-- executor page, a timer, a macro and a timecode, all numbered 9001, plays
-- each through its routes, checks what changed, and deletes them; and adds,
-- changes and deletes an OSC line, a DMX remote, a PSN system, and an
-- Art-Net and an sACN line.
-- --record keeps what worked for docs/compatibility.md: use it with
-- --playback, so the routes that change things are in it too.
-- Numbers for the routes that read one thing are taken from the show's own
-- lists, and a route whose list is empty in this show is skipped, and says so.
--
-- Needs curl. A field marked '?' may be missing; a field not listed may be
-- there (adding one doesn't break the API).

-- 127.0.0.1 rather than localhost: on Windows, curl tries localhost's IPv6
-- address first, and each answer looks 200 ms slower.
local url, playbackToo, recording = 'http://127.0.0.1:8089', false, false
for _, a in ipairs(arg) do if a == '--playback' then playbackToo = true elseif a == '--record' then recording = true else url = a end end
local base = url:gsub('/+$', '') .. '/api/v1'
-- The README's yardstick: the whole patch of 640 fixtures in 0.66 s.
local SLOW_MS = 660

-- The plugin's own JSON decoder.
MAsonTest = {}
assert(loadfile('plugin/MAson.lua'))('MAson')
local decode = MAsonTest.decode

local failures, skipped, slow = 0, 0, {}
local results = {}
local function report(ok, name, detail)
  results[#results + 1] = { name = name, ok = ok and true or false }
  if ok then print('ok   ' .. name) else failures = failures + 1; print('FAIL ' .. name .. (detail and (': ' .. detail) or '')) end
end

-- A body is sent as JSON, from a file, as shells quote differently.
-- Paths are under /api/v1, unless from says otherwise.
local function request(method, path, body, from)
  local data = ''
  local file
  if body ~= nil then
    -- os.tmpname is the drive's root on Windows, which can't be written.
    file = (os.getenv('TEMP') or os.getenv('TMPDIR') or '/tmp') .. '/mason-' .. os.time() .. '-' .. math.random(1000000) .. '.json'
    local out = assert(io.open(file, 'wb')); out:write(MAsonTest.encode(body)); out:close()
    data = string.format(' -H "Content-Type: application/json" --data-binary "@%s"', file)
  end
  local command = string.format('curl -s -m 60 -X %s%s -w "\\n%%{http_code} %%{time_total}" "%s%s"', method, data, from or base, path)
  local pipe = assert(io.popen(command))
  local out = pipe:read('a')
  pipe:close()
  if file then os.remove(file) end
  local body, status, seconds = out:match('^(.*)\n(%d+) ([%d%.]+)%s*$')
  if not status then return 0, nil, 0 end
  local ok, decoded = pcall(decode, body)
  return tonumber(status), ok and decoded or nil, math.floor(tonumber(seconds) * 1000 + 0.5)
end

-- Shapes: 'string', 'number', 'boolean', 'table' (anything), or with '?'
-- when it may be missing; { list = shape } is an array of them; any other
-- table is an object with those fields.
local function check(value, shape, where)
  local optional = false
  if type(shape) == 'string' and shape:sub(-1) == '?' then optional = true; shape = shape:sub(1, -2) end
  if type(shape) == 'table' and shape.optional then optional = true end
  if value == nil then
    if optional then return nil end
    return where .. ' is missing'
  end
  if type(shape) == 'string' then
    if shape == 'table' then
      if type(value) ~= 'table' then return where .. ' is not an object or list' end
      return nil
    end
    if type(value) ~= shape then return where .. ' is ' .. type(value) .. ', not ' .. shape end
    return nil
  end
  if type(value) ~= 'table' then return where .. ' is not ' .. (shape.list and 'a list' or 'an object') end
  if shape.list then
    for i, item in ipairs(value) do
      local problem = check(item, shape.list, where .. '[' .. i .. ']')
      if problem then return problem end
    end
    return nil
  end
  for key, fieldShape in pairs(shape) do
    if key ~= 'optional' then
      local problem = check(value[key], fieldShape, where .. '.' .. key)
      if problem then return problem end
    end
  end
  return nil
end

local function opt(shape) shape.optional = true; return shape end

-- GET a route and check it answers 200 with the shape. Answers the body.
local function get(path, shape, from)
  local status, body, ms = request('GET', path, nil, from)
  if ms > SLOW_MS then slow[#slow + 1] = path .. ' ' .. ms .. ' ms' end
  if status ~= 200 then report(false, 'GET ' .. path, 'answered ' .. status); return nil end
  local problem = check(body, shape, 'answer')
  report(not problem, string.format('GET %s (%d ms)', path, ms), problem)
  return body
end

local function expect(method, path, wanted)
  local status = request(method, path)
  report(status == wanted, method .. ' ' .. path .. ' is ' .. wanted, 'answered ' .. status)
end

local function skip(what) skipped = skipped + 1; print('skip ' .. what) end

-- Shapes of what's shared.
local POOL_ITEM = { no = 'number', name = 'string', href = 'string', appearance = opt({ no = 'number?', name = 'string?' }), note = 'string?' }
local function poolItem(extra) local s = {}; for k, v in pairs(POOL_ITEM) do s[k] = v end; for k, v in pairs(extra or {}) do s[k] = v end; return s end
local REF = { no = 'number?', name = 'string?', href = 'string?' }
local CUE_SUMMARY = opt({ number = 'number?', name = 'string?', href = 'string?' })
local SEQUENCE = { no = 'number', name = 'string', href = 'string', cueCount = 'number', running = 'boolean', fader = 'number?', currentCue = CUE_SUMMARY }
local OBJECT = { class = 'string', name = 'string?', addr = 'string?', path = 'string?', childCount = 'number', properties = 'table?', children = opt({ list = { class = 'string', childCount = 'number' } }) }
local TIMING = { inFade = 'number?', outFade = 'number?', inDelay = 'number?', outDelay = 'number?' }
local MEDIA = poolItem({ fileName = 'string?', fileSize = 'string?', source = 'string?' })

-- The root, and /api/v1 itself: where the docs are.
local WELCOME = { name = 'string', version = 'string', api = 'number', docs = 'string', info = 'string' }
get('', WELCOME)
get('/', WELCOME, url:gsub('/+$', ''))

-- Info first: it says what's allowed.
local info = get('/info', { name = 'string', version = 'string', api = 'number', grandMA3 = 'string', host = { type = 'string', model = 'string?', os = 'string?' },
  allowed = { read = 'boolean', create = 'boolean', update = 'boolean', delete = 'boolean', playback = 'boolean' } })
if not info then print('Is the plugin running at ' .. base .. '?'); os.exit(1) end
print(string.format('     grandMA3 %s on %s, plugin %s', info.grandMA3, info.host.type, info.version))
if not info.allowed.read then print('Reading is turned off in the plugin\'s window.'); os.exit(1) end

-- System Info.
get('/system', { serialNumber = 'string?', host = { type = 'string' }, software = { version = 'string' },
  parameters = { used = 'number' }, patch = { fixtures = 'number' }, memory = { showData = { usedBytes = 'number', maxBytes = 'number' } },
  drives = { list = { name = 'string', freeMB = 'number', totalMB = 'number', selected = 'boolean' } },
  network = { counts = { console = 'number', onPC = 'number', pu = 'number', node = 'number' }, stations = { list = { name = 'string', type = 'string' } } } })

-- The log: what's been asked so far, the newest first.
local log = get('/log', { logging = 'boolean', requests = { list = { time = 'string', method = 'string', path = 'string', status = 'number', ms = 'number', error = 'string?' } } })
if log then report(log.requests[1] and log.requests[1].path:find('/system', 1, true) ~= nil, 'GET /log has /system last', log.requests[1] and log.requests[1].path) end

-- The show by path, and objects.
get('/show', OBJECT)
get('/show/DataPool/Sequences?limit=5', OBJECT)
get('/object?path=ShowData.DataPools&depth=1', OBJECT)

-- Sequences and playback.
local sequences = get('/sequences', { sequences = { list = SEQUENCE } })
get('/sequences?running=1', { sequences = { list = SEQUENCE } })
if sequences and sequences.sequences[1] then
  get('/sequences/' .. sequences.sequences[1].no, {
    no = 'number', name = 'string', cueCount = 'number', running = 'boolean',
    cues = { list = { number = 'number?', name = 'string?', href = 'string?', inFade = 'number?', outFade = 'number?',
      trigger = opt({ type = 'string?' }), parts = { list = TIMING } } },
  })
else skip('GET /sequences/<no>: no sequences') end
get('/playback', { running = { list = SEQUENCE }, selectedSequence = opt(REF), page = opt(REF) })

-- Timecodes.
local timecodes = get('/timecodes', { timecodes = { list = { no = 'number', name = 'string', href = 'string', offsetSeconds = 'number?',
  tracks = { list = { key = 'string', name = 'string?', eventCount = 'number', target = opt(REF) } } } } })
local withEvents
for _, timecode in ipairs(timecodes and timecodes.timecodes or {}) do
  for _, track in ipairs(timecode.tracks) do
    if not withEvents and track.eventCount > 0 then withEvents = { timecode.no, track.key } end
  end
end
if timecodes and timecodes.timecodes[1] then
  get('/timecodes/' .. timecodes.timecodes[1].no, { no = 'number', name = 'string', tracks = { list = { key = 'string' } } })
else skip('GET /timecodes/<no>: no timecodes') end
if withEvents then
  get('/timecodes/' .. withEvents[1] .. '/tracks/' .. withEvents[2] .. '/events', {
    offsetSeconds = 'number?', events = { list = { timeSeconds = 'number', token = 'string?', cue = CUE_SUMMARY } } })
else skip('GET /timecodes/<no>/tracks/<key>/events: no track has events') end

-- Pools.
get('/appearances', { appearances = { list = poolItem({ color = opt({ r = 'number', g = 'number', b = 'number', a = 'number', hex = 'string' }) }) } })
local macros = get('/macros', { macros = { list = poolItem({ lineCount = 'number' }) } })
if macros and macros.macros[1] then
  get('/macros/' .. macros.macros[1].no, poolItem({ lines = { list = { no = 'number?', command = 'string?', enabled = 'boolean?' } } }))
else skip('GET /macros/<no>: no macros') end
local views = get('/views', { views = { list = poolItem({ windowCount = 'number' }) } })
if views and views.views[1] then
  get('/views/' .. views.views[1].no, poolItem({ windowCount = 'number', windows = { list = { no = 'number', type = 'string', x = 'number', y = 'number', width = 'number', height = 'number' } } }))
else skip('GET /views/<no>: no views') end
local LAYOUT_ELEMENT = { no = 'number', href = 'string', x = 'number', y = 'number', width = 'number', height = 'number', action = 'string?', customText = 'string?',
  borderColor = 'string?', target = opt({ class = 'string', name = 'string?', address = 'string?' }), visibility = { element = 'boolean', bar = 'boolean' } }
local layouts = get('/layouts', { layouts = { list = poolItem({ elementCount = 'number', width = 'number', height = 'number' }) } })
local layout
for _, l in ipairs(layouts and layouts.layouts or {}) do if not layout and l.elementCount > 0 then layout = l end end
if layout then
  get('/layouts/' .. layout.no .. '?limit=100', poolItem({ elementCount = 'number', offset = 'number', elements = { list = LAYOUT_ELEMENT } }))
  get('/layouts/' .. layout.no .. '/elements/1', LAYOUT_ELEMENT)
else skip('GET /layouts/<no>: no layout has elements') end
local groups = get('/groups', { groups = { list = poolItem({ fixtureCount = 'number' }) } })
local group
for _, g in ipairs(groups and groups.groups or {}) do if not group and g.fixtureCount > 0 then group = g end end
if group then
  get('/groups/' .. group.no .. '?limit=50', poolItem({ fixtureCount = 'number', offset = 'number',
    fixtures = { list = { fid = 'number?', name = 'string?', href = 'string?', grid = { x = 'number?', y = 'number?', z = 'number?' } } } }))
else skip('GET /groups/<no>: no group has fixtures') end
local presets = get('/presets', { pools = { list = poolItem({ count = 'number' }) } })
if presets and presets.pools[1] then
  get('/presets/' .. presets.pools[1].no, poolItem({ presets = { list = POOL_ITEM } }))
else skip('GET /presets/<pool>: no preset pools') end
local pages = get('/pages', { pages = { list = poolItem({ executorCount = 'number' }) } })
if pages and pages.pages[1] then
  get('/pages/' .. pages.pages[1].no, poolItem({ executors = { list = { no = 'number', id = 'string', fader = 'number?', object = opt(REF) } } }))
else skip('GET /pages/<no>: no pages') end
get('/timers', { timers = { list = poolItem({ mode = 'string?', elapsed = 'string?', remaining = 'string?' }) } })
get('/masters', 'table')

-- Media.
for _, kind in ipairs({ 'images', 'gobos', 'symbols', 'videos', 'sounds', 'meshes' }) do
  local status = request('GET', '/' .. kind)
  if status == 404 then skip('GET /' .. kind .. ': this show has no such pool') else
    local list = get('/' .. kind, { [kind] = { list = MEDIA } })
    if list and list[kind][1] then
      get('/' .. kind .. '/' .. list[kind][1].no, poolItem({ fileName = 'string?', resource = 'boolean?' }))
    else skip('GET /' .. kind .. '/<no>: none in this show') end
  end
end

-- The patch.
get('/patch', { fixtures = { list = { fid = 'number?', name = 'string?', fixtureType = opt(REF), patch = 'table?' } } })
local types = get('/fixturetypes', { fixtureTypes = { list = { no = 'number', name = 'string', modes = { list = { no = 'number', name = 'string' } } } } })
local fixtureType = types and types.fixtureTypes[1]
if fixtureType and fixtureType.modes[1] then
  get('/fixturetypes/' .. fixtureType.no .. '/modes/' .. fixtureType.modes[1].no .. '/pixels', { footprint = 'number?', pixels = { list = 'table' } })
else skip('GET /fixturetypes/<no>/modes/<no>/pixels: no fixture types') end

-- The Network, In & Out, DMX Protocols and Backup menus.
get('/network', { hostName = 'string?', session = 'string?', status = 'string?', enableNetwork = 'boolean?',
  sessions = { list = { name = 'string?' } }, stations = { list = { name = 'string?', type = 'string?' } },
  interfaces = { list = { name = 'string?', link = 'boolean?', ips = { list = { ip = 'string?' } } } } })
get('/inout', { osc = 'table?', psn = 'table?', mvrxchange = 'table?', remotes = 'table' })
local OSC_LINE = { no = 'number', mode = 'string?', port = 'number?', send = 'boolean?' }
local osc = get('/inout/osc', { enableInput = 'boolean?', lines = { list = OSC_LINE } })
if osc and osc.lines[1] then get('/inout/osc/' .. osc.lines[1].no, OSC_LINE) else skip('GET /inout/osc/<no>: no OSC lines') end
local psn = get('/inout/psn', { enableInput = 'boolean?', systems = { list = { no = 'number' } } })
if psn and psn.systems[1] then get('/inout/psn/' .. psn.systems[1].no, { no = 'number' }) else skip('GET /inout/psn/<no>: no PSN systems') end
get('/inout/mvrxchange', { enabled = 'boolean?', groupName = 'string?' })
local REMOTE = { no = 'number', enabled = 'boolean?', target = opt({ address = 'string?' }) }
get('/inout/remotes', { dmx = { remotes = { list = REMOTE } }, midi = { remotes = { list = REMOTE } }, dc = { remotes = { list = REMOTE } } })
for _, kind in ipairs({ 'dmx', 'midi', 'dc' }) do
  local remotes = get('/inout/remotes/' .. kind, { enabled = 'boolean?', remotes = { list = REMOTE } })
  if remotes and remotes.remotes[1] then get('/inout/remotes/' .. kind .. '/' .. remotes.remotes[1].no, REMOTE)
  else skip('GET /inout/remotes/' .. kind .. '/<no>: none in this show') end
end
get('/dmxprotocols', { artnet = { lineCount = 'number', nodeCount = 'number' }, sacn = { lineCount = 'number', nodeCount = 'number' } })
local LINE = { no = 'number', enabled = 'boolean?', localUniverse = 'number?', amount = 'number?' }
for _, protocol in ipairs({ 'artnet', 'sacn' }) do
  local answer = get('/dmxprotocols/' .. protocol, { enableOutput = 'boolean?', lines = { list = LINE }, nodes = { list = { properties = 'table' } } })
  if answer and answer.lines[1] then get('/dmxprotocols/' .. protocol .. '/' .. answer.lines[1].no, LINE)
  else skip('GET /dmxprotocols/' .. protocol .. '/<no>: no lines') end
end
get('/backup', { show = 'string?', autosaveInterval = 'string?', drives = { list = { name = 'string' } } })
get('/backup/shows', { folder = 'string', path = 'string', shows = { list = { name = 'string', sizeBytes = 'number?', modified = 'string?' } } })
get('/backup/shows?folder=backups', { folder = 'string', shows = { list = { name = 'string' } } })

-- What isn't there, and what isn't allowed (asked only when it isn't, so
-- nothing changes).
expect('GET', '/nothing', 404)
expect('GET', '/sequences/99999', 404)
if not info.allowed.update then expect('PATCH', '/show/DataPool', 403) else skip('PATCH refused: updating is allowed') end
if not info.allowed.create then expect('POST', '/inout/osc', 403) else skip('POST /inout/osc refused: creating is allowed') end
if not info.allowed.delete then expect('DELETE', '/backup/shows/MAson%20nothing', 403) else expect('DELETE', '/backup/shows/MAson%20nothing', 404) end
if not info.allowed.playback then expect('POST', '/macros/1/go', 403) else skip('POST refused: playback is allowed') end
-- Refused or not there, either way nothing changes.
expect('PATCH', '/sequences/99999/cues/1', info.allowed.update and 404 or 403)
expect('PATCH', '/timecodes/99999/tracks/1.1/events/1', info.allowed.update and 404 or 403)

-- Playback, with --playback only: in a throwaway show, as it stores test
-- objects (cues storing whatever's in the programmer) and runs them.
if playbackToo then
  print('')
  local allowed = info.allowed
  if not (allowed.create and allowed.update and allowed.delete and allowed.playback) then
    report(false, '--playback', 'needs creating, updating, deleting and playback allowed in the plugin\'s window')
  else
    local N = 9001
    local function free(path, key)
      local _, list = request('GET', path)
      for _, item in ipairs(list and list[key] or {}) do if item.no == N then return false end end
      return true
    end
    local clear = free('/sequences', 'sequences') and free('/timers', 'timers') and free('/macros', 'macros')
      and free('/timecodes', 'timecodes') and free('/pages', 'pages')
    if not clear then
      report(false, '--playback', 'something in this show is already number ' .. N .. ': it uses that number in each pool')
    else
      local function command(text)
        local status, body = request('POST', '/command', { command = text })
        if status ~= 200 or not body.ok then report(false, 'set up: ' .. text, 'answered ' .. status) end
      end
      for _, text in ipairs({
        'Store Sequence 9001 Cue 1 /NoConfirm', 'Store Sequence 9001 Cue 2 /NoConfirm', 'Store Sequence 9001 Cue 3 /NoConfirm',
        'Label Sequence 9001 "MAson test"', 'Store Timer 9001 /NoConfirm', 'Store Macro 9001 /NoConfirm',
        'Store Timecode 9001 /NoConfirm', 'Store Page 9001 /NoConfirm', 'Assign Sequence 9001 At Page 9001.101',
      }) do command(text) end
      report(select(2, request('GET', '/timecodes/9001')) ~= nil, 'POST /command')
      local lengthened = request('PATCH', '/show/DataPool/Timecodes/9001', { properties = { Duration = '1m' } })
      report(lengthened == 200, 'PATCH /show/DataPool/Timecodes/9001', 'answered ' .. lengthened)

      -- grandMA3 acts once a request is answered, so what changed is read
      -- in the requests after, a few times over until it shows.
      local function eventually(path, test)
        local body
        for _ = 1, 10 do
          local status
          status, body = request('GET', path)
          if status == 200 and test(body) then return true end
        end
        return false, body
      end
      local function near(a, b) return type(a) == 'number' and math.abs(a - b) < 0.5 end
      local function sequence() local _, b = request('GET', '/sequences'); for _, s in ipairs(b and b.sequences or {}) do if s.no == N then return s end end end
      local function act(path, body, label, path2, test)
        local status, answer = request('POST', path, body)
        if status ~= 200 then report(false, 'POST ' .. path .. (label and (' ' .. label) or ''), 'answered ' .. status .. ' ' .. tostring(answer and answer.error)); return end
        if not path2 then report(true, 'POST ' .. path .. (label and (' ' .. label) or '')); return end
        local ok, seen = eventually(path2, test)
        report(ok, 'POST ' .. path .. (label and (' ' .. label) or ''), 'GET ' .. path2 .. ' never showed it')
      end
      local function seqIs(running, cue)
        return function(b)
          for _, s in ipairs(b.sequences or {}) do
            if s.no == N then return s.running == running and (cue == nil or (s.currentCue and s.currentCue.number == cue)) end
          end
        end
      end
      local function seqFader(value) return function(b) for _, s in ipairs(b.sequences or {}) do if s.no == N then return near(s.fader, value) end end end end

      act('/sequences/9001/off', nil, nil, '/sequences', seqIs(false))
      act('/sequences/9001/go', nil, nil, '/sequences', seqIs(true, 1))
      act('/sequences/9001/go', nil, 'again', '/sequences', seqIs(true, 2))
      act('/sequences/9001/goback', nil, nil, '/sequences', seqIs(true, 1))
      act('/sequences/9001/goto', { cue = 3 }, nil, '/sequences', seqIs(true, 3))
      act('/sequences/9001/pause')
      act('/sequences/9001/off', nil, 'after pause', '/sequences', seqIs(false))
      act('/sequences/9001/fader', { value = 50 }, nil, '/sequences', seqFader(50))
      act('/sequences/9001/fader', { value = 30, fader = 'rate' }, '(rate)', '/sequences', seqFader(50))
      act('/sequences/9001/fader', { value = 100 }, 'back', '/sequences', seqFader(100))

      local function execIs(running, fader)
        return function(b)
          for _, e in ipairs(b.executors or {}) do
            if e.no == 101 then return (running == nil or e.running == running) and (fader == nil or near(e.fader, fader)) end
          end
        end
      end
      act('/pages/9001/executors/101/go', nil, nil, '/pages/9001', execIs(true))
      act('/pages/9001/executors/101/go', nil, 'again', '/sequences', seqIs(true, 2))
      act('/pages/9001/executors/101/goback', nil, nil, '/sequences', seqIs(true, 1))
      act('/pages/9001/executors/101/pause')
      act('/pages/9001/executors/101/fader', { value = 40 }, nil, '/pages/9001', execIs(nil, 40))
      act('/pages/9001/executors/101/fader', { value = 100 }, 'back', '/pages/9001', execIs(nil, 100))
      act('/pages/9001/executors/101/off', nil, nil, '/pages/9001', execIs(false))
      act('/pages/9001/executors/101/press', nil, nil, '/pages/9001', execIs(true))
      act('/pages/9001/executors/101/release')
      act('/pages/9001/executors/101/off', nil, 'after the key', '/pages/9001', execIs(false))

      local _, masters = request('GET', '/masters')
      local grand = masters and masters.grand and masters.grand[1]
      if grand then
        local function grandIs(value) return function(b) return b.grand and near(b.grand[1].value, value) end end
        act('/masters/grand/' .. grand.no .. '/fader', { value = 90 }, nil, '/masters', grandIs(90))
        act('/masters/grand/' .. grand.no .. '/fader', { value = grand.value }, 'back', '/masters', grandIs(grand.value))
      else skip('POST /masters/grand/<no>/fader: no grand master') end

      local function timerIs(test) return function(b) for _, t in ipairs(b.timers or {}) do if t.no == N then return test(t) end end end end
      act('/timers/9001/go', nil, nil, '/timers', timerIs(function(t) return t.elapsed ~= '0.00' end))
      act('/timers/9001/pause')
      act('/timers/9001/off', nil, nil, '/timers', timerIs(function(t) return t.elapsed == '0.00' end))

      act('/timecodes/9001/go')
      act('/timecodes/9001/goto', { seconds = 12.5 }, nil, '/timecodes/9001', function(b) return near(b.cursorSeconds, 12.5) end)
      act('/timecodes/9001/goto', { seconds = 0 }, '(the start)', '/timecodes/9001', function(b) return b.cursorSeconds < 2 end)
      act('/timecodes/9001/pause')
      act('/timecodes/9001/off')
      act('/macros/9001/go')
      for _, mode in ipairs({ 'highlight', 'solo', 'freeze', 'preview', 'blind' }) do
        act('/programmer/' .. mode, { on = true }, '(on)')
        act('/programmer/' .. mode, { on = false }, '(off)')
      end
      act('/programmer/clear', { scope = 'all' })

      -- Changing a cue, a part, and the test timecode's markers.
      local function change(method, path, body, label, test)
        local status, answer = request(method, path, body)
        local ok = status == 200 and (test == nil or test(answer))
        report(ok, method .. ' ' .. path .. (label and (' ' .. label) or ''), 'answered ' .. status .. ' ' .. tostring(answer and (answer.error or MAsonTest.encode(answer))))
        return answer
      end
      change('PATCH', '/sequences/9001/cues/2', { inFade = 2.5, outDelay = 0.5, note = 'API' }, nil,
        function(c) return near(c.inFade, 2.5) and near(c.outDelay, 0.5) and c.note == 'API' end)
      change('PATCH', '/sequences/9001/cues/2', { release = true }, '(release)', function(c) return c.release == true end)
      change('PATCH', '/sequences/9001/cues/2', { release = false }, '(no release)', function(c) return c.release == false end)
      change('PATCH', '/sequences/9001/cues/2/parts/0', { inDelay = 1 }, nil, function(p) return near(p.inDelay, 1) end)
      -- A song sent whole: a sequence with its cues, a timecode, and a
      -- track of events, then the events again. As long as a real one, as
      -- grandMA3's Lua is slow and the console waits for each request.
      local list = MAsonTest.array
      local M, cues, events = 9002, list(), list()
      for n = 1, 200 do cues[n] = { number = 201 - n, name = 'Hit ' .. (201 - n) } end
      for n = 1, 500 do events[n] = { timeSeconds = n * 0.4, cue = (n - 1) % 200 + 1 } end
      if select(2, request('GET', '/sequences/9002')).no or select(2, request('GET', '/timecodes/9002')).no then
        skip('sending a song whole: 9002 is taken')
      else
        change('PATCH', '/sequences/9001/cues/2', { name = 'Named' }, '(its name)', function(c) return c.name == 'Named' end)
        change('POST', '/sequences', { no = M, name = 'MAson song', cues = cues }, '(200 cues)', function(s)
          return s.no == M and s.name == 'MAson song' and #s.cues == 200 and s.cues[1].name == 'Hit 1' and s.cues[200].number == 200 and not s.running end)
        change('POST', '/sequences/9002/cues', { number = 1.5, name = 'Between', inFade = 2 }, nil, function(c) return c.number == 1.5 and c.name == 'Between' and near(c.inFade, 2) end)
        change('POST', '/sequences/9002/cues', { cues = list({ { number = 300 }, { number = 250.25, name = 'Late' } }) }, '(a list)', function(b) return #b.cues == 2 and b.cues[2].number == 250.25 end)
        -- Each request is one Oops. Undone, then sent again.
        command('Oops /NoConfirm')
        local _, sequence = request('GET', '/sequences/9002')
        report(sequence.cues and #sequence.cues == 201, 'Oops undoes a list of cues')
        request('POST', '/sequences/9002/cues', { cues = list({ { number = 300 }, { number = 250.25, name = 'Late' } }) })
        if select(2, request('GET', '/macros/9002')).no or select(2, request('GET', '/macros/9003')).no then skip('POST /macros: 9002 or 9003 is taken') else
          change('POST', '/macros', { no = M, name = 'MAson macro', note = 'Test', lines = list({ { command = 'SendOSC 1 "/test,i,1"' }, { command = 'Off Sequence 9002', wait = 0.5, enabled = false } }) }, '(two lines)', function(m)
            return m.no == M and m.name == 'MAson macro' and #m.lines == 2 and m.lines[1].command == 'SendOSC 1 "/test,i,1"' and m.lines[2].enabled == false end)
          request('POST', '/macros', { no = 9003, name = 'The next one' })
          change('DELETE', '/show/DataPool/Macros/9002', nil, '(the macro)')
          local _, following = request('GET', '/macros/9003')
          report(following.name == 'The next one', 'the macro after it keeps its number')
          command('Oops /NoConfirm')
          local _, back = request('GET', '/macros/9002')
          report(back.name == 'MAson macro' and #back.lines == 2, 'Oops undoes deleting a macro')
          request('DELETE', '/show/DataPool/Macros/9003')
          request('DELETE', '/show/DataPool/Macros/9002')
        end
        -- A cue's trigger is its own, and the rest its part 0's.
        change('PATCH', '/show/DataPool/Sequences/9002/1', { properties = { TrigType = 'Time' } }, '(a cue\'s trigger)')
        command('Oops /NoConfirm')
        _, sequence = request('GET', '/sequences/9002')
        report(sequence.cues[1].trigger.type == 'Go' and #sequence.cues == 203, 'Oops undoes a change to a cue\'s trigger')
        change('PATCH', '/sequences/9002/cues/1', { name = 'say "hi" $x; Off', inFade = 3, note = 'changed' }, '(a cue of a song)', function(c) return near(c.inFade, 3) end)
        command('Oops /NoConfirm')
        _, sequence = request('GET', '/sequences/9002')
        report(sequence.cues[1].name == 'Hit 1' and near(sequence.cues[1].inFade, 0) and sequence.cues[1].note == '' and #sequence.cues == 203, 'Oops undoes changes to a cue')
        report(sequence.cues and #sequence.cues == 203 and sequence.cues[2].name == 'Between' and sequence.cues[202].name == 'Late', 'new cues go in their place')
        report(request('POST', '/sequences/9002/cues', { cues = list({ { number = 400 }, { number = 1 } }) }) == 400
          and #select(2, request('GET', '/sequences/9002')).cues == 203, 'a list of cues with one wrong adds none')
        change('POST', '/timecodes', { no = M, name = 'MAson song', offsetSeconds = 3600, slot = 1, frameReadout = '25 fps' }, nil, function(t)
          return t.no == M and t.name == 'MAson song' and near(t.offsetSeconds, 3600) and t.slot == 1 and tostring(t.frameReadout):find('25') end)
        change('PATCH', '/timecodes/9002', { offsetSeconds = 60, name = 'Changed' }, '(to undo)', function(t) return near(t.offsetSeconds, 60) end)
        command('Oops /NoConfirm')
        local _, timecode = request('GET', '/timecodes/9002')
        report(timecode.name == 'MAson song' and near(timecode.offsetSeconds, 3600), 'Oops undoes changes to a timecode')
        change('PATCH', '/timecodes/9002', { slot = -1, offsetSeconds = 7200, frameReadout = '30 fps', durationSeconds = 60 }, nil, function(t)
          return t.slot == -1 and near(t.offsetSeconds, 7200) and near(t.durationSeconds, 60) end)
        local track = change('POST', '/timecodes/9002/tracks', { sequence = M }, '(for a song)', function(t) return t.key ~= nil end)
        if track and track.key then
          local path = '/timecodes/9002/tracks/' .. track.key .. '/events'
          for _, label in ipairs({ '(500 events)', '(500 again)' }) do
            change('POST', path, { events = events }, label, function(b) return #b.events == 500 and near(b.events[500].timeSeconds, 200) and b.events[500].cue.number == 100 end)
            change('PATCH', path .. '/1.1.2', { timeSeconds = 0.9, cue = 7, token = 'Goto' }, '(an event of a song) ' .. label, function(e) return e.cue.number == 7 end)
            command('Oops /NoConfirm')
            local _, listed = request('GET', path)
            report(listed and listed.events and #listed.events == 500 and listed.events[2].cue.number == 2, 'they are listed ' .. label)
            change('DELETE', path, nil, label, function(d) return d.deleted == 500 end)
            if label == '(500 events)' then
              command('Oops /NoConfirm')
              _, listed = request('GET', path)
              report(#listed.events == 500 and listed.events[2].cue and listed.events[2].cue.number == 2, 'Oops brings back a track\'s events')
              command('Oops /NoConfirm')
              _, listed = request('GET', path)
              report(#listed.events == 0, 'and again takes away what was sent')
            end
          end
        end
        change('DELETE', '/show/DataPool/Timecodes/9002')
        change('DELETE', '/show/DataPool/Sequences/9002')
        command('Oops /NoConfirm')
        local _, back = request('GET', '/sequences/9002')
        report(back.cues and #back.cues == 203, 'Oops brings back a sequence')
        request('DELETE', '/show/DataPool/Sequences/9002')
      end
      -- A new timecode is given a track for a sequence, then events. What
      -- grandMA3 adds to the track itself is there by the next request.
      local newTrack = change('POST', '/timecodes/9001/tracks', { sequence = N }, nil, function(t) return t.key and t.target.no == N end)
      if newTrack and newTrack.key then
        local path = '/timecodes/9001/tracks/' .. newTrack.key .. '/events'
        for n = 1, 2 do
          change('POST', path, { timeSeconds = n * 4.5, cue = n }, '(the first ' .. n .. ')', function(e) return near(e.timeSeconds, n * 4.5) and e.cue and e.cue.number == n end)
        end
        local _, listed = request('GET', path)
        report(listed and listed.events and #listed.events == 2, 'a new timecode\'s events are listed')
        change('POST', path, { events = list({ { timeSeconds = 0, value = 20, fader = 'temp' }, { timeSeconds = 10, value = 75.55, fader = 'temp' } }) }, '(moving a fader)', function(b)
          return #b.events == 2 and b.events[1].fader == 'temp' and near(b.events[1].value, 20) and near(b.events[2].value, 75.55) and b.events[1].cue == nil end)
        _, listed = request('GET', path)
        report(#listed.events == 4 and listed.events[1].fader ~= nil and listed.events[2].cue ~= nil, 'they are listed with the cues\' events')
        change('PATCH', path .. '/' .. listed.events[4].id, { value = 50 }, '(a fader event)', function(e) return near(e.value, 50) end)
        command('Oops /NoConfirm')
        command('Oops /NoConfirm')
        _, listed = request('GET', path)
        report(#listed.events == 2, 'Oops takes the fader moves away')
      end
      -- A new timecode has no marker track until it has a group, so a marker is added to the first
      -- timecode that has a marker track, and deleted again.
      local _, all = request('GET', '/timecodes')
      local markerTrack, markerTimecode
      for _, timecode in ipairs(all and all.timecodes or {}) do
        for _, track in ipairs(timecode.tracks or {}) do
          if track.target == nil and not markerTrack then markerTrack, markerTimecode = track.key, timecode.no end
        end
      end
      if markerTrack then
        local path = '/timecodes/' .. markerTimecode .. '/tracks/' .. markerTrack .. '/events'
        local added = change('POST', path, { timeSeconds = 10, name = 'Test' }, '(a marker)', function(m) return near(m.timeSeconds, 10) and m.name == 'Test' end)
        if added and added.id then
          change('PATCH', path .. '/' .. added.id, { timeSeconds = 12, durationSeconds = 4 }, nil,
            function(m) return near(m.timeSeconds, 12) and near(m.durationSeconds, 4) end)
          change('DELETE', path .. '/' .. added.id, nil, nil, function(d) return d.deleted and d.deleted.name == 'Test' end)
        end
      else skip('timecode events: no timecode has a marker track') end

      -- The menus: an OSC line, a DMX remote, an Art-Net and an sACN line
      -- and a PSN system, each added, changed and deleted, and the show's description put back.
      local added = change('POST', '/inout/osc', { name = 'MAson test', mode = 'UDP', destinationIp = '10.0.0.5', port = 9000, send = true }, nil,
        function(l) return l.name == 'MAson test' and l.port == 9000 and l.send == true end)
      if added and added.no then
        change('PATCH', '/inout/osc/' .. added.no, { name = 'MAson test', port = 9001 }, '(with the name it has)', function(l) return l.port == 9001 and l.name == 'MAson test' end)
        local status = request('PATCH', '/inout/osc/' .. added.no, { mode = 'Carrier pigeon' })
        report(status == 400, 'PATCH /inout/osc/<no> refuses a mode grandMA3 won\'t take', 'answered ' .. status)
        change('DELETE', '/inout/osc/' .. added.no, nil, nil, function(d) return d.deleted and d.deleted.name == 'MAson test' end)
      end
      added = change('POST', '/inout/remotes/dmx', { name = 'MAson test', target = 'Sequence 9001', address = '512.512' }, nil,
        function(r) return r.target and r.target.no == N end)
      if added and added.no then
        change('GET', '/inout/remotes/dmx/' .. added.no, nil, nil, function(r) return r.target and r.target.no == N end)
        change('PATCH', '/inout/remotes/dmx/' .. added.no, { target = '' }, '(aimed at nothing)', function(r) return r.target == nil end)
        change('DELETE', '/inout/remotes/dmx/' .. added.no, nil, nil, function(d) return d.deleted ~= nil end)
      end
      added = change('POST', '/dmxprotocols/artnet', { localUniverse = 1, amount = 1, subNet = 2 }, nil, function(l) return l.subNet == 2 end)
      if added and added.no then
        change('PATCH', '/dmxprotocols/artnet/' .. added.no, { subNet = 3 }, nil, function(l) return l.subNet == 3 end)
        change('DELETE', '/dmxprotocols/artnet/' .. added.no, nil, nil, function(d) return d.deleted ~= nil end)
      end
      added = change('POST', '/dmxprotocols/sacn', { localUniverse = 1, amount = 1, sacnUniverse = 101, enabled = false }, nil,
        function(l) return l.sacnUniverse == 101 and l.enabled == false end)
      if added and added.no then
        change('PATCH', '/dmxprotocols/sacn/' .. added.no, { priority = 90 }, nil, function(l) return l.priority == 90 end)
        change('DELETE', '/dmxprotocols/sacn/' .. added.no, nil, nil, function(d) return d.deleted ~= nil end)
      end
      added = change('POST', '/inout/psn', { name = 'MAson test' }, nil, function(p) return p.name == 'MAson test' end)
      if added and added.no then
        change('GET', '/inout/psn/' .. added.no, nil, nil, function(p) return p.name == 'MAson test' end)
        change('PATCH', '/inout/psn/' .. added.no, { name = 'MAson again' }, nil, function(p) return p.name == 'MAson again' end)
        change('DELETE', '/inout/psn/' .. added.no, nil, nil, function(d) return d.deleted ~= nil end)
      end

      -- What's on display 1 stored as a view and called again, so the screen stays as it is.
      if free('/views', 'views') then
        command('Store View 9001 /Screen "1" /NoConfirm')
        change('POST', '/views/9001/call', { display = 1 }, nil, function(b) return b.result:upper() == 'OK' end)
        report(request('POST', '/views/9001/call', { display = 9 }) == 400, 'a display there isn\'t is refused')
        command('Oops /NoConfirm')
        report(not free('/views', 'views'), 'Oops undoes the call, not what came before it')
        command('Delete View 9001 /NoConfirm')
        report(free('/views', 'views'), 'the test view is deleted')
      else skip('views: 9001 is taken') end

      -- A layout of its own, with elements for the test sequence.
      if free('/layouts', 'layouts') then
        change('POST', '/layouts', { no = N, name = 'MAson new', elements = list({ { x = 5, target = 'Sequence 9001' }, { x = 200 } }) }, nil,
          function(l) return l.no == N and l.name == 'MAson new' and l.elementCount == 2 and l.elements[1].x == 5 and l.elements[2].width == 100 end)
        command('Oops /NoConfirm')
        report(free('/layouts', 'layouts'), 'Oops takes a new layout away, elements and all')
        report(request('POST', '/layouts', { no = N, elements = list({ { visibility = { bar = true } } }) }) == 400 and free('/layouts', 'layouts'), 'a layout with an element grandMA3 won\'t take isn\'t made')
        change('POST', '/layouts', { no = N }, '(empty)', function(l) return l.no == N and l.elementCount == 0 end)
        change('PATCH', '/layouts/9001', { name = 'MAson test', width = 800, height = 600 }, nil, function(l) return l.name == 'MAson test' and l.width == 800 and l.height == 600 end)
        change('POST', '/layouts/9001/elements', { target = 'Sequence 9001', x = -150, y = -20, customText = 'Hi "x" $y; Off', borderColor = '#FF8000', visibility = { bar = true } }, nil,
          function(e) return e.no == 1 and e.x == -150 and e.y == -20 and e.width == 100 and e.target.no == N and e.customText == 'Hi "x" $y; Off' and e.borderColor == '#FF8000FF' and e.visibility.bar end)
        local many = list()
        for n = 1, 200 do many[n] = { x = n * 10, y = 0, width = 10, height = 10 } end
        change('POST', '/layouts/9001/elements', { elements = many }, '(200 elements)', function(b) return #b.elements == 200 and b.elements[200].no == 201 and b.elements[200].x == 2000 end)
        change('GET', '/layouts/9001', nil, '(its elements)', function(l) return l.elementCount == 201 and #l.elements == 201 end)
        change('PATCH', '/layouts/9001/elements/1', { x = 6960, width = 40, action = 'Toggle' }, nil, function(e) return e.x == 6960 and e.width == 40 and e.action == 'Toggle' end)
        report(request('PATCH', '/layouts/9001/elements/1', { action = 'Fly' }) == 400 and select(2, request('GET', '/layouts/9001/elements/1')).action == 'Toggle', 'an action grandMA3 doesn\'t know is refused, and put back')
        change('PATCH', '/layouts/9001/elements', { elements = list({ { no = 1, x = 10 }, { no = 2, y = -30 } }) }, nil, function(b) return b.elements[1].x == 10 and b.elements[2].y == -30 end)
        command('Oops /NoConfirm')
        local _, undone = request('GET', '/layouts/9001')
        report(undone.elements[1].x == 6960 and undone.elements[2].y == 0, 'Oops moves them back')
        local _, looks = request('GET', '/appearances')
        local look = looks and looks.appearances[1]
        if look then
          change('PATCH', '/layouts/9001/elements/1', { appearance = 'Appearance ' .. look.no }, '(its appearance)', function(e) return e.appearance and e.appearance.no == look.no end)
          change('PATCH', '/layouts/9001/elements/1', { appearance = '' }, '(its target\'s appearance)', function(e) return e.appearance == nil end)
        end
        change('DELETE', '/layouts/9001/elements/1', nil, nil, function(d) return d.deleted.no == 1 end)
        command('Oops /NoConfirm')
        report(select(2, request('GET', '/layouts/9001')).elementCount == 201, 'Oops brings back an element')
        command('Delete Layout 9001 /NoConfirm')
        report(free('/layouts', 'layouts'), 'the test layout is deleted')
      else skip('layouts: 9001 is taken') end

      -- A show often has no sounds: an empty one is enough to read.
      local _, media = request('GET', '/sounds')
      if media and media.sounds and #media.sounds == 0 then
        added = change('POST', '/show/MediaPools/Sounds', { properties = { Name = 'MAson test' } }, '(a sound)', function(a) return a.object and a.object.no ~= nil end)
        if added and added.object then
          change('GET', '/sounds/' .. added.object.no, nil, nil, function(m) return m.name == 'MAson test' end)
          change('DELETE', '/show/MediaPools/Sounds/' .. added.object.no, nil, '(the sound)', function(d) return d.deleted ~= nil end)
        end
      end

      -- Lines of the test macro, added by its path and by its address.
      local function lineCount() local _, m = request('GET', '/show/DataPool/Macros/9001?depth=1'); return m and #(m.children or {}), m and m.addr end
      local before, macro = lineCount()
      change('POST', '/show/DataPool/Macros/9001', { properties = { Note = 'By path' } }, nil, function(a) return a.object ~= nil end)
      added = change('POST', '/object/children?addr=' .. tostring(macro), { properties = { Note = 'By address' } }, nil, function(a) return a.object and a.object.addr ~= nil end)
      report(lineCount() == before + 2, 'both lines are in the macro')
      if added and added.object then
        local line = '/object?addr=' .. added.object.addr
        change('PATCH', line, { properties = { Note = 'Changed' } }, nil, function(a) return a.object.properties and a.object.properties.NOTE == 'Changed' end)
        change('DELETE', line, nil, nil, function(d) return d.deleted ~= nil end)
        report(lineCount() == before + 1, 'and one is deleted')
      end
      local _, backup = request('GET', '/backup')
      change('PATCH', '/backup', { description = 'MAson test' }, nil, function(b) return b.description == 'MAson test' end)
      request('PATCH', '/backup', { description = backup and backup.description or '' })

      for _, text in ipairs({ 'Delete Page 9001 /NoConfirm', 'Delete Sequence 9001 /NoConfirm', 'Delete Timer 9001 /NoConfirm',
        'Delete Macro 9001 /NoConfirm', 'Delete Timecode 9001 /NoConfirm' }) do command(text) end
      report(free('/sequences', 'sequences') and free('/pages', 'pages') and free('/timers', 'timers') and free('/macros', 'macros')
        and free('/timecodes', 'timecodes'), 'the test objects are deleted')
    end
  end
end

print('')
for _, line in ipairs(slow) do print('slow ' .. line) end
print(string.format('%s; %d skipped, %d slower than %d ms', failures > 0 and (failures .. ' failed') or 'all passed', skipped, #slow, SLOW_MS))
if recording and info then
  dofile('tests/compatibility.lua').record(info, results, MAsonTest.encode, decode)
  print('kept for docs/compatibility.md')
end
if failures > 0 then os.exit(1) end
