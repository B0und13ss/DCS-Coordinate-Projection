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
--   "GermanyColdWar": "+proj=tmerc +lat_0=0 +lon_0=21 +k_0=0.9996 +x_0=35427.62024041107 +y_0=-6061633.128620217 +towgs84=0,0,0,0,0,0,0 +units=m +vunits=m +ellps=WGS84 +no_defs +axis=neu",
-- }

local THEATERS = {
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
    GermanyCW = {
        central_meridian = 21,
        false_easting    = 35427.6157,
        false_northing   = -6061633.1262,
        DD = {
            lat_max = 56.162244,
            lat_min = 47.940006,
            lon_max = 15.815450,
            lon_min = 03.899086
        }
    }
}

return THEATERS
