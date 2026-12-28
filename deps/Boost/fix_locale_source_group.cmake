# Backport of boostorg/locale: exclude include/boost/locale.hpp from the
# source_group(TREE include/boost/locale) list. CMake 4.5 treats TREE as a
# path-component prefix, so locale.hpp is no longer accepted as being under
# the locale/ directory. The next line in Boost.Locale already puts
# locale.hpp into its own "headers" group.
set(_file "libs/locale/CMakeLists.txt")
if(NOT EXISTS "${_file}")
  message(FATAL_ERROR "Boost.Locale CMakeLists.txt not found")
endif()
file(READ "${_file}" _txt)
if(_txt MATCHES "REMOVE_ITEM sources_inc")
  return()
endif()
string(REGEX REPLACE
  "list\\(FILTER sources_inc EXCLUDE REGEX \"\\^src/\"\\)"
  "list(FILTER sources_inc EXCLUDE REGEX \"^src/\")\nlist(REMOVE_ITEM sources_inc \"\${CMAKE_CURRENT_SOURCE_DIR}/include/boost/locale.hpp\")"
  _patched "${_txt}")
if(_patched STREQUAL _txt)
  message(FATAL_ERROR "Could not find Boost.Locale source_group block to patch")
endif()
file(WRITE "${_file}" "${_patched}")
