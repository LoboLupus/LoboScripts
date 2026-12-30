-- ==========================================
-- UTILS - Utilidades Rapidas na aba Utils
-- ==========================================
setDefaultTab("Utils")

-- ============================================================================
-- 1. TIME SPELL (PRIMEIRO LUGAR NA ABA UTILS)
-- ============================================================================
local rootWidget = g_ui.getRootWidget()
spellsWidgets = spellsWidgets or {}

local uiTimeSpell = setupUI([[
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
    !text: tr('Time Spell')

  Button
    id: settings
    anchors.top: prev.top
    anchors.left: prev.right
    anchors.right: parent.right
    margin-left: 3
    height: 17
    text: Setup
]], parent)

if uiTimeSpell then
  uiTimeSpell:setId("timespellbot")

  local windowUI = setupUI([[
MainWindow
  !text: tr('- TIME SPELL -')
  size: 525 334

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
      text: Adapted by LoboLupus
      anchors.centerIn: parent
      color: #00ff88
      font: verdana-11px-rounded

  Panel
    id: MainPanel
    image-source: /images/ui/panel_flat
    anchors.top: topCreditBar.bottom
    anchors.left: parent.left
    margin-top: 4
    image-border: 6
    padding: 3
    size: 492 225

    TextList
      id: spellList
      anchors.left: parent.left
      anchors.bottom: parent.bottom
      padding: 1
      size: 270 212
      margin-bottom: 3
      margin-left: 3
      vertical-scrollbar: spellListScrollBar

    VerticalScrollBar
      id: spellListScrollBar
      anchors.top: spellList.top
      anchors.bottom: spellList.bottom
      anchors.right: spellList.right
      step: 14
      pixels-scroll: true

    Label
      id: spellNameLabel
      anchors.left: spellList.right
      anchors.top: spellList.top
      text: Spell Name:
      margin-top: 10
      margin-left: 7

    TextEdit
      id: spellName
      anchors.left: spellNameLabel.right
      anchors.top: parent.top
      margin-top: 5
      margin-left: 12
      width: 125

    Label
      id: onScreenLabel
      anchors.left: spellNameLabel.left
      anchors.top: spellName.bottom
      margin-top: 10
      text: On Screen:

    TextEdit
      id: onScreen
      anchors.left: onScreenLabel.right
      anchors.top: prev.top
      margin-top: -5
      margin-left: 17
      width: 125

    Label
      id: activeTimeLabel
      anchors.left: onScreenLabel.left
      anchors.top: onScreen.bottom
      text: Active Time:
      margin-top: 10

    TextEdit
      id: activeTime
      anchors.left: activeTimeLabel.right
      anchors.top: prev.top
      margin-top: -5
      margin-left: 5
      width: 125

    Label
      id: totalTimeLabel
      anchors.left: activeTimeLabel.left
      anchors.top: activeTime.bottom
      text: Total Time:
      margin-top: 10

    TextEdit
      id: totalTime
      anchors.left: totalTimeLabel.right
      anchors.top: prev.top
      margin-top: -5
      margin-left: 13
      width: 125

    Label
      id: posXLabel
      anchors.left: totalTimeLabel.left
      anchors.top: totalTime.bottom
      text: X:
      margin-top: 10

    TextEdit
      id: posX
      anchors.left: posXLabel.right
      anchors.top: prev.top
      margin-top: -5
      margin-left: 68
      width: 35

    Label
      id: posYLabel
      anchors.left: posX.right
      anchors.top: posX.top
      text: Y:
      margin-top: 5
      margin-left: 25

    TextEdit
      id: posY
      anchors.left: posYLabel.right
      anchors.top: prev.top
      margin-top: -5
      margin-left: 21
      width: 35

    Button
      id: addSpell
      anchors.left: spellList.right
      anchors.bottom: parent.bottom
      margin-bottom: 2
      margin-left: 8
      text: Save / Add
      size: 98 18
      font: cipsoftFont

    Button
      id: removeSpell
      anchors.left: addSpell.right
      anchors.bottom: parent.bottom
      margin-bottom: 2
      margin-left: 4
      text: Remove
      size: 98 18
      font: cipsoftFont

  HorizontalSeparator
    id: separator
    anchors.right: parent.right
    anchors.left: parent.left
    anchors.bottom: closeButton.top
    margin-bottom: 8

  Button
    id: closeButton
    !text: tr('Close')
    font: cipsoftFont
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    size: 55 21
    margin-top: 15
    margin-right: 5
]], rootWidget)

  if windowUI then
    windowUI:hide()
    if windowUI.closeButton then
      windowUI.closeButton:setColor("#ff5555")
    end

    local configName = modules.game_bot.contentsPanel.config:getCurrentOption().text
    local timeSpellFile = "/bot/" .. configName .. "/" .. name() .. "_TimeSpell.json"
    local TimeSpellConfig = { spells = {} }
    local MainPanel = windowUI.MainPanel

    local selectedSpellKey = nil
    local editingSpellKey = nil
    local selectedLabelWidget = nil

    if g_resources.fileExists(timeSpellFile) then
      local ok, result = pcall(function() return json.decode(g_resources.readFileContents(timeSpellFile)) end)
      if ok and type(result) == "table" and type(result.spells) == "table" then TimeSpellConfig = result end
    end

    for _, spell in pairs(TimeSpellConfig.spells) do spell.activeCd, spell.totalCd = 0, 0 end

    local function saveConfig()
      local ok, result = pcall(function() return json.encode(TimeSpellConfig, 2) end)
      if ok then g_resources.writeFileContents(timeSpellFile, result) end
    end

    local function highlightSelectedLabel(label)
      if selectedLabelWidget and selectedLabelWidget ~= label then
        selectedLabelWidget:setColor("white")
        selectedLabelWidget:setBackgroundColor("transparent")
      end
      selectedLabelWidget = label
      if selectedLabelWidget then
        selectedLabelWidget:setColor("#55ff55")
        selectedLabelWidget:setBackgroundColor("#224422")
      end
    end

    local function clearInputs()
      selectedSpellKey = nil
      editingSpellKey = nil
      highlightSelectedLabel(nil)
      MainPanel.spellName:setText("")
      MainPanel.onScreen:setText("")
      MainPanel.activeTime:setText("")
      MainPanel.totalTime:setText("")
      MainPanel.posX:setText("")
      MainPanel.posY:setText("")
      MainPanel.addSpell:setText("Save / Add")
    end

    uiTimeSpell.title:setOn(TimeSpellConfig.enabled)
    uiTimeSpell.title.onClick = function(widget)
      TimeSpellConfig.enabled = not TimeSpellConfig.enabled
      widget:setOn(TimeSpellConfig.enabled)
      saveConfig()
      if not TimeSpellConfig.enabled then
        for k, w in pairs(spellsWidgets) do w:destroy() end
        spellsWidgets = {}
      end
    end

    uiTimeSpell.settings.onClick = function() windowUI:show(); windowUI:raise(); windowUI:focus() end
    windowUI.closeButton.onClick = function() windowUI:hide(); saveConfig() end

    local function refreshSpells()
      selectedLabelWidget = nil
      for _, child in pairs(MainPanel.spellList:getChildren()) do child:destroy() end
      for key, spell in pairs(TimeSpellConfig.spells) do
        local label = g_ui.createWidget('Label', MainPanel.spellList)
        label:setText(string.format("[%s]: CD: %.1fs", spell.onScreen, (tonumber(spell.totalTime) or 0) / 1000))
        label:setMargin(2)

        label.onClick = function()
          selectedSpellKey = key
          highlightSelectedLabel(label)
        end

        label.onDoubleClick = function()
          selectedSpellKey = key
          editingSpellKey = key
          highlightSelectedLabel(label)
          MainPanel.spellName:setText(spell.spell)
          MainPanel.onScreen:setText(spell.onScreen)
          MainPanel.activeTime:setText(spell.activeTime)
          MainPanel.totalTime:setText(spell.totalTime)
          MainPanel.posX:setText(spell.x)
          MainPanel.posY:setText(spell.y)
          MainPanel.addSpell:setText("Update")
        end
      end
    end

    MainPanel.addSpell.onClick = function()
      local spellName = MainPanel.spellName:getText():trim():lower()
      local onScreen = MainPanel.onScreen:getText():trim()
      local activeTime = tonumber(MainPanel.activeTime:getText()) or 0
      local totalTime = tonumber(MainPanel.totalTime:getText())
      local posX = tonumber(MainPanel.posX:getText()) or 0
      local posY = tonumber(MainPanel.posY:getText()) or 39

      if totalTime and spellName:len() > 0 and onScreen:len() > 0 then
        if editingSpellKey and editingSpellKey ~= spellName then
          TimeSpellConfig.spells[editingSpellKey] = nil
          if spellsWidgets[editingSpellKey] then
            spellsWidgets[editingSpellKey]:destroy()
            spellsWidgets[editingSpellKey] = nil
          end
        end

        local prevSpell = editingSpellKey and TimeSpellConfig.spells[editingSpellKey]
        TimeSpellConfig.spells[spellName] = {
          spell = spellName,
          onScreen = onScreen,
          activeTime = activeTime,
          activeCd = prevSpell and prevSpell.activeCd or 0,
          totalTime = totalTime,
          totalCd = prevSpell and prevSpell.totalCd or 0,
          x = (MainPanel.posX:getText():trim() ~= "") and posX or (prevSpell and prevSpell.x or posX),
          y = (MainPanel.posY:getText():trim() ~= "") and posY or (prevSpell and prevSpell.y or posY),
          enabled = true
        }
        saveConfig()
        refreshSpells()
        clearInputs()
      end
    end

    MainPanel.removeSpell.onClick = function()
      local spellName = MainPanel.spellName:getText():trim():lower()
      local targetKey = editingSpellKey or selectedSpellKey or spellName

      if targetKey and TimeSpellConfig.spells[targetKey] then
        TimeSpellConfig.spells[targetKey] = nil
        if spellsWidgets[targetKey] then
          spellsWidgets[targetKey]:destroy()
          spellsWidgets[targetKey] = nil
        end
        saveConfig()
        refreshSpells()
        clearInputs()
      end
    end

    local function formatRemaining(time) return string.format("%.0fs", (time - now) / 1000) end

    local spellWidgetTemplate = [[
UIWidget
  background-color: black
  opacity: 0.8
  padding: 0 5
  focusable: true
  phantom: false
  draggable: true
]]

    local function attachWidgetCallbacks(key)
      local w = spellsWidgets[key]
      w.onDragEnter = function(widget, mousePos)
        local k = g_keyboard or (modules.corelib and modules.corelib.g_keyboard)
        if not (k and k.isCtrlPressed()) then return false end
        widget:breakAnchors()
        widget.movingReference = { x = mousePos.x - widget:getX(), y = mousePos.y - widget:getY() }
        return true
      end
      w.onDragMove = function(widget, mousePos)
        local p = widget:getParent():getRect()
        local x = math.min(math.max(p.x, mousePos.x - widget.movingReference.x), p.x + p.width - widget:getWidth())
        local y = math.min(math.max(p.y, mousePos.y - widget.movingReference.y), p.y + p.height - widget:getHeight())
        widget:move(x, y)
        return true
      end
      w.onDragLeave = function(widget)
        local s = TimeSpellConfig.spells[key]
        if s then
          s.x, s.y = widget:getX(), widget:getY()
          saveConfig()
        end
        return true
      end
    end

    macro(100, function()
      if not uiTimeSpell.title:isOn() then return end
      local hiddenByMaster = storage.hideIconsState == true
      for key, spell in pairs(TimeSpellConfig.spells) do
        local w = spellsWidgets[key]
        if not spell.enabled and w then
          spellsWidgets[key]:destroy()
          spellsWidgets[key] = nil
        elseif spell.enabled then
          if not w then
            w = setupUI(spellWidgetTemplate, rootWidget)
            w:setPosition({ x = spell.x or 0, y = spell.y or 39 })
            spellsWidgets[key] = w
            attachWidgetCallbacks(key)
          end
          w:setVisible(not hiddenByMaster)
          if not hiddenByMaster then
            if not spell.totalCd or spell.totalCd < now then
              w:setText(spell.onScreen .. ": OK")
              w:setColor("green")
            elseif (spell.activeCd or 0) >= now then
              w:setText(spell.onScreen .. ": " .. formatRemaining(spell.activeCd))
              w:setColor("yellow")
            else
              w:setText(spell.onScreen .. ": " .. formatRemaining(spell.totalCd))
              w:setColor("red")
            end
          end
        end
      end
    end)

    onTalk(function(name, level, mode, text)
      if name ~= player:getName() then return end
      local spell = TimeSpellConfig.spells[text:lower()]
      if spell then
        if (spell.activeTime or 0) > 0 then spell.activeCd = now + spell.activeTime end
        spell.totalCd = now + spell.totalTime
        saveConfig()
      end
    end)

    refreshSpells()
  end
