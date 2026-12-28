-- LoboScripts 3.0 - Painel Unificado, Combo Hibrido + Fugas e Auto-Heal Bijuu
-- Botoes Combo e Painel lado a lado no Main | Sistema Simples + Avancado + Fugas | Cura Embutida

setDefaultTab("Main")

-- ==========================================
-- BOTOES LADO A LADO NO MAIN: [ Combo ] | [ Painel ] | [ R ]
-- ==========================================
local topButtonsPanelName = "loboComboPainelRow"
uiRow = setupUI([[
Panel
  height: 24
  margin-top: 2

  Button
    id: btnReload
    text: R
    tooltip: Recarregar Bot (Reload)
    image-source: none
    color: #ffe680
    background-color: #2e2414
    border-width: 1
    border-color: #ffaa00
    font: verdana-11px-rounded
    anchors.top: parent.top
    anchors.bottom: parent.bottom
    anchors.right: parent.right
    width: 22

  Panel
    id: centerContainer
    anchors.top: parent.top
    anchors.bottom: parent.bottom
    anchors.left: parent.left
    anchors.right: btnReload.left
    margin-right: 3

    Button
      id: editCombo
      image-source: none
      color: orange
      background-color: #331f0a
      border-width: 1
      border-color: #ff9900
      font: verdana-11px-rounded
      anchors.top: parent.top
      anchors.bottom: parent.bottom
      anchors.left: parent.left
      anchors.right: parent.horizontalCenter
      margin-right: 2
      text: Combo

    Button
      id: editPainel
      image-source: none
      color: green
      background-color: #142e1b
      border-width: 1
      border-color: #00cc44
      font: verdana-11px-rounded
      anchors.top: parent.top
      anchors.bottom: parent.bottom
      anchors.left: parent.horizontalCenter
      anchors.right: parent.right
      margin-left: 2
      text: Painel
]], parent)
uiRow:setId(topButtonsPanelName)

uiRow.centerContainer.editCombo:setImageSource("")
uiRow.centerContainer.editCombo:setBackgroundColor("#331f0a")
uiRow.centerContainer.editCombo:setBorderWidth(1)
uiRow.centerContainer.editCombo:setBorderColor("#ff9900")
uiRow.centerContainer.editCombo:setColor("orange")
uiRow.centerContainer.editCombo:setFont("verdana-11px-rounded")
uiRow.centerContainer.editCombo:setText("Combo")

uiRow.centerContainer.editPainel:setImageSource("")
uiRow.centerContainer.editPainel:setBackgroundColor("#142e1b")
uiRow.centerContainer.editPainel:setBorderWidth(1)
uiRow.centerContainer.editPainel:setBorderColor("#00cc44")
uiRow.centerContainer.editPainel:setColor("green")
uiRow.centerContainer.editPainel:setFont("verdana-11px-rounded")
uiRow.centerContainer.editPainel:setText("Painel")

uiRow.btnReload:setImageSource("")
uiRow.btnReload:setBackgroundColor("#2e2414")
uiRow.btnReload:setBorderWidth(1)
uiRow.btnReload:setBorderColor("#ffaa00")
uiRow.btnReload:setColor("#ffe680")
uiRow.btnReload:setFont("verdana-11px-rounded")
uiRow.btnReload:setText("R")

if not storage[topButtonsPanelName] then
  storage[topButtonsPanelName] = {}
end

local rootWidget = g_ui.getRootWidget()

-- ==========================================
-- FUNCOES AUXILIARES DE FALA, TABELA, SWITCH E ICONES
-- ==========================================
local function sayFilled(keys)
  for _, key in ipairs(keys) do
    local txt = storage[key]
    if type(txt) == "string" and txt:trim() ~= "" then
      say(txt)
    end
  end
end

local function inTable(tbl, val)
  for _, v in ipairs(tbl) do
    if v == val then
      return true
    end
  end
  return false
end

local function createBotSwitch(parentWidget, text)
  local sw = setupUI([[
BotSwitch
  height: 20
  margin-top: 2
]], parentWidget)
  if sw then
    sw:setText(text)
  end
  return sw
end

