-- What's been tried on which version of grandMA3: tests/live.lua --record
-- hands over what it found, which is kept in docs/compatibility/<version>.json,
-- and docs/compatibility.md is written from all of those. To write only the
-- page again:
--
--   lua5.4 tests/compatibility.lua

local M = {}
local FOLDER, PAGE = 'docs/compatibility/', 'docs/compatibility.md'

local function read(path)
  local file = io.open(path, 'rb')
  if not file then return nil end
  local text = file:read('a'); file:close(); return text
end

local function write(path, text)
  local file = assert(io.open(path, 'wb')); file:write(text); file:close()
end

local function lines(command)
  local out, pipe = {}, assert(io.popen(command))
  for line in pipe:lines() do out[#out + 1] = line end
  pipe:close(); return out
end

-- The routes in the spec, in its order: { 'GET', '/sequences/{no}', operationId, tag }.
function M.routes()
  local routes, path, inPaths = {}, nil, false
  for line in read('docs/openapi.yaml'):gmatch('[^\n]*') do
    if line:match('^%S') then inPaths = line:match('^paths:') ~= nil end
    if inPaths then
      path = line:match('^  (/%S*):%s*$') or path
      local method = line:match('^    (%l+):%s*$')
      if method and ('get post patch delete put'):find(method, 1, true) then routes[#routes + 1] = { method:upper(), path } end
      local route = routes[#routes]
      if route then
        route[3] = route[3] or line:match('^      operationId: (%S+)')
        route[4] = route[4] or line:match('^      tags: %[(.-)%]')
      end
    end
  end
  return routes
end

-- Which route a request was, the one with the fewest parameters if several fit.
local function routeOf(routes, method, path)
  local best, fewest
  for _, route in ipairs(routes) do
    if route[1] == method then
      local pattern = route[2]:gsub('[%-%.%+]', '%%%0'):gsub('{path}', '.+'):gsub('{[^}]+}', '[^/]+')
      local _, parameters = route[2]:gsub('{', '')
      if path:match('^' .. pattern .. '$') and (not fewest or parameters < fewest) then best, fewest = route, parameters end
    end
  end
  return best and (best[1] .. ' ' .. best[2])
end

-- results: { { name = 'GET /sequences (20 ms)', ok = true }, ... } as live.lua reports them.
function M.record(info, results, encode, decode)
  local routes, found = M.routes(), {}
  for _, result in ipairs(results) do
    local method, path = result.name:match('^(%u+) (/[^%s?]*)')
    -- One that checks a refusal says nothing of whether the route works.
    if method and not result.name:find(' is %d') and not result.name:find('refuse') then
      local route = routeOf(routes, method, path)
      if route and found[route] ~= false then found[route] = result.ok end
    end
  end
  local released = #lines('git tag --points-at HEAD "v' .. info.version .. '"') > 0 and #lines('git status --porcelain plugin/MAson.lua') == 0
  write(FOLDER .. info.grandMA3 .. '.json', encode({
    grandMA3 = info.grandMA3, host = info.host.type .. (info.host.os and (' on ' .. info.host.os) or ''),
    mason = info.version .. (released and '' or ' and later'), date = os.date('%Y-%m-%d'), routes = found,
  }) .. '\n')
  M.page(decode)
end

function M.page(decode)
  local runs = {}
  for _, path in ipairs(lines('ls ' .. FOLDER .. '*.json')) do runs[#runs + 1] = decode(read(path)) end
  local function key(run) return (run.grandMA3:gsub('%d+', function(n) return string.format('%05d', n) end)) end
  table.sort(runs, function(a, b) return key(a) < key(b) end)

  local out = { read(FOLDER .. 'intro.md') }
  local function add(text) out[#out + 1] = text .. '\n' end
  add('| grandMA3 | On | MAson | Tried |\n| --- | --- | --- | --- |')
  out[#out] = out[#out]:gsub('\n$', '')
  for _, run in ipairs(runs) do out[#out + 1] = string.format('\n| %s | %s | %s | %s |', run.grandMA3, run.host, run.mason, run.date) end
  add('\n')
  local heading, rule = '| Route |', '| --- |'
  for _, run in ipairs(runs) do heading = heading .. ' ' .. run.grandMA3 .. ' |'; rule = rule .. ' --- |' end
  local tag
  for _, route in ipairs(M.routes()) do
    if route[4] ~= tag then tag = route[4]; add('\n## ' .. tag .. '\n\n' .. heading .. '\n' .. rule) end
    local row = string.format('| [`%s %s`](https://garethnunns.github.io/MAson/#/%s/%s) |', route[1], route[2], tag:lower():gsub('%s', '-'), route[3]:lower())
    for _, run in ipairs(runs) do
      local ok = run.routes[route[1] .. ' ' .. route[2]]
      row = row .. ' ' .. (ok and '✓' or ok == false and '✗' or '-') .. ' |'
    end
    add(row)
  end
  write(PAGE, table.concat(out))
end

if arg and arg[0] and arg[0]:match('compatibility%.lua$') then
  MAsonTest = {}
  assert(loadfile('plugin/MAson.lua'))('MAson')
  M.page(MAsonTest.decode)
end

return M
