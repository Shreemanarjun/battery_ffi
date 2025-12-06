# The Flutter tooling requires that developers have CMake 3.10 or later
# installed. You should not increase this version, as doing so will cause
# the plugin to fail to compile for some customers of the plugin.
cmake_minimum_required(VERSION 3.10)

project(battery_ffi_library VERSION 0.0.1 LANGUAGES C)

add_library(battery_ffi SHARED
  "battery_ffi.c"
)

set_target_properties(battery_ffi PROPERTIES
  PUBLIC_HEADER battery_ffi.h
  OUTPUT_NAME "battery_ffi"
)

target_compile_definitions(battery_ffi PUBLIC DART_SHARED_LIB)

if (ANDROID)
  # Support Android 15 16k page size
  target_link_options(battery_ffi PRIVATE "-Wl,-z,max-page-size=16384")
endif()
