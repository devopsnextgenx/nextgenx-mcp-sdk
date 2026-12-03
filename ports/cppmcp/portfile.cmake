vcpkg_from_github(
  OUT_SOURCE_PATH SOURCE_PATH
  REPO devopsnextgenx/nextgenx-mcp-sdk
  REF 0.1.0
  SHA512 0
  HEAD_REF main)
vcpkg_cmake_configure(SOURCE_PATH "${SOURCE_PATH}" OPTIONS -DCPPMCP_BUILD_TESTS=OFF)
vcpkg_cmake_install()
vcpkg_cmake_config_fixup(PACKAGE_NAME cppmcp)
file(INSTALL "${SOURCE_PATH}/LICENSE" DESTINATION "${CURRENT_PACKAGES_DIR}/share/cppmcp")
