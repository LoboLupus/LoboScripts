-- ==========================================
-- LOBOSCRIPTS 3.0 - PERFIS + PRELOADER UNIFICADO
-- Combina: 62 Presets de Personagens + Multi-Client (perfil_<nick>.json)
-- + Selecao de personagens: (Buscar -> aplicacao direta no painel)
-- ==========================================
LOBO_PRESETS_PERSONAGENS = {
  { nome = "Asuma", buff = "chakura tensou", combo = { "raigou senjusatsu no jutsu", "katon haisekishou", "senjusatsu no jutsu", "fuuton fujin no jutsu", "magen hiei", "chakura tou maichimonji", "hien jujigiri" } },
  { nome = "Chouji", buff = "baika no jutsu", combo = { "nikudan yoyo", "harite chou baika", "choudan chou", "dai nikudan baika", "harite chou" } },
  { nome = "Danzou", buff = "kaifu nouryoku", combo = { "ura shisou fuinjutsu", "fuuton shinku renpa", "mokuton Taigyoku", "mokuton kaihou", "mokuton jihatsu", "fuuton shinkuha" } },
  { nome = "Darui", buff = "kuroi", combo = { "ranton sakasu", "ranton laser circus", "ranton kuroi", "ranton kuroi kaminari", "ranton gyakuage", "raiton suijinheki" } },
  { nome = "Deidara", buff = "katsu bakuku", combo = { "shi suri", "kibaku nendo tori", "katsu bakurei", "katsu bird" } },
  { nome = "Dodai", buff = "youton gomu", combo = { "youton funka", "youton taiga", "youton doryudan", "youton doryuheki", "dai youton doryuheki", "youton shouka" } },
  { nome = "Gaara", buff = "suna no tate", combo = { "sabaku sunajou roukaku", "sabaku shudan", "Gokusa Maisou", "sabako mosayko no jutsu", "sabaku kyusou", "sajin daitoppa" } },
  { nome = "Gengetsu", buff = "suiton suika mizu", combo = { "suiton suiryuu sanrendan", "dai mizudeppou no jutsu", "mizu tatsumaki no jutsu", "mizu fuusen no jutsu", "suiton jouki sandan", "ouhamaguri no jutsu", "suiton sandan no jutsu" } },
  { nome = "Guren", buff = "shouton shishou", combo = { "shouton kesshou seichou", "shouton suishouheki hachi", "shouton hashou kouryu", "shouton kouryu rou", "shouton suishou meikyu", "shouton omiwatari no jutsu", "shouton kesshou kouryu" } },
  { nome = "Haku", buff = "hyouton kijin", combo = { "hyouton hyousou", "hyouton gakuhou rendan", "hyouton bakusai suishou", "hyouton hyougan", "hyouton hyogakuhou", "hyouton hissatsu hyosou" } },
  { nome = "Hanzou", buff = "shiki doku", combo = { "rakukou no yaiba", "baku kouken", "bakuenjin", "dokugiri kouken", "gouriki saroubaku no jutsu", "ibuse no dokugiri", "kamakiri no jutsu" } },
  { nome = "Hashirama", buff = "sozo saisei", combo = { "jukai shinshoku", "senpo mokuton mokujin", "senpou mokuton shin susenju", "mokuton koutan", "shuriken kage bunshin no jutsu", "mokuton susenju kourin" } },
  { nome = "Hidan", buff = "shiki", combo = { "Shiki kuuin", "shiki hikiyose", "midare kamakiri", "kamakiri hikiyose", "shinigami no shukketsu", "kaiten renbu", "kamakiri tensakai" } },
  { nome = "Hinata", buff = "byakugan", combo = { "juhou soshiken", "celestic kaiten", "kage buyo", "hakke rokujuyon sho", "hakke hyaku nijuhachi sho", "hakkeshou celestic kaiten" } },
  { nome = "Hiruzen", buff = "kanchigai no jutsu", combo = { "Katon Karyu Endan", "goton dairendan no jutsu", "doton doryudan", "doton doryu taiga", "suiton tenkyu", "shuriken kage bunshin no jutsu", "raiton doryudan" } },
  { nome = "Ino", buff = "iryo no jutsu", combo = { "nikudan yoyo", "ninpo shingetsu ichirin", "shintenshin no jutsu", "choshinka", "ninpo hyakka ryoran" } },
  { nome = "Itachi", buff = "susanoo", combo = { "yasaka no magatama", "mangekyou amaterasu", "fuumetsu shuriken", "katon daibakuha", "ame no ohabari", "katon endan" } },
  { nome = "Jiraya", buff = "senpou ryousei", combo = { "Hari Jizou", "chououdama rasengan", "senpou chou oudama rasengan", "katon goemon", "chou rasengan", "Senpou kebari senbou" } },
  { nome = "Juugo", buff = "saisei noury", combo = { "taren fujizuho", "funshashiki kasoku kougeki", "juinrangeki masakari", "funshashiki kasoku", "masakari", "juinrangeki kari" } },
  { nome = "Kabuto", buff = "edo snajin", combo = { "suiton suiryudan no jutsu", "suiton daibakufu no jutsu", "yantou chakra mesu", "mandara no jin", "kyodaija tay", "senpo hakugeki no jutsu", "kyodaija hebi" } },
  { nome = "Kakashi", buff = "mangekyo sharingan", combo = { "susanoo raikiri", "suiton goshokuzame", "raiton shiden", "raikiri raku", "doton doryuheki raku", "concentrate raikiri", "kamui" } },
  { nome = "Kakuzu", buff = "jiongu", combo = { "ken katon bakufuu no jutsu", "sanmiitai kougeki", "fuuton atsugai", "raiton gian" } },
  { nome = "Kankuro", buff = "yudokuna kemuri", combo = { "dokusei doku", "kiki sankaku", "akahigi sankaku", "kurohigi kiki ippatsu", "kurohigi kiki sanpatsu", "kurohigi ippatsu" } },
  { nome = "Kiba", buff = "shikyaku no jutsu", combo = { "jinju kongou santourou", "dai douteki", "chou garouga", "garouga", "kongou douteki", "gatsuuga" } },
  { nome = "Killer Bee", buff = "raiton yoroi", combo = { "double lariat", "mijingiri", "lariat", "bijuu dama", "akurobatto", "raiger bomb", "raiton chinbou no jutsu" } },
  { nome = "Kimimaro", buff = "chi no juin", combo = { "tessenka no mai hana", "sawarabi no mai", "tsubaki no mai", "sawarabi", "karamatsu no mai" } },
  { nome = "Kisame", buff = "suiton suijin", combo = { "dai suiton goshokuzame", "daibakufu no jutsu", "suiton goshokuzame", "suiton tenkyu", "suiton suisahan", "suiton suijinheki no jutsu" } },
  { nome = "Konan", buff = "kami chou", combo = { "kami no shisha no jutsu", "kami chissokushi", "shikigami no jutsu", "kami origami no jutsu" } },
  { nome = "Konohamaru", buff = "bikou ninjutsu", combo = { "katon karyu endan", "shitei rasengan", "shitei taikyoku rasengan", "katon haisekishou", "katon homuranagase", "dai taikyoku rasengan" } },
  { nome = "Kurenai", buff = "chakura kanchi", combo = { "sansai no jutsu", "magen hiei no jutsu", "botanyuki", "magen hanagasumi", "anshousui", "magen jubaku satsu", "kaki buyou" } },
  { nome = "Kushina", buff = "kongou shiki", combo = { "hishou akai kari", "hishou shinzoma", "dai hishou tensou", "hishou kongou fuusa", "hishou habanero", "akai chishio" } },
  { nome = "Lee", buff = "hachimon kaimon", combo = { "daigouken shofu", "konoha gouken", "asa kujaku", "kage buyo", "konoha daigouken", "kougeki" } },
  { nome = "Madara", buff = "susanoo", combo = { "shin tengai shinsei", "tengai yasaka no magatama", "tengai shinsei", "susano attack", "mokuton mosayko no jutsu", "katon endan", "suiton suijinheki no jutsu", "katon booru kaki" } },
  { nome = "Maito Guy", buff = "hachimon", combo = { "saigo asa kujaku", "sekizo", "yagai", "dai hirudora", "koyubi kougeki" } },
  { nome = "Mei Terume", buff = "koumu no jutsu", combo = { "yonton youkai bakusan", "yonton shakugaryugan", "suiton kazan no jutsu", "yonton youkai garyugan", "suiton raisuiryudan", "yonton bakusan" } },
  { nome = "Mifune", buff = "bushin touki", combo = { "hienzan", "ikiru", "youjinbou", "zetsumei", "iaigiri", "senpouken" } },
  { nome = "Minato", buff = "jikuukan kekkai", combo = { "taikyoku hiraishin rasengan", "hiraishin ninodan", "taikyoku rasengan", "flash rasengan", "dai taikyoku rasengan", "fuuton rasenshuriken" } },
  { nome = "Muu", buff = "kanchi no jutsu", combo = { "doton tougoku murasakiiro", "jinton genkai hakuri", "doton shiboru tenohira", "doton dai noboru", "doton takai murasakiiro", "deiton doromizu funka" } },
  { nome = "Naruto", buff = "kyuubi protect", combo = { "rikudou choodama rasenshuriken", "taikyoku rasengan", "rasenkyugan", "senpou youton rasenshuriken", "senpou jinton rasenshuriken", "fuuton rasenshuriken", "bijuu dama" } },
  { nome = "Neji", buff = "byakugan", combo = { "juhou soshiken", "celestic kaiten", "kage buyo", "hakke rokujuyon sho", "hakke hyaku nijuhachi sho", "hakkeshou celestic kaiten" } },
  { nome = "Obito", buff = "kamui protect", combo = { "katon bakufu ranbu", "katon karyu endan", "gedou shinsei", "katon katohenke no jutsu", "senka no en", "kamui" } },
  { nome = "Oonoki", buff = "doton iwa", combo = { "doton kouri dangan", "doton ukiwagan no jutsu", "doton takai murasakiiro", "doton gouremu no jutsu", "jinton hikougeki hakuri", "dai doton kengan", "doton asudoumu" } },
  { nome = "Orochimaru", buff = "kiba hebi", combo = { "mandara no jin", "shiro hebi", "kusanagi tachi", "idaina hebi no kougeki", "dai sunekubaito", "seneijashu" } },
  { nome = "Pain", buff = "rikudou no kuuin", combo = { "shin chibaku tensei", "chibaku tensei", "jigokudou tensei no jutsu", "suiton suijinheki no jutsu", "chikushodou tensei" } },
  { nome = "Raikage", buff = "raiton yoroi", combo = { "lariat", "aian kuro", "mujou raiger bomb", "akurobatto", "double lariat", "raiger bomb" } },
  { nome = "Sai", buff = "sumigasumi no jutsu", combo = { "choujuu giga shower", "sumi snakes shower", "sumi ryuu no jutsu", "sumi futago kyojin", "choushin renenjaku" } },
  { nome = "Sakura", buff = "shanaro", combo = { "ranshinsho", "yantou chakra mesu", "shanaro furie", "shanaro punch", "taihou kyaku no jutsu" } },
  { nome = "Sasori", buff = "chakura no ito", combo = { "souen hitomi gouku", "karakuri sandan yabu", "satetsu kesshu raku", "satetsusou", "hitomi gouku", "satetsu kesshu" } },
  { nome = "Sasuke", buff = "susanoo", combo = { "Kirin", "tenohira chibaku tensei", "susanoo kagutsuchi", "amaterasu", "susanoo bakugoyo", "enton yasaka no magatama" } },
  { nome = "Shikamaru", buff = "kage noshuku sa reta", combo = { "kageyose nui reta no jutsu", "kage hayashi no jutsu", "kage kubishibari no jutsu", "nikudan yoyo", "kageyose kubishibari" } },
  { nome = "Shino", buff = "yose tsumuj", combo = { "kidaichu mushimayu", "kidaichu akushu", "kidaichu kikai", "hijutsu mushitatsumaki", "kidaichu mushikui", "bosui no jin", "hijutsu mushidama" } },
  { nome = "Shisui", buff = "susanoo", combo = { "katon karyu endan", "fuumetsu shuriken", "katon endan", "susanoo tsukumo", "katon daibakuha", "susanoo danmaku" } },
  { nome = "Suigetsu", buff = "suiton suika", combo = { "suiton daibakufu no jutsu", "suiton goshokuzame", "mizudeppo nicho", "suiton tenkyu", "suiton bakusui shouha", "daibakufu no jutsu", "suiton deryuudan no jutsu" } },
  { nome = "Temari", buff = "fuuton boei", combo = { "ninpou kuchyose kiri kiri mai", "kirikiri mai", "ninpou fuuton no jutsu", "ninpou fuuton kamikaze", "fuusajin" } },
  { nome = "Tenten", buff = "souryuu kyuuheki", combo = { "tensakai paper", "souryuu tensakai", "sou shuu tensakai", "sougu tensasai", "sougu souryuu", "buki no nami" } },
  { nome = "Tobirama", buff = "suiton saijin", combo = { "suiton suiryudan no jutsu", "suiton tenkyu", "suiton goshokuzame", "suiton teppodama", "suiton bakusui shouha", "daibakufu no jutsu", "suiton suishoha", "suiton suijinheki no jutsu" } },
  { nome = "Tsunade", buff = "sozo saisei", combo = { "Ranshinsho", "yantou chakra mesu", "dai tsutenkyaku", "chuusuusei biribiri", "taihou kyaku no jutsu", "tsutenkyaku" } },
  { nome = "Utakata", buff = "baburukei", combo = { "suiton bakusui shouha", "shabondama no jutsu", "kibakuhou shabondama", "shabondama Taiga", "suiton houmatsu no jutsu", "shabondama noroi" } },
  { nome = "Yagura", buff = "bijuuka", combo = { "suiton suichu hogeki", "suiton kaisui houdan", "fuuton taifuuikka", "bijuu dama", "suiton goshokuzame", "suiton suisahan", "suiton suisha" } },
  { nome = "Yamato", buff = "saisei nouryoku", combo = { "mokuton jubaku eisou", "senpo mokuton susenju", "mokuton jukai koutan", "senpo mokuton mokujoheki", "mokuton jumoku koutan", "mokuton suishu" } },
  { nome = "Zabuza", buff = "kirai", combo = { "suiton dai suirou", "suiton daibakufu no jutsu", "suiton goshokuzame", "daibakufu no jutsu", "suiton kazan no jutsu", "suiton jouki no jutsu", "suiton hashira" } },
  { nome = "Zetsu", buff = "kanshi no jutsu", combo = { "magatsuhi kami", "Jukai shinshoku", "mokuton jukaisho", "mokuton shinshoku", "jukai shoku" } },
}