-- Centraliza o texto (4 = AlignCenter), aplica contorno preto e evita quebra de linha
local function estilizarIcone(iconWidget, offsetX, offsetY)
  if not iconWidget then return end
  local targetLabel = iconWidget.text or iconWidget
  targetLabel:setFont("verdana-11px-rounded")
  targetLabel:setTextAlign(4)
  if targetLabel.setTextWrap then
    targetLabel:setTextWrap(false)
  end
  if iconWidget.text then
    iconWidget.text:breakAnchors()
    iconWidget.text:addAnchor(AnchorHorizontalCenter, "parent", AnchorHorizontalCenter)
    iconWidget.text:addAnchor(AnchorBottom, "parent", AnchorBottom)
    iconWidget.text:setWidth(100)
  end
  targetLabel:setTextOffset({x = offsetX or 0, y = offsetY or -2})
end

-- ==========================================
-- AUTO-HEAL INTELIGENTE + DETECTOR BIJUU (EMBUTIDO)
-- ==========================================
storage.outfitBijuu = storage.outfitBijuu or {158, 161, 303, 269, 162, 301, 302, 268, 531}
if storage.autoHealEnabled == nil then
  storage.autoHealEnabled = true
end

local cdYaba = false
local lastYaibaAttempt = 0
local lastHealSay = 0

local HEAL_CONFIG = {
  regen     = { spell = "regeneration",       cooldown = 1000, exhaust = 0 },
  regenHigh = { spell = "big regeneration",   cooldown = 200,  exhaust = 0 },
  regenBju  = { spell = "bijuu regeneration", cooldown = 1000, exhaust = 0 }
}

local function tryHealSay(spell, minGap)
  if (now - lastHealSay) < (minGap or 180) then return false end
  say(spell)
  lastHealSay = now
  return true
end

macro(100, function()
  if not storage.autoHealEnabled then return end
  if isInPz() then return end
  if hppercent() >= 100 then return end

  local outfitType = player:getOutfit().type

  if inTable(storage.outfitBijuu, outfitType) then
    if not cdYaba and (now - lastYaibaAttempt) >= 2000 then
      lastYaibaAttempt = now
      tryHealSay("bijuu yaiba", 250)
    end
    if now >= HEAL_CONFIG.regenBju.exhaust then
      if tryHealSay(HEAL_CONFIG.regenBju.spell, 220) then
        HEAL_CONFIG.regenBju.exhaust = now + HEAL_CONFIG.regenBju.cooldown
      end
    end
  else
    local healObj = player:getLevel() >= 100 and HEAL_CONFIG.regenHigh or HEAL_CONFIG.regen
    if now >= healObj.exhaust then
      if tryHealSay(healObj.spell, 180) then
        healObj.exhaust = now + healObj.cooldown
      end
    end
  end
end)

onTalk(function(name, level, mode, text)
  if name ~= player:getName() then return end
  if text and text:lower():find("bijuu yaiba") then
    cdYaba = true
    schedule(15250, function() cdYaba = false end)
  end
end)

-- ==========================================
-- JANELA COMBO (Up/PvP SIMPLES + Combo Adv AVANCADO + Fugas)
-- ==========================================
local ICON_ITEM_UP = 3570
local upKeys = {"UP", "UP1", "UP2", "UP3", "UP4", "UP5", "UP6", "UP7", "UP8", "UP9", "UP10", "UP11", "UP12"}

local tooltipComboAdv = [[Como preencher o Painel Combo Avancado:
- Jutsu de Ataque: o comando da magia que voce fala (ex: katon goukakyuu).
- Magia Laranja: o texto laranja que sobe no personagem (marque a caixinha se for igual ao jutsu).
- Magia na Tela: apelido curto para aparecer no contador (TimeSpell).
- Cooldown: tempo de recarga da magia em ms/segundos (ou clique em '!' para detectar).
- Distance: distancia maxima em SQM para soltar a magia no alvo.]]

