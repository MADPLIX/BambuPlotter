# Never build tiffgt. It needs freeglut, which Windows Build Tools does not
# ship, and BambuPlotter only needs the TIFF library.
set(_file "${CMAKE_CURRENT_SOURCE_DIR}/tools/CMakeLists.txt")
if(NOT EXISTS "${_file}")
  set(_file "tools/CMakeLists.txt")
endif()
file(READ "${_file}" _txt)
if(_txt MATCHES "BambuPlotter: skip tiffgt")
  return()
endif()
string(REPLACE
  "if(HAVE_OPENGL)"
  "if(FALSE) # BambuPlotter: skip tiffgt\nif(HAVE_OPENGL)"
  _txt "${_txt}")
# The original block is now unreachable; keep the file valid by leaving it.
file(WRITE "${_file}" "${_txt}")
