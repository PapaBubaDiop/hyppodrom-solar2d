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

local finalGround, levelButton
local ground, board, scape
local onTap, tapContinue, afterDrop
local movesTitle, scoreTitle, countTitle, countImage, countBoard


local level = prefs.level

local images = {"b_0",  "b_5", "a_0", "a_8", "a_0", "b_7",  "b_0",}
local places = {}    

local scores = {}
local targets = {0,0,0}
local colors = {1,2,3}
local tgStars = {}

local cells = {}          

local sourceIndex = 0
local targetIndex = 0
local indexStars = 1
local stars = {}
local ticks = 0
local tRun = nil

local touchFlag = 1

local function refreshScore()
  local ps = prefs.getScore(level)
   scoreTitle.text = obj.score.."/"..ps
  scoreTitle.shadow.text =  obj.score.."/"..ps
  transition.to( scoreTitle, { time=100, yScale = 0.5,
    onComplete = function()
      prefs.soundStar(1)
      transition.to( scoreTitle, { time=300, yScale = 1,
      transition = easing.outBounce })
    end 
  })
end

local function refreshMoves()
  movesTitle.text = obj.moves
  transition.to( movesTitle, { time=100, xScale = 0.5, yScale = 0.5,
    onComplete = function()
      prefs.soundStep()
      transition.to( movesTitle, { time=300, xScale = 1, yScale = 1,
      transition = easing.outBounce })
    end 
  })
end

local function initCell(color, xx, num)
  local rCell = display.newGroup()
  if color>0 then
    local c = images[color]
    local b2 = display.newImageRect(rCell, "Assets/a_10.png", xx+2, xx+2 )
    local s2 = display.newImageRect(rCell, "Assets/"..c..".png", xx-3, xx-3 )
    b2.isVisible = false
    rCell.back = b2
  end
  return rCell
end


local function addStars(x, y, s)
  for j=1,s do
    k = indexStars
    indexStars = indexStars + 1
    if indexStars>#stars then 
      indexStars = 1
    end
    stars[k].j = 75
    stars[k].x = x - 5 + math.random(10)
    stars[k].y = y - 5 + math.random(10)
    stars[k].t = -5 + 2*math.random(4)
    local r = 4 + math.random(3)
    local a = math.random(62)*0.1
        
    stars[k].u = r * math.cos(a)
    stars[k].v = -r * math.sin(a)
    stars[k].img.isVisible = true
    stars[k].img.alpha = 1
    stars[k].img.x = stars[k].x
    stars[k].img.y = stars[k].y
    stars[k].img:toFront() 
  end
end

local function initStars()
  for i=1,25  do
    local drop = display.newGroup()
    ground:insert(drop)
    local j =  "star.png" 
    local dz = dx*0.75
    local s = display.newImageRect(drop, "Assets/"..j, dz, dz )
    drop.isVisible = false
    stars[i] = {img= drop, j=0, x=0, y=0, u = 0, v=0, t=0}
  end
end


local function initBoard()
  board.x = 0
  board.y = 10

  for j = 1,rows do
    for k = 1,cols do
      local i = k + (j-1)*cols
      local x = (k-0.5-cols/2)*dx
      local y = (1+rows-j-0.5-rows/2)*dy
      local fc = display.newImageRect(board, "Assets/bg_2.png", dx, dx)
      fc.alpha = 0.15
      fc.x = x
      fc.y = y
      places[i] = fc
    end
  end

  for i = 1,nums do
    local x = places[i].x
    local y = places[i].y 
    local j = obj.board[i]
    if j>0 then
      local p = obj.items[j]
      local cell = initCell(p, dx, j)
      cell.x = x 
      cell.y = y
      board:insert(cell)
      cells[j] = cell
    else
      cells[j] = nil
    end
  end
end

local function setupLevels()
  obj.initLevel(level)
  if level==1 then 
    images = {"b_0",  "b_5", "b_11", "a_3", "a_0", "b_7",  "b_0",}
    colors = {1,2,3}
  end
  if level==2 then 
    images = {"b_0",  "b_1", "a_0", "a_3", "a_0", "a_8",  "b_0",}
    colors = {1,2,0,0,3,0}
  end
  if level==3 then 
    images = {"b_0",  "b_1", "b_10", "a_3", "a_0", "a_8",  "a_8", "a_7",}
    colors = {1,2,3,0,0,0}
  end
  if level==4 then 
    images = {"b_2",  "b_1", "b_11", "a_3", "a_0", "a_8",  "a_0", "a_0", "a_7",}
    colors = {1,2,3,0,0,0}
  end
  if level==5 then 
    images = {"b_1",  "b_0", "b_6", "a_3", "a_0", "a_2",  "a_2", "a_1", "a_8",}
    colors = {1,2,3,0,0,0}
  end
  if level==6 then 
    images = {"b_0",  "b_1", "b_11", "a_3", "a_8", "b_7",  "b_0",}
    colors = {1,2,3}
  end
  if level==7 then 
    images = {"b_0",  "b_1", "b_9", "a_3", "",  "", "a_8", }
    colors = {1,2,3}
  end
  if level==8 then 
    images = {"b_0",  "b_5", "b_12", "a_3", "",  "", "a_8", }
    colors = {1,2,3}
  end
 if level>8 then 
    images = {"b_0",  "b_5", "b_11", "a_3", "a_1",  "", "a_8", }
    colors = {1,2,3}
  end

