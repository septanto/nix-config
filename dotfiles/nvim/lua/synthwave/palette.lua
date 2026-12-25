-- Synthwave palettes generated with 'mini.hues'.
--
-- Each variant has dark and light base colors. The rest of the palette is
-- derived by `MiniHues.make_palette()` to keep colors perceptually balanced.
local hues = require('mini.hues')

local configs = {
  synthwave = {
    dark = {
      background = '#0f0a24', -- deep indigo
      foreground = '#cbb7e6', -- soft lavender
      saturation = 'high',
      accent = 'purple',
    },
    light = {
      background = '#f4eaff', -- pale lavender
      foreground = '#241338', -- deep violet
      saturation = 'medium',
      accent = 'purple',
    },
  },
  ['synthwave-dusk'] = {
    dark = {
      background = '#200d24', -- aubergine
      foreground = '#ebc4d8', -- pale pink
      saturation = 'high',
      accent = 'orange',
    },
    light = {
      background = '#fff0f5', -- soft peach-pink
      foreground = '#35142f', -- dark plum
      saturation = 'mediumhigh',
      accent = 'orange',
    },
  },
}

-- Light variants get generated accents that are almost black in some hues,
-- so use explicit neon accents with enough contrast on the light background.
local overrides = {
  synthwave = {
    light = {
      accent = '#7e22ce',
      accent_bg = '#ffd8ff',
    },
  },
  ['synthwave-dusk'] = {
    light = {
      accent = '#a63d00',
      accent_bg = '#ffccaa',
    },
  },
}

return function(variant)
  variant = variant or 'synthwave'

  local variant_config = configs[variant]
  if variant_config == nil then
    error('Unknown synthwave colorscheme: ' .. tostring(variant))
  end

  local mode = vim.o.background == 'dark' and 'dark' or 'light'
  local palette = hues.make_palette(variant_config[mode])

  local variant_overrides = overrides[variant]
  if variant_overrides ~= nil and variant_overrides[mode] ~= nil then
    for name, color in pairs(variant_overrides[mode]) do
      palette[name] = color
    end
  end

  return palette
end
