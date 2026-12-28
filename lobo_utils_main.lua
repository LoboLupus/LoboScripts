-- ==========================================
-- UTILS - Utilidades Rapidas na aba Utils
-- ==========================================
setDefaultTab("Utils")

local sepUtils = UI.Separator()
sepUtils:setHeight(1)
sepUtils:setOpacity(0.05)

local lblUtils = addLabel("UTILS", "UTILS")
lblUtils:setColor("#ffd700")
lblUtils:setFont("verdana-11px-rounded")

-- ============================================================================
-- 1. ATACAR MOBS HP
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
-- 6. TROCA RAPIDA DE SETS (SENJU / KURAMA / UCHIHA / SHIPPUDEN)
-- ============================================================================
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
    Uchiha = {
        {13096, 13097, SlotHead or 1}, -- helmet
        {13132, 13133, SlotBody or 4}, -- armor
        {13114, 13115, SlotLeg  or 7}, -- legs
        {13150, 13151, SlotFeet or 8}, -- boots
    },
    Shippuden = {
        {12832, 12836, SlotHead or 1}, -- helmet
        {12833, 12837, SlotBody or 4}, -- armor
        {12834, 12838, SlotLeg  or 7}, -- legs
        {12835, 12839, SlotFeet or 8}, -- boots
    }
}

local SET_SWAP_DELAY_MS = 500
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

local lblSets = addLabel("SETS", "SETS (4 PECAS)")
lblSets:setColor("#00e5ff")
lblSets:setFont("verdana-11px-rounded")

for _, setName in ipairs({ "Senju", "Kurama", "Uchiha", "Shippuden" }) do
    local btn = UI.Button("Set " .. setName, function()
        equipSet(setName)
    end)
    btn:setHeight(20)
    btn:setMarginTop(2)
end

-- ============================================================================
-- 7. IDLE MODE (ULTRA) - MESMO DO LOBOSCRIPTS TREINO
-- ============================================================================
UI.Separator()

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