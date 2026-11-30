-- Kartice: 10 novih kartica dnevno (španjolski, AI i tehnologija, opće znanje, iz vijesti)
-- i ponavljanje metodom Leitnerovih kutija. Radi bez Wi-Fija; preuzima nove kartice pri otvaranju.

local W, H = N.W, N.H
local M = 20
local BTN_Y, BTN_H = 720, 64
local HEAD_H = 60

local deck = nil          -- N.parse_cards
local st = {}             -- stanje kartica
local queue = {}          -- red za ovu sesiju
local pos = 1
local revealed = false
local failed = {}         -- kartice na koje je u ovoj sesiji odgovoreno "Ne znam"
local done_known, done_unknown = 0, 0
local screen = 'home'     -- home | card | done
local status, busy = nil, false
local cfg = { lock = false }
local last_key, last_key_ms = nil, nil

------------------------------------------------------------------ podaci

local function save_cfg() N.write('postavke.txt', 'lock=' .. (cfg.lock and '1' or '0')) end
local function load_cfg() cfg.lock = (N.read('postavke.txt') or ''):match('lock=1') ~= nil end

local function streak()
  local s = N.read(N.STREAK) or ''
  local last, n = s:match('^(%-?%d+)|(%d+)')
  return tonumber(last), tonumber(n) or 0
end

local function bump_streak()
  local today = N.today_num()
  if not today then return end
  local last, n = streak()
  if last == today then return end
  n = (last == today - 1) and (n + 1) or 1
  N.write(N.STREAK, today .. '|' .. n)
end

local function rebuild_queue()
  local today = N.today_num()
  queue = N.queue(deck, st, today)
  pos, revealed, failed = 1, false, {}
end

local function counts()
  local today = N.today_num()
  local _, ndue, nnew = N.queue(deck, st, today)
  local learned, total = 0, 0
  if deck then
    for _, c in ipairs(deck.cards) do
      total = total + 1
      if st[c.id] and st[c.id].box >= 4 then learned = learned + 1 end
    end
  end
  return ndue or 0, nnew or 0, learned, total
end

local function keep_wifi() pcall(function() ctx.net:keep_wifi(3 * 60 * 1000) end) end

local function refresh()
  if busy then return end
  if not ctx.net then status = 'Ova verzija nema pristup mreži.'; return end
  busy, status = true, 'Preuzimam nove kartice...'
  keep_wifi()
  local ok, err = pcall(function()
    ctx.net:request({ url = N.URL .. '?v=' .. N.epoch(), method = 'GET', timeout_ms = 30000 }, function(c, resp)
      busy = false
      local okh, e = pcall(function()
        if type(resp) ~= 'table' or type(resp.body) ~= 'string' then
          status = 'Nema veze. Učim sa spremljenim karticama.'; return
        end
        local code = tonumber(resp.status) or tonumber(resp.code)
        if code and code >= 400 then status = 'Greška poslužitelja (HTTP ' .. code .. ').'; return end
        local novo = N.parse_cards(resp.body)
        if not novo then status = 'Primljeni podaci nisu valjani.'; return end
        N.write(N.CACHE, resp.body)
        deck = novo
        if screen ~= 'card' then rebuild_queue() end
        status = 'Kartice preuzete u ' .. N.hhmm() .. '.'
      end)
      if not okh then status = 'Greška: ' .. tostring(e):sub(1, 40) end
      pcall(function() ctx:invalidate() end)
    end)
  end)
  if not ok then busy, status = false, 'Ne mogu poslati zahtjev: ' .. tostring(err):sub(1, 30) end
end

------------------------------------------------------------------ odgovori

