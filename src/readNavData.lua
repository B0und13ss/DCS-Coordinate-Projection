
local parser = require("parser")
local THEATERS = require("theaters")

local theater = THEATERS["GermanyCW"]
local fixDataFile = "../earth_fix.dat"
local awyDataFile = "../earth_awy.dat"
local userFixFile = "../user_fix.txt"
local navDataFile = "../earth_nav.dat"

-- printableNavData is a table that holds the text strings required for miz injection
local fixData = {}
local navData = {}

local function main()
  parser.readFixDat(fixData, fixDataFile, theater)
  parser.enableAwy(fixData, awyDataFile)

  local totalNavAids = parser.printNavAids(fixData)

end



main()