end


local function initGround()
  ground = display.newGroup()
  local sky = display.newImageRect(ground, "Assets/bg_16.png", w0, h0 )
  ground.x = x0
  ground.y = y0
  board = display.newGroup()
  ground:insert(board)

  board.isFocused = 0
  board.isVisible = false
  local r = display.newRect(board, 0, 0, 290, 300  )
  r.fill = { 0.15, 0.15, 0.16 }     

 
  scape = display.newGroup()
  ground:insert(scape)
  local f = display.newImageRect(scape, "Assets/a_14.png", 304, 420)
 
  scape.y = 0
  scape.isVisible = false

  levelButton = display.newGroup()
  scape:insert(levelButton)
  levelButton.x = 110
  levelButton.y = -164
  local r = display.newRoundedRect(levelButton, 1, 2, 49, 49, 12 )
  r.fill = { 0, 0.24 }    
   local r = display.newRect(levelButton, 0,0, 48, 48 )
  r.fill = { type="image", filename= "Assets/a_12.png"}
  local t = display.newText(levelButton, level, 0, 0, prefs.fname, 25)
  t:setFillColor( 0, 0.7 )
  local t = display.newText(levelButton, level, 0, -2, prefs.fname, 25)
  t:setFillColor( 0.97, 0.92, 0.7 )
  local r = display.newRect(levelButton, 20,-20, 27, 27 )
  r.fill = { type="image", filename= "Assets/stop_3.png"}


  local movesPanel = display.newGroup()
  scape:insert(movesPanel)
  movesPanel.x = -111
  movesPanel.y = -165
  local r = display.newRoundedRect(movesPanel, 0,0, 55, 55, 3 )
     r.fill = { type="image", filename= "Assets/a_16.png"}
 --r.fill = { 0.51, 0.26, 0.16 }     
  local t = display.newText(movesPanel, "moves", 0, -14, prefs.fname, 13)
  t:setFillColor( 0.97, 0.92, 0.7 )
  movesTitle = display.newText(movesPanel, "", 0, 6, prefs.fname, 29)
  movesTitle:setFillColor( 0.98, 0.96, 0.89 )

  local targetPanel = display.newGroup()
  scape:insert(targetPanel)
  targetPanel.x = 1
  targetPanel.y = -164


  countBoard = display.newGroup()
  scape:insert(countBoard)
  countBoard.x = -dx*2 - 3
  countBoard.y = dx * 3 + 12
  countImage =display.newRect(countBoard, 0, 0, 40, 40 )
  countImage.fill = { type="image", filename= "Assets/b_4.png"}
  local r = display.newRoundedRect(countBoard, 13, 13, 19, 17, 8 )
  r.fill = { 1, 0.7 }
 
  countTitle =  display.newText(countBoard, "", 13, 13, prefs.fname, 15)
  countTitle:setFillColor( 0.4, 0.2, 0.1 )
  countBoard.isVisible = false


  local r = display.newRect(targetPanel, 0,0, 155, 58 )
    r.fill = { type="image", filename= "Assets/a_15.png"}

  for i=1, 3 do 
    local panel = display.newGroup()
    targetPanel:insert(panel)
    panel.x = 44*(i-2) 
    local b = display.newRect( panel, -2, -1, 34, 34)
    local c = images[i]
    b.fill = { type="image", filename= "Assets/"..c..".png"}
    local r = display.newRoundedRect(panel, 11, 13, 19, 17, 6 )
    r.fill = { 1, 0.7 }
    local t = display.newText(panel, "12", 11, 13, prefs.fname, 15)
    t:setFillColor( 0.4, 0.2, 0.08 )
    tgStars[i] = display.newRect( panel, 7, 7, 29, 29)
    tgStars[i].fill = { type="image", filename= "Assets/b_4.png"}
    tgStars[i].isVisible = false
    scores[i] = t
    targets[i] = obj.getTarget(i)
    t.text = targets[i] 
  end
 
  local s = display.newGroup()
  ground:insert(s)
  s.y = -244
  local r = display.newRoundedRect(s, 0, 3, 159, 50, 25 )
  r.fill = { 0, 0.4 }
  local ts = obj.score
  local ps = prefs.getScore(level)
  local img = display.newImageRect(s, "Assets/a_54.png", 155, 46 )

  local txt = { parent=s, x=28, y= 2,
        text= ts.."/"..ps, align= "left", width = 100, 
        font=prefs.fname, fontSize=21}
  local shadow = display.newText(txt)
  shadow:setFillColor(  0, 0.7 )
  local txt = { parent=s, x=28, y= 0,
        text= ts.."/"..ps, align= "left", width = 100, 
        font=prefs.fname, fontSize=21}
  scoreTitle = display.newText(txt)
  scoreTitle:setFillColor( 1, 0.98, 0.9 )
  scoreTitle.shadow = shadow
 
  touchFlag = 5
  for i=1, nums do
    cells[i] = nil 
  end
  initBoard() 
  initStars()
