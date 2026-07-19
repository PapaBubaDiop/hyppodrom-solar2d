-----------------------------------------------------------------------------------------
--
-- main.lua
--
-----------------------------------------------------------------------------------------

-- Your code here

local composer = require( "composer" )
local lang = require( "scene.lang" )
local prefs = require( "scene.prefs" )


local function initParams()
-- 	display.setStatusBar( display.HiddenStatusBar )
    prefs.loadPrefs()
    lang.initLanguage()
end

initParams() 

composer.gotoScene( "scene.menu" )