end

UI.Separator()

-- ============================================================================
-- 2. ATACAR MOBS HP
-- ============================================================================
local ignoredSummons = {
    ['gamaken'] = true, ['gamahiro'] = true, ['katsuyu'] = true,
    ['gama bunta'] = true, ['manda'] = true, ['jya'] = true,
    ['dark snake'] = true, ['gamatatsu'] = true, ['gamakichi'] = true,
    ['enma'] = true, ['c4 bird'] = true, ['c5 bird'] = true,
    ['karasu'] = true, ['kuroarii'] = true, ['hiroku'] = true,
    ['bisuke'] = true, ['bull'] = true, ['pakkun'] = true,
    ['c1 bird'] = true, ['yamata'] = true, ['ibuse'] = true,
    ['ningame'] = true, ['baku'] = true, ['hawk'] = true,
    ['hanma mokuton'] = true, ['akamaru'] = true, ['kyuubi'] = true,
    ['gedou mazou'] = true, ['akare'] = true, ['shiro zetsu'] = true,
    ['gedou kakiome'] = true, ['gamabunta'] = true, ['kaeru'] = true,
    ['chikushodou'] = true, ['gakidou'] = true, ['jigokudou'] = true,
    ['ningendou'] = true, ['shuradou'] = true, ['tendoudou'] = true
}

