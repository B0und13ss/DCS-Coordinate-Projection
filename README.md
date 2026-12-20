# DCS-Coordinate-Projection
These lua scripts will assist you in creating navigation points and editing navdata from real world lat and long into the DCS Cartesian plane for each terrain module.

Other projection paramters came from [dcs-projections](https://github.com/JonathanTurnock/dcs-projections), these are seen at the top of theaters.lua

TODO
---
> [X] FEATURE TO ADD: MAKE THEATER SELECTION A FLAG THAT GETS SET FROM MAIN

> [ ] FEATURE TO ADD: A METHOD THAT WILL PARSE VOR WAYPOINTS FROM earth_nav.dat


1. Frequency Assignment & 63 MHz Offset

TACAN operates in the UHF aeronautical band between 960 and 1,215 MHz.
• Airborne Interrogation: Channels 1 through 126 step sequentially by 1 MHz from 1025 MHz to 1150 MHz. (Formula: Interrogation Frequency = 1024 + Channel Number MHz).
• Ground Reply Offset: The ground station replies on a frequency offset by ±63 MHz from the aircraft's interrogation frequency (placing replies between 962 MHz and 1213 MHz). Whether the offset is positive or negative depends on the channel number and whether it is X or Y mode.


> [ ] FEATURE TO ADD: A METHOD TO AUTOMATICALLY PARSE PROCEDURES AT AIRPORTS SO THE USER CAN SELECT AIRPORTS THEY WANT PROCEDURE FIXES FOR

> [ ] FEATURE TO ADD: A METHOD FOR THE USER TO DEFINE CUSTOM FIXES

> [ ] FEATURE TO ADD: READ .miz FILE SO THAT I CAN MODIFY THE FIXES WITHOUT ANY USER ASSISTANCE

> [ ] FEATURE TO ADD: .miz PARSER

> [ ] FEATURE TO ADD: A METHOD TO IMPORT AIRSPACE DEFINITIONS FROM airspace.txt
