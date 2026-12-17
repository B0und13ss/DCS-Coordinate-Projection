local F = {}

THEATERS = require("theaters")

-- Converts decimal degrees (lat, lon) to DCS Cartesian {x, z}
function F.DDToCCS(lat, lon, theaterName)
  local params = THEATERS[theaterName]
  if not params then
    error("Unknown theater: " .. tostring(theaterName))
  end

  -- WGS84 Ellipsoid constants
  local a        = 6378137.0     -- Semi-major axis
  local f        = 1 / 298.257223563 -- Flattening
  local e2       = 2 * f - f * f -- First eccentricity squared
  local ep2      = e2 / (1 - e2) -- Second eccentricity squared
  local k0       = 0.9996        -- DCS scale factor

  local phi      = math.rad(lat)
  local lam      = math.rad(lon)
  local lam0     = math.rad(params.central_meridian)

  local sinPhi   = math.sin(phi)
  local cosPhi   = math.cos(phi)
  local tanPhi   = math.tan(phi)

  local N        = a / math.sqrt(1 - e2 * sinPhi * sinPhi)
  local T        = tanPhi * tanPhi
  local C        = ep2 * cosPhi * cosPhi
  local A        = cosPhi * (lam - lam0)

  -- Meridional arc length (M)
  local e4       = e2 * e2
  local e6       = e4 * e2
  local M        = a * (
    (1 - e2 / 4 - 3 * e4 / 64 - 5 * e6 / 256) * phi
    - (3 * e2 / 8 + 3 * e4 / 32 + 45 * e6 / 1024) * math.sin(2 * phi)
    + (15 * e4 / 256 + 45 * e6 / 1024) * math.sin(4 * phi)
    - (35 * e6 / 3072) * math.sin(6 * phi)
  )

  -- Transverse Mercator Easting & Northing
  local easting  = k0 * N * (
    A
    + (1 - T + C) * (A ^ 3) / 6
    + (5 - 18 * T + T ^ 2 + 72 * C - 58 * ep2) * (A ^ 5) / 120
  )

  local northing = k0 * (
    M + N * tanPhi * (
      (A ^ 2) / 2
      + (5 - T + 9 * C + 4 * C ^ 2) * (A ^ 4) / 24
      + (61 - 58 * T + T ^ 2 + 600 * C - 330 * ep2) * (A ^ 6) / 720
    )
  )

  -- Apply DCS origin offsets and map to DCS axes (x = North/South, z = East/West)
  local dcs_x    = northing + params.false_northing
  local dcs_z    = easting + params.false_easting

  return { x = dcs_x, z = dcs_z }
end

local navaidCount = 1
function F.formatNavAidString(x, z, ident)
  local navaid = '[' ..
      navaidCount ..
      ']={["type"] = "Default",["comment"]="",["callsignStr"]="' ..
      ident ..
      '",["id"]=' ..
      navaidCount ..
      ',["properties"]={["vnav"]=1,["scale"]=0,["vangle"]=0,["angle"]=0,["steer"]=2,},["y"]=' ..
      z .. ',["x"]=' .. x .. ',},'
  navaidCount = navaidCount + 1
  return navaid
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

function F.parseFix(line)
  local fix = { ident = nil, lat = nil, lon = nil }
  fix.lat, fix.lon, fix.ident = string.match(line, "(%S+)%s+(%S+)%s+(%S+)")
  if fix.lat == nil then return fix end
  --[[
  If lat == nil then that means that parseFixLine has reached a
  line that does not contain any fix data
  --]]
  fix.lat = tonumber(fix.lat)
  fix.lon = tonumber(fix.lon)
  return fix
end

return F
