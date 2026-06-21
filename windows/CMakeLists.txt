# Project Assistant Windows Runner

cmake_minimum_required(VERSION 3.15)
project(project_assistant LANGUAGES CXX)

set(BINARY_NAME "project_assistant")
set(APPLICATION_ID "com.projectassistant.app")

cmake_policy(SET CMP0091 NEW)

set(CMAKE_INSTALL_PREFIX "$ENV{LOCALAPPDATA}\\${PROJECT_NAME}")

# Configuration types
set(CMAKE_CONFIGURATION_TYPES "Debug;Profile;Release" CACHE STRING "" FORCE)

# Engine path
set(FLUTTER_ENGINE_LIBRARY "flutter_engine")

# Application libraries
set(APPLICATION_LIBRARIES "")

# Sources
set(BINARY_BODY "runner.cc")
set(FLUTTER_LIBRARY "flutter.dll")

# Default build type
if(NOT CMAKE_BUILD_TYPE)
  set(CMAKE_BUILD_TYPE "Release")
endif()

# Compile options
add_compile_options(/W4 /WX-)

# Include directories
include_directories(
  ${CMAKE_CURRENT_SOURCE_DIR}
  ${CMAKE_CURRENT_SOURCE_DIR}/runner
)

# Sources
set(SOURCES
  runner.cc
  main.cc
  ${FLUTTER_LIBRARY}
)

# Create executable
add_executable(${BINARY_NAME} ${SOURCES})

# Link libraries
target_link_libraries(${BINARY_NAME} PRIVATE ${FLUTTER_ENGINE_LIBRARY} PRIVATE "dwmapi.lib")

# Install
install(TARGETS ${BINARY_NAME} RUNTIME DESTINATION "${CMAKE_INSTALL_PREFIX}")