function applyLoboPreset(preset)
  if type(preset) ~= "table" then return false end
  local combo = type(preset.combo) == "table" and preset.combo or {}
  for i = 1, 12 do
    storage["UP" .. i] = combo[i] or ""
  end
  if type(preset.buff) == "string" and preset.buff ~= "" then
    storage.buff = preset.buff
  end
  storage.buff2 = "kekkei genkai"
  if type(storage.buff3) == "string" and storage.buff3:lower():trim() == "buff 3" then
    storage.buff3 = ""
  end
  storage.lastPresetName = preset.nome

  pcall(function()
    if CombosWindow and CombosWindow.cmbImagem then
      local panelUP = CombosWindow.cmbImagem:recursiveGetChildById("panelUP")
      if panelUP then
        for i = 1, 12 do
          local edit = panelUP:recursiveGetChildById("UP" .. i)
          if edit and edit.setText then edit:setText(storage["UP" .. i] or "") end
        end
      end
    end
    if PainelsWindow and PainelsWindow.paImagem then
      local panelBuff = PainelsWindow.paImagem:recursiveGetChildById("panelBuff")
      if panelBuff then
        local buffEdit = panelBuff:recursiveGetChildById("buff")
        if buffEdit and buffEdit.setText then buffEdit:setText(storage.buff or "") end
        local buff2Edit = panelBuff:recursiveGetChildById("buff2")
        if buff2Edit and buff2Edit.setText then buff2Edit:setText(storage.buff2 or "") end
        local buff3Edit = panelBuff:recursiveGetChildById("buff3")
        if buff3Edit and buff3Edit.setText then buff3Edit:setText(storage.buff3 or "") end
      end
    end
  end)

  if saveCurrentCharProfile then saveCurrentCharProfile() end
  return true
