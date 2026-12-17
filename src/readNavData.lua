-- "GermanyColdWar": "+proj=tmerc +lat_0=0 +lon_0=21 +k_0=0.9996 +x_0=35427.62024041107 +y_0=-6061633.128620217 +towgs84=0,0,0,0,0,0,0 +units=m +vunits=m +ellps=WGS84 +no_defs +axis=neu",
local coord = require("decimalToDCS")

local targetTheater = "Germany"
local fixDataFile = "../earth_fix.dat"
local awyDataFile = "../earth_awy.dat"
local navDataFile = "../earth_nav.dat"

-- printableNavData is a table that holds the text strings required for miz injection
local printableFixData = {}

local limits = THEATERS[targetTheater].DD


local function main()
  local file, err = io.open(fixDataFile, "rb")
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
    local fix = coord.parseFixLine(nextLine)
    -- If parseLine() returns nil that means it has reached the last parse-able line
    if fix.lat == nil then break end

    -- Select only the wanted navdata
    if (fix.lat <= limits.lat_max and fix.lat >= limits.lat_min and fix.lon >= limits.lon_min and fix.lon <= limits.lon_max) then
      local pair = coord.DDToCCS(fix.lat, fix.lon, targetTheater)
      table.insert(printableFixData, { ident = fix.ident, data = coord.formatNavAid(pair.x, pair.z, fix.ident) })
    end
  end

  for i = 1, #printableFixData do
    print(printableFixData[i].ident .. " " .. printableFixData[i].data)
  end

  -- Cleanup
  file:close()
end


main()
