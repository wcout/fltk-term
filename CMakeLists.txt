cmake_minimum_required(VERSION 3.15)

project(FltkTerm CXX)

#message(STATUS "CMAKE_CXX_FLAGS_DEBUG  : ${CMAKE_CXX_FLAGS_DEBUG}")
#message(STATUS "CMAKE_CXX_FLAGS_RELEASE: ${CMAKE_CXX_FLAGS_RELEASE}")
#message(STATUS "Current build type     : ${CMAKE_BUILD_TYPE}")

# local FLTK-1.5 build (or comment out to find installed version)
set(FLTK_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../../fltk-1.5/build"
    CACHE PATH "FLTK build or installed dir")

find_package(FLTK 1.5 CONFIG REQUIRED components images HINTS ${FLTK_DIR})
message(STATUS "FLTK version:  ${FLTK_VERSION}")
message(STATUS "FLTK include:  ${FLTK_INCLUDE_DIRS}")
message(STATUS "FLTK library:  ${FLTK_LIBRARIES}")

add_compile_definitions(OPTIMIZE_ROW_DRAWING)

# C++11
set(CMAKE_CXX_STANDARD 11)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# compiler flags
if (MSVC)
  add_compile_options(/W4 /permissive)
  set(CMAKE_CXX_FLAGS_RELEASE "/O2")
else()
  add_compile_options(-Wall -Wunused -Wunused -Wsuggest-override -pedantic -fcommon)
  set(CMAKE_CXX_FLAGS_RELEASE "-O3")
endif()

# try to extract git version
find_package(Git QUIET)

if(GIT_FOUND AND EXISTS "${PROJECT_SOURCE_DIR}/.git")
    execute_process(
        COMMAND ${GIT_EXECUTABLE} rev-parse --short HEAD
        WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}
        OUTPUT_VARIABLE GIT_COMMIT_HASH
        OUTPUT_STRIP_TRAILING_WHITESPACE
    )
else()
    set(GIT_COMMIT_HASH "unknown")
endif()

# generates version.h in build directory
configure_file(
    "${CMAKE_CURRENT_SOURCE_DIR}/version.h.in"
    "${CMAKE_CURRENT_BINARY_DIR}/generated/version.h"
    @ONLY
)

# include paths
include_directories(${CMAKE_CURRENT_SOURCE_DIR}
                    ${CMAKE_CURRENT_SOURCE_DIR}/src
                    ${CMAKE_CURRENT_BINARY_DIR}/generated)

# new widgets as static library
add_library(flterm_core STATIC
    src/Fl_Terminal.cxx
    src/Fl_PTY_Terminal.cxx
)
target_link_libraries(flterm_core PUBLIC fltk::fltk)

# test programs
set(APP1 fltk-term)
set(APP2 fltk-term-tabbed)

string(TOUPPER "${CMAKE_BUILD_TYPE}" BUILD_TYPE_UPPER)
set(ALL_CXX_FLAGS "${CMAKE_CXX_FLAGS} ${CMAKE_CXX_FLAGS_${BUILD_TYPE_UPPER}}")
string(STRIP "${ALL_CXX_FLAGS}" ALL_CXX_FLAGS)
set(CURRENT_BUILD_TYPE "$<CONFIG>")
string(STRIP "${CURRENT_BUILD_TYPE}" CURRENT_BUILD_TYPE)

add_executable(${APP1} test/${APP1}.cxx)
target_compile_definitions(${APP1} PRIVATE "APPNAME=\"${APP1}\""
                                   BUILD_TYPE="${CURRENT_BUILD_TYPE}"
                                   CXX_FLAGS="${ALL_CXX_FLAGS}")

target_link_libraries(${APP1} PRIVATE flterm_core)
if (MSVC)
    set_target_properties(${APP1} PROPERTIES
        RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin"
        LINK_FLAGS "/FORCE:MULTIPLE"
    )
else()
    set_target_properties(${APP1} PROPERTIES
        RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin"
        LINK_FLAGS "-Wl,-z,muldefs"
    )
endif()

add_executable(${APP2} test/${APP2}.cxx)
target_compile_definitions(${APP2} PRIVATE "APPNAME=\"${APP2}\""
                                   BUILD_TYPE="$<CONFIG>"
                                   CXX_FLAGS="${ALL_CXX_FLAGS}")

target_link_libraries(${APP2} PRIVATE flterm_core)
if (MSVC)
    set_target_properties(${APP2} PROPERTIES
        RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin"
        LINK_FLAGS "/FORCE:MULTIPLE"
    )
else()
    set_target_properties(${APP2} PROPERTIES
        RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin"
        LINK_FLAGS "-Wl,-z,muldefs"
    )
endif()
