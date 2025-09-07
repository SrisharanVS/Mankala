/*
    SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>

    SPDX-License-Identifier: GPL-3.0-or-later
*/

import QtQuick
import QtQuick.Controls
import MainMenu
// import LoadingScreen

ApplicationWindow {
    id: window
    property alias stack: stackView
    title: "MankalaNextGen"
    visible: true
    width: Screen.width
    height: Screen.height

    StackView {
        id: stackView
        initialItem: MainMenu {
                    screenWidth: Screen.width
                    screenHeight: Screen.height
                }
        anchors.fill: parent
    }
}
