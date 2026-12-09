# The Android framework's parcelables, over Binder.

file(GLOB_RECURSE sources CONFIGURE_DEPENDS *.swift)

add_library(AndroidFramework ${sources})

set_target_properties(AndroidFramework PROPERTIES
  INTERFACE_INCLUDE_DIRECTORIES ${CMAKE_Swift_MODULE_DIRECTORY})

target_link_libraries(AndroidFramework PUBLIC Binder)

install(TARGETS AndroidFramework
  ARCHIVE DESTINATION ${AIDL_INSTALL_LIBDIR}
  LIBRARY DESTINATION ${AIDL_INSTALL_LIBDIR}
  RUNTIME DESTINATION bin)
install(FILES
    ${CMAKE_Swift_MODULE_DIRECTORY}/AndroidFramework.swiftmodule
    ${CMAKE_Swift_MODULE_DIRECTORY}/AndroidFramework.swiftdoc
  DESTINATION ${AIDL_INSTALL_SWIFTMODULEDIR}
  OPTIONAL)