end

storage.charProfiles = storage.charProfiles or {}
local cfg = storage.charProfiles
if cfg.autoLoad == nil then cfg.autoLoad = true end
cfg.newFrom = "blank"

local EXCLUDED_KEYS = {
  charProfiles = true, killedCreatures = true, battleTracking = true,
  deathPotionTimer = true, timeKitPill = true, bijuuTimer = true,
  iconPos = true, widgetPos = true, hudManagerState = true, hudPanelPos = true,
  id = true, _configs = true, _macros = true, _icons = true, _panels = true, _hotkeys = true
}

local function isInternalKey(k)
  return EXCLUDED_KEYS[k] or (type(k) == "string" and k:sub(1, 1) == "_")
end

local function deepCopy(val, seen)
  if type(val) == "function" or type(val) == "userdata" then return nil end
  if type(val) ~= "table" then return val end
  seen = seen or {}
  if seen[val] then return nil end
  seen[val] = true
  local copy = {}
  for k, v in pairs(val) do
    local c = deepCopy(v, seen)
    if c ~= nil then copy[k] = c end
  end
  seen[val] = nil
  return copy
end

local function normalizeNick(name)
  if type(name) ~= "string" then return "" end
  return name:trim():lower()
end

local function getCurrentCharName()
  local ok, n = pcall(function() return g_game.getCharacterName() end)
  if ok and type(n) == "string" and n:trim() ~= "" then return n:trim() end
  local p = g_game and g_game.getLocalPlayer and g_game.getLocalPlayer()
  if p and p.getName then
    local n2 = p:getName()
    if n2 and n2:trim() ~= "" then return n2:trim() end
  end
  return ""
