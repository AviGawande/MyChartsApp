# Additional clean files
cmake_minimum_required(VERSION 3.16)

if("${CONFIG}" STREQUAL "" OR "${CONFIG}" STREQUAL "Debug")
  file(REMOVE_RECURSE
  "CMakeFiles\\appMyChartApp_autogen.dir\\AutogenUsed.txt"
  "CMakeFiles\\appMyChartApp_autogen.dir\\ParseCache.txt"
  "appMyChartApp_autogen"
  )
endif()
