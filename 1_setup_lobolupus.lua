-- ==========================================
-- LOBOSCRIPTS 3.0 - SETUP UNIFICADO (Main)
-- Alarme | Jutsu Especial | Sense
-- ==========================================
setDefaultTab("Main")

local sep = UI.Separator()
sep:setHeight(1)
sep:setOpacity(0.05)

local lblSetupHeader = addLabel("SETUP", "SETUP")
lblSetupHeader:setColor("orange")

local rootWidget = g_ui.getRootWidget()

-- ==========================================
-- 1. ALARME
-- ==========================================
local panelName = "alarms"
local uiAlarms = setupUI([[
Panel
  height: 17
  margin-top: 2

  BotSwitch
    id: title
    anchors.top: parent.top
    anchors.left: parent.left
    text-align: center
    width: 130
    height: 17
    !text: tr('Alarme')

  Button
    id: alerts
    anchors.top: prev.top
    anchors.left: prev.right
    anchors.right: parent.right
    margin-left: 3
    height: 17
    text: Setup
]], parent)

if uiAlarms then
  uiAlarms:setId(panelName)

  if not storage[panelName] then
    storage[panelName] = {
      enabled = false,
      privateMessage = false,
      playerpk = false,
      creatureDetected = false,
      playerAttack = false,
    }
  end

  local alarmConfig = storage[panelName]

  uiAlarms.title:setOn(alarmConfig.enabled)
  uiAlarms.title.onClick = function(widget)
    alarmConfig.enabled = not alarmConfig.enabled
    widget:setOn(alarmConfig.enabled)
  end

  if rootWidget then
    alarmsWindow = UI.createWindow('AlarmsWindow', rootWidget)
    alarmsWindow:hide()

    if alarmsWindow.closeButton then
      alarmsWindow.closeButton:setColor("#ff5555")
      alarmsWindow.closeButton.onClick = function(widget)
        alarmsWindow:hide()
      end
    end

    if alarmsWindow.playerpk then
      alarmsWindow.playerpk:setOn(alarmConfig.playerpk)
      alarmsWindow.playerpk.onClick = function(widget)
        alarmConfig.playerpk = not alarmConfig.playerpk
        widget:setOn(alarmConfig.playerpk)
      end
    end

    if alarmsWindow.creatureDetected then
      alarmsWindow.creatureDetected:setOn(alarmConfig.creatureDetected)
      alarmsWindow.creatureDetected.onClick = function(widget)
        alarmConfig.creatureDetected = not alarmConfig.creatureDetected
        widget:setOn(alarmConfig.creatureDetected)
      end
    end

    if alarmsWindow.privateMessage then
      alarmsWindow.privateMessage:setOn(alarmConfig.privateMessage)
      alarmsWindow.privateMessage.onClick = function(widget)
        alarmConfig.privateMessage = not alarmConfig.privateMessage
        widget:setOn(alarmConfig.privateMessage)
      end
    end

    if alarmsWindow.playerAttack then
      alarmsWindow.playerAttack:setOn(alarmConfig.playerAttack)
      alarmsWindow.playerAttack.onClick = function(widget)
        alarmConfig.playerAttack = not alarmConfig.playerAttack
        widget:setOn(alarmConfig.playerAttack)
      end
    end

    onTalk(function(name, level, mode, text, channelId, pos)
      if alarmConfig.enabled and alarmConfig.privateMessage and mode == 4 then
        playSound("/sounds/Private_Message.ogg")
        g_window.setTitle("PM de: " .. name)
      end
    end)

    onTextMessage(function(mode, text)
      if not alarmConfig.enabled or not alarmConfig.playerAttack then return end

      local textLower = text:lower()
      if textLower:find("you lose") or textLower:find("hit you") or textLower:find("due to an attack") then
        local specs = getSpectators()
        local localPlayer = g_game.getLocalPlayer()

        for _, spec in ipairs(specs) do
          if spec:isPlayer() and spec ~= localPlayer then
            if textLower:find(spec:getName():lower()) then
              playSound("/sounds/Player_Attack.ogg")
              break
            end
          end
        end
      end
    end)

    macro(100, function()
      if not alarmConfig.enabled then return end
      local specs = getSpectators()
      local localPlayer = g_game.getLocalPlayer()

      if alarmConfig.playerpk then
        for _, spec in ipairs(specs) do
          if spec:isPlayer() and spec ~= localPlayer and spec:getSkull() ~= skull() then
            local pos = spec:getPosition()
            if math.max(math.abs(posx() - pos.x), math.abs(posy() - pos.y)) <= 8 then
              playSound("/sounds/alarm.ogg")
              delay(1500)
              return
            end
          end
        end
      end

      if alarmConfig.creatureDetected then
        for _, spec in ipairs(specs) do
          if not spec:isPlayer() then
            local pos = spec:getPosition()
            if math.max(math.abs(posx() - pos.x), math.abs(posy() - pos.y)) <= 8 then
              playSound("/sounds/Creature_Detected.ogg")
              delay(1500)
              return
            end
          end
        end
      end
    end)
  end

  uiAlarms.alerts.onClick = function(widget)
    if alarmsWindow then
      alarmsWindow:show()
      alarmsWindow:raise()
      alarmsWindow:focus()
    end
  end