end

local DIR = ""
do
  local ok, d = pcall(function()
    return "/bot/" .. modules.game_bot.contentsPanel.config:getCurrentOption().text .. "/storage/"
  end)
  if ok then DIR = d end
  pcall(function()
    if DIR ~= "" and not g_resources.directoryExists(DIR) then g_resources.makeDir(DIR) end
  end)
end

local function fileFor(nick)
  local safe = normalizeNick(nick):gsub("[^%w_%-]", "_")
  return DIR .. "perfil_" .. safe .. ".json"
end

local function snapshot()
  local snap = {}
  for k, v in pairs(storage) do
    if not isInternalKey(k) then
      local c = deepCopy(v)
      if c ~= nil then snap[k] = c end
    end
  end
  return snap
end

local function readProfileFile(nick)
  local path = fileFor(nick)
  if DIR == "" or not g_resources.fileExists(path) then return nil end
  local ok, res = pcall(function() return json.decode(g_resources.readFileContents(path)) end)
  if ok and type(res) == "table" and type(res.data) == "table" then return res end
  return nil
end

local lastWritten = ""
local function writeProfileFile(nick, force)
  if DIR == "" or not nick or nick == "" then return false end
  local ok, str = pcall(function()
    return json.encode({ nick = nick, updatedAt = os.date("%d/%m %H:%M"), data = snapshot() }, 2)
  end)
  if not ok or type(str) ~= "string" then return false end
  local cmp = str:gsub('"updatedAt"%s*:%s*"[^"]*"', "")
  if not force and cmp == lastWritten then return true end
  local w = pcall(function() g_resources.writeFileContents(fileFor(nick), str) end)
  if w then lastWritten = cmp end
  return w
