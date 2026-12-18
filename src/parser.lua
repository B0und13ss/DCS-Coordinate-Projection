local convert = require("convert")

local F = {}

function F.parseFix(line)
  local fixData = {ident = nil, isAwy = false, lat = nil, lon = nil, x = nil, y = nil}

  fixData.lat, fixData.lon, fixData.ident = string.match(line, "(%S+)%s+(%S+)%s+(%S+)")
  if fixData.lat == nil then return fixData end
  --[[
  If lat == nil then that means that parseFixLine has reached a
  line that does not contain any fix data
  --]]

  fixData.lat = tonumber(fixData.lat)
  fixData.lon = tonumber(fixData.lon)

  return fixData
end

function F.readFixDat(datTable, datFile, theater)
  local limits = theater.DD
  local file, err = io.open(datFile, "rb")
  if not file then
    print("Could not open file:" .. err)
    return
  end

  -- Get to the first line of usable data
  for i = 1, 3 do
    local garbageLine = file:read("*line")
  end

  while true do
    -- Pull lattitude, longitude, and naviad identifier from navdata
    local nextLine = file:read("*line")
    -- Check for end of file, if it is the end, break the loop
    if not nextLine then break end
    local fix = F.parseFix(nextLine)
    -- If parseLine() returns nil that means it has reached the last parse-able line
    if fix.lat == nil then break end

    -- Select only the wanted navdata
    if (fix.lat <= limits.lat_max and fix.lat >= limits.lat_min and fix.lon >= limits.lon_min and fix.lon <= limits.lon_max) then
      local convertPair = convert.DDToCCS(fix.lat, fix.lon, theater)
      fix.x = convertPair.x
      fix.y = convertPair.y
      datTable[fix.ident] = fix
      -- print("Ident: " .. fix.ident .. " lat: " .. fix.lat .. " lon: " .. fix.lon .. " x: " .. fix.x .. " y: " .. fix.y)
    end
  end

  -- Cleanup
  file:close()
end

function F.parseAwy(line)
  local awy = {start=nil, finish=nil}
  awy.start, awy.finish = string.match(line, "(%S+)%s+%S+%s+%S+%s+(%S+)")
  if awy.start == nil then return awy end
  --[[
  If lat == nil then that means that parseFixLine has reached a
  line that does not contain any fix data
  --]]
  return awy
end

function F.readAwyDat(datTable, datFile)
  local file, err = io.open(datFile, "rb")
  if not file then
    print("Could not open file:" .. err)
    return
  end

  -- Get to the first line of usable data
  for i = 1, 3 do
    local garbageLine = file:read("*line")
  end

  while true do
    local nextLine = file:read("*line")
    if not nextLine then break end
    -- Check for end of file, if it is the end, break the loop
    local awy = F.parseAwy(nextLine)
    if awy.start == nil then break end
    -- If parseLine() returns nil that means it has reached the last parse-able line
    if datTable[awy.start] ~= nil then
     datTable[awy.start].isAwy = true
    end
    if datTable[awy.finish] ~= nil then
     datTable[awy.finish].isAwy = true
    end
  end

  -- Cleanup
  file:close()
end

--! TODO: MAKE THIS FUNCTION PRINT THE NAVAIDS THAT GO INTO THE .miz FILE!!! -- IDFK WHY I DIDNT DO THIS FROM THE START
local navaidCount = 1
function F.formatNavAidString(fix)
  local navaid = '[' ..
      navaidCount ..
      ']={["type"] = "Default",["comment"]="",["callsignStr"]="' ..
      fix.ident ..
      '",["id"]=' ..
      navaidCount ..
      ',["properties"]={["vnav"]=1,["scale"]=0,["vangle"]=0,["angle"]=0,["steer"]=2,},["y"]=' ..
      fix.y .. ',["x"]=' .. fix.x .. ',},'
  navaidCount = navaidCount + 1
  return navaid
end

return F