-- Memoria permanente da sessao para jogadores vistos na tela
local knownPlayers = {}

local function isPlayerClone(creature)
    if creature.getMaster and creature:getMaster() then
        return true
    end

    local cName = creature:getName():lower():gsub("%s+", " ")
    local myName = player:getName():lower():gsub("%s+", " ")

    if cName == myName then
        return true
    end

    if knownPlayers[cName] then
        return true
    end

    return false
end

macro(200, "Atacar Mobs HP", function()
    local spectators = getSpectators()

    -- Registra todos os jogadores visiveis na sessao atual
    for _, spec in ipairs(spectators) do
        if spec:isPlayer() then
            local pName = spec:getName():lower():gsub("%s+", " ")
            knownPlayers[pName] = true
        end
    end

    local pPos = player:getPosition()
    local bestTarget = nil
    local lowestHp = 101
    local shortestDist = 99
    local maxDistance = 7

    for _, val in ipairs(spectators) do
        if val:isMonster() and not val:isPlayer() and not val:isNpc() then
            local monsterName = val:getName():lower():gsub("%s+", " ")

            if not ignoredSummons[monsterName] and not isPlayerClone(val) then
                local dist = getDistanceBetween(pPos, val:getPosition())

                if dist <= maxDistance then
                    local currentHp = val:getHealthPercent()

                    -- 1. Prioriza o monstro com menor HP%
                    if currentHp < lowestHp then
                        lowestHp = currentHp
                        shortestDist = dist
                        bestTarget = val

                    -- 2. Em caso de empate no HP%, escolhe o mais proximo
                    elseif currentHp == lowestHp and dist < shortestDist then
                        shortestDist = dist
                        bestTarget = val
                    end
                end
            end
        end
    end

    if bestTarget then
        local currentTarget = g_game.getAttackingCreature()
        if not currentTarget or currentTarget:getId() ~= bestTarget:getId() then
            g_game.attack(bestTarget)
        end
    end
end)