end

saveCurrentCharProfile = function()
  local cur = getCurrentCharName()
  if cur ~= "" and DIR ~= "" then return writeProfileFile(cur, true) end
  return false
end

local function applyData(data)
  for k, v in pairs(data or {}) do
    if not isInternalKey(k) then storage[k] = deepCopy(v) end
  end
  if type(storage.UP) == "string" and storage.UP:lower():find("magia em area") then storage.UP = "" end
  if type(storage.buff3) == "string" and storage.buff3:lower():trim() == "buff 3" then storage.buff3 = "" end
  storage._macros = storage._macros or {}
  storage._icons = storage._icons or {}
  storage._configs = storage._configs or {}
end

local loadedNick = ""
local initialChar = getCurrentCharName()

local function loginProfile(nick)
  if nick == "" or DIR == "" then return end
  loadedNick = normalizeNick(nick)
  local prof = readProfileFile(nick)
  if prof then
    if cfg.autoLoad ~= false then applyData(prof.data) end
  else
    applyData({})
  end
  storage.charProfiles = cfg
  lastWritten = ""
  writeProfileFile(nick, true)
end

loginProfile(initialChar)

macro(2000, function()
  local cur = getCurrentCharName()
  local curNorm = normalizeNick(cur)
  if curNorm == "" or curNorm == loadedNick then return end
  loginProfile(cur)
  schedule(150, function() reload() end)
end)

