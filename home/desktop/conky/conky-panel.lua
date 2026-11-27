-- conky-panel.lua: panel background plus helpers called via ${lua_parse}.
require 'cairo'
require 'cairo_xlib'

local SCALE        = @scale@             -- the panel's scale, as in the config
local RADIUS       = 10 * SCALE
local FILL         = { 0, 0, 0, 0.75 }   -- r, g, b, alpha
local BORDER_WIDTH = math.max(1, math.floor(SCALE + 0.5)) -- whole px, stays crisp
local PROBE_DIR    = '/run/conky-panel'

local function hex_rgb(hex)
  return tonumber(hex:sub(1, 2), 16) / 255,
         tonumber(hex:sub(3, 4), 16) / 255,
         tonumber(hex:sub(5, 6), 16) / 255
end

----------------------------------------------------------------------------
-- Accent: the desktop's, from the file the conky-accent service writes. Read
-- once per load: the service makes Conky reload when the accent changes.
----------------------------------------------------------------------------
local ACCENT = (function()
  local f = io.open((os.getenv('XDG_RUNTIME_DIR') or '/tmp') .. '/conky-panel/accent', 'r')
  local hex = f and f:read('*l')
  if f then f:close() end
  return (hex and hex:match('^%x%x%x%x%x%x$')) or '3689e6' -- Blueberry, Pantheon's default.
end)()

-- Semantic colors map to color1/4/5/6 in the config, so the palette lives in one place.
local NORMAL, GOOD, WARN, CRIT = '${color1}', '${color4}', '${color5}', '${color6}'

----------------------------------------------------------------------------
-- Threshold color: ${lua_parse level_color <warn> <crit> <conky variable...>}
-- e.g. ${lua_parse level_color 75 90 fs_used_perc /}
----------------------------------------------------------------------------
function conky_level_color(warn, crit, ...)
  local value = tonumber(conky_parse('${' .. table.concat({ ... }, ' ') .. '}')) or 0
  if value >= tonumber(crit) then return CRIT end
  if value >= tonumber(warn) then return WARN end
  return NORMAL
end

----------------------------------------------------------------------------
-- Probe files: key=value lines written by the conky-probe-* services.
-- Each file is read at most once per Conky update, however often it's used.
----------------------------------------------------------------------------
local cache = { tick = nil, files = {} }

local function probe(name)
  local tick = conky_parse('${updates}')
  if tick ~= cache.tick then cache = { tick = tick, files = {} } end

  local values = cache.files[name]
  if values then return values end

  values = {}
  local f = io.open(PROBE_DIR .. '/' .. name, 'r')
  if f then
    for line in f:lines() do
      local k, v = line:match('^([%w_]+)=(.*)$')
      if k then values[k] = v end
    end
    f:close()
  end
  cache.files[name] = values
  return values
end

function conky_probe(name, key)
  local v = probe(name)[key]
  return (v == nil or v == '') and '–' or v
end

local STATE_COLORS = { synced = GOOD, stale = CRIT }

function conky_state_color(name, key)
  return STATE_COLORS[probe(name)[key]] or WARN
end

----------------------------------------------------------------------------
-- Background: translucent rounded panel with an accent outline. The outline
-- is a filled ring between two rounded rectangles, not a stroke, and the fill
-- stays inside it: a 1 px stroke on a curve only half covers its pixels, and
-- on a transparent window those half pixels fade, so the corners looked thin.
----------------------------------------------------------------------------
local needed = {
  'cairo_xlib_surface_create', 'cairo_create', 'cairo_destroy',
  'cairo_surface_destroy', 'cairo_new_sub_path', 'cairo_arc',
  'cairo_close_path', 'cairo_set_source_rgba', 'cairo_fill',
  'cairo_set_fill_rule', 'CAIRO_FILL_RULE_EVEN_ODD',
}
local ready = true
for _, name in ipairs(needed) do
  if _G[name] == nil then
    print('conky-panel: missing ' .. name)
    ready = false
  end
end

local function rounded_rect(cr, x, y, w, h, r)
  cairo_new_sub_path(cr)
  cairo_arc(cr, x + w - r, y + r,     r, -math.pi / 2, 0)
  cairo_arc(cr, x + w - r, y + h - r, r, 0,            math.pi / 2)
  cairo_arc(cr, x + r,     y + h - r, r, math.pi / 2,  math.pi)
  cairo_arc(cr, x + r,     y + r,     r, math.pi,      3 * math.pi / 2)
  cairo_close_path(cr)
end

function conky_background()
  if not ready or conky_window == nil then return end

  local cs = conky_surface() -- Conky's own drawing surface; Conky frees it.
  if cs == nil then return end

  -- A surface of our own on the current drawable, made each frame. Conky
  -- 1.26 deprecates this in favour of conky_surface(), but with 1.26.3 on
  -- X11 nothing drawn on that one showed up. Revisit in a later release.
  local w, h, b = conky_window.width, conky_window.height, BORDER_WIDTH
  local cs = cairo_xlib_surface_create(
    conky_window.display, conky_window.drawable, conky_window.visual, w, h)
  local cr = cairo_create(cs)

  -- Fill: inside the border only.
  rounded_rect(cr, b, b, w - 2 * b, h - 2 * b, RADIUS - b)
  cairo_set_source_rgba(cr, FILL[1], FILL[2], FILL[3], FILL[4])
  cairo_fill(cr)

  -- Border: the ring between the outer and the inner shape, opaque.
  rounded_rect(cr, 0, 0, w, h, RADIUS)
  rounded_rect(cr, b, b, w - 2 * b, h - 2 * b, RADIUS - b)
  cairo_set_fill_rule(cr, CAIRO_FILL_RULE_EVEN_ODD)
  local r, g, bl = hex_rgb(ACCENT)
  cairo_set_source_rgba(cr, r, g, bl, 1)
  cairo_fill(cr)

  cairo_destroy(cr)
  cairo_surface_destroy(cs)
end