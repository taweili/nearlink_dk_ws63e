#===============================================================================
# @brief    cmake file for the hello_world example.
# SPDX-License-Identifier: GPL-3.0-only
#
# Drop this directory into the SDK as:
#   <sdk>/src/application/samples/peripheral/hello_world/
# then register it in the peripheral CMakeLists.txt/Kconfig (see README.md).
#===============================================================================
set(SOURCES "${SOURCES}" "${CMAKE_CURRENT_SOURCE_DIR}/hello_world_example.c" PARENT_SCOPE)