macro(5000, function()
  if loadedNick == "" or cfg.autoLoad == false then return end
  local cur = getCurrentCharName()
  if normalizeNick(cur) ~= loadedNick then return end
  writeProfileFile(cur, false)
end)

for _, tabName in ipairs({"Main", "Cave", "Target", "Utils", "Hotkeys", "Perfil"}) do
  setDefaultTab(tabName)
end

local lblTitle = UI.Label("[ PERFIS DE PERSONAGEM ]")
lblTitle:setColor("#00ff88")
lblTitle:setFont("verdana-11px-rounded")

local lblCharInfo = UI.Label("Personagem: " .. (initialChar ~= "" and initialChar or "Desconectado"))
lblCharInfo:setColor("#ffd700")
lblCharInfo:setFont("small-9px")

local lblInfo = UI.Label("Multi-client ativo | Novo char = zerado.")
lblInfo:setColor("#cccccc")
lblInfo:setFont("small-9px")

local swAutoLoad = UI.createWidget("BotSwitch", parent)
swAutoLoad:setText("Auto-carregar ao logar")
swAutoLoad:setOn(cfg.autoLoad ~= false)
swAutoLoad:setHeight(20)
swAutoLoad:setMarginTop(4)
swAutoLoad.onClick = function(w)
  cfg.autoLoad = not (cfg.autoLoad ~= false)
  w:setOn(cfg.autoLoad)
  if saveCurrentCharProfile then saveCurrentCharProfile() end
end

UI.Separator()

-- ==========================================
-- SELECAO DE PERSONAGENS (APLICACAO DIRETA NO PAINEL)
-- ==========================================
local lblSelectChar = UI.Label("Seleção de personagens:")
lblSelectChar:setColor("#f0d9b5")
lblSelectChar:setFont("verdana-11px-rounded")
lblSelectChar:setMarginTop(4)

local selectedPreset = LOBO_PRESETS_PERSONAGENS[1]
if storage.lastPresetName then
  for _, p in ipairs(LOBO_PRESETS_PERSONAGENS) do
    if p.nome == storage.lastPresetName then selectedPreset = p break end
  end
end

local rootWidget = g_ui.getRootWidget()
local oldPicker = rootWidget and rootWidget:recursiveGetChildById("loboPresetPickerWindow")
if oldPicker then oldPicker:destroy() end