-- ============================================================================
-- 3. STOP / CAVE (SHIFT + SPACE)
-- ============================================================================
singlehotkey("shift+space", "Stop/Cave", function()
    if CaveBot.isOn() or TargetBot.isOn() then
        CaveBot.setOff()
        TargetBot.setOff()
    elseif CaveBot.isOff() or TargetBot.isOff() then
        CaveBot.setOn()
        TargetBot.setOn()
    end
end, scpPanel)

-- ============================================================================
-- 4. OCULTAR MAGIA (MENSAGENS LARANJAS)
-- ============================================================================
local TH = macro(200, "OCULTAR JUTSU", function() end)
onStaticText(function(thing, text)
    if TH.isOff() then return end
    if text and not text:find("says:") then
        pcall(function() g_map.cleanTexts() end)
    end
end)

-- ============================================================================
-- 5. ABRIR PM
-- ============================================================================
local privateTabs = addSwitch("openPMTabs", "Abrir Pm", function(widget)
    widget:setOn(not widget:isOn())
    storage.OpenPrivateTabs = widget:isOn()
end, scpPanel, parent, scpPanel)
privateTabs:setOn(storage.OpenPrivateTabs)

onTalk(function(name, level, mode, text, channelId, pos)
    if mode == 4 and privateTabs:isOn() then
        local g_console = modules.game_console
        local privateTab = g_console.getTab(name)
        if privateTab == nil then
            privateTab = g_console.addTab(name, true)
            g_console.addPrivateText(g_console.applyMessagePrefixies(name, level, text), g_console.SpeakTypesSettings['private'], name, false, name)
            playSound("/data/sounds/Private Message.ogg")
        end
        return
    end
end)