if rootWidget then
  if CombosWindow then
    CombosWindow:destroy()
  end

  CombosWindow = UI.createWidget('cmbComboWindow', rootWidget)
  CombosWindow:hide()
  local TabBar2 = CombosWindow.cmbTabBar
  TabBar2:setContentWidget(CombosWindow.cmbImagem)

  local cmbPanelSimple = g_ui.createWidget("cPanel")
  cmbPanelSimple:setId("panelUP")

  local cmbPanelAdv = g_ui.createWidget("cPanel")
  cmbPanelAdv:setId("panelAdvCombo")

  local cmbPanelFugas = g_ui.createWidget("cPanel")
  cmbPanelFugas:setId("panelFugasCombo")

  -- Aba 1: Up/PvP (Modelo Simples)
  TabBar2:addTab("Up/PvP", cmbPanelSimple)

  local lblSubSimple = UI.Label("Modelo Simples", cmbPanelSimple)
  lblSubSimple:setColor("#00ff88")

  local lblAuthorSimple = UI.Label("by: @LoboLupus", cmbPanelSimple)
  lblAuthorSimple:setColor("orange")
  UI.Separator(cmbPanelSimple)

  up = macro(100, "Up/PvP", function()
    if g_game.isAttacking() then
      sayFilled(upKeys)
    end
  end, cmbPanelSimple)

  addTextEdit("UP1",  storage.UP1  or "magia 1",       function(widget, text) storage.UP1  = text end, cmbPanelSimple)
  addTextEdit("UP2",  storage.UP2  or "magia 2",       function(widget, text) storage.UP2  = text end, cmbPanelSimple)
  addTextEdit("UP3",  storage.UP3  or "magia 3",       function(widget, text) storage.UP3  = text end, cmbPanelSimple)
  addTextEdit("UP4",  storage.UP4  or "magia 4",       function(widget, text) storage.UP4  = text end, cmbPanelSimple)
  addTextEdit("UP5",  storage.UP5  or "magia 5",       function(widget, text) storage.UP5  = text end, cmbPanelSimple)
  addTextEdit("UP6",  storage.UP6  or "magia 6",       function(widget, text) storage.UP6  = text end, cmbPanelSimple)
  addTextEdit("UP7",  storage.UP7  or "magia 7",       function(widget, text) storage.UP7  = text end, cmbPanelSimple)
  addTextEdit("UP8",  storage.UP8  or "magia 8",       function(widget, text) storage.UP8  = text end, cmbPanelSimple)
  addTextEdit("UP9",  storage.UP9  or "magia 9",       function(widget, text) storage.UP9  = text end, cmbPanelSimple)
  addTextEdit("UP10", storage.UP10 or "magia 10",      function(widget, text) storage.UP10 = text end, cmbPanelSimple)
  addTextEdit("UP11", storage.UP11 or "magia 11",      function(widget, text) storage.UP11 = text end, cmbPanelSimple)
  addTextEdit("UP12", storage.UP12 or "magia 12",      function(widget, text) storage.UP12 = text end, cmbPanelSimple)

  if type(storage.UP) == "string" and storage.UP:lower():find("magia em area") then
    storage.UP = ""
  end
  addTextEdit("UP",   storage.UP   or "",              function(widget, text) storage.UP   = text end, cmbPanelSimple)

  -- Aba 2: Combo Adv (Modelo Avancado)
  TabBar2:addTab("Combo Adv", cmbPanelAdv)

  local lblSubAdv = UI.Label("Modelo Avancado", cmbPanelAdv)
  lblSubAdv:setColor("#ff5555")

  UI.Separator(cmbPanelAdv)

  local lblDescAdv = UI.Label("Configure combos com cooldown individual,\ndistancia do alvo e TimeSpell na tela:", cmbPanelAdv)
  lblDescAdv:setColor("#cccccc")
  lblDescAdv:setHeight(32)

  UI.Separator(cmbPanelAdv)

  local switchAdvCombo = createBotSwitch(cmbPanelAdv, "Ativar Combo Avancado")
  switchAdvCombo:setOn(storage.iconScripts and storage.iconScripts.comboMacro or false)
  switchAdvCombo.onClick = function(widget)
    if storage.iconScripts then
      storage.iconScripts.comboMacro = not storage.iconScripts.comboMacro
      widget:setOn(storage.iconScripts.comboMacro)
      if comboIcon and comboIcon.title then
        comboIcon.title:setOn(storage.iconScripts.comboMacro)
      end
      if scriptFuncs and scriptFuncs.saveProfile and STORAGE_DIRECTORY and storageProfiles then
        scriptFuncs.saveProfile(STORAGE_DIRECTORY, storageProfiles)
      end
    end
  end

  local btnOpenAdvCombo = UI.Button("Abrir Painel Combo Avancado", function()
    if comboInterface then
      CombosWindow:hide()
      comboInterface:show()
      comboInterface:raise()
      comboInterface:focus()
    else
      warn("Painel Avancado ainda nao carregado.")
    end
  end, cmbPanelAdv)
  btnOpenAdvCombo:setHeight(28)
  btnOpenAdvCombo:setImageSource("")
  btnOpenAdvCombo:setBackgroundColor("#0a2633")
  btnOpenAdvCombo:setBorderWidth(1)
  btnOpenAdvCombo:setBorderColor("#00e5ff")
  btnOpenAdvCombo:setColor("#80f2ff")
  btnOpenAdvCombo:setFont("verdana-11px-rounded")
  btnOpenAdvCombo:setTooltip(tooltipComboAdv)

  -- Aba 3: Fugas (Movida do Painel para o Combo)
  TabBar2:addTab("Fugas", cmbPanelFugas)

  local lblSubFugas = UI.Label("Sistema de Fugas", cmbPanelFugas)
  lblSubFugas:setColor("#ffaa00")

  UI.Separator(cmbPanelFugas)

  local lblDescFugas = UI.Label("Ativa jutsus de escape automaticamente\nconforme % de HP e inimigos atacando:", cmbPanelFugas)
  lblDescFugas:setColor("#cccccc")
  lblDescFugas:setHeight(32)

  UI.Separator(cmbPanelFugas)

  local switchFugas = createBotSwitch(cmbPanelFugas, "Ativar Fugas")
  switchFugas:setOn(storage.iconScripts and storage.iconScripts.fugaMacro or false)
  switchFugas.onClick = function(widget)
    if storage.iconScripts then
      storage.iconScripts.fugaMacro = not storage.iconScripts.fugaMacro
      widget:setOn(storage.iconScripts.fugaMacro)
      if fugaIcon and fugaIcon.title then
        fugaIcon.title:setOn(storage.iconScripts.fugaMacro)
      end
      if scriptFuncs and scriptFuncs.saveProfile and STORAGE_DIRECTORY and storageProfiles then
        scriptFuncs.saveProfile(STORAGE_DIRECTORY, storageProfiles)
      end
    end
  end

  local btnOpenFugas = UI.Button("Abrir Painel de Fugas", function()
    if fugaInterface then
      CombosWindow:hide()
      fugaInterface:show()
      fugaInterface:raise()
      fugaInterface:focus()
    else
      warn("Painel de Fugas ainda nao carregado.")
    end
  end, cmbPanelFugas)
  btnOpenFugas:setHeight(28)
  btnOpenFugas:setImageSource("")
  btnOpenFugas:setBackgroundColor("#2e1a0a")
  btnOpenFugas:setBorderWidth(1)
  btnOpenFugas:setBorderColor("#ff9900")
  btnOpenFugas:setColor("#ffd280")
  btnOpenFugas:setFont("verdana-11px-rounded")

  -- Sincroniza os switches sempre que abrir a janela CombosWindow
  uiRow.centerContainer.editCombo.onClick = function(widget)
    if CombosWindow then
      if storage.iconScripts then
        if switchAdvCombo then
          switchAdvCombo:setOn(storage.iconScripts.comboMacro)
        end
        if switchFugas then
          switchFugas:setOn(storage.iconScripts.fugaMacro)
        end
      end
      CombosWindow:show()
      CombosWindow:raise()
      CombosWindow:focus()
    end
  end

  CombosWindow.closeButton.onClick = function(widget)
    CombosWindow:hide()
  end
  pcall(function()
    if CombosWindow and CombosWindow.closeButton then
      CombosWindow.closeButton:setColor("#ff5555")
    end
  end)
