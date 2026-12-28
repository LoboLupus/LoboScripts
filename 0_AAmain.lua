-- LoboScripts - Assinatura arco-iris compacta em todas as abas
local tabs = {"Main", "Cave", "Target", "Utils", "Hotkeys", "Perfil"}
local labels = {}

for _, tabName in ipairs(tabs) do
  setDefaultTab(tabName)
  local uiLogo = setupUI([[
Panel
  height: 15
  margin-top: 2

  Label
    id: editDonator
    font: verdana-11px-rounded
    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.right
    height: 15
    text-align: center
    text: LoboScripts
]], parent)
  if uiLogo and uiLogo.editDonator then
    table.insert(labels, uiLogo.editDonator)
  end
end

setDefaultTab("Main")

local function hsvToHex(h, s, v)
  local r, g, b
  local i = math.floor(h * 6)
  local f = h * 6 - i
  local p = v * (1 - s)
  local q = v * (1 - f * s)
  local t = v * (1 - (1 - f) * s)

  i = i % 6
  if i == 0 then r, g, b = v, t, p
  elseif i == 1 then r, g, b = q, v, p
  elseif i == 2 then r, g, b = p, v, t
  elseif i == 3 then r, g, b = p, q, v
  elseif i == 4 then r, g, b = t, p, v
  elseif i == 5 then r, g, b = v, p, q
  end

  return string.format("#%02X%02X%02X", math.floor(r * 255), math.floor(g * 255), math.floor(b * 255))
end

local hue = 0
macro(60, function()
  if #labels == 0 then return end
  hue = (hue + 0.02) % 1.0
  local colorHex = hsvToHex(hue, 0.85, 1.0)
  for _, lbl in ipairs(labels) do
    if lbl then
      lbl:setColor(colorHex)
    end
  end
end)
