storage = storage or {}

storage.extras = storage.extras or {}
storage.targetbot = storage.targetbot or {}
storage.combat = storage.combat or {}
storage.ui = storage.ui or {}

storage.extras.killUnder = storage.extras.killUnder or 30
storage.extras.debug = storage.extras.debug or false

local function doDownloadImage(imageUrl, widget)
  local function callback(filePath, error)
    if error then
      warn(error)
      return
    end
    widget:setImageSource(filePath)
  end
  modules._G.HTTP.downloadImage(imageUrl, callback)
end

local rootWidget = g_ui.getRootWidget()
if not rootWidget then return end

local botWindow = rootWidget:recursiveGetChildById("botWindow")
if not botWindow then return end

local contents = botWindow:recursiveGetChildById("contentsPanel")
if not contents then return end

local function updateButtonsBot()
  local botWin = modules.game_bot and modules.game_bot.botWindow
  if not botWin then return end

  botWin.closeButton:setImageColor("#363434")
  botWin.minimizeButton:setImageColor("#363434")
  botWin.lockButton:setImageColor("#363434")

  botWin:setBorderWidth(1)
  botWin:setBorderColor("black")
  botWin:setText("LoboScripts2.0beta")
  botWin:setFont("verdana-11px-rounded")
  botWin:setColor("#00aaff")
end

updateButtonsBot()