end


local function renderFinalGround(rate, score, win)
  finalGround = display.newGroup()
  ground:insert(finalGround)
  local b = display.newRect( finalGround, 0, 0, w0, h0)
  b:setFillColor( 0, 0.64 )
  local b = display.newRect( finalGround, 0, 0, 250, 250)
  b.fill = { type="image", filename= "Assets/a_22.png"}

  local title = display.newGroup()
  finalGround:insert(title)
  title.y = -125
  local img = display.newImageRect(title, "Assets/a_9.png", 170, 53 )
  img.y = 4
  img.alpha = 0.3
  local img = display.newImageRect(title, "Assets/a_11.png", 170, 53 )
  local ts = "level "..level
 
  local t = display.newText(title, ts, 0, -3, prefs.fname, 19)
  t:setFillColor( 0, 0.3 )
  local t = display.newText(title, ts, 0, -5, prefs.fname, 19)
  t:setFillColor( 1, 0.98, 0.9 )
  local c1 = rate<1 and 23 or 25 
  local img1 = display.newImageRect(finalGround, "Assets/a_"..c1..".png", 64, 64 )
  img1.alpha = rate<1 and 0.7 or 1
  img1.x = -62
  img1.y = -51
  img1.rotation = -10
 
  local c1 = rate<2 and 23 or 25 
  local img1 = display.newImageRect(finalGround, "Assets/a_"..c1..".png", 72, 72 )
  img1.alpha = rate<2 and 0.7 or 1
  img1.x = 0
  img1.y = -60
  img1.rotation = 0
 
  local c1 = rate<3 and 23 or 25 
  local img1 = display.newImageRect(finalGround, "Assets/a_"..c1..".png", 66, 66 )
  img1.alpha = rate<3 and 0.7 or 1
  img1.x = 62
  img1.y = -51
  img1.rotation = 10

  if win then 
    local t = display.newText(finalGround, "score", 0, -10, prefs.fname, 17)
    t:setFillColor( 0.3, 0.15, 0.05 )
    local t = display.newText(finalGround, score, 0, 15, prefs.fname, 31)
    t:setFillColor( 0.4, 0.2, 0.08 )
  else 
    local t = display.newText(finalGround, "Clinch!", 0, -10, prefs.fname, 17)
    t:setFillColor( 0.3, 0.15, 0.05 )
    local t = display.newText(finalGround, "No score", 0, 15, prefs.fname, 31)
    t:setFillColor( 0.4, 0.2, 0.08 )
  end
  continueButton = display.newGroup()
  finalGround:insert(continueButton)
  continueButton.y = 75

  continueButton:addEventListener("tap", tapContinue)
 
 
  local fc = display.newImageRect(continueButton, "Assets/bg_9.png", 90, 53)
  local t = display.newText(continueButton, "Ok", 0, -2, prefs.fname, 27)
  t:setFillColor( 0.3, 0.15, 0.05 )
  local t = display.newText(continueButton, "Ok", 0, -4, prefs.fname, 27)
  t:setFillColor( 1 )
end


local function showFinal(win)
  local rate, score = obj.getStars(targets)
  if win==false then 
    rate = 0
    score = 0
  end
  prefs.saveGame(level,rate,score)
  if win then 
    prefs.soundStar(4)
  else    
    prefs.soundStar(1)
  end
  ticks = 1 
  renderFinalGround(rate, score, win)
  finalGround.y = 720
  touchFlag = 200
  transition.to( finalGround, { time=500, y = 0, transition = easing.outBounce })
end


local function checkEnd() 
  print("obj.moves", obj.moves, "level", level)
  if obj.moves<1 then 
    showFinal(true)
  else
    if obj.checkMoves() then
      touchFlag = 0
    else
      showFinal(false)
    end

  end
end


local function decItem(color)
  local cols = colors[color]
  local t = targets[cols] - 1
  obj.addScore(t)
  refreshScore()
  if t==0 then 
    prefs.soundStar(4)
    addStars(0, -150, 7)
  end
  scores[cols].text = t>0 and t or ""
  scores[cols].xScale = 0.4
  scores[cols].yScale = 0.4

  tgStars[cols].isVisible = t<1
  targets[cols] = t
  transition.to( scores[cols], {time=200, xScale = 1, yScale = 1, transition = easing.outBounce})
 end


