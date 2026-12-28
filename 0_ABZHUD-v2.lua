-- ==========================================
-- HUD & ICONES CONTROLLER (LoboScripts 3.0)
-- Controle individual de visibilidade (Mostrar / Ocultar) e painel movel
-- ==========================================
setDefaultTab("Main")

warning = function() return end

if not safeGetChild then
  safeGetChild = function(parentWidget, childId)
    if not parentWidget then return nil end
    if parentWidget.recursiveGetChildById then
      local ok, w = pcall(function() return parentWidget:recursiveGetChildById(childId) end)
      if ok and w then return w end
    end
    if parentWidget.getChildById then
      local ok, w = pcall(function() return parentWidget:getChildById(childId) end)
      if ok and w then return w end
    end
    return nil
  end
end

local root = g_ui.getRootWidget()
local macroParent = hiddenMacroParent or g_ui.getRootWidget()

storage.iconPos = storage.iconPos or {}
storage.widgetPos = storage.widgetPos or {}
storage.hudManagerState = storage.hudManagerState or {}
storage.hudPanelPos = storage.hudPanelPos or nil

-- ==========================================
-- SALVAMENTO GLOBAL DO HUD (IGUAL CAVEBOT/TARGETBOT)
-- ==========================================
local HUD_GLOBAL_DIR = ""
do
  local ok, d = pcall(function()
    return "/bot/" .. modules.game_bot.contentsPanel.config:getCurrentOption().text .. "/storage/"
  end)
  if ok then HUD_GLOBAL_DIR = d end
  pcall(function()
    if HUD_GLOBAL_DIR ~= "" and not g_resources.directoryExists(HUD_GLOBAL_DIR) then
      g_resources.makeDir(HUD_GLOBAL_DIR)
    end
  end)
end

local HUD_GLOBAL_FILE = HUD_GLOBAL_DIR ~= "" and (HUD_GLOBAL_DIR .. "hud_global.json") or ""

local function loadGlobalHud()
  if HUD_GLOBAL_FILE == "" or not g_resources.fileExists(HUD_GLOBAL_FILE) then return end
  local ok, data = pcall(function()
    return json.decode(g_resources.readFileContents(HUD_GLOBAL_FILE))
  end)
  if not ok or type(data) ~= "table" then return end
  if type(data.iconPos) == "table" then storage.iconPos = data.iconPos end
  if type(data.widgetPos) == "table" then storage.widgetPos = data.widgetPos end
  if type(data.hudManagerState) == "table" then storage.hudManagerState = data.hudManagerState end
  if type(data.hudPanelPos) == "table" then storage.hudPanelPos = data.hudPanelPos end
end

local function saveGlobalHud()
  if HUD_GLOBAL_FILE == "" then return end
  local payload = {
    iconPos = storage.iconPos,
    widgetPos = storage.widgetPos,
    hudManagerState = storage.hudManagerState,
    hudPanelPos = storage.hudPanelPos
  }
  pcall(function()
    g_resources.writeFileContents(HUD_GLOBAL_FILE, json.encode(payload, 2))
  end)
end

loadGlobalHud()

-- ==========================================
-- CONTORNO / SOMBRA DE TEXTO NOS ICONES E HUDs
-- ==========================================
local function applyTextOutline(label, colorHex, offset)
  if not label then return end
  colorHex = colorHex or "#000000"
  offset = offset or 1

  pcall(function()
    if label.setShadow then label:setShadow(colorHex) end
  end)
  pcall(function()
    if label.setTextShadow then label:setTextShadow(colorHex, offset, offset) end
  end)
  pcall(function()
    label:setStyle({
      ["text-shadow"] = string.format("%dpx %dpx %dpx %s", offset, offset, offset, colorHex)
    })
  end)
end

local function styleIconText(icon, colorHex)
  if not icon or not icon.text then return end
  applyTextOutline(icon.text, colorHex or "#000000", 1)
end

-- ==========================================
-- ARRASTAR COM CTRL (HUDs E ICONES NA TELA)
-- ==========================================
local function bindCtrlDrag(widget, storageKey, defaultPos)
  if not widget then return end
  widget:breakAnchors()
  pcall(function() widget:setDraggable(true) end)
  pcall(function() widget:setPhantom(false) end)
  pcall(function() widget:setFocusable(true) end)

  local savedPos = storage.widgetPos[storageKey] or storage.iconPos[storageKey] or defaultPos
  if savedPos then widget:setPosition(savedPos) end

  widget.onDragEnter = function(w, mousePos)
    local k = g_keyboard or (modules.corelib and modules.corelib.g_keyboard)
    if not (k and k.isCtrlPressed()) then return false end
    w:breakAnchors()
    w:raise()
    w.movingReference = { x = mousePos.x - w:getX(), y = mousePos.y - w:getY() }
    return true
  end

  widget.onDragMove = function(w, mousePos)
    if not w.movingReference then return false end
    local parentWidget = w:getParent()
    if not parentWidget then return false end
    local parentRect = parentWidget:getRect()

    local x = math.min(
      math.max(parentRect.x, mousePos.x - w.movingReference.x),
      parentRect.x + parentRect.width - w:getWidth()
    )
    local y = math.min(
      math.max(parentRect.y, mousePos.y - w.movingReference.y),
      parentRect.y + parentRect.height - w:getHeight()
    )

    local newPos = { x = x, y = y }
    w:setPosition(newPos)
    storage.widgetPos[storageKey] = newPos
    storage.iconPos[storageKey] = newPos
    return true
  end

  widget.onDragLeave = function(w)
    w.movingReference = nil
    saveGlobalHud()
    return true
  end
end

-- ==========================================
-- REGISTRO UNIFICADO DE ICONES E HUDs (CONTROLE INDIVIDUAL)
-- ==========================================
local managedItems = {}

local function getItemConfig(id, defaultShow)
  storage.hudManagerState[id] = storage.hudManagerState[id] or {}
  local cfg = storage.hudManagerState[id]
  if cfg.showOnScreen == nil then
    cfg.showOnScreen = defaultShow ~= false
  end
  return cfg
end

local function shouldItemBeVisible(id)
  local cfg = storage.hudManagerState[id]
  if not cfg then return true end
  return cfg.showOnScreen ~= false
end

local function syncAllManagedVisibility()
  for _, item in ipairs(managedItems) do
    if item.widget and not item.dynamicVisibility then
      item.widget:setVisible(shouldItemBeVisible(item.id))
    end
  end
end

local function registerManagedItem(opts)
  local cfg = getItemConfig(opts.id, opts.defaultShow)
  table.insert(managedItems, {
    id = opts.id,
    label = opts.label,
    category = opts.category or "ICON",
    widget = opts.widget,
    dynamicVisibility = opts.dynamicVisibility == true,
    cfg = cfg
  })
  if opts.widget and not opts.dynamicVisibility then
    opts.widget:setVisible(shouldItemBeVisible(opts.id))
  end
end

-- ==========================================
-- 0. SKILLS HUD (INTEGRADO AO LOBOSCRIPTS HUD)
-- ==========================================
local oldSkillsWidget = root and root:recursiveGetChildById("skillsPanelWindow")
if oldSkillsWidget then
  oldSkillsWidget:destroy()
end