local pickerWindow = rootWidget and setupUI([[
Panel
  id: loboPresetPickerWindow
  size: 264 366
  visible: false
  background-color: #241a16
  border-width: 1
  border-color: #ff66cc
  padding: 6
  focusable: true
  draggable: true

  Label
    id: title
    text: Selecionar Personagem
    anchors.top: parent.top
    anchors.horizontalCenter: parent.horizontalCenter
    color: #ff88dd
    font: verdana-11px-bold

  TextEdit
    id: searchInput
    anchors.top: title.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 5
    height: 20
    placeholder: Buscar personagem...

  ScrollablePanel
    id: listPanel
    anchors.top: searchInput.bottom
    anchors.left: parent.left
    anchors.right: scrollBar.left
    anchors.bottom: closeBtn.top
    margin-top: 5
    margin-right: 4
    margin-bottom: 5
    padding: 2
    background-color: #17100d
    border-width: 1
    border-color: #5c384e
    layout:
      type: verticalBox
      spacing: 2
    vertical-scrollbar: scrollBar

  VerticalScrollBar
    id: scrollBar
    anchors.top: listPanel.top
    anchors.bottom: listPanel.bottom
    anchors.right: parent.right
    step: 22

  Button
    id: closeBtn
    text: Fechar
    anchors.bottom: parent.bottom
    anchors.right: parent.right
    width: 82
    height: 20
    background-color: #3a1922
    border-width: 1
    border-color: #cc3333
    color: #ff7777
]], rootWidget)

local function rebuildPresetList(filterText)
  if not pickerWindow then return end
  local listPanel = pickerWindow.listPanel
  listPanel:destroyChildren()
  local q = (filterText or ""):lower():trim()

  for _, preset in ipairs(LOBO_PRESETS_PERSONAGENS) do
    if q == "" or preset.nome:lower():find(q, 1, true) then
      local btn = g_ui.createWidget("Button", listPanel)
      btn:setHeight(20)
      btn:setText(preset.nome)
      btn:setFont("small-9px")
      pcall(function() btn:setBackgroundColor("#2c1d18") end)
      if selectedPreset and selectedPreset.nome == preset.nome then
        btn:setColor("#66ff99")
      else
        btn:setColor("#f5e6d8")
      end
      btn.onClick = function()
        selectedPreset = preset
        pickerWindow:hide()
        applyLoboPreset(preset)
        info("[LoboScripts] Preset aplicado: " .. preset.nome)
        schedule(150, function() reload() end)
      end
    end
  end
end

if pickerWindow then
  pickerWindow:breakAnchors()
  pickerWindow:setPosition({ x = 340, y = 120 })
  pcall(function() pickerWindow.closeBtn:setImageSource("") end)
  pickerWindow.closeBtn.onClick = function() pickerWindow:hide() end
  pickerWindow.searchInput.onTextChange = function(widget, text)
    rebuildPresetList(text)
  end
end

local btnOpenPicker = setupUI([[
Button
  id: btnBuscarPreset
  text: Buscar
  height: 24
  margin-top: 3
  font: verdana-11px-rounded
  color: #ffe6f7
  background-color: #3a192e
  border-width: 1
  border-color: #ff66cc
]], parent)

if btnOpenPicker then
  pcall(function() btnOpenPicker:setImageSource("") end)
  btnOpenPicker.onClick = function()
    if not pickerWindow then return end
    if pickerWindow:isVisible() then
      pickerWindow:hide()
    else
      pickerWindow.searchInput:setText("")
      rebuildPresetList("")
      pickerWindow:show()
      pickerWindow:raise()
      pickerWindow:focus()
    end
  end
end

UI.Separator()

local profilesListPanel = setupUI([[
Panel
  layout:
    type: verticalBox
    fit-children: true
]], parent)

local function listProfiles()
  local res = {}
  local ok, files = pcall(function() return g_resources.listDirectoryFiles(DIR) end)
  if not ok or type(files) ~= "table" then return res end
  for _, f in ipairs(files) do
    if f:match("^perfil_.*%.json$") then
      local okr, p = pcall(function() return json.decode(g_resources.readFileContents(DIR .. f)) end)
      if okr and type(p) == "table" and p.nick then
        table.insert(res, { nick = p.nick, updatedAt = p.updatedAt or "", file = DIR .. f })
      end
    end
  end
  table.sort(res, function(a, b) return normalizeNick(a.nick) < normalizeNick(b.nick) end)
  return res
end

