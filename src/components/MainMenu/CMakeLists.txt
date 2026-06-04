#SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>
#
#SPDX-License-Identifier: GPL-3.0-or-later

set(MAINMENU_SOURCES
    SettingsManager.cpp
    SettingsManager.h
)

if(HAVE_QXMPP)
    list(APPEND MAINMENU_SOURCES
        EstablishXMPP.cpp
        EstablishXMPP.h
    )
endif()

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
    QXmpp::QXmpp
    qt6keychain
    PUBLIC
    GameWindow
)

if(HAVE_QXMPP)
    target_link_libraries(
        MainMenu
        PRIVATE
        QXmpp::QXmpp
    )
endif()