local widgetSkillsOTUI = [[
UIWindow
  id: skillsPanelWindow
  size: 110 120
  background-color: #00000040
  border: 1 #00000000
  focusable: true
  phantom: false
  draggable: true

  UILabel
    id: skills15
    height: 12
    color: #00FFFF
    font: verdana-11px-rounded
    background-color: #00000090
    anchors.top: parent.top
    anchors.left: parent.left
    margin-top: 0
    opacity: 0.87
    text-auto-resize: true
    text-align: center
    phantom: true

  UILabel
    id: skills1
    height: 12
    color: #00FFFF
    font: verdana-11px-rounded
    background-color: #00000090
    anchors.top: parent.top
    anchors.left: parent.left
    margin-top: 13
    opacity: 0.87
    text-auto-resize: true
    text-align: center
    phantom: true

  UILabel
    id: skills3
    height: 12
    color: #00FFFF
    font: verdana-11px-rounded
    background-color: #00000090
    anchors.top: parent.top
    anchors.left: parent.left
    margin-top: 26
    opacity: 0.87
    text-auto-resize: true
    text-align: center
    phantom: true

  UILabel
    id: skills5
    height: 12
    color: #00FFFF
    font: verdana-11px-rounded
    background-color: #00000090
    anchors.top: parent.top
    anchors.left: parent.left
    margin-top: 39
    opacity: 0.87
    text-auto-resize: true
    text-align: center
    phantom: true

  UILabel
    id: skills7
    height: 12
    color: #00FFFF
    font: verdana-11px-rounded
    background-color: #00000090
    anchors.top: parent.top
    anchors.left: parent.left
    margin-top: 52
    opacity: 0.87
    text-auto-resize: true
    text-align: center
    phantom: true

  UILabel
    id: skills9
    height: 12
    color: #00FFFF
    font: verdana-11px-rounded
    background-color: #00000090
    anchors.top: parent.top
    anchors.left: parent.left
    margin-top: 65
    opacity: 0.87
    text-auto-resize: true
    text-align: center
    phantom: true

  UILabel
    id: skills11
    height: 12
    color: #00FFFF
    font: verdana-11px-rounded
    background-color: #00000090
    anchors.top: parent.top
    anchors.left: parent.left
    margin-top: 78
    opacity: 0.87
    text-auto-resize: true
    text-align: center
    phantom: true

  UILabel
    id: skills13
    height: 12
    color: #00FFFF
    font: verdana-11px-rounded
    background-color: #00000090
    anchors.top: parent.top
    anchors.left: parent.left
    margin-top: 91
    opacity: 0.87
    text-auto-resize: true
    text-align: center
    phantom: true

  UILabel
    id: lblTimer
    height: 12
    color: #FF1493
    font: verdana-11px-rounded
    background-color: #00000090
    anchors.top: parent.top
    anchors.left: parent.left
    margin-top: 104
    opacity: 0.87
    text-auto-resize: true
    !text: tr('00:00:00 Horas')
    phantom: true
]]

local skillsHUD = setupUI(widgetSkillsOTUI, root)
local skillsLabels = {}

local function getSkillLabel(id)
  if skillsLabels[id] then return skillsLabels[id] end
  if not skillsHUD then return nil end
  local w = safeGetChild(skillsHUD, id) or skillsHUD[id]
  if w then skillsLabels[id] = w end
  return w
end

local function setSkillLabelText(id, text)
  local lbl = getSkillLabel(id)
  if lbl and lbl.setText then
    pcall(function() lbl:setText(text) end)
  end
end

if skillsHUD then
  local ids = { "skills15", "skills1", "skills3", "skills5", "skills7", "skills9", "skills11", "skills13", "lblTimer" }
  for _, id in ipairs(ids) do
    applyTextOutline(getSkillLabel(id), "#000000", 1)
  end
  bindCtrlDrag(skillsHUD, "hudSkillsPos", { x = 20, y = 200 })

  registerManagedItem({
    id = "hud_skills",
    label = "Skills HUD",
    category = "HUD",
    widget = skillsHUD,
    defaultShow = true
  })
end

macro(500, function()
  if not skillsHUD or not g_game.isOnline() or not player then return end
  local vis = shouldItemBeVisible("hud_skills")
  if skillsHUD:isVisible() ~= vis then
    skillsHUD:setVisible(vis)
  end
  if not vis then return end

  setSkillLabelText("skills15", "Stamina: " .. player:getStamina())
  setSkillLabelText("skills1", "Level: " .. player:getLevel() .. "   %" .. player:getLevelPercent())
  setSkillLabelText("skills3", "ML: " .. player:getMagicLevel() .. "    % " .. player:getMagicLevelPercent())
  setSkillLabelText("skills5", "Fist: " .. player:getSkillLevel() .. "   % " .. player:getSkillLevelPercent())
  setSkillLabelText("skills7", "Glove: " .. player:getSkillLevel(1) .. "   % " .. player:getSkillLevelPercent(1))
  setSkillLabelText("skills9", "Sword: " .. player:getSkillLevel(2) .. "   % " .. player:getSkillLevelPercent(2))
  setSkillLabelText("skills11", "Dista: " .. player:getSkillLevel(4) .. "   % " .. player:getSkillLevelPercent(4))
  setSkillLabelText("skills13", "Deff: " .. player:getSkillLevel(5) .. "   % " .. player:getSkillLevelPercent(5))
end, macroParent)

local doFormatTime = function(v)
  return string.format("%02d:%02d:%02d Horas", v['hour'], v['min'], v['sec'])
end

macro(1000, function()
  if not skillsHUD then return end
  if not shouldItemBeVisible("hud_skills") then return end
  local real_time = os.date('*t', os.time())
  setSkillLabelText("lblTimer", doFormatTime(real_time))
end, macroParent)

-- ==========================================
-- 1. BARRA DE VIDA / CHAKRA MINHA
-- ==========================================
local oldHudContainer = root and root:recursiveGetChildById("HudContainerCustom")
if oldHudContainer then oldHudContainer:destroy() end

local hudContainer = setupUI([[
UIWidget
  id: HudContainerCustom
  width: 250
  height: 23
  focusable: true
  phantom: false
  draggable: true

  Panel
    id: hpui
    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.right
    height: 13
    visible: true
    phantom: true

    Panel
      id: HPprogressPanel
      image-border: 0
      image-color: #BEBEBE
      padding: 0
      anchors.fill: parent
      phantom: true

      ProgressBar
        id: Hppercent
        background-color: green
        anchors.fill: parent
        text: 100%
        text-shadow: 1px 1px 1px #000000
        phantom: true

  Panel
    id: manaui
    anchors.top: hpui.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    height: 8
    margin-top: 2
    visible: true
    phantom: true

    Panel
      id: MANprogressPanel
      image-border: 0
      image-color: #BEBEBE
      padding: 0
      anchors.fill: parent
      phantom: true

      ProgressBar
        id: Manapercent
        background-color: blue
        anchors.fill: parent
        text: 100%
        font: small-9px
        text-shadow: 1px 1px 1px #000000
        phantom: true
]], root)

applyTextOutline(hudContainer.hpui.HPprogressPanel.Hppercent, "#000000", 1)
applyTextOutline(hudContainer.manaui.MANprogressPanel.Manapercent, "#000000", 1)
bindCtrlDrag(hudContainer, "hudBarraVida", { x = 750, y = 300 })

registerManagedItem({
  id = "hud_player_bar",
  label = "Barra Vida / Chakra",
  category = "HUD",
  widget = hudContainer,
  defaultShow = true
})