end

local iconUpPvp = addIcon("Up/PvP", { item = { id = ICON_ITEM_UP }, text = "Up/PvP" }, up)
estilizarIcone(iconUpPvp, 0, -2)

-- ==========================================
-- JANELA PAINEL (HP/POTION, HASTE, BUFF, FOOD, SUMMON)
-- ==========================================
if rootWidget then
  if PainelsWindow then
    PainelsWindow:destroy()
  end

  PainelsWindow = UI.createWidget('PainelWindow', rootWidget)
  PainelsWindow:hide()
  local TabBar = PainelsWindow.paTabBar
  TabBar:setContentWidget(PainelsWindow.paImagem)

  local hpPanel2   = g_ui.createWidget("hpPanel")
  hpPanel2:setId("panelPotion")

  local hpPanel3   = g_ui.createWidget("hpPanel")
  hpPanel3:setId("panelHaste")

  local hpPanel4   = g_ui.createWidget("hpPanel")
  hpPanel4:setId("panelBuff")

  local hpPanel6   = g_ui.createWidget("hpPanel")
  hpPanel6:setId("panelFood")

  local scpPanel4  = g_ui.createWidget("hpPanel")
  scpPanel4:setId("panelSummon")

  -- 1. ABA HP/POTION (Com chave geral do Auto-Heal + Bijuu Embutido)
  TabBar:addTab("HP/Potion", hpPanel2)
  local lblPotAuthor = UI.Label("by: @LoboLupus", hpPanel2)
  lblPotAuthor:setColor("orange")
  UI.Separator(hpPanel2)

  local healSwitch = createBotSwitch(hpPanel2, "Auto Cura & Bijuu (Embutido)")
  healSwitch:setTooltip("Ativa/Desativa Regen, Big Regen, Bijuu Regen e Bijuu Yaiba automaticos")
  healSwitch:setOn(storage.autoHealEnabled)
  healSwitch.onClick = function(widget)
    storage.autoHealEnabled = not storage.autoHealEnabled
    widget:setOn(storage.autoHealEnabled)
  end

  local lblHealWarn = UI.Label("(Nao desative em hipotese alguma,\na nao ser que queira desligar a cura automatica)", hpPanel2)
  lblHealWarn:setFont("small-9px")
  lblHealWarn:setColor("#ffffff")
  lblHealWarn:setHeight(24)

  UI.Separator(hpPanel2)
  local lblPotTitle = UI.Label("Potions:", hpPanel2)
  lblPotTitle:setColor("red")
  UI.Separator(hpPanel2)
  Panels.HealthItem(hpPanel2)
  UI.Separator(hpPanel2)
  Panels.HealthItem(hpPanel2)
  UI.Separator(hpPanel2)
  Panels.ManaItem(hpPanel2)
  UI.Separator(hpPanel2)
  Panels.ManaItem(hpPanel2)

  -- 2. ABA HASTE
  TabBar:addTab("Haste", hpPanel3)
  local lblHasteAuthor = UI.Label("by: @LoboLupus", hpPanel3)
  lblHasteAuthor:setColor("orange")
  UI.Separator(hpPanel3)
  local lblHasteTitle = UI.Label("Pressa:", hpPanel3)
  lblHasteTitle:setColor("red")
  Panels.Haste(hpPanel3)
  UI.Separator(hpPanel3)
  Panels.AntiParalyze(hpPanel3)
  UI.Separator(hpPanel3)

  -- 3. ABA BUFF
  TabBar:addTab("Buff", hpPanel4)
  local lblBuffAuthor = UI.Label("by: @LoboLupus", hpPanel4)
  lblBuffAuthor:setColor("orange")
  UI.Separator(hpPanel4)
  local lblBuffTitle = UI.Label("Buffs:", hpPanel4)
  lblBuffTitle:setColor("red")