local function  removedCell(k,j)
  local color = obj.removedCell(k,j)
  local  lastColor, countColor = obj.getCount() 
  local name = images[lastColor]
  countImage.fill = { type="image", filename= "Assets/"..name..".png"}
  countTitle.text = countColor
  countBoard.isVisible = true
  if level==4 and color==3 then 
    prefs.soundDrop()
    for i=1,2 do
      targets[i] = obj.getTarget(i)
      scores[i].text =  targets[i]
    end
  end

  decItem(color)


  if level==5 and color==3 then 
     prefs.soundDrop()
     return 1
  end


  return 0
end



local function addRow(j)
  obj.addRow(j)
  for i=1,nums do 
    display.remove( cells[i] )
  end

  for i = 1, rows do
    for k = 1, cols do
    local idx = k + (i-1)*cols
    local b = obj.board[idx]
    local color = obj.items[b]
    local cell = initCell(color, dx, b)
    local x = places[idx].x
    local y = places[idx].y  
 
    board:insert(cell)
    cells[b] = cell
 
    cell.x = x 
    cell.y = i>=j and y - dx or y
    transition.to( cell, {time=200+i*30, y=y, transition = easing.outBounce,
    onComplete = function()
      if idx==nums then 
        afterDrop()
      end
    end
    })
    end
  end
end



local function addLine(k)
  obj.addLine(k)
  for j = 1, rows do
    local idx = k + (j-1)*cols
    local b = obj.board[idx]
    local color = obj.items[b]
    local cell = initCell(color, dx, b)
    local x = places[idx].x
    local y = places[idx].y  
 
    board:insert(cell)
    cells[b] = cell
 
    cell.x = x 
    cell.y = -200
    transition.to( cell, {time=200+j*30, y=y, transition = easing.outBounce,
    onComplete = function()
      if j==rows then 
        afterDrop()
      end
    end
    })
  end
end


local function clearRow(j, color)
  prefs.soundStar(2)
  for k = 1, cols do
      local b = obj.board[k + (j-1)*cols]
      local cell = cells[b]
      local x = cell.x
      local y = cell.y
      transition.to( cell, {time=100+k*20, xScale=1.5, yScale=1.5,
        onComplete = function()
          transition.to( cell, {time=300+k*50, xScale=0.25, yScale=0.25, alpha=0.25, rotation = 10,
            onComplete = function()
              addStars(x, y, 4)
              prefs.soundStep()
              decItem(color)
          cell.isVisible = false
          if k == cols then  
            addRow(j)
          end
        end
        })
    end 
  })
  end 

end


local function clearLine(k, color)
  prefs.soundStar(2)
  for j = 1, rows do
      local b = obj.board[k + (j-1)*cols]
      local cell = cells[b]
      local x = cell.x
      local y = cell.y
      transition.to( cell, {time=100+j*20, xScale=1.5, yScale=1.5,
    onComplete = function()
       transition.to( cell, {time=300+j*50, xScale=0.25, yScale=0.25, alpha=0.25, rotation = 10,
        onComplete = function()
          addStars(x, y, 4)
          prefs.soundStep()
          decItem(color)
          display.remove( cell )
          if j == rows then  
            addLine(k)
          end
        end
        })
    end 
  })
  end 
end


local function addDrop()
  local arr = obj.addDrop()
  local n = #arr
  if n==0 then 
    return
  end
  local c = arr[n]
  local j = obj.board[c]
  local color = obj.items[j]

  local cell = initCell(color, dx, j)
  local x = places[c].x
  local y = places[c].y  
 
  board:insert(cell)
  cells[j] = cell
 
  cell.x = x 
  cell.y = y - dx
  prefs.soundDrop()
 
  for i=1, n do 
    local c = arr[i]
    local j = obj.board[c]
    local y = places[c].y
    transition.to( cells[j], { time=200+i*20, y=y, transition = easing.outBounce,
      onComplete = function()
     if i==n then 
          afterDrop()
        end
      end
    })
  end
end





local function clearGold(k)
  prefs.soundStar(3)
  local b = obj.board[k]
  local cell = cells[b]
  local x = cell.x
  local y = cell.y
  obj.removeGold(k) 
  display.remove( cell )
  for i = 1,6 do 
    local golds = display.newImageRect(ground, "Assets/coin_1.png", 25, 25 )
    golds.x = x + math.random( -5,5 )
    golds.y = y + math.random( -10,10 )
    local y2 = y - math.random( 100, 135 )
    local x2 = math.random( -50, 50 )
    transition.to( golds, {time=400, delay=150*(i-1), x=x + x2, y = y2, 
      rotation = 90, transition = easing.outQuad,
      onComplete = function()
        prefs.soundStep()
        transition.to( golds, {time=560, x=x + x2*2, y = 400, rotation = 200,
        transition = easing.inQuad, onComplete = function()
          display.remove( golds )
          end
          })
        end
      })
  end
  local name = images[obj.goldNumber]
  local gold = display.newImageRect(ground, "Assets/"..name..".png", dx, dx )
  gold.x = x
  gold.y = y



  transition.to( gold, {time=300, yScale=1.2, xScale=1.2, transition = easing.outQuad,
    onComplete = function()
           prefs.soundDrop()
    
       transition.to( gold, {time=230, xScale = 0.75, alpha = 0.2, yScale = 0.75,
        transition = easing.inQuad, onComplete = function()
          addStars(x, y, 3)
          decItem(3)
          display.remove( gold )
          addDrop()
          end
        })
    end 
  })
