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
