cmake_minimum_required(VERSION 3.16)
project(commons_scholar VERSION 0.60.0 LANGUAGES C CXX)

add_library(commons_scholar INTERFACE)
add_library(commons_scholar::commons_scholar ALIAS commons_scholar)
target_include_directories(commons_scholar INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>
  $<INSTALL_INTERFACE:include>
)

include(GNUInstallDirs)
install(FILES commons_scholar.h DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(FILES commons_scholar.pc DESTINATION ${CMAKE_INSTALL_LIBDIR}/pkgconfig)