end




function afterDrop()
  local l, color = obj.checkLines()
  if l>0 then 
    clearLine(l, color)
  else
    local r, color = obj.checkRows()
    if r>0 then 
      clearRow(r, color)
    else
      g = obj.checkGold()
      if g>0 then 
        clearGold(g)
      else
        if  obj.findFreeCell()>0 then 
          addDrop()
        else
          checkEnd()
        end
      end
    end
  end
end



local function  moveCellVert(cell)

 
  local k = sourceIndex
  local j = targetIndex
  local d = removedCell(k,j) 
  refreshMoves()
  refreshScore()

  local x = cells[k].x
  local y = cells[k].y
   transition.to( cells[k], {time=200, xScale=1.1, yScale=1.1, transition = easing.outBounce,})
    
  transition.to( cells[j], {time=240, xScale=1.2, yScale=1.2, 
    alpha=0.5, transition = easing.inBounce,
    onComplete = function()
        display.remove( cells[j] )
       transition.to( cells[k], {time=200, xScale=1, yScale=1, transition = easing.outBounce,
        onComplete = function()
          addStars(x, y, 4)
          if d>0 then 
              display.remove( cells[k] )
          end
          addDrop()
        end
        })
    end 
  })
end

local function  moveCell(k, j)
  local cell1 = cells[k]
  local cell2 = cells[j]
  sourceIndex = k
  targetIndex = j
  prefs.soundStep()
  touchFlag = k
  transition.to( cell1, { time=250, x=cell2.x, y=cell2.y, xScale=0.5, yScale= 0.5,
    onComplete = moveCellVert } )
end


local function findHyppo(x, y)
  local dmax = 0.5*dx*dx
  local jmax = 0
  for i = 1,nums do
    if obj.items[i]>3 then 
      local c = cells[i]
      local d = (x - c.x)*(x  - c.x) + (y - c.y)*(y - c.y)
      if d<dmax then
        dmax = d
        jmax = i 
      end 
    end
  end
  return jmax 
end


local function findCell(idx, x, y)
  local dmax = 0.5*dx*dx
  local jmax = 0
  for i = 1,nums do
    if i~=idx and obj.items[i]>0 then 
      local c = cells[i]
      local d = (x - c.x)*(x  - c.x) + (y - c.y)*(y - c.y)
      if d<dmax then
        dmax = d
        jmax = i 
      end 
    end
  end
  return jmax 
end


local function hideFires() 
  for i = 1,nums do
    if obj.items[i]>0 then
        cells[i].back.isVisible = false
    end
  end
end

local function expandCell(d, s) 
  for i = 1,nums do
    if i~=s then 
    if obj.items[i]>0 then
      if i==d or i == s then 
        cells[i].xScale = 1.4
        cells[i].yScale = 1.4
      else 
        cells[i].xScale = 1
        cells[i].yScale = 1
      end 
    end
    end
  end
end

local function setFires(i)
   obj.setFires(i)
   for k = 1, #cells do
      if obj.getFires(k)>0 then 
        cells[k].back.isVisible = true
      end
   end
end 


function onTap( event )
 --   print("phase =", event.phase, "touchFlag=", touchFlag)
  if touchFlag>0 then
    return 
  end
  if event.phase == "began" then
    local i = findHyppo(event.x-x0, event.y-y0)
  --  print("phase =", event.phase, "cell=", i)
    display.getCurrentStage():setFocus( board, i )
    board.isFocused = i
    if i>0 then 
      board.xpo = cells[i].x
      board.ypo = cells[i].y
      cells[i]:toFront()
      setFires(i)
      cells[i].xScale = 1.4
      cells[i].yScale = 1.4
    end
  elseif  event.phase == "moved"  then
    local i = board.isFocused
    if i>0 then 
      cells[i].x = event.x - x0
      cells[i].y = event.y - y0
      local d = findCell(i, event.x-x0, event.y-y0)
      if obj.checkJump(i, d) then
        expandCell(d, i) 
      else 
        expandCell(0, i) 
      end
    end 

  elseif ( event.phase == "ended" or event.phase == "cancelled" ) then
    display.getCurrentStage():setFocus( board, nil )
    expandCell(0) 
    local i = board.isFocused
    
    hideFires()
      if i>0 then 
      cells[i].xScale = 1
      cells[i].yScale = 1
      board.isFocused = 0
      touchFlag = 1
      local d = findCell(i, event.x-x0, event.y-y0)
      if obj.checkJump(i, d) then
        moveCell(i, d)
      else
        prefs.soundOops()
        cells[i].x = board.xpo 
        cells[i].y = board.ypo
        touchFlag = 0
      end 
    end
  end
