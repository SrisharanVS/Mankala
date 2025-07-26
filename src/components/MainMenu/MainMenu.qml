/*
    SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>

    SPDX-License-Identifier: GPL-3.0-or-later
*/

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import GameWindow

Rectangle {
    property int screenWidth: 0
    property int screenHeight: 0
    property string boardName:""

    id: homepage
    width: screenWidth
    height: screenHeight
    anchors.fill: parent

    Rectangle {
        id: bg
        anchors.fill: parent
        color: "#eab676"
    }

    Rectangle {
        id: title
        width: parent.width
        height: parent.height * 0.1
        anchors.top: parent.top
        color: "transparent"

        Text {
            text: "Mankala Next Gen"
            color: "black"
            anchors.centerIn: parent
        }
    }

    Column {
        id: boardSelection
        width: parent.width
        spacing: 10
        anchors.top: title.bottom
        anchors.topMargin: 20
        anchors.horizontalCenter: parent.horizontalCenter

        Text {
            text: "Select Board"
            font.pixelSize: 20
            horizontalAlignment: Text.AlignHCenter
            anchors.horizontalCenter: parent.horizontalCenter
        }



        ComboBox {
            id: boardSelector
            model: ["Bohnenspiel", "Oware", "Pallanguli"]
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width * 0.5
            font.pixelSize: 16
            onActivated: {
                    boardName = currentText
                    console.log("Board: ", boardName);
                }
        }

        Text {
            text: "Select Board and Hit Play"
            font.pixelSize: 16
            color: "black"
            horizontalAlignment: Text.AlignHCenter
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }

    Rectangle {
        width: parent.width
        height: parent.height * 0.1
        anchors.bottom: parent.bottom
        color: "transparent"
    }

    Rectangle {
        width: 2 * parent.width * 0.4 + 10
        height: parent.width * 0.4
        anchors.centerIn: parent
        color: "transparent"

        Row {
            spacing: 10

            Rectangle {
                width: parent.parent.height
                height: width
                color: "yellow"

                Text {
                    text: "Play against Friend"
                    anchors.centerIn: parent
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        console.log("Navigating to Play with Friend, board:", boardName)
                        window.stack.push("../GameWindow/GameWindow.qml", { boardName: boardName,
                                                           screenWidth: screenWidth,
                                                           screenHeight: screenHeight,
                                                           opponent: "human"
                                       })
                    }
                }
            }

            Rectangle {
                width: parent.parent.height
                height: width
                color: "yellow"

                Text {
                    text: "Play against AI"
                    anchors.centerIn: parent
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        console.log("Navigating to Play with Friend, board:", boardName)
                        window.stack.push("../GameWindow/GameWindow.qml", { boardName: boardName,
                                                           screenWidth: screenWidth,
                                                           screenHeight: screenHeight,
                                                           opponent: "ai"
                                       })
                    }
                }
            }
        }
    }
}