end

-- ==========================================
-- 2. JUTSU ESPECIAL
-- ==========================================
if type(storage.autoSpecial_v2) ~= "table" then
  storage.autoSpecial_v2 = {}
end

local configSpecial = storage.autoSpecial_v2

if type(configSpecial.spell) ~= "string" then configSpecial.spell = "Nome do jutsu" end
if type(configSpecial.delay) ~= "number" or configSpecial.delay < 100 then configSpecial.delay = 2500 end
if configSpecial.targetMode ~= "mob" and configSpecial.targetMode ~= "player" and configSpecial.targetMode ~= "both" then
  configSpecial.targetMode = "both"
end
if type(configSpecial.nextTry) ~= "number" then configSpecial.nextTry = 0 end

local boxSpecial = setupUI([[
Panel
  height: 17
  margin-top: 2

  UIWidget
    id: macroContainer
    anchors.top: parent.top
    anchors.left: parent.left
    width: 130
    height: 17

  Button
    id: setupBtn
    text: Setup
    anchors.top: parent.top
    anchors.left: macroContainer.right
    anchors.right: parent.right
    margin-left: 3
    height: 17
]], parent)

if boxSpecial then
  local function isTargetValidByMode(target, mode)
    if not target then return false end
    local isPlr = target:isPlayer()
    if mode == "player" then
      return isPlr
    elseif mode == "mob" then
      return not isPlr
    end
    return true
  end

  macro(100, "Jutsu Especial", function()
    if not configSpecial.spell or configSpecial.spell == "" or configSpecial.spell == "Nome do jutsu" then return end
    if not g_game.isAttacking() then return end
    local target = g_game.getAttackingCreature()
    if not isTargetValidByMode(target, configSpecial.targetMode) then return end

    if now >= configSpecial.nextTry then
      say(configSpecial.spell)
      configSpecial.nextTry = now + (configSpecial.delay or 2500)
    end
  end, boxSpecial.macroContainer)

  if boxSpecial.macroContainer:getChildCount() > 0 then
    local btn = boxSpecial.macroContainer:getChildByIndex(1)
    if btn then
      btn:fill("parent")
    end
  end

  local popupUI = setupUI([[
MainWindow
  text: Configurar Jutsu Especial
  size: 270 268
  visible: false

  Panel
    id: topCreditBar
    height: 18
    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.right
    background-color: #1c1c1c
    border-width: 1
    border-color: #3a3a3a

    Label
      text: Created by LoboLupus
      anchors.centerIn: parent
      color: #00ff88
      font: verdana-11px-rounded

  Label
    text: Nome do Jutsu / Buff:
    anchors.top: topCreditBar.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 6

  TextEdit
    id: spellEdit
    anchors.top: prev.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 4

  Label
    text: Delay / Cooldown (ms):
    anchors.top: prev.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 8

  TextEdit
    id: delayEdit
    anchors.top: prev.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 4

  Label
    text: Alvo ao Atacar:
    anchors.top: prev.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 8

  Button
    id: modeMob
    text: Mob
    anchors.top: prev.bottom
    anchors.left: parent.left
    width: 78
    height: 20
    margin-top: 4

  Button
    id: modePlayer
    text: Player
    anchors.top: modeMob.top
    anchors.left: modeMob.right
    width: 78
    height: 20
    margin-left: 5

  Button
    id: modeBoth
    text: Ambos
    anchors.top: modeMob.top
    anchors.left: modePlayer.right
    anchors.right: parent.right
    height: 20
    margin-left: 5

  Button
    id: saveBtn
    text: Salvar
    anchors.bottom: parent.bottom
    anchors.left: parent.left
    width: 112
    height: 22

  Button
    id: closeBtn
    text: Fechar
    anchors.bottom: parent.bottom
    anchors.left: saveBtn.right
    anchors.right: parent.right
    margin-left: 6
    height: 22
]], rootWidget)

  if popupUI then
    local spellInput = popupUI:getChildById("spellEdit")
    local delayInput = popupUI:getChildById("delayEdit")
    local modeMobBtn = popupUI:getChildById("modeMob")
    local modePlayerBtn = popupUI:getChildById("modePlayer")
    local modeBothBtn = popupUI:getChildById("modeBoth")
    local saveBtn = popupUI:getChildById("saveBtn")
    local closeBtn = popupUI:getChildById("closeBtn")

    local function updateModeButtons()
      local modes = {
        { btn = modeMobBtn, key = "mob" },
        { btn = modePlayerBtn, key = "player" },
        { btn = modeBothBtn, key = "both" }
      }
      for _, item in ipairs(modes) do
        local active = (configSpecial.targetMode == item.key)
        item.btn:setColor(active and "#00ff88" or "#cccccc")
        item.btn:setBackgroundColor(active and "#1b3a28" or "#222222")
        item.btn:setBorderWidth(1)
        item.btn:setBorderColor(active and "#00ff88" or "#555555")
      end
    end

    spellInput:setText(configSpecial.spell or "")
    delayInput:setText(tostring(configSpecial.delay or 2500))
    updateModeButtons()

    if saveBtn then
      saveBtn:setColor("#00ff88")
      saveBtn.onClick = function()
        local spellText = spellInput:getText():trim()
        configSpecial.spell = (spellText ~= "") and spellText or "Nome do jutsu"

        local num = tonumber(delayInput:getText():trim())
        if num and num >= 100 then
          configSpecial.delay = num
          configSpecial.nextTry = 0
        end

        info("Jutsu Especial salvo!")
      end
    end

    if closeBtn then
      closeBtn:setColor("#ff5555")
      closeBtn.onClick = function()
        popupUI:hide()
      end
    end

    modeMobBtn.onClick = function()
      configSpecial.targetMode = "mob"
      updateModeButtons()
    end

    modePlayerBtn.onClick = function()
      configSpecial.targetMode = "player"
      updateModeButtons()
    end

    modeBothBtn.onClick = function()
      configSpecial.targetMode = "both"
      updateModeButtons()
    end

    boxSpecial.setupBtn.onClick = function()
      popupUI:setVisible(not popupUI:isVisible())
    end

    spellInput.onTextChange = function(_, text)
      configSpecial.spell = text:trim()
    end

    delayInput.onTextChange = function(_, text)
      local num = tonumber(text:trim())
      if num and num >= 100 then
        configSpecial.delay = num
        configSpecial.nextTry = 0
      end
    end
  end
