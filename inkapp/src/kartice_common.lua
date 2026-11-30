-- Dijelovi Kartica zajednički aplikaciji i zaključanom ekranu (dodaje se iza common.lua).

N.URL = 'https://zsimunovic.github.io/xteink-novine/kartice.txt'
N.CACHE = 'kartice.txt'
N.STATE = 'stanje.txt'
N.STREAK = 'niz.txt'

N.KAT = { jezik = 'Španjolski', ai = 'AI i tehnologija', znanje = 'Opće znanje', vijesti = 'Iz vijesti' }
N.INTERVAL = { 1, 3, 7, 14, 30, 60 }   -- dani do idućeg ponavljanja po kutiji (Leitner)
N.MAX_BOX = 6
N.NEW_PER_SESSION = 15

-- "GGGG-MM-DD" -> broj dana od 1970-01-01 (algoritam days_from_civil; mali brojevi, 32-bitno sigurno)
function N.daynum(datum)
  local y, m, d = tostring(datum or ''):match('^(%d+)-(%d+)-(%d+)')
  y, m, d = tonumber(y), tonumber(m), tonumber(d)
  if not y then return nil end
  if m <= 2 then y = y - 1 end
  local era = y // 400
  local yoe = y - era * 400
  local mp = (m + 9) % 12
  local doy = (153 * mp + 2) // 5 + d - 1
  local doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
  return era * 146097 + doe - 719468
end

function N.today_num()
  local t = N.today()
  return t and N.daynum(t) or nil
end

-- kartice.txt -> { datum = ..., cards = { {id, kat, prednja, odgovor, primjer}, ... } }
function N.parse_cards(text)
  if type(text) ~= 'string' then return nil end
  local out = { cards = {} }
  local c = nil
  for line in text:gmatch('[^\n]+') do
    local k, v = line:match('^(%u)|(.*)$')
    if k then
      v = N.clean(v)
      if k == 'D' then out.datum = v
      elseif k == 'C' then c = { id = v }; out.cards[#out.cards + 1] = c
      elseif c and k == 'K' then c.kat = v
      elseif c and k == 'P' then c.prednja = v
      elseif c and k == 'O' then c.odgovor = v
      elseif c and k == 'E' then c.primjer = v
      end
    end
  end
  if not out.datum or #out.cards == 0 then return nil end
  return out
end

-- stanje.txt: redak po kartici "id|kutija|dan_ponavljanja"
function N.load_state()
  local st = {}
  for line in (N.read(N.STATE) or ''):gmatch('[^\n]+') do
    local id, box, due = line:match('^([^|]+)|(%d+)|(%-?%d+)$')
    if id then st[id] = { box = tonumber(box), due = tonumber(due) } end
  end
  return st
end

function N.save_state(st)
  local lines = {}
  for id, s in pairs(st) do lines[#lines + 1] = id .. '|' .. s.box .. '|' .. s.due end
  table.sort(lines)
  return N.write(N.STATE, table.concat(lines, '\n') .. '\n')
end

-- red za danas: dospjele kartice (najstarije prve), pa nove (najviše NEW_PER_SESSION)
function N.queue(deck, st, today)
  local due, new = {}, {}
  if not deck or not today then return {} end
  for _, c in ipairs(deck.cards) do
    local s = st[c.id]
    if not s then new[#new + 1] = c
    elseif s.due <= today then due[#due + 1] = c end
  end
  table.sort(due, function(a, b)
    if st[a.id].due ~= st[b.id].due then return st[a.id].due < st[b.id].due end
    return a.id < b.id
  end)
  local q = {}
  for _, c in ipairs(due) do q[#q + 1] = c end
  for i = 1, math.min(#new, N.NEW_PER_SESSION) do q[#q + 1] = new[i] end
  return q, #due, math.min(#new, N.NEW_PER_SESSION)
end
