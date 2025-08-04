# SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

cmake_minimum_required(VERSION 3.16)

project(MankalaNextGen VERSION 0.1 LANGUAGES CXX)

if(ANDROID)
    set(MankalaEngine_DIR "./android-build/lib/cmake/mankalaengine")
else()
    set(MankalaEngine_DIR "./desktop-build/lib/cmake/mankalaengine")
endif()

set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick)

add_subdirectory(external/mankalaengine)

# find_package(MankalaEngine REQUIRED)

qt_standard_project_setup(REQUIRES 6.8)


add_subdirectory(src)
# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
# If you are developing for iOS or macOS you should consider setting an
# explicit, fixed bundle identifier manually though.
set_target_properties(MankalaNextGen PROPERTIES
#    MACOSX_BUNDLE_GUI_IDENTIFIER com.example.appMankalaNextGen
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_include_directories(MankalaNextGen
    PRIVATE
	${CMAKE_CURRENT_SOURCE_DIR}/external/mankalaengine/include/mankalaengine
)

include(GNUInstallDirs)
install(TARGETS MankalaNextGen
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)