end

-- ==========================================
-- 3. SENSE / RASTREADOR COMPACTO + SETUP (PNG CUSTOMIZADO / MIRA TELEGUIADA)
-- ==========================================
local ARROW_ITEM_ID = 3570

if not storage["exiva/senseAdvanced"] then
  storage["exiva/senseAdvanced"] = {
    Spell = "Sense",
    Hotkey = "V",
    Target = nil,
    History = {}
  }
end

local senseConfig = storage["exiva/senseAdvanced"]
if type(senseConfig.History) ~= "table" then
  senseConfig.History = {}
end

local function findBotAsset(fileName)
  local cfgName = nil
  pcall(function()
    if modules and modules.game_bot and modules.game_bot.contentsPanel and modules.game_bot.contentsPanel.config then
      local opt = modules.game_bot.contentsPanel.config:getCurrentOption()
      if opt and opt.text and opt.text ~= "" then
        cfgName = opt.text
      end
    end
  end)

  local candidates = {}
  if cfgName then
    table.insert(candidates, "/bot/" .. cfgName .. "/wallpaper/" .. fileName)
    table.insert(candidates, cfgName .. "/wallpaper/" .. fileName)
  end

  local info = debug and debug.getinfo and debug.getinfo(1, "S")
  if info and info.source then
    local src = info.source:gsub("^@", ""):gsub("\\", "/")
    local botDir = src:match("(.*/bot/[^/]+)/")
    if botDir then
      table.insert(candidates, botDir .. "/wallpaper/" .. fileName)
    end
  end

  table.insert(candidates, "wallpaper/" .. fileName)
  table.insert(candidates, "/wallpaper/" .. fileName)

  for _, path in ipairs(candidates) do
    if g_resources and g_resources.fileExists and g_resources.fileExists(path) then
      return path
    end
  end
  return nil
