local functions = {}
-- Theater-specific Transverse Mercator parameters (Scale factor k0 = 0.9996 for all DCS maps)
-- {
--   "Syria": "+proj=tmerc +lat_0=0 +lon_0=39 +k_0=0.9996 +x_0=282801.00000003993 +y_0=-3879865.9999999935 +towgs84=0,0,0,0,0,0,0 +units=m +vunits=m +ellps=WGS84 +no_defs +axis=neu",
--   "Caucasus": "+proj=tmerc +lat_0=0 +lon_0=33 +k_0=0.9996 +x_0=-99516.9999999732 +y_0=-4998114.999999984 +towgs84=0,0,0,0,0,0,0 +units=m +vunits=m +ellps=WGS84 +no_defs +axis=neu",
--   "Falklands": "+proj=tmerc +lat_0=0 +lon_0=-57 +k_0=0.9996 +x_0=147639.99999997593 +y_0=5815417.000000032 +towgs84=0,0,0,0,0,0,0 +units=m +vunits=m +ellps=WGS84 +no_defs +axis=neu",
--   "MarianaIslands": "+proj=tmerc +lat_0=0 +lon_0=147 +k_0=0.9996 +x_0=238417.99999989968 +y_0=-1491840.000000048 +towgs84=0,0,0,0,0,0,0 +units=m +vunits=m +ellps=WGS84 +no_defs +axis=neu",
--   "Nevada": "+proj=tmerc +lat_0=0 +lon_0=-117 +k_0=0.9996 +x_0=-193996.80999964548 +y_0=-4410028.063999966 +towgs84=0,0,0,0,0,0,0 +units=m +vunits=m +ellps=WGS84 +no_defs +axis=neu",
--   "PersianGulf": "+proj=tmerc +lat_0=0 +lon_0=57 +k_0=0.9996 +x_0=75755.99999999645 +y_0=-2894933.0000000377 +towgs84=0,0,0,0,0,0,0 +units=m +vunits=m +ellps=WGS84 +no_defs +axis=neu",
--   "Normandy": "+proj=tmerc +lat_0=0 +lon_0=-3 +k_0=0.9996 +x_0=-195526.00000000204 +y_0=-5484812.999999951 +towgs84=0,0,0,0,0,0,0 +units=m +vunits=m +ellps=WGS84 +no_defs +axis=neu",
--   "TheChannel": "+proj=tmerc +lat_0=0 +lon_0=3 +k_0=0.9996 +x_0=99376.00000000288 +y_0=-5636889.00000001 +towgs84=0,0,0,0,0,0,0 +units=m +vunits=m +ellps=WGS84 +no_defs +axis=neu"
-- }
THEATERS = {
    Caucasus = {
        central_meridian = 33.0,
        false_easting    = -99516.9999999732,
        false_northing   = -4998114.999999984,
        DD = {
            lat_max = nil,
            lat_min = nil,
            lon_max = nil,
            lon_min = nil
        }
    },
    PersianGulf = {
        central_meridian = 57.0,
        false_easting    = 75755.99999999645,
        false_northing   = -2894933.0000000377,
        DD = {
            lat_max = nil,
            lat_min = nil,
            lon_max = nil,
            lon_min = nil
        }
    },
    Syria = {
        central_meridian = 39.0,
        false_easting    = 282801.00000003993,
        false_northing   = -3879865.9999999935,
        DD = {
            lat_max = nil,
            lat_min = nil,
            lon_max = nil,
            lon_min = nil
        }
    },
    Nevada = {
        central_meridian = -117.0,
        false_easting    = -193996.80999964548,
        false_northing   = -4410028.063999966,
        DD = {
            lat_max = nil,
            lat_min = nil,
            lon_max = nil,
            lon_min = nil
        }
    },
    Marianas = {
        central_meridian = 147.0,
        false_easting    = 238417.99999989968,
        false_northing   = -1491840.000000048,
        DD = {
            lat_max = nil,
            lat_min = nil,
            lon_max = nil,
            lon_min = nil
        }
    },
    Germany = {
        central_meridian = 21,
        false_easting    = 35427.62024041107,
        false_northing   = -6061633.128620217,
        DD = {
            lat_max = 56.162244,
            lat_min = 47.940006,
            lon_max = 15.815450,
            lon_min = 03.899086
        }
    }
}

-- Converts decimal degrees (lat, lon) to DCS Cartesian {x, z}
function functions.DDToCCS(lat, lon, theaterName)
    local params = THEATERS[theaterName]
    if not params then
        error("Unknown theater: " .. tostring(theaterName))
    end

    -- WGS84 Ellipsoid constants
    local a  = 6378137.0               -- Semi-major axis
    local f  = 1 / 298.257223563       -- Flattening
    local e2 = 2 * f - f * f           -- First eccentricity squared
    local ep2 = e2 / (1 - e2)          -- Second eccentricity squared
    local k0 = 0.9996                  -- DCS scale factor

    local phi  = math.rad(lat)
    local lam  = math.rad(lon)
    local lam0 = math.rad(params.central_meridian)

    local sinPhi = math.sin(phi)
    local cosPhi = math.cos(phi)
    local tanPhi = math.tan(phi)

    local N = a / math.sqrt(1 - e2 * sinPhi * sinPhi)
    local T = tanPhi * tanPhi
    local C = ep2 * cosPhi * cosPhi
    local A = cosPhi * (lam - lam0)

    -- Meridional arc length (M)
    local e4 = e2 * e2
    local e6 = e4 * e2
    local M = a * (
        (1 - e2 / 4 - 3 * e4 / 64 - 5 * e6 / 256) * phi
        - (3 * e2 / 8 + 3 * e4 / 32 + 45 * e6 / 1024) * math.sin(2 * phi)
        + (15 * e4 / 256 + 45 * e6 / 1024) * math.sin(4 * phi)
        - (35 * e6 / 3072) * math.sin(6 * phi)
    )

    -- Transverse Mercator Easting & Northing
    local easting = k0 * N * (
        A
        + (1 - T + C) * (A^3) / 6
        + (5 - 18 * T + T^2 + 72 * C - 58 * ep2) * (A^5) / 120
    )

    local northing = k0 * (
        M + N * tanPhi * (
            (A^2) / 2
            + (5 - T + 9 * C + 4 * C^2) * (A^4) / 24
            + (61 - 58 * T + T^2 + 600 * C - 330 * ep2) * (A^6) / 720
        )
    )

    -- Apply DCS origin offsets and map to DCS axes (x = North/South, z = East/West)
    local dcs_x = northing + params.false_northing
    local dcs_z = easting + params.false_easting

    return { x = dcs_x, z = dcs_z }
end


return functions

