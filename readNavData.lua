-- "GermanyColdWar": "+proj=tmerc +lat_0=0 +lon_0=21 +k_0=0.9996 +x_0=35427.62024041107 +y_0=-6061633.128620217 +towgs84=0,0,0,0,0,0,0 +units=m +vunits=m +ellps=WGS84 +no_defs +axis=neu",
local coord = require("decimalToDCS")

local targetTheater = "Germany"
local navDataFile = "./earth_fix.dat"
-- printableNavData is a table that holds the text strings required for miz injection
local printableNavData = {}

local limits = THEATERS[targetTheater].DD


local function parseLine(line)
  local fix = { ident = nil, lat = nil, lon = nil }
  local lat, lon, ident = string.match(line, "(%S+)%s+(%S+)%s+(%S+)")
  if lat == nil then return fix end
  fix.ident = ident
  fix.lat = tonumber(lat)
  fix.lon = tonumber(lon)
  return fix
end

local navaidCount = 1
local function formatNavAid(x, z, ident)
  local navaid = '[' ..
  navaidCount ..
  ']={["type"] = "Default",["comment"]="",["callsignStr"]="' ..
  ident ..
  '",["id"]=' ..
  navaidCount ..
  ',["properties"]={["vnav"]=1,["scale"]=0,["vangle"]=0,["angle"]=0,["steer"]=2,},["y"]=' .. z .. ',["x"]=' .. x .. ',},'
  navaidCount = navaidCount + 1
  return navaid
end

local function main()
  local file, err = io.open(navDataFile, "rb")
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
    local fix = parseLine(nextLine)
    -- If parseLine() returns nil that means it has reached the last parse-able line
    if fix.lat == nil then break end

    -- Select only the wanted navdata
    if (fix.lat <= limits.lat_max and fix.lat >= limits.lat_min and fix.lon >= limits.lon_min and fix.lon <= limits.lon_max) then
      local pair = coord.DDToCCS(fix.lat, fix.lon, targetTheater)
      table.insert(printableNavData, { ident = fix.ident, data = formatNavAid(pair.x, pair.z, fix.ident) })
    end
  end

  for i = 1, #printableNavData do
    print(printableNavData[i].ident .. " " .. printableNavData[i].data)
  end

  local dik = coord.DDToCCS(49.861305556, 6.129750000, targetTheater)
  local rms = coord.DDToCCS(49.434733333, 7.585652778, targetTheater)
  local zwn = coord.DDToCCS(49.229072222, 7.417891667, targetTheater)
-- DIK: -431504.55685434, -1031200.8254698
-- RMS: -498747.93990822, -935726.8027834
-- ZWN: -519298.04373585, -952004.17700449

  print("DIK: " .. dik.x .. ", " .. dik.z)
  print("RMS: " .. rms.x .. ", " .. rms.z)
  print("ZWN: " .. zwn.x .. ", " .. zwn.z)

  -- Cleanup
  file:close()
end


main()
