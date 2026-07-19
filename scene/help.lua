-- Requirements
local composer = require "composer"
local lang = require( "scene.lang" )
local prefs = require( "scene.prefs" )
local obj = require "scene.libObj"
local scene = composer.newScene()

local rows = obj.rows
local cols = obj.cols
local nums = cols*rows

local x0 = display.contentCenterX
local y0 = display.contentCenterY
local w0 = display.actualContentWidth
local h0 = display.actualContentHeight
local dx = math.round(w0/(cols+1))
local dy = dx
local y00 = y0

local finalGround
local escapeButton, sound, nosound   
local ground, board, top, hand
local makeMove

local move = 0


local level =  1
local hh= {12,1,5,8,1,8,15,18,21,18,22,13,25,14,10,19,19,
            8,3,6,24,13,9,20,20,23,23,16,4,7,14,7,6,17,17,
            8,8,11,11,18,18,7,2,13,7,16,16,13,} 


local places = {}          
local cells = {}          

local sourceIndex = 0
local targetIndex = 0

local ticks = 0
local tRun = nil

local touchSoundFlag=0
local touchFlag=0
local touchExitFlag = 0

local score = 0


local function   bulk()
  local s = {0.3, 0.5, 0.7, 1.2,1.4, 1.6}
  for i = 1, #cells do
    local cell = cells[i]
    local dt = 250 + 20*math.random(20)
    local sx =  s[math.random(#s)]
    cell.xScale=sx
    cell.yScale=sx
    transition.to( cell, { time=dt, xScale=1, yScale=1, 
      transition=easing.outBounce } )
  end
  prefs.soundStep()
end

local clr = {49,47,48,42,}

local function initCell(color, xx)
  local rCell = display.newGroup()
  local c = clr[color]
  local s2 = display.newImageRect(rCell, "Assets/a_"..c..".png", xx-7, xx-7 )
  return rCell
end



local function initBoard()
  board.x = x0
  board.y = y00
  local w1 = cols*dx
  local h1 = rows*dx

  local b = display.newRect( board, 0, 0, dx*(cols+1), dx*(cols+1))
  b.fill = { type="image", filename="Assets/bg_14.png" }

  for j = 1,rows do
    for k = 1,cols do
      local i = k + (j-1)*cols
      local x = (k-0.5-cols/2)*dx
      local y = (1+rows-j-0.5-rows/2)*dy
      places[i] = {x=x,y=y}
    end
  end
 
  for i = 1,nums do
    local x = places[i].x
    local y = places[i].y 
    local j = obj.board[i]
    if j>0 then
      local p = obj.items[j]
      local cell = initCell(p, dx)
      cell.x = x 
      cell.y = y
      board:insert(cell)
      cells[j] = cell
    else
      cells[j] = nil
    end
  end
end





local function addTopButtons()
  local dh2 = h0/2 - y0
  top = display.newGroup()
  top.x = x0 
  top.y = 48 - dh2*0.5
  ground:insert(top)

  escapeButton = display.newGroup()
  top:insert(escapeButton)
  escapeButton.x =  -w0/2 + 32
  escapeButton.y =  0
  local r = display.newGroup()
  escapeButton:insert(r)
  local s2 = display.newImageRect(r, "Assets/bg_47.png", 53, 53 )
  local s2 = display.newImageRect(r, "Assets/bg_44.png", 44, 44 )





  sound = display.newGroup()
  top:insert(sound)
  sound.x =  w0/2 - 32 
  local s2 = display.newImageRect(sound, "Assets/bg_39.png", 53, 53 )
  nosound = display.newImageRect(sound, "Assets/butt_4.png", 60, 60 )
  nosound.isVisible = prefs.sound==0
  nosound.alpha = 0.65
 
 

  local t = display.newText(top, lang.trans("help2"), 0, 0, prefs.fname,  17)
  t:setFillColor( 0, 0.55 )
 

 

end

local function initGround()
  ground = display.newGroup()
  local sky = display.newImageRect(ground, "Assets/bg_51.png", w0, h0 )
  sky.x = x0
  sky.y = y0
  board = display.newGroup()
  ground:insert(board)
  score = 0

  touchExitFlag = 0

  obj.initLevel(level)
  addTopButtons()
  initBoard()
  hand = display.newGroup()
  board:insert(hand)
  local h2 = display.newImageRect(hand, "Assets/hand_2.png", 100, 100 )
  h2.x = 16
  h2.y = 16
  bulk()
end

local function rank()
  local s = {200, 300, 400, 500, 600, 700}
  local m = 0
  for i=1, #s do 
    if score<s[i] then
      return m 
    end
    m = m + 1
  end
  return m
end


local function renderNewRank()
  local r = 100
  local m = 5
  local n = 5
  
  for k = 1,m do
    local a = (k-0.5-n/2)*0.5
    local f = display.newImageRect(finalGround, "Assets/cab_7.png", 53, 53)
    local x = math.sin(a)*r 
    local y = -30 - math.cos(a)*r
    f.x = x 
    f.y = y
    f.rotation = a*180/3.1415 
    if k==m then 
      prefs.soundStar(1)
      f.xScale = 4
      f.yScale = 4
      transition.to( f, { time=700, xScale = 1, yScale = 1, transition = easing.outBounce } )
    else
      f.xScale = 1.35+k*0.15
      f.yScale = 1.35+k*0.15
      transition.to( f, { time=100*k, xScale = 1, yScale = 1, transition = easing.outBounce } )
    end
  end
end

local function renderStars()
  local r = 100
  local n = 5
  for k = 1,n do
    local a = (k-0.5-n/2)*0.5
    local f = display.newImageRect(finalGround, "Assets/sab_7.png", 53, 53)
    local x = math.sin(a)*r 
    local y = -30 - math.cos(a)*r
    f.x = x 
    f.y = y
    f.rotation = a*180/3.1415 
    f.alpha = 0.75
  end
end

local function renderPlayAgain()
  local img = 23
  local fc = display.newImageRect(finalGround, "Assets/p_"..img..".png", 200, 200)
  fc.y = 0
  local q = lang.trans("help")
  local t1 = display.newText(finalGround, q, 0, dx*(rows/2), prefs.fname, 21)
    t1:setFillColor( 0.6, 0.35, 0.1 )

  renderStars()
end


local function afterRenderFinal()
  touchFlag = 100
  renderNewRank()
end

local function renderFinalGround()
  finalGround = display.newGroup()
  board:insert(finalGround)
  local fc = display.newImageRect(finalGround, "Assets/bg_14.png", dx*cols+dx, dx*(rows+1.5))
  fc.y = 10
  local b = display.newRoundedRect( finalGround, 0, 0, dx*cols+28, dx*(rows+1.5), 7)
  b.fill = { type="image", filename="Assets/bg_3.png" }
end


local function showFinal()
  prefs.soundStar(5)
  
  ticks = 1 
  renderFinalGround()
  renderPlayAgain()
  finalGround.y = 720
  transition.to( finalGround, { time=500, y = 0, 
    transition = easing.inBounce,  onComplete=afterRenderFinal } )
end

local function checkEnd()
  if touchExitFlag == 1 then
    return 
  end


  if obj.checkEnd() then
    showFinal() 
  else
    touchFlag = 0
    hand:toFront()

    timer.performWithDelay(200, makeMove)
  end
end

local function  removeCell(k)
  local color = obj.removeCell(k)

  score = score + 1
  display.remove( cells[k] )

  return true
end


local function  moveCellVert(cell)
  if touchExitFlag == 1 then
    return 
  end
  local k = sourceIndex
  local j = targetIndex
  local x = cells[k].x
  local y = cells[k].y


  removeCell(k) 
   display.remove( cells[j] )
  local c = obj.flip(j)
 --   print("flip k,j, c=", k, j, c)

  local cell = initCell(c, dx)
  cell.x = x 
  cell.y = y
  board:insert(cell)
  cells[j] = cell
 
  touchFlag = 0
  hand:toFront()
  cell.xScale = -1.5
  cell.yScale = 1.5

  transition.to( cell, { time=250, xScale = 1, yScale = 1, transition=easing.outBounce,
         onComplete = makeMove} )
end

local function  moveCell()
  local cell1 = cells[sourceIndex ]
  local cell2 = cells[targetIndex]
  prefs.soundStep()
  touchFlag = sourceIndex
  cell1:toFront()
  hand:toFront()

  transition.to( hand, { time=100, x=cell2.x+16,  } )
  transition.to( cell1, { time=100, x=cell2.x,  } )
  transition.to( hand, { delay=110, time=200, y=cell2.y+16, transition=easing.inQuad } )
  transition.to( cell1, { delay=130, time=180, y=cell2.y, transition=easing.inQuad,
    onComplete = moveCellVert } )
end


local function  growCell(k, j)
    sourceIndex = k
    targetIndex = j

    local cell1 = cells[sourceIndex]

    transition.to( cell1, { time=300, xScale = 1.4, yScale=1.4, transition=easing.outBounce, 
      onComplete=moveCell } )

end


local function findCell(idx, x, y)
  local dmax = 0.5*dx*dx
  local jmax = 0
  for i = 1,nums do
    if i~=idx and obj.items[i]>0 then 
      local c = cells[i]
      local d = (x - x0 - c.x)*(x - x0 - c.x) + (y - y00 - c.y)*(y - y00 - c.y)
      if d<dmax then
        dmax = d
        jmax = i 
      end 
    end
  end
  return jmax 
end

local function findBoard(x, y)
  local dmax = 0.5*dx*dx
  local jmax = 0
  for i = 1,nums do
    local c = places[i]
    local d = (x - x0 - c.x)*(x - x0 - c.x) + (y - y00 - c.y)*(y - y00 - c.y)
    if d<dmax then
      dmax = d
      jmax = i 
    end 
  end
  return jmax 
end

local function expandCell(d) 
  for i = 1,nums do
    if obj.items[i]>0 then
      if i==d then 
        cells[i]:toFront()
        cells[i].xScale = 1.4
        cells[i].yScale = 1.4
      else 
        cells[i].xScale = 1
        cells[i].yScale = 1
      end 
    end
  end
end



function makeHandMove()
  if touchExitFlag == 1 then
    return 
  end

  if move>=#hh then
    showFinal() 
  else
    local i = hh[move+1]
    local d = hh[move+2]
    move = move+2
    growCell(i, d)
  end
end

function makeMove()
  if touchExitFlag == 1 then
    return 
  end
  if move>=#hh then
    showFinal() 
  else
    local i = hh[move+1]
    local d = hh[move+2]
    transition.to( hand, { time=150, x=cells[i].x+16, y=cells[i].y+16, 
      transition=easing.outQuad,
      onComplete=makeHandMove } )
  end
end


local function toEscapeView()
  composer.gotoScene( "scene.play", {  params = { level = 0} })
end

local function tapEscape()
  if touchExitFlag==0 then
    touchExitFlag = 1
    prefs.soundStep()
    escapeButton.xScale=1.5
    escapeButton.yScale=1.5
    transition.to( escapeButton, { time=200, xScale=1, yScale=1, 
    transition=easing.outBounce, onComplete=toEscapeView } )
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

local function runTimer()
  ticks = ticks + 1
end

local function initTimer()
  ticks = 0
  tRun = timer.performWithDelay( 50, runTimer, 0 )
end

function scene:show( event )

  print("WARNING: show event"..event.phase)
  local phase = event.phase
  if phase == "will" then
    initGround()
    initTimer()
  end
  if phase == "did" then
    sound:addEventListener("tap", tapSound)
    escapeButton:addEventListener("tap", tapEscape)
    touchFlag = 0
    timer.performWithDelay( 500, makeMove )
  end
end

function scene:hide( event )
  local phase = event.phase
  if phase == "will" then
    timer.cancel( tRun ) 
    sound:removeEventListener("tap", tapSound)
    escapeButton:removeEventListener("tap", tapEscape)
  elseif phase == "did" then
    display.remove( top )
    display.remove( board )
    display.remove( ground )
    for i=1, nums do
      cells[i] = nil
    end
    ground = nil
    composer.removeScene( "scene.help" )
  end
end

scene:addEventListener("show")
scene:addEventListener("hide")
return scene
