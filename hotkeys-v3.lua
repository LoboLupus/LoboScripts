-- ==========================================
-- ABA: Hotkeys (Área para Jogadores Testarem Macros)
-- ==========================================
setDefaultTab("Hotkeys")

local function saveNow()
  if type(saveCurrentCharProfile) == "function" then
    saveCurrentCharProfile()
  end
end

local lblHkTitle = UI.Label("[ HOTKEYS & MACROS ]")
lblHkTitle:setColor("#00ff88")
lblHkTitle:setFont("verdana-11px-rounded")

-- 1. EDITOR LIVRE DE SCRIPTS LUA (HOTKEYS 2)
local btnEditor = UI.Button("+ Editor de Scripts (Lua)", function()
  UI.MultilineEditorWindow(storage.ingame_hotkeys2 or "", {
    title = "Editor de Macros / Scripts",
    description = "Cole seus scripts ou macros Lua aqui e clique em OK para rodar!"
  }, function(text)
    storage.ingame_hotkeys2 = text
    saveNow()
    reload()
  end)
end)
btnEditor:setImageSource("")
btnEditor:setColor("#99ffce")
btnEditor:setBackgroundColor("#1b2e24")
btnEditor:setBorderWidth(1)
btnEditor:setBorderColor("#00ff88")

-- Executa os scripts salvos no Editor Livre com proteção contra erros (não trava o bot)
for _, scripts in pairs({storage.ingame_hotkeys2}) do
  if type(scripts) == "string" and scripts:len() > 3 then
    local status, result = pcall(function()
      assert(load(scripts, "ingame_editor"))()
    end)
    if not status then 
      warn("[Erro no Editor de Hotkeys]:\n" .. tostring(result))
    end
  end
end

UI.Separator()

-- 2. CRIADOR DE HOTKEYS SIMPLES (SPELLS / ITEMS / TEXTOS)
local lblCustom = UI.Label("[ HOTKEYS RAPIDAS ]")
lblCustom:setColor("#ffd700")
lblCustom:setFont("verdana-11px-rounded")

if not storage.customHotkeys then
  storage.customHotkeys = {}
end

local hkListPanel = setupUI([[
Panel
  layout:
    type: verticalBox
    fit-children: true
]])

local function refreshCustomHotkeys()
  hkListPanel:destroyChildren()

  for index, hk in ipairs(storage.customHotkeys) do
    local row = setupUI([[
Panel
  height: 22
  margin-top: 3

  BotSwitch
    id: btnToggle
    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: btnDel.left
    margin-right: 4
    height: 20

  Button
    id: btnDel
    text: X
    anchors.top: parent.top
    anchors.right: parent.right
    width: 22
    height: 20
    color: #ff6666
]], hkListPanel)

    local labelText = (hk.key ~= "" and "[" .. hk.key .. "] " or "") .. hk.text
    row.btnToggle:setText(labelText)
    row.btnToggle:setOn(hk.enabled)

    row.btnToggle.onClick = function(widget)
      hk.enabled = not hk.enabled
      widget:setOn(hk.enabled)
      saveNow()
    end

    row.btnDel.onClick = function()
      table.remove(storage.customHotkeys, index)
      saveNow()
      refreshCustomHotkeys()
    end
  end
end

-- Janela para adicionar nova Hotkey Rápida
local addHkWindow = setupUI([[
MainWindow
  id: addHkWindow
  !text: tr('Nova Hotkey Rapida')
  size: 230 175
  @onEscape: self:hide()

  Label
    !text: tr('Tecla de Atalho (ex: F1, F2, Space):')
    anchors.top: parent.top
    anchors.left: parent.left

  TextEdit
    id: inputKey
    anchors.top: prev.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 3

  Label
    !text: tr('Jutsu / Comando para soltar:')
    anchors.top: prev.bottom
    anchors.left: parent.left
    margin-top: 8

  TextEdit
    id: inputCmd
    anchors.top: prev.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 3

  Button
    id: btnSave
    !text: tr('Salvar')
    anchors.bottom: parent.bottom
    anchors.left: parent.left
    width: 90
    color: #99ffce

  Button
    id: btnCancel
    !text: tr('Cancelar')
    anchors.bottom: parent.bottom
    anchors.right: parent.right
    width: 90
    color: #ff9999
]], g_ui.getRootWidget())

addHkWindow:hide()

addHkWindow.btnCancel.onClick = function()
  addHkWindow:hide()
end

addHkWindow.btnSave.onClick = function()
  local keyText = addHkWindow.inputKey:getText():trim()
  local cmdText = addHkWindow.inputCmd:getText():trim()

  if cmdText ~= "" then
    table.insert(storage.customHotkeys, {
      key = keyText,
      text = cmdText,
      enabled = true
    })
    addHkWindow.inputKey:setText("")
    addHkWindow.inputCmd:setText("")
    addHkWindow:hide()
    saveNow()
    refreshCustomHotkeys()
  end
end

local btnNewHk = UI.Button("+ Criar Hotkey", function()
  addHkWindow:show()
  addHkWindow:raise()
  addHkWindow:focus()
end)
btnNewHk:setImageSource("")
btnNewHk:setColor("#ffe680")
btnNewHk:setBackgroundColor("#2e2414")
btnNewHk:setBorderWidth(1)
btnNewHk:setBorderColor("#ffaa00")

-- Dispara a hotkey ao apertar a tecla configurada
onKeyDown(function(keys)
  -- teclas simples (letras/numeros) nao disparam enquanto voce digita no chat
  if #keys == 1 and modules.game_console and modules.game_console:isChatEnabled() then return end
  for _, hk in ipairs(storage.customHotkeys) do
    if hk.enabled and hk.key ~= "" and hk.key:lower() == keys:lower() then
      say(hk.text)
    end
  end
end)

refreshCustomHotkeys()
