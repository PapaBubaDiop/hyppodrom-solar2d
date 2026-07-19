-----------------------------------------------------------------------------------------
--
-- lang.lua
--
-- 
-----------------------------------------------------------------------------------------


local M = {}
M = {
  lang = "en"
}


function M.initLanguage()
  local supportedLanguages = {} 
  supportedLanguages["en"] = true 
  supportedLanguages["de"] = true 
  supportedLanguages["ru"] = true 

  local deviceLanguage = system.getPreference( "locale", "language" )
  if supportedLanguages[ deviceLanguage ] then
    M.lang = deviceLanguage
  end

 --  M.lang = "ru"
end

 
function M.trans(phrase)
  local translations =
  {
  ["keep"] =
  {
    ["en"] = "keep scoring",
    ["de"] = "keep scoring",
    ["ru"] = "набирай очки"
  },
 ["level1"] =
  {
    ["en"] = "Level Easy",
    ["de"] = "Level Easy",
    ["ru"] = "Легкий уровень"
  },
 ["level2"] =
  {
    ["en"] = "Level Hard",
    ["de"] = "Level Normal",
    ["ru"] = "Сложный уровень"
  },
 ["level3"] =
  {
    ["en"] = "Level Hard",
    ["de"] = "Level Hard",
    ["ru"] = "уровень профи"
  },
 ["shape1"] =
  {
    ["en"] = "Move knights in L-shape",
    ["de"] = "move knights in L-shape",
    ["ru"] = "ходи конями буквой Г"
  },
 ["shape2"] =
  {
    ["en"] = "3 color knights mode",
    ["de"] = "3 color knights mode",
    ["ru"] = "Теперь 3 цвета"
  },
 ["shape3"] =
  {
    ["en"] = "got 4 color knights",
    ["de"] = "got 4 color knights",
    ["ru"] = "Бонусы за цвет"
  },
 ["hiscore"] =
  {
    ["en"] = "New hiscore",
    ["de"] = "New hiscore",
    ["ru"] = "Новый рекорд"
  },
  ["passed"] =
  {
    ["en"] = "Game is over!",
    ["de"] = "Game is over!",
    ["ru"] = "Игра окончена!"
  },
  ["best1"] =
  {
    ["en"] = "Today Best",
    ["de"] = "Today Best",
    ["ru"] = "рекорд дня"
  },
  ["tips"] =
  {
    ["en"] = "Remove all knights\the same color\nfor opening lock",
    ["de"] = "Убери всех коней\nодного цвета\nдля открытия замка",
    ["ru"] = "Убери всех коней\nодного цвета\nдля открытия замка"
  },
  ["rank"] =
  {
    ["en"] = "Rank",
    ["de"] = "Rank",
    ["ru"] = "Место"
  },
 
  ["NoNetwork"] =
  {
    ["en"] = "oops\nNo Network",
    ["de"] = "oops\nNo Network",
    ["ru"] = "упс\nНет интернета"
  },
  ["Connect"] =
  {
    ["en"] = "Connecting\nto the game center...",
    ["de"] = "Connecting\nto the game center...",
    ["ru"] = "Жди\nспрашиваю игровой сервер"
  },
 

}
 
  return translations[phrase][M.lang]
end


return M