end

local function tapEscape()
  if touchFlag==0 then
    touchFlag = 1
    prefs.soundStep()
    levelButton.xScale=1.5
    levelButton.yScale=1.5
    transition.to( levelButton, { time=200, xScale=1, yScale=1, 
    transition=easing.outBounce, onComplete=function()
      composer.gotoScene( "scene.menu" )
    end
    })
  end
end


function tapContinue()
-- close target
  if touchFlag==100 then
    touchFlag = 3
    ticks = 0 
    prefs.soundStar(2)
    continueButton.xScale = 1.4
    continueButton.yScale = 1.4
    board.isVisible = true
    scape.isVisible = true
    transition.to( continueButton, { time=350, xScale=1, yScale=1, 
      onComplete=function()
        continueButton:removeEventListener("tap", tapContinue)
        display.remove( targetGround )
        touchFlag = 0
      end
    })
  end

-- close final
  if touchFlag==200 then
    touchFlag = 3
    ticks = 0 
    prefs.soundStep()
    continueButton.xScale = 1.4
    continueButton.yScale = 1.4
    transition.to( continueButton, { time=350, xScale=1, yScale=1, 
      onComplete=function()
        continueButton:removeEventListener("tap", tapContinue)
        display.remove( finalGround )
        composer.gotoScene( "scene.best" )
      end
    })
  end
end

local function  renderStars()
  local dt = 5.0
  for i= 1, #stars do
    if stars[i].j>0 then 
      local img = stars[i].img
      stars[i].x = stars[i].x + dt * stars[i].u
      stars[i].y = stars[i].y + dt * stars[i].v
   --   stars[i].v = stars[i].v + dt * 0.33
      img.x = stars[i].x
      img.y = stars[i].y
      stars[i].j = stars[i].j - 1
      if stars[i].j<20  then 
        img.alpha = img.alpha*stars[i].j*0.05
      end
      img.rotation = stars[i].t * stars[i].j * 2
      img.isVisible = stars[i].j>0
    end
  end
end

local function  renderFires()

  for i = 1, nums do
    if obj.getFires(i)>0 then 
      cells[i].back.alpha = (1.5 + math.sin(ticks*1.0)) * 0.3
    end
  end
end


local function showLevel1(tg)

  local img = display.newImageRect(tg, "Assets/a_3.png", 44, 44 )
  img.x = -65
  img.y = -50
  local img = display.newImageRect(tg, "Assets/b_0.png", 44, 44 )
  img.x = 30
  img.y = -50
  local img = display.newImageRect(tg, "Assets/b_5.png", 44, 44 )
  img.x = 70
  img.y = -50
  local t = display.newText(tg, "eats", -15, -50, prefs.fname, 17)
  t:setFillColor( 0.4, 0.2, 0.1 )


  local img = display.newImageRect(tg, "Assets/b_11.png", 44, 44 )
  img.x = -60
  img.y = 20
  local img = display.newImageRect(tg, "Assets/coin_1.png", 44, 44 )
  img.x = 60
  img.y = 20

  local t = display.newText(tg, "drops to", 0, 20, prefs.fname, 17)
  t:setFillColor( 0.4, 0.2, 0.1 )
end



local function showLevel2(tg)
   local img = display.newImageRect(tg, "Assets/a_8.png", 44, 44 )
  img.x = -65
  img.y = -50
 local img = display.newImageRect(tg, "Assets/a_0.png", 44, 44 )
  img.x = 30
  img.y = -50
  local img = display.newImageRect(tg, "Assets/b_1.png", 44, 44 )
  img.x = 75
    img.y = -50
  local t = display.newText(tg, "eats", -15, -50, prefs.fname, 17)
  t:setFillColor( 0.4, 0.2, 0.1 )


  local img = display.newImageRect(tg, "Assets/a_0.png", 44, 44 )
  img.x = -50
  img.y = 20

  local img = display.newImageRect(tg, "Assets/b_0.png", 44, 44 )
  img.x = 50
  img.y = 20
  local t = display.newText(tg, "eats", 0, 20, prefs.fname, 17)
  t:setFillColor( 0.4, 0.2, 0.1 )
end





local function showLevel3(tg)

   local img = display.newImageRect(tg, "Assets/a_8.png", 44, 44 )
  img.x = -65
  img.y = -50
 local img = display.newImageRect(tg, "Assets/b_0.png", 44, 44 )
  img.x = 30
  img.y = -50
 local img = display.newImageRect(tg, "Assets/b_1.png", 44, 44 )
  img.x = 70
  img.y = -50
   local t = display.newText(tg, "eats", -15, -50, prefs.fname, 17)
  t:setFillColor( 0.4, 0.2, 0.1 )

   local img = display.newImageRect(tg, "Assets/b_10.png", 44, 44 )
  img.x = -60
  img.y = 20
  local img = display.newImageRect(tg, "Assets/coin_1.png", 44, 44 )
  img.x = 60
  img.y = 20

  local t = display.newText(tg, "drops to", 0, 20, prefs.fname, 17)
  t:setFillColor( 0.4, 0.2, 0.1 )

  