end

local function loadSenseSprites()
  local frames = {}
  for i = 1, 8 do
    local framePath = findBotAsset("lobo_" .. i .. ".png")
    if framePath then
      table.insert(frames, framePath)
    else
      break
    end
  end
  if #frames > 0 then
    return frames
  end

  local singlePath = findBotAsset("seta_lobo.png") or findBotAsset("seta_lobo.png.png")
  if singlePath then
    return { singlePath }
  end

  return nil
end

local customSenseFrames = loadSenseSprites()

local lastSentSenseTime = 0
local lastSentSenseTarget = nil

local function recordSenseHistory(playerName)
  if type(playerName) ~= "string" then return end
  local cleanName = playerName:trim()
  if cleanName == "" then return end

  for i = #senseConfig.History, 1, -1 do
    if senseConfig.History[i]:lower() == cleanName:lower() then
      table.remove(senseConfig.History, i)
    end
  end

  table.insert(senseConfig.History, 1, cleanName)
  while #senseConfig.History > 25 do
    table.remove(senseConfig.History)
  end
end

local function isSenseActiveForHistory()
  if autoSenseMacro and type(autoSenseMacro.isOn) == "function" and autoSenseMacro.isOn() then
    return true
  end
  if lastSentSenseTime > 0 and (now - lastSentSenseTime) <= 4000 then
    return true
  end
  return false
end

local function castSenseSpell(playerName, shouldRecord)
  if type(playerName) ~= "string" then return end
  local cleanName = playerName:trim()
  if cleanName == "" then return end

  senseConfig.Target = cleanName
  lastSentSenseTime = now
  lastSentSenseTarget = cleanName

  if shouldRecord then
    recordSenseHistory(cleanName)
  end

  say(senseConfig.Spell .. ' "' .. cleanName .. '"')
end

local senseTooltip = "Auto-Sense (Atalho: Shift+C)\n- Fale xNick no chat para travar e dar Sense.\n- Fale x0 no chat para zerar o alvo e esconder a mira.\n- Atacar um player salva o alvo atual (registra no historico ao usar Sense).\n- Clique em Setup para configurar tecla, colar nick e gerenciar historico (S / X)."

local boxSense = setupUI([[
Panel
  height: 17
  margin-top: 2

  UIWidget
    id: macroContainer
    anchors.top: parent.top
    anchors.left: parent.left
    width: 130
    height: 17

  Button
    id: setupBtn
    text: Setup
    anchors.top: parent.top
    anchors.left: macroContainer.right
    anchors.right: parent.right
    margin-left: 3
    height: 17
]], parent)

autoSenseMacro = macro(2000, "Sense", "Shift+C", function()
  if not autoSenseMacro.isOn() then return end
  if not senseConfig.Target or senseConfig.Target == "" then
    return
  end

  local locatePlayer = getPlayerByName(senseConfig.Target)
  local sameFloor = locatePlayer and locatePlayer:getPosition().z == player:getPosition().z
  local nearby = sameFloor and getDistanceBetween(pos(), locatePlayer:getPosition()) <= 8

  if not nearby then
    castSenseSpell(senseConfig.Target, true)
    delay(2500)
  end
end, boxSense and boxSense.macroContainer or parent)

