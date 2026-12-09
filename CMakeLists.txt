# Builds the AIDL libraries as shared Swift libraries for a system image
# (Buildroot and the like), where Swift modules live in the compiler's
# resource directory and programs link them like the system's own libraries,
# and, with AIDL_BUILD_TOOL, the `aidl-swift` generator.
#
# SwiftPM (Package.swift) stays the way to develop and test swift-aidl, and
# the way to run its build tool plugin.
#
# Binder (and swift-system and Socket under it) and, for the tool,
# ArgumentParser are the installed ones, found where the compiler finds its
# own modules, or in search paths given in CMAKE_Swift_FLAGS.

cmake_minimum_required(VERSION 3.22...4.2)

if(POLICY CMP0157)
  # Swift's new build model: modules are emitted on their own, in parallel.
  cmake_policy(SET CMP0157 NEW)
endif()

project(swift-aidl
  LANGUAGES Swift)

option(BUILD_SHARED_LIBS "Build shared libraries" ON)
option(AIDL_BUILD_TOOL "Build the aidl-swift generator" ON)

set(CMAKE_Swift_LANGUAGE_VERSION 6)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib)
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib)
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)
set(CMAKE_Swift_MODULE_DIRECTORY ${CMAKE_BINARY_DIR}/swift)

list(APPEND CMAKE_MODULE_PATH ${PROJECT_SOURCE_DIR}/cmake/modules)
include(AIDLSupport)

add_subdirectory(Sources)
