-- LoboScripts - Mensagem Canal (com correcao de janela MensagemWindow)
setDefaultTab("Main")

local sep = UI.Separator()
sep:setHeight(1)
sep:setOpacity(0.05)

-- Garante que os estilos menPanel e MensagemWindow existam mesmo sem arquivo .otui externo
if not g_ui.getStyle("menPanel") then
  g_ui.loadUIFromString([[
menPanel < Panel
  margin: 5
  layout:
    type: verticalBox
]])
end

if not g_ui.getStyle("MensagemWindow") then
  g_ui.loadUIFromString([[
MensagemWindow < MainWindow
  !text: tr('- Mensagem Canal -')
  color: pink
  size: 260 280
  @onEscape: self:hide()

  TabBar
    id: msgsTabBar
    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.right

  Panel
    id: msgssImagem
    anchors.top: msgsTabBar.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    image-border: 5

  Button
    id: closeButton
    !text: tr('Close')
    font: cipsoftFont
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    size: 45 21
    margin-top: 15
    margin-right: 5
]])
end

local msgtPanelName = "loboMensagemCanal"
local uiMsg = setupUI([[
Panel
  height: 25

  Button
    id: editMsg
    color: red
    font: verdana-11px-rounded
    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.right
    height: 25
    text: - Mensagem Canal -
]], parent)
uiMsg:setId(msgtPanelName)

if not storage[msgtPanelName] then
  storage[msgtPanelName] = {}
end

local rootWidget = g_ui.getRootWidget()
if rootWidget then
  if msgsWindow then
    msgsWindow:destroy()
  end

  msgsWindow = UI.createWidget('MensagemWindow', rootWidget)
  if msgsWindow then
    msgsWindow:hide()
    local TabBar5 = msgsWindow.msgsTabBar
    TabBar5:setContentWidget(msgsWindow.msgssImagem)

    local menPanel = g_ui.createWidget("menPanel")
    menPanel:setId("panelMsg1")

    local menPanel2 = g_ui.createWidget("menPanel")
    menPanel2:setId("panelMsg2")

    TabBar5:addTab("Mensagem", menPanel)
    local lblMsg1 = UI.Label("by: @LoboLupus", menPanel)
    lblMsg1:setColor("orange")
    UI.Separator(menPanel)

    macro(60000, "Msg trade", function()
      local Trade = getChannelId("advertising")
      if not Trade then
        Trade = getChannelId("Trade")
      end
      if Trade and storage.autoTradeMessage and storage.autoTradeMessage:len() > 0 then
        sayChannel(Trade, storage.autoTradeMessage)
      end
    end, menPanel)

    UI.TextEdit(storage.autoTradeMessage or "hi ", function(widget, text)
      storage.autoTradeMessage = text
    end, menPanel)

    macro(60000, "Msg Help", function()
      local Help = getChannelId("advertising")
      if not Help then
        Help = getChannelId("Help")
      end
      if Help and storage.autoHelpMessage and storage.autoHelpMessage:len() > 0 then
        sayChannel(Help, storage.autoHelpMessage)
      end
    end, menPanel)

    UI.TextEdit(storage.autoHelpMessage or "hi", function(widget, text)
      storage.autoHelpMessage = text
    end, menPanel)

    TabBar5:addTab("Mensagem 2", menPanel2)
    local lblMsg2 = UI.Label("by: @LoboLupus", menPanel2)
    lblMsg2:setColor("orange")
    UI.Separator(menPanel2)

    local afkMsg = false
    addSwitch("afkMsg", "AFK Mensagem", function(widget)
      afkMsg = not afkMsg
      widget:setOn(afkMsg)
    end, menPanel2)

    -- responde no maximo 1 vez por minuto para cada jogador (evita spam / loop de resposta)
    local afkReplied = {}
    onTalk(function(name, level, mode, text, channelId, pos)
      if mode == 4 and afkMsg == true then
        if afkReplied[name] and now - afkReplied[name] < 60000 then return end
        afkReplied[name] = now
        g_game.talkPrivate(5, name, storage.afkMsg or "MENSAGEM")
      end
    end)

    UI.TextEdit(storage.afkMsg or "MENSAGEM", function(widget, newText)
      storage.afkMsg = newText
    end, menPanel2)

    msgsWindow.closeButton.onClick = function(widget)
      msgsWindow:hide()
    end
  end
end

uiMsg.editMsg.onClick = function(widget)
  if msgsWindow then
    msgsWindow:show()
    msgsWindow:raise()
    msgsWindow:focus()
  end
end

local sepEnd = UI.Separator()
sepEnd:setHeight(1)
sepEnd:setOpacity(0.05)
