local parser = require("parser")
local convert = require("convert")

local mizArchive = "..\\dcs_mission.miz"
local navArchive = "..\\xplane12-native-2612-r2.zip"

local mizDataFile = "../temp/mission"
local fixDataFile = "../temp/earth_fix.dat"
local awyDataFile = "../temp/earth_awy.dat"
local userFixFile = "../temp/user_fix.txt"
local navDataFile = "../temp/earth_nav.dat"

-- printableNavData is a table that holds the text strings required for miz injection
local fixData = {}
local navData = {}

local function main()
  local theaterStatus = convert.setTheater("GermanyCW")
  if theaterStatus == nil then
    print("ERROR: Unknown theater!")
    return nil
  end

  os.execute("mkdir ..\\temp > NUL 2>&1")
  os.execute("tar -xvf " .. mizArchive .. " -C ..\\temp mission > NUL 2>&1")
  os.execute("tar -xvf " .. navArchive .. " -C ..\\temp earth_fix.dat > NUL 2>&1")
  os.execute("tar -xvf " .. navArchive .. " -C ..\\temp earth_awy.dat > NUL 2>&1")

  parser.readFixDat(fixData, fixDataFile)
  parser.enableAwy(fixData, awyDataFile)

  local totalNavAids = parser.printNavAids(fixData)

  -- Cleanup
  os.execute("rmdir /Q /S ..\\temp > NUL 2>&1")
end



main()
