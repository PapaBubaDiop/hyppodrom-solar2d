-----------------------------------------------------------------------------------------
--
-- scene.menu.lua
--
-----------------------------------------------------------------------------------------
-- Variables local to scene
-- Requirements
local composer = require "composer"
local lang = require( "scene.lang" )
local prefs = require( "scene.prefs" )
local scene = composer.newScene()

local x0 = display.contentCenterX
local y0 = display.contentCenterY
local w0 = display.actualContentWidth
local h0 = display.actualContentHeight

local hBottom = y0 + h0/2
local hTop = h0>600 and y0 - h0/2 + 20 or y0 - h0/2


local ground
local bestButton, helpButton, playButton, levelButton
local sound   -- button back to menu

local items = {} 
local ticks = 0
local tRun = nil


local touchSoundFlag = 0
local touchFlag = 0


local function runTimer()
  ticks = ticks + 1
  for i= 1, #items do
    local img = items[i]
    local a = (i%7)*0.03 
    local x = math.sin(ticks*(0.08+a))*2
    local y = math.cos(ticks*(0.15+a))*2
    local a = math.cos(ticks*(0.15+a))*8
    img.x = x
    img.y = y
    img.rotation = a
  end
end


local function initTimer()
  ticks = 0
  tRun = timer.performWithDelay( 75, runTimer, 0 )
end


local function toPlay(butt)
  local options = {
    effect = "fade", time = 500,
    params = {
      level = butt.id
    }
  } 
  composer.gotoScene( "scene.level", options )
end




local function toHelpView()
  local options = {
    effect = "fade", time = 500,
    params = {
        levelKey = 1,
    }
  } 
  composer.gotoScene( "scene.help", options )
end


local function tapHelp()
  if touchFlag==0 then
    touchFlag=1
    helpButton.xScale=1.5
    helpButton.yScale=1.5
    transition.to( helpButton, { time=200, xScale=1, yScale=1, 
      transition=easing.outBounce, onComplete=toHelpView } )
  end
end

local function toPlayView()
  local options = {
    effect = "fade", time = 500,
  } 
  composer.gotoScene( "scene.play", options )
end


local function label(view, text, size)
  for i=1,3 do
    for j=1,3 do  
      local t = display.newText(view, text, i-2, j-4, prefs.fname,  size)
      t:setFillColor( 0, 0.7 )
    end
  end
  local t = display.newText(view, text, 0, -2, prefs.fname,  size)
  t:setFillColor( 1, 0.95 )
 
end



local function tapPlay()
  if touchFlag==0 then
    touchFlag=1
    playButton.xScale=1.5
    playButton.yScale=1.5
    transition.to( playButton, { time=200, xScale=1, yScale=1, 
      transition=easing.outBounce, onComplete=toPlayView } )
  end
end


local function toLevelView()
  local options = {
    effect = "fade", time = 500,
  } 
  composer.gotoScene( "scene.level", options )
end



local function tapLevel()
  if touchFlag==0 then
    touchFlag=1
    levelButton.xScale=1.5
    levelButton.yScale=1.5
    transition.to( levelButton, { time=200, xScale=1, yScale=1, 
      transition=easing.outBounce, onComplete=toLevelView } )
  end
end


local function toBestView()

  local options = {
    effect = "fade", time = 500,
    params = {
        imeaKey = prefs.imea,
    }
  } 
  composer.gotoScene( "scene.best", options )
end

local function tapBest()
  if touchFlag==0 then
    touchFlag=1
    prefs.soundStep()
    bestButton.xScale=1.5
    bestButton.yScale=1.5
    transition.to( bestButton, { time=200, xScale=1, yScale=1, 
    transition=easing.outBounce, onComplete=toBestView } )
  end
end


local function turnSound()
  local s = prefs.turnSound() and 46 or 45
  soundButton.fill = { type="image", filename= "Assets/a_"..s..".png" }
  prefs.soundStep()
  touchSoundFlag = 0
end

