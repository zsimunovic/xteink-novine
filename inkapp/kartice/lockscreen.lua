-- SASTAVLJENO iz inkapp/src/common.lua, kartice_common.lua, kartice_lock.lua (sastavi.py) -- mijenjaj te datoteke.
local N = (function()
-- Zajednički dijelovi aplikacije (index.lua) i zaključanog ekrana (lockscreen.lua).
-- sastavi.py ovo stavlja na početak obiju datoteka kao `local N = (function() ... end)()`,
-- jer uređaj ne može učitati druge datoteke iz paketa naredbom require.
--
-- Pravila za Lua na uređaju (Xteink X4 Pro, XTOS Licorice, Lua 5.5):
--   * sve ctx.* funkcije pozivaju se dvotočkom: ctx.storage:read(...)
--   * varijabla for-petlje se ne smije mijenjati unutar petlje
--   * cijeli brojevi mogu biti 32-bitni
--   * po jednom crtanju najviše ~1024 naredbe

local N = {}
N.W, N.H = 480, 800
N.URL = 'https://zsimunovic.github.io/xteink-novine/najnovije.txt'
N.CACHE = 'izdanje.txt'

------------------------------------------------------------------ datoteke

function N.read(name)
  local ok, s = pcall(function() return ctx.storage:read(name) end)
  return (ok and type(s) == 'string') and s or nil
end

function N.write(name, s)
  local ok = pcall(function() ctx.storage:write(name, s) end)
  return ok
end

------------------------------------------------------------------ tekst

-- znakovi koje font uređaja možda nema zamijeni sigurnima
local ZAMJENE = {
  ['\u{2013}'] = '-', ['\u{2014}'] = '-', ['\u{00AB}'] = '"', ['\u{00BB}'] = '"',
  ['\u{201E}'] = '"', ['\u{201C}'] = '"', ['\u{201D}'] = '"', ['\u{2018}'] = "'",
  ['\u{2019}'] = "'", ['\u{2026}'] = '...', ['\u{00A0}'] = ' ', ['\u{2022}'] = '-',
}
function N.clean(s)
  s = tostring(s or '')
  for a, b in pairs(ZAMJENE) do s = s:gsub(a, b) end
  return s
end

-- format najnovije.txt: redci "OZNAKA|vrijednost"
function N.parse(text)
  if type(text) ~= 'string' then return nil end
  local izd = { ukratko = {}, rubrike = {}, kraj = nil }
  local rub, cl = nil, nil
  for line in text:gmatch('[^\n]+') do
    local k, v = line:match('^(%u)|(.*)$')
    if k then
      v = N.clean(v)
      if k == 'D' then izd.datum = v
      elseif k == 'N' then izd.naslov = v
      elseif k == 'R' then izd.razdoblje = v
      elseif k == 'V' then izd.vrijeme = v
      elseif k == 'G' then izd.generirano = v
      elseif k == 'U' then izd.ukratko[#izd.ukratko + 1] = v
      elseif k == 'S' then
        rub = { naziv = v, clanci = {} }
        izd.rubrike[#izd.rubrike + 1] = rub
        cl = nil
      elseif k == 'T' and rub then
        cl = { naslov = v }
        rub.clanci[#rub.clanci + 1] = cl
      elseif k == 'X' and cl then cl.tekst = v
      elseif k == 'Z' and cl then cl.zasto = v
      elseif k == 'I' and cl then cl.izvor = v
      elseif k == 'K' then izd.kraj = izd.kraj or {}; izd.kraj.tekst = v
      elseif k == 'A' then izd.kraj = izd.kraj or {}; izd.kraj.autor = v
      end
    end
  end
  if not izd.datum or not izd.datum:match('^%d%d%d%d%-%d%d%-%d%d$') then return nil end
  return izd
end

------------------------------------------------------------------ datumi

local DANI = { 'nedjelja', 'ponedjeljak', 'utorak', 'srijeda', 'četvrtak', 'petak', 'subota' }
local MJESECI = { 'siječnja', 'veljače', 'ožujka', 'travnja', 'svibnja', 'lipnja', 'srpnja',
                  'kolovoza', 'rujna', 'listopada', 'studenoga', 'prosinca' }

-- "2026-11-25" -> "srijeda, 25. studenoga 2026."
function N.date_hr(datum)
  local y, m, d = tostring(datum or ''):match('^(%d+)-(%d+)-(%d+)')
  y, m, d = tonumber(y), tonumber(m), tonumber(d)
  if not y or not MJESECI[m] then return tostring(datum or '') end
  local yy, mm = y, m
  if mm < 3 then yy, mm = yy - 1, mm + 12 end
  local k = (d + (13 * (mm + 1)) // 5 + yy + yy // 4 - yy // 100 + yy // 400) % 7   -- Zeller: 0 = subota
  return DANI[(k + 6) % 7 + 1] .. ', ' .. d .. '. ' .. MJESECI[m] .. ' ' .. y .. '.'
end

-- "2026-11-25" -> "25.11."
function N.date_short(datum)
  local _, m, d = tostring(datum or ''):match('^(%d+)-(%d+)-(%d+)')
  if not m then return '' end
  return tonumber(d) .. '.' .. tonumber(m) .. '.'
end

-- današnji datum s uređaja kao "GGGG-MM-DD" (nil ako sat još nije namješten)
function N.today()
  local ok, t = pcall(function() return ctx.clock:now() end)
  if not ok or type(t) ~= 'table' or not tonumber(t.year) or t.valid == false then return nil end
  return string.format('%04d-%02d-%02d', t.year, t.month, t.day)
end

function N.hhmm()
  local ok, t = pcall(function() return ctx.clock:now() end)
  if not ok or type(t) ~= 'table' or not tonumber(t.hour) then return '' end
  return string.format('%02d:%02d', t.hour, tonumber(t.minute) or 0)
end

function N.epoch()
  local ok, t = pcall(function() return ctx.clock:now() end)
  return (ok and type(t) == 'table' and tonumber(t.epoch_sec)) and math.floor(tonumber(t.epoch_sec)) or 0
end

------------------------------------------------------------------ fontovi i prelamanje

function N.font(name) return ctx.fonts and ctx.fonts[name] end

function N.line_h(name)
  local ok, h = pcall(function() return N.font(name).line_height end)
  return (ok and tonumber(h)) or (name == 'large' and 30 or name == 'small' and 20 or 24)
end

function N.width(fname, s)
  local f = N.font(fname)
  local ok, w = pcall(function() return f:measure(s) end)
  if ok and type(w) == 'number' then return w end
  local n = utf8.len(s) or #s
  return n * (fname == 'large' and 15 or fname == 'small' and 10 or 12)
end

-- prelamanje samo na razmacima (%s bi mogao pogoditi drugi bajt nekih slova)
function N.wrap(s, fname, maxw)
  local out = {}
  local line = ''
  for word in tostring(s or ''):gmatch('[^ \t\n]+') do
    local cand = line == '' and word or (line .. ' ' .. word)
    if line ~= '' and N.width(fname, cand) > maxw then
      out[#out + 1] = line
      line = word
    else
      line = cand
    end
  end
  if line ~= '' then out[#out + 1] = line end
  return out
end

return N
end)()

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

-- Zaključani ekran Kartica: "kartica dana" (svaki sat druga iz današnjeg reda) s odgovorom.

local W, H = N.W, N.H
local M = 24

local function block(g, s, font, x, y, maxw, max_y)
  local lh = N.line_h(font) + 4
  for _, line in ipairs(N.wrap(s, font, maxw)) do
    if y + lh > max_y then break end
    g:text(x, y, line, { font = N.font(font) })
    y = y + lh
  end
  return y
end

function on_draw(c, g)
  if not g then return end
  local ok, err = pcall(function()
    g:clear(0)
    local deck = N.parse_cards(N.read(N.CACHE))
    local today = N.today_num()
    if not deck or not today then
      g:text(M, 360, 'Kartice', { font = N.font('large') })
      g:text(M, 400, 'Otvori aplikaciju da preuzme kartice.', { font = N.font('medium') })
      return
    end
    local st = N.load_state()
    local q = N.queue(deck, st, today)
    local card = nil
    if #q > 0 then
      local okc, t = pcall(function() return ctx.clock:now() end)
      local hour = (okc and type(t) == 'table' and tonumber(t.hour)) or 0
      card = q[hour % #q + 1]
    else
      card = deck.cards[#deck.cards]
    end
    g:text(M, 18, 'KARTICA DANA', { font = N.font('large') })
    local kat = N.KAT[card.kat] or ''
    g:text(W - M - N.width('small', kat), 26, kat, { font = N.font('small') })
    g:line(M, 62, W - M, 62)
    g:line(M, 65, W - M, 65)
    local y = block(g, card.prednja or '', 'large', M, 110, W - 2 * M, 400)
    y = math.max(y + 40, 380)
    g:text(M, y, 'Odgovor:', { font = N.font('small') })
    y = block(g, card.odgovor or '', 'medium', M, y + 30, W - 2 * M, 640)
    if card.primjer then block(g, card.primjer, 'small', M, y + 14, W - 2 * M, H - 70) end
    g:line(M, H - 50, W - M, H - 50)
    local foot = #q > 0 and ('Danas za ponavljanje: ' .. #q .. ' - otvori Kartice.') or 'Sve je ponovljeno za danas.'
    g:text(M, H - 40, foot, { font = N.font('small') })
  end)
  if not ok then pcall(function() g:text(10, H - 30, ('Greška: ' .. tostring(err)):sub(1, 45)) end) end
  pcall(function() ctx.lock:done() end)
end

function on_load()
  pcall(function() ctx.lock:set_interval(3600) end)
end

function on_tick() end
function on_input() return false end

