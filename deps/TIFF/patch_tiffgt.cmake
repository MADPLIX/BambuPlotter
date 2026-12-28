# Skip tiffgt unless GLUT is actually available. Windows Build Tools images
# ship OpenGL but not freeglut, and libtiff 4.1 still tries to link tiffgt.
set(_file "${CMAKE_CURRENT_SOURCE_DIR}/tools/CMakeLists.txt")
if(NOT EXISTS "${_file}")
  set(_file "tools/CMakeLists.txt")
endif()
file(READ "${_file}" _txt)
if(_txt MATCHES "GLUT_FOUND")
  return()
endif()
string(REPLACE
  "  if(OPENGL_INCLUDE_DIR)\n    include_directories(\${OPENGL_INCLUDE_DIR})"
  "  if(OPENGL_INCLUDE_DIR AND GLUT_FOUND)\n    include_directories(\${OPENGL_INCLUDE_DIR})"
  _txt "${_txt}")
string(REPLACE
  "  add_executable(tiffgt tiffgt.c)"
  "  if(GLUT_FOUND)\n  add_executable(tiffgt tiffgt.c)"
  _txt "${_txt}")
string(REPLACE
  "  install(TARGETS tiffgt\n          RUNTIME DESTINATION \"\${CMAKE_INSTALL_FULL_BINDIR}\")\nendif()"
  "  install(TARGETS tiffgt\n          RUNTIME DESTINATION \"\${CMAKE_INSTALL_FULL_BINDIR}\")\n  endif()\nendif()"
  _txt "${_txt}")
file(WRITE "${_file}" "${_txt}")