local function tapSound()
  if touchSoundFlag==0 then
    touchSoundFlag=1
    soundButton.xScale=1.5
    soundButton.yScale=1.5
    transition.to( soundButton, { time=200, xScale=1, yScale=1, 
      transition=easing.outBounce, onComplete=turnSound } )
  end
end


local function addTop()
  local top =  display.newGroup()
  ground:insert(top)
  top.y = -h0/2 + 70

  local soundGroup = display.newGroup()
  top:insert(soundGroup)
  soundGroup.x = w0/2 - 44

  local shadow = display.newRoundedRect(soundGroup, 0,3, 53, 53, 14 )
    shadow.fill = { 0, 0.25 }
 
  soundButton =  display.newRect(soundGroup, 0,0, 53, 53 )
  local s = prefs.soundOff() and 46 or 45
  soundButton.fill = { type="image", filename= "Assets/a_"..s..".png" }
   
  bestButton = display.newGroup()
  bestButton.x = -w0/2 + 44
  top:insert(bestButton)
  local shadow = display.newRoundedRect(bestButton, 0,3, 53, 53, 11 )
  shadow.fill = { 0, 0.25 }

  local bestImg = display.newImageRect(bestButton, "Assets/a_44.png", 53, 53)
 

 
  
  playButton = display.newGroup()
  ground:insert(playButton)
  local bb = display.newGroup()
  playButton:insert(bb)
  playButton.y = -90
  local shadow = display.newImageRect(bb, "Assets/a_20.png", 130, 60)
  shadow.y = 7
  shadow.alpha = 0.3
  local img = display.newImageRect(bb, "Assets/a_47.png", 148, 60 )
 -- table.insert(items, bb ) 


  levelButton = display.newGroup()
  ground:insert(levelButton)
  local shadow = display.newImageRect(levelButton, "Assets/a_20.png", 130, 60)
  shadow.y = 3
  shadow.alpha = 0.3
  local img = display.newImageRect(levelButton, "Assets/a_49.png", 148, 60 )
  label(levelButton, "Levels", 25)
  levelButton.y = 0
  

  helpButton = display.newGroup()
  ground:insert(helpButton)
  local shadow = display.newImageRect(helpButton, "Assets/a_20.png", 130, 60)
  shadow.y = 3
  shadow.alpha = 0.3
  local img = display.newImageRect(helpButton, "Assets/a_49.png", 148, 60 )
  label(helpButton, "Help", 25)
  helpButton.y = 60

 
end

 

local function initGround()
  ground = display.newGroup()
  ground.x = x0
  ground.y = y0
  local sky = display.newImageRect(ground, "Assets/bg_1.png", w0, h0 )

  local back = display.newImageRect(ground, "Assets/bg_3.png", w0, w0+w0 )
  back.y = h0>=w0*2 and (h0 - w0*2)/2 or 0

  addTop()
  touchFlag = 0
end


function scene:create( event )
  display.setStatusBar( display.HiddenStatusBar )
--  lang.initLanguage()
  print("menu create initLanguage")
end

function scene:show( event )
  local phase = event.phase

  if phase == "will" then
    touchFlag = 1
    initGround()
    initTimer()
  end

  if phase == "did" then
    bestButton:addEventListener("tap", tapBest)
    helpButton:addEventListener("tap", tapHelp)
    levelButton:addEventListener("tap", tapLevel)
    playButton:addEventListener("tap", tapPlay)
    soundButton:addEventListener("tap", tapSound)
  end
end


function scene:hide( event )
  local phase = event.phase
  if phase == "will" then
    timer.cancel( tRun ) 
    soundButton:removeEventListener("tap", tapSound)
    bestButton:removeEventListener("tap", tapBest)
    helpButton:removeEventListener("tap", tapHelp)
    playButton:removeEventListener("tap", tapPlay)
    levelButton:removeEventListener("tap", tapLevel)
 
    ground.isVisible = false
  end

  if phase == "did" then

 

    display.remove( ground )
    ground = nil
 
    composer.removeScene( "scene.menu" )
  end
end

scene:addEventListener("create")
scene:addEventListener("show")
scene:addEventListener("hide")


return scene
