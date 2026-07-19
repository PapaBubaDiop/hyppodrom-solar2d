-----------------------------------------------------------------------------------------
-- libObj.lua
--

local M = {}
M = {
  cols = 5,
  rows = 5,
  board = {},
  items = {},
  drops = {},
  moves = 25,
  score = 0,
  goldNumber = 0,
}

local numColors = 2
local cols = M.cols
local rows = M.rows
local nums = rows*cols
local fires = {}

local lastColor = 0
local countColor = 0
local level = 1
local linesNumber = {}

local countScore = 2
local bonusScore = 7


local function randomPipe()
    return math.random(numColors)
end

local function findBoard(k)
  for i=1, nums do
    if M.board[i] == k then
      return i 
    end 
  end
  return 0
end


local function checkHorse(i1, i2)
  local k1 = 1 + (i1-1) % cols
  local j1 = 1 + math.floor((i1-1) / cols)
  local k2 = 1 + (i2-1) % cols
  local j2 = 1 + math.floor((i2-1) / cols)
  local w = (k1-k2)*(k1-k2)
  local h = (j1-j2)*(j1-j2)
  return (w==1 and h==4) or (w==4 and h==1) 
end


function M.checkJump(s, k)
  if M.items[s]==0 or M.items[k]==0 then 
     return false
  end 
   if M.items[s]==4 and (M.items[k]~=1 and M.items[k]~=2) then 
     return false
  end
 if M.items[s]==5 and M.items[k]~=1 then 
     return false
  end
 if M.items[s]==7 and (M.items[k]~=1 and M.items[k]~=2 and M.items[k]~=3) then  
     return false
  end
  if M.items[s]==6 and (M.items[k]~=2 and M.items[k]~=5) then 
     return false
  end
  if M.items[s]==8 and (M.items[k]~=1 and M.items[k]~=3) then 
     return false
  end
  if M.items[s]==9 and (M.items[k]~=2 and M.items[k]~=3) then 
     return false
  end

  local i1 = findBoard(s)
  local i2 = findBoard(k)
  return checkHorse(i1, i2)
end



function M.checkMoves()
  for s=1,nums do
    if M.items[s]>3 then
      for k=1,nums do
        if M.checkJump(s, k) then 
          return true
        end
      end
    end
  end
  return false
end


function M.getTarget(k)
  local t = {12,25,2}
  if level==1 then 
    t =  {10,10,6}
  end
  if level==2 then 
    t =  {12,25,2}
  end
  if level==3 then 
    t =  {25,25,25}
  end
  if level==4 then 
    t =  {25,25,8}
  end
  if level==5 then 
    t =  {16,16,3}
  end
 if level==6 then 
    t =  {25,25,10}
  end
  if level==7 then 
    t =  {30,30,25}
  end
  if level==8 then 
    t =  {32,22,22}
  end
  if level>8 then 
    t =  {30,30,30}
  end

  return t[k]
end


function M.addScore(t)
  M.score = M.score + countScore
  if t==0 then 
    M.score = M.score + bonusScore
    bonusScore = bonusScore * 6
  end
  
end

function M.getStars(t)
  local rate = 0
  for i=1, 3 do
    if t[i]<1 then 
      rate = rate + 1 
    end
  end
  return rate, M.score
end



function M.addLine(k)
    for j = 1, rows do
      local b = M.board[k + (j-1)*cols]
      M.items[b] = randomPipe()
    end
 
end




function M.addRow(j)
  print("Warnings: row=", j)
  if j == rows then 
    for k = 1, cols do
      local b = M.board[k + (j-1)*cols]
      M.items[b] = randomPipe()
    end
    return 
  end

  for i = j, rows-1 do
    for k = 1, cols do
      local k1 = M.board[k + (i-1)*cols]
      local k2 = M.board[k + (i)*cols]
      M.items[k1] = M.items[k2] 
    end
  end
   for k = 1, cols do
      local b = M.board[k + (rows-1)*cols]
      M.items[b] = randomPipe()
    end


end




function M.checkGold()
  if M.goldNumber==0 then 
    return 0 
  end
  for k=1, cols do 
      local b = M.board[k]
      local j = M.items[b]
      if j==M.goldNumber then 
        return k
      end 
  end 
  return 0 
