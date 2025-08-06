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
    color: "#eab676"
    anchors.margins: 20

    // Rectangle {
    //     id: bg
    //     anchors.fill: parent
    //     color: "#eab676"
    // }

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

    Rectangle {
        id: rulesButton
        width: 80
        height: 40
        anchors.top: parent.top
        anchors.topMargin: 20
        anchors.left: parent.left
        anchors.leftMargin: 20
        color: "#a1561a"
        radius: 8

        Text {
            text: "Rules"
            color: "white"
            font.pixelSize: 16
            font.bold: true
            anchors.centerIn: parent
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                rulesLoader.active = true
                rulesLoader.item.visible = true
            }
            cursorShape: Qt.PointingHandCursor
        }
    }

    Loader {
        id: rulesLoader
        anchors.fill: parent
        active: false
        z: 1000
        sourceComponent: RulesPopup {
            boardName: boardName
        }
    }

    Rectangle {
        id: boardSelectionSection
        anchors.top: title.bottom
        width: homepage.width
        height: (homepage.height * 0.9)/2
        color: "transparent"

        Column {
            id: boardSelection
            width: parent.width
            spacing: 10
            anchors.top: title.bottom
            anchors.topMargin: 20
            anchors.centerIn: parent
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
    }

    Rectangle {
        id: opponentSelectionSection
        anchors.top: boardSelectionSection.bottom
        width: homepage.width
        height: (homepage.height * 0.9)/2
        color: "transparent"

        Row {
            spacing: 10

            Rectangle {
                width: (parent.parent.width - 10) / 2
                height: parent.parent.height / 2
                color: "yellow"
                radius: 20

                Text {
                    text: "Play against Friend"
                    anchors.centerIn: parent
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        if(screenHeight > screenWidth) {
                            console.log("Navigating to Play with Friend, board:", boardName)
                            window.stack.push("../GameWindow/GameWindowLandscape.qml", { boardName: boardName,
                                                               screenWidth: screenWidth,
                                                               screenHeight: screenHeight,
                                                               opponent: "human"
                                           })
                        }
                        else {
                            console.log("Navigating to Play with Friend, board:", boardName)
                            window.stack.push("../GameWindow/GameWindowPortrait.qml", { boardName: boardName,
                                                               screenWidth: screenWidth,
                                                               screenHeight: screenHeight,
                                                               opponent: "human"
                                           })
                        }
                    }
                }
            }

            Rectangle {
                width: (parent.parent.width - 10) / 2
                height: parent.parent.height / 2
                color: "yellow"
                radius: 20

                Text {
                    text: "Play against AI"
                    anchors.centerIn: parent
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        if(screenHeight > screenWidth) {
                            console.log("Navigating to Play with Friend, board:", boardName)
                            window.stack.push("../GameWindow/GameWindowLandscape.qml", { boardName: boardName,
                                                               screenWidth: screenWidth,
                                                               screenHeight: screenHeight,
                                                               opponent: "ai"
                                           })
                        }
                        else {
                            console.log("Navigating to Play with Friend, board:", boardName)
                            window.stack.push("../GameWindow/GameWindowPortrait.qml", { boardName: boardName,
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
}
