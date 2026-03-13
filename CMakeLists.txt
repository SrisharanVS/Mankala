# SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

cmake_minimum_required(VERSION 3.16)

project(MankalaNextGen VERSION 0.1 LANGUAGES CXX)

list(APPEND CMAKE_PREFIX_PATH "/usr/lib64/cmake")

set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(ECM 6.0 REQUIRED NO_MODULE)
set(CMAKE_MODULE_PATH ${ECM_MODULE_PATH})

include(ECMCoverageOption)
include(CTest)
enable_testing()

find_package(Qt6 REQUIRED COMPONENTS Quick Test Multimedia)

find_package(KF6 REQUIRED COMPONENTS I18n Kirigami)

# Build MankalaEngine as a subdirectory
add_subdirectory(external/mankalaengine)

# Add MankalaEngine tests (bypasses IS_PROJECT guard in engine CMakeLists)
add_subdirectory(external/mankalaengine/test)
# Create namespace alias so MankalaEngine::MankalaEngine works
if(NOT TARGET MankalaEngine::MankalaEngine)
    add_library(MankalaEngine::MankalaEngine ALIAS MankalaEngine)
endif()

# QXmpp is optional — not available in all CI environments
find_package(QXmppQt6 QUIET)
if(QXmppQt6_FOUND)
    set(HAVE_QXMPP TRUE)
    add_definitions(-DHAVE_QXMPP)
else()
    set(HAVE_QXMPP FALSE)
    message(STATUS "QXmppQt6 not found — XMPP multiplayer features will be disabled")
endif()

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

qt_add_resources(MankalaNextGen
    PREFIX "/"
    FILES images/logo.jpeg
          images/help-contents.svg
          images/user-identity.svg
          images/system-users.svg
          images/computer.svg
          images/globe.svg
)


target_link_libraries(MankalaNextGen
    PRIVATE
        KF6::I18n
        KF6::Kirigami
        MankalaEngine::MankalaEngine
        Qt6::Multimedia
)

if(HAVE_QXMPP)
    target_link_libraries(MankalaNextGen
        PRIVATE
            QXmpp::QXmpp
    )
endif()

include(GNUInstallDirs)
install(TARGETS MankalaNextGen
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)

