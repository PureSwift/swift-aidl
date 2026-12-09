# The generator: AIDL in, Swift Binder bindings out.

add_executable(aidl-swift
  main.swift)

# The module is named for the tool's own code, since a Swift module's name
# is an identifier. main.swift holds an @main type.
set_target_properties(aidl-swift PROPERTIES
  Swift_MODULE_NAME AIDLSwift)


target_compile_options(aidl-swift PRIVATE
  -parse-as-library)

# The library of the ArgumentParser module the tool reads its command line
# with. Empty where importing the module links its library.
set(AIDL_ARGUMENT_PARSER_LIBRARY ArgumentParser CACHE STRING
  "The library to link for the ArgumentParser module, or empty if importing it links one")

target_link_libraries(aidl-swift PRIVATE
  AIDLCore
  ${AIDL_ARGUMENT_PARSER_LIBRARY})

install(TARGETS aidl-swift
  RUNTIME DESTINATION bin)
