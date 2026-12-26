local convert = require("convert")
local tacans = require("tacan")
local F = {}

---newFixData is a function meant to act as a class creator for the fixData table.
---When it is passed 0 param it returns a table with all values as nil
---If lat ~= nil it will return a complete table ready to be added to the fix datTable
---@param ident? string
---@param enabled? boolean
---@param lat? number
---@param lon? number
---@param x? number
---@param y? number
---@return table
---
function F.newFixData(ident, enabled, lat, lon, x, y)
  local fixData = {
    ident = ident or nil,
    enabled = enabled or false,
    lat = lat or nil,
    lon = lon or nil,
    x = x or nil,
    y =
        y or nil,
  }
  if lat ~= nil then
    local convertPair = convert.DDToCCS(lat, lon)
    fixData.x = convertPair.x
    fixData.y = convertPair.y
  end

  ---print() is mostly used for checking functionality
  function fixData.print()
    print("Ident: " ..
      fixData.ident .. " lat: " .. fixData.lat .. " lon: " .. fixData.lon .. " x: " .. fixData.x .. " y: " .. fixData.y)
  end

  ---getFormatted() will return the formatted string that is to be injected into the .miz file
  ---@param navAidNum number
  ---@return nil
  function fixData.getFormatted(navAidNum)
    local formatted = '\t[' .. navAidNum .. ']={' ..
        '\n\t\t["callsignStr"]="' ..
        fixData.ident ..
        '",\n\t\t["id"]=' ..
        navAidNum ..
        ',\n\t\t["y"]=' ..
        fixData.y .. ',\n\t\t["x"]=' .. fixData.x .. ',\n\t},'
    return formatted
  end

  ---enable() will turn the enabled value inside fixData to true.
  ---This has the effect of ensuring the fix will get formatted for the .miz file.
  function fixData.enable()
    fixData.enabled = true
  end

  ---disable is the opposite of enable(), who woulda thunk
  function fixData.disable()
    fixData.enabled = false
  end

  return fixData
end

---parseFix() will take a line that contains valid formatting for a fix and
---extract the fix identifier, lattitude, and longitude.
---It will return a table of fixData
---@param line string
---@return table
function F.parseFix(line)
  local fixData = F.newFixData()

  fixData.lat, fixData.lon, fixData.ident = string.match(line, "(%S+)%s+(%S+)%s+(%S+)")
  --[[
  If lat == nil then that means that parseFixLine has reached a
  line that does not contain any fix data
  --]]
  if fixData.lat == nil then return fixData end

  fixData.lat = tonumber(fixData.lat)
  fixData.lon = tonumber(fixData.lon)

  return fixData
end

---readFixDat will parse the earth_fix.dat file from the AIRAC release into the supplied datTable table.
---@param datTable table
---@param datFile string
function F.readFixDat(datTable, datFile)
  local limits = THEATER.DD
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
    local fix = F.parseFix(nextLine)
    if fix.lat == nil then break end
    -- If parseLine() returns nil that means it has reached the last parse-able line

    -- Select only the wanted navdata
    if (fix.lat <= limits.lat_max and fix.lat >= limits.lat_min and fix.lon >= limits.lon_min and fix.lon <= limits.lon_max) then
      local convertPair = convert.DDToCCS(fix.lat, fix.lon)
      fix.x = convertPair.x
      fix.y = convertPair.y
      datTable[fix.ident] = fix
    end
  end

  -- Cleanup
  file:close()
end

---Similar to parseFix(), parseFix will parse a valid airway string from the supplied string
---It will return a table that contains the start and end of the airway
---@param line string
---@return table
local function parseAwy(line)
  local awy = { start = nil, finish = nil }
  awy.start, awy.finish = string.match(line, "(%S+)%s+%S+%s+%S+%s+(%S+)")
  return awy
end

---enableAwy() will change the enabled flag, of a fix that belongs to an airway, to true.
---This has the effect of ensuring it gets processed in the printNavAids() function.
---@param datTable table
---@param datFile string
function F.enableAwy(datTable, datFile)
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
    local awy = parseAwy(nextLine)
    if awy.start == nil then break end
    -- If parseLine() returns nil that means it has reached the last parse-able line
    if datTable[awy.start] ~= nil then
      datTable[awy.start].enable()
    end
    if datTable[awy.finish] ~= nil then
      datTable[awy.finish].enable()
    end
  end

  -- Cleanup
  file:close()
end

local function parseNav(line)
  local nav = F.newFixData()
  local navType = nil
  -- 3   9.037805556    7.285111111     1191    11630   130     -0.000  ABC ENRT DN ABUJA VOR/DME
  navType, nav.lat, nav.lon, nav.frequency, nav.altitude, nav.ident = string.match(line,
    "(%S+)%s+(%S+)%s+(%S+)%s+(%S+)%s+(%S+)%s+%S+%s+%S+%s+(%S+)[^%n]+")
  nav.lat = tonumber(nav.lat)
  nav.frequency = tonumber(nav.frequency)
  nav.channel = tacans[nav.frequency]
  nav.altitude = tonumber(nav.altitude)
  nav.lat = tonumber(nav.lat)
  nav.lon = tonumber(nav.lon)
  nav.enabled = true
  if navType ~= "3" then return 1 end
  return nav
end

function F.readNavDat(datTable, datFile)
  local limits = THEATER.DD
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
    local nav = parseNav(nextLine)
    if nav == nil then break end
    -- If parseLine() returns nil that means it has reached the last parse-able line
    if nav ~= 1 and nav ~= nil then
      -- Select only the wanted navdata
      if (nav.lat <= limits.lat_max and nav.lat >= limits.lat_min and nav.lon >= limits.lon_min and nav.lon <= limits.lon_max) then
        local convertPair = convert.DDToCCS(nav.lat, nav.lon)
        nav.x = convertPair.x
        nav.y = convertPair.y
        datTable[nav.ident] = nav
      end
    end
  end

  -- Cleanup
  file:close()
end

function F.loadNavDat(datTable, mizDat)

end

--! TODO: Refactor this code to support custom waypoints that come from the .miz file.
-- function F.enableMizFix(datTable, datFile)
--   local file, err = io.open(datFile, "rb")
--   if not file then
--     print("Could not open file:" .. err)
--     return
--   end

--   while true do
--     local nextLine = file:read("*line")
--     if not nextLine then break end
--     -- Check for end of file, if it is the end, break the loop
--     local userFix = string.match(nextLine, "(%S+)")
--     if userFix == nil then break end
--     -- If userFix == nil that means it has reached the last parse-able line
--     if datTable[userFix] ~= nil then
--       datTable[userFix].enable()
--     end
--   end

--   -- Cleanup
--   file:close()
-- end

---printNavAids is a function that will print a formatted string that can be injected
---into the DCS .miz file
---@param datTable table This is the luatable that contains all of the fixData structures
---@return number count total count of nav_aids that will be injected into the dcs .miz file
---
function F.printNavAids(datTable)
  local count = 1
  print('["nav_points"]={')
  for _, value in pairs(datTable) do
    if value.enabled == true then
      print(value.getFormatted(count))
      count = count + 1
    end
  end
  print('}, -- end of ["nav_points"]')
  return count - 1
end

return F
