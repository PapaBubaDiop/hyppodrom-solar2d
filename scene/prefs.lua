-----------------------------------------------------------------------------------------
--
-- libObj.lua
-- basic game logic 
-- no renders no controls - just logic 
--
-----------------------------------------------------------------------------------------

local json = require( "json" )
local baseUrl = "https://bashurov.net/chess/chess_add.php?userid="
local M = {}
M = {
  userId = 0, 
  sound = 1,
  level = 1,
  fname = "Fonts/Questrian2-09ev.ttf",
}


local stars = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,}
local points = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,}


local filename = "hyppo_6"       

local soundStep = audio.loadSound( "Sounds/step.mp3" )
local soundDrop = audio.loadSound( "Sounds/drop.mp3" )
local soundOops = audio.loadSound( "Sounds/oops.mp3" )

local soundStar5 = audio.loadSound( "Sounds/star5.mp3" )
local soundStar4 = audio.loadSound( "Sounds/glass.mp3" )
local soundStar3 = audio.loadSound( "Sounds/star_2.mp3" )
local soundStar2 = audio.loadSound( "Sounds/star_3.mp3" )
local soundStar1 = audio.loadSound( "Sounds/star_1.mp3" )
local soundStar0 = audio.loadSound( "Sounds/star0.mp3" )


function M.soundStep()
    audio.play( soundStep )
end

function M.soundDrop()
    audio.play( soundDrop )
end

function M.soundOops()
    audio.play( soundOops )
end



function M.soundStar(star)
  if star == 0 then 
    audio.play( soundStar0 )
  end
  if star == 1 then 
    audio.play( soundStar1 )
  end
  if star == 2 then 
    audio.play( soundStar2 )
  end
  if star == 3 then 
    audio.play( soundStar3 )
  end
  if star == 4 then 
    audio.play( soundStar4 )
  end
  if star == 5 then 
    audio.play( soundStar5 )
  end
end


function M.getRank(i)
  local rank = 1
  for i=1,12 do 
    if stars[i]>2 then 
      rank = rank + 1
    end
  end

  return i<=rank and stars[i] or -1
end

function M.savePrefs()

  local savedScores = {}

  savedScores[1] = M.userId
  savedScores[2] = M.sound
  for i=1,12 do 
    savedScores[1+i*2] = stars[i]
    savedScores[2+i*2] = points[i]
  end

  local path = system.pathForFile( filename, system.DocumentsDirectory )
  local file = io.open( path, "w" )
  if file then
              local contentsScores = json.encode( savedScores )
              file:write( contentsScores )
              io.close( file )
  end
end


function M.updatePrefs(t)
  if M.userId == 0 then 
    M.userId = t[1]
  end
  M.savePrefs()
end


function M.turnSound()
  M.sound = 1 - M.sound
  M.savePrefs()
  audio.setVolume(M.sound)
  return M.sound==0
end

function M.soundOff()
  return M.sound==0
end

-- load user settings

local function initPrefs()
  M.userId = 0
  M.sound = 1
  for i=1,12 do 
    stars[i] = 0
    points[i] = 0
  end


  M.savePrefs()
end


local function networkListener( event )
  if ( event.isError ) then
    print( "Network error: ", event.response )
  else
    print ( "RESPONSE: " .. event.response )
    local r = event.response
    if r~=nil then
      local t = json.decode( r )
      if t~=nil then
        if #t>4 then
          if M.userId==0 then
            M.userId = t[1]
            M.savePrefs()
          end
        end
      end
    end
  end
end



local function urlEncode( str )
    if ( str ) then
        str = string.gsub( str, "\n", "\r\n" )
        str = string.gsub( str, "([^%w ])",
            function( c )
                return string.format( "%%20", string.byte(c) )
            end
        )
        str = string.gsub( str, " ", "%%20" )
    end
    return str
end


local function askUserName()
  local codeName = urlEncode( M.iOSname ) 
  local j = math.random(10000)
  M.userId = 0
  local url = baseUrl..M.userId.."&name="..codeName.."&j="..j
  print(url)
  network.request( url, "GET", networkListener )
end


local function loadName()
  local env = system.getInfo("environment")
  M.iOSname = system.getInfo("name")  
  if M.iOSname == "Unknown" or M.iOSname == "unknown" or M.iOSname == "UNKNOWN" then
    M.iOSname = system.getInfo("model")  
  end

end


function M.loadPrefs()

  loadName()

  local path = system.pathForFile( filename, system.DocumentsDirectory )
  local file = io.open( path, "r" )
    if file then
        local contents = file:read( "*a" )
        local savedScores = json.decode( contents )
        if savedScores==nil then
          initPrefs()
        else
            M.userId = savedScores[1]
            M.sound = savedScores[2]
            for i=1,12 do 
              stars[i] = savedScores[1+i*2] 
              points[i] = savedScores[2+i*2]
            end
          end
         io.close( file )
      else
    initPrefs()
  end

  audio.setVolume(M.sound)

  askUserName()
end



function M.getScore(level)
  return points[level]
end


function M.saveGame(level,rate,score)
  if stars[level]<=rate then
    stars[level]=rate 
  end
  if points[level]<=score then
    points[level]=score 
  end
  M.savePrefs()

  local url = baseUrl..M.userId.."&score="..score.."&rank="..rate.."&level="..level 
  print("url="..url)
  network.request( url, "GET", networkListener )
end

return M