end

function M.checkLines()
  local nc = #linesNumber
  if nc<1 then 
    return 0, 0
  end
  for ic = 1, nc do
    local ln = linesNumber[ic]
    for k=1, cols do 
      local b2 = 0
      for j=1, rows do
        local b = M.board[k + (j-1)*cols]
        local color = M.items[b]
        if color == ln then 
          b2 = b2 + 1
        end
      end 
      if b2 == rows then 
        return k, ln 
      end
    end
  end
  return 0, 0
end



function M.checkRows()
  local nc = #linesNumber
  if nc<1 then 
    return 0, 0
  end
  for ic = 1, nc do
    local ln = linesNumber[ic]
    for j=1, rows do 
      local b2 = 0
      for k=1, cols do
        local b = M.board[k + (j-1)*cols]
        local color = M.items[b]
        if color == ln then 
          b2 = b2 + 1
        end
      end 
      if b2 == cols then 
        print("j, ln =", j, ln )
        return j, ln 
      end
    end
  end
  return 0, 0
end



local function findFreeCells()
  local bb = {}
  local j = 0
  for i=1,nums do
    if M.items[i]==0 then 
      j = j + 1
      bb[j] = i
    end
  end
  local i = math.random(#bb)
  return bb[i]
end

function M.findFreeCell()
  local j = 0
  for i=1,nums do
    if M.items[i]==0 then
      return i 
    end
  end
  return 0
end

function M.addDrop()
  local c = {} 
  local color = randomPipe()
  local i = M.findFreeCell() 
  if i==0 then 
    return {}
  end
  M.items[i] = color

  local b = findBoard(i)
  local n = math.floor( (b-1) / rows ) + 1
--  print("n == ", n, "   b=", b)
  local b1 = b

  for j=n,rows-1 do 
    local b2 = b1 + cols
      c[j-n+1] = b1
      M.board[b1] = M.board[b2]
      b1 = b2 
  end
  M.board[b1] = i
--  print("b1 == ", b1, "   i=", i)
  c[#c+1] = b1
 

  return c
end 


local function calcColor(color)
  local j = 0
  for i=1,nums do
    if M.items[i]==color then 
      j = j+1
    end
  end
  return j
end



local function findCell(k)
  for i=1,nums do
    if M.board[i]==k then 
      return i
    end
  end
  return 0
end



function M.removeGold(k) 
  local j = M.board[k]
  M.items[j] = 0
end

function M.removedCell(k,j)
  local color = M.items[j] 
  M.moves = M.moves - 1 


  if lastColor==color then 
    countColor = countColor + 1 
  else 
    lastColor = color
    countColor = 1
  end
  M.score = M.score + countColor

  local k1 = findCell(k)
  local j1 = findCell(j)
  M.board[k1] = j
  M.board[j1] = k
  M.items[j] = 0
  if level==5 and color==3 then 
    M.items[k] = 0
  end
--  local numc = calcColor(color)
  return color
end


function M.getCount()
  return lastColor, countColor
end



function M.setFires(k)
  for i = 1,nums do
    fires[i] = 0
  end
  local c = findCell(k)

  for i = 1,nums do
    local b = M.board[i]
 
    if  M.checkJump(k, b) then 
      fires[b] = 1
    end
  end
end

function M.getFires(k)
  return fires[k]
end


local function initDrops()
  for i = 1,10 do
    local p = randomPipe()
    M.drops[i] = p
  end
end


function M.level2()
  numColors = 3
  initDrops()
  for i = 1,4 do
    M.drops[i] = 3
  end

end 

function M.level3()
  numColors = 4
  initDrops()
  for i = 1,4 do
    M.drops[i] = 4
  end
end 





function M.initLevel(lvl)
  math.randomseed(os.time())
  lastColor = 0
  countColor = 0
  countScore = 2
  bonusScore = 6

  M.score = 0
  level = lvl

  M.moves = 25
  numColors = 2
  for i = 1,nums do
      local p =  randomPipe()
      M.items[i] = p
      M.board[i] = i
      fires[i] = 0
  end

  if level==1 then 
    linesNumber = {}
    M.goldNumber = 3
    numColors = 3
    M.items[3] = 4
    M.items[4] = 4
    for i = 1, 1000 do
      local j1 = math.random(nums) 
      local j2 = math.random(nums) 
      local b1 = M.board[j1]
      local b2 = M.board[j2]
      M.board[j1] = b2
      M.board[j2] = b1 
    end
  end


  if level==2 then 
    linesNumber = {2}
    M.goldNumber = 0
    numColors = 2
    M.items[1] = 6
    M.items[2] = 6
    M.items[3] = 5
    M.items[4] = 5
    for i = 1, 1000 do
      local j1 = math.random(nums) 
      local j2 = math.random(nums) 
      local b1 = M.board[j1]
      local b2 = M.board[j2]
      M.board[j1] = b2
      M.board[j2] = b1 
    end
  end

    if level==3 then 
    linesNumber = {1,2}
    M.goldNumber = 3
    numColors = 3

    M.items[1] = 7
    M.items[2] = 7
    M.items[3] = 3
    M.items[4] = 3
    for i = 1, 1000 do
      local j1 = math.random(nums) 
      local j2 = math.random(nums) 
      local b1 = M.board[j1]
      local b2 = M.board[j2]
      M.board[j1] = b2
      M.board[j2] = b1 
    end
  end

   if level==4 then 
    linesNumber = {1,2}
    M.goldNumber = 0
    numColors = 2

    for i = 3, 10 do
      M.items[i] = 3
    end
      M.items[1] = 7
      M.items[2] = 7
    for i = 1, 1000 do
      local j1 = math.random(nums) 
      local j2 = math.random(nums) 
      local b1 = M.board[j1]
      local b2 = M.board[j2]
      M.board[j1] = b2
      M.board[j2] = b1 
    end
  end

  if level==5 then 
    linesNumber = {1, 2}
    M.goldNumber = 0
    numColors = 2

      M.items[1] = 3
      M.items[2] = 3
      M.items[3] = 3
      M.items[4] = 8
     M.items[5] = 8
      M.items[6] = 9
    for i = 1, 1000 do
      local j1 = math.random(nums) 
      local j2 = math.random(nums) 
      local b1 = M.board[j1]
      local b2 = M.board[j2]
      M.board[j1] = b2
      M.board[j2] = b1 
    end
  end

    if level==6 then 
    linesNumber = {1,2}
    M.goldNumber = 3
    numColors = 3
    M.items[3] = 4
    M.items[4] = 4
    M.items[1] = 5
    M.items[2] = 5
    for i = 1, 1000 do
      local j1 = math.random(nums) 
      local j2 = math.random(nums) 
      local b1 = M.board[j1]
      local b2 = M.board[j2]
      M.board[j1] = b2
      M.board[j2] = b1 
    end
  end
   if level==7 then 
    linesNumber = {1,2,3}
    M.goldNumber = 3
    numColors = 3
    M.items[3] = 7
    M.items[4] = 7
 --   M.items[1] = 7
     
    for i = 1, 1000 do
      local j1 = math.random(nums) 
      local j2 = math.random(nums) 
      local b1 = M.board[j1]
      local b2 = M.board[j2]
      M.board[j1] = b2
      M.board[j2] = b1 
    end
  end

  if level==8 then 
    linesNumber = {1,2,3}
    M.goldNumber = 0
    numColors = 2

    for i = 1, nums do
      M.items[i] = 3
    end

    M.items[3] = 7
    M.items[4] = 7
    M.items[1] = 7
 
     
    for i = 1, 1000 do
      local j1 = math.random(nums) 
      local j2 = math.random(nums) 
      local b1 = M.board[j1]
      local b2 = M.board[j2]
      M.board[j1] = b2
      M.board[j2] = b1 
    end


  end

   if level>8 then 
    linesNumber = {1,2,3}
    M.goldNumber = 3
    numColors = 3

 
    M.items[3] = 7
   M.items[2] = 7
  
     
    for i = 1, 1000 do
      local j1 = math.random(nums) 
      local j2 = math.random(nums) 
      local b1 = M.board[j1]
      local b2 = M.board[j2]
      M.board[j1] = b2
      M.board[j2] = b1 
    end


  end



 
  
  return level
end



return M