local function answer(known)
  local c = queue[pos]
  local today = N.today_num()
  if not c or not today then return end
  local s = st[c.id] or { box = 0, due = today }
  if known then
    if failed[c.id] then
      s.box, s.due = 1, today + 1            -- naučena tek u ovoj sesiji: sutra opet
    else
      s.box = math.min(s.box + 1, N.MAX_BOX)
      s.due = today + N.INTERVAL[s.box]
    end
    done_known = done_known + 1
  else
    s.box, s.due = 1, today + 1
    if not failed[c.id] then
      failed[c.id] = true
      queue[#queue + 1] = c                  -- još jednom na kraju ove sesije
    end
    done_unknown = done_unknown + 1
  end
  st[c.id] = s
  N.save_state(st)
  pos, revealed = pos + 1, false
  if pos > #queue then
    bump_streak()
    screen = 'done'
  end
end

local function start()
  rebuild_queue()
  done_known, done_unknown = 0, 0
  if #queue == 0 then screen = 'done' else screen = 'card' end
end

------------------------------------------------------------------ lock

local function set_lock(on)
  local L = ctx.lockscreen
  if not L then status = 'Ovaj firmware nema zaključani ekran za aplikacije.'; return end
  cfg.lock = on
  save_cfg()
  local okd, isdef = pcall(function() return L:is_default() end)
  if on then
    if not (okd and isdef == true) then pcall(function() L:set_default() end) end
    status = 'Zaključani ekran: kartica dana.'
  else
    if okd and isdef == true then pcall(function() L:clear_default() end) end
    status = 'Zaključani ekran: isključen.'
  end
end

------------------------------------------------------------------ crtanje

local function button(g, x, y, w, h, label, font)
  g:rect(x, y, w, h)
  local f = font or 'medium'
  if N.width(f, label) > w - 8 then f = 'small' end
  local tw = N.width(f, label)
  g:text(x + math.max(4, (w - tw) // 2), y + (h - N.line_h(f)) // 2, label, { font = N.font(f) })
end

local function text_block(g, s, font, x, y, maxw, max_y)
  local lh = N.line_h(font) + 4
  for _, line in ipairs(N.wrap(s, font, maxw)) do
    if y + lh > max_y then break end
    g:text(x, y, line, { font = N.font(font) })
    y = y + lh
  end
  return y
end

local function bottom_buttons()
  if screen == 'card' then
    if not revealed then return { { 'Prikaži odgovor', 'reveal' } } end
    return { { 'Ne znam', 'no' }, { 'Znam', 'yes' } }
  elseif screen == 'done' then
    return { { 'Natrag', 'home' } }
  end
  return { { 'Osvježi', 'refresh' }, { cfg.lock and 'Zaklj. ekran: da' or 'Zaklj. ekran: ne', 'lock' } }
end

local function button_rect(k, n)
  local bw = (W - 24 - (n - 1) * 10) // n
  return 12 + (k - 1) * (bw + 10), BTN_Y, bw, BTN_H
end

local START_Y, START_H = 420, 90

local function draw_home(g)
  g:text(M, 14, 'Kartice', { font = N.font('large') })
  local d = N.today()
  if d then g:text(W - M - N.width('small', N.date_hr(d)), 22, N.date_hr(d), { font = N.font('small') }) end
  g:line(0, HEAD_H, W, HEAD_H)
  if not deck then
    text_block(g, 'Još nema kartica. Uključi Wi-Fi i dodirni Osvježi.', 'medium', M, 120, W - 2 * M, 400)
    return
  end
  local ndue, nnew, learned, total = counts()
  local _, n = streak()
  local rows = {
    { 'Za ponavljanje', tostring(ndue) },
    { 'Novih kartica', tostring(nnew) },
    { 'Naučeno', learned .. ' od ' .. total },
    { 'Niz', n .. (n == 1 and ' dan' or ' dana') },
  }
  for k, r in ipairs(rows) do
    local y = 90 + (k - 1) * 70
    g:text(M, y, r[1], { font = N.font('medium') })
    g:text(W - M - N.width('large', r[2]), y - 4, r[2], { font = N.font('large') })
    g:line(M, y + 46, W - M, y + 46)
  end
  local label = (ndue + nnew > 0) and ('Počni (' .. (ndue + nnew) .. ')') or 'Sve je ponovljeno'
  button(g, M, START_Y, W - 2 * M, START_H, label, 'large')
  if ndue + nnew == 0 then
    text_block(g, 'Nove kartice stižu svako jutro.', 'small', M, START_Y + START_H + 16, W - 2 * M, BTN_Y - 40)
  end
end

local function draw_card(g)
  local c = queue[pos]
  if not c then screen = 'done'; return end
  button(g, 8, 6, 104, 46, '< Natrag', 'small')
  g:text(126, 16, N.KAT[c.kat] or c.kat or '', { font = N.font('medium') })
  local p = pos .. '/' .. #queue
  g:text(W - M - N.width('small', p), 20, p, { font = N.font('small') })
  g:line(0, HEAD_H, W, HEAD_H)
  local y = text_block(g, c.prednja or '', 'large', M, 110, W - 2 * M, 380)
  if revealed then
    y = math.max(y + 20, 300)
    g:line(M + 40, y, W - M - 40, y)
    y = text_block(g, c.odgovor or '', 'medium', M, y + 20, W - 2 * M, 600)
    if c.primjer then text_block(g, c.primjer, 'small', M + 10, y + 14, W - 2 * M - 10, BTN_Y - 36) end
  end
end

local function draw_done(g)
  g:text(M, 14, 'Kartice', { font = N.font('large') })
  g:line(0, HEAD_H, W, HEAD_H)
  g:text(M, 140, 'Gotovo za danas!', { font = N.font('large') })
  local _, n = streak()
  local y = 200
  for _, s in ipairs({ 'Znao si: ' .. done_known, 'Za ponoviti: ' .. done_unknown,
                       'Niz: ' .. n .. (n == 1 and ' dan' or ' dana') }) do
    g:text(M, y, s, { font = N.font('medium') }); y = y + 40
  end
  text_block(g, 'Nove kartice stižu svako jutro, a one koje nisi znao vraćaju se sutra.', 'small', M, y + 30, W - 2 * M, BTN_Y - 40)
end

function on_draw(c, g)
  if not g then return end
  local ok, e = pcall(function()
    g:clear(0)
    if screen == 'card' then draw_card(g) elseif screen == 'done' then draw_done(g) else draw_home(g) end
    if screen == 'home' and status then g:text(12, BTN_Y - 30, status:sub(1, 60), { font = N.font('small') }) end
    local bs = bottom_buttons()
    for k, b in ipairs(bs) do
      local x, y, bw, bh = button_rect(k, #bs)
      button(g, x, y, bw, bh, b[1], 'medium')
    end
  end)
  if not ok then pcall(function() g:text(8, H - 90, ('Greška crtanja: ' .. tostring(e)):sub(1, 50)) end) end
end

------------------------------------------------------------------ unos

local function act(what)
  if what == 'refresh' then status = nil; refresh()
  elseif what == 'lock' then set_lock(not cfg.lock)
  elseif what == 'reveal' then revealed = true
  elseif what == 'yes' then answer(true)
  elseif what == 'no' then answer(false)
  elseif what == 'home' then screen = 'home'; status = nil end
end

local function tap(x, y)
  local bs = bottom_buttons()
  for k, b in ipairs(bs) do
    local bx, by, bw, bh = button_rect(k, #bs)
    if x >= bx and x < bx + bw and y >= by and y < by + bh then act(b[2]); return end
  end
  if screen == 'home' then
    if deck and y >= START_Y and y < START_Y + START_H then start() end
  elseif screen == 'card' then
    if y < HEAD_H and x < 120 then screen = 'home'
    elseif not revealed and y >= HEAD_H then revealed = true end
  end
end

local function key_accepted(ev)
  local ph = ev.phase or ev.action or ev.state
  if ph == 'up' or ph == 'release' or ph == 'released' or ev.pressed == false then return false end
  local okt, t = pcall(function() return ctx.clock:millis() end)
  t = tonumber(ev.time_ms) or (okt and tonumber(t)) or nil
  if t and last_key == ev.key and last_key_ms and t - last_key_ms >= 0 and t - last_key_ms < 250 then return false end
  last_key, last_key_ms = ev.key, t
  return true
end

function on_input(c, ev)
  local handled = true
  local ok, e = pcall(function()
    if type(ev) ~= 'table' then return end
    if ev.type == 'pointer' then
      if ev.phase == 'up' then tap(ev.x or 0, ev.y or 0) end
    elseif ev.type == 'key' then
      if ev.key == 'back' then
        if ev.phase ~= 'up' and ev.phase ~= nil then return end
        if screen ~= 'home' then screen = 'home' else handled = false end
      elseif key_accepted(ev) and screen == 'card' then
        -- bočne tipke: prvo otkrij odgovor, zatim desno/dolje = Znam, lijevo/gore = Ne znam
        if not revealed then revealed = true
        elseif ev.key == 'right' or ev.key == 'down' or ev.key == 'ok' then answer(true)
        elseif ev.key == 'left' or ev.key == 'up' then answer(false) end
      elseif key_accepted(ev) and screen == 'home' and ev.key == 'ok' and deck then start()
      end
    end
  end)
  if not ok then status = 'Greška: ' .. tostring(e):sub(1, 40) end
  pcall(function() ctx:invalidate() end)
  return handled
end

function on_load(c)
  local ok, e = pcall(function()
    load_cfg()
    st = N.load_state()
    deck = N.parse_cards(N.read(N.CACHE))
    rebuild_queue()
    local today = N.today()
    if not deck or (today and deck.datum < today) then refresh() end
  end)
  if not ok then status = 'Greška pri pokretanju: ' .. tostring(e):sub(1, 30) end
end

function on_leave()
  pcall(function() ctx.net:keep_wifi(1) end)
end

function on_tick() end
