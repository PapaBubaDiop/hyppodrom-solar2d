
-- Variables local to scene
-- Requirements
local composer = require "composer"
local prefs = require( "scene.prefs" )
local scene = composer.newScene()


local baseUrl = "https://bashurov.net/chess/chess.php?userid="

local ground -- basic background view
local escape   -- button back to menu
local webView


local touchFlag = 0

local x0 = display.contentCenterX
local y0 = display.contentCenterY
local w0 = display.actualContentWidth
local h0 = display.actualContentHeight

local function backToMenu()
  composer.gotoScene( "scene.menu", {  params = { level = 0} })
end

local function backToPlay()
  composer.gotoScene( "scene.play", {  params = { level = 1} })
end

local function gotoMenu()
  prefs.soundStep()

  if touchFlag==0 then
    touchFlag=1
    escape.xScale=1.5
    escape.yScale=1.5
    transition.to( escape, { time=200, xScale=1, yScale=1, 
      transition=easing.outBounce, onComplete=backToMenu } )
  end
end





local function initBest()

  ground = display.newGroup()
 
  local b = display.newImageRect(ground, "Assets/c_0.png", w0, h0 )
  b.x = x0
  b.y = y0

  
  escape = display.newGroup()
  ground:insert(escape)
  escape.x = x0  
  escape.y = h0<y0*2+10 and 50 or 0

  local b = display.newImageRect(escape, "Assets/bg_9.png", 90, 53 )
  local b = display.newImageRect(escape, "Assets/a_21.png", 40, 40 )
  b.x = 2

  escape:addEventListener("tap", gotoMenu)


 

 

end


function scene:show( event )
  local phase = event.phase


  if phase == "will" then

    local params = event.params
 
    initBest()

    local params = event.params
    touchFlag=0

    local userId = prefs.userId
    local jr = math.random(10000)

    local url =  baseUrl .. userId ..  "&jr=" .. jr 
 
    webView = native.newWebView( x0, y0 + 60, w0, h0-120 )
    webView:request(url)
  
print("url=", url)

 
  elseif phase == "did" then
    escape:toFront()

  end
end

function scene:hide( event )
    local sceneGroup = self.view
    local phase = event.phase
    local parent = event.parent

  
    if ( phase == "will" ) then
        webView:removeSelf()  -- line 48
        ground.isVisible = false
        escape:removeEventListener("tap", gotoMenu)
    elseif ( phase == "did" ) then
          -- Code here runs immediately after the scene goes entirely off screen
          display.remove( ground )
          composer.removeScene( "scene.best" )
    end
 end



scene:addEventListener("show")
scene:addEventListener("hide")

return scene


