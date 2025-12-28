#SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>
#
#SPDX-License-Identifier: GPL-3.0-or-later


qt_add_qml_module(
    MainMenu
    URI MainMenu
    QML_FILES
        MainMenu.qml
        RulesPopup.qml
	ProfilePopup.qml
        GameInvitePopup.qml
        GameInviteReceivedPopup.qml
    SOURCES
        EstablishXMPP.cpp
        EstablishXMPP.h
        SettingsManager.cpp
        SettingsManager.h
        CredentialStore.cpp 
        CredentialStore.h
)

target_link_libraries(
    MainMenu
    PRIVATE
    Game
    GameWindow
    QXmpp::QXmpp    
    qt6keychain
)

target_include_directories(
    MainMenu
    PRIVATE
    ${CMAKE_SOURCE_DIR}/external/qtkeychain/qtkeychain
    ${CMAKE_BINARY_DIR}/qtkeychain
)

