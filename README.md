# DCS-Coordinate-Projection
These lua scripts will assist you in creating navigation points and editing navdata from real world lat and long into the DCS Cartesian plane for each terrain module.

Other projection paramters came from [dcs-projections](https://github.com/JonathanTurnock/dcs-projections), these are seen at the top of theaters.lua

TODO
---
> [X] FEATURE TO ADD: MAKE THEATER SELECTION A FLAG THAT GETS SET FROM MAIN

> [X] FEATURE TO ADD: A METHOD THAT WILL PARSE VOR WAYPOINTS FROM earth_nav.dat

> [x] FEATURE TO ADD: .miz PARSER AND WRITER

> [ ] REFACTOR: create proper data structure for fix data and any other structured data lol, make it OOP

> [ ] FEATURE TO ADD: A METHOD TO LOAD EXISTING FIXES FROM .miz

> [ ] FEATURE TO ADD: A METHOD TO AUTOMATICALLY PARSE PROCEDURES AT AIRPORTS SO THE USER CAN SELECT AIRPORTS THEY WANT PROCEDURE FIXES FOR

> [ ] FEATURE TO ADD: A METHOD FOR THE USER TO DEFINE CUSTOM FIXES

> [ ] FEATURE TO ADD: A METHOD TO IMPORT AIRSPACE DEFINITIONS FROM airspace.txt

> [ ] FEATURE TO ADD: A METHOD TO CREATE beacons.lua FOR CUSTOM VOR/TACAN
