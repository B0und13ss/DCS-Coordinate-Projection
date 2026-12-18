
-- ! TODO: WAYPOINTS MUST BE ORDERD BY ID, MAKE A WAY TO MODIFY THE ID WHEN SELECTING TO SORT WITH AIRWAYS
-- ! ACCOMPLISH THIS BY MAKING FIX AN OBJECT WITH A PRINT METHOD, THAT WAY I CAN MODIFY FIX VARIABLES WITHOUT HAVING TO WORRY ABOUT THE STRING ARRAY

-- "GermanyColdWar": "+proj=tmerc +lat_0=0 +lon_0=21 +k_0=0.9996 +x_0=35427.62024041107 +y_0=-6061633.128620217 +towgs84=0,0,0,0,0,0,0 +units=m +vunits=m +ellps=WGS84 +no_defs +axis=neu",
local parser = require("parser")
local THEATERS = require("theaters")

local theater = THEATERS["Germany"]
local fixDataFile = "../earth_fix.dat"
local awyDataFile = "../earth_awy.dat"
local navDataFile = "../earth_nav.dat"

-- printableNavData is a table that holds the text strings required for miz injection
local fixData = {}
local navData = {}

local function main()
  parser.readFixDat(fixData, fixDataFile, theater)
  parser.readAwyDat(fixData, awyDataFile)

  for key, value in pairs(fixData) do
    if value.isAwy == true then
      print(parser.formatNavAidString(value))
    end
  end

end


main()