local lastListHash = ""
local function refreshProfilesUI(force)
  local curChar = getCurrentCharName()
  lblCharInfo:setText("Personagem: " .. (curChar ~= "" and curChar or "Desconectado"))

  local list = listProfiles()
  local hash = curChar .. "|" .. #list
  for _, item in ipairs(list) do hash = hash .. "|" .. item.nick .. ":" .. item.updatedAt end
  if not force and hash == lastListHash then return end
  lastListHash = hash

  profilesListPanel:destroyChildren()
  lblInfo:setText("Perfis salvos: " .. #list .. " (novo = default)")

  if #list == 0 then
    local emptyLbl = UI.Label("Nenhum perfil salvo ainda.", profilesListPanel)
    emptyLbl:setColor("#888888")
    emptyLbl:setFont("small-9px")
    return
  end

  for idx, item in ipairs(list) do
    local isCurrent = normalizeNick(curChar) ~= "" and normalizeNick(curChar) == normalizeNick(item.nick)
    local card = setupUI([[
Panel
  height: 36
  margin-top: 3
  background-color: #241c14
  border-width: 1
  border-color: #4f3c2b
  padding: 2

  Label
    id: lblNick
    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.right
    height: 13
    font: small-9px
    color: #ffffff

  Button
    id: btnLoad
    text: Carregar
    anchors.bottom: parent.bottom
    anchors.left: parent.left
    anchors.right: btnDel.left
    margin-right: 3
    height: 16
    font: small-9px
    color: #66ff99

  Button
    id: btnDel
    text: X
    anchors.bottom: parent.bottom
    anchors.right: parent.right
    width: 22
    height: 16
    font: small-9px
    color: #ff6666
]], profilesListPanel)

    card.lblNick:setText(idx .. ". " .. item.nick .. (isCurrent and "*" or "") .. " (" .. item.updatedAt .. ")")
    if isCurrent then
      card.lblNick:setColor("#00ff88")
      card:setBorderColor("#00ff88")
    end

    card.btnLoad.onClick = function()
      local prof = readProfileFile(item.nick)
      if not prof then return end
      if loadedNick ~= "" then writeProfileFile(getCurrentCharName(), true) end
      applyData(prof.data)
      lastWritten = ""
      writeProfileFile(getCurrentCharName(), true)
      info("[LoboScripts] Perfil copiado para o personagem atual: " .. item.nick)
      schedule(150, function() reload() end)
    end

    card.btnDel.onClick = function()
      pcall(function() g_resources.deleteFile(item.file) end)
      if normalizeNick(item.nick) == loadedNick then lastWritten = "" end
      refreshProfilesUI(true)
    end
  end
end

refreshProfilesUI(true)

macro(4000, function()
  refreshProfilesUI(false)
end)

local function findTabBar(w, depth)
  if not w or depth > 6 then return nil end
  if w.getTabs and w.addTab then return w end
  local ok, kids = pcall(function() return w:getChildren() end)
  if not ok or not kids then return nil end
  for _, c in ipairs(kids) do
    local r = findTabBar(c, depth + 1)
    if r then return r end
  end
  return nil
end

local function widenBotWindow()
  pcall(function()
    local gb = modules and modules.game_bot
    local botWin = gb and gb.botWindow
    if not botWin then return end

    local bar = findTabBar(botWin, 0)
    local tabs = bar and bar:getTabs() or {}

    local neededTabsWidth = 0
    for _, t in ipairs(tabs) do
      pcall(function() t:setPaddingLeft(3) end)
      pcall(function() t:setPaddingRight(3) end)
      pcall(function() t:setMarginLeft(1) end)
      pcall(function() t:setMarginRight(0) end)
      neededTabsWidth = neededTabsWidth + (t:getWidth() or 34) + 1
    end

    local targetWinWidth = math.max(botWin:getWidth(), neededTabsWidth + 5)
    if targetWinWidth > botWin:getWidth() then
      botWin:setWidth(targetWinWidth)
      local parentCol = botWin:getParent()
      if parentCol and parentCol:getWidth() < targetWinWidth then
        parentCol:setWidth(targetWinWidth)
      end
    end
  end)
end

schedule(150, widenBotWindow)
schedule(600, widenBotWindow)
schedule(1500, widenBotWindow)