-- ============================================================================
-- 6. IDLE MODE (ULTRA) - MESMO DO LOBOSCRIPTS TREINO
-- ============================================================================
local idleSec = 5
local idleAfk = false
local prevBgFps = 60
local prevFgFps = 60

local function setClientOptionSafe(opt, val)
    pcall(function()
        if modules and modules.client_options then
            modules.client_options.setOption(opt, val)
        end
    end)
end

local function enterIdleMode()
    if idleAfk then return end
    idleAfk = true
    pcall(function()
        prevBgFps = modules.client_options.getOption("backgroundFrameRate") or 60
        prevFgFps = modules.client_options.getOption("frameRateLimit") or 60
    end)
    setClientOptionSafe("backgroundFrameRate", 10)
    setClientOptionSafe("frameRateLimit", 10)
    setClientOptionSafe("vsync", true)
    setClientOptionSafe("enableLights", false)
    setClientOptionSafe("showNames", false)
    setClientOptionSafe("showHealthBars", false)
    setClientOptionSafe("showText", false)
    pcall(function() modules.game_interface.gameMapPanel:hide() end)
    pcall(function() modules.game_interface.getRightPanel():hide() end)
    pcall(function() modules.game_interface.getLeftPanel():hide() end)
end

local function exitIdleMode()
    if not idleAfk then return end
    idleAfk = false
    setClientOptionSafe("backgroundFrameRate", prevBgFps > 10 and prevBgFps or 60)
    setClientOptionSafe("frameRateLimit", prevFgFps > 10 and prevFgFps or 60)
    setClientOptionSafe("enableLights", true)
    setClientOptionSafe("showNames", true)
    setClientOptionSafe("showHealthBars", true)
    setClientOptionSafe("showText", true)
    pcall(function() modules.game_interface.gameMapPanel:show() end)
    pcall(function() modules.game_interface.getRightPanel():show() end)
    pcall(function() modules.game_interface.getLeftPanel():show() end)