local buffSeqToken = 0
local buffCycleBusyUntil = 0
local lastBuffState = nil
local BUFF_GAP_1 = 2500
local BUFF_GAP_2 = 4000
local BUFF_CYCLE_LOCK = 6500

local function cancelBuffSequence()
  buffSeqToken = buffSeqToken + 1
end

local function hasText(key)
  local txt = storage[key]
  return type(txt) == "string" and txt:trim() ~= ""
end

buffs = macro(500, "Buff", function()
  if isInPz() then
    cancelBuffSequence()
    lastBuffState = nil
    return
  end

  local activeBuff = false
  pcall(function() activeBuff = hasPartyBuff() end)

  -- Detecta queda do buff (transicao true -> false) para forcar sequencia imediata
  local buffDropped = (lastBuffState == true and not activeBuff)
  lastBuffState = activeBuff

  if activeBuff and not buffDropped then
    return
  end

  if now < buffCycleBusyUntil and not buffDropped then
    return
  end

  cancelBuffSequence()
  local myToken = buffSeqToken
  buffCycleBusyUntil = now + BUFF_CYCLE_LOCK

  if hasText("buff") then
    sayFilled({"buff"})
  end

  if hasText("buff2") then
    schedule(BUFF_GAP_1, function()
      if myToken ~= buffSeqToken or not buffs.isOn() or isInPz() then return end
      sayFilled({"buff2"})
    end)
  end

  if hasText("buff3") then
    schedule(BUFF_GAP_2, function()
      if myToken ~= buffSeqToken or not buffs.isOn() or isInPz() then return end
      sayFilled({"buff3"})
    end)
  end
end, hpPanel4)

