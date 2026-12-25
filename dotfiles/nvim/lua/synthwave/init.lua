local get_palette = require('synthwave.palette')

local synthwave = {}

function synthwave.setup(variant)
  variant = variant or 'synthwave'

  local palette = get_palette(variant)
  require('mini.hues').apply_palette(palette)
  vim.g.colors_name = variant
end

return synthwave