end

local function sameMousePos(p1, p2)
    return p1 and p2 and p1.x == p2.x and p1.y == p2.y
end

local lastMousePos, frozenMousePos, idleTicks = nil, nil, 0
local maxIdleTicks = idleSec * 2

local idleModeMacro = macro(500, "Idle Mode (Ultra)", function()
    local curMouse = g_window.getMousePosition()
    if frozenMousePos then
        if sameMousePos(frozenMousePos, curMouse) then return end
        exitIdleMode()
        frozenMousePos = nil
    end
    if lastMousePos and sameMousePos(lastMousePos, curMouse) then
        idleTicks = idleTicks + 1
    else
        lastMousePos = curMouse
        idleTicks = 0
    end
    if idleTicks >= maxIdleTicks then
        enterIdleMode()
        frozenMousePos = curMouse
        idleTicks = 0
    end
end, scpPanel)

if type(onAnimatedText) == "function" then
    onAnimatedText(function(thing, text)
        if idleAfk and idleModeMacro and idleModeMacro.isOn() then return false end
    end)
end

if type(onKeyPress) == "function" then
    onKeyPress(function()
        if idleAfk or frozenMousePos then
            exitIdleMode()
            frozenMousePos = nil
            idleTicks = 0
        end
    end)
end

-- ============================================================================
-- 7. TROCA RAPIDA DE SETS (SENJU / KURAMA / SHIPPUDEN)
-- ============================================================================
UI.Separator()

local EQUIP_SETS = {
    -- { idNaBag, idEquipado, slot }
    Senju = {
        {12898, 12899, SlotHead or 1}, -- helmet
        {12916, 12917, SlotBody or 4}, -- armor
        {12934, 12935, SlotLeg  or 7}, -- legs
        {12952, 12953, SlotFeet or 8}, -- boots
    },
    Kurama = {
        {13222, 13223, SlotHead or 1}, -- helmet
        {13294, 13295, SlotBody or 4}, -- armor
        {13240, 13241, SlotLeg  or 7}, -- legs
        {13258, 13259, SlotFeet or 8}, -- boots
    },
    Shippuden = {
        {12832, 12836, SlotHead or 1}, -- helmet
        {12833, 12837, SlotBody or 4}, -- armor
        {12834, 12838, SlotLeg  or 7}, -- legs
        {12835, 12839, SlotFeet or 8}, -- boots
    }
}

-- Ajuste fino para PvP massivo (250 a 500ms costuma ser o ideal sem tomar exhaust)
local SET_SWAP_DELAY_MS = 350
local swapToken = 0

local function equipSet(setName)
    local setData = EQUIP_SETS[setName]
    if not setData then return end

    -- Cancela troca anterior se outro set for clicado no meio do processo
    swapToken = swapToken + 1
    local myToken = swapToken
    local attempts = 0
    local maxAttempts = 12

    local function step()
        if myToken ~= swapToken then return end
        attempts = attempts + 1
        if attempts > maxAttempts then return end

        for _, part in ipairs(setData) do
            local bagId, equipId, slot = part[1], part[2], part[3]
            local equipped = getSlot(slot)
            if not equipped or equipped:getId() ~= equipId then
                moveToSlot(bagId, slot)
                schedule(SET_SWAP_DELAY_MS, step)
                return
            end
        end
    end

    step()
end

local lblSets = addLabel("SETS", "Equip Set")
lblSets:setColor("#00e5ff")
lblSets:setFont("verdana-11px-rounded")

for _, setName in ipairs({ "Senju", "Kurama", "Shippuden" }) do
    local btn = UI.Button("Set " .. setName, function()
        equipSet(setName)
    end)
    btn:setHeight(20)
    btn:setMarginTop(2)
end