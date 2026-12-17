
-- ! TODO: WAYPOINTS MUST BE ORDERD BY ID, MAKE A WAY TO MODIFY THE ID WHEN SELECTING TO SORT WITH AIRWAYS
-- ! ACCOMPLISH THIS BY MAKING FIX AN OBJECT WITH A PRINT METHOD, THAT WAY I CAN MODIFY FIX VARIABLES WITHOUT HAVING TO WORRY ABOUT THE STRING ARRAY

-- "GermanyColdWar": "+proj=tmerc +lat_0=0 +lon_0=21 +k_0=0.9996 +x_0=35427.62024041107 +y_0=-6061633.128620217 +towgs84=0,0,0,0,0,0,0 +units=m +vunits=m +ellps=WGS84 +no_defs +axis=neu",
local util = require("decimalToDCS")

local targetTheater = "Germany"
local fixDataFile = "../earth_fix.dat"
local awyDataFile = "../earth_awy.dat"
local navDataFile = "../earth_nav.dat"
local limits = THEATERS[targetTheater].DD

-- printableNavData is a table that holds the text strings required for miz injection
local fixData = {}
local awyData = {}
local navData = {}


local function main()
  --[[
  The following code block is used to parse all of the fixes into a table called fixData
  ! TODO: Separate this out into a separate fucntion so that it is easier to read 👌
  --]]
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
    local fix = util.parseFix(nextLine)
    -- If parseLine() returns nil that means it has reached the last parse-able line
    if fix.lat == nil then break end

    -- Select only the wanted navdata
    if (fix.lat <= limits.lat_max and fix.lat >= limits.lat_min and fix.lon >= limits.lon_min and fix.lon <= limits.lon_max) then
      local pair = util.DDToCCS(fix.lat, fix.lon, targetTheater)
      table.insert(fixData, { ident = fix.ident, data = util.formatNavAidString(pair.x, pair.z, fix.ident) })
    end
  end

  -- Cleanup
  file:close()

  --[[
  The following code block is used to parse the airways file into a table called awyData
  ! TODO: Separate this out into a separate fucntion so that it is easier to read 👌
  --]]
  local file, err = io.open(awyDataFile, "rb")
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
    local awy = util.parseAwy(nextLine)
    if awy.start == nil then break end
    -- If parseLine() returns nil that means it has reached the last parse-able line
    awyData[awy.start] = true
    awyData[awy.finish] = true
  end

  -- Cleanup
  file:close()




  -- for i = 1, #printableFixData do
  --   print(printableFixData[i].data)
  -- end

  -- for fix, _ in pairs(awyData) do
  --   print(fix)
  -- end

  --[[
  The following code block will print all of the airway fixes that apply to the theater
  This is a method to reduce how many fixes are loaded into the .miz file
  ! TODO: Make this a separate function
  --]]
  for _, fix in ipairs(fixData) do
    if awyData[fix.ident] == true then
      print(fix.data)
    end
  end


end


main()
