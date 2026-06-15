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
if(HAVE_QTKEYCHAIN)
    list(APPEND MAINMENU_SOURCES
        CredentialStore.cpp
        CredentialStore.h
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
        ${MAINMENU_SOURCES}
)

target_link_libraries(
    MainMenu
    PRIVATE
    Game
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
if(HAVE_QTKEYCHAIN)
    target_link_libraries(
        MainMenu
        PRIVATE
        qt6keychain
    )
endif()