if boxSense and boxSense.macroContainer and boxSense.macroContainer:getChildCount() > 0 then
  local btn = boxSense.macroContainer:getChildByIndex(1)
  if btn then
    btn:fill("parent")
    btn:setTooltip(senseTooltip)
  end
end

local mapParent = (modules.game_interface and modules.game_interface.getMapPanel and modules.game_interface.getMapPanel()) or rootWidget
local widgetArrow = nil

if customSenseFrames and #customSenseFrames > 0 then
  widgetArrow = setupUI([[
UIWidget
  size: 100 120
  anchors.centerIn: parent
  visible: false
  phantom: true
]], mapParent)
  if widgetArrow then
    widgetArrow:setImageSource(customSenseFrames[1])
  end
else
  widgetArrow = setupUI([[
UIItem
  size: 64 64
  anchors.centerIn: parent
  visible: false
  virtual: true
]], mapParent)
  if widgetArrow then
    widgetArrow:setItemId(ARROW_ITEM_ID)
    pcall(function() if widgetArrow.setColor then widgetArrow:setColor("#00fbff") end end)
  end
end

local BASE_ROTATION_OFFSET = 0

local directionsConfig = {
  west           = { dx = -1, dy =  0, rotation = 270 },
  east           = { dx =  1, dy =  0, rotation = 90 },
  north          = { dx =  0, dy = -1, rotation = 0 },
  south          = { dx =  0, dy =  1, rotation = 180 },
  ["north-west"] = { dx = -0.707, dy = -0.707, rotation = 315 },
  ["north-east"] = { dx =  0.707, dy = -0.707, rotation = 45 },
  ["south-west"] = { dx = -0.707, dy =  0.707, rotation = 225 },
  ["south-east"] = { dx =  0.707, dy =  0.707, rotation = 135 }
}

local animEvent = nil

local function getExactScreenTargetVector(targetName)
  if not targetName or targetName == "" then return nil end
  local targetCreature = getPlayerByName(targetName)
  if not targetCreature then return nil end

  local myPos = pos()
  local tPos = targetCreature:getPosition()
  if not myPos or not tPos or myPos.z ~= tPos.z then return nil end

  local diffX = tPos.x - myPos.x
  local diffY = tPos.y - myPos.y

  if math.abs(diffX) > 10 or math.abs(diffY) > 8 then
    return nil
  end

  if diffX == 0 and diffY == 0 then
    return { dx = 0, dy = -1, rotation = 0, maxDist = 250 }
  end

  local distSqm = math.sqrt(diffX * diffX + diffY * diffY)
  local normDx = diffX / distSqm
  local normDy = diffY / distSqm
  local angleDeg = (math.deg(math.atan2(normDx, -normDy)) + 360) % 360

  return {
    dx = normDx,
    dy = normDy,
    rotation = angleDeg,
    maxDist = 850
  }
end

