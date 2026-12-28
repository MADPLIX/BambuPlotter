# Apply the existing Boost patch, then the CMake 4.5 Boost.Locale fix.
# Runs with the extracted Boost tree as the working directory.
execute_process(
  COMMAND git apply --verbose --ignore-space-change --whitespace=fix
          "${CMAKE_CURRENT_LIST_DIR}/0001-FIX-OBS-cannot-start-streaming-on-MAC.patch"
  RESULT_VARIABLE _patch_rc
)
if(NOT _patch_rc EQUAL 0)
  message(FATAL_ERROR "Failed to apply Boost macOS patch")
endif()
execute_process(
  COMMAND "${CMAKE_COMMAND}" -P "${CMAKE_CURRENT_LIST_DIR}/fix_locale_source_group.cmake"
  RESULT_VARIABLE _fix_rc
)
if(NOT _fix_rc EQUAL 0)
  message(FATAL_ERROR "Failed to patch Boost.Locale for CMake 4.5")
endif()