macro(100, function()
  if not hudContainer then return end
  local vis = shouldItemBeVisible("hud_player_bar")
  if hudContainer:isVisible() ~= vis then
    hudContainer:setVisible(vis)
  end
  if not vis then return end

  local p = g_game.getLocalPlayer()
  if not p then return end

  local PlayerHP = p:getHealthPercent()
  hudContainer.hpui.HPprogressPanel.Hppercent:setText(PlayerHP .. "%")
  hudContainer.hpui.HPprogressPanel.Hppercent:setPercent(PlayerHP)

  if PlayerHP > 75 then
    hudContainer.hpui.HPprogressPanel.Hppercent:setBackgroundColor("green")
  elseif PlayerHP > 50 then
    hudContainer.hpui.HPprogressPanel.Hppercent:setBackgroundColor("yellow")
  elseif PlayerHP > 25 then
    hudContainer.hpui.HPprogressPanel.Hppercent:setBackgroundColor("orange")
  elseif PlayerHP > 0 then
    hudContainer.hpui.HPprogressPanel.Hppercent:setBackgroundColor("red")
  end

  local mana = p:getMana()
  local maxMana = p:getMaxMana()

  if not mana or not maxMana or maxMana == 0 then
    hudContainer.manaui:hide()
  else
    hudContainer.manaui:show()
    local PlayerMana = math.floor((mana / maxMana) * 100)
    PlayerMana = math.max(0, math.min(100, PlayerMana))

    hudContainer.manaui.MANprogressPanel.Manapercent:setText(PlayerMana .. "%")
    hudContainer.manaui.MANprogressPanel.Manapercent:setPercent(PlayerMana)
    hudContainer.manaui.MANprogressPanel.Manapercent:setBackgroundColor("blue")
  end
end, macroParent)

-- ==========================================
-- 2. LIFEBAR TARGET HP (SO APARECE ATACANDO)
-- ==========================================
local lifeColors = {
  { percent = 35, color = 'red' },
  { percent = 75, color = 'yellow' },
  { percent = 100, color = 'green' }
}

local oldTargetPanel = root and root:recursiveGetChildById("targetPanel")
if oldTargetPanel then oldTargetPanel:destroy() end

local targetPanel = setupUI([[
Panel
  id: targetPanel
  width: 200
  height: 44
  background-color: alpha
  border-radius: 0
  padding: 0
  focusable: true
  phantom: false
  draggable: true

  UIWidget
    id: targetWidget
    background-color: alpha
    anchors.fill: parent
    border-radius: 4
    padding: 4
    focusable: false
    phantom: true

    ProgressBar
      id: progressBar
      height: 12
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.bottom: parent.bottom
      background-color: #880000
      text-color: white
      text-shadow: 1px 1px 1px #000000
      phantom: true

    UICreature
      id: targetSprite
      width: 52
      height: 52
      anchors.left: parent.left
      anchors.bottom: progressBar.top
      margin-left: -24
      phantom: true

    UILabel
      id: targetName
      anchors.left: targetSprite.right
      anchors.bottom: progressBar.top
      anchors.right: parent.right
      margin-left: 2
      margin-bottom: 2
      color: white
      text-shadow: 1px 1px 1px #000000
      text:
      text-wrap: true
      phantom: true
]], root)

targetPanel:setVisible(false)
applyTextOutline(targetPanel.targetWidget.progressBar, "#000000", 1)
applyTextOutline(targetPanel.targetWidget.targetName, "#000000", 1)
bindCtrlDrag(targetPanel, "targetBarHud", { x = 640, y = 200 })

registerManagedItem({
  id = "hud_target_bar",
  label = "LifeBar Target HP",
  category = "HUD",
  widget = targetPanel,
  dynamicVisibility = true,
  defaultShow = true
})

