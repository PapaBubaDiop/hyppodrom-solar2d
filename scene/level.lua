-----------------------------------------------------------------------------------------
--
-- scene.menu.lua
--
-- there 6 buttons with bounce animation effects 
-- 4 play buttons to go to scene.game 
-- 1 best button to go to scene.best
--
-- 1 sound button to change sound volume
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
local escapeButton

local butt = {} 

local items = {} 
local ticks = 0
local tRun = nil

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

local function tapGame(event)
  if touchFlag==0 then
    local b = event.target
    local i = b.id
    print("level=", i)
    if prefs.getRank(i)>=0 then 
      touchFlag = i
      prefs.level = i
      prefs.soundStep()
      event.target.xScale=1.2
      event.target.yScale=1.2
      transition.to( b, { time=440, xScale=1, yScale=1, 
          transition=easing.outBounce, 
          onComplete=function()
            composer.gotoScene( "scene.play")
          end
        })
    end
  end
end



local function tapEscape(event)
  if touchFlag==0 then
      touchFlag = i
      prefs.soundStep()
      escapeButton.xScale=1.2
      escapeButton.yScale=1.2
      transition.to( escapeButton, { time=440, xScale=1, yScale=1, 
          transition=easing.outBounce, 
          onComplete=function()
            composer.gotoScene( "scene.menu")
          end
        })
  end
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
    prefs.soundBlip()
    bestButton.xScale=1.5
    bestButton.yScale=1.5
    transition.to( bestButton, { time=200, xScale=1, yScale=1, 
    transition=easing.outBounce, onComplete=toBestView } )
  end
end


local function turnSound()
  nosound.isVisible = prefs.turnSound()
  touchSoundFlag = 0
end

local function tapSound()
  if touchSoundFlag==0 then
    touchSoundFlag=1
    sound.xScale=1.5
    sound.yScale=1.5
    transition.to( sound, { time=200, xScale=1, yScale=1, 
      transition=easing.outBounce, onComplete=turnSound } )
  end
end


local function addTop()
   
  escapeButton = display.newGroup()
  escapeButton.x = -w0/2 + 44
  escapeButton.y = -h0/2 + 70
  ground:insert(escapeButton)
  local shadow = display.newRoundedRect(escapeButton, 0,3, 53, 53, 14 )
  shadow.fill = { 0, 0.25 }
 
  local bestImg = display.newImageRect(escapeButton, "Assets/a_12.png", 53, 53)
  local bImg = display.newImageRect(escapeButton, "Assets/a_21.png", 27, 27 )
  

 end


local function addButtons()
 
  local v = display.newGroup()
  ground:insert( v )

--local dx = {45, 44, 43, 42, 41, 41, 40, 40, 39, 38}
--local x = {37, 5, -56, -27, 30, 18, -5, 54, 65, 59}
--local y = {222, 171, 130, 86, 57, 13, -38, -79, -126, -173}
 
local dx = {53, 53,  53,   52,  52, 51, 51,  50, 49, 48,  47, 46}
local x = {21, -65,   0,   70, -83,  8, 75, -54,  5, 59, -70, 0}
local y = {200, 164, 129, 125, 85, 68, 63, 25, 9, -28, -38, -56}
 
  for i2=1, 12 do
    local i = 13-i2
    local s1 = display.newGroup()
    s1.id = i
    butt[i] = s1
    v:insert(s1)

    local rank = prefs.getRank(i)
    local pts = prefs.getScore(i)
    local name = 36
    if rank>=0 then 
      name = 40 + rank
    end
    if pts>=500 then
      name = 34
    end 
    s1.x = x[i]
    s1.y = y[i]-20 
    if rank == 0 then 
      s1.xScale = 1.1
      s1.yScale = 1.1
      
    end



    local r = display.newRect(s1, 0, 34, dx[i]+4, dx[i]+4)
  --  local t = display.newText(movesPanel, "moves", 0, -14, prefs.fname, 13)
    r.fill = { type="image", filename= "Assets/a_33.png" }
    r.alpha = 0.25
  
  
    print("level=", level, "pts =", pts)
    if pts>=500 then 
      local r = display.newGroup()
      s1:insert(r)

     local r1 = display.newRoundedRect(r, 0, 0, 40, 20, 10 )
      r1.fill = { 0.6, 0.3, 0.1, 0.5}
 
   --   local r2 = display.newRect(r, 0, 0, dx[i]-16, dx[i]-16 )
    --  r2.fill = { type="image", filename= "Assets/a_35.png" }
    local t1 = display.newText(r, pts, 0, 0, prefs.fname, 15)
     t1.fill = { 1, 0.95, 0.05}
 
      table.insert(items, r ) 
    end  

      local r = display.newRect(s1, 0, 30, dx[i], dx[i] )
    r.fill = { type="image", filename= "Assets/a_"..name..".png" }

  end

end



local function initGround()
  ground = display.newGroup()
--  local back = display.newImageRect(ground, "Assets/a_44.png", 320, 692 )
 local back = display.newImageRect(ground, "Assets/bg_17.png", w0, h0 )
  ground.x = x0
  ground.y = y0
  addButtons()
  addTop()
  touchFlag = 0
end


function scene:show( event )
  local phase = event.phase

  if phase == "will" then
    touchFlag = 1
    initGround()
    initTimer()
  end

  if phase == "did" then
    escapeButton:addEventListener("tap", tapEscape)
    for i=1, #butt do 
      butt[i]:addEventListener("tap", tapGame)
    end
  end
end


function scene:hide( event )
  local phase = event.phase
  if phase == "will" then
    timer.cancel( tRun ) 
    escapeButton:removeEventListener("tap", tapEscape)
    for i=1, #butt do 
      butt[i]:removeEventListener("tap", tapGame)
    end
    ground.isVisible = false
  end

  if phase == "did" then
    display.remove( ground )
    ground = nil
    composer.removeScene( "scene.level" )
  end
end

scene:addEventListener("show")
scene:addEventListener("hide")


return scene
