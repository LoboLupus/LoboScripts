

local keyUp = "="
local keyDown = "-"
setDefaultTab("Hotkeys")



local lockedLevel = pos().z

onPlayerPositionChange(function(newPos, oldPos)
    lockedLevel = pos().z
    modules.game_interface.getMapPanel():unlockVisibleFloor()
end)

onKeyPress(function(keys)
    if keys ~= keyDown and keys ~= keyUp then return end
    -- nao troca de andar enquanto voce digita no chat ("-" e "=" sao teclas comuns)
    if modules.game_console and modules.game_console:isChatEnabled() then return end

    if keys == keyDown then
        lockedLevel = math.min(lockedLevel + 1, 15)
    else
        lockedLevel = math.max(lockedLevel - 1, 0)
    end
    modules.game_interface.getMapPanel():lockVisibleFloor(lockedLevel)
end)