local function getColorByPercent(percent, colorList)
  for i = 1, #colorList do
    if percent <= colorList[i].percent then
      return colorList[i].color
    end
  end
  return colorList[#colorList].color
end

local function updateTargetWidget(outfitType, targetNameText, percent)
  local target = targetPanel.targetWidget
  target.targetSprite:setOutfit(outfitType)
  target.targetName:setText(string.format("%s: %d%%", targetNameText, percent))
  target.progressBar:setText(string.format("%d%%", percent))
  target.progressBar:setPercent(percent)
  target.progressBar:setBackgroundColor(getColorByPercent(percent, lifeColors))
end

macro(100, function()
  if not targetPanel then return end
  if not shouldItemBeVisible("hud_target_bar") then
    if targetPanel:isVisible() then
      targetPanel:setVisible(false)
    end
    return
  end

  local hasTarget = false
  if g_game.isAttacking() then
    local target = g_game.getAttackingCreature()
    if target then
      updateTargetWidget(target:getOutfit(), target:getName(), target:getHealthPercent())
      hasTarget = true
    end
  end
  if targetPanel:isVisible() ~= hasTarget then
    targetPanel:setVisible(hasTarget)
  end
end, macroParent)

-- ==========================================
-- 3. HUD ULTIMO HIT
-- ==========================================
if not root.lastPkSession then
  root.lastPkSession = { name = "Nenhum", color = "#ffffff" }
end

local oldWidget = root and root:recursiveGetChildById("attackerPanelWindow")
if oldWidget then oldWidget:destroy() end

local attackerHUD = setupUI([[
Label
  id: attackerPanelWindow
  padding: 3 6 3 6
  background-color: #00000080
  text-auto-resize: true
  font: verdana-11px-bold
  color: #ffffff
  text-shadow: 1px 1px 1px #000000
  focusable: true
  phantom: false
  draggable: true
]], root)

applyTextOutline(attackerHUD, "#000000", 1)
bindCtrlDrag(attackerHUD, "lastAttackerPos", { x = 300, y = 100 })

registerManagedItem({
  id = "hud_last_hit",
  label = "HUD Ultimo Hit",
  category = "HUD",
  widget = attackerHUD,
  defaultShow = true
})

local function updateAttackerText()
  local name = root.lastPkSession.name or "Nenhum"
  attackerHUD:setText("ULTIMO HIT: " .. name)
  attackerHUD:setColor(root.lastPkSession.color or "#ffffff")
end

updateAttackerText()

onTextMessage(function(mode, text)
  local cfg = storage.hudManagerState["hud_last_hit"]
  if cfg and cfg.showOnScreen == false then return end

  local textLower = text:lower()
  if textLower:find("you lose") or textLower:find("hit you") or textLower:find("due to an attack") then
    local specs = getSpectators()
    local localPlayer = g_game.getLocalPlayer()

    for _, spec in ipairs(specs) do
      if spec:isPlayer() and spec ~= localPlayer then
        local pName = spec:getName()
        if textLower:find(pName:lower()) then
          root.lastPkSession.name = pName .. " (" .. os.date("%H:%M:%S") .. ")"
          root.lastPkSession.color = "#ff3333"
          updateAttackerText()
          break
        end
      end
    end
  end
end)

macro(500, function()
  if attackerHUD then
    local vis = shouldItemBeVisible("hud_last_hit")
    if attackerHUD:isVisible() ~= vis then
      attackerHUD:setVisible(vis)
    end
  end
end, macroParent)

-- ==========================================
-- 4. DEATH POTION (HUD + ICONE)
-- ==========================================
local configDeath = {
  idPotion = 11808,
  hpPercent = 40,
  duration = 1800000,
  textTriggers = { 'perdera skills se morrer nos proximos 30 minutos' },
}

storage.deathPotionTimer = storage.deathPotionTimer or 0
if storage.deathPotionTimer - now > configDeath.duration then
  storage.deathPotionTimer = 0
end

local potdeathMacro = macro(100, "Potion DeathSkill", function()
  if hppercent() <= configDeath.hpPercent then
    if storage.deathPotionTimer <= now then
      useWith(configDeath.idPotion, player)
    end
  end
end, macroParent)

onTextMessage(function(mode, text)
  text = text:lower()
  for _, v in ipairs(configDeath.textTriggers) do
    if text:find(v) then
      storage.deathPotionTimer = now + configDeath.duration
      break
    end
  end
end)

local oldDeathHud = root and root:recursiveGetChildById("deathHudWidget")
if oldDeathHud then oldDeathHud:destroy() end

local deathHud = setupUI([[
Label
  id: deathHudWidget
  padding: 2 4 2 4
  background-color: #00000080
  text-auto-resize: true
  font: verdana-11px-bold
  text-shadow: 1px 1px 1px #000000
  focusable: true
  phantom: false
  draggable: true
]], root)

applyTextOutline(deathHud, "#000000", 1)
bindCtrlDrag(deathHud, "deathHud", { x = 500, y = 200 })

registerManagedItem({
  id = "hud_death_timer",
  label = "Death Potion Timer",
  category = "HUD",
  widget = deathHud,
  defaultShow = true
})

macro(100, function()
  if not deathHud then return end
  local vis = shouldItemBeVisible("hud_death_timer")
  if deathHud:isVisible() ~= vis then
    deathHud:setVisible(vis)
  end
  if not vis then return end

  if storage.deathPotionTimer <= now then
    deathHud:setText("Death Potion: OK")
    deathHud:setColor("#00ff00")
  else
    local remaining = math.ceil((storage.deathPotionTimer - now) / 1000)
    local min = math.floor(remaining / 60)
    local sec = remaining % 60
    deathHud:setColor("#ff0000")
    deathHud:setText(string.format("Death Potion: %02d:%02d", min, sec))
  end
end, macroParent)

local iconDeath = addIcon("PotDeath", { item = 11808, text = "Death" }, potdeathMacro)
styleIconText(iconDeath, "#000000")
bindCtrlDrag(iconDeath, "icon_PotDeath", { x = 650, y = 100 })
registerManagedItem({
  id = "icon_PotDeath",
  label = "Death Potion",
  category = "ICON",
  widget = iconDeath,
  defaultShow = true
})

-- ==========================================
-- 5. AUTO-PILL & KITPILL (HUD + ICONE)
-- ==========================================
local autopill = macro(200, "Auto-Pill", function()
  local target = g_game.getAttackingCreature()
  local pillId = tonumber(storage.pillId)
  if not g_game.isAttacking() or not target then return end
  local isPlayerTarget = false
  pcall(function() isPlayerTarget = target:isPlayer() end)
  if not (pillId or isInPz() or isPlayerTarget) then return end
  if not userPill or userPill < os.time() then
    useWith(11821, player)
  end
end, macroParent)

onTalk(function(name, _, _, text)
  if player and name == player:getName() then
    if text == 'Crock Crock' or text == 'Nhack Nhack' then
      userPill = os.time() + 30
    end
  end
end)

local iconPill = addIcon("autopill", { item = 11821, text = "Pill" }, autopill)
styleIconText(iconPill, "#000000")
bindCtrlDrag(iconPill, "icon_autopill", { x = 700, y = 100 })
registerManagedItem({
  id = "icon_autopill",
  label = "Auto-Pill",
  category = "ICON",
  widget = iconPill,
  defaultShow = true
})

local oldKitHud = root and root:recursiveGetChildById("kitPillHudWidget")
if oldKitHud then oldKitHud:destroy() end

local timespellKitPill = setupUI([[
Label
  id: kitPillHudWidget
  padding: 2 4 2 4
  background-color: #00000080
  text-auto-resize: true
  font: verdana-11px-bold
  text-shadow: 1px 1px 1px #000000
  focusable: true
  phantom: false
  draggable: true
]], root)

applyTextOutline(timespellKitPill, "#000000", 1)
bindCtrlDrag(timespellKitPill, "timespellKitPill", { x = 50, y = 50 })

registerManagedItem({
  id = "hud_kitpill_timer",
  label = "KitPill Timer",
  category = "HUD",
  widget = timespellKitPill,
  defaultShow = true
})

if type(storage.timeKitPill) ~= 'table' or ((storage.timeKitPill.t or 0) - now) > 120000 then
  storage.timeKitPill = { t = 0 }
end

macro(100, function()
  if not timespellKitPill then return end
  local vis = shouldItemBeVisible("hud_kitpill_timer")
  if timespellKitPill:isVisible() ~= vis then
    timespellKitPill:setVisible(vis)
  end
  if not vis then return end

  if not storage.timeKitPill.t or storage.timeKitPill.t < now then
    timespellKitPill:setText('KitPill: OK!')
    timespellKitPill:setColor('#00ff00')
  else
    local remainingTime = math.ceil((storage.timeKitPill.t - now) / 1000)
    timespellKitPill:setColor('#ff0000')
    timespellKitPill:setText("KitPill: " .. remainingTime .. "s")
  end
end, macroParent)

onTextMessage(function(mode, text)
  if text:find("Nhack Nhack") or text:find("Voce esta com o buff do kit pill") then
    storage.timeKitPill.t = now + 30000
  end
end)

-- ==========================================
-- 6. ICONES CAVEBOT & TARGETBOT
-- ==========================================
local cIcon = addIcon("cI", { text = "Cave\nBot", switchable = false, moveable = true }, function()
  if CaveBot.isOff() then CaveBot.setOn() else CaveBot.setOff() end
end)
cIcon:setSize({ height = 30, width = 50 })
cIcon.text:setFont('verdana-11px-rounded')
styleIconText(cIcon, "#000000")
bindCtrlDrag(cIcon, "icon_CaveBot", { x = 450, y = 70 })
registerManagedItem({
  id = "icon_CaveBot",
  label = "CaveBot",
  category = "ICON",
  widget = cIcon,
  defaultShow = true
})

local tIcon = addIcon("tI", { text = "Target\nBot", switchable = false, moveable = true }, function()
  if TargetBot.isOff() then TargetBot.setOn() else TargetBot.setOff() end
end)
tIcon:setSize({ height = 30, width = 50 })
tIcon.text:setFont('verdana-11px-rounded')
styleIconText(tIcon, "#000000")
bindCtrlDrag(tIcon, "icon_TargetBot", { x = 400, y = 70 })
registerManagedItem({
  id = "icon_TargetBot",
  label = "TargetBot",
  category = "ICON",
  widget = tIcon,
  defaultShow = true
})

macro(100, function()
  if CaveBot.isOn() then
    cIcon.text:setColoredText({ "CaveBot\n", "white", "ON", "green" })
  else
    cIcon.text:setColoredText({ "CaveBot\n", "white", "OFF", "red" })
  end

  if TargetBot.isOn() then
    tIcon.text:setColoredText({ "Target\n", "white", "ON", "green" })
  else
    tIcon.text:setColoredText({ "Target\n", "white", "OFF", "red" })
  end
end, macroParent)

-- ==========================================
-- 7. AUTO-ESCADAS / FOLLOW ATK / BUGMAP
-- ==========================================
Stairs = {}
Stairs.Exclude = {}
Stairs.Click = {610, 8367, 6264, 1666, 6207, 1948, 435, 7771, 5542, 8657, 6264, 1646, 1648, 1678, 5291, 1680, 6905, 6262, 1664, 13296, 1067, 13367, 13861, 11931, 1949, 6896, 6205, 12097, 16296, 16298, 16313, 16321, 16335, 16338, 11932}
Stairs.Skip = {386}

local function tileHasIdList(tile, idList)
  if not tile then return false end
  for _, item in ipairs(tile:getItems()) do
    if table.find(idList, item:getId()) then
      return true
    end
  end
  local ground = tile:getGround()
  if ground and table.find(idList, ground:getId()) then
    return true
  end
  return false
end

function canBeUsed(thing)
  local pPos = player:getPosition()
  local cPos = thing:getPosition()
  if pPos.z ~= cPos.z then return false
  elseif table.equals(pPos, cPos) then return true end

  local start, destination
  if pPos.z > cPos.z then start = cPos destination = pPos else start = pPos destination = cPos end

  local mx = start.x < destination.x and 1 or (start.x == destination.x and 0 or -1)
  local my = start.y < destination.y and 1 or (start.y == destination.y and 0 or -1)

  local A = destination.y - start.y
  local B = start.x - destination.x
  local C = -(A * destination.x + B * destination.y)

  while start.x ~= destination.x or start.y ~= destination.y do
    local move_hor = math.abs(A * (start.x + mx) + B * (start.y) + C)
    local move_ver = math.abs(A * (start.x) + B * (start.y + my) + C)
    local move_cross = math.abs(A * (start.x + mx) + B * (start.y + my) + C)

    if start.y ~= destination.y and (start.x == destination.x or move_hor > move_ver or move_hor > move_cross) then start.y = start.y + my end
    if start.x ~= destination.x and (start.y == destination.y or move_ver > move_hor or move_ver > move_cross) then start.x = start.x + mx end

    local tile = g_map.getTile({x = start.x, y = start.y, z = start.z})
    if tile and not table.equals(destination, tile:getPosition()) and (not tile:isPathable() or not tile:isWalkable()) then
      return false
    end
  end
  return true
end

Stairs.postostring = function(pos) return(pos.x .. ',' .. pos.y .. ',' .. pos.z) end

function Stairs.accurateDistance(p1, p2)
  if type(p1) == 'userdata' then p1 = p1:getPosition() end
  if type(p2) ~= 'table' then p2 = pos() end
  return math.abs(p1.x-p2.x) + math.abs(p1.y-p2.y)
end

Stairs.Check = {}

Stairs.checkTile = function(tile)
  if not tile then return false end
  local pos = Stairs.postostring(tile:getPosition())
  if Stairs.Check[pos] ~= nil then return Stairs.Check[pos] end
  if not tile:getTopUseThing() then Stairs.Check[pos] = false return false end

  if tileHasIdList(tile, Stairs.Skip) then
    Stairs.Check[pos] = true; return true
  end

  for _, x in ipairs(tile:getItems()) do
    if table.find(Stairs.Click, x:getId()) then
      Stairs.Check[pos] = true; return true
    elseif table.find(Stairs.Exclude, x:getId()) then
      Stairs.Check[pos] = false; return false
    end
  end

  local cor = g_map.getMinimapColor(tile:getPosition())
  if cor >= 210 and cor <= 213 and not tile:isPathable() and tile:isWalkable() then
    Stairs.Check[pos] = true; return true
  else
    Stairs.Check[pos] = false; return false
  end
end

Stairs.isUsable = function(pos)
  if type(pos) == 'userdata' then pos = pos:getPosition() end
  if type(pos) ~= 'table' then return false end

  local pPos = player:getPosition()
  local inaccurateDistance = getDistanceBetween(pos, pPos)
  if inaccurateDistance <= 2 then return true end
  if inaccurateDistance > 7 then return false end
  if Stairs.accurateDistance(pPos, pos) > 8 then return false end

  local tile = g_map.getTile(pos)
  if tile and not canBeUsed(tile) then return false end
  return true
end

seePath = function(startPos, destPos)
  if not destPos or startPos.z ~= destPos.z then return end
  local params = {}
  local destPosStr = destPos.x .. "," .. destPos.y .. "," .. destPos.z
  params["destination"] = destPosStr
  local paths = findAllPaths(startPos, 100, params)
  if not paths[destPosStr] then return nil end
  return translateToPath(paths, destPos)
end

translateToPath = function(paths, destPos)
  local directions = {}
  local destPosStr = type(destPos) ~= 'string' and (destPos.x .. "," .. destPos.y .. "," .. destPos.z) or destPos
  while destPosStr:len() > 0 do
    local node = paths[destPosStr]
    if not node or node[3] < 0 then break end
    destPosStr = node[4]
    table.insert(directions, destPosStr)
  end
  return directions
end

Stairs.goUse = function(pos)
  local pPos = player:getPosition()
  if Stairs.isUsable(pos) then
    local tile = g_map.getTile(pos)
    return tile and g_game.use(tile:getTopUseThing())
  else
    local path = seePath(pos, pPos)
    local tile = nil
    if path then
      for index, position in ipairs(path) do
        local posSplit = position:split(',')
        local formattedPos = {x = tonumber(posSplit[1]), y = tonumber(posSplit[2]), z = tonumber(posSplit[3])}
        if not Stairs.isUsable(formattedPos) then
          return tile and g_game.use(tile:getTopUseThing())
        end
        tile = g_map.getTile(formattedPos)
      end
    end
  end
end

Stairs.checkAll = function()
  local tiles = {}
  for _, tile in ipairs(g_map.getTiles(posz())) do
    if Stairs.checkTile(tile) then table.insert(tiles, tile) end
  end
  if #tiles == 0 then return end
  table.sort(tiles, function(a, b) return Stairs.accurateDistance(a:getPosition()) < Stairs.accurateDistance(b:getPosition()) end)
  for y, z in ipairs(tiles) do
    if seePath(z:getPosition(), pos()) then return z end
  end
  return false
end

stand = now
onPlayerPositionChange(function(newPos, oldPos)
  stand = now
  tryWalk = nil
  if not newPos or not oldPos then return end
  if newPos.z ~= oldPos.z or getDistanceBetween(oldPos, newPos) > 1 or table.equals(Stairs.pos, newPos) then
    if Stairs.walk.isOn() and autoEscadasIcon and autoEscadasIcon.isOn() and type(Stairs.pos) == 'table' and table.equals(Stairs.pos, newPos) and tileHasIdList(Stairs.bestTile, Stairs.Skip) then
      say("skip")
    end
    Stairs.walk.setOff()
  end
  if Stairs.walk.isOff() then checked = nil end
end)

timeInPos = function() return now - stand end

onAddThing(function(tile, thing)
  if type(Stairs.pos) == 'table' and table.equals(tile:getPosition(), Stairs.pos) then
    Stairs.bestTile = tile
  end
end)

markOnThing = function(thing, color)
  if thing and thing:getPosition() then
    local useThing = thing:getTopUseThing()
    if useThing and not useThing:isGround() then
      useThing:setMarked(color)
      return true
    else
      if color == '#00FF00' then thing:setText('AQUI', 'green')
      elseif color == '#FF0000' then thing:setText('AQUI', 'red')
      else thing:setText('') end
      return true
    end
  end
  return false
end

Stairs.walk = macro(200, function()
  local k = g_keyboard or (modules.corelib and modules.corelib.g_keyboard)
  if k and k.isKeyPressed('escape') then return Stairs.walk.setOff() end

  if not autoEscadasIcon or not autoEscadasIcon.isOn() then
    return Stairs.walk.setOff()
  end

  if not Stairs.bestTile or not Stairs.pos then return Stairs.walk.setOff() end
  markOnThing(Stairs.bestTile, '#00FF00')

  if tileHasIdList(Stairs.bestTile, Stairs.Skip) then
    if table.equals(player:getPosition(), Stairs.pos) then
      say("skip")
      Stairs.walk.setOff()
      return
    end
    if not player:isAutoWalking() then
      if player.autoWalk then
        player:autoWalk(Stairs.pos)
      else
        autoWalk(Stairs.pos, 0)
      end
    end
    return
  end

  player:lockWalk(300)
  if tryWalk then return end
  if Stairs.bestTile:isWalkable() and not Stairs.bestTile:isPathable() then
    if autoWalk(Stairs.pos, 1) then
      tryWalk = true
      return
    end
  end
  return Stairs.goUse(Stairs.pos)
end, macroParent)

Stairs.walk.setOff()

autoEscadasIcon = macro(200, 'Auto-Escadas', function()
  if Stairs.walk.isOn() then return end
  if not checked then
    markOnThing(Stairs.bestTile, '')
    Stairs.bestTile = Stairs.checkAll()
    Stairs.pos = Stairs.bestTile and Stairs.bestTile:getPosition()
    if markOnThing(Stairs.bestTile, '#FF0000') or timeInPos() >= 500 then checked = true end
  end

  local k = g_keyboard or (modules.corelib and modules.corelib.g_keyboard)
  local isSpacePressed = k and k.isKeyPressed('space')

  if isSpacePressed and Stairs.bestTile and not modules.game_console:isChatEnabled() then
    Stairs.walk.setOn()
    return
  else
    return markOnThing(Stairs.bestTile, '#FF0000')
  end
end, macroParent)

local posEscadas = addIcon("Auto-Escadas", { item = 5544, text = "Auto Escadas" }, autoEscadasIcon)
styleIconText(posEscadas, "#000000")
bindCtrlDrag(posEscadas, "icon_AutoEscadas", { x = 850, y = 100 })
registerManagedItem({
  id = "icon_AutoEscadas",
  label = "Auto Escadas",
  category = "ICON",
  widget = posEscadas,
  defaultShow = true
})

local Follow = addIcon("Follow", { item = 3555, text = "[F.ATK]" },
macro(100, "Follow Atk", "Shift+Z", function()
  if g_game.isOnline() and g_game.isAttacking() then g_game.setChaseMode(1) end
end, macroParent))
styleIconText(Follow, "#000000")
bindCtrlDrag(Follow, "icon_FollowAtk", { x = 800, y = 100 })
registerManagedItem({
  id = "icon_FollowAtk",
  label = "Follow Atk [Shift+Z]",
  category = "ICON",
  widget = Follow,
  defaultShow = true
})

local console = modules.game_console
local bugMapDirs = {
  w = { dx = 0,  dy = -5, dir = North },
  e = { dx = 5,  dy = -5, dir = NorthEast },
  d = { dx = 5,  dy = 0,  dir = East },
  c = { dx = 5,  dy = 5,  dir = SouthEast },
  s = { dx = 0,  dy = 5,  dir = South },
  z = { dx = -5, dy = 5,  dir = SouthWest },
  a = { dx = -5, dy = 0,  dir = West },
  q = { dx = -5, dy = -5, dir = NorthWest }
}

local bugMapPending = nil
local lastBugTurn = 0

local function turnTowardDir(dir)
  if not dir or not player then return end
  if now - lastBugTurn < 140 then return end
  if player:getDirection() == dir then return end
  lastBugTurn = now
  if g_game.turn then
    pcall(function() g_game.turn(dir) end)
  elseif player.turn then
    pcall(function() player:turn(dir) end)
  end
end

local function isTileBlockedAhead(p, dir)
  local stepMap = {
    [North] = { 0, -1 },
    [NorthEast] = { 1, -1 },
    [East] = { 1, 0 },
    [SouthEast] = { 1, 1 },
    [South] = { 0, 1 },
    [SouthWest] = { -1, 1 },
    [West] = { -1, 0 },
    [NorthWest] = { -1, -1 }
  }
  local delta = stepMap[dir]
  if not delta then return false end
  local tile = g_map.getTile({ x = p.x + delta[1], y = p.y + delta[2], z = p.z })
  if not tile then return true end
  if tile.isWalkable and not tile:isWalkable() then return true end
  if tile.isPathable and not tile:isPathable() then return true end
  return false
end

local function checkPos(dx, dy, dir)
  local p = player:getPosition()
  local targetPos = { x = p.x + dx, y = p.y + dy, z = p.z }
  local tile = g_map.getTile(targetPos)
  local used = false

  if tile and tile:getTopUseThing() then
    g_game.use(tile:getTopUseThing())
    used = true
  end

  if isTileBlockedAhead(p, dir) then
    turnTowardDir(dir)
  elseif used then
    bugMapPending = {
      dir = dir,
      pos = { x = p.x, y = p.y, z = p.z },
      expire = now + 110
    }
  end
end

local bugMapMacro = macro(50, "Bug Map [Shift+X]", function()
  if not g_game.isOnline() or not player then return end
  if console and console:isChatEnabled() then return end

  if bugMapPending then
    local pNow = player:getPosition()
    local moved = (pNow.x ~= bugMapPending.pos.x or pNow.y ~= bugMapPending.pos.y or pNow.z ~= bugMapPending.pos.z)
    if moved then
      bugMapPending = nil
    elseif now >= bugMapPending.expire then
      turnTowardDir(bugMapPending.dir)
      bugMapPending = nil
    end
  end

  local k = g_keyboard or (modules.corelib and modules.corelib.g_keyboard)
  if not k then return end

  for key, cfg in pairs(bugMapDirs) do
    if k.isKeyPressed(key) then
      checkPos(cfg.dx, cfg.dy, cfg.dir)
      break
    end
  end
end, macroParent)

local iconBugMap = addIcon("Bug Map (Shift+X)", { item = 9019, text = "BugMap", hotkey = "Shift+X" }, function(icon, isOn)
  bugMapMacro.setOn(isOn)
end)
styleIconText(iconBugMap, "#000000")
bindCtrlDrag(iconBugMap, "icon_BugMap", { x = 750, y = 100 })
registerManagedItem({
  id = "icon_BugMap",
  label = "BugMap [Shift+X]",
  category = "ICON",
  widget = iconBugMap,
  defaultShow = true
})

-- ==========================================
-- 8. POTIONS (HP E CHAKRA)
-- ==========================================
local POTION_STEP_X = 52
local HP_POT_X = 350
local HP_POT_Y = 145
local CHAKRA_POT_X = 350
local CHAKRA_POT_Y = 195

local macroPot107_50 = macro(100, "Pot Heal 107 (50%)", function() if (hppercent() <= 50) then usewith(107, player) end end, macroParent)
local iPot107_50 = addIcon("107_50", { item = 107, text = "50%" }, macroPot107_50)
styleIconText(iPot107_50, "#000000")
bindCtrlDrag(iPot107_50, "icon_pot107_50", { x = HP_POT_X + (0 * POTION_STEP_X), y = HP_POT_Y })
registerManagedItem({
  id = "icon_pot107_50",
  label = "Pot HP 50% (107)",
  category = "ICON",
  widget = iPot107_50,
  defaultShow = true
})

local macro85 = macro(100, "Pot Heal 85", function() if (hppercent() <= 85) then usewith(107, player) end end, macroParent)
local i85 = addIcon("85", { item = 107, text = "85%" }, macro85)
styleIconText(i85, "#000000")
bindCtrlDrag(i85, "icon_pot85", { x = HP_POT_X + (1 * POTION_STEP_X), y = HP_POT_Y })
registerManagedItem({
  id = "icon_pot85",
  label = "Pot HP 85% (107)",
  category = "ICON",
  widget = i85,
  defaultShow = true
})

local macroPerf50 = macro(100, "Pot Perfect 50", function() if (hppercent() <= 50) then usewith(11813, player) end end, macroParent)
local iPerf50 = addIcon("50", { item = 11813, text = "50%" }, macroPerf50)
styleIconText(iPerf50, "#000000")
bindCtrlDrag(iPerf50, "icon_potPerf50", { x = HP_POT_X + (2 * POTION_STEP_X), y = HP_POT_Y })
registerManagedItem({
  id = "icon_potPerf50",
  label = "Pot Perfect 50% (11813)",
  category = "ICON",
  widget = iPerf50,
  defaultShow = true
})

local macroMana50 = macro(100, "PotMana 50", function() if (manapercent() <= 50) then usewith(3027, player) end end, macroParent)
local iMana50 = addIcon("50_mana", { item = 3027, text = "50%" }, macroMana50)
styleIconText(iMana50, "#000000")
bindCtrlDrag(iMana50, "icon_potMana50", { x = CHAKRA_POT_X + (0 * POTION_STEP_X), y = CHAKRA_POT_Y })
registerManagedItem({
  id = "icon_potMana50",
  label = "Pot Chakra 50% (3027)",
  category = "ICON",
  widget = iMana50,
  defaultShow = true
})

local macroMana30 = macro(100, "PotMana Perfect 30", function() if (manapercent() <= 30) then usewith(11815, player) end end, macroParent)
local iMana30 = addIcon("30", { item = 11815, text = "30%" }, macroMana30)
styleIconText(iMana30, "#000000")
bindCtrlDrag(iMana30, "icon_potMana30", { x = CHAKRA_POT_X + (1 * POTION_STEP_X), y = CHAKRA_POT_Y })
registerManagedItem({
  id = "icon_potMana30",
  label = "Pot Chakra 30% (11815)",
  category = "ICON",
  widget = iMana30,
  defaultShow = true
})

-- ==========================================
-- 9. MODO BIJUU & PK TIME HUDs
-- ==========================================
local bijuuOutfits = { [158]=true, [161]=true, [303]=true, [269]=true, [162]=true, [301]=true, [302]=true, [268]=true, [531]=true }
local ACTIVE_TIME = 30
local TOTAL_TIME  = 180

storage.bijuuTimer = storage.bijuuTimer or { buff = 0, cd = 0, active = false }

local oldBijuuHud = root and root:recursiveGetChildById("bijuuHudWidget")
if oldBijuuHud then oldBijuuHud:destroy() end

local bijuuHud = setupUI([[
Label
  id: bijuuHudWidget
  padding: 2 4 2 4
  background-color: #00000080
  text-auto-resize: true
  font: verdana-11px-bold
  text-shadow: 1px 1px 1px #000000
  focusable: true
  phantom: false
  draggable: true
]], root)

applyTextOutline(bijuuHud, "#000000", 1)
bindCtrlDrag(bijuuHud, "bijuuHud", { x = 720, y = 250 })

registerManagedItem({
  id = "hud_bijuu_timer",
  label = "Modo Bijuu Timer",
  category = "HUD",
  widget = bijuuHud,
  defaultShow = true
})

macro(200, function()
  if not player then return end
  local o = player:getOutfit()
  if not o or not o.type then return end
  local nowTime = os.time()
  local isBijuu = bijuuOutfits[o.type] == true

  if not isBijuu and storage.bijuuTimer.active then storage.bijuuTimer.active = false end

  if isBijuu and not storage.bijuuTimer.active and nowTime >= storage.bijuuTimer.cd then
    storage.bijuuTimer.active = true
    storage.bijuuTimer.buff = nowTime + ACTIVE_TIME
    storage.bijuuTimer.cd   = nowTime + TOTAL_TIME
  end
end, macroParent)

macro(100, function()
  if not bijuuHud then return end
  local vis = shouldItemBeVisible("hud_bijuu_timer")
  if bijuuHud:isVisible() ~= vis then
    bijuuHud:setVisible(vis)
  end
  if not vis then return end

  local nowTime = os.time()
  if nowTime < storage.bijuuTimer.buff then
    bijuuHud:setColor('orange')
    bijuuHud:setText('MODO BIJUU: ' .. (storage.bijuuTimer.buff - nowTime) .. 's')
  elseif nowTime < storage.bijuuTimer.cd then
    bijuuHud:setColor('red')
    bijuuHud:setText('MODO BIJUU: ' .. (storage.bijuuTimer.cd - nowTime) .. 's')
  else
    bijuuHud:setColor('#00ff00')
    bijuuHud:setText('MODO BIJUU: OK')
  end
end, macroParent)

local timeTrack = {
  ["ntoultimate"] = 15,
  ["ntolost"] = 5,
  ["katon"] = 5,
  ["dbolost"] = 2,
  ["dragon ball rising"] = 5,
  ["dbo galaxy"] = 5,
  ["dbo infinity duel"] = 5
}

local pzTime = timeTrack[g_game.getWorldName():lower()] or 15
os = os or modules.os

local playerIdSafe = (player and player.getId) and player:getId() or 0
if type(storage.battleTracking) ~= "table" or storage.battleTracking[2] ~= playerIdSafe or (not os and storage.battleTracking[1] - now > pzTime * 60 * 1000) then
  storage.battleTracking = { 0, playerIdSafe, {} }
end

onTextMessage(function(mode, text)
  text = text:lower()
  if text:find("o assassinato de") or text:find("was not justified") or text:find("o assassinato do") then
    storage.battleTracking[1] = not os and now + (pzTime * 60 * 1000) or os.time() + (pzTime * 60)
    return
  end
  if not text:find("due to your") and not text:find("you deal") then return end
  local spectators = getSpecs or getSpectators
  for _, spec in ipairs(spectators()) do
    local specName = spec:getName():lower()
    if spec:isPlayer() and text:find(specName) then
      storage.battleTracking[3][specName] = { timeBattle = not os and now + 60000 or os.time() + 60, playerId = spec:getId() }
      break
    end
  end
end)

math.mod = math.mod or function(base, modulus) return base % modulus end

local function doFormatMin(v)
  v = v > 1000 and v / 1000 or v
  local mins = 0
  if v >= 60 then mins = string.format("%02.f", math.floor(v / 60)) end
  local seconds = string.format("%02.f", math.abs(math.floor(math.mod(v, 60))))
  return mins .. ":" .. seconds
end

local oldPkHud = root and root:recursiveGetChildById("pkTimeHudWidget")
if oldPkHud then oldPkHud:destroy() end

local pkTimeWidget = setupUI([[
Label
  id: pkTimeHudWidget
  padding: 2 4 2 4
  background-color: #00000080
  text-auto-resize: true
  font: verdana-11px-bold
  text-shadow: 1px 1px 1px #000000
  focusable: true
  phantom: false
  draggable: true
]], root)

applyTextOutline(pkTimeWidget, "#000000", 1)
bindCtrlDrag(pkTimeWidget, "pkTimeWidget", { x = 50, y = 90 })

registerManagedItem({
  id = "hud_pk_time",
  label = "PK Time HUD",
  category = "HUD",
  widget = pkTimeWidget,
  defaultShow = true
})

if g_game.getWorldName() == "Katon" then
  function getSpecs()
    local specs = {}
    for _, tile in pairs(g_map.getTiles(posz())) do
      local creatures = tile:getCreatures()
      if (#creatures > 0) then
        for i = 1, #creatures do table.insert(specs, creatures[i]) end
      end
    end
    return specs
  end
  function getPlayerByName(name)
    name = name:lower():trim()
    for _, spec in ipairs(getSpecs()) do
      if spec:getName():lower() == name then return spec end
    end
  end
end

pkTimeMacro = macro(250, function()
  if not pkTimeWidget then return end
  local vis = shouldItemBeVisible("hud_pk_time")
  if pkTimeWidget:isVisible() ~= vis then
    pkTimeWidget:setVisible(vis)
  end
  if not vis then return end

  local time = os and os.time() or now
  if isInPz() then storage.battleTracking[1] = 0 end
  for specName, value in pairs(storage.battleTracking[3]) do
    if (os and value.timeBattle >= time) or (not os and value.timeBattle >= time and value.timeBattle - 60000 <= time) then
      local playerSearch = getPlayerByName(specName, true)
      if playerSearch then
        if playerSearch:getId() == value.playerId then
          if playerSearch:getHealthPercent() == 0 then
            storage.battleTracking[1] = not os and time + (pzTime * 60 * 1000) or time + (pzTime * 60)
            storage.battleTracking[3][specName] = nil
          end
        else storage.battleTracking[3][specName] = nil end
      end
    else storage.battleTracking[3][specName] = nil end
  end
  if storage.battleTracking[1] < time then
    pkTimeWidget:setText("PK Time is: 00:00")
    pkTimeWidget:setColor("#00ff00")
  else
    pkTimeWidget:setText("PK Time is: " .. doFormatMin(storage.battleTracking[1] - time))
    pkTimeWidget:setColor("#ff0000")
  end
end, macroParent)

-- ==========================================
-- 10. PAINEL DE CONTROLE (COR PADRAO MARROM DO BOT)
-- ==========================================
local oldHideIcon = root and root:recursiveGetChildById("HideIcons")
if oldHideIcon then oldHideIcon:destroy() end

local oldHudWin = root and root:recursiveGetChildById("loboSimpleHudWindow")
if oldHudWin then oldHudWin:destroy() end

local hudWindow = root and setupUI([[
Panel
  id: loboSimpleHudWindow
  size: 310 340
  visible: false
  background-color: #2b2118
  border-width: 1
  border-color: #5c4632
  padding: 6
  focusable: true
  phantom: false
  draggable: true

  Label
    id: windowTitleLabel
    text: LoboScripts - HUD & Icones
    anchors.top: parent.top
    anchors.horizontalCenter: parent.horizontalCenter
    color: #ffffff
    font: verdana-11px-bold
    phantom: true

  Label
    id: topCreditLabel
    text: Created by LoboLupus
    anchors.top: windowTitleLabel.bottom
    anchors.horizontalCenter: parent.horizontalCenter
    margin-top: 1
    color: #ff66cc
    font: small-9px
    phantom: true

  ScrollablePanel
    id: itemsScrollPanel
    anchors.top: topCreditLabel.bottom
    anchors.left: parent.left
    anchors.right: itemsScrollBar.left
    anchors.bottom: footerBar.top
    margin-top: 6
    margin-right: 4
    margin-bottom: 6
    padding: 2
    background-color: #221a13
    border-width: 1
    border-color: #4a3828
    phantom: true
    layout:
      type: verticalBox
      spacing: 2
    vertical-scrollbar: itemsScrollBar

  VerticalScrollBar
    id: itemsScrollBar
    anchors.top: itemsScrollPanel.top
    anchors.bottom: itemsScrollPanel.bottom
    anchors.right: parent.right
    step: 20

  Panel
    id: footerBar
    height: 24
    anchors.bottom: parent.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    phantom: true

    Button
      id: showAllBtn
      text: Mostrar Todos
      anchors.top: parent.top
      anchors.left: parent.left
      width: 96
      height: 22
      font: small-9px
      background-color: #3a2c20
      border-width: 1
      border-color: #6b523b
      color: #66ff99

    Button
      id: hideAllBtn
      text: Ocultar Todos
      anchors.top: parent.top
      anchors.horizontalCenter: parent.horizontalCenter
      width: 96
      height: 22
      font: small-9px
      background-color: #3a2c20
      border-width: 1
      border-color: #cc9933
      color: #ffcc66

    Button
      id: closeBtn
      text: Fechar
      anchors.top: parent.top
      anchors.right: parent.right
      width: 96
      height: 22
      font: small-9px
      background-color: #3a2c20
      border-width: 1
      border-color: #cc3333
      color: #ff7777
]], root) or nil

if hudWindow then
  hudWindow:breakAnchors()
  local startPos = storage.hudPanelPos or { x = 320, y = 120 }
  hudWindow:setPosition(startPos)

  hudWindow.onDragEnter = function(w, mousePos)
    w:breakAnchors()
    w.movingReference = { x = mousePos.x - w:getX(), y = mousePos.y - w:getY() }
    return true
  end

  hudWindow.onDragMove = function(w, mousePos)
    if not w.movingReference then return false end
    local parentWidget = w:getParent()
    if not parentWidget then return false end
    local parentRect = parentWidget:getRect()

    local x = math.min(
      math.max(parentRect.x, mousePos.x - w.movingReference.x),
      parentRect.x + parentRect.width - w:getWidth()
    )
    local y = math.min(
      math.max(parentRect.y, mousePos.y - w.movingReference.y),
      parentRect.y + parentRect.height - w:getHeight()
    )

    local pos = { x = x, y = y }
    w:setPosition(pos)
    storage.hudPanelPos = pos
    return true
  end

  hudWindow.onDragLeave = function(w)
    w.movingReference = nil
    saveGlobalHud()
    return true
  end
end

local function refreshSimpleHudList()
  if not hudWindow then return end
  local itemsPanel = safeGetChild(hudWindow, "itemsScrollPanel")
  if not itemsPanel then return end

  itemsPanel:destroyChildren()

  local switchWidth = math.max(120, itemsPanel:getWidth() - 6)

  for _, item in ipairs(managedItems) do
    local cfg = item.cfg
    local row = g_ui.createWidget("Panel", itemsPanel)
    if row then
      row:setHeight(18)
      row:setBackgroundColor("#33261b")
      row:setBorderWidth(1)
      row:setBorderColor("#523e2c")
      row:setPhantom(true)

      local showSwitch = g_ui.createWidget("BotSwitch", row)
      showSwitch:setId("switch_" .. item.id)
      showSwitch:setWidth(switchWidth)
      showSwitch:setHeight(14)
      showSwitch:addAnchor(AnchorLeft, "parent", AnchorLeft)
      showSwitch:addAnchor(AnchorRight, "parent", AnchorRight)
      showSwitch:addAnchor(AnchorVerticalCenter, "parent", AnchorVerticalCenter)
      showSwitch:setMarginLeft(2)
      showSwitch:setMarginRight(2)
      showSwitch:setFont("small-9px")
      showSwitch:setText(item.label)
      showSwitch:setOn(cfg.showOnScreen == true)
      showSwitch.onClick = function(w)
        cfg.showOnScreen = not cfg.showOnScreen
        w:setOn(cfg.showOnScreen)
        syncAllManagedVisibility()
        saveGlobalHud()
      end
    end
  end
end

if hudWindow then
  local showAllBtn = safeGetChild(hudWindow, "showAllBtn")
  local hideAllBtn = safeGetChild(hudWindow, "hideAllBtn")
  local closeBtn = safeGetChild(hudWindow, "closeBtn")

  if showAllBtn then
    showAllBtn.onClick = function()
      for _, item in ipairs(managedItems) do
        item.cfg.showOnScreen = true
      end
      syncAllManagedVisibility()
      saveGlobalHud()
      refreshSimpleHudList()
    end
  end

  if hideAllBtn then
    hideAllBtn.onClick = function()
      for _, item in ipairs(managedItems) do
        item.cfg.showOnScreen = false
      end
      syncAllManagedVisibility()
      saveGlobalHud()
      refreshSimpleHudList()
    end
  end

  if closeBtn then
    closeBtn.onClick = function()
      hudWindow:hide()
    end
  end
end

-- ==========================================
-- 11. BOTAO "HUD" ROSA PADRAO COMBO/PAINEL NA ABA MAIN
-- ==========================================
local oldHudBtnPanel = parent and safeGetChild(parent, "hudMainBtnPanel") or nil
if oldHudBtnPanel then oldHudBtnPanel:destroy() end

local hudMainPanel = setupUI([[
Panel
  id: hudMainBtnPanel
  height: 22
  margin-top: 2
  margin-bottom: 2

  Button
    id: hudOpenBtn
    text: HUD
    image-source: none
    color: #ff66cc
    background-color: #331426
    border-width: 1
    border-color: #ff66cc
    font: verdana-11px-rounded
    anchors.top: parent.top
    anchors.horizontalCenter: parent.horizontalCenter
    width: 115
    height: 20
]], parent)

if hudMainPanel and hudMainPanel.hudOpenBtn then
  hudMainPanel.hudOpenBtn:setImageSource("")
  hudMainPanel.hudOpenBtn:setBackgroundColor("#331426")
  hudMainPanel.hudOpenBtn:setBorderWidth(1)
  hudMainPanel.hudOpenBtn:setBorderColor("#ff66cc")
  hudMainPanel.hudOpenBtn:setColor("#ff66cc")
  hudMainPanel.hudOpenBtn:setFont("verdana-11px-rounded")
  hudMainPanel.hudOpenBtn:setText("HUD")

  hudMainPanel.hudOpenBtn.onClick = function()
    if not hudWindow then return end
    if hudWindow:isVisible() then
      hudWindow:hide()
    else
      refreshSimpleHudList()
      hudWindow:show()
      hudWindow:raise()
      hudWindow:focus()
    end
  end
end

schedule(100, function()
  syncAllManagedVisibility()
end)