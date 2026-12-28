# The MSVC FFmpeg prebuilts ship pkg-config files with prefix=./dist.
# Rewrite them to the actual install prefix so CMake does not emit relative
# INTERFACE_INCLUDE_DIRECTORIES such as ./dist/include.
if(NOT DEFINED DESTDIR)
  message(FATAL_ERROR "DESTDIR is required")
endif()
file(TO_CMAKE_PATH "${DESTDIR}/usr/local" _prefix)
file(GLOB _pcs "${DESTDIR}/usr/local/lib/pkgconfig/libav*.pc"
               "${DESTDIR}/usr/local/lib/pkgconfig/libsw*.pc"
               "${DESTDIR}/usr/local/lib/pkgconfig/libpostproc.pc")
foreach(_pc ${_pcs})
  file(READ "${_pc}" _txt)
  string(REPLACE "prefix=./dist" "prefix=${_prefix}" _txt "${_txt}")
  string(REPLACE "libdir=./dist/lib" "libdir=${_prefix}/lib" _txt "${_txt}")
  string(REPLACE "includedir=./dist/include" "includedir=${_prefix}/include" _txt "${_txt}")
  file(WRITE "${_pc}" "${_txt}")
endforeach()