end




local function showLevel4(tg)

   local img = display.newImageRect(tg, "Assets/a_0.png", 44, 44 )
  img.x = -65
  img.y = -50
 local img = display.newImageRect(tg, "Assets/b_2.png", 44, 44 )
  img.x = 30
  img.y = -50
 local img = display.newImageRect(tg, "Assets/b_1.png", 44, 44 )
  img.x = 70
  img.y = -50
    local t = display.newText(tg, "eats", -15, -50, prefs.fname, 17)
  t:setFillColor( 0.4, 0.2, 0.1 )

  local img = display.newImageRect(tg, "Assets/a_0.png", 44, 44 )
  img.x = -65
  img.y = 20

  local img = display.newImageRect(tg, "Assets/b_11.png", 44, 44 )
  img.x = 70
  img.y = 20
 local t = display.newText(tg, "drops aims", 5, 20, prefs.fname, 17)
  t:setFillColor( 0.4, 0.2, 0.1 )  
end


local function showLevel5(tg)

  local m = images[8]

   local img = display.newImageRect(tg, "Assets/"..m..".png", 44, 44 )
  img.x = -65
  img.y = -50
 local img = display.newImageRect(tg, "Assets/b_1.png", 44, 44 )
  img.x = 30
  img.y = -50
   local m = images[3]
 local img = display.newImageRect(tg, "Assets/"..m..".png", 44, 44 )
  img.x = 70
  img.y = -50
    local t = display.newText(tg, "eats", -15, -50, prefs.fname, 17)
  t:setFillColor( 0.4, 0.2, 0.1 )

  local img = display.newImageRect(tg, "Assets/a_8.png", 44, 44 )
  img.x = -65
  img.y = 20
  local m = images[2]

  local img = display.newImageRect(tg, "Assets/"..m..".png", 44, 44 )
  img.x = 30
  img.y = 20
    local m = images[3]

  local img = display.newImageRect(tg, "Assets/"..m..".png", 44, 44 )
  img.x = 70
  img.y = 20
  local t = display.newText(tg, "eats", -15, 20, prefs.fname, 17)
  t:setFillColor( 0.4, 0.2, 0.1 )
end

local function showLevel6(tg)

  local m = images[4]
  local img = display.newImageRect(tg, "Assets/"..m..".png", 44, 44 )
  img.x = -65
  img.y = -50
  local m = images[1]
  local img = display.newImageRect(tg, "Assets/"..m..".png", 44, 44 )
  img.x = 30
  img.y = -50
  local m = images[2]
  local img = display.newImageRect(tg, "Assets/"..m..".png", 44, 44 )
  img.x = 70
  img.y = -50
  local t = display.newText(tg, "eats", -15, -50, prefs.fname, 17)
  t:setFillColor( 0.4, 0.2, 0.1 )


  local m = images[5]
   local img = display.newImageRect(tg, "Assets/"..m..".png", 44, 44 )
  img.x = -60
  img.y = 20
  local m = images[1]
  local img = display.newImageRect(tg, "Assets/"..m..".png", 44, 44 )
  img.x = 60
  img.y = 20

  local t = display.newText(tg, "eats", 0, 20, prefs.fname, 17)
  t:setFillColor( 0.4, 0.2, 0.1 )
end

local function showLevel7(tg)
  local tx = 40

  local m = images[7]
  local img = display.newImageRect(tg, "Assets/"..m..".png", tx, tx )
  img.x = -85
  img.y = -50
  local m = images[1]
  local img = display.newImageRect(tg, "Assets/"..m..".png", tx, tx )
  img.x = 5
  img.y = -50
 local m = images[2]
  local img = display.newImageRect(tg, "Assets/"..m..".png", tx, tx )
  img.x = 45
  img.y = -50
 local m = images[3]
  local img = display.newImageRect(tg, "Assets/"..m..".png", tx, tx  )
  img.x = 85
  img.y = -50
   local t = display.newText(tg, "eats", -35, -50, prefs.fname, 17)
  t:setFillColor( 0.4, 0.2, 0.1 )


  local m = images[3]
   local img = display.newImageRect(tg, "Assets/"..m..".png", tx, tx  )
  img.x = -65
  img.y = 20
  local m = "coin_1"
  local img = display.newImageRect(tg, "Assets/"..m..".png",  tx, tx  )
  img.x = 65
  img.y = 20

  local t = display.newText(tg, "drops", 0, 20, prefs.fname, 17)
  t:setFillColor( 0.4, 0.2, 0.1 )
end

