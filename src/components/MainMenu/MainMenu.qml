/*
    SPDX-FileCopyrightText: 2025 Srisharan V S <srisharan.psgtech@gmail.com>

    SPDX-License-Identifier: GPL-3.0-or-later
*/

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
// import GameWindow
import Settings 1.0
// import XMPP 1.0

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

    SettingsManager {
        id: settings
    }

    // XMPP {
    //     id:xmpp
    //     Component.onCompleted: {
    //         xmpp.establishConnection("fromProfile", settings.getUsername(), settings.getPassword())
    //     }

    //     onLoginSucceeded: (location) => {
    //         if(location === "fromProfile")
    //         {
    //             successPopup.open()
    //         }
    //     }
    //     onLoginFailed: (reason) => {
    //         failPopup.text = "Login failed: " + reason
    //         failPopup.open()
    //     }
    //     onGameInviteSent: () => {
    //         inviteSuccessPopup.open()
    //     }
    //     onGameInviteReceived: (msg, gameId, player, board) => {
    //                               gameInviteReceivedLoader.active = true
    //                               console.log("Inside Onclick handler")
    //                               gameInviteReceivedLoader.setSource("GameInviteReceivedPopup.qml", { msg: msg, gameId: gameId, player: player, board: board })
    //                           }
    //     onGameInviteAccepted: (party, player, board) => {
    //                               if(screenHeight > screenWidth) {
    //                                   window.stack.push("../GameWindow/GameWindowLandscape.qml", {
    //                                       boardName: board,
    //                                       screenWidth: screenWidth,
    //                                       screenHeight: screenHeight,
    //                                       opponent: "xmpp",
    //                                       player: player,
    //                                       xmppClass: xmpp
    //                                   })
    //                               } else {
    //                                   window.stack.push("../GameWindow/GameWindowPortrait.qml", {
    //                                       boardName: board,
    //                                       screenWidth: screenWidth,
    //                                       screenHeight: screenHeight,
    //                                       opponent: "xmpp",
    //                                       player: player,
    //                                       xmppClass: xmpp
    //                                   })
    //                               }
    //                           }
    // }

    Component.onCompleted: {
        //xmpp.establishConnection("fromProfile", settings.getUsername(), settings.getPassword())
        console.log("Main Menu Loaded. Checking for saved credentials...");
        xmpp.attemptAutoLogin();
    }

    Connections {
        target: xmpp
        onLoginSucceeded: function(location) {
            if (location === "fromProfile") {
                successPopup.open()
                profileLoader.active = false
            }else if(location == "AutoLogin"){
                console.log("UI: Auto-login successful! Updating interface...")
            }
        }
        onLoginFailed: function(reason) {
            failPopup.text = "Login failed: " + reason
            failPopup.open()
        }
        onGameInviteSent: function() {
            inviteSuccessPopup.open()
        }
        onGameInviteReceived: function(msg, gameId, player, board) {
            gameInviteReceivedLoader.active = true
            gameInviteReceivedLoader.setSource("GameInviteReceivedPopup.qml", { msg: msg, gameId: gameId, player: player, board: board })
        }
        onGameInviteAccepted: function(party, player, board) {
            gameInviteLoader.active = false
            gameInviteReceivedLoader.active = false
            if (screenHeight > screenWidth) {
                window.stack.push("../GameWindow/GameWindowLandscape.qml", {
                    boardName: board,
                    screenWidth: screenWidth,
                    screenHeight: screenHeight,
                    opponent: "xmpp",
                    player: player,
                    xmppClass: xmpp
                })
            } else {
                window.stack.push("../GameWindow/GameWindowPortrait.qml", {
                    boardName: board,
                    screenWidth: screenWidth,
                    screenHeight: screenHeight,
                    opponent: "xmpp",
                    player: player,
                    xmppClass: xmpp
                })
            }
        }
    }


    Popup {
           id: inviteSuccessPopup
           modal: true
           focus: true
           x: (parent.width - width) / 2
           y: (parent.height - height) / 2
           contentItem: Label {
               text: "Player Invited!"
               padding: 10
           }
       }

    Popup {
           id: successPopup
           modal: true
           focus: true
           x: (parent.width - width) / 2
           y: (parent.height - height) / 2
           contentItem: Label {
               text: "Login successful!"
               padding: 10
           }
       }

   Popup {
       id: failPopup
       property alias text: failLabel.text
       modal: true
       focus: true
       x: (parent.width - width) / 2
       y: (parent.height - height) / 2
       contentItem: Label {
           id: failLabel
           text: "Login failed"
           padding: 10
       }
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
            font.family: "Minecraft"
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

    Loader {
        id: gameInviteLoader
        anchors.fill: parent
        active: false
        z: 1000
        sourceComponent: GameInvitePopup {}
    }

    Loader {
        id: gameInviteReceivedLoader
        anchors.fill: parent
        active: false
        z: 1000
        sourceComponent: GameInviteReceivedPopup {}
    }


    Rectangle {
        id: profileButton
        width: 80
        height: 40
        anchors.top: parent.top
        anchors.topMargin: 20
        anchors.right: parent.right
        anchors.rightMargin: 20
        color: "#a1561a"
        radius: 8

        Text {
            text: "Profile"
            color: "white"
            font.pixelSize: 16
            font.bold: true
            anchors.centerIn: parent
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                profileLoader.active = true
                profileLoader.item.visible = true
            }
            cursorShape: Qt.PointingHandCursor
        }
    }

    Loader {
        id: profileLoader
        anchors.fill: parent
        active: false
        z: 1000
        sourceComponent: ProfilePopup {
        }
    }

    Rectangle {
        id: boardSelectionSection
        anchors.top: title.bottom
        width: homepage.width
        height: (homepage.height * 0.45)
        color: "transparent"

            Column {
            id: boardSelection
            width: parent.width
            spacing: 10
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
                currentIndex: 0
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width * 0.5
                font.pixelSize: 16
                onActivated: {
                    boardName = currentText
                    console.log("Board: ", boardName)
                }
                Component.onCompleted: {
                    boardName = currentText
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
        height: (homepage.height * 0.45)
        color: "transparent"
        Column {
            // anchors.fill: parent
            spacing: 10

            Row {
                spacing: 10

                Rectangle {
                    width: (opponentSelectionSection.width - 10) / 2
                    height: opponentSelectionSection.height / 3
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
                                window.stack.push("../GameWindow/GameWindowLandscape.qml", {
                                    boardName: boardName,
                                    screenWidth: screenWidth,
                                    screenHeight: screenHeight,
                                    opponent: "human",
                                    player: "Player 1"
                                })
                            } else {
                                window.stack.push("../GameWindow/GameWindowPortrait.qml", {
                                    boardName: boardName,
                                    screenWidth: screenWidth,
                                    screenHeight: screenHeight,
                                    opponent: "human",
                                    player: "Player 1"
                                })
                            }
                        }
                    }
                }

                Rectangle {
                    width: (opponentSelectionSection.width - 10) / 2
                    height: opponentSelectionSection.height / 3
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
                                window.stack.push("../GameWindow/GameWindowLandscape.qml", {
                                    boardName: boardName,
                                    screenWidth: screenWidth,
                                    screenHeight: screenHeight,
                                    opponent: "ai"
                                })
                            } else {
                                window.stack.push("../GameWindow/GameWindowPortrait.qml", {
                                    boardName: boardName,
                                    screenWidth: screenWidth,
                                    screenHeight: screenHeight,
                                    opponent: "ai"
                                })
                            }
                        }
                    }
                }
            }

            Rectangle {
                width: opponentSelectionSection.width / 2
                height: opponentSelectionSection.height / 3
                anchors.horizontalCenter: parent.horizontalCenter
                radius: 20
                color: "yellow"

                Text {
                    text: "Play Online"
                    anchors.centerIn: parent
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        gameInviteLoader.active = true
                        gameInviteLoader.item.visible = true
                    }
                }
            }
        }
    }
}
