local THEATERS = require("theaters")
local F = {}
THEATER = nil

function F.setTheater(targetTheater)
  THEATER = THEATERS[targetTheater]

  if not THEATER then
    error("Unknown theater: " .. tostring(THEATER))
    return nil
  end

  return true
end

-- Converts decimal degrees (lat, lon) to DCS Cartesian {x, y}
function F.DDToCCS(lat, lon)
  -- WGS84 Ellipsoid constants
  local a        = 6378137.0         -- Semi-major axis
  local f        = 1 / 298.257223563 -- Flattening
  local e2       = 2 * f - f * f     -- First eccentricity squared
  local ep2      = e2 / (1 - e2)     -- Second eccentricity squared
  local k0       = 0.9996            -- DCS scale factor

  local phi      = math.rad(lat)
  local lam      = math.rad(lon)
  local lam0     = math.rad(THEATER.central_meridian)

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

  -- Apply DCS origin offsets and map to DCS axes (x = North/South, y = East/West)
  local dcs_x    = northing + THEATER.false_northing
  local dcs_y    = easting + THEATER.false_easting

  return { x = dcs_x, y = dcs_y }
end

return F