local function showLevel8(tg)

  local m = images[7]
  local img = display.newImageRect(tg, "Assets/"..m..".png", 44, 44 )
  img.x = -65
  img.y = -50
  local m = images[1]
  local img = display.newImageRect(tg, "Assets/"..m..".png", 44, 44 )
  img.x = 65
  img.y = -50
   local t = display.newText(tg, "eats", 0, -50, prefs.fname, 17)
  t:setFillColor( 0.4, 0.2, 0.1 )


  local m = images[7]
   local img = display.newImageRect(tg, "Assets/"..m..".png", 44, 44 )
  img.x = -65
  img.y = 20
  local m = images[3]
  local img = display.newImageRect(tg, "Assets/"..m..".png", 44, 44 )
  img.x = 65
  img.y = 20

  local t = display.newText(tg, "drops", 0, 20, prefs.fname, 17)
  t:setFillColor( 0.4, 0.2, 0.1 )
end

local function showLevel9(tg)

  local m = images[7]
  local img = display.newImageRect(tg, "Assets/"..m..".png", 44, 44 )
  img.x = -65
  img.y = -50
  local m = images[1]
  local img = display.newImageRect(tg, "Assets/"..m..".png", 44, 44 )
  img.x = 65
  img.y = -50
   local t = display.newText(tg, "eats", 0, -50, prefs.fname, 17)
  t:setFillColor( 0.4, 0.2, 0.1 )


  local m = images[7]
   local img = display.newImageRect(tg, "Assets/"..m..".png", 44, 44 )
  img.x = -65
  img.y = 20
  local m = images[3]
  local img = display.newImageRect(tg, "Assets/"..m..".png", 44, 44 )
  img.x = 65
  img.y = 20

  local t = display.newText(tg, "drops", 0, 20, prefs.fname, 17)
  t:setFillColor( 0.4, 0.2, 0.1 )
end





local function showTarget()
  targetGround = display.newGroup()
  ground:insert(targetGround)
  local b = display.newRect( targetGround, 0, 0, w0, h0)
  b:setFillColor( 0, 0.64 )

  local tg = display.newGroup()
  targetGround:insert(tg)

  local b = display.newRect( tg, 0, 0, 250, 250)
  b.fill = { type="image", filename= "Assets/a_22.png"}
  local title = display.newGroup()
  tg:insert(title)
  title.y = -125
  local img = display.newImageRect(title, "Assets/a_9.png", 170, 53 )
  img.y = 4
  img.alpha = 0.3
  local img = display.newImageRect(title, "Assets/a_11.png", 170, 53 )
  local ts = "level "..level
  local t = display.newText(title, ts, 0, -3, prefs.fname, 19)
  t:setFillColor( 0, 0.3 )
  local t = display.newText(title, ts, 0, -5, prefs.fname, 19)
  t:setFillColor( 1, 0.98, 0.9 )

  if level==1 then 
    showLevel1(tg)
  end
  if level==2 then 
    showLevel2(tg)
  end
  if level==3 then 
    showLevel3(tg)
  end
  if level==4 then 
    showLevel4(tg)
  end
  if level==5 then 
    showLevel5(tg)
  end
  if level==6 then 
    showLevel6(tg)
  end
 if level==7 then 
    showLevel7(tg)
  end
  if level==8 then 
    showLevel8(tg)
  end
  if level>8 then 
    showLevel9(tg)
  end
 
  continueButton = display.newGroup()
  tg:insert(continueButton)
  continueButton.y = 79
  continueButton:addEventListener("tap", tapContinue)
  local fc = display.newImageRect(continueButton, "Assets/bg_9.png", 90, 53)
  local t = display.newText(continueButton, "Ok", 0, -2, prefs.fname, 27)
  t:setFillColor( 0.3, 0.15, 0.05 )
  local t = display.newText(continueButton, "Ok", 0, -4, prefs.fname, 27)
  t:setFillColor( 1 )
  tg.y = -1000
  prefs.soundStar(0)
  transition.to( tg, { time=530, y=0, transition=easing.outBounce, 
      onComplete=function() 
        touchFlag = 100
      end
    })

end


local function runTimer()
  ticks = ticks + 1
  renderStars()
  renderFires()
end

local function initTimer()
  ticks = 0
  tRun = timer.performWithDelay( 100, runTimer, 0 )
end


function scene:show( event )
  local phase = event.phase
  if phase == "will" then
    local params = event.params
    setupLevels()
    initGround()
    initTimer()
  end
  if phase == "did" then
    board:addEventListener("touch", onTap)
    levelButton:addEventListener("tap", tapEscape)
 
    refreshMoves()
    refreshScore()
    showTarget()
  end
end


function scene:hide( event )
  local phase = event.phase
  if phase == "will" then
    timer.cancel( tRun ) 
    levelButton:removeEventListener("tap", tapEscape)
   board:removeEventListener("touch", onTap)

  elseif phase == "did" then
    display.remove( board )
    display.remove( ground )
    for i=1, nums do
      cells[i] = nil
    end
    ground = nil
    composer.removeScene( "scene.play" )
  end
end

scene:addEventListener("show")
scene:addEventListener("hide")
return scene