local iconBuff = addIcon("Buff", {outfit={mount=849,feet=10,legs=10,body=178,type=1972,auxType=0,addons=3,head=48}, text="Buff"}, buffs)
  estilizarIcone(iconBuff, 12, -3)

  addTextEdit("buff", storage.buff or "buff", function(widget, text) storage.buff = text end, hpPanel4)

  local lblBuff2 = UI.Label("Buff 2:", hpPanel4)
  lblBuff2:setColor("red")
  addTextEdit("buff2", storage.buff2 or "buff 2", function(widget, text) storage.buff2 = text end, hpPanel4)

  local lblBuff3 = UI.Label("Buff 3:", hpPanel4)
  lblBuff3:setColor("red")
  addTextEdit("buff3", storage.buff3 or "", function(widget, text) storage.buff3 = text end, hpPanel4)

  -- 4. ABA FOOD
  TabBar:addTab("Food", hpPanel6)
  local lblFoodAuthor = UI.Label("by: @LoboLupus", hpPanel6)
  lblFoodAuthor:setColor("orange")
  UI.Separator(hpPanel6)
  local lblFoodTitle = UI.Label("Comidas:", hpPanel6)
  lblFoodTitle:setColor("red")
  Panels.Eating(hpPanel6)
  UI.Separator(hpPanel6)
  Panels.Eating(hpPanel6)

  -- 5. ABA SUMMON
  TabBar:addTab("Summon", scpPanel4)
  local lblSumAuthor = UI.Label("Summon:\nEdited by:@LoboLupus", scpPanel4)
  lblSumAuthor:setColor("orange")
  UI.Separator(scpPanel4)

  storage.summonName  = storage.summonName  or ""
  storage.summonSpell = storage.summonSpell or ""
  storage.maxSummons  = storage.maxSummons  or 1

  addTextEdit(
    "summonName",
    storage.summonName ~= "" and storage.summonName or "Nome do summon",
    function(widget, text)
      storage.summonName = text
    end,
    scpPanel4
  ):setTooltip("Ex: Gama Bunta, Manda, Katsuyu")

  addTextEdit(
    "summonSpell",
    storage.summonSpell ~= "" and storage.summonSpell or "Jutsu de invocacao",
    function(widget, text)
      storage.summonSpell = text
    end,
    scpPanel4
  ):setTooltip("Ex: kuchyose gamabunta no jutsu")

  addTextEdit(
    "maxSummons",
    tostring(storage.maxSummons),
    function(widget, text)
      local value = tonumber(text)
      if value and value >= 1 then
        storage.maxSummons = math.floor(value)
      else
        storage.maxSummons = 1
        widget:setText("1")
      end
    end,
    scpPanel4
  ):setTooltip("Quantidade maxima de summons ativos")

  local function countSummons(name)
    local count = 0
    for _, creature in ipairs(getSpectators()) do
      if not creature:isPlayer() and creature:getName() == name then
        count = count + 1
        if count >= storage.maxSummons then
          break
        end
      end
    end
    return count
  end

  Summon = macro(2000, "Summon", function()
    if storage.summonName == ""
    or storage.summonSpell == ""
    or storage.summonName == "Nome do summon"
    or storage.summonSpell == "Jutsu de invocacao"
    or storage.summonSpell == "Jutsu de invocação" then
      return
    end

    if countSummons(storage.summonName) < storage.maxSummons then
      say(storage.summonSpell)
    end
  end, scpPanel4)

  local iconSummon = addIcon("Summon", {
    outfit = {
      mount = 849,
      feet = 10,
      legs = 10,
      body = 178,
      type = 952,
      auxType = 0,
      addons = 3,
      head = 48
    },
    text = "Summon"
  }, Summon)
  estilizarIcone(iconSummon, 10, -3)

  PainelsWindow.closeButton.onClick = function(widget)
    PainelsWindow:hide()
  end
  pcall(function()
    if PainelsWindow and PainelsWindow.closeButton then
      PainelsWindow.closeButton:setColor("#ff5555")
    end
  end)

  -- Garante que a aba Fugas nao fique na PainelsWindow mesmo se algum script posterior tentar adicionar
  local function removeFugasFromPainel()
    pcall(function()
      if PainelsWindow and PainelsWindow.paTabBar then
        local tab = PainelsWindow.paTabBar:getTab("Fugas")
        if tab then
          PainelsWindow.paTabBar:removeTab(tab)
        end
      end
    end)
  end
  schedule(100, removeFugasFromPainel)
  schedule(500, removeFugasFromPainel)
end

uiRow.centerContainer.editPainel.onClick = function(widget)
  if PainelsWindow then
    PainelsWindow:show()
    PainelsWindow:raise()
    PainelsWindow:focus()
  end
end

uiRow.btnReload.onClick = function(widget)
  reload()
end

local sepMain = UI.Separator()
sepMain:setHeight(1)
sepMain:setOpacity(0.05)