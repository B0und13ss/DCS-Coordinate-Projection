local is_windows = package.config:sub(1, 1) == "\\"
local os_type = is_windows and "Windows" or "Unix"

local parser = require("parser")
local convert = require("convert")
local reader = require("mizParse")

local mizArchive = "../input/seed_mission_482vOG_GER_v2.8.miz"
local navArchive = "../input/xplane12-native-2612-r2.zip"

local mizDataFile = "../temp/mission"
local fixDataFile = "../temp/earth_fix.dat"
local awyDataFile = "../temp/earth_awy.dat"
local userFixFile = "../temp/user_fix.txt"
local navDataFile = "../temp/earth_nav.dat"

local fixData = {}
local navData = {}

local function main()
  local theaterStatus = convert.setTheater("GermanyCW")
  if theaterStatus == nil then
    print("ERROR: Unknown theater!")
    return nil
  end

  if os_type == "Windows" then
    os.execute("mkdir ..\\temp")
    os.execute("tar -xvf " .. mizArchive .. " -C ..\\temp mission > NUL 2>&1")
    os.execute("tar -xvf " .. navArchive .. " -C ..\\temp earth_fix.dat > NUL 2>&1")
    os.execute("tar -xvf " .. navArchive .. " -C ..\\temp earth_awy.dat > NUL 2>&1")
    os.execute("tar -xvf " .. navArchive .. " -C ..\\temp earth_nav.dat > NUL 2>&1")
  else
    os.execute("mkdir ../temp")
    os.execute("tar -xvf " .. mizArchive .. " -C ../temp mission > /dev/null 2>&1")
    os.execute("tar -xvf " .. navArchive .. " -C ../temp earth_fix.dat > /dev/null 2>&1")
    os.execute("tar -xvf " .. navArchive .. " -C ../temp earth_awy.dat > /dev/null 2>&1")
    os.execute("tar -xvf " .. navArchive .. " -C ../temp earth_nav.dat > /dev/null 2>&1")
  end

  local file = reader.openTableFile(mizDataFile)
  local missionData = reader.readTable(file)


  local targetFixes = { "ABDOB", "BADLI", "BEJOS", "BERGE", "BIGAA", "BRUTH", "CAPAK", "COPEC", "DECID", "FELGO", "FLEXS",
    "FODOR", "GEBSO", "GERKU", "INBUG", "IPTUD", "LEVPI", "LIRSU", "MAPIG", "MAVEP", "NESEE", "NTM.VOR", "NVO.VOR",
    "ODROV", "OGIMI", "PIREK", "REKOY", "RIPOX", "RMS.TCN", "ROPUV", "SOXET", "SUKEK", "TARTE", "TOLEY", "USAPA",
    "WANUP", "WEZEL", "WINKE", "XAXAP", "XIDOD", "ERLET", "BADOT", "MANEM", "RINEX", "XIDOD", "LADAT", "OLIVI", "SARRI",
    "TOMPI", "EXCOS", "LIMGO", "RUDOT", "SOMIM", "ABSIX", "APVOM", "UMRET", "OGNID", "IVLEL", "TEQUI", "OGRUG", "EKVUP",
    "UNBOK", "EVGUL", "GOKUB", "XILSI", "IDARO", "SPA.TCN", "ULMEN", "INBOS",
  }

  for _, fix in ipairs(targetFixes) do
    for key, value in pairs(missionData["coalition"]["blue"]["nav_points"]) do
      if value["callsignStr"] == fix then
        missionData["coalition"]["blue"]["nav_points"][key] = nil
      end
    end
  end

  parser.readFixDat(fixData, fixDataFile)
  parser.readNavDat(fixData, navDataFile)
  parser.enableAwy(fixData, awyDataFile)
  parser.loadNavDat(fixData, missionData)

  -- reader.printTable(missionData["coalition"]["blue"]["nav_points"])

  reader.printMiz(missionData)
  reader.closeTableFile(file)

  -- local totalNavAids = parser.printNavAids(fixData)

  -- Cleanup
  if os_type == "Windows" then
    os.execute("rmdir /Q /S ..\\temp > NUL 2>&1")
  else
    os.execute("rm -rf ../temp")
  end
end



main()