local function launchSingleProjectile(dirData, onComplete)
  if not widgetArrow then return end
  local currentDist = 20
  local maxDist = dirData.maxDist or 850
  local speed = 24
  local stepCounter = 0

  customSenseFrames = loadSenseSprites() or customSenseFrames

  widgetArrow:setRotation((dirData.rotation + BASE_ROTATION_OFFSET) % 360)
  if customSenseFrames and #customSenseFrames > 0 and widgetArrow.setImageSource then
    widgetArrow:setImageSource(customSenseFrames[1])
  end
  widgetArrow:setVisible(true)

  local function animateStep()
    currentDist = currentDist + speed
    stepCounter = stepCounter + 1

    if customSenseFrames and #customSenseFrames > 1 and widgetArrow.setImageSource then
      local frameIdx = (math.floor(stepCounter / 3) % #customSenseFrames) + 1
      widgetArrow:setImageSource(customSenseFrames[frameIdx])
    end

    local marginLeft = math.floor(dirData.dx * currentDist)
    local marginTop  = math.floor(dirData.dy * currentDist)

    widgetArrow:setMarginLeft(marginLeft)
    widgetArrow:setMarginTop(marginTop)

    if currentDist < maxDist then
      animEvent = schedule(15, animateStep)
    else
      widgetArrow:setVisible(false)
      if onComplete then onComplete() end
    end
  end

  animateStep()
end

local function showArrow(direction, targetName)
  local dirData = getExactScreenTargetVector(targetName or senseConfig.Target)
    or directionsConfig[direction]

  if not dirData or not widgetArrow then return end

  if animEvent then
    removeEvent(animEvent)
    animEvent = nil
  end

  local totalProjectiles = (customSenseFrames and #customSenseFrames > 1) and 1 or 4
  local currentCount = 0

  local function throwNext()
    if currentCount < totalProjectiles then
      currentCount = currentCount + 1
      launchSingleProjectile(dirData, function()
        animEvent = schedule(40, throwNext)
      end)
    else
      animEvent = nil
    end
  end

  throwNext()
end

local refreshSenseSetupUI = nil
local lastHistoryClickTime = 0

local function triggerSenseOnName(playerName, fromHistory)
  if type(playerName) ~= "string" then return end
  local cleanName = playerName:trim()
  if cleanName == "" then return end

  castSenseSpell(cleanName, not fromHistory)

  if type(refreshSenseSetupUI) == "function" then
    schedule(25, function()
      if type(refreshSenseSetupUI) == "function" then
        refreshSenseSetupUI()
      end
    end)
  end
end

local setupWindow = setupUI([[
MainWindow
  text: Sense Setup & History
  size: 310 385
  visible: false

  Panel
    id: topCreditBar
    height: 18
    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.right
    background-color: #1c1c1c
    border-width: 1
    border-color: #3a3a3a

    Label
      text: Created by LoboLupus
      anchors.centerIn: parent
      color: #00ff88
      font: verdana-11px-rounded

  Label
    text: Nick do Jogador (ou fale xNick / x0):
    anchors.top: topCreditBar.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 6

  TextEdit
    id: pasteNickEdit
    anchors.top: prev.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 4

  Button
    id: pasteBtn
    text: Colar Nick
    anchors.top: prev.bottom
    anchors.left: parent.left
    width: 138
    height: 20
    margin-top: 5

  Button
    id: senseNowBtn
    text: Salvar e Dar Sense
    anchors.top: pasteBtn.top
    anchors.left: pasteBtn.right
    anchors.right: parent.right
    height: 20
    margin-left: 5

  Label
    id: hotkeyLabel
    text: Tecla ultimo sense:
    anchors.top: pasteBtn.bottom
    anchors.left: parent.left
    margin-top: 10
    color: #ffcc00

  TextEdit
    id: hotkeyEdit
    anchors.top: hotkeyLabel.top
    anchors.left: hotkeyLabel.right
    anchors.right: parent.right
    margin-top: -3
    margin-left: 8

  Label
    text: Historico (S = Sense/Ligar | X = Remover):
    anchors.top: hotkeyEdit.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 10
    color: #00ff88

  TextList
    id: historyList
    anchors.top: prev.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.bottom: clearHistBtn.top
    margin-top: 4
    margin-bottom: 6
    padding: 2
    background-color: #161616
    border-width: 1
    border-color: #333333

  Button
    id: clearHistBtn
    text: Limpar Historico
    anchors.bottom: closeSetupBtn.top
    anchors.left: parent.left
    anchors.right: parent.right
    height: 20
    margin-bottom: 5

  Button
    id: closeSetupBtn
    text: Fechar
    anchors.bottom: parent.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    height: 20
]], rootWidget)

local function clearSenseTarget()
  senseConfig.Target = nil
  lastSentSenseTarget = nil
  lastSentSenseTime = 0

  if animEvent then
    removeEvent(animEvent)
    animEvent = nil
  end
  if widgetArrow then
    widgetArrow:setVisible(false)
  end
  if setupWindow then
    local edit = setupWindow:getChildById("pasteNickEdit")
    if edit then edit:setText("") end
  end
  if type(refreshSenseSetupUI) == "function" then
    refreshSenseSetupUI()
  end
end

if setupWindow then
  local pasteNickEdit = setupWindow:getChildById("pasteNickEdit")
  local pasteBtn = setupWindow:getChildById("pasteBtn")
  local senseNowBtn = setupWindow:getChildById("senseNowBtn")
  local hotkeyEdit = setupWindow:getChildById("hotkeyEdit")
  local historyList = setupWindow:getChildById("historyList")
  local clearHistBtn = setupWindow:getChildById("clearHistBtn")
  local closeSetupBtn = setupWindow:getChildById("closeSetupBtn")

  local function onSelectHistoryNick(nick)
    if now - lastHistoryClickTime < 150 then return end
    lastHistoryClickTime = now
    senseConfig.Target = nick
    if pasteNickEdit then
      pasteNickEdit:setText(nick)
    end
    if autoSenseMacro and type(autoSenseMacro.setOn) == "function" and not autoSenseMacro.isOn() then
      autoSenseMacro.setOn(true)
    end
    triggerSenseOnName(nick, true)
  end

  local function removeHistoryNick(nick)
    for i = #senseConfig.History, 1, -1 do
      if senseConfig.History[i]:lower() == nick:lower() then
        table.remove(senseConfig.History, i)
      end
    end
    if senseConfig.Target and senseConfig.Target:lower() == nick:lower() then
      senseConfig.Target = nil
    end
    refreshSenseSetupUI()
  end

  refreshSenseSetupUI = function()
    if pasteNickEdit and not pasteNickEdit:isFocused() then
      pasteNickEdit:setText(senseConfig.Target or "")
    end
    if hotkeyEdit and not hotkeyEdit:isFocused() then
      hotkeyEdit:setText(senseConfig.Hotkey or "V")
    end
    if not historyList then return end
    historyList:destroyChildren()

    for idx, nick in ipairs(senseConfig.History) do
      local row = setupUI([[
Panel
  height: 20
  margin-bottom: 2

  Button
    id: senseBtn
    anchors.left: parent.left
    anchors.top: parent.top
    anchors.bottom: parent.bottom
    width: 22
    text: S
    color: #00ff88
    tooltip: Ligar Sense e rastrear este nick

  Button
    id: delBtn
    anchors.right: parent.right
    anchors.top: parent.top
    anchors.bottom: parent.bottom
    width: 22
    text: X
    color: #ff5555
    tooltip: Remover apenas este nick

  Button
    id: nickBtn
    anchors.left: senseBtn.right
    anchors.right: delBtn.left
    anchors.top: parent.top
    anchors.bottom: parent.bottom
    margin-left: 2
    margin-right: 2
]], historyList)

      if row then
        local isCurrent = (senseConfig.Target and senseConfig.Target:lower() == nick:lower())
        row.nickBtn:setText(string.format("%d. %s", idx, nick))
        row.nickBtn:setColor(isCurrent and "#00ff88" or "#eeeeee")
        row.nickBtn:setTooltip("Selecionar e dar Sense em " .. nick)

        row.nickBtn.onClick = function()
          onSelectHistoryNick(nick)
        end
        row.senseBtn.onClick = function()
          onSelectHistoryNick(nick)
        end
        row.delBtn.onClick = function()
          removeHistoryNick(nick)
        end
      end
    end
  end

  if pasteNickEdit then
    pasteNickEdit:setText(senseConfig.Target or "")
    pasteNickEdit:setTooltip("Digite ou cole o nick do jogador (tambem aceita xNick ou x0 no chat, ou atacar um player)")
    pasteNickEdit.onTextChange = function(_, text)
      local val = text:trim()
      senseConfig.Target = (val ~= "") and val or nil
    end
  end

  if hotkeyEdit then
    hotkeyEdit:setText(senseConfig.Hotkey or "V")
    hotkeyEdit:setTooltip("Tecla para repetir o ultimo Sense salvo")
    hotkeyEdit.onTextChange = function(_, text)
      senseConfig.Hotkey = text:trim():upper()
    end
  end

  if pasteBtn then
    pasteBtn.onClick = function()
      local clip = ""
      if g_window and g_window.getClipboardText then
        clip = tostring(g_window.getClipboardText() or ""):trim()
      end
      if clip ~= "" and pasteNickEdit then
        pasteNickEdit:setText(clip)
        senseConfig.Target = clip
        if type(refreshSenseSetupUI) == "function" then
          refreshSenseSetupUI()
        end
      end
    end
  end

  if senseNowBtn then
    senseNowBtn.onClick = function()
      local typed = pasteNickEdit and pasteNickEdit:getText():trim() or ""
      local chosen = (typed ~= "") and typed or (senseConfig.Target or "")
      if chosen ~= "" then
        triggerSenseOnName(chosen)
      end
    end
  end

  if clearHistBtn then
    clearHistBtn.onClick = function()
      senseConfig.History = {}
      refreshSenseSetupUI()
    end
  end

  if closeSetupBtn then
    closeSetupBtn:setColor("#ff5555")
    closeSetupBtn.onClick = function()
      setupWindow:hide()
    end
  end

  if boxSense and boxSense.setupBtn then
    boxSense.setupBtn.onClick = function()
      if setupWindow:isVisible() then
        setupWindow:hide()
      else
        refreshSenseSetupUI()
        setupWindow:show()
        setupWindow:raise()
        setupWindow:focus()
      end
    end
  end

  refreshSenseSetupUI()
end

onTextMessage(function(mode, text)
  if mode ~= 20 then return end

  local playerName = text:match('^(.-) is very .- to the [a-z-]+%.')
    or text:match('^(.-) is .- to the [a-z-]+%.')
    or text:match('^(.-) is standing next to you%.')
    or text:match('^(.-) is below you%.')
    or text:match('^(.-) is above you%.')

  if playerName then
    local cleanName = playerName:trim()
    senseConfig.Target = cleanName
    if isSenseActiveForHistory() then
      recordSenseHistory(cleanName)
      if type(refreshSenseSetupUI) == "function" then
        refreshSenseSetupUI()
      end
    end
  end

  local dir = text:match("is .- to the ([a-z-]+)%.")
    or text:match("is to the ([a-z-]+)%.")

  if dir or text:find("is standing next to you%.") or (playerName and getPlayerByName(playerName:trim())) then
    showArrow(dir or "north", playerName and playerName:trim() or senseConfig.Target)
  end
end)

onKeyPress(function(keys)
  if modules.game_console and modules.game_console:isChatEnabled() then
    return
  end

  local key = keys:upper():trim()

  if key == "SHIFT+C" then
    schedule(50, function()
      local isEnabled = autoSenseMacro.isOn()
      local statusText = isEnabled and "LIGADO" or "DESLIGADO"
      if modules.game_textmessage then
        modules.game_textmessage.displayGameMessage("Auto-Sense: " .. statusText)
      end
    end)
    return
  end

  if senseConfig.Hotkey and senseConfig.Hotkey ~= "" and key == senseConfig.Hotkey then
    if senseConfig.Target and type(senseConfig.Target) == "string" and senseConfig.Target ~= "" then
      castSenseSpell(senseConfig.Target, true)
      if type(refreshSenseSetupUI) == "function" then
        refreshSenseSetupUI()
      end
    else
      if modules.game_textmessage then
        modules.game_textmessage.displayGameMessage("Nenhum alvo de Sense salvo.")
      end
    end
  end
end)

macro(200, function()
  if g_game.isAttacking() then
    local creature = g_game.getAttackingCreature()
    if creature and creature:isPlayer() then
      local pName = creature:getName()
      if pName and pName ~= "" and senseConfig.Target ~= pName then
        senseConfig.Target = pName
        if type(refreshSenseSetupUI) == "function" then
          refreshSenseSetupUI()
        end
      end
    end
  end
end)

onTalk(function(name, level, mode, text)
  if name ~= player:getName() then
    return
  end

  if text:sub(1, 1):lower() == 'x' then
    local target = text:sub(2):trim()
    if target == "" then return end

    if target == "0" then
      clearSenseTarget()
      return
    end

    triggerSenseOnName(target)
  end